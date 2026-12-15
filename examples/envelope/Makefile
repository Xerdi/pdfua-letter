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

all: din-envelope.pdf folded-once.pdf us-no10-envelope.pdf no-window-edge.pdf

din-envelope.pdf folded-once.pdf us-no10-envelope.pdf no-window-edge.pdf: ../ua-assert.tex

# What the class has to say when width is given and window-edge is not.
EDGE_WARNING := width and side-slack need window-edge too

check: all
	@grep -h 'UA-CHECK' din-envelope.log folded-once.log us-no10-envelope.log
	@grep -h 'pdfua-letter Info' -A2 din-envelope.log folded-once.log us-no10-envelope.log | sed 's/^/     /'
	@grep -qF '$(EDGE_WARNING)' no-window-edge.log || { \
	    echo "FAIL no-window-edge: width without window-edge was ignored in silence"; \
	    exit 1; }
	@echo "ok   no-window-edge: width without window-edge is warned about"
	@for log in din-envelope folded-once us-no10-envelope; do \
	    if grep -qF '$(EDGE_WARNING)' $$log.log; then \
	        echo "FAIL $$log: warned about window-edge for no reason"; exit 1; \
	    fi; \
	done
	@echo "envelope: every window works out where its envelope puts it"

report: all
	@grep -h 'pdfua-letter Info' -A3 din-envelope.log folded-once.log us-no10-envelope.log
