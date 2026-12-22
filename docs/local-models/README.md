# Local coding alongside cloud Codex

This Mac has an Apple M4 and 16 GiB shared RAM. Ollama 0.40.25 runs
Qwen3.5-4B natively using the Metal/MLX GPU backend, outside Docker.
`omarchy-local:4b` reuses the downloaded 4.0 GB model with a 65,536-token
context cap. No 9B model was installed: internal space is about 15 GiB after
this download, and large builds need memory headroom.

## Start and stop

From this repository:

```sh
./scripts/codex-local.sh -C /Users/siva/Development/Omarchy
./scripts/unload-local-model.sh
```

The launcher uses `~/.codex-omarchy-local`, a dedicated Codex home with local
provider/catalog and no inherited cloud credentials/plugins. The provider is
`http://127.0.0.1:11434/v1/` using the Responses protocol. Ordinary `codex`
keeps the existing cloud configuration. A separate `omarchy-local` profile also
exists in the usual Codex home, but the isolated launcher is preferred because
inherited skills/plugins made the initial test prompt much larger.

Local settings: 64K context, compaction at 45K, thinking off for bounded routine
work, workspace-write sandbox with on-request approvals, web search disabled.
No API key or paid cloud service is required for local inference. Codex may
attempt optional plugin metadata requests; those are not model inference.

`launchctl` session settings request one loaded model and one parallel request:
`OLLAMA_MAX_LOADED_MODELS=1`, `OLLAMA_NUM_PARALLEL=1`. These apply when Ollama
starts; they are not permanent login settings. The tested MLX runner reported
parallel=1. Only one local request should be active. Unload before kernel builds
or linking. Docker's configured maximum is approximately 7.75 GiB, not its actual
current usage. Watch Activity Monitor memory pressure and `ollama ps`; an SSD
adds storage, not RAM. No unrelated Docker resources were removed.

## Work allocation

Use cloud Codex for difficult kernel reasoning, architecture and review. Use the
local model for small scoped edits, scripts, documentation and test repair.
Supply HANDOFF.md plus exact files, acceptance criteria and test commands; neither
provider automatically inherits another chat. Inspect the diff and independently
run relevant tests. A 4B model is not equivalent to a frontier model. Use separate
Git worktrees if two sessions edit concurrently. Hardware remains paused.

A quantized 9B model is an optional later experiment with builds stopped and more
disk space; do not download it just to keep it loaded beside 4B.

## Desktop picker

Ollama's current ChatGPT Desktop integration supports local models in Codex mode
alongside native cloud models. It does not replace ordinary Chat/voice. Desktop
integration is not yet enabled or validated here: use Ollama → Apps → ChatGPT
Desktop, select `omarchy-local:4b`, and follow its restart prompt after saving
this session. CLI local inference is independent of that UI setup.

## Reproduction

Model definition is in Modelfile. Create it with
`ollama create omarchy-local:4b -f docs/local-models/Modelfile`.
The profile example shows the provider/settings; replace `__CODEX_HOME__` with
the directory containing your model catalog. Ollama generated the original
catalog through its Codex integration. User configuration/authentication is not
tracked in this repository. The original cloud config SHA256 was
`aa563bbb7d6ca256fdb81cdb64757120679f572d8f4a42c31f26aab53212873c`.

References: [Codex profiles](https://learn.chatgpt.com/docs/config-file/config-advanced),
[Ollama Codex integration](https://docs.ollama.com/integrations/codex),
[desktop integration](https://docs.ollama.com/integrations/chatgpt),
[Qwen3.5 models](https://ollama.com/library/qwen3.5).
