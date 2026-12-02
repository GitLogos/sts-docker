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

COPY requirements.txt patch_sts.py ./

# Install CPU-only PyTorch (for Silero VAD) and minimal runtime deps only —
# skips CUDA, nano-parakeet, faster-qwen3-tts, qwentts-cpp-python, torchaudio,
# librosa, and local audio hardware packages.
RUN pip install --upgrade pip && \
    pip install torch --index-url https://download.pytorch.org/whl/cpu && \
    pip install -r requirements.txt && \
    pip install --no-deps https://github.com/huggingface/speech-to-speech/archive/refs/heads/main.tar.gz && \
    python patch_sts.py && rm patch_sts.py && \
    python -c "import nltk; nltk.download('punkt_tab'); nltk.download('averaged_perceptron_tagger_eng')" && \
    python -c "import speech_to_speech.cli, speech_to_speech.s2s_pipeline, speech_to_speech.api.openai_realtime.server, speech_to_speech.STT.openai_compatible_handler, speech_to_speech.LLM.chat_completions_language_model, speech_to_speech.TTS.openai_compatible_handler, speech_to_speech.VAD.smart_turn; from speech_to_speech.TTS.openai_compatible_handler import _sanitize_tts_text; assert _sanitize_tts_text('**Prego!!!** 😊 — ok...') == 'Prego! , ok.'" && \
    speech-to-speech --help >/dev/null

EXPOSE 8765

ENTRYPOINT ["speech-to-speech"]
CMD ["serve", "--host", "0.0.0.0", "--port", "8765", "--stt", "openai", "--llm_backend", "chat-completions", "--tts", "openai"]