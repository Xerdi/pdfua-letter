# Envelopes measured with a ruler.
#
#   make check      fail if the envelope arithmetic drifts
#   make report     what the class worked out, from the log
#   make clean
#
# The arithmetic is three subtractions, which is exactly the kind of thing that
# is right once and then quietly wrong after an unrelated change. The assertions
# are in the document so the build fails rather than the letter.

include ../example.mk

all: din-envelope.pdf folded-once.pdf

din-envelope.pdf folded-once.pdf: ../ua-assert.tex

check: all
	@grep -h 'UA-CHECK' din-envelope.log folded-once.log
	@grep -h 'pdfua-letter Info' -A2 din-envelope.log folded-once.log | sed 's/^/     /'
	@echo "envelope: both windows work out where the ruler says"

report: all
	@grep -h 'pdfua-letter Info' -A3 din-envelope.log folded-once.log
