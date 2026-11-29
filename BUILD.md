# Building Alice Co-op

## Requirements

- Windows 10/11
- **Visual Studio 2026** (Community is fine) with the workload **"Desktop development with C++"**
  - The project uses platform toolset **v145** and the Windows 10/11 SDK (`WindowsTargetPlatformVersion 10.0`).
  - With an older Visual Studio, right-click the project → *Retarget Projects* / change *Platform Toolset* to the one you have.
- No external libraries. Only the Windows SDK.

## Steps

1. Clone or download this repository.
2. Open **`xinput1_3.slnx`** in Visual Studio.
3. In the toolbar select configuration **Release** and platform **x86** (`Win32`).
   - `alice.exe` is a **32-bit** program, so the DLL **must** be x86. An x64 build will not load.
4. *Build → Build Solution* (`Ctrl+Shift+B`).
5. The result is:

   ```
   Release\xinput1_3.dll
   ```

The Release build links the C runtime statically (`/MT`), so players don't need the Visual C++ Redistributable.

The exported functions are defined in `xinput1_3.def` (ordinals 2–5, same as the system `xinput1_3.dll`); the DLL loads the real one from the Windows system folder and forwards the calls.

## Testing

1. Copy `Release\xinput1_3.dll` and the files in `launcher\` to the game's `bin` folder (where `alice.exe` is).
2. Copy `zzz_coop_aliceb.pk3` (from the release zip) to the game's `base` folder, or set `ModeloCliente1=` (empty) in `alice-coop.ini`.
3. Start with the launcher. The DLL writes a log per process: `bin\alice-coop_<PID>.log`.

## Making a release zip

From PowerShell in the repository folder (after building Release | x86):

```powershell
powershell -ExecutionPolicy Bypass -File .\make-release.ps1 -Version 0.38
```

It creates `dist\Alice-Coop-v0.38.zip` with this layout (extract to the game's root folder):

```
bin\xinput1_3.dll
bin\Alice-Coop-Launcher.ps1
bin\Alice-Coop.bat
bin\Alice-Coop.ico
bin\Crear-Acceso-Directo.bat
base\zzz_coop_aliceb.pk3
README.txt
SHA256.txt
```

and prints the SHA-256 of the DLL, the pk3 and the zip.

## Verifying a download

```powershell
Get-FileHash .\bin\xinput1_3.dll -Algorithm SHA256
```

Compare with the hash published on the release page / Nexus description.
