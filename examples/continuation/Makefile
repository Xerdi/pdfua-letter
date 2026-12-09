# A two-page letter with a signature graphic.
#
#   make check      fail if the running head leaks into the reading order, or
#                   if the signature has no accessible name
#   make report     print the reading order
#   make clean

EXTRA_CLEAN := signature.png

include ../example.mk

all: continuation.pdf

continuation.pdf: signature.png

signature.png:
	$(PYTHON) ../make-signature.py $@

# The head carries the subject, so the subject appears twice on page two: once
# as the H1 that belongs to the letter and once as furniture that does not.
# The report prints the tree; this asserts that only one of them is in it.
check: continuation.pdf
	$(UACHECK) \
	    --expect="Sender,Recipient,Subject,Salutation,Closing,Signatory,Enclosures" \
	    continuation.pdf
	@count=$$($(SHOWTAGS) --tree continuation.pdf \
	    | grep -c 'Findings of the annual review'); \
	if [ "$$count" -eq 1 ]; then \
	    echo "ok   the running head is an artifact, not content"; \
	else \
	    echo "FAIL the subject appears $$count times in the reading order;"; \
	    echo "     the running head is being tagged as content"; \
	    exit 1; \
	fi

report: continuation.pdf
	$(SHOWTAGS) --tree continuation.pdf
