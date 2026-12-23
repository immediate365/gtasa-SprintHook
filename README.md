# SprintHook

An auto-sprint ASI plugin for GTA San Andreas. Holding sprint keeps you at near tap-sprint speed, with no need to tap the key.

This is a source reconstruction of `sprinthook.asi` by **DarkP1xel**, with one change: stamina drains at the game's tap-sprint rate instead of the faster hold-sprint rate.

## Requirements

- GTA San Andreas **1.0 US**. The plugin does not check the game version, and using it with any other version may crash the game.
- An ASI loader.

## Install

1. Download `sprinthook.asi` from the [latest release](https://github.com/immediate365/gtasa-SprintHook/releases/latest).
2. Put it where your ASI loader loads plugins from, usually the game folder (next to `gta_sa.exe`).

If you already have the original `sprinthook.asi`, replace it. To uninstall, delete the file.

## How it works

When it loads, the plugin hooks three functions in the game's memory using MinHook. It does not modify any files on disk. All addresses are for `gta_sa.exe` 1.0 US.

| Function | Address | Change |
|---|---|---|
| `CPad::SprintJustDown` | `0x5407F0` | Returns `false` for two callers, unless the player is driving |
| `CPlayerPed::GetButtonSprintResults` | `0x60A820` | Adds 0.25 to the on-foot sprint result |
| `CPlayerPed::HandleSprintEnergy` | `0x60A550` | Drains stamina at 0.5 instead of 1.0 (not in the original) |

- **`SprintJustDown`:** the two callers are `CPlayerPed::ControlButtonSprint` (return address `0x60A692`) and the crouch-abort check near `CTaskSimpleDuck` (`0x691F16`). The game therefore treats you as holding sprint, and sprinting no longer cancels a crouch. The driving exemption (`m_nPedState`, at `CPed+0x530`, equal to 50) keeps BMX pedaling unchanged.
- **`GetButtonSprintResults`:** with taps blocked, the result while moving on foot goes from 1.0 to 1.25.
- **`HandleSprintEnergy`:** only the drain call in `ControlButtonSprint` (return address `0x60A7A5`) with the hold rate of 1.0 is changed. 0.5 is what the game charges when you tap sprint on the ground. The same change applies to fast swimming, where the game's own tap rate is 0.3. Stamina regeneration is unchanged.

The original only worked under the filename `SprintHookByDarkP1xel.ASI`. That check has been removed, so this version loads under any name.

## Build

Install Visual Studio or its Build Tools with the "Desktop development with C++" workload, which includes CMake, then run:

```bat
.\build.bat
```

The result is `build\Release\sprinthook.asi`.

To build with MinGW instead, use a 32-bit toolchain, such as the MSYS2 MINGW32 shell:

```sh
pacman -S --needed mingw-w64-i686-gcc mingw-w64-i686-cmake mingw-w64-i686-ninja
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

The result is `build/sprinthook.asi`. The plugin must be 32-bit, so CMake refuses to configure a 64-bit build. If you switch toolchains, delete the `build` folder first.

## Credits

- **DarkP1xel** made the original SprintHook. This source was reconstructed by disassembling that plugin. The original binary is not included here.
- [MinHook](https://github.com/TsudaKageyu/minhook) 1.3.4 is included in `libs/minhook` under the BSD 2-Clause license. See [`LICENSE.txt`](libs/minhook/LICENSE.txt).
- Game function names come from gta-reversed and plugin-sdk.
