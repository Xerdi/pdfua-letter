#!/bin/sh
# Builds every case of the PDF conformance matrix and validates it with veraPDF.
#
# A case is one document, declared with one \DocumentMetadata on the command
# line, validated against one or more veraPDF flavours.  The document itself
# says only \IfDocumentMetadataTF{}{\DocumentMetadata{}}, so a bare build is
# unaffected by any of this.
#
# Expectations:
#   pass   the flavour has to validate
#   fail   the flavour has to NOT validate; a negative case that proves the
#          harness measures what it claims to measure
#   xfail  known to fail on a defect of this class; turn it into pass once the
#          defect is fixed, do not skip it
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
PROJECT=$(cd "$HERE/.." && pwd)

# TEXINPUTS names the project's own tex/ and TEXMFHOME the project itself, so a
# personal texmf tree cannot change a verdict: what fails here fails for
# everyone.
COMPILER=${COMPILER:-lualatex --interaction=nonstopmode}
# Pinned by digest: a floating tag would move the conformance claim along with
# the validator without anyone noticing.
VERAPDF_IMAGE=${VERAPDF_IMAGE:-verapdf/cli@sha256:d5ee329657cf9bc4b2400392dd54c7d0a0ce9980ff6fa2da5590eebeec007cdb}
# The manual reads this table, so it is kept in the repository: veraPDF is not
# available on CI, and a conformance claim nobody can reproduce is worth
# nothing.
CONFORMANCE_TABLE=${CONFORMANCE_TABLE:-$HERE/conformance.tex}

TAGGED='tagging=on'
LENIENT='\PassOptionsToClass{strict=false}{pdfua-letter}'

# name | \DocumentMetadata options | flavour:expectation,... | preamble
#
# The last field is optional and is put between the \DocumentMetadata and the
# document, for a case that turns on something the document cannot say for
# itself.
#
# The `a4' row is the one that used to fail on 6.9-3: tagpdf hung two CSS
# style-hint files on the catalog, and an A-standard forbids embedded files
# that are not PDF/A themselves.  tagpdf 1.0j leaves them out when the
# standard does not allow them, and the class refuses an older one with PDF/A.
#
# The `untagged' row is the negative control.  Without it a matrix of passes
# says only that veraPDF was run, not that it was listening.
CASES="
ua2|lang=en,pdfversion=2.0,pdfstandard=ua-2,$TAGGED|ua2:pass
a4|lang=en,pdfversion=2.0,pdfstandard=a-4,$TAGGED|4:pass
a4f-ua2|lang=en,pdfversion=2.0,pdfstandard=a-4f,pdfstandard=ua-2,$TAGGED|4f:pass,ua2:pass
ua1|lang=en,pdfversion=1.7,pdfstandard=ua-1,$TAGGED|ua1:pass
untagged|lang=en,pdfversion=2.0|ua2:fail|$LENIENT
"

# Everything that can change a verdict: the class, the document, and the matrix
# itself.  The hash travels with the table, so staleness can be established
# without a validator and without building anything.
inputs_hash() {
    LC_ALL=C cat "$PROJECT"/src/pdfua-letter.dtx "$PROJECT"/src/pdfua-letter.ins \
                 "$HERE"/conformance-letter.tex "$HERE"/conformance.sh 2>/dev/null |
    sha256sum | cut -d' ' -f1
}

case "${1:-}" in
    --hash)
        inputs_hash
        exit 0
        ;;
    --image)
        # The test image (docker/) is built FROM this, so the pin lives here
        # only.
        printf '%s\n' "$VERAPDF_IMAGE"
        exit 0
        ;;
    --check-stale)
        # Cheap: no docker, no LaTeX, no rebuild.  Meant for a pre-commit hook.
        want=$(inputs_hash)
        have=$(sed -n 's/^\\conformanceinputs{\(.*\)}$/\1/p' "$CONFORMANCE_TABLE" 2>/dev/null)
        [ "$want" = "$have" ] && exit 0
        echo "conformance: $CONFORMANCE_TABLE does not match the current sources" >&2
        exit 1
        ;;
esac

# Inside the test image veraPDF is the image's own, named by VERAPDF: the image
# is built FROM $VERAPDF_IMAGE, so it is the same validator and the table says
# the same thing either way.  Everywhere else it runs in that image.
#
# Through docker it runs as the calling user: the container only reads, and
# anything it does create in the mounted directory would otherwise belong to
# root and be undeletable by the build.  A home directory is named as well:
# without one the JVM resolves user.home to `?' and veraPDF writes its
# configuration to a directory of that name.
if [ -n "${VERAPDF:-}" ]; then
    verapdf() { HOME=${HOME:-/tmp} "$VERAPDF" "$@"; }
else
    command -v docker >/dev/null 2>&1 || {
        echo "conformance: docker is needed for veraPDF" >&2
        exit 1
    }
    verapdf() {
        docker run --rm --user "$(id -u):$(id -g)" \
            -e HOME=/tmp -e _JAVA_OPTIONS=-Duser.home=/tmp \
            -v "$PWD":/w -w /w "$VERAPDF_IMAGE" "$@"
    }
fi

# Every suite builds in a directory of its own, so the results keep existing
# next to each other and can be looked at afterwards.
OUT=$HERE/out
mkdir -p "$OUT"
cp "$HERE/conformance-letter.tex" "$OUT/"
python3 "$PROJECT/examples/make-signature.py" "$OUT/signature.png"
cd "$OUT"

TEXINPUTS="$PROJECT/tex:$TEXINPUTS"
TEXMFHOME="$PROJECT"
export TEXINPUTS TEXMFHOME

status=0
results=""
rows=""

for case in $CASES; do
    name=$(printf '%s\n' "$case" | cut -d'|' -f1)
    meta=$(printf '%s\n' "$case" | cut -d'|' -f2)
    checks=$(printf '%s\n' "$case" | cut -d'|' -f3)
    # printf and not echo: the sh of a Debian is dash, whose echo turns the
    # backslash of a preamble into an escape, and \PassOptionsToClass would
    # arrive as a form feed followed by assOptionsToClass.
    pre=$(printf '%s\n' "$case" | cut -d'|' -f4)
    job="conf-$name"

    echo "== $name: \\DocumentMetadata{$meta}"
    # Twice, always: tagpdf writes the structure tree through the .aux and
    # lastpage writes the page count the same way, so a single pass validates a
    # file that is a run behind.
    $COMPILER -jobname="$job" \
        "\\DocumentMetadata{$meta}$pre\\input{conformance-letter}" \
        >"$job.build.log" 2>&1 || true
    $COMPILER -jobname="$job" \
        "\\DocumentMetadata{$meta}$pre\\input{conformance-letter}" \
        >>"$job.build.log" 2>&1 || true

    if [ ! -f "$job.pdf" ]; then
        echo "   BUILD FAILED, see $OUT/$job.build.log"
        results="$results\n$name\t-\tBUILD FAILED"
        status=1
        continue
    fi

    for check in $(echo "$checks" | tr ',' ' '); do
        flavour=${check%%:*}
        expected=${check##*:}
        report=$(verapdf -f "$flavour" --format text -v "$job.pdf" 2>&1 || true)
        # The verdict is looked for rather than read off the first line: the JVM
        # announces _JAVA_OPTIONS on stderr before veraPDF says anything.
        verdict=$(echo "$report" | grep -Eo '^(PASS|FAIL)' | head -1)
        # Sorted: veraPDF does not report them in the same order everywhere,
        # and a table that changes while the verdicts do not would make
        # conformance-check cry wolf.
        rules=$(echo "$report" | sed -n 's/^  *FAIL \(.*\)$/\1/p' \
                | LC_ALL=C sort -u | tr '\n' ' ')

        case "$expected:$verdict" in
            pass:PASS|fail:FAIL|xfail:FAIL) outcome="ok" ;;
            xfail:PASS) outcome="XPASS (fixed? make it pass)" ; status=1 ;;
            *) outcome="UNEXPECTED" ; status=1 ;;
        esac
        printf '   %-4s expected %-5s got %-4s  %s\n' \
               "$flavour" "$expected" "$verdict" "$outcome"
        [ -n "$rules" ] && printf '        failed rules: %s\n' "$rules"
        results="$results\n$name\t$flavour\t$expected\t$verdict\t$outcome\t$rules"
        row=$(printf '\\conformancerow{%s}{%s}{%s}{%s}{%s}' \
                     "$name" "$flavour" "$expected" "$verdict" "$(echo $rules)")
        rows="$rows$row
"
    done
done

# The version of the validator belongs with the verdicts: another version is
# another measurement.
version=$(verapdf --version 2>/dev/null \
          | sed -n 's/.*veraPDF \([0-9.]*\).*/\1/p' | head -1)
# Written as macro calls rather than with a comment header: the manual reads
# this file from inside \DocInput, where % is an ignored character and not a
# comment character, so a comment here is typeset into the table.
{
    printf '%s\n' "\\conformancegenerated{test/conformance.sh}"
    printf '%s\n' "\\conformanceinputs{$(inputs_hash)}"
    printf '%s\n' "\\conformancevalidator{${version:-unknown}}{$VERAPDF_IMAGE}"
    printf '%s\n' "$rows" | sed '/^$/d'
} > "$CONFORMANCE_TABLE"
echo
echo "== wrote $CONFORMANCE_TABLE"

echo
echo "== summary"
printf '%b\n' "$results" | sed '/^$/d' | column -t -s "$(printf '\t')"
exit $status
