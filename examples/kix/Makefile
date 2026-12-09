# The KIX code.
#
#   make check      fail if the bars are not what the encoding says
#   make clean
#
# The assertions fire during the compile, so `check' is `all' plus a report of
# what was asserted; the exit status already came from lualatex.

include ../example.mk

all: kix.pdf

kix.pdf: ../ua-assert.tex

check: kix.pdf
	@grep -h 'UA-CHECK' kix.log
	@echo "kix: bars match the encoding"
