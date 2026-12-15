# pdfua-letter

A LaTeX document class for business letters whose target conformance is
**PDF/UA-2** (ISO 14289-2:2024).

Source, examples and test suite: <https://github.com/Xerdi/pdfua-letter>

```latex
\DocumentMetadata{lang=en,pdfversion=2.0,pdfstandard=ua-2,tagging=on}
\documentclass{pdfua-letter}

\sendername{Example Works}
\senderaddress{Straatweg 1\\7500 AA Enschede}
\returnaddress{Straatweg 1, 7500 AA Enschede}
\recipient{Acme B.V.\\Attn. A. Example\\Postbus 1\\1000 AA Amsterdam}
\kixcode{1000AA1}
\place{Enschede}
\subject{Renewal of the maintenance agreement}
\signature{E. Nijenhuis\\Director}

\begin{document}
\opening{Dear Ms Example,}

The agreement we signed last year runs to the end of this quarter.

\closing{Kind regards,}
\encl{Draft agreement}
\end{document}
```

## What it is for

A letter is the one document where the visual arrangement and the reading order
disagree by construction. The date sits beside the address, the sender block
sits above content it does not belong to, and the page is laid out for a window
envelope rather than for a reader. None of that reaches the structure tree on
its own: a tagged PDF records the order in which structure elements were
opened, not the order in which ink landed on the page.

`pdfua-letter` emits the letter's furniture — sender block, return address,
recipient address, date line, reference fields, subject, salutation, closing,
signature, enclosures — as named structure elements in reading order, and
refuses to typeset a letter whose document cannot carry the claim.

The address field follows the Dutch and German convention: the return address
on one line at the top, a thin rule, then the addressee, the whole field set to
85 mm so it fits an envelope window. The return line is measured, because one
that wraps takes the line the addressee needed and pushes the address out of
the window — a defect that shows up in the post room rather than in the log.

It does not wrap `scrlttr2`. KOMA-Script says why itself, once per run, when a
document activates tagging:

```
Package scrlttr2 Warning: Activated tagging detected but not supported!
```

The letter still comes out, and it still looks right, which is the failure mode
this class exists to avoid.

## What it refuses

Tagging is turned on by `\DocumentMetadata`, which has to be the first line of
the file and is therefore out of reach of any class. `pdfua-letter` checks that
you wrote it and stops if you did not. It also stops when the document has no
title, because PDF/UA-2 requires a `dc:title` in the XMP metadata and a letter
has no `\maketitle` to supply one — it fills that from `\subject`.

`strict=false` turns every refusal into a warning and produces an honest
untagged letter instead.

## Envelopes

Where a letter folds is a property of the envelope, not of the letter, so
`foldmarks` names an envelope family rather than being a boolean.

| envelope | mm | takes an A4 | option |
|---|---|---|---|
| DL, EA5/6 | 220 × 110 | folded in three | `foldmarks=din` (105, 210 mm) |
| C6/C5 (DL+) | 229 × 114 | folded in three | `foldmarks=din` |
| EA5, C5 | 220 × 156, 229 × 162 | folded once | `foldmarks=half` (148.5 mm) |
| EC5, EB5 | 240 × 170, 262 × 185 | folded once | `foldmarks=half` |
| EA4, C4 | 312 × 220, 324 × 229 | flat | `foldmarks=false` |

`din` and `thirds` are both three-panel folds and are not interchangeable: DIN
leaves panels of 105/105/87 mm, `thirds` three of 99 mm. With three equal
panels the bottom flap reaches the top crease, and in a measured DL envelope
(`examples/envelope`) that letter jammed; the 87 mm bottom panel of the DIN
fold stays clear of it, and the 105 mm panel still fits a 110 mm envelope.
`thirds` is there for an envelope that wants three equal panels.
`\pdfualetterfoldmarks{100mm,200mm}` takes the distances directly.

`thirds` and `half` are fractions of the paper, so with `letterpaper` they
fold US Letter at 93.1/186.3 and 139.7 mm. `din` stays at 105/210 mm, which
DIN 5008 gives for A4 only, and warns on other paper; bare `foldmarks` means
`din` on A4 and `thirds` on anything else. The window and header keep their
DIN 5008 places on any paper, so give an American window envelope to
`\pdfualetterenvelope`: `examples/envelope/us-no10-envelope.tex` does that for a
No. 10 envelope, from a product sheet rather than a ruler, since its window has
no standard place.

### A fixed header, a free body

The header — topmatter, window, aside, date line — is measured from the paper
and not from the text block: `\pdfualetterheaderleft` (25 mm),
`\pdfualetterheaderright` (20 mm), `\pdfualetterheadertop` (20 mm) and
`\pdfualetterheaderwidth` (the paper less the first two).

Those are the class's own `geometry` margins, so a letter that leaves
`geometry` alone has a header and a body that line up exactly. Being measured
from the paper is about what happens when the body's margins are *changed*; it
is no reason for the two to disagree when they are not.

So `geometry` belongs to the body. Change `left`, `right` or `top` and the
letter moves while the address stays in the window, which is the arrangement
the envelope cares about and the one thing about the page it has an opinion on.
`examples/window/geometry.tex` is the proof letter with its margins changed,
and the check compares where the addressee came out in the two files. It runs
onto a second page on purpose: a header placed by shifting things relative to
the text block would keep shifting them on every page after, and a letter whose
second page is indented differently from its first is one nobody proof-reads
twice. The check reads both pages back out and compares where the body starts
on each.

### The envelope window

```latex
\documentclass[proof]{pdfua-letter}
```

draws six boxes with their measurements beside them — the envelope window in
blue, the address field inside it in red, the topmatter in green, the aside in
orange, a grey frame around the whole header and a paler one around the text
block `geometry` gave the body — plus a tick at `\pdfualetterwindowtop`. The last
is the one rectangle on the sheet the class did not choose, and the one the
header is deliberately not measured against.

Rulers run across the edges of the window, in millimetres from the left and top
edge of the paper. Print the proof at 100 %, fold it, put it in the envelope,
push it into the lower left corner and then into the upper right one, and read
both times where the left and the upper edge of the window fall. The left edge
moved by `side-slack`, the upper edge by `slack`: give both to
`\pdfualetterenvelope`.

Every example is built with it on, so what each one demonstrates can be seen
rather than read about. The exceptions are the refusals, which are about
failing to compile at all. With `window=false` the window,
its tick and the rulers are left out, because there is no window to draw; the other three
boxes are where they always were. Print it and hold it against
an envelope.

The class can tell you the address field is 3.7 mm too tall. It cannot tell you
whether the window it measured against is the window on *your* envelopes;
window sizes and positions are a manufacturer's business. So the option draws
what the class assumes and lets a sheet of paper settle it. Everything it draws
is a `Page` artifact, so the proof is still a conformant PDF/UA-2 letter and
`examples/window` checks that it is. (It is not called `layout` because
`geometry` has an option by that name and class options are global.)

`window=left` (the default), `window=right` or `window=false`. It says where
the address sits and what it is measured against, not how wide an address is:
the field is `\pdfualetteraddresswidth` either way, because a letter that is not
going in a window envelope still has a four-line address and no reason to set
it across the whole text width. Dutch window
envelopes come both ways round, and a letter built for the wrong side looks
entirely correct until it is in the envelope — `examples/window` has a proof
sheet for each.

### A brand mark

```latex
\pdfualetterlogo[Example Works logo]{logo}
```

`examples/logo/` uses `example-image-16x10` from the `mwe` package, so it needs
nothing generated and nothing committed.

Setting one changes what goes where. A logo and a postal address are not
alternatives for the same slot — the mark is what the letter is *from*, the
address is how to reach it — so a mark in the topmatter does not replace the
address, it displaces it:

| | topmatter | aside |
|---|---|---|
| no logo | name, address | contact lines |
| logo | the mark | name, address, contact lines |

With `topmatter=center` the same rule holds; the mark takes the full width and
the sender runs down the aside from under it. The alternative text is not optional: a logo is the
*first* thing in the reading order, so without it a reader's first encounter
with the letter is an unnamed picture.

### The sender block

`topmatter=left` (the default) sets the sender's name and address in the column
above the window, with the aside starting level with it. `topmatter=center`
gives them the full width and starts the aside below them.

The aside is **not** a second column of the letterhead. It is the column beside
the *window*, running down the side of the page the address does not use — the
DIN 5008 information block. Its width is what `\pdfualetterwindowwidth` leaves,
and the topmatter above the window is the other side of that split.
`topmatter` chooses where the aside begins, not how wide it is — and so does
`window`. The aside is level with the topmatter only when the two are in
different columns, which is the default arrangement and nothing else: a centred
topmatter spans both, and `window=right` leaves the sender and the aside
sharing the free left-hand column, so the aside follows underneath the sender
and to the left of the addressee.

The aside is set `\raggedright` — left, even when the column is the right-hand
one. It is a column and not a right-hand margin note: a line too long for
`\pdfualetterasidewidth` wraps in it, and a wrapped line set `\raggedleft` is read
from a ragged left edge, which is the one edge a reader's eye returns to.
`\pdfualetterasidealign` is the knob if you want the block hanging off the right
margin instead.

The date and the reference fields get the width that is free where they are:
the header, unless the aside is still beside them. The aside is an overlay, so
it is not something the date can be set around — right-aligned across the whole
header it lands on top of the contact details of any letterhead with more than
a few lines. Always using the window's column instead would cost the date its
place at the margin on every letter, for a collision most of them do not have,
so it is measured.

An overlay costs the vertical flow nothing, which is also how it can reach
silently into the letter — so the class measures how far down it got and warns
when it passes the header.

`\pdfualetterasidemargin` is how far the aside stops from the paper's edge. Unset,
it is the header's own margin on the side the aside is on — which is not one
number, since the header is 25 mm in from the left and 20 mm in from the right
— so the column is flush with the header frame whichever side `window` puts it
on. It is measured from the paper and not from the header frame — so it can be set
to the margin the printer imposes rather than the one the letter uses:
`\setlength\pdfualetterasidemargin{5mm}` runs the column out to about as far as
most printers will put ink. Nothing else moves for it: not `geometry`, not the
first page, and nothing positioned by hand.
`examples/window/aside-edge.tex` is that letter, and the check reads the
column's left edge back out of the shipped page — the arithmetic that placed it
is not evidence that it landed there.

The column reaching the edge is not the same as the text reaching it: the aside
is set `\raggedright`, so a 55 mm column whose longest line is 45 mm stops
10 mm short of its own right edge. Narrow the column or set
`\pdfualetterasidealign` to `\raggedleft` if the ink is what has to reach.

It wraps at `\pdfualetterasidewidth` and is no wider than it has to be — two
different widths, and the box is set to the smaller: the widest line it holds,
or the column. A block of short lines is as narrow as its longest one and sits
against the margin with its text still set from the left; a line longer than
the column wraps in it.

`\pdfualetterasidewidth` is capped at that room; its default is `\maxdimen` — not
a width, but *as wide as there is room for, and then as narrow as the content
allows*. Give it a width instead and that width is used exactly, which is what
prose in the aside needs: something has to decide where the lines break, and
the content cannot. An exact width wider than the room beside the window is
honoured and reported rather than silently capped. The cap applies with
`window=false` too, because the column split is a property of the page, not of
whether an envelope shows anything through it.

The topmatter zone is as tall as the space above the window, so its height
follows `\pdfualetterwindowtop` rather than being a length of its own. The aside
is placed as an overlay and costs that zone nothing, however long the contact
details are.

### Measuring your own envelope

90 × 45 mm is a convention, not a measurement of anything you own. Give the
class the envelope instead:

```latex
\pdfualetterenvelope{
    height        = 110mm,   % the envelope's short side
    width         = 219mm,   % the envelope's long side
    window-top    = 52mm,    % or window-bottom
    window-edge   = 18mm,    % from the side the window is on
    window-height = 35mm,
    slack         = 2mm,     % how far the letter can rise
}
```

It does the one piece of arithmetic that is easy to get wrong by hand. An A4
folded at the DIN marks leaves a 105 mm panel; the envelope is 110 mm; a letter
resting on the bottom therefore sits 5 mm below the envelope's top edge, so the
window shows the page from **47 mm to 82 mm** down. The model is one sentence,
and it is the part to disagree with rather than the arithmetic: *the letter is folded at the first fold mark, the top panel
faces the window, and it rests on the bottom of the envelope.*

Across the page a letter does not stay put: 219 mm of envelope round 210 mm of
paper gives it 9 mm of play. The class works with the part of the window that
shows the page wherever the letter lies, starts the address field 2 mm inside
it and narrows the field to fit, so no line loses its first letters. If a real
envelope allows less play, `side-slack` gives it as measured. Down the page the
letter rests on its seat, and `slack` is how far it can move up from there.
Leave out `window-edge` and nothing moves across the page, so `width` or
`side-slack` without it is warned about. In this envelope
the letter rose about 2 mm, so `\pdfualetterwindowtop` comes out at 49 mm and
the window the address is fitted to is 33 mm tall.

That the resting position lands at 47 mm, within two millimetres of the DIN 5008
convention of 45 mm, is the check on that model rather than a coincidence. The class reports what the window
covers in the log, and warns if it works out above the letterhead — which
means the window was measured from the other edge.

That envelope also shows how much the 45 mm default flatters a letter: in the
part of the real window that shows the address wherever the letter lies, the
example has 0.4 mm to spare, not 12.4.

The default window is 90 × 45 mm. The class measures the whole address field — return
address, rule, addressee and KIX code together — and warns, in millimetres,
when it is taller than the window:

```
Class pdfua-letter Warning: The address field is 45.5mm tall, which is
(pdfua-letter)              4.5mm
(pdfua-letter)              more than it has room for: the window is
(pdfua-letter)              45mm less
(pdfua-letter)              2mm of margin at each edge.
(pdfua-letter)              Shorten the address, drop a line from the return
(pdfua-letter)              address, or lower \pdfualetterwindowinset on input
line 17.
```

That is a necessary condition, not a sufficient one — where the window sits
depends on the fold and the envelope — but a field one line too tall looks
exactly like one that fits, right up to the moment the letter is in the
envelope.

A return address needs no company name: a street and a postcode are what it is
for, and the sender is already on the letter. That is usually the difference
between a line that fits and one that wraps, so the warning says so.

### Capitals, and what a reader gets instead

The addressee is set in capitals, which the postal reading machines prefer.
In a tagged PDF that is not only a decision about ink: `\MakeUppercase` changes
the characters in the file, and a screen reader that meets a word in capitals
may spell it out — *A, C, M, E*.

So the class sets the capitals on the page and the line as it was written in
`/ActualText`, which assistive technology reads instead of the glyphs:

```xml
<P actualtext="Acme B.V.">ACME B.V.</P>
```

`caps=false` turns it off. `examples/capitals` is the pair that keeps this
honest: two documents that produce the same page, one of which `ua-check` has
to report.

The letterhead, return address and addressee are set in `\pdfualetteraddressfont`,
`\sffamily` by default. The return address is set smaller again
(`\pdfualetterreturnfont`, `\footnotesize`): it is the one line in the field that
is not for the postman, and setting it small buys the two things the field is
short of — a millimetre of height and the width that keeps it on one line. The
addressee is `\pdfualetterrecipientfont`, `\small`; it does not go smaller than
that on its own, because it is the line the reading machines care about.

The address field is set to the height of the window, so one of the three gaps
inside it has to be rubber. Which one decides where the slack goes, and that is
settled by their order of infinity, not their size: `\pdfualetterreturnsep` (3 mm),
`\pdfualetterkixgap` (`5pt plus 1fil`) and `\pdfualetterfieldfill` (`0pt plus 1fill`,
after the KIX code).

| to get | make stretch |
|---|---|
| everything at the top of the window | `\pdfualetterfieldfill` |
| everything at the bottom | `\pdfualetterreturnsep` |
| the return address up, the rest down | both |

As shipped only `\pdfualetterfieldfill` stretches, so the whole block sits at the
top of the window at its natural height and the slack is underneath it. That is
what makes a letter survive being wrong about the window: a field laid out for
the 45 mm default comes to under 29 mm of content, KIX code included, and
29 mm from the top of a 45 mm window is still inside a 35 mm one — so the same
letter goes in the envelope that was measured and the one that was guessed.

The `fil` on `\pdfualetterkixgap` gets nothing while a `fill` is present, which is
the point of it: it keeps the barcode against the address rather than giving it
a share of the space. `\pdfualetterfieldfill` is also what keeps the box fillable
at all — a letter with neither a return address nor a KIX code has neither of
the other two gaps, and a `\vtop to` with nothing to stretch is an *Underfull
\vbox* and a field that does not reach the bottom of the window it was set to.

With `window=false` there is no fixed height to stretch into and the natural
5 mm and 5 pt are what you get.

### Nothing important lands on a fold

The rule is that the crease must not fall on the subject or the salutation, and
*then* the subject goes below the first fold, at `\pdfualetterfoldclearance`
(3 mm). A letter is folded by whoever posts it, and a crease through the
subject line is the one crease a reader cannot work around.

Stating it the other way round — the subject always goes below the first fold —
costs a whole page on a letter folded in two: that crease is at 148.5 mm, in
the middle of the body where nothing can be done about it, and moving the
subject down to meet it would leave the top half of the page empty for a fold
it was never going to touch. A letter folded in three creases at 99 or 105 mm,
which is exactly where a subject and a salutation fall, so those move below it
and the crease lands in the white space that is left.

The fold positions exist whether or not a mark is printed for them, so
`foldmarks` decides only whether they are drawn. `foldmarks=none` clears them
and `foldsafe=false` keeps them and stops the class moving anything; both are
for a letter that is not folded.

A fourth mark, 6 mm long against the fold marks' 4 mm, sits halfway down the
paper (148.5 mm on A4). That is DIN 676's *Lochmarke*: the mark you line a
perforator up with so the holes come out centred, and it is drawn whatever the
letter is folded like. Halfway down is also where a letter folded in two
creases, so there it lands on the crease —
with `foldmarks=half` the 4 mm fold mark is drawn inside it and nothing of it
shows. They are the same line on the paper for two unrelated reasons, and the
longer one wins.

They are drawn on the first page only. The sheets are folded as one stack, so
there is one crease to mark and one sheet it can be marked on: the one facing
whoever folds it. On page two the same rule is ink in the margin of a sheet
nobody folds by. Fold marks are rules rather than text, so neither `pdftotext`
nor `show-pdf-tags` can see them — `examples/window` renders both pages of
`geometry.pdf` and counts the ink in the strip of margin they live in, between
90 mm and 210 mm so that the proof's own tick at `\pdfualetterwindowtop` cannot
stand in for a fold mark that was never drawn.

This is where the shipped defaults argue with each other, and the class says so
rather than picking a winner. A 45 mm window at 45 mm from the top ends at
90 mm; the DIN fold is at 105 mm; that leaves 15 mm for a date line and the
reference fields, and two reference fields do not fit in it. The 45 mm window
height is the one number in that sentence with nothing measured behind it — the
real envelope in `examples/envelope` has a 35 mm window, and with that the same
letter fits.

### The KIX code

`\kixcode{6525AJ127XE2X08}` draws the customer barcode of PostNL, the Dutch
postal operator: a row of four-state bars under the address. It is the postcode
without its space, the house number, and any addition separated by `X`. Drawn
with `\rule`, so no barcode font is needed and nothing is embedded; marked as a
`Page` artifact, because it repeats the address for a sorting machine rather
than for a reader.

The encoding table was transcribed from two implementations in TeX Live —
`kix.sty` (Stoks, 1998) and BWIPP's `kix` encoder in `pst-barcode.pro` — and
compared character by character; they agree on all thirty-six. A barcode is the
one thing on a letter nobody proof-reads, and KIX has no checksum, so
`examples/kix` checks both the design invariant (every character is two bars up
and two down) and one full code against a pattern derived from BWIPP's numbers.

The window itself is not standardised. `\pdfualetterwindowtop` (45 mm) and
`\pdfualetteraddresswidth` (85 mm) default to DIN 5008 form B; that is a
convention, not a measurement of your envelopes. Print one, fold it, hold it
against the envelope.

### The second page

A letter that runs over gets a running head: the subject on the left, *Page 2
of 3* on the right. It is a `Pagination` artifact, so it is not in the
structure tree at all — a reader who is being read to hears the subject once,
where it was written, and not again at the top of every page with the page
number in the middle of a sentence.

On the page it has the opposite problem. The head is a line of the letter's own
prose, in the letter's own font, at the top of a page of prose, and it reads as
the continuation of the sentence that broke over the page. So the class draws a
rule under it, `\pdfualetterheadrulesep` (1 mm) below the baseline and
`\pdfualetterheadrulewidth` (0.4 pt) thick. The rule is `\llap`ped and raised in a
box of no height, so it costs the head neither width nor height and nothing
below it moves. Setting `\pdfualetterheadrulewidth` to zero is how you lose it:
TeX does not ship a rule with no height, so there is nothing else to switch
off.

## Requirements

- LuaLaTeX. The class loads `fontspec`, which needs XeTeX or LuaTeX, and of
  those only LuaTeX gets interword spaces from `tagpdf`: under XeTeX the words
  of a paragraph reach a reader without the spaces between them.
- TeX Live 2026, LaTeX 2026-06-01 or later. `tagging=on` is older than that,
  but 2026-06-01 is the kernel the conformance matrix was measured on, and the
  class asks for it rather than for one nobody validated.
- `geometry`, `graphicx`, `fontspec`, `lastpage`, `hyperref`.
- For a letter that also claims PDF/A: tagpdf 1.0j (2026-11-15) or later. An
  older tagpdf embeds CSS files PDF/A forbids, and the class stops with it.

## Installing

TeX Live and MiKTeX install the class from CTAN. By hand, run

```bash
luatex pdfua-letter.ins
```

which writes `pdfua-letter.cls`, and put that where TeX looks for classes, e.g.
`TEXMFHOME/tex/lualatex/pdfua-letter/`. `pdfua-letter.pdf` is the manual.

The CTAN bundle holds the source, the manual and this README. The examples,
the test suite and the conformance harness that the sections below refer to
are in the source repository, <https://github.com/Xerdi/pdfua-letter>.

## Building

From the source repository:

```bash
make generate      # write tex/pdfua-letter.cls from src/pdfua-letter.dtx
make doc           # build doc/pdfua-letter.pdf, the class manual
make test          # compile every example and run its check
make conformance   # validate the matrix with veraPDF (needs docker)
make package       # a CTAN tarball
make docker-test   # test, conformance-check and doc in the test image
```

`tex/pdfua-letter.cls` is generated and gitignored. Edit `src/pdfua-letter.dtx`.

### In docker

`make docker-test` needs docker and nothing else: no TeX Live, no Python. It
runs `make test conformance-check doc` in an image built from `docker/`, which
is the pinned veraPDF image with a minimal TeX Live on top, so the matrix is
measured with the same validator as on a desktop. `DOCKER_TARGETS` picks other
targets, e.g. `make docker-test DOCKER_TARGETS=test`.

The image is tagged with a hash of `docker/` and only built when that tag is
missing. To add a TeX Live package, add a line to `docker/texlive.packages`;
the next `make docker-test` builds a new image with it. `TL_REPOSITORY`
chooses the mirror.

## Tuning a layout

```bash
make -C examples/envelope WATCH=1 WATCH_DOC=din-envelope
```

`latexmk --pvc`: change a length, save, look. `VIEW=none` watches without
opening a viewer.

It watches the class source, not just the class. `tex/pdfua-letter.cls` is
generated, so editing `src/pdfua-letter.dtx` changes nothing latexmk is looking
at — `examples/latexmkrc` puts the `.dtx` into the dependency list and
regenerates the class before each run, so a change to the source wakes the
watch and the letter that comes out is built with it.

## Checking a letter

Nothing this class delivers is visible in the letter it produces, so
*it compiled* proves nothing. Three ways of proving something:

```bash
# Read the structure tree by eye. Ships with TeX Live.
show-pdf-tags --tree examples/full-letter/full-letter.pdf

# Assert it in a build. Needs show-pdf-tags and a python3, nothing else.
test/ua-check --expect="Recipient,Subject,Closing,Signatory" letter.pdf

# Validate it. Needs docker.
make conformance
```

`ua-check` fails on an empty `dc:title`, a `Figure` without alternative text, a
heading level skipped, a labelled list without a `ListNumbering` attribute,
text set in capitals with no `/ActualText` to read instead, and anything in the
tree outside `Document`. It also fails on the one thing no
validator can judge: whether the letter's parts are in the order a letter's
parts belong in. Nothing in ISO 14289-2 knows what a letter is, so `--expect`
states the skeleton and the class names its structure elements so that it can
be stated.

## The conformance matrix

Measured with veraPDF 1.30.2, pinned by image digest, on a letter carrying one
of every construct the class can emit. The table lives in
`test/conformance.tex` and is reproduced in the manual.

| case | flavour | expected | got |
|---|---|---|---|
| `ua2` | ua2 | pass | PASS |
| `a4` | 4 | pass | PASS |
| `a4f-ua2` | 4f, ua2 | pass | PASS |
| `ua1` | ua1 | pass | PASS |
| `untagged` | ua2 | fail | FAIL |

`a4` needs tagpdf 1.0j (2026-11-15) or later. An older tagpdf hangs two CSS
style-hint files on the catalog as associated files, and every A-standard
requires an embedded file to be a PDF/A itself, so the letter fails on rule
6.9-3. The class checks the version when a PDF/A standard is declared and
stops with an older one.

`untagged` is the negative control. A matrix of passes says only that veraPDF
was run, not that it was listening.

## Layout

The examples in `examples/` are the documentation that runs:

| directory | what it proves |
|---|---|
| `minimal/` | the plain compile path, with no check of its own |
| `full-letter/` | every part of the furniture, in the right reading order |
| `continuation/` | a two-page letter: the running head is an artifact, the signature has alternative text |
| `kix/` | the KIX barcode encodes to the bars the standard says, checked two ways |
| `logo/` | a brand mark displaces the sender into the aside, and keeps its alternative text |
| `envelope/` | two envelopes measured with a ruler, and the arithmetic asserted |
| `window/` | the address field measured against the window in both directions, the proof stays conformant, the body moves without the header, the fold marks stay on page one, and the aside reaches the printer's margin |
| `capitals/` | the addressee's capitals carry `/ActualText`, with a negative control |
| `class-options/` | paper size, font size, class keys and fold-mark presets all arrive where they belong |
| `refusals/` | each refusal fires, with its own message — and `strict=false` still produces a letter |

## Licence

LPPL 1.3c or later. See `LICENSE.txt`.
