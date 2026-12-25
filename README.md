# Omamobile on the Samsung Galaxy Tab S6 Lite (2022 Wi-Fi)

Native Arch Linux ARM with the Omamobile (Omarchy mobile) desktop on the
SM-P613 / `gta4xlveu` (Snapdragon 720G, SM7125), on a mainline Linux 7.3.3 kernel
with no Android underneath.

This is a development port tested on **one tablet**. There is no installer. It is
not part of Omamobile. It does not apply to the 2020 model (SM-P610 / SM-P615,
Exynos 9611), which is different hardware; the LTE SM-P619 is untested.

## Status (2026-12-24)

The tablet starts from its own storage into the Omamobile home screen, without a
computer. The links go to the test records.

| Part | State |
| --- | --- |
| Start from internal storage | Works, cold start included ([record](docs/build-records/input-graphics/gate4-persistent-root-first-boot.json)) |
| Display, GPU | Work: 1200x2000 at 60 Hz, Adreno 618 with freedreno ([record](docs/build-records/input-graphics/gate4-hyprland-freedreno-hardware-pass.json)) |
| Touch, gestures, on-screen keyboard | Work ([record](docs/build-records/input-graphics/gate4-omamobile-shell-ram-trial.json)) |
| S Pen | Works: pointer, pressure, hover, side button. No tilt; palm rejection untested ([record](docs/build-records/input-graphics/gate5-s-pen-trial.json)) |
| Wi-Fi | Works, 5 GHz tested ([record](docs/build-records/input-graphics/gate4-speaker-wifi-trial.json)) |
| Bluetooth | Audio playback works; calls untested ([record](docs/build-records/input-graphics/gate5-bluetooth-trial.json)) |
| Speakers, built-in microphone | Work ([record](docs/build-records/input-graphics/gate5-microphone-trial.json)) |
| Front camera | Works; no colour calibration ([record](docs/build-records/input-graphics/gate5-front-camera-trial.json)) |
| Battery level and temperature | Read correctly ([record](docs/build-records/temperature/hardware-validation.json)) |
| USB network to a computer | Unreliable: the link can drop until the cable is replugged |
| Charging | **Not managed by Linux.** Do not leave it charging unattended |
| Rear camera, headset jack, suspend, sensors and rotation | Not working yet |
| Long sessions | Untested |
| Installing | By Heimdall in Download Mode. The bootloader also has fastboot, but only queries were tried ([record](docs/build-records/bootloader-fastboot.json)) |

What comes next is in [HANDOFF.md](HANDOFF.md).

## Before you try any of this

Flashing can make a tablet unusable, and unlocking the bootloader erases it and
permanently trips Knox. The scripts were written for one tablet and check for its
exact state. Back up every partition except `userdata` and `super` first, by device node because
some share a name, keep the matching stock firmware, and never write `efs`, `persist`, the modem partitions or
the bootloader.

## Where things are

| Path | What |
| --- | --- |
| [patches/mainline](patches/mainline) | Kernel fixes on top of the base series |
| [modules](modules) | S Pen and front camera modules |
| [packages/omamobile-device-gta4xlveu](packages/omamobile-device-gta4xlveu) | Device package for the installed system |
| [docs/gate4-device-package.md](docs/gate4-device-package.md) | How the installed system is built and starts |
| [docs/build-records](docs/build-records) | Test and build records, failures included |
| [HANDOFF.md](HANDOFF.md) | Current technical state and next step |

Private keys, firmware, calibration, device identifiers and images are never
committed.

## Credits

The kernel starts from the 25-patch series in
[pliskin-industrie/gta4xlve-pmos](https://github.com/pliskin-industrie/gta4xlve-pmos),
which builds on [mikroffarad's `gta4xlve-dev` tree](https://github.com/mikroffarad/linux/tree/gta4xlve-dev).
The board device tree and the panel, touch and audio groundwork come from there.
The camera support follows George Chan's SC7180 series on linux-media. The desktop is
[Omamobile](https://github.com/omamobile/omamobile) and [Omarchy](https://omarchy.org).

## Licence

The project's own work is [MIT](LICENSE). Kernel modules, kernel patches, device trees
and kernel configurations are [GPL-2.0-only](LICENSES/GPL-2.0-only.txt), and patches to
other projects keep those projects' licences. [REUSE.toml](REUSE.toml) says which licence
covers which file. No firmware or other proprietary file is included or licensed here.

## For contributors and coding agents

Start with [HANDOFF.md](HANDOFF.md) and the rules in [AGENTS.md](AGENTS.md)
(entry points: [CLAUDE.md](CLAUDE.md), [GEMINI.md](GEMINI.md)). See also the
[T3 Code workflow](docs/T3-CODE-WORKFLOW.md), [task routing](docs/T3-AUTOMATIC-ROUTING.md)
and [shared skills](.agents/SKILLS.md).

[PLAN.md](PLAN.md) has the roadmap, [ARCHITECTURE.md](ARCHITECTURE.md) the design and
[PROGRESS.md](PROGRESS.md) the history. The first attempt, on Samsung's 4.14 kernel, was
shelved; [docs/SHELVED.md](docs/SHELVED.md), [STEPS.md](STEPS.md) and
[the old acceptance matrix](docs/acceptance-matrix.md) describe it, and its results
do not apply to the mainline port.
