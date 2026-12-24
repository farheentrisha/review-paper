<#
.SYNOPSIS
    Builds the IEEEtran LaTeX paper on Windows using MiKTeX.

.DESCRIPTION
    Runs pdflatex -> bibtex -> pdflatex -> pdflatex using a dedicated build/
    directory for auxiliary files, then copies the resulting PDF to main.pdf
    in the project root.

.EXAMPLE
    .\build.ps1
    .\build.ps1 -Rebuild
    .\build.ps1 -Clean
    .\build.ps1 -DistClean
#>
[CmdletBinding()]
param(
    [switch]$Clean,
    [switch]$DistClean,
    [switch]$Rebuild,
    [switch]$NoAutoInstall,
    [string]$MainFile = "main",
    [string]$OutputDir = "build"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$BuildPath = Join-Path $ProjectRoot $OutputDir
$RootPdf = Join-Path $ProjectRoot "$MainFile.pdf"
$BuildPdf = Join-Path $BuildPath "$MainFile.pdf"
$TexFile = Join-Path $ProjectRoot "$MainFile.tex"

function Resolve-MiKTeXTool {
    param([string]$ToolName)
    $cmd = Get-Command $ToolName -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $candidates = @(
        "$env:LOCALAPPDATA\Programs\MiKTeX\miktex\bin\x64\$ToolName.exe",
        "C:\Program Files\MiKTeX\miktex\bin\x64\$ToolName.exe",
        "C:\Program Files (x86)\MiKTeX\miktex\bin\x64\$ToolName.exe"
    )
    foreach ($path in $candidates) {
        if (Test-Path $path) { return $path }
    }
    throw "Could not find '$ToolName'. Ensure MiKTeX is installed and its bin directory is on PATH."
}

function Invoke-Clean {
    param([bool]$RemovePdf)
    if (Test-Path $BuildPath) {
        Write-Host "Removing $BuildPath..." -ForegroundColor Cyan
        Remove-Item -Path $BuildPath -Recurse -Force
    }
    if ($RemovePdf -and (Test-Path $RootPdf)) {
        Write-Host "Removing $RootPdf..." -ForegroundColor Cyan
        Remove-Item -Path $RootPdf -Force
    }
}

if ($Clean) {
    Invoke-Clean -RemovePdf $false
    Write-Host "Clean complete." -ForegroundColor Green
    exit 0
}

if ($DistClean) {
    Invoke-Clean -RemovePdf $true
    Write-Host "Full clean complete." -ForegroundColor Green
    exit 0
}

if ($Rebuild) {
    Invoke-Clean -RemovePdf $true
}

if (-not (Test-Path $TexFile)) {
    throw "Main LaTeX file not found: $TexFile"
}

$PdfLaTeX = Resolve-MiKTeXTool -ToolName "pdflatex"
$BibTeX = Resolve-MiKTeXTool -ToolName "bibtex"

if (-not (Test-Path $BuildPath)) {
    New-Item -ItemType Directory -Path $BuildPath | Out-Null
}

$pdflatexArgs = @(
    "-interaction=nonstopmode",
    "-halt-on-error",
    "-file-line-error",
    "-synctex=1",
    "-output-directory=$OutputDir"
)
if (-not $NoAutoInstall) {
    $pdflatexArgs += "--enable-installer"
}
$pdflatexArgs += "$MainFile.tex"

function Invoke-PdfLaTeXPass {
    param([string]$Label)
    Write-Host "==> $Label" -ForegroundColor Cyan
    & $PdfLaTeX @pdflatexArgs | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "pdflatex failed during '$Label' (exit code $LASTEXITCODE). Check $OutputDir\$MainFile.log for details."
    }
}

Push-Location $ProjectRoot
try {
    Invoke-PdfLaTeXPass -Label "Pass 1/4: pdflatex"

    Write-Host "==> Pass 2/4: bibtex" -ForegroundColor Cyan
    $oldBibInputs = $env:BIBINPUTS
    $oldBstInputs = $env:BSTINPUTS
    try {
        # Run bibtex inside build/ to avoid MiKTeX openout_any restrictions on subdirs.
        $env:BIBINPUTS = "$ProjectRoot;$oldBibInputs"
        $env:BSTINPUTS = "$ProjectRoot;$oldBstInputs"
        Push-Location $BuildPath
        try {
            & $BibTeX $MainFile | Out-Host
            if ($LASTEXITCODE -ne 0) {
                throw "bibtex failed (exit code $LASTEXITCODE). Check $OutputDir\$MainFile.blg for details."
            }
        }
        finally {
            Pop-Location
        }
    }
    finally {
        $env:BIBINPUTS = $oldBibInputs
        $env:BSTINPUTS = $oldBstInputs
    }

    Invoke-PdfLaTeXPass -Label "Pass 3/4: pdflatex"
    Invoke-PdfLaTeXPass -Label "Pass 4/4: pdflatex"

    if (-not (Test-Path $BuildPdf)) {
        throw "Expected PDF was not generated: $BuildPdf"
    }
    Copy-Item -Path $BuildPdf -Destination $RootPdf -Force

    # Report common LaTeX diagnostics from the final log
    $LogFile = Join-Path $BuildPath "$MainFile.log"
    if (Test-Path $LogFile) {
        $logIssues = Select-String -Path $LogFile -Pattern "LaTeX Warning:|Package .* Warning:|Overfull \\hbox|Underfull \\hbox|Missing character|Undefined" -ErrorAction SilentlyContinue
        if ($logIssues) {
            Write-Host "`n--- Log Warnings Summary ---" -ForegroundColor Yellow
            $logIssues | ForEach-Object { Write-Host $_.Line -ForegroundColor Yellow }
        } else {
            Write-Host "`nNo warnings detected in $OutputDir\$MainFile.log." -ForegroundColor Green
        }
    }

    Write-Host "`nBuild succeeded: $RootPdf" -ForegroundColor Green
}
finally {
    Pop-Location
}
