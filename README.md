# sts-docker (Slim CPU `huggingface/speech-to-speech` OpenAI Realtime Server)

A slim, CPU-only Docker image for [huggingface/speech-to-speech](https://github.com/huggingface/speech-to-speech) built for **external OpenAI-compatible STT, LLM, and TTS endpoints** (such as `whisper.cpp`, `llama.cpp` / Ollama, and `audio.cpp`), exposing an **OpenAI Realtime (`/v1/realtime`)** WebSocket endpoint compatible with **Open WebUI**.

## What is excluded

Unlike the upstream CUDA Dockerfile, this image uses `python:3.12-slim` with **CPU-only PyTorch** (for Silero VAD) and installs `speech-to-speech --no-deps`, excluding:

- NVIDIA CUDA runtime and CUDA PyTorch wheels
- Local STT/TTS engines (`nano-parakeet`, `faster-qwen3-tts`, `qwentts-cpp-python`)
- Local audio hardware packages (`sounddevice`, `libportaudio2`, `pywebrtc-audio`, `librosa`, `torchaudio`)
- Any bundled model weights

## Image

Published automatically to GitHub Container Registry via GitHub Actions (`linux/amd64`, `linux/arm64`):

```text
ghcr.io/gitlogos/sts-docker:latest
```

## Quick Start

Copy `docker-compose.example.yml` to `compose.yaml`, update your STT, LLM, and TTS URLs/models, and run:

```bash
docker compose up -d
```

Then in **Open WebUI** (Realtime Calls, `>= 0.11.4-dev`), set the Realtime API base URL to:

```text
http://<host>:8765/v1
```

Open WebUI automatically appends `/realtime` to the base URL.
