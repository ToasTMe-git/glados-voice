#!/usr/bin/env bash
# Install the GLaDOS Kdenlive add-on into the current user's Kdenlive data dir.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KDENLIVE_DATA="${XDG_DATA_HOME:-$HOME/.local/share}/kdenlive"
EFFECT_DIR="$KDENLIVE_DATA/effect-templates"
CONFIG="$KDENLIVE_DATA/clipjobsettings.rc"

FFMPEG="${FFMPEG:-$(command -v ffmpeg || true)}"
if [[ -z "$FFMPEG" ]]; then
    echo "glados-kdenlive: ffmpeg not found in PATH" >&2
    exit 1
fi
if [[ ! -x "$FFMPEG" ]]; then
    echo "glados-kdenlive: ffmpeg is not executable: $FFMPEG" >&2
    exit 1
fi
if ! command -v kwriteconfig6 >/dev/null 2>&1; then
    echo "glados-kdenlive: kwriteconfig6 not found (install kconfig)" >&2
    exit 1
fi

mkdir -p "$EFFECT_DIR"
install -m 0644 "$SCRIPT_DIR/effect-templates/glados_portal.xml" "$EFFECT_DIR/glados_portal.xml"
install -m 0644 "$SCRIPT_DIR/effect-templates/glados_heavy.xml" "$EFFECT_DIR/glados_heavy.xml"

set_key() {
    local group="$1" key="$2" value="$3"
    kwriteconfig6 --file "$CONFIG" --group "$group" --key "$key" -- "$value"
}

# Clip job ids and menu labels
set_key Ids glados_portal "GLaDOS Voice (Portal)"
set_key Ids glados_heavy "GLaDOS Voice (Heavy)"

set_key Binary glados_portal "$FFMPEG"
set_key Binary glados_heavy "$FFMPEG"

PORTAL_FILTER="highpass=f=75,equalizer=f=260:t=q:w=1.0:g=-1.0,equalizer=f=3200:t=q:w=1.2:g=1.5,acompressor=threshold=-18dB:ratio=2.5:attack=8:release=140:makeup=1.0,aecho=0.9:0.85:24:0.07,loudnorm=I=-16:TP=-1.5:LRA=11"
HEAVY_FILTER="rubberband=pitch=0.96:formant=preserved:pitchq=quality,aeval=exprs='val(0)*(0.84+0.16*sin(2*PI*47*t))',highpass=f=90,equalizer=f=280:t=q:w=1.0:g=-1.5,equalizer=f=1100:t=q:w=1.4:g=1.0,equalizer=f=3000:t=q:w=1.2:g=2.0,treble=g=1.0:f=7500,acompressor=threshold=-20dB:ratio=3.2:attack=6:release=160:makeup=1.5,aecho=0.9:0.85:38:0.09,loudnorm=I=-16:TP=-1.5:LRA=11"

set_key Parameters glados_portal "-i \"{source}\" -vn -af \"$PORTAL_FILTER\" -ar 44100 -ac 1 -c:a pcm_s16le \"{output}\""
set_key Parameters glados_heavy "-i \"{source}\" -vn -af \"$HEAVY_FILTER\" -ar 44100 -ac 1 -c:a pcm_s16le \"{output}\""

# Kdenlive appends this extension to the source clip's base name. Starting with
# a dot makes the result a new file (e.g. speech.wav -> speech.glados.wav)
# instead of overwriting or colliding with the source clip.
set_key Output glados_portal ".glados.wav"
set_key Output glados_heavy ".glados-heavy.wav"

set_key FolderUse glados_portal "subfolder"
set_key FolderUse glados_heavy "subfolder"
set_key FolderName glados_portal "GLaDOS Voice"
set_key FolderName glados_heavy "GLaDOS Voice"

set_key EnabledTypes glados_portal "av"
set_key EnabledTypes glados_heavy "av"

echo "Installed GLaDOS Kdenlive effects to: $EFFECT_DIR"
echo "Installed GLaDOS clip jobs to: $CONFIG"
echo "Restart Kdenlive to load the new effects and clip jobs."
echo "Clip jobs write speech.glados.wav / speech.glados-heavy.wav next to the source clip."
