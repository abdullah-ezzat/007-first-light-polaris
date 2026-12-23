<p align="center">
  <img src="docs/polaris.svg" width="100%" alt="Polaris for 007 First Light — startup fix and parallel shaders, game build 1.1.1">
</p>
<p align="center">
  <a href="https://github.com/abdullah-ezzat/007-first-light-polaris/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/abdullah-ezzat/007-first-light-polaris?style=flat-square&amp;label=release&amp;color=F5B84C&amp;labelColor=142238"></a>
  <a href="https://github.com/abdullah-ezzat/007-first-light-polaris/releases"><img alt="Release downloads" src="https://img.shields.io/github/downloads/abdullah-ezzat/007-first-light-polaris/total?style=flat-square&amp;color=F5B84C&amp;labelColor=142238"></a>
  <img alt="Game version 1.1.1" src="https://img.shields.io/badge/game-1.1.1-97C6FF?style=flat-square&amp;labelColor=142238">
  <img alt="Windows x64" src="https://img.shields.io/badge/Windows-x64-97C6FF?style=flat-square&amp;labelColor=142238">
  <img alt="Tested on RX 590 8 GB" src="https://img.shields.io/badge/tested-RX%20590%208GB-97C6FF?style=flat-square&amp;labelColor=142238">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-7EE3BC?style=flat-square&amp;labelColor=142238"></a>
</p>
<p align="center">
  <a href="https://github.com/abdullah-ezzat/007-first-light-polaris/releases/latest/download/FirstLight-Polaris.zip"><strong>Download the installer ZIP</strong></a>
  &nbsp; · &nbsp; <a href="#install">Install</a>
  &nbsp; · &nbsp; <a href="#troubleshooting">Troubleshooting</a>
  &nbsp; · &nbsp; <a href="https://github.com/abdullah-ezzat/007-first-light-polaris/issues/new/choose">Report a problem</a>
</p>

**Polaris** is a Windows add-on for [Ibrahim Khaled’s RX580 fix](https://github.com/ibr3himkhaled/007-first-light-rx580-fix). It tackles two problems with *007 First Light* on the RX 590 — a black screen followed by an `amdxc64.dll` crash, and shader workers waiting on one another during preload.

The installer builds a separate launch folder from files you already have. It leaves `Retail`, your AMD driver and the Windows pagefile alone.

> [!IMPORTANT]
> **Game 1.1.1 only.** You need your own game installation and the original RX580 **v1.1.1** package. This download contains scripts and documentation only. The installer checks the four input files against [known SHA-256 hashes](docs/compatibility.md#file-verification).

## Install

1. **Close the game.** Check that `Retail\007FirstLight.exe` shows file version `1.1.1.0` under **Properties → Details**.
2. [Download FirstLight-Polaris.zip](https://github.com/abdullah-ezzat/007-first-light-polaris/releases/latest/download/FirstLight-Polaris.zip) and extract it. Put the **Polaris** folder beside **Retail** and **Runtime**.
3. Put [the original RX580 v1.1.1 ZIP](https://github.com/ibr3himkhaled/007-first-light-rx580-fix#installation) beside `Install.bat`. Skip this step if those exact four files are already installed in `Retail`. You can leave the separate `version.dll` add-on out.
4. Double-click **Install.bat**. Wait for **Verified RX590-Parallel**, then use **Play.bat** each time you play.

```text
007 First Light/
├── Retail/
├── Runtime/
└── Polaris/
    ├── Install.bat
    ├── Play.bat
    ├── Play-Serial.bat
    ├── Check.bat
    ├── Polaris.ps1
    └── 007-First-Light-RX580-D3D12-Fix-v1.1.1.zip  ← if needed
```

The first run creates `RX590-Parallel` beside `Retail`. Allow room for a copy of the launch files and a growing shader cache. Save space by leaving serial mode uninstalled unless you need it.

## What the launchers do

| File | Use it to |
| --- | --- |
| **Install.bat** | Build the parallel copy once. A repeat install checks the existing copy and keeps its cache. |
| **Play.bat** | Verify the parallel files and launch from the correct working directory. |
| **Check.bat** | Verify the parallel copy without starting the game. |
| **Play-Serial.bat** | Build and launch a separate fallback with the startup fixes and original graphics locking. Keep the upstream ZIP or installed inputs available for its first run. |

## Test results

**38,306 / 38,306 graphics pipelines completed.** The game reached the first-run settings screen without crashing on the test PC. The run took about 22 minutes from launch using a partially populated cache.

| Test PC | Observed result |
| --- | --- |
| Radeon RX 590 8 GB · Ryzen 5 3600 | 12 game workers received CPU time |
| Windows 11 x64 · 16 GB RAM · 12 GB pagefile | Less than 1 GB of system commit headroom remained near the end |
| Worker CPU time during two short samples | About 1 logical processor with the original lock, 7.9 with parallel compilation |

Worker activity varies by shader and available CPU time. These samples measure concurrency. They cannot predict your total loading time. Full gameplay, other GPUs and cold-cache completion remain unverified.

> [!TIP]
> Close unused memory-heavy apps before preloading. The screen may stay black with audio for a while. Once the percentage advances, let it finish. Exit through the game menu so the cache can be saved.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Missing file or source mismatch | Check the [expected package and hashes](docs/compatibility.md#file-verification). Keep the upstream ZIP's original filename. |
| PowerShell refuses the script | Verify the ZIP against the release checksum and review the scripts. See [Windows setup](docs/compatibility.md#windows-setup). |
| Black screen followed by a crash | Run **Check.bat**. Keep `version.dll`, `sl.interposer.dll` and extra graphics wrappers out of the generated folder. |
| Parallel mode crashes or hangs | Close the game and try **Play-Serial.bat**. Include the last percentage and which mode worked in a [bug report](https://github.com/abdullah-ezzat/007-first-light-polaris/issues/new/choose). |
| Progress differs between modes | Each folder keeps its own shader cache. An empty `.cache.write` during a session can be normal. |

## Rollback

Close the game. Launch your previous `Retail` setup directly. To remove this add-on, move the generated `RX590-Parallel`, optional `RX590-Serial`, and `Polaris` folders outside the game directory. Keep your original `Retail` and `Runtime` folders. Preserve the generated folders until you have backed up any local settings or saves you want.

[Technical notes and compatibility](docs/compatibility.md) · [Release history](CHANGELOG.md) · [Issues](https://github.com/abdullah-ezzat/007-first-light-polaris/issues)

## Credits and license

- [Ibrahim Khaled / ibr3himkhaled](https://github.com/ibr3himkhaled/007-first-light-rx580-fix) created the original RX580 compatibility package. Please get that package from its author.
- [VKD3D-Proton](https://github.com/HansKristian-Work/vkd3d-proton) provides the Direct3D 12 to Vulkan translation technology.
- [abdullah-ezzat](https://github.com/abdullah-ezzat) maintains this independent installer and the RX 590 test notes.

The [MIT license](LICENSE) covers this project's original scripts, artwork and documentation. Game files, third-party fixes and trademarks remain with their owners. This is an unofficial community project with no affiliation with IO Interactive, AMD or the upstream projects.
