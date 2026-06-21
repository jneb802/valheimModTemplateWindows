param(
    [ValidateSet("Debug", "Release")]
    [string]$Configuration = "Debug",

    [switch]$Install
)

$ErrorActionPreference = "Stop"

$projectFiles = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter "*.csproj")

if ($projectFiles.Count -ne 1) {
    Write-Error "Expected exactly one .csproj file in $PSScriptRoot, found $($projectFiles.Count)."
}

$projectPath = $projectFiles[0].FullName
$projectName = [System.IO.Path]::GetFileNameWithoutExtension($projectPath)
$outputDll = Join-Path $PSScriptRoot "bin\$Configuration\$projectName.dll"

dotnet build $projectPath -c $Configuration

if ($Install) {
    if (-not $env:BEPINEX_PLUGINS) {
        $valheimInstall = if ($env:VALHEIM_INSTALL) {
            $env:VALHEIM_INSTALL
        } else {
            "C:\Program Files (x86)\Steam\steamapps\common\Valheim"
        }

        $pluginsPath = Join-Path $valheimInstall "BepInEx\plugins"
    } else {
        $pluginsPath = $env:BEPINEX_PLUGINS
    }

    if (-not (Test-Path -LiteralPath $pluginsPath)) {
        New-Item -ItemType Directory -Path $pluginsPath | Out-Null
    }

    Copy-Item -LiteralPath $outputDll -Destination $pluginsPath -Force
    Write-Host "Installed $outputDll to $pluginsPath"
}
