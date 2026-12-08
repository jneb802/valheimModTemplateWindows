# Valheim Windows Mod Template

A minimal template for creating Valheim mods with BepInEx on Windows.

## Prerequisites

- Windows with Valheim installed through Steam
- .NET SDK 8.0 or newer
- BepInEx installed in the Valheim folder

You do not need to make publicized assemblies. The build makes them for you (see below).

## Quick Start

```powershell
cd valheimModTemplateWindows
powershell -ExecutionPolicy Bypass -File .\check-dependencies.ps1
powershell -ExecutionPolicy Bypass -File .\rename-mod.ps1 YourModName YourAuthorName
dotnet build .\YourModName.csproj
```

The built DLL will be in `bin\Debug`. Copy it to `Valheim\BepInEx\plugins`.

You can also build and install the DLL in one step:

```powershell
.\build.ps1 -Configuration Debug -Install
```

## Publicized Assemblies

Much of Valheim's code is private. A publicized assembly is a copy of a game DLL with everything made public, so your mod can use that code.

This template uses [BepInEx.AssemblyPublicizer.MSBuild](https://github.com/BepInEx/BepInEx.AssemblyPublicizer). Each build reads these DLLs from `valheim_Data\Managed` and writes public copies into `obj\`:

```text
assembly_valheim.dll
assembly_guiutils.dll
assembly_utils.dll
SoftReferenceableAssets.dll
```

The build does not change your game files. After a Valheim update, the next build uses the new DLLs. You do not need a `publicized_assemblies` folder. The first build downloads the package from NuGet, so it needs an internet connection.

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
```

## Dependency Check

Run this before building:

```powershell
powershell -ExecutionPolicy Bypass -File .\check-dependencies.ps1
```

If your Valheim folder is not in the default place:

```powershell
powershell -ExecutionPolicy Bypass -File .\check-dependencies.ps1 -ValheimInstall "D:\SteamLibrary\steamapps\common\Valheim"
```

If the build reports missing `BepInEx`, `0Harmony`, or Unity or Valheim assemblies, run the dependency check and fix the items it reports.

## License

MIT
