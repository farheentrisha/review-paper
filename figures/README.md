# Figures Directory

Store all paper figures inside this directory. `main.tex` configures `\graphicspath{{figures/}}`, so you can reference files by filename only (for example, `\includegraphics[width=\columnwidth]{framework_overview.pdf}`).

## Recommended Formats (IEEE)
- **Diagrams, flowcharts, and plots:** Vector **PDF** (preferred for `pdflatex`) or **EPS** (converted automatically via `epstopdf` if needed).
- **Photographs and raster images:** **PNG** or **TIFF** at 300--600 DPI (avoid low-resolution JPEGs for charts or text).

## Recommended Widths (`IEEEtran` conference, single-column)
- Default single-column figure (`figure`): `\columnwidth` equals `\textwidth` (~7.16 in / 181.9 mm). Use a fraction such as `0.7\textwidth`–`0.9\textwidth` when full width would look oversized.
- If switching back to two-column mode (removing `onecolumn` from `main.tex`), single-column figures span `\columnwidth` (~3.5 in / 88.9 mm) and full-width figures use `figure*` (`\textwidth` ≈ 7.16 in).

## IEEE Style Reminders
- Place figure captions **below** the figure.
- Refer to figures in prose as `Fig.~\ref{fig:...}` (IEEE style abbreviates "Fig." even at the start of a sentence in many venues, though spelling out "Figure" at sentence start is also acceptable—stay consistent).
- Replace the `\fbox{...}` placeholder boxes in `sections/methodology.tex` and `sections/results_and_discussion.tex` once verified figures are ready.
