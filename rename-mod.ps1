param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$NewModName,

    [Parameter(Position = 1)]
    [string]$Author = "modAuthorName"
)

$ErrorActionPreference = "Stop"

if ($NewModName -notmatch '^[A-Za-z][A-Za-z0-9]*$') {
    Write-Error "Invalid mod name. Use only letters and numbers, starting with a letter."
}

$oldModName = "Template"
$oldAuthor = "modAuthorName"
$oldGuid = "$oldAuthor.$oldModName"
$newGuid = "$Author.$NewModName"
$backupDir = Join-Path (Split-Path -Parent $PSScriptRoot) "$($NewModName)_backup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"

function Replace-InFile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [string]$OldText,

        [Parameter(Mandatory = $true)]
        [string]$NewText
    )

    $content = Get-Content -LiteralPath $Path -Raw
    $content = $content.Replace($OldText, $NewText)
    Set-Content -LiteralPath $Path -Value $content -NoNewline -Encoding UTF8
}

Write-Host "Renaming Valheim mod template"
Write-Host "Old mod: $oldModName"
Write-Host "New mod: $NewModName"
Write-Host "Author: $Author"
Write-Host ""

Write-Host "Creating backup at $backupDir"
New-Item -ItemType Directory -Path $backupDir | Out-Null
Get-ChildItem -LiteralPath $PSScriptRoot -Force |
    Where-Object { $_.Name -notin @(".git", "bin", "obj") } |
    Copy-Item -Destination $backupDir -Recurse -Force

Write-Host "Updating C# files"
Get-ChildItem -LiteralPath $PSScriptRoot -Recurse -Filter "*.cs" |
    Where-Object { $_.FullName -notmatch '\\(bin|obj)\\' } |
    ForEach-Object {
        Write-Host "  $($_.FullName.Substring($PSScriptRoot.Length + 1))"
        Replace-InFile $_.FullName "namespace Template" "namespace $NewModName"
        Replace-InFile $_.FullName "TemplatePlugin" "$($NewModName)Plugin"
        Replace-InFile $_.FullName "ModName = ""Template""" "ModName = ""$NewModName"""
        Replace-InFile $_.FullName "Author = ""$oldAuthor""" "Author = ""$Author"""
        Replace-InFile $_.FullName $oldGuid $newGuid
        Replace-InFile $_.FullName "TemplateLogger" "$($NewModName)Logger"
    }

if (Test-Path -LiteralPath "$PSScriptRoot\Template.csproj") {
    Write-Host "Updating Template.csproj"
    Replace-InFile "$PSScriptRoot\Template.csproj" "<RootNamespace>Template</RootNamespace>" "<RootNamespace>$NewModName</RootNamespace>"
    Replace-InFile "$PSScriptRoot\Template.csproj" "<AssemblyName>Template</AssemblyName>" "<AssemblyName>$NewModName</AssemblyName>"
    Rename-Item -LiteralPath "$PSScriptRoot\Template.csproj" -NewName "$NewModName.csproj"
}

if (Test-Path -LiteralPath "$PSScriptRoot\Properties\AssemblyInfo.cs") {
    Write-Host "Updating Properties\AssemblyInfo.cs"
    Replace-InFile "$PSScriptRoot\Properties\AssemblyInfo.cs" "Template" $NewModName
}

if (Test-Path -LiteralPath "$PSScriptRoot\README.md") {
    Write-Host "Updating README.md"
    Replace-InFile "$PSScriptRoot\README.md" "cd valheimModTemplateWindows" "cd $NewModName"
    Replace-InFile "$PSScriptRoot\README.md" "Template.csproj" "$NewModName.csproj"
}

if (Test-Path -LiteralPath "$PSScriptRoot\Template.sln") {
    Write-Host "Updating Template.sln"
    Replace-InFile "$PSScriptRoot\Template.sln" "Template" $NewModName
    Rename-Item -LiteralPath "$PSScriptRoot\Template.sln" -NewName "$NewModName.sln"
}

if (Get-Command dotnet -ErrorAction SilentlyContinue) {
    Write-Host "Testing build"
    dotnet build "$PSScriptRoot\$NewModName.csproj"
} else {
    Write-Warning "dotnet was not found. Skipping build test."
}

Write-Host ""
Write-Host "Done."
Write-Host "Backup: $backupDir"
