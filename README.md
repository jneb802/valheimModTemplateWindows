# Valheim Windows Mod Template

A minimal template for creating Valheim mods with BepInEx on Windows.

## Prerequisites

- Windows with Valheim installed through Steam
- .NET SDK 8.0 or newer
- BepInEx installed in the Valheim folder
- Publicized assemblies in `valheim_Data\Managed\publicized_assemblies`

## Quick Start

```powershell
cd valheimModTemplateWindows
powershell -ExecutionPolicy Bypass -File .\check-dependencies.ps1
powershell -ExecutionPolicy Bypass -File .\rename-mod.ps1 YourModName YourAuthorName
dotnet build .\YourModName.csproj
```

The built DLL will be in `bin\Debug`. Copy it to `Valheim\BepInEx\plugins`.

You can also build and install the template DLL in one step:

```powershell
.\build.ps1 -Configuration Debug -Install
```

## Configuration

By default, `Environment.props` uses:

```text
C:\Program Files (x86)\Steam\steamapps\common\Valheim
```

If your Steam library is somewhere else, set one or more environment variables before building:

```powershell
$env:VALHEIM_INSTALL = "D:\SteamLibrary\steamapps\common\Valheim"
$env:VALHEIM_MANAGED = "$env:VALHEIM_INSTALL\valheim_Data\Managed"
$env:BEPINEX_PATH = "$env:VALHEIM_INSTALL\BepInEx"
$env:PUBLICIZED_PATH = "$env:VALHEIM_MANAGED\publicized_assemblies"
```

## Dependency Check

Run this before building:

```powershell
powershell -ExecutionPolicy Bypass -File .\check-dependencies.ps1
```

The default Valheim path is:

```text
C:\Program Files (x86)\Steam\steamapps\common\Valheim
```

If the user's Valheim folder is somewhere else:

```powershell
powershell -ExecutionPolicy Bypass -File .\check-dependencies.ps1 -ValheimInstall "D:\SteamLibrary\steamapps\common\Valheim"
```

The most common missing dependency is:

```text
valheim_Data\Managed\publicized_assemblies
```

This project expects these files in that folder:

```text
assembly_valheim_publicized.dll
assembly_guiutils_publicized.dll
assembly_utils_publicized.dll
SoftReferenceableAssets_publicized.dll
```

If the build reports missing `BepInEx`, `0Harmony`, or Unity/Valheim assemblies, run `powershell -ExecutionPolicy Bypass -File .\check-dependencies.ps1` and fix the missing items it reports.

## License

MIT
