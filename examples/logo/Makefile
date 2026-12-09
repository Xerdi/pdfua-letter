# A brand mark in the topmatter.
#
#   make check      fail if the mark loses its alternative text, or if the
#                   sender does not follow it in the reading order
#   make report     the two structure trees
#   make clean
#
# Both arrangements produce a page anyone would accept. What they have to
# produce as well is a reading order that starts with the mark and then says
# who the letter is from -- and that is not on the page.
#
# The mark is example-image-16x10 from the mwe package, so these examples need
# nothing generated and nothing committed: it is already on every TeX Live.

include ../example.mk

all: logo-left.pdf logo-center.pdf

.PHONY: check
check: all
	@fail=0; \
	for case in logo-left logo-center; do \
	    if $(UACHECK) --expect="Sender,Sender contact,Return address,Recipient" \
	         $$case.pdf >/dev/null 2>&1; then \
	        echo "ok   $$case: mark tagged, sender in the reading order after it"; \
	    else \
	        echo "FAIL $$case:"; \
	        $(UACHECK) --expect="Sender,Sender contact,Return address,Recipient" \
	          $$case.pdf | tail -6; fail=1; \
	    fi; \
	done; \
	exit $$fail

report: all
	$(SHOWTAGS) --tree logo-left.pdf
	$(SHOWTAGS) --tree logo-center.pdf
