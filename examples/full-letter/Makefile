# The whole letter, and a check of what it delivers rather than of what it
# looks like.
#
#   make            compile
#   make check      fail if a part of the letter is missing from the reading
#                   order, or out of it            (run by `make test')
#   make report     print what assistive technology is given
#   make clean
#
# `check' leaves TeX because there is no way to assert a reading order from
# inside it: the order is a property of the file that comes out, not of the run
# that produced it. What it leaves TeX for is show-pdf-tags, which is part of
# TeX Live -- so the check needs nothing the compile did not already need. It
# does not shell out to veraPDF, which needs docker, and a check that needs
# docker is a check that gets skipped.

include ../example.mk

all: full-letter.pdf

# The skeleton this letter promises. Naming them here rather than letting the
# report infer them is the point: a class that stopped emitting the Aside for
# the sender's contact details would still produce a conformant letter, and
# this is what notices.
EXPECT := Sender,Sender contact,Return address,Recipient,Date line,References,Subject,Salutation,Closing,Signatory,Enclosures,Copies,Postscript

check: full-letter.pdf
	$(UACHECK) --expect="$(EXPECT)" $<

report: full-letter.pdf
	$(SHOWTAGS) --tree $<
