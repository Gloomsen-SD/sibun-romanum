# Sibun Romanum: C# / Windows Forms

Native Windows desktop port of Andreas Strauch's **Sibun Romanum** (MIT).

## Requirements

- Windows 10/11
- .NET 10 SDK with Windows desktop support

## Run

```powershell
cd CSharp
dotnet run
```

## Build

```powershell
dotnet build -c Release
```

Output: `bin/Release/net10.0-windows/`.

## Standalone Windows build

```powershell
dotnet publish -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true
```

Output: `bin/Release/net10.0-windows/win-x64/publish/`.

## Rules

25 fields start at I–V. Reach VII on every field. NEXT (I–IV) adds to the clicked field; values above VII reset to N. Orthogonal neighbors receive 0, I, II, II respectively. Locked VII fields advance through moss, ochre, terracotta and then reset to N. Four one-use jokers override NEXT. The button below the board toggles Roman/Arabic numerals.

## Notes

The original game mechanics and stone color palette are retained. The stone grain is drawn procedurally using Windows Forms, so its appearance differs slightly from the Python version. No third-party NuGet packages are required.

This source has not been compiled on Windows in the current environment. Build and visual testing on Windows are recommended before release.
