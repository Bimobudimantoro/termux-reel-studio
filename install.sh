#!/usr/bin/env bash
# One-click installer for Termux (Android).
#   curl -fsSL https://raw.githubusercontent.com/Bimobudimantoro/termux-reel-studio/main/install.sh | bash
set -e
REPO="${REEL_REPO:-https://github.com/Bimobudimantoro/termux-reel-studio}"
DIR="${REEL_HOME:-$HOME/termux-reel-studio}"
say() { printf '\n\033[1;33m>> %s\033[0m\n' "$*"; }

[ -n "$PREFIX" ] && [ -d "$PREFIX" ] || echo "Warning: this looks like it is not Termux. Continuing anyway."

say "1/5 System packages (chromium, ffmpeg, nodejs, git)"
need=""; for c in git node ffmpeg ffprobe curl fc-cache; do command -v $c >/dev/null || need=1; done
command -v chromium-browser >/dev/null || command -v chromium >/dev/null || need=1
if [ -n "$need" ]; then
  pkg update -y
  pkg install -y x11-repo
  pkg install -y git chromium ffmpeg nodejs-lts fontconfig-utils curl termux-tools
fi

say "2/5 Get the code -> $DIR"
if [ -d "$DIR/.git" ]; then git -C "$DIR" pull --ff-only; else git clone --depth 1 "$REPO" "$DIR"; fi

say "3/5 Fonts used by the templates (Anton, DM Sans, Fira Sans)"
mkdir -p "$HOME/.fonts"; G=https://raw.githubusercontent.com/google/fonts/main
get() { [ -s "$HOME/.fonts/$1" ] || curl -fsSLo "$HOME/.fonts/$1" "$G/$2"; }
get Anton-Regular.ttf ofl/anton/Anton-Regular.ttf
get DMSans.ttf "ofl/dmsans/DMSans%5Bopsz,wght%5D.ttf"
get FiraSans-SemiBold.ttf ofl/firasans/FiraSans-SemiBold.ttf
get FiraSans-Regular.ttf ofl/firasans/FiraSans-Regular.ttf
fc-cache -f >/dev/null 2>&1 || true

say "4/5 Node modules (puppeteer-core, msedge-tts)"
(cd "$DIR" && npm install --no-fund --no-audit >/dev/null)
chmod +x "$DIR/reel.sh"
ln -sf "$DIR/reel.sh" "${PREFIX:-/usr/local}/bin/reel"

say "5/5 Voice (optional): Gemini API key"
NEW="$HOME/.config/termux-reel-studio/gemini.key"
if [ -s "$NEW" ]; then echo "Key already saved."
elif [ -r /dev/tty ]; then
  echo "Free key: https://aistudio.google.com/apikey  (Enter to skip = free Edge voice only)"
  read -rsp "Gemini key (hidden): " K </dev/tty || true; echo
  K=$(printf '%s' "${K:-}" | tr -d '[:space:]')
  if [ -n "$K" ]; then mkdir -p "$(dirname "$NEW")"; printf '%s' "$K" > "$NEW"; chmod 600 "$NEW"; echo "Saved."; fi
fi

cat <<'DONE'

  Done! Try:
    reel demo     -> render the demo and save it to your Gallery
    reel new      -> paste an AI answer, get a narrated reel
    reel          -> all commands
DONE
