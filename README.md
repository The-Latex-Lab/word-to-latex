# Word to LaTeX: convert a .docx file to LaTeX with Pandoc

Start from your journal's LaTeX template, convert the Word file with Pandoc, and paste the converted body into the template. Text, headings, footnotes and Word equations convert well. Captions, image sizes, labels, tables and references need fixing afterwards. The Lua filter in this repo fixes the first three for you.

Full guide with every step explained: [How to convert Word to LaTeX](https://thelatexlab.com/blog/how-to-convert-word-to-latex/). Tested with Pandoc 3.14.

## Convert

Run these in the folder with your Word file.

```bash
# Body only (no preamble), ready to paste into a template
pandoc paper.docx -o paper.tex

# Keep the images (saved in ./media)
pandoc paper.docx --extract-media=. -o paper.tex

# Zotero, Mendeley or EndNote citations as \autocite (or --natbib for \citep), plus the .bib file
pandoc paper.docx -f docx+citations --biblatex -o paper.tex
pandoc paper.docx -f docx+citations -t bibtex -o refs.bib
```

Overleaf's Word import (New project, then Import, then Word document) runs Pandoc too, so the same fixes apply.

## Fix the output with word-cleanup.lua

```bash
pandoc paper.docx --extract-media=. --lua-filter=filters/word-cleanup.lua -o paper.tex
```

[`filters/word-cleanup.lua`](filters/word-cleanup.lua) fixes four things Pandoc leaves behind:

| Problem after Pandoc | What the filter does |
|---|---|
| Word puts "Table 1:" in the caption text, so LaTeX prints "Table 1: Table 1: ..." | Removes the typed number |
| Figures and tables have no `\label` | Adds `fig:1`, `tab:1`, ... |
| The text says "see Table 1" as plain text | Turns it into `Table~\ref{tab:1}` |
| Images keep Word's size in inches (`width=8.33333in`) | Sets `width=\linewidth` |

Try it on the sample in [`example/`](example/): `cd example && sh test.sh`. It converts `sample.docx` with and without the filter, compiles both with pdflatex, and checks the result. `make-sample.py` rebuilds `sample.docx` with captions numbered the way Word numbers them.

## Paste it into your template

Open your journal's template, paste the converted body between `\begin{document}` and `\end{document}`, and move the title, authors and abstract into the template's own commands. The converted tables and images need these packages if the template does not load them:

```latex
\usepackage{longtable,booktabs,array,calc,multirow}
\usepackage{graphicx}
```

`longtable` does not work in two-column templates such as IEEE's: see [converting a Word paper to IEEE format](https://thelatexlab.com/blog/convert-word-to-latex-ieee/). For a thesis, do the same chapter by chapter: see [converting a thesis from Word to LaTeX](https://thelatexlab.com/blog/format-phd-thesis-in-latex/).

## Tables

Pandoc keeps merged cells but writes every table as a `longtable` with fixed widths. Rebuild each one for the journal:

| In Word | In LaTeX |
|---|---|
| Cells merged across columns | `\multicolumn{2}{c}{...}` |
| Cells merged down rows | `\multirow{2}{*}{...}` (multirow) |
| Borders | `\toprule`, `\midrule`, `\bottomrule` (booktabs) |
| Fixed column widths | `p{3cm}`, or `X` columns in tabularx |
| Shaded rows or cells | `\rowcolor{gray!15}`, `\cellcolor` (xcolor with the `table` option) |
| A table across pages | `longtable` |
| Caption and cross-reference | `\caption`, `\label`, `\ref` |

## Equations

Equations made with Word's equation editor come out as LaTeX math. MathType and the old Equation Editor store equations differently: see [Word equations to LaTeX](https://thelatexlab.com/blog/convert-word-to-latex-equations/).

## References

- Zotero, Mendeley or EndNote citations in the Word file: Pandoc converts them (above).
- Zotero library: File, then Export Library, BibTeX.
- Mendeley or EndNote: export RIS and convert it with the [RIS to BibTeX converter](https://thelatexlab.com/ris-to-bibtex/).
- References typed by hand that have DOIs: [DOI to BibTeX](https://thelatexlab.com/doi-to-bibtex/).

Then replace each citation with `\cite{key}` and compile with BibTeX or Biber. References showing as [?]: see [BibTeX not working](https://thelatexlab.com/blog/bibtex-not-working/).

## Back to Word

`pandoc paper.tex -o paper.docx`, or in Overleaf: File, then Download, then Export as Word (.docx). Both keep the content, not the LaTeX layout.

## The book

[The Researcher's Guide to LaTeX Formatting](latex-formatting-guide.pdf) (PDF, 25 pages), also published on Google Books. It covers Word to LaTeX and PDF to LaTeX conversion, journal templates (IEEEtran, elsarticle, svjour3, LNCS, acmart, MDPI), the 10 most common compilation errors, thesis formatting, BibTeX and journal submission systems. It was written before the guide above, so where the two differ on Word to LaTeX, follow the guide above.

## Word to LaTeX conversion by TheLaTeXLab

If you'd rather not do it yourself: our LaTeX specialists convert Word papers into your journal's template by hand, rebuild the tables, equations, figures and references, and compile every file before delivery. [Word to LaTeX conversion](https://thelatexlab.com/word-to-latex/), from $149.

Other services: [PDF to LaTeX](https://thelatexlab.com/pdf-to-latex/), [journal formatting](https://thelatexlab.com/journal-formatting-services/) ([IEEE](https://thelatexlab.com/ieee-latex-formatting/), [Elsevier](https://thelatexlab.com/elsevier-latex-formatting/), [Springer](https://thelatexlab.com/springer-latex-formatting/), [ACM](https://thelatexlab.com/acm-latex-formatting/), [MDPI](https://thelatexlab.com/mdpi-latex-formatting/), [arXiv](https://thelatexlab.com/arxiv-latex-formatting/)), [thesis formatting](https://thelatexlab.com/thesis-latex-formatting/), [LaTeX error fixing](https://thelatexlab.com/fix-latex-errors/). Free tools: [thelatexlab.com/tools](https://thelatexlab.com/tools/).

Contact: [help@thelatexlab.com](mailto:help@thelatexlab.com)

## Licence

The filter and the example files (`filters/`, `example/`) are MIT, see [LICENSE](LICENSE). The book PDF and this README are free for personal and educational use; share them with attribution, not for commercial reproduction. © 2026 TheLaTeXLab.
