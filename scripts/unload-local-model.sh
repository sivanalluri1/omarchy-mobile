#!/bin/sh
set -eu
ollama stop omarchy-local:4b
ollama stop qwen3.5:4b
ollama ps
