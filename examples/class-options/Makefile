# Class options -- the properties a clean compile does not show.
#
#   make            compile every case
#   make check      a wrong paper, font size or class key fails the build
#   make clean
#
# Each document asserts its own result and raises a TeX error when the
# assertion fails, which sets a nonzero exit status even under
# --interaction=nonstopmode. So there is nothing to shell out to here: no
# pdfinfo, no python, no docker.
#
# Why this example exists. A bare \LoadClass drops the option list a document
# passed, so \documentclass[a4paper,12pt] becomes a 10pt US Letter document
# with nothing in the log to say so -- the core package is loaded with the
# global option list and consumes what is left, so the options never turn up
# as unused. The failure is invisible twice over, because every PDF already on
# disk keeps the paper it was built with: a PDF is only wrong once it is
# rebuilt.

include ../example.mk

CASES := $(basename $(wildcard *.tex))
PDFS  := $(addsuffix .pdf,$(CASES))

all: $(PDFS)

$(PDFS): ../ua-assert.tex

# The assertions fire during the compile, so `check' is `all' plus a report of
# what was asserted. Grepping the logs is for the reader; the exit status
# already came from lualatex.
#
# On failure the failed assertion is printed before the tail of the log. A
# blind `tail' is the wrong way round: the assertion fires early and the last
# forty lines of a LuaTeX log are memory statistics, so the one line that says
# what went wrong is the one line that scrolls away.
check: $(PDFS)
	@grep -h 'UA-CHECK' $(addsuffix .log,$(CASES))
	@echo "class-options: $(words $(CASES)) cases passed"
