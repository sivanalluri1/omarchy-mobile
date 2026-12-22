# Local Codex smoke test

Ollama0.40.25, Codex0.154.0, Qwen3.5-4B MLX, AppleM4/16GiB.
Provider: loopback Responses API, dedicated Codex home, 64K context,
thinking disabled. No tablet access.

An isolated two-file fixture contained a Celsius conversion dividing integer
deci-Celsius by1000. Tests covered289→28.9, -50→-5.0 and0→0.
The local agent read files, observed two failing tests, changed the production
function to divide by10 and ran all three tests successfully. The supervising
session independently reran all three and checked the resulting source.
Tests were unchanged. The agent tried incorrect filenames initially and briefly
used a temporary file; its prose also contained an incorrect numerical example.
This is a small tool-use smoke test, not a kernel-coding quality benchmark.

Observed residency during tool use: about4.9GB, 100%GPU, MLX, context65536.
Memory-pressure tool reported27% system-wide free during early inference.
An initial attempt inherited excessive cloud skills/plugins and was stopped;
the isolated environment reduced the initial runner prompt to4535 tokens.
A nonfatal optional plugin metadata request received401 without cloud credentials.
No cloud authentication was copied. Global cloud config hash matches its original.
