#!/usr/bin/env bash
# reel — Termux Reel Studio CLI
ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
WORK="${REEL_DIR:-$HOME/reels}"
KEYDIR="$HOME/.config/termux-reel-studio"
mkdir -p "$WORK"
source "$ROOT/lib/gallery.sh"

render() { node "$ROOT/src/render.js" "$1" "$2"; }

cmd_new() {
  cd "$WORK" || exit 1
  local NN N
  if [ -n "$1" ]; then NN=$(printf "%02d" $((10#$1)))
  else N=$(ls reel[0-9][0-9].html 2>/dev/null | sed 's/[^0-9]//g' | sort -n | tail -1); NN=$(printf "%02d" $((10#${N:-0} + 1))); fi
  echo "=================== REEL $NN ==================="
  echo "Paste the AI's ANSWER (not the prompt), press Enter, then Ctrl+D:"
  echo "(Tempel JAWABAN AI, bukan prompt. Enter, lalu Ctrl+D)"
  cat > .paste.txt
  if grep -qE "REEL-PROMPT-SPEC|PROMPT MASTER|Jangan me-render|Do not render" .paste.txt; then
    echo; echo "STOP: that is the PROMPT. Send it to your AI first, then paste the AI's answer."
    echo "STOP: itu PROMPT. Kirim ke AI dulu, lalu tempel jawabannya."; exit 1
  fi
  # take the LAST complete <!DOCTYPE html> ... </html> block
  awk 'BEGIN{IGNORECASE=1} /^[[:space:]]*<!DOCTYPE html>/{buf=""; on=1} on{buf=buf $0 "\n"} on && /<\/html>/{last=buf; on=0} END{printf "%s", last}' .paste.txt > .candidate.html
  if ! grep -q "window.seek" .candidate.html || ! grep -q "window.SCENES" .candidate.html; then
    echo "FAILED: no complete reel HTML found (needs window.SCENES + window.seek, up to </html>)."; exit 1
  fi
  if cmp -s .candidate.html "$ROOT/examples/demo.html"; then echo "STOP: this is the bundled demo, not a new reel."; exit 1; fi
  mv .candidate.html "reel$NN.html"
  awk '/=== (END|AKHIR) CAPTION ===/{on=0} on{print} /=== CAPTION ===/{on=1}' "reel$NN.html" > "reel$NN-caption.txt"
  render "reel$NN.html" "reel$NN.mp4" || exit 1
  if [ -s "reel$NN-caption.txt" ]; then
    echo; echo "================ CAPTION ================"; cat "reel$NN-caption.txt"; echo "========================================="
  fi
  to_gallery "reel$NN.mp4"
}

cmd_key() {
  mkdir -p "$KEYDIR"
  read -rsp "Paste your Gemini API key (hidden), then Enter: " K </dev/tty; echo
  K=$(printf '%s' "$K" | tr -d '[:space:]')
  [ -z "$K" ] && { echo "Empty, cancelled."; return 1; }
  printf '%s' "$K" > "$KEYDIR/gemini.key" && chmod 600 "$KEYDIR/gemini.key" && echo "Saved to $KEYDIR/gemini.key"
}

case "$1" in
  new)     shift; cmd_new "$@" ;;
  render)  [ -f "$2" ] || { echo "usage: reel render file.html [out.mp4]"; exit 1; }
           out="${3:-${2%.html}.mp4}"; render "$2" "$out" && to_gallery "$out" ;;
  gallery) to_gallery "$2" ;;
  key)     cmd_key ;;
  voices)  cd "$WORK" && node "$ROOT/src/voices.js" voices.mp4 && to_gallery voices.mp4 ;;
  demo)    cd "$WORK" && render "$ROOT/examples/demo.html" demo.mp4 && to_gallery demo.mp4 ;;
  update)  git -C "$ROOT" pull --ff-only && (cd "$ROOT" && npm install --no-fund --no-audit >/dev/null) && echo "Updated." ;;
  *) cat <<'HELP'
Termux Reel Studio — HTML -> vertical video + AI voice-over, on your phone

  reel new [N]        paste an AI answer -> render reelNN.mp4 -> save to Gallery
  reel render f.html  render any reel HTML file
  reel gallery f.mp4  save a file to Download/Gallery
  reel key            set Gemini API key (free at aistudio.google.com/apikey)
  reel voices         sample 6 Gemini voices (uses 6 requests of your daily quota)
  reel demo           render the bundled demo
  reel update         pull the latest version

Env: GVOICE=Zubenelgenubi  TTS=edge  NOVOICE=1  FPS=30  REEL_DIR=~/reels
HELP
  ;;
esac
