# Test image for pdfua-letter: veraPDF with a minimal TeX Live on top.
#
# It is built FROM the veraPDF image the conformance matrix is measured with,
# pinned by the same digest, so a matrix measured in here is the same
# measurement as one measured through docker on a desktop: same validator,
# same JVM.  `make docker-image' passes the digest from test/conformance.sh,
# which is where it is pinned; there is no second copy to keep in step.
#
# That image is Alpine, so TeX Live gets its musl binaries.
#
#   make docker-image     build it (tagged with a hash of this directory)
#   make docker-test      make test, make conformance-check and make doc in it

ARG VERAPDF_IMAGE
FROM ${VERAPDF_IMAGE}
ARG VERAPDF_IMAGE

USER root

# perl for install-tl, tlmgr and latexmk; poppler-utils for the pdftotext,
# pdftoppm and pdfinfo the example checks call; python3 for test/ua-check and
# the signature the examples draw, nothing outside the standard library;
# util-linux-misc for the column that lays out the conformance summary; git
# for the git describe that names the CTAN tarball after its tag.
RUN apk add --no-cache bash curl fontconfig git make perl poppler-utils \
        python3 tar util-linux-misc xz

ENV PATH=/opt/texlive/bin/x86_64-linuxmusl:$PATH \
    LANG=C.UTF-8 \
    VERAPDF=/opt/verapdf/verapdf \
    VERAPDF_IMAGE=${VERAPDF_IMAGE}

# TeX Live comes last, so a rebuild for new packages keeps the layer above.
# Changing TL_REFRESH (e.g. to the month) reinstalls it with current packages.
# Xerdi's own mirror is http://tl-mirror.lwd.xerdi.nl/texlive/tlnet.
ARG TL_REPOSITORY=https://mirror.ctan.org/systems/texlive/tlnet
ARG TL_REFRESH=

COPY texlive.profile install-texlive.sh texlive.packages /tmp/

RUN echo "TeX Live refresh: ${TL_REFRESH:-none}" \
 && sh /tmp/install-texlive.sh "$TL_REPOSITORY" \
        $(sed 's/#.*//' /tmp/texlive.packages) \
 && rm /tmp/install-texlive.sh /tmp/texlive.profile /tmp/texlive.packages \
 && tlmgr option repository https://mirror.ctan.org/systems/texlive/tlnet

# The repository is mounted here and the tests run as the calling user, so
# nothing they write belongs to root.  HOME is for luaotfload's font cache and
# veraPDF's configuration, both of which want somewhere writable.
ENV HOME=/tmp
WORKDIR /work
ENTRYPOINT []
CMD ["make", "test"]
