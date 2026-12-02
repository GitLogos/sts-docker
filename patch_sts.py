import os
import pathlib
import re

import speech_to_speech.LLM.chat_completions_language_model as llm_mod
import speech_to_speech.TTS.openai_compatible_handler as tts_mod

# 1. Frame mid-history system messages up front for llama.cpp chat templates.
llm_path = pathlib.Path(llm_mod.__file__)
llm_src = llm_path.read_text(encoding="utf-8")
target_llm = "allow_mid_history_system_role=True"
assert target_llm in llm_src, "expected allow_mid_history_system_role=True not found"
llm_path.write_text(llm_src.replace(target_llm, "allow_mid_history_system_role=False", 1), encoding="utf-8")

# 2. Sanitize non-speech symbols before TTS while preserving natural sentence punctuation.
tts_path = pathlib.Path(tts_mod.__file__)
tts_src = tts_path.read_text(encoding="utf-8")
helper = '''
def _sanitize_tts_text(text: str) -> str:
    import os as _os
    import re as _re
    import unicodedata as _ud

    text = text.replace("\\u2026", ".").replace("\\u2014", ", ").replace("\\u2013", ", ")
    text = _re.sub(r"\\.{2,}", ".", text)
    text = _re.sub(r"!{2,}", "!", text)
    text = _re.sub(r"\\?{2,}", "?", text)
    if _os.getenv("STS_TTS_REPLACE_EXCLAMATION", "").strip().lower() in {"1", "true", "yes"}:
        text = text.replace("!", ".")
    # Keep letters, numbers, whitespace, and core spoken punctuation (. , ? ! : ; ' -)
    kept = []
    for ch in text:
        if ch in ".,?!:;'-" or ch.isspace() or _ud.category(ch)[0] in ("L", "N"):
            kept.append(ch)
        else:
            kept.append(" ")
    return _re.sub(r"\\s+", " ", "".join(kept)).strip()

'''
target_tts = '            "input": text,'
assert target_tts in tts_src, 'expected "input": text, not found in openai_compatible_handler.py'
tts_src = tts_src.replace("class SpeechRequestCancelled", helper + "class SpeechRequestCancelled", 1)
tts_src = tts_src.replace(target_tts, '            "input": _sanitize_tts_text(text),', 1)
tts_path.write_text(tts_src, encoding="utf-8")
print("Patched LLM and TTS handlers successfully.")