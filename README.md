# omarchy-mobile — SM-P613 development

Goal: boot a usable native Arch Linux ARM / Omamobile (Omarchy mobile) environment
on the Samsung Galaxy Tab S6 Lite 2022 Wi-Fi, SM-P613 / gta4xlveu.

**Current mainline status:** Linux 7.3.3 and systemd RAM-root boot/USB recovery are
verified. The battery thermistor correction passed actual-device testing. Touch
still fails, graphics has a deferred panel probe, and no mainline desktop has run.
The next touch diagnostic kernel is built but not packaged/flashed. Start from
[HANDOFF.md](HANDOFF.md), not the older prototype instructions.

The dedicated tablet is authorized for development, including necessary previous
OS/userdata replacement. Preserve unique device material, normal boot trust and
recovery. The last session ended with tablet poweroff and SSD ejection; verify
live availability/state before continuing.

## Continue in T3 Code

Open `/Users/siva/Development/Omarchy`, select Google/Antigravity as the primary
provider, and follow [the step-by-step guide and prompts](docs/T3-CODE-WORKFLOW.md).
OpenCode handles small offline tasks, Anthropic Claude scoped implementation or
independent review, and Codex consequential milestone reviews.
The owner removed the local model; Ollama is not part of the active workflow.
The local T3 project now has a saved Google default, native quota fallback and
agent-managed task routing: [setup and limits](docs/T3-AUTOMATIC-ROUTING.md).

- [Shared on-demand skills](.agents/SKILLS.md) and [selection/usage guide](docs/WORKSPACE-SKILLS.md)
- [Shared agent instructions](AGENTS.md) and [Google entry point](GEMINI.md) and [Claude entry point](CLAUDE.md)
- [Current handoff](HANDOFF.md), [plan](PLAN.md), [architecture](ARCHITECTURE.md), [progress](PROGRESS.md)
- [Mainline input/graphics investigation](docs/mainline-input-graphics.md)
- [Bounded input trial](docs/mainline-input-test-plan.md)
- [Validated thermistor correction](docs/temperature-investigation.md)
- [Mainline firmware/service contract](docs/mainline-firmware-services.md)
- [Boot-chain preparation](docs/gate2-boot-chain.md)

## Historical work

The 4.14/BusyBox/KGSL prototype was shelved. Its native desktop, touch/S Pen,
audio and suspend evidence is historical and does not establish mainline support.
Historical files remain for reference: [shelving record](docs/SHELVED.md),
[old steps](STEPS.md), [graphics](docs/graphics-bringup.md),
[input](docs/input-bringup.md), [audio](docs/audio-bringup.md),
[power](docs/power-bringup.md) and [old local-model setup](docs/local-models/README.md).

Source, tests and sanitized evidence belong in Git; private keys, firmware,
identifiers/calibration, images and build outputs stay outside Git on SSD.
Update evidence/handoff and commit/push each successful milestone. Hardware
failures stay unchecked until an actual passing trial establishes the behavior.
