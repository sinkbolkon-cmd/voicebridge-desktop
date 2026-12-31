# VoiceBridge

VoiceBridge is a Windows desktop app for offline speech transcription and translation. It supports 30 selectable languages, several Whisper speech models, three Qwen3 translation models, keyboard shortcuts, and local voice adaptation with VoiceBridge Mini.

This repository contains the project website. Download the Windows installer from the [latest release](../../releases/latest). The installer lets you choose which AI models to download.

## Features

- Dictate text in the original language with **Ctrl + Shift + Space**.
- Dictate and insert a translated version with **Ctrl + Shift + F9**.
- Choose a speech model from VoiceBridge Mini, Whisper Tiny, Base, Small, Large v3 Turbo, and Large v3.
- Choose a translator from Qwen3 1.7B, 4B, and 30B-A3B.
- Correct a transcript and train VoiceBridge Mini locally with your own voice.
- Use the app offline after the selected models are installed.

## Getting started

1. Open the [latest release](../../releases/latest) and download `VoiceBridge-Setup.exe`.
2. Run the installer on 64-bit Windows and choose the models that fit your computer.
3. Open VoiceBridge, select your spoken language, output language, and models.
4. Record from the app or use one of the keyboard shortcuts.

VoiceBridge Mini works before training, but has basic accuracy. It uses Whisper Tiny as a starting point and can be adapted using corrected transcripts. Check important names, numbers, and translations before using them.

## Website

GitHub Pages serves the static files in the repository root. The page uses plain HTML, CSS, and JavaScript. It does not require a build step.

To publish it, open **Settings → Pages**, choose **Deploy from a branch**, select **main** and **/(root)**, then save. The website download button links to the repository’s latest release.

## Models and attribution

The speech models use [Whisper](https://github.com/openai/whisper) through [whisper.cpp](https://github.com/ggml-org/whisper.cpp). Translation uses [Qwen3](https://huggingface.co/Qwen) through [llama.cpp](https://github.com/ggml-org/llama.cpp). Their licenses are supplied with the installer. Large model files are downloaded when selected in the installer.

## Status

VoiceBridge is a Windows desktop project. Recognition speed and accuracy vary by language, microphone, model, and hardware. VoiceBridge Mini’s adaptation was tested with synthetic speech. Results on a new speaker should be checked individually.
