# Kdenlive add-on

Adds GLaDOS voice tools to Kdenlive without modifying the system installation:

- **Clip jobs** (bin clip context menu → **Clip Jobs**):
  - `GLaDOS Voice (Portal)` writes `speech.glados.wav` next to the source clip.
  - `GLaDOS Voice (Heavy)` writes `speech.glados-heavy.wav` next to the source clip.
  - Both use the exact FFmpeg chains from `../glados`, output mono 44.1 kHz 16-bit WAV, and place the result in a `GLaDOS Voice` bin folder.
- **Effect templates** (Effects panel → **Templates**):
  - `GLaDOS Voice (Portal)`
  - `GLaDOS Voice (Heavy)`

The templates are live timeline effect groups made from Kdenlive's available
filters, so they are close approximations. The clip jobs are the exact chains
(including the tiny room echo / ring modulation) rendered to a new WAV file.

## Install

```bash
./install.sh
```

Then restart Kdenlive. The add-on is installed per-user under
`~/.local/share/kdenlive/`:

- `effect-templates/glados_portal.xml`, `glados_heavy.xml`
- `clipjobsettings.rc` (merged with any existing user clip jobs)

## Use the clip jobs

1. Add your voice/audio clip to the project bin.
2. Right-click the clip → **Clip Jobs** → **GLaDOS Voice (Portal)** or
   **GLaDOS Voice (Heavy)**.
3. Kdenlive creates a new WAV with the job suffix in the same folder as the
   source clip and adds it to the bin under **GLaDOS Voice**.

Output names are based on the source clip name:

| Source | Portal job | Heavy job |
| --- | --- | --- |
| `line.wav` | `line.glados.wav` | `line.glados-heavy.wav` |
| `line.mp3` | `line.glados.wav` | `line.glados-heavy.wav` |
| `line.mp4` | `line.glados.wav` | `line.glados-heavy.wav` |

If the target file already exists, Kdenlive adds an index suffix rather than
overwriting it.

## Use the effect templates

Drag **GLaDOS Voice (Portal)** or **GLaDOS Voice (Heavy)** from
**Templates** in the Effects panel onto an audio clip (or apply to a track).
The voice changes are previewable in real time and remain editable.

## Uninstall

```bash
./uninstall.sh
```

Restart Kdenlive afterwards.
