<#
.SYNOPSIS
    Install or upgrade dycli standalone Windows binary (and optional AI Agent Skill) from GitHub Releases.

.EXAMPLE
    irm https://raw.githubusercontent.com/poxiao33/dycli/main/install.ps1 | iex

.EXAMPLE
    .\install.ps1 -Repo "poxiao33/dycli" -Version "v0.1.1" -InstallDir "$HOME\.local\bin\dycli"
#>
[CmdletBinding()]
param(
    [string]$Repo = "poxiao33/dycli",
    [string]$Version = "latest",
    [string]$InstallDir = (Join-Path $HOME ".local\bin\dycli"),
    [string]$SkillDir = (Join-Path $HOME ".agents\skills\dycli"),
    [switch]$SkipSkill,
    [switch]$NoPath
)

$ErrorActionPreference = "Stop"

if (-not ($Repo -match "^[^/]+/[^/]+$")) {
    throw "Please specify a valid GitHub repository via -Repo 'owner/repo'."
}

if ([Environment]::Is64BitOperatingSystem -eq $false) {
    throw "dycli Windows binary requires 64-bit Windows (x86_64)."
}

$headers = @{
    "User-Agent" = "dycli-installer"
    "Accept"     = "application/vnd.github+json"
}

$releaseApi = if ($Version -eq "latest") {
    "https://api.github.com/repos/$Repo/releases/latest"
} else {
    $tag = if ($Version.StartsWith("v")) { $Version } else { "v$Version" }
    "https://api.github.com/repos/$Repo/releases/tags/$tag"
}

Write-Host "[dycli] Fetching release metadata from $releaseApi ..." -ForegroundColor Cyan
$release = Invoke-RestMethod -Uri $releaseApi -Headers $headers
$tagName = $release.tag_name
Write-Host "[dycli] Target release: $tagName" -ForegroundColor Green

$zipAsset = $release.assets | Where-Object { $_.name -match "windows-x86_64\.zip$" } | Select-Object -First 1
if (-not $zipAsset) {
    throw "No windows-x86_64.zip asset found in release $tagName."
}
$sumAsset = $release.assets | Where-Object { $_.name -eq "SHA256SUMS.txt" } | Select-Object -First 1

$tmpRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("dycli-install-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Path $tmpRoot -Force | Out-Null

try {
    $zipPath = Join-Path $tmpRoot $zipAsset.name
    Write-Host "[dycli] Downloading $($zipAsset.name) ..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $zipAsset.browser_download_url -OutFile $zipPath -Headers @{ "User-Agent" = "dycli-installer" }

    if ($sumAsset) {
        $sumPath = Join-Path $tmpRoot "SHA256SUMS.txt"
        Invoke-WebRequest -Uri $sumAsset.browser_download_url -OutFile $sumPath -Headers @{ "User-Agent" = "dycli-installer" }
        $expectedLine = Get-Content $sumPath | Where-Object { $_ -match [regex]::Escape($zipAsset.name) } | Select-Object -First 1
        if ($expectedLine) {
            $expectedHash = ($expectedLine -split "\s+")[0].Trim().ToLowerInvariant()
            $actualHash = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($actualHash -ne $expectedHash) {
                throw "SHA256 mismatch! Expected $expectedHash, got $actualHash."
            }
            Write-Host "[dycli] SHA256 verified: $actualHash" -ForegroundColor Green
        }
    }

    $extractDir = Join-Path $tmpRoot "extracted"
    Write-Host "[dycli] Extracting archive ..." -ForegroundColor Cyan
    Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force

    $sourceDir = Join-Path $extractDir "dycli"
    if (-not (Test-Path (Join-Path $sourceDir "dycli.exe"))) {
        $foundExe = Get-ChildItem -Path $extractDir -Filter "dycli.exe" -Recurse | Select-Object -First 1
        if (-not $foundExe) {
            throw "dycli.exe not found inside extracted archive."
        }
        $sourceDir = $foundExe.DirectoryName
    }

    if (Test-Path $InstallDir) {
        Remove-Item -Path $InstallDir -Recurse -Force
    }
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    Copy-Item -Path (Join-Path $sourceDir "*") -Destination $InstallDir -Recurse -Force

    $exePath = Join-Path $InstallDir "dycli.exe"
    Write-Host "[dycli] Installed binary to: $exePath" -ForegroundColor Green

    if (-not $NoPath) {
        $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
        $entries = @()
        if ($userPath) {
            $entries = $userPath.Split(";") | Where-Object { $_.Trim() -ne "" }
        }
        $normInstall = $InstallDir.TrimEnd("\").ToLowerInvariant()
        $alreadyInPath = $entries | Where-Object { $_.TrimEnd("\").ToLowerInvariant() -eq $normInstall }
        if (-not $alreadyInPath) {
            $newPath = if ($userPath) { "$userPath;$InstallDir" } else { $InstallDir }
            [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
            Write-Host "[dycli] Added $InstallDir to User PATH (restart terminal to take effect)." -ForegroundColor Yellow
        }
        if (-not (($env:Path.Split(";") | ForEach-Object { $_.TrimEnd("\").ToLowerInvariant() }) -contains $normInstall)) {
            $env:Path = "$InstallDir;$env:Path"
        }
    }

    if (-not $SkipSkill) {
        Write-Host "[dycli] Installing AI Agent Skill to $SkillDir ..." -ForegroundColor Cyan
        $refFiles = @(
            "SKILL.md",
            "references/auth_and_safety.md",
            "references/publishing_and_creator.md",
            "references/analytics_and_index.md",
            "references/im_and_social.md"
        )
        $rawBase = "https://raw.githubusercontent.com/$Repo/$tagName/skills/dycli"
        foreach ($rel in $refFiles) {
            $dest = Join-Path $SkillDir ($rel -replace "/", "\")
            $destParent = Split-Path -Parent $dest
            New-Item -ItemType Directory -Path $destParent -Force | Out-Null
            try {
                Invoke-WebRequest -Uri "$rawBase/$rel" -OutFile $dest -Headers @{ "User-Agent" = "dycli-installer" }
            } catch {
                # Fallback to main branch if tag does not match
                $fallbackBase = "https://raw.githubusercontent.com/$Repo/main/skills/dycli"
                Invoke-WebRequest -Uri "$fallbackBase/$rel" -OutFile $dest -Headers @{ "User-Agent" = "dycli-installer" }
            }
        }
        Write-Host "[dycli] AI Agent Skill installed." -ForegroundColor Green
    }

    Write-Host "[dycli] Verifying installation..." -ForegroundColor Cyan
    $capJson = & $exePath capabilities
    $capObj = $capJson | ConvertFrom-Json
    if ($capObj.ok -eq $true) {
        Write-Host "[dycli] Ready! $($capObj.data.total_commands) commands available. Run 'dycli auth status' to get started." -ForegroundColor Green
    } else {
        Write-Warning "[dycli] Binary ran but returned unexpected response."
    }
} finally {
    if (Test-Path $tmpRoot) {
        Remove-Item -Path $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
