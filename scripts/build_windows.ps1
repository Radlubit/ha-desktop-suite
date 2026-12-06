$ErrorActionPreference = "Continue"
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

$Version = (Get-Content "$Root\VERSION" -Raw -Encoding UTF8 -ErrorAction Stop).Trim()
$VenvPy = "$Root\.venv-win\Scripts\python.exe"

if (-not (Test-Path $VenvPy)) {
    python -m venv "$Root\.venv-win"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    & $VenvPy -m pip install --upgrade pip
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    & $VenvPy -m pip install -r "$Root\requirements.txt" pyinstaller
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

New-Item -ItemType Directory -Force -Path "$Root\build\win", "$Root\release" | Out-Null

$IconIco = "$Root\build\win\icon.ico"
$IconPng = "$Root\build\win\icon.png"
& $VenvPy "$Root\scripts\make_win_icon.py" "$Root\ha_desktop\icon.svg" $IconIco $IconPng
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& $VenvPy -m PyInstaller --noconfirm --windowed --onedir `
    --name "HA-Desktop" `
    --icon $IconIco `
    --distpath "$Root\dist\win" `
    --workpath "$Root\build\win" `
    --specpath "$Root\build\win" `
    --paths "$Root\ha_desktop" `
    --add-data "$Root\ha_desktop\icon.svg;." `
    --add-data "$IconPng;." `
    --add-data "$Root\VERSION;." `
    --add-data "$Root\browser_extension;browser_extension" `
    "$Root\ha_desktop\main.py"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$IsccPaths = @(
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe",
    "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
    "C:\Program Files\Inno Setup 6\ISCC.exe"
)
$Iscc = $IsccPaths | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Iscc) {
    Write-Error "Inno Setup 6 (ISCC.exe) not found. Install Inno Setup 6 and retry."
    exit 1
}

# Save installer.iss with UTF-8 BOM so Inno Setup 6 renders Russian strings cleanly
$IssSrc = "$Root\packaging\windows\installer.iss"
$IssBom = "$Root\build\win\installer_bom.iss"
$IssText = [System.IO.File]::ReadAllText($IssSrc, [System.Text.Encoding]::UTF8)
[System.IO.File]::WriteAllText($IssBom, $IssText, (New-Object System.Text.UTF8Encoding $true))

& $Iscc "/DAppVersion=$Version" "/DRepoRoot=$Root" $IssBom
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Build succeeded: $Root\release\HA-Desktop-Setup-$Version.exe" -ForegroundColor Green