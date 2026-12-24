# latexmk configuration for Windows / MiKTeX (used if Perl + latexmk are available)
$pdf_mode = 1;            # Use pdflatex
$bibtex_use = 2;          # Run bibtex whenever .bib/.aux changes
$out_dir = 'build';
$aux_dir = 'build';

$pdflatex = 'pdflatex -interaction=nonstopmode -halt-on-error -file-line-error -synctex=1 %O %S';
$bibtex   = 'bibtex %O %B';

$clean_ext = 'synctex.gz synctex.gz(busy) run.xml tex.bak bbl bcf fdb_latexmk run tdo %R-blx.bib';
