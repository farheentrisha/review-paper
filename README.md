# IEEE Conference Paper Project (LaTeX / MiKTeX)

A modular LaTeX project structured with the official `IEEEtran` conference document class in **single-column** mode (`\documentclass[conference,onecolumn]{IEEEtran}`) and IEEE BibTeX citation style, configured for Windows PDF compilation using MiKTeX.

All sections, tables, figures, and bibliography entries currently use explicit **placeholders** (`\tbd{...}`, `\placeholder{...}`, and `[PLACEHOLDER]` BibTeX records). No citations, datasets, experimental results, or numerical findings are fabricated.

---

## Project Structure

```text
.
├── main.tex                          # Root document (preamble, title, authors, inputs, bibliography)
├── references.bib                    # IEEEtran BibTeX file (placeholder entries + templates)
├── build.ps1                         # PowerShell build script for Windows + MiKTeX
├── build.bat                         # CMD / double-click wrapper for build.ps1
├── .latexmkrc                        # Optional latexmk configuration (if Perl is installed)
├── .gitignore                        # Ignores build/ artifacts and generated PDF
├── README.md                         # This file
├── sections/
│   ├── abstract.tex                  # Abstract and IEEEkeywords
│   ├── introduction.tex              # Section I: Introduction
│   ├── related_work.tex              # Section II: Related Work
│   ├── methodology.tex               # Section III: Methodology
│   ├── results_and_discussion.tex    # Section IV: Results and Discussion
│   └── conclusion.tex                # Section V: Conclusion
├── figures/
│   ├── .gitkeep
│   └── README.md                     # IEEE figure format & sizing guidance
└── tables/
    ├── related_work_comparison.tex   # Placeholder comparison table (input by related_work.tex)
    └── results_summary.tex           # Placeholder results table (input by results_and_discussion.tex)
```

---

## Prerequisites (Windows)

1. **MiKTeX** installed for Windows (`pdflatex`, `bibtex`, and `miktex` CLI).
   - Default user install path: `%LOCALAPPDATA%\Programs\MiKTeX\miktex\bin\x64`
   - Ensure MiKTeX can install missing packages (e.g., `ieeetran`) on demand or install them via **MiKTeX Console** / `miktex packages install ieeetran`.
2. *(Optional)* **Strawberry Perl** if you prefer compiling with `latexmk`. The provided `build.ps1` and `build.bat` scripts do **not** require Perl.

---

## Compilation Instructions (Windows / MiKTeX)

### Option 1: PowerShell Script (Recommended)

Open PowerShell in the project root and run:

```powershell
# Full build (pdflatex -> bibtex -> pdflatex -> pdflatex)
.\build.ps1

# Clean auxiliary files in build/ and rebuild from scratch
.\build.ps1 -Rebuild

# Remove auxiliary files in build/ (keeps main.pdf)
.\build.ps1 -Clean

# Remove build/ and main.pdf
.\build.ps1 -DistClean
```

Auxiliary files (`.aux`, `.bbl`, `.blg`, `.log`, `.out`, `.synctex.gz`) are kept inside `build/`, and the final PDF is copied to `main.pdf` in the project root.

If PowerShell blocks script execution due to execution policy, run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

### Option 2: Batch File (CMD / Double-Click)

From Command Prompt or by double-clicking `build.bat`:

```cmd
build.bat
build.bat -Rebuild
build.bat -Clean
```

### Option 3: Manual Commands

```powershell
New-Item -ItemType Directory -Force build | Out-Null
pdflatex -interaction=nonstopmode -output-directory=build main.tex
$env:BIBINPUTS = "$PWD;$env:BIBINPUTS"
Push-Location build; bibtex main; Pop-Location
pdflatex -interaction=nonstopmode -output-directory=build main.tex
pdflatex -interaction=nonstopmode -output-directory=build main.tex
Copy-Item build\main.pdf main.pdf -Force
```

*(Note: Running `bibtex` inside `build/` avoids MiKTeX's `openout_any=p` security error when writing `.bbl` files into subdirectories.)*

### Option 4: `latexmk` (Requires Perl)

```powershell
latexmk -pdf main.tex
```

Uses the included `.latexmkrc` configuration.

---

## Editing Workflow

- **Metadata & Packages:** Edit `main.tex` to update the paper title, author blocks, affiliations, and email addresses.
- **Sections:** Edit the individual `.tex` files in `sections/`. To add a new section, create `sections/<name>.tex` and add `\input{sections/<name>}` in `main.tex`.
- **Citations:** Replace the placeholder entries in `references.bib` with verified bibliographic records. Wrap acronyms and proper nouns in `{}` inside titles (e.g., `{IEEE}`, `{LaTeX}`) to preserve capitalization. Cite them in text using `\cite{key}`.
- **Figures:** Save PDF/EPS vector graphics (or 300–600 DPI PNG/TIFF) in `figures/` and replace the `\fbox{...}` placeholders in `sections/methodology.tex` and `sections/results_and_discussion.tex`. See `figures/README.md` for details.
- **Tables:** Edit or add `.tex` files in `tables/` and include them with `\input{tables/<name>}`. Keep captions **above** tables per IEEE style.
- **Draft Highlighting:** Placeholder macros (`\tbd{...}` and `\placeholder{...}`) are highlighted in color by default. Change `\showplaceholderstrue` to `\showplaceholdersfalse` in `main.tex` to disable draft coloring while keeping placeholder text visible until replaced.

---

## Academic Writing & Style Conventions

- Maintain consistent terminology and mathematical notation across all sections.
- Define each acronym on first use in the abstract and again on first use in the main body.
- Follow IEEE cross-reference formatting: `Fig.~\ref{fig:...}`, `Table~\ref{tab:...}`, `Section~\ref{sec:...}`, and `\eqref{eq:...}`.
- Never insert unverified citations, datasets, metrics, or numerical estimates.

---

## Pre-Submission Checklist

- [ ] Replace all `\tbd{...}` and `\placeholder{...}` markers across `main.tex`, `sections/`, and `tables/`.
- [ ] Replace all `[PLACEHOLDER]` entries in `references.bib` with verified references and remove unused entries.
- [ ] Replace placeholder `\fbox` figures with final high-resolution plots/diagrams in `figures/`.
- [ ] Verify zero undefined citations, undefined references, or `Overfull \hbox` warnings in `build/main.log`.
- [ ] Check whether your target IEEE venue requires two-column camera-ready layout (remove `onecolumn` from `\documentclass` in `main.tex`, and optionally use `\IEEEtriggeratref{N}` to balance the final page's columns) or `bookmarks=false` in `hyperref` (IEEE PDF eXpress compliance).
- [ ] Review all reported numbers, units, tables, and claims against verified primary sources.
