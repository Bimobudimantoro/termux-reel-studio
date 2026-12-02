<p align="center">
  <img src="assets/header.png" alt="Termux Reel Studio — HTML in, narrated vertical video out" width="100%">
</p>

<p align="center">
  <a href="#-one-click-install"><img alt="Platform" src="https://img.shields.io/badge/platform-Android%20%C2%B7%20Termux-1F3B2D?style=flat-square"></a>
  <img alt="Node" src="https://img.shields.io/badge/node-%E2%89%A518-B5651D?style=flat-square">
  <img alt="Output" src="https://img.shields.io/badge/output-1080%C3%971920%20H.264-F2C14E?style=flat-square&labelColor=1F3B2D">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-1F3B2D?style=flat-square"></a>
</p>

<p align="center">
  <b>Write (or ask an AI to write) one HTML file → get a narrated 1080×1920 reel in your Gallery.</b><br>
  No editing app, no cloud renderer, no PC. Everything runs on an Android phone inside Termux.<br>
  <a href="docs/README.id.md">🇮🇩 Panduan Bahasa Indonesia</a>
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Demo reel rendered with Termux Reel Studio" width="300">
</p>

---

## ✨ Features

- **HTML is the timeline.** Every frame is a pure function of time (`window.seek(t)`), so renders are frame-exact and reproducible.
- **AI voice-over, synced per scene.** Narration lives next to the visuals in `window.SCENES`; each scene stretches to match its spoken length.
- **Human-sounding voices.** Uses Google **Gemini TTS** (one request per video to spare your free quota), with **Microsoft Edge TTS** as a free, keyless fallback. A whole reel never mixes two voices.
- **Runs on the phone.** Headless Chromium screenshots each frame and pipes it to FFmpeg (H.264, 30 fps, `+faststart`), then mixes in the voice with EQ, compression and loudness normalisation (−15 LUFS).
- **Straight to your Gallery, no storage permission.** The finished MP4 is served once on `127.0.0.1` and downloaded by your browser, so Termux never needs access to your photos.
- **Paste-proof.** `reel new` takes the whole AI answer, extracts the last complete HTML block and the caption, and refuses if you accidentally paste the prompt instead.

## 🧠 How it works

```mermaid
flowchart TD
  A["🤖 AI answer<br/>(one HTML file)"] --> B["reel new"]
  B --> C["🎙️ Gemini TTS<br/>1 request, split at pauses"]
  C -. "no key / quota" .-> E["Edge TTS fallback"]
  C --> F["⏱️ setTimeline<br/>scene length = voice length"]
  E --> F
  F --> G["🖼️ Headless Chromium<br/>seek(t) → 30 fps frames"]
  G --> H["🎞️ FFmpeg<br/>H.264 + AAC, loudnorm"]
  H --> I["📱 Gallery"]
```

1. The renderer opens your HTML and reads `window.SCENES`.
2. The narration is synthesised. Gemini gets **all scenes in one request** with long pauses between them; the audio is split at the pauses closest to each scene's expected position and sanity-checked against word counts.
3. Real durations are pushed back into the page with `window.setTimeline([...])`.
4. Frames are rendered at 30 fps and encoded; the voice track is mixed and normalised.

## 🚀 One-click install

Install **Termux from F-Droid or GitHub** (the Play Store build is outdated), open it and paste:

```bash
curl -fsSL https://raw.githubusercontent.com/Bimobudimantoro/termux-reel-studio/main/install.sh | bash
```

It installs Chromium, FFmpeg, Node.js and fonts, clones the repo to `~/termux-reel-studio`, adds the `reel` command and optionally asks for a Gemini key. Then:

```bash
reel demo
```

## 🛠️ Manual install (step by step)

<details>
<summary>Prefer to see every step? Click to expand.</summary>

```bash
# 1. System packages
pkg update -y
pkg install -y x11-repo
pkg install -y git chromium ffmpeg nodejs-lts fontconfig-utils curl termux-tools

# 2. Code
git clone https://github.com/Bimobudimantoro/termux-reel-studio ~/termux-reel-studio
cd ~/termux-reel-studio
npm install

# 3. Fonts used by the templates
mkdir -p ~/.fonts && cd ~/.fonts
G=https://raw.githubusercontent.com/google/fonts/main
curl -fsSLO $G/ofl/anton/Anton-Regular.ttf
curl -fsSLo DMSans.ttf "$G/ofl/dmsans/DMSans%5Bopsz,wght%5D.ttf"
curl -fsSLO $G/ofl/firasans/FiraSans-SemiBold.ttf
fc-cache -f

# 4. Command + voice key (key is optional)
ln -sf ~/termux-reel-studio/reel.sh $PREFIX/bin/reel
reel key        # paste a free key from https://aistudio.google.com/apikey
reel demo
```
</details>

## 📅 Daily workflow

1. Open [`docs/AI-PROMPT.md`](docs/AI-PROMPT.md), copy the prompt box, fill in your topic and send it to your AI.
2. Copy the AI's **whole answer** (text around the code is fine).
3. In Termux:

   ```bash
   reel new
   ```

   Paste, press **Enter**, then **Ctrl + D**.
4. Wait a few minutes. The browser opens and saves `reelNN.mp4` to **Download** (it shows in your Gallery), and the caption is printed for copy-paste.

Numbering is automatic (`reel01`, `reel02`, …). Use `reel new 5` to redo number 5. Your work lives in `~/reels`.

## ⌨️ Commands

| Command | What it does |
|---|---|
| `reel new [N]` | Paste an AI answer → render `reelNN.mp4` with voice → save to Gallery |
| `reel render file.html [out.mp4]` | Render any reel HTML file |
| `reel gallery file.mp4` | Save a file to Download / Gallery |
| `reel key` | Store your Gemini API key (hidden input, `chmod 600`) |
| `reel voices` | Sample six Gemini voices in one clip (uses six requests) |
| `reel demo` | Render the bundled demo |
| `reel update` | Pull the latest version |

## 🎙️ Voices

| Engine | Quality | Needs | Notes |
|---|---|---|---|
| **Gemini TTS** (default) | Very natural, expressive | Free API key | Free tier has a daily request cap (see your limits in Google AI Studio). One request per reel. Free-tier inputs may be used by Google to improve its products. |
| **Edge TTS** (fallback) | Clear but flatter | Nothing | Used automatically if Gemini has no key, hits its quota or fails. |

Pick a voice with `GVOICE`, for example `export GVOICE=Charon` in `~/.bashrc`. The delivery style can be changed with `GAYA="…"`.

## ⚙️ Configuration

| Variable | Default | Purpose |
|---|---|---|
| `GVOICE` | `Zubenelgenubi` | Gemini prebuilt voice |
| `GMODEL` | auto | Force a Gemini TTS model id |
| `GAYA` | warm, conversational | Delivery style sent to Gemini |
| `TTS` | `gemini` | `edge` forces the Edge voice |
| `VOICE` / `RATE` / `PITCH` | `id-ID-ArdiNeural` / `+0%` / `+0Hz` | Edge voice settings |
| `NOVOICE` | — | `1` renders a silent video |
| `FPS` | `30` | Frame rate |
| `REEL_DIR` | `~/reels` | Where reels are saved |
| `CHROME` | auto | Path to Chromium |

## ✍️ Writing your own reel

A reel is a normal HTML page with four hooks. See [`examples/demo.html`](examples/demo.html) for a complete one.

```js
window.SCENES = [{ id: 's1', narasi: 'Spoken text for scene one.' }, /* … */];
window.setTimeline = durs => { /* sets scene windows + window.TOTAL */ };
window.seek = t => { /* draw the frame for time t — pure, no timers */ };
seek(0);
```

Animate relative to scenes (`A('s2') + 0.4`, `A('s2') + D('s2') * 0.5`) so the timing still works when the voice-over makes a scene longer or shorter.

## 🩹 Troubleshooting

| Symptom | Fix |
|---|---|
| `STOP: that is the PROMPT` | You pasted the prompt. Send it to your AI first, then paste the answer. |
| `Gemini gagal (kuota harian habis)` → Edge voice | Free quota used up. It resets daily (midnight Pacific time). |
| Code text printed on the video | The pasted text was not a clean HTML file. Update and use `reel new`, which extracts the last full HTML block. |
| `Chromium tidak ketemu` | `pkg install x11-repo && pkg install chromium` |
| Video not in Gallery | Run `reel gallery ~/reels/reelNN.mp4` and allow the download. |
| Fonts look different | Re-run the installer (step 3 installs the fonts). |

## 🗂️ Project structure

```
termux-reel-studio/
├── reel.sh            # CLI: new / render / gallery / key / voices / demo / update
├── install.sh         # one-click installer for Termux
├── src/
│   ├── render.js      # Chromium → frames → FFmpeg, voice sync and mix
│   ├── voice.js       # Gemini TTS (one request, pause splitting) + Edge TTS fallback
│   └── voices.js      # voice sampler
├── lib/gallery.sh     # save to Download/Gallery without storage permission
├── examples/demo.html # reference reel (the GIF above)
├── docs/
│   ├── AI-PROMPT.md   # copy-paste prompt spec for any chat AI
│   └── README.id.md   # Indonesian step-by-step guide
└── assets/            # header image and demo GIF
```

## 📄 License

[MIT](LICENSE) © 2026 Bimo Budimantoro. Fonts are from Google Fonts (SIL Open Font License). Gemini and Edge TTS are third-party services under their own terms.
