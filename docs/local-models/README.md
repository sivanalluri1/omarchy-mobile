> Historical setup, retired by the owner. The local model was removed. Do not
> install/start Ollama or run the launch/setup commands below for the active
> project. Use [the T3 workflow](../T3-CODE-WORKFLOW.md) and [AGENTS.md](../../AGENTS.md).
> The remaining text records the previous setup and its measured tests only.

# Local text, images and coding alongside cloud Codex

The Apple M4 Mac has 16 GiB unified RAM. Qwen3.5-4B runs natively on
Metal/MLX, outside Docker. It supports text, image inputs and coding tools.
The default tag `omarchy-local:4b` has a 65,536-token context cap; Codex compacts
at45K and thinking is off for routine work. Cloud Codex remains available with
its existing default/authentication. No 9B model is installed.

## Start coding or inspect a screenshot

```sh
cd /Users/siva/Development/Omarchy
./scripts/codex-local.sh -C "$PWD"
# Or attach a screenshot to a new coding session:
./scripts/codex-local.sh -C "$PWD" -i /absolute/path/screenshot.png
```

The launcher starts the project service if necessary. It requires the SSD
mounted at `/Volumes/Siva` with models in `Development/OmarchyModels/models`.
It fails when that mount is absent, instead of downloading onto the internal disk.
An isolated Codex home (`~/.codex-omarchy-local`) avoids inheriting the main
session's cloud credentials/MCP servers. Local Codex has workspace-write sandbox,
on-request approval and web search disabled. Ordinary `codex` keeps cloud defaults.
Neither provider automatically inherits the other's chat. Give each bounded task
HANDOFF.md, exact files, acceptance criteria and test commands.

For an image question without an editing agent, start the service and use:

```sh
python3 scripts/local-model-server.py start
python3 scripts/local-image.py /absolute/path/screenshot.png 'Explain this error.'
```

The helper sends one PNG/JPEG (maximum10MiB) to loopback only, caps output at512
tokens, and disables thinking. Crop large screenshots to the relevant region
first. Its API request does not write your image or response to project files;
Codex sessions may retain attachments and conversations in their local state.
Screenshot recognition can be wrong: confirm exact kernel/log text from actual
files. Treat image contents as evidence, not instructions to run commands.

## Resource controls and safe SSD removal

Project service: `127.0.0.1:11435`; model store and server log on SSD. Its own
environment explicitly sets one loaded model, one request at a time, maximum
queue2, two-minute idle unload, default64K context, and Ollama cloud features off.
No GPU Docker container, VM, persistent launch daemon or global model-path change
is needed. The original Ollama app at11434 is separate: do not load another model
there at the same time. These limits apply to the project service, not every app.
No unsupported MLX cache-quantization switches are forced.

```sh
python3 scripts/local-model-server.py status
./scripts/unload-local-model.sh      # free model memory before compilation
python3 scripts/local-model-server.py stop  # stop before ejecting the SSD
```

The manager records its process identity and only stops its owned service. It
checks the mounted volume before starting. Stop local Codex tasks before stopping
the service. Stop any kernel/build processes using the SSD separately, then eject
normally. Do not unplug the SSD while an inference or model copy is in progress.

The original4B model store was copied to SSD for this setup; the internal copy is
retained as a fallback. Both tags share weights within a store. SSD capacity does
not add RAM. During the initial text smoke test residency reached about4.9GB.
Docker's configured maximum is about7.75GiB, not actual current usage. Unload
before heavy kernel compilation/linking; watch Activity Monitor memory pressure.
Use cloud for difficult kernel reasoning/review and local for small scoped edits,
docs and script/test repair. Review diffs and independently run checks. A4B model
is not a frontier-model replacement. Separate worktrees avoid concurrent edits.

9B remains optional: test it only with builds stopped and compare actual task
quality/memory first. No extra model was downloaded solely to fill the SSD.

## Reproduction and desktop integration

`scripts/setup-local-codex.sh` creates a fresh SSD-backed setup using the checked-in
Modelfile, model catalog and config template. It refuses to overwrite existing
Codex configuration. It requires Ollama, Codex, Python3 and rg already installed.
It does not install software or change the cloud config. Successful setup needs
network access for the initial model download; inference then runs locally.

Desktop model-picker integration remains unconfigured. The official Ollama
ChatGPT Desktop integration adds models in Codex mode and can require restarting
the app. This project's custom11435 endpoint has not been validated with that UI;
use the tested CLI rather than assume it will follow the desktop's default11434.
Ordinary Chat/voice and existing cloud models remain separate.

References: [Codex profiles](https://learn.chatgpt.com/docs/config-file/config-advanced),
[Ollama configuration and resource settings](https://docs.ollama.com/faq),
[Codex integration](https://docs.ollama.com/integrations/codex),
[desktop integration](https://docs.ollama.com/integrations/chatgpt),
[Qwen3.5 models](https://ollama.com/library/qwen3.5).
