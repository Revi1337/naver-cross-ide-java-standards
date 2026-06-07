Write-Host "== Antigravity / VS Code / Cursor Environment Setup Script (Windows) ==" -ForegroundColor Blue

# Get the directory where the script is located
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$extJsonPath = Join-Path $ScriptDir "extensions.json"

# 1. Detect IDE executables
$IDE_CMD = ""
$IDE_NAME = ""

if (Get-Command "antigravity-ide" -ErrorAction SilentlyContinue) {
    $IDE_CMD = "antigravity-ide"
    $IDE_NAME = "Antigravity IDE"
} elseif (Test-Path "$env:LOCALAPPDATA\Programs\Antigravity IDE\bin\antigravity-ide.cmd") {
    $IDE_CMD = "$env:LOCALAPPDATA\Programs\Antigravity IDE\bin\antigravity-ide.cmd"
    $IDE_NAME = "Antigravity IDE"
} elseif (Get-Command "code" -ErrorAction SilentlyContinue) {
    $IDE_CMD = "code"
    $IDE_NAME = "VS Code"
} elseif (Test-Path "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd") {
    $IDE_CMD = "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd"
    $IDE_NAME = "VS Code"
} elseif (Get-Command "cursor" -ErrorAction SilentlyContinue) {
    $IDE_CMD = "cursor"
    $IDE_NAME = "Cursor"
} elseif (Test-Path "$env:LOCALAPPDATA\Programs\cursor\resources\app\bin\cursor.cmd") {
    $IDE_CMD = "$env:LOCALAPPDATA\Programs\cursor\resources\app\bin\cursor.cmd"
    $IDE_NAME = "Cursor"
}

if (-not $IDE_CMD) {
    Write-Host "[Warning] No IDE CLI (antigravity-ide, code, cursor) detected in PATH or standard user directories." -ForegroundColor Yellow
    Write-Host "Please ensure your IDE CLI is installed and added to PATH, then run this script again."
    exit 1
}

Write-Host "[Info] Detected IDE: $IDE_NAME ($IDE_CMD)" -ForegroundColor Green

# Recommended extensions from extensions.json
if (Test-Path $extJsonPath) {
    $jsonContent = Get-Content -Raw $extJsonPath | ConvertFrom-Json
    $extensions = $jsonContent.recommendations
} else {
    Write-Host "[Error] extensions.json not found at: $extJsonPath" -ForegroundColor Red
    exit 1
}

$installedExtensions = & $IDE_CMD --list-extensions

foreach ($ext in $extensions) {
    Write-Host "[Installing] $ext..." -ForegroundColor Blue
    
    # Special case: shengchen.vscode-checkstyle on Antigravity IDE
    if ($ext -eq "shengchen.vscode-checkstyle" -and $IDE_NAME -eq "Antigravity IDE") {
        if ($installedExtensions -match "shengchen.vscode-checkstyle") {
            Write-Host "[Skip] $ext is already installed." -ForegroundColor Green
        } else {
            Write-Host "[Info] $ext is not in Antigravity Marketplace. Downloading VSIX..." -ForegroundColor Yellow
            $vsixPath = "$env:TEMP\shengchen.vscode-checkstyle.vsix"
            Invoke-WebRequest -Uri "https://shengchen.gallery.vsassets.io/_apis/public/gallery/publisher/shengchen/extension/vscode-checkstyle/latest/assetbyname/Microsoft.VisualStudio.Services.VSIXPackage" -OutFile $vsixPath
            
            if (Test-Path $vsixPath) {
                Write-Host "[Installing] Installing from VSIX..." -ForegroundColor Blue
                & $IDE_CMD --install-extension $vsixPath --force
                Remove-Item $vsixPath -ErrorAction SilentlyContinue
            } else {
                Write-Host "[Error] Failed to download VSIX for $ext." -ForegroundColor Red
            }
        }
    } else {
        # Regular installation
        if ($installedExtensions -match $ext) {
            Write-Host "[Skip] $ext is already installed." -ForegroundColor Green
        } else {
            & $IDE_CMD --install-extension $ext
        }
    }
}

Write-Host "== Setup Completed successfully! ==" -ForegroundColor Green
