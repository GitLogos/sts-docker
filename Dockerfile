FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        libsndfile1 && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .

# Install CPU-only PyTorch (for Silero VAD) and minimal runtime deps only —
# skips CUDA, nano-parakeet, faster-qwen3-tts, qwentts-cpp-python, torchaudio,
# librosa, and local audio hardware packages.
RUN pip install --upgrade pip && \
    pip install torch --index-url https://download.pytorch.org/whl/cpu && \
    pip install -r requirements.txt && \
    pip install --no-deps https://github.com/huggingface/speech-to-speech/archive/refs/heads/main.tar.gz && \
    python -c "import pathlib, speech_to_speech.LLM.chat_completions_language_model as m; p = pathlib.Path(m.__file__); s = p.read_text(); target = 'allow_mid_history_system_role=True'; assert target in s, 'expected flag not found'; p.write_text(s.replace(target, 'allow_mid_history_system_role=False', 1))" && \
    python -c "import nltk; nltk.download('punkt_tab'); nltk.download('averaged_perceptron_tagger_eng')" && \
    python -c "import speech_to_speech.cli, speech_to_speech.s2s_pipeline, speech_to_speech.api.openai_realtime.server, speech_to_speech.STT.openai_compatible_handler, speech_to_speech.LLM.chat_completions_language_model, speech_to_speech.TTS.openai_compatible_handler, speech_to_speech.VAD.smart_turn" && \
    speech-to-speech --help >/dev/null

EXPOSE 8765

ENTRYPOINT ["speech-to-speech"]
CMD ["serve", "--host", "0.0.0.0", "--port", "8765", "--stt", "openai", "--llm_backend", "chat-completions", "--tts", "openai"]
