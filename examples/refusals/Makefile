# The cases that have to fail, and the one that has to survive failing.
#
#   make check      fail unless each refusal fires, with its own message
#   make clean
#
# A class that refuses is only as good as the proof that it refuses. These are
# not examples of use; they are the other half of the guarantee, and they are
# checked by exit status and by message, because an error for the wrong reason
# is not the error that was promised.


EXTRA_CLEAN := signature.png

include ../example.mk

# case : the string the message has to contain
REFUSALS := no-metadata no-title no-alt old-tagpdf

all: check

# The stand-in signature is generated, not committed: see make-signature.py.
signature.png:
	$(PYTHON) ../make-signature.py $@

no-alt.log: signature.png

.PHONY: check
check: signature.png
	@fail=0; \
	for case in $(REFUSALS); do \
	    lualatex --interaction=nonstopmode $$case.tex >/dev/null 2>&1; \
	    status=$$?; \
	    if [ $$status -eq 0 ]; then \
	        echo "FAIL $$case: compiled cleanly, but the class had to refuse"; \
	        fail=1; continue; \
	    fi; \
	    if ! grep -qF "$$(cat $$case.expected)" $$case.log; then \
	        echo "FAIL $$case: refused, but not for the promised reason"; \
	        echo "  wanted: $$(cat $$case.expected)"; \
	        grep -m3 '^! Class pdfua-letter Error' -A2 $$case.log | sed 's/^/  /'; \
	        fail=1; continue; \
	    fi; \
	    echo "ok   $$case: refused with \"$$(cat $$case.expected)\""; \
	done; \
	lualatex --interaction=nonstopmode lenient.tex >/dev/null 2>&1 || { \
	    echo "FAIL lenient: strict=false still failed the build"; fail=1; }; \
	if [ -f lenient.pdf ]; then \
	    echo "ok   lenient: strict=false produced an untagged letter"; \
	else \
	    echo "FAIL lenient: strict=false produced no PDF"; fail=1; \
	fi; \
	exit $$fail

