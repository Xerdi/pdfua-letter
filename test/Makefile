# The conformance matrix.
#
#   make conformance        build every case and validate it (needs docker)
#   make conformance-check  fail when the committed table no longer matches
#   make conformance-stale  fail when the sources changed since it was made
#   make clean
#
# None of this is part of `make test'. veraPDF runs in docker and takes
# minutes, so the table it writes is committed instead: a conformance claim
# nobody can reproduce is worth nothing, and one that only runs where docker is
# installed is one that stops being run.

TESTDIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

.PHONY: conformance conformance-check conformance-stale clean

conformance:
	$(TESTDIR)/conformance.sh

# Rebuilds and revalidates everything, then fails if the table changed. Takes
# minutes.
conformance-check:
	@cp $(TESTDIR)/conformance.tex $(TESTDIR)/conformance.tex.was
	@$(TESTDIR)/conformance.sh >/dev/null || { \
	    mv $(TESTDIR)/conformance.tex.was $(TESTDIR)/conformance.tex; \
	    echo "conformance: a case did not meet its expectation"; false; }
	@if diff -q $(TESTDIR)/conformance.tex.was $(TESTDIR)/conformance.tex >/dev/null; then \
	    rm -f $(TESTDIR)/conformance.tex.was; \
	    echo "conformance: the table still matches"; \
	else \
	    diff -u $(TESTDIR)/conformance.tex.was $(TESTDIR)/conformance.tex || true; \
	    rm -f $(TESTDIR)/conformance.tex.was; \
	    echo "conformance: the table changed; commit it if the change is intended"; \
	    false; \
	fi

# Costs a hash: no docker, no LaTeX, no rebuild. This is the one a pre-commit
# hook can afford.
conformance-stale:
	@$(TESTDIR)/conformance.sh --check-stale

clean:
	rm -rf $(TESTDIR)/out $(TESTDIR)/conformance.tex.was
