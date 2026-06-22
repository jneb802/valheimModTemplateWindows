param(
    [string]$ValheimInstall = $env:VALHEIM_INSTALL
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($ValheimInstall)) {
    $ValheimInstall = "C:\Program Files (x86)\Steam\steamapps\common\Valheim"
}

$checks = New-Object System.Collections.Generic.List[object]

function Add-Check {
    param(
        [string]$Name,
        [string]$Path,
        [string]$Fix
    )

    $exists = Test-Path -LiteralPath $Path

    $script:checks.Add([pscustomobject]@{
        Name = $Name
        Path = $Path
        Exists = $exists
        Fix = $Fix
    })
}

function Add-CommandCheck {
    param(
        [string]$Name,
        [scriptblock]$Command,
        [string]$Expected,
        [string]$Fix
    )

    try {
        $result = & $Command
        $output = ($result | Out-String).Trim()
        $exists = -not [string]::IsNullOrWhiteSpace($output)
        $path = if ($exists) {
            ($output -split "`r?`n")[0]
        } else {
            $Expected
        }
    } catch {
        $exists = $false
        $path = $Expected
    }

    $script:checks.Add([pscustomobject]@{
        Name = $Name
        Path = $path
        Exists = $exists
        Fix = $Fix
    })
}

$managedPath = Join-Path $ValheimInstall "valheim_Data\Managed"
$bepInExPath = Join-Path $ValheimInstall "BepInEx"
$bepInExCorePath = Join-Path $bepInExPath "core"
$publicizedPath = Join-Path $managedPath "publicized_assemblies"
$projectFile = Get-ChildItem -LiteralPath $PSScriptRoot -Filter "*.csproj" | Select-Object -First 1

Add-CommandCheck `
    -Name ".NET SDK 8.0 or newer" `
    -Command {
        dotnet --list-sdks |
            Where-Object { $_ -match '^\d+\.' -and [int]($_.Split('.')[0]) -ge 8 } |
            Select-Object -First 1
    } `
    -Expected "dotnet --list-sdks shows SDK 8.0 or newer" `
    -Fix "Install .NET SDK 8.0 or newer, then open a new PowerShell window."

Add-Check `
    -Name ".NET Framework 4.8 reference assemblies" `
    -Path "C:\Program Files (x86)\Reference Assemblies\Microsoft\Framework\.NETFramework\v4.8\mscorlib.dll" `
    -Fix "Install the .NET Framework 4.8 Developer Pack or Visual Studio build tools with .NET Framework 4.8 targeting pack."

Add-Check -Name "Valheim install folder" -Path $ValheimInstall -Fix "Set `$env:VALHEIM_INSTALL to the folder that contains valheim.exe."
Add-Check -Name "valheim.exe" -Path (Join-Path $ValheimInstall "valheim.exe") -Fix "Use Steam to verify Valheim is installed at this path."
Add-Check -Name "Valheim managed assemblies" -Path $managedPath -Fix "Use Steam to verify Valheim is installed correctly."
Add-Check -Name "UnityEngine.CoreModule.dll" -Path (Join-Path $managedPath "UnityEngine.CoreModule.dll") -Fix "Use Steam to verify Valheim files."
Add-Check -Name "Unity.TextMeshPro.dll" -Path (Join-Path $managedPath "Unity.TextMeshPro.dll") -Fix "Use Steam to verify Valheim files."
Add-Check -Name "BepInEx folder" -Path $bepInExPath -Fix "Install BepInEx into the Valheim folder, then run Valheim once."
Add-Check -Name "BepInEx.dll" -Path (Join-Path $bepInExCorePath "BepInEx.dll") -Fix "Install BepInEx into the Valheim folder, then run Valheim once."
Add-Check -Name "0Harmony.dll" -Path (Join-Path $bepInExCorePath "0Harmony.dll") -Fix "Install BepInEx into the Valheim folder, then run Valheim once."
Add-Check -Name "publicized_assemblies folder" -Path $publicizedPath -Fix "Create or copy publicized assemblies into valheim_Data\Managed\publicized_assemblies."
Add-Check -Name "assembly_valheim_publicized.dll" -Path (Join-Path $publicizedPath "assembly_valheim_publicized.dll") -Fix "Publicize assembly_valheim.dll and place the result here."
Add-Check -Name "assembly_guiutils_publicized.dll" -Path (Join-Path $publicizedPath "assembly_guiutils_publicized.dll") -Fix "Publicize assembly_guiutils.dll and place the result here."
Add-Check -Name "assembly_utils_publicized.dll" -Path (Join-Path $publicizedPath "assembly_utils_publicized.dll") -Fix "Publicize assembly_utils.dll and place the result here."
Add-Check -Name "SoftReferenceableAssets_publicized.dll" -Path (Join-Path $publicizedPath "SoftReferenceableAssets_publicized.dll") -Fix "Publicize SoftReferenceableAssets.dll and place the result here."

$missing = @($checks | Where-Object { -not $_.Exists })

Write-Host ""
Write-Host "Valheim install: $ValheimInstall"
Write-Host ""

foreach ($check in $checks) {
    if ($check.Exists) {
        Write-Host "[OK]      $($check.Name)"
    } else {
        Write-Host "[MISSING] $($check.Name)"
        Write-Host "          Expected: $($check.Path)"
        Write-Host "          Fix: $($check.Fix)"
    }
}

Write-Host ""

if ($missing.Count -gt 0) {
    Write-Error "$($missing.Count) dependency check(s) failed. Fix the missing items above, then run this script again."
}

if ($projectFile) {
    Write-Host "All dependency checks passed. Run: dotnet build .\$($projectFile.Name)"
} else {
    Write-Host "All dependency checks passed. Run dotnet build against your mod .csproj file."
}
