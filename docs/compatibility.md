# Compatibility and verification

[Back to the installer](../README.md) · [Download the release](https://github.com/abdullah-ezzat/007-first-light-polaris/releases/latest)

## Supported inputs

Use Windows x64 with Windows PowerShell 5.1 and a writable game directory. The tested installation reported **1.1.1.0**. Confirm that `Retail` contains `PipelineCache.bin` and the game's own `D3D12\D3D12Core.dll`. Keep that nested DLL in place.

The installer looks for `007-First-Light-RX580-D3D12-Fix-v1.1.1.zip` first in the installer folder and then in the game root. If neither exists, it reads the four upstream files from `Retail`. Use the original package from [Ibrahim Khaled](https://github.com/ibr3himkhaled/007-first-light-rx580-fix). A ZIP with duplicate input filenames will be rejected. The installer never downloads a game file or a driver.

## Windows setup

Compare the downloaded ZIP's SHA-256 with the checksum on the [release page](https://github.com/abdullah-ezzat/007-first-light-polaris/releases/latest). From the folder containing the download, run this in PowerShell.

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath '.\FirstLight-Polaris.zip'
```

The BAT files request RemoteSigned for the child PowerShell session. They leave saved execution policy settings alone. Windows can mark downloaded scripts as coming from the internet. If the ZIP is trusted after verification and review, open the ZIP's **Properties** and use **Unblock** if available before extracting again. Follow your administrator's policy on managed PCs. Leave antivirus protection enabled.

## File verification

SHA-256 digests below identify the **upstream package inputs**, including the upstream modified executable. A clean store executable is expected to have a different digest. The installer can read the upstream files directly from the ZIP, so you can leave your original game files in place.

| Upstream input | SHA-256 |
| --- | --- |
| `007FirstLight.exe` | `5507B7E75BCBCE50505236BE6AA326DADD63DBF4B5C940234586FD37491AF81E` |
| `d3d12.dll` | `951A82E5240013E4230920E684CC855437C24C35944A12F33E555C1442670076` |
| `d3d12core.dll` | `9550DEC95A3FED14E1E2AC9A2CCE3CC817F69ABF35DAFB3388F1DB32C1692E1A` |
| `dxgi.dll` | `C06CE3C4D327780915D857BEEEBE9C196CB4A59D306504B42A5F76DF06307CFB` |

| Generated file | SHA-256 |
| --- | --- |
| `007FirstLight.exe` | `FEF96D331A8912A265BE54076E627AC180D22C1426E5C6FE72C9EA64BC60C1E0` |
| `vkf12.dll` | `40859CC73FF209DF9EE99E2EE903407E3FB7DE4B3F77EB049AD7DED172586844` |
| `vkf12core.dll` parallel | `9715D4A1D3D8140F29AF8F3A3D44475DC8AAE0961BCD60AA6390D3EEE2EA7873` |
| `vkf12core.dll` serial | `2823D4F21D2B9B301915DDDDF196C261A8B4C58119853E87A5A2616AC956B397` |
| `dxgi.dll` | Same as upstream |

A hash match identifies a specific build. It does not certify the source of a third-party download. If a check fails, stop and confirm the version. Avoid combining files from different game builds.

## What changes

1. The executable and the two translation DLLs reference `vkf12.dll` and `vkf12core.dll` locally. This keeps the standard Direct3D names available to native components.
2. The executable takes its built-in fallback for an optional AMD Direct3D extension query. The launcher leaves the installed AMD files and settings alone. It omits the optional `version.dll` hook and NVIDIA Streamline interposer from the new copy.
3. The engine starts with the detected logical processor count instead of reserving two by default. Its existing bounds and lower override remain. The shared worker pool also handles non-shader tasks.
4. In parallel mode the game-local translation DLL uses shared access at 12 sites for shader translation and Vulkan object creation. The change includes the corresponding release calls on error paths. Per-object cache locks remain unchanged. Serial mode retains the original exclusive locking at those sites.

## Rebuild and recovery

A successful install places the verified folder beside `Retail`. The copied launch files may include locally installed mods, settings and caches. Keep the generated folders private. No game data belongs in a public issue or pull request.

If a previous install fails validation, close the game, move the affected generated folder aside, then run the installer again. Failed installs may leave a temporary `.polaris-…` folder in the game root. Check the exact path in the error message before removing it. Never copy this build over a newer game version.

## Test boundary

The parallel setup was tested through shader preload and the first-run settings screen on a single RX 590 system with AMD module version `31.0.21925.1001`. The test reused about 394 MB of saved cache. The serial build was checked byte for byte against the earlier working startup configuration. Neither mode has a full gameplay or multi-GPU stability claim.
