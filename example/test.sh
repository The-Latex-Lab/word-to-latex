#!/bin/sh
# Converts sample.docx with and without the filter, compiles both, and checks the results.
# Needs pandoc 3 and pdflatex. Run from example/: sh test.sh
set -eu
fail() { echo "FAIL: $1"; exit 1; }

pandoc sample.docx --extract-media=. -o body.tex
pdflatex -interaction=nonstopmode -halt-on-error paper.tex >/dev/null
pdftotext paper.pdf without-filter.txt
grep -q 'Table 1: Table 1:' without-filter.txt || fail "expected the doubled caption without the filter"
echo "without the filter: caption reads 'Table 1: Table 1: ...' (the problem)"

pandoc sample.docx --extract-media=. --lua-filter=../filters/word-cleanup.lua -o body.tex
grep -q 'width=1\\linewidth' body.tex || fail "image width not set to the line width"
grep -q '\\label{tab:1}' body.tex || fail "table label missing"
grep -q '\\label{fig:1}' body.tex || fail "figure label missing"
grep -q 'Table~\\ref{tab:1}' body.tex || fail "'Table 1' in the text is not a \\ref"
pdflatex -interaction=nonstopmode -halt-on-error paper.tex >/dev/null
pdflatex -interaction=nonstopmode -halt-on-error paper.tex >/dev/null
pdftotext paper.pdf with-filter.txt
grep -q 'Table 1: Table 1:' with-filter.txt && fail "caption still doubled"
grep -q 'Table 1: Efficiency' with-filter.txt || fail "caption missing"
grep -qi 'undefined' paper.log && fail "undefined references in the log"
echo "with the filter: caption, labels, references and image width all fixed. PASS"
