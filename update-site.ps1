[CmdletBinding()]
param(
    [switch]$Publish,
    [switch]$SkipOpen,
    [string]$QuartoPath
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$SiteRoot = $PSScriptRoot
$CvSourceDirectory = "C:\Users\Fernando\Documents\My Work\My Info"
$CvWordSource = Join-Path $CvSourceDirectory "martin_CV.docx"
$CvPdfSource = Join-Path $CvSourceDirectory "martin_CV.pdf"
$CvMarkdown = Join-Path $SiteRoot "cv.qmd"
$CvPdfDestination = Join-Path $SiteRoot "assets\martin-cv.pdf"
$CvConverter = Join-Path $SiteRoot "scripts\build_cv_markdown.py"
$RenderedHome = Join-Path $SiteRoot "_site\index.html"

function Find-CommandPath {
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [string[]]$Candidates = @()
    )

    $Command = Get-Command $Name -ErrorAction SilentlyContinue
    if ($null -ne $Command) {
        return $Command.Source
    }

    foreach ($Candidate in $Candidates) {
        if ($Candidate -and (Test-Path -LiteralPath $Candidate)) {
            return $Candidate
        }
    }

    throw "Could not find $Name. Install it or add it to PATH, then try again."
}

function Invoke-Checked {
    param(
        [Parameter(Mandatory)]
        [string]$FilePath,

        [Parameter(ValueFromRemainingArguments)]
        [string[]]$Arguments
    )

    & $FilePath @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$FilePath failed with exit code $LASTEXITCODE."
    }
}

function Find-GitPath {
    $GitHubDesktopPattern = Join-Path $env:LOCALAPPDATA "GitHubDesktop\app-*\resources\app\git\cmd\git.exe"
    $GitHubDesktopGit = Get-ChildItem -Path $GitHubDesktopPattern -ErrorAction SilentlyContinue |
        Sort-Object FullName -Descending |
        Select-Object -First 1 -ExpandProperty FullName

    $CodexBundledGit = Join-Path $env:USERPROFILE ".cache\codex-runtimes\codex-primary-runtime\dependencies\native\git\cmd\git.exe"

    return Find-CommandPath -Name "git" -Candidates @(
        (Join-Path $env:ProgramFiles "Git\cmd\git.exe"),
        (Join-Path ${env:ProgramFiles(x86)} "Git\cmd\git.exe"),
        $GitHubDesktopGit,
        $CodexBundledGit
    )
}

function Initialize-GitRuntime {
    param(
        [Parameter(Mandatory)]
        [string]$GitPath
    )

    $GitRoot = Split-Path (Split-Path $GitPath -Parent) -Parent
    $GitExecPath = Join-Path $GitRoot "mingw64\bin"
    if (Test-Path -LiteralPath $GitExecPath) {
        $env:GIT_EXEC_PATH = $GitExecPath
    }
}

try {
    Set-Location $SiteRoot

    foreach ($RequiredFile in @($CvWordSource, $CvPdfSource, $CvConverter)) {
        if (-not (Test-Path -LiteralPath $RequiredFile)) {
            throw "Required file not found: $RequiredFile"
        }
    }

    $Python = Find-CommandPath -Name "python" -Candidates @(
        (Join-Path $env:LOCALAPPDATA "Python\pythoncore-3.14-64\python.exe")
    )
    if ($QuartoPath) {
        if (-not (Test-Path -LiteralPath $QuartoPath)) {
            throw "Quarto was not found at the supplied path: $QuartoPath"
        }
        $Quarto = (Resolve-Path -LiteralPath $QuartoPath).Path
    }
    else {
        $Quarto = Find-CommandPath -Name "quarto" -Candidates @(
            (Join-Path $env:LOCALAPPDATA "Programs\Quarto\bin\quarto.exe"),
            (Join-Path $env:ProgramFiles "Quarto\bin\quarto.exe"),
            (Join-Path $env:LOCALAPPDATA "Programs\Quarto\bin\quarto.cmd"),
            (Join-Path $env:ProgramFiles "Quarto\bin\quarto.cmd")
        )
    }

    Write-Host "Updating HTML CV..." -ForegroundColor Cyan
    Invoke-Checked $Python $CvConverter $CvWordSource $CvMarkdown

    Write-Host "Copying PDF CV..." -ForegroundColor Cyan
    Copy-Item -LiteralPath $CvPdfSource -Destination $CvPdfDestination -Force

    Write-Host "Rendering website..." -ForegroundColor Cyan
    Invoke-Checked $Quarto "render"

    if (-not (Test-Path -LiteralPath $RenderedHome)) {
        throw "The site rendered without reporting an error, but $RenderedHome was not created."
    }

    Write-Host "Website updated successfully." -ForegroundColor Green

    if (-not $SkipOpen) {
        Write-Host "Opening the local website for review..." -ForegroundColor Cyan
        Start-Process $RenderedHome
    }

    if (-not $Publish) {
        Write-Host "Nothing has been published. When ready, run .\update-site.ps1 -Publish" -ForegroundColor Yellow
        exit 0
    }

    $Git = Find-GitPath
    Initialize-GitRuntime $Git
    $GitSafeDirectory = $SiteRoot.Replace("\", "/")

    $CurrentBranchOutput = & $Git -c "safe.directory=$GitSafeDirectory" branch --show-current
    if ($LASTEXITCODE -ne 0) {
        throw "Git could not determine the current branch."
    }
    $CurrentBranch = ([string]$CurrentBranchOutput).Trim()
    if ([string]::IsNullOrWhiteSpace($CurrentBranch)) {
        throw "Git did not report a current branch. Open this folder on the main branch, then try again."
    }
    if ($CurrentBranch -ne "main") {
        throw "Publishing is allowed only from the main branch. The current branch is '$CurrentBranch'."
    }

    $OriginUrl = (& $Git -c "safe.directory=$GitSafeDirectory" config --get remote.origin.url)
    if (($LASTEXITCODE -ne 0) -or [string]::IsNullOrWhiteSpace($OriginUrl)) {
        throw "This folder is not connected to GitHub yet. Add a Git remote named 'origin', then run the publish command again."
    }

    Write-Host "`nChanges that would be published:" -ForegroundColor Cyan
    Invoke-Checked $Git "-c" "safe.directory=$GitSafeDirectory" "status" "--short"

    $Confirmation = Read-Host "After reviewing the local site, publish these changes? Type YES to continue"
    if ($Confirmation -cne "YES") {
        Write-Host "Publication cancelled. Your local files remain updated." -ForegroundColor Yellow
        exit 0
    }

    $CommitMessage = Read-Host "Commit message (press Enter for 'Update website')"
    if ([string]::IsNullOrWhiteSpace($CommitMessage)) {
        $CommitMessage = "Update website"
    }

    Invoke-Checked $Git "-c" "safe.directory=$GitSafeDirectory" "add" "--all"
    & $Git -c "safe.directory=$GitSafeDirectory" diff --cached --quiet
    if ($LASTEXITCODE -eq 0) {
        Write-Host "There are no new changes to commit." -ForegroundColor Yellow
    }
    elseif ($LASTEXITCODE -eq 1) {
        Invoke-Checked $Git "-c" "safe.directory=$GitSafeDirectory" "commit" "-m" $CommitMessage
    }
    else {
        throw "Git could not inspect the staged changes."
    }

    Invoke-Checked $Git "-c" "safe.directory=$GitSafeDirectory" "push" "-u" "origin" "main"
    Write-Host "Published. GitHub Pages will rebuild the public site shortly." -ForegroundColor Green
}
catch {
    Write-Host "`nUpdate failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
finally {
    Set-Location $SiteRoot
}
