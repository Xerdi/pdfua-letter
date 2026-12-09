# The addressee in capitals, and what a reader gets instead.
#
#   make check      fail if the class's capitals lose their /ActualText, or if
#                   the check that would notice has stopped noticing
#   make report     the two structure trees, side by side
#   make clean
#
# Two documents that produce the same page. The whole difference is in the
# file, which is the reason this example exists rather than a screenshot.

include ../example.mk

all: tagged-caps.pdf bare-caps.pdf

.PHONY: check
check: all
	@fail=0; \
	if $(UACHECK) --expect="Recipient" tagged-caps.pdf >/dev/null 2>&1; then \
	    echo "ok   tagged-caps: capitals on the page, the name in /ActualText"; \
	else \
	    echo "FAIL tagged-caps: the class's capitals have no /ActualText"; \
	    $(UACHECK) --expect="Recipient" tagged-caps.pdf | tail -5; fail=1; \
	fi; \
	if $(UACHECK) bare-caps.pdf >/dev/null 2>&1; then \
	    echo "FAIL bare-caps: capitals with no /ActualText went unreported,"; \
	    echo "     so the check has stopped checking"; fail=1; \
	else \
	    echo "ok   bare-caps: reported, which is what keeps the first case honest"; \
	fi; \
	exit $$fail

report: all
	$(SHOWTAGS) --tree tagged-caps.pdf
	$(SHOWTAGS) --tree bare-caps.pdf
