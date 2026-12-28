# GLaDOS voice

A local text-to-speech setup that speaks any text in the voice of GLaDOS from
the *Portal* games.

It uses community GLaDOS fine-tuned Piper models (trained on GLaDOS voice
lines), with a light Portal-style mastering chain on top. Everything runs
offline.

## Setup

Requirements:

- `piper` - installed via `uv tool install piper-tts` (lives in `~/.local/bin`)
- `ffmpeg` (with `rubberband` and `loudnorm` filters)
- `curl` (only to download the models)

Then download the two voice models (~170 MB total) from Hugging Face:

```bash
./fetch-models.sh
```

Models:

- `voices/glados.onnx` (default) - from [DavesArmoury/GLaDOS_TTS](https://huggingface.co/DavesArmoury/GLaDOS_TTS), CC-BY-4.0, Piper-converted FastPitch model. Clear, natural GLaDOS cadence.
- `voices/glados-high.onnx` (alternate) - from [csukuangfj/en_US-glados-high](https://huggingface.co/csukuangfj/en_US-glados-high), Piper VITS fine-tune of Lessac-high on the Ellen McLain dataset. Flatter, slightly more synthetic delivery.

## Usage

```bash
./glados                                # open the interactive chat interface
./glados --chat --continue              # pass options through to glados-chat
./glados "The Enrichment Center reminds you that science is not about why."
echo "Please remain calm." | ./glados -o calm.mp3
./glados -v glados-high "The test is complete. Your performance was acceptable."
./glados --heavy "Your cooperation is appreciated. It is also mandatory."
./glados --play "This was a triumph."
```

Options:

| Flag | Default | Meaning |
| --- | --- | --- |
| `-o, --output FILE` | `glados.wav` | Output file; format follows extension (`.wav .mp3 .ogg .opus .flac .m4a`) |
| `-v, --voice NAME` | `glados` | Voice model: `glados` or `glados-high` |
| `--fx MODE` | `portal` | `portal` = light mastering + tiny room; `heavy` = extra-robotic effect chain; `none` = raw model output |
| `--raw` / `--heavy` | | Shorthand for `--fx none` / `--fx heavy` |
| `-p, --pitch FCTR` | `1.0` (`0.96` with `--heavy`) | Pitch factor; lower = deeper |
| `-l, --length FCTR` | `1.12` | Speaking speed; higher = slower |
| `-n, --noise FCTR` | `0.5` | Intonation variation; lower = flatter |
| `--play` | off | Play the result after generating |

The word `GLaDOS` is automatically re-spelled `Glay-doss` for the TTS engine so
it is pronounced correctly instead of letter-by-letter.

## Effect chains

- **portal** (default): high-pass at 75 Hz, -1 dB at 260 Hz, +1.5 dB presence at
  3.2 kHz, 2.5:1 compression, light 24 ms room reflection, loudness to -16 LUFS.
- **heavy**: pitch down ~0.7 semitone (`rubberband`), 16% 47 Hz amplitude
  modulation for a synthetic ring-mod sheen, cold EQ, 3.2:1 compression, 38 ms
  room reflection, loudness to -16 LUFS.
- **none** / `--raw`: straight model output, no effects.

## GLaDOS Code (AI chat interface)

`glados-chat` is an OpenCode-style terminal chat interface powered by Ollama
(`qwen2.5-coder:14b` by default) with spoken GLaDOS replies generated live
while the answer streams.

She is a general chat bot first with GLaDOS's cold, superior, darkly witty
voice: cooperative and competent, never a corporate pleaser, and wicked through
wit rather than personal abuse. Ask her anything and she replies in character
without touching your files. When you explicitly ask her to review, explain, or
critique your code, she can inspect your repository with read-only tools
(`list_files`, `read_file`, `search_code`, git status/diff/log/show, and
optional permission-gated `run_command` via `--allow-shell`). She never writes,
edits, or fixes code.

```bash
./glados-chat                          # interactive TUI with ASCII pet
./glados-chat -p "review this repo"    # one-shot print mode
git diff | ./glados-chat "review this" # review stdin
./glados-chat --continue               # resume latest session here
./glados-chat --resume <session-id>    # resume a saved session
```

Interactive features: streaming replies, live sentence-by-sentence TTS, an
OpenCode-style home screen with a block-pixel wordmark and animated "Pixel O"
companion that reacts to tool calls and thought, a `┃` prompt bar, assistant
turn footer with tokens/context/timing, live `/` slash-command autocomplete
with arrow-key selection, Enter-to-run and Tab-to-complete, a `/` command
palette dialog, session persistence, `@path` file attachments, tab completion,
and slash commands such as `/diff`, `/review`, `/compact`, `/context`, `/cost`,
`/model`, `/voice`, `/pet`, `/sessions`, `/resume`, and `/cd <path>`. Files are
never opened automatically during ordinary chat; mention `@file` or use
`/diff`, `/review`, or an explicit review request. Asking to check code on
another directory (for example `check the code on ~/Projects/Rust/Rusty`)
switches the review target there, with a suggestion if the exact path is
mistyped. Use `--no-voice` to disable speech,
`--speak` to force it in one-shot mode, and `--output-format json` for
machine-readable output.

## Kdenlive add-on

The [`kdenlive/`](kdenlive/) folder contains an add-on for Kdenlive that adds:

- **Clip Jobs** in the bin clip context menu: **GLaDOS Voice (Portal)** and
  **GLaDOS Voice (Heavy)**. They render the same FFmpeg effect chains as
  `glados` to new mono 44.1 kHz WAV files next to the source clip
  (`speech.wav` → `speech.glados.wav` / `speech.glados-heavy.wav`) and add
  them to a `GLaDOS Voice` bin folder.
- **Effect templates** in the Effects panel: **GLaDOS Voice (Portal)** and
  **GLaDOS Voice (Heavy)** for live, editable effects on timeline clips.

Install per-user:

```bash
./kdenlive/install.sh
```

Then restart Kdenlive. See [`kdenlive/README.md`](kdenlive/README.md) for
details and uninstall instructions.

## Samples

- `samples/01_welcome.wav`, `02_science.wav`, `03_companion_cube.wav` - default voice
- `samples/04_glados-high.wav` - alternate `glados-high` model, same line
- `samples/05_heavy_fx.wav` - default voice with `--heavy`

## Notes

The fine-tuned models are community fan work trained on GLaDOS voice lines and
are not affiliated with or endorsed by Valve. This is for personal/fan use.
Model files are not stored in this repository; `fetch-models.sh` downloads them
directly from their Hugging Face sources.

## Credits

- [Piper](https://github.com/OHF-Voice/piper1-gpl) - local neural TTS
- [DavesArmoury/GLaDOS_TTS](https://huggingface.co/DavesArmoury/GLaDOS_TTS) - default voice model
- [csukuangfj/en_US-glados-high](https://huggingface.co/csukuangfj/en_US-glados-high) - alternate voice model
