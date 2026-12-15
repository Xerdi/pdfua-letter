# The envelope window, which is 90 x 45 mm and is not on the page.
#
#   make check      fail if a field that fits warns, or one that does not is
#                   silent
#   make clean
#
# Both directions matter. A measurement that never fires is indistinguishable
# from no measurement, and one that always fires is worse than none: it teaches
# whoever builds the letters to ignore the warning.
#
# proof.pdf is the third: the option that draws the window has to leave the
# letter conformant, because a proof you cannot validate is a proof of a
# different document.
#
# geometry.pdf is also where the fold marks are checked, for the same reason it
# is where the margins are: it is the letter here that has a second page. The
# marks are rules, so neither pdftotext nor show-pdf-tags can see them -- the
# check renders both pages and counts the ink in the strip of margin they live
# in. A mark on page two is a stray rule on a sheet nobody folds by.
#
# The strip runs from 90mm to 210mm rather than down the whole page, to hold
# the marks this letter has -- 99mm, the punch mark at 148.5mm, 198mm -- and
# nothing else. The proof draws a tick at \pdfualetterwindowtop, 45mm, in the same
# column of margin, and a band that reached it would report ink on page one
# whether or not a fold mark was ever drawn.
#
# aside-edge.pdf is the fifth: \pdfualetterasidemargin at 5mm, checked by reading
# the column's left edge back out of the shipped page. The arithmetic that
# placed it is not evidence that it landed there.
#
# geometry.pdf is the fourth. It runs onto a second page on purpose: a header
# placed by shifting things relative to the text block would keep shifting them
# on every page after, and a letter whose second page is indented differently
# from its first is one nobody proof-reads twice. The check reads both pages
# back out and compares where the body starts on each -- that claim survives
# being true for a while and then quietly stops, without failing to compile,
# without warning, and without looking wrong on the first page. It is proof.tex with the body's margins changed,
# and the addressee has to come out in exactly the same place -- the header is
# measured from the paper and the body from \geometry, and a claim like that is
# one that quietly stops being true.

include ../example.mk

all: fits.pdf overflows.pdf proof.pdf proof-right.pdf geometry.pdf \
     aside-edge.pdf

fits.pdf: ../ua-assert.tex

.PHONY: check
check: all
	@fail=0; \
	if grep -q 'pdfua-letter Warning' fits.log; then \
	    echo "FAIL fits: warned about a field that fits"; \
	    grep -A3 'pdfua-letter Warning' fits.log | sed 's/^/  /'; fail=1; \
	else \
	    grep -h 'UA-CHECK' fits.log; \
	    echo "ok   fits: inside the window, and silent about it"; \
	fi; \
	if grep -qF 'more than it has room for' overflows.log; then \
	    echo "ok   overflows: measured and reported"; \
	    grep -A4 'pdfua-letter Warning' overflows.log | sed 's/^/     /'; \
	else \
	    echo "FAIL overflows: the field is taller than the window and"; \
	    echo "     nothing said so"; fail=1; \
	fi; \
	for case in proof proof-right; do \
	    if $(UACHECK) --expect="Recipient" $$case.pdf >/dev/null 2>&1; then \
	        echo "ok   $$case: the window is drawn and the letter stays conformant"; \
	    else \
	        echo "FAIL $$case: drawing the window broke the tagging"; \
	        $(UACHECK) --expect="Recipient" $$case.pdf | tail -5; fail=1; \
	    fi; \
	done; \
	pdftotext -bbox -f 1 -l 1 proof.pdf - | awk -F'"' \
	    '/>10</ { x = $$2/72*25.4; if (x > 10 && x < 11) across = 1 } \
	     />50</ { y = ($$4+$$8)/2/72*25.4; if (y > 49 && y < 51) down = 1 } \
	     END { exit !(across && down) }'; \
	if [ $$? -eq 0 ]; then \
	    echo "ok   proof: the rulers read in millimetres from the paper's edges"; \
	else \
	    echo "FAIL proof: the rulers are missing or do not start at the paper's edges"; \
	    fail=1; \
	fi; \
	a=$$(pdftotext -bbox proof.pdf - \
	     | sed -n 's/.*xMin="\([0-9.]*\)" yMin="\([0-9.]*\)".*>ACME<.*/\1 \2/p' \
	     | head -1); \
	b=$$(pdftotext -bbox geometry.pdf - \
	     | sed -n 's/.*xMin="\([0-9.]*\)" yMin="\([0-9.]*\)".*>ACME<.*/\1 \2/p' \
	     | head -1); \
	if [ "$$a" = "$$b" ] && [ -n "$$a" ]; then \
	    echo "ok   geometry: the body moved and the addressee did not"; \
	else \
	    echo "FAIL geometry: the addressee moved with the body"; \
	    echo "     proof.pdf    $$a"; \
	    echo "     geometry.pdf $$b"; fail=1; \
	fi; \
	p1=$$(pdftotext -bbox -f 1 -l 1 geometry.pdf - \
	      | sed -n 's/.*xMin="\([0-9.]*\)".*>The<.*/\1/p' | sort -n | head -1); \
	p2=$$(pdftotext -bbox -f 2 -l 2 geometry.pdf - \
	      | sed -n 's/.*xMin="\([0-9.]*\)".*/\1/p' | sort -n | head -1); \
	pages=$$(pdfinfo geometry.pdf | sed -n 's/^Pages: *//p'); \
	if [ "$$pages" -ge 2 ] && \
	   awk -v a="$$p1" -v b="$$p2" 'BEGIN{exit !(a-b<1 && b-a<1)}'; then \
	    echo "ok   geometry: the body keeps its margins across the page break"; \
	else \
	    echo "FAIL geometry: the second page does not use the first page's margins"; \
	    awk -v a="$$p1" -v b="$$p2" -v n="$$pages" \
	      'BEGIN{printf "     %s pages, body starts at %.1fmm and %.1fmm\n", \
	             n, a/2.845276, b/2.845276}'; fail=1; \
	fi; \
	m1=$$($(PYTHON) ../ink.py geometry.pdf --page 1 --x 3 13 --y 90 210); \
	m2=$$($(PYTHON) ../ink.py geometry.pdf --page 2 --x 3 13 --y 90 210); \
	if [ "$$m1" -gt 0 ] && [ "$$m2" -eq 0 ]; then \
	    echo "ok   geometry: the fold marks are on the first page only"; \
	else \
	    echo "FAIL geometry: the fold marks are on the wrong pages"; \
	    echo "     page 1 has $$m1 pixels of ink in the margin, page 2 has $$m2"; \
	    fail=1; \
	fi; \
	edge=$$(pdftotext -bbox aside-edge.pdf - \
	     | sed -n 's/.*xMin="\([0-9.]*\)".*>aside<.*/\1/p' | head -1); \
	want=$$(pdftotext -bbox aside-edge.pdf - \
	     | sed -n 's/.*<page width="\([0-9.]*\)".*/\1/p' | head -1); \
	ok=$$(awk -v l="$$edge" -v w="$$want" \
	       'BEGIN{r=w-l-55*2.845276; print (r>4.5*2.845276 && r<5.5*2.845276)?1:0}'); \
	if [ "$$ok" = 1 ]; then \
	    echo "ok   aside-edge: the column stops 5mm from the paper"; \
	else \
	    echo "FAIL aside-edge: the column does not stop where it was asked to"; \
	    awk -v l="$$edge" -v w="$$want" \
	       'BEGIN{printf "     left %.1fmm, paper %.1fmm, gap %.1fmm\n", \
	              l/2.845276, w/2.845276, (w-l)/2.845276-55}'; fail=1; \
	fi; \
	exit $$fail
