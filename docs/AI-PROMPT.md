# AI prompt spec

<!-- REEL-PROMPT-SPEC: if this marker shows up in what you paste into `reel new`, you pasted the prompt instead of the AI's answer. -->

Copy everything in the box below into any capable chat AI (Claude, Gemini, ChatGPT…), fill in the two `<…>` lines, and send it. Then copy the AI's **answer** and run `reel new`.

````text
REEL-PROMPT-SPEC v1 — write ONE vertical video as a single HTML file. Do not render it.

TOPIC: <what this reel is about>
STYLE / BRAND: <colors, fonts, tone, footer text — or "same as the template">

TECHNICAL CONTRACT (must follow exactly)
1. One self-contained HTML file, 1080x1920, no external scripts, images or network.
   No CSS animations/transitions, no setTimeout/requestAnimationFrame.
2. Narration lives in `window.SCENES = [{ id: 's1', narasi: '...' }, ...]`, one entry per scene,
   same order and same ids as the `<div class="scene" id="sX">` elements. 4–6 scenes.
3. Keep the "Timeline engine" block from the template unchanged (setTimeline, A(id) = scene start,
   D(id) = scene length). The renderer replaces scene lengths with the real voice-over lengths.
4. `window.seek(t)` must be pure (output depends only on t), call sceneFade() for every scene,
   and express every animation time relative to a scene: A('s3') + 0.4 or A('s3') + D('s3') * 0.5.
   Never use absolute seconds. Call seek(0) at the end of the script.
5. Narration is read word by word by a TTS engine: write numbers as words, no abbreviations,
   no brackets, no emoji, no stage directions. Short spoken sentences; commas are breaths.
   Roughly 2.2 words per second; 80–120 words in total.
6. Optional caption for the post: an HTML comment before </body> containing a line
   `=== CAPTION ===`, the caption text, then a line `=== END CAPTION ===`.

OUTPUT: exactly one ```html code block with the complete file (<!DOCTYPE html> … </html>),
plus at most one sentence outside it.

TEMPLATE (adapt freely, keep the engine):
```html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<!-- Termux Reel Studio demo. Contract: window.SCENES (narration per scene), window.setTimeline(durations),
     window.TOTAL (seconds) and a pure window.seek(t). The renderer sets real durations from the voice-over. -->
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }
  html, body { width: 1080px; height: 1920px; overflow: hidden; }
  body { background: #F3ECDD; font-family: "DM Sans", sans-serif; color: #1F3B2D; position: relative; }
  body::before { content: ""; position: absolute; inset: 0; background-image: radial-gradient(rgba(31,59,45,.07) 1px, transparent 1px); background-size: 9px 9px; }
  .scene { position: absolute; inset: 0; padding: 150px 96px; display: flex; flex-direction: column; justify-content: center; opacity: 0; }
  .tag { font-family: "Fira Sans"; font-weight: 600; font-size: 34px; letter-spacing: 6px; text-transform: uppercase; color: #B5651D; margin-bottom: 36px; }
  .big { font-family: "Anton", sans-serif; font-size: 160px; line-height: 1.0; text-transform: uppercase; }
  .mid { font-size: 64px; font-weight: 700; line-height: 1.2; }
  .small { font-size: 44px; line-height: 1.4; color: #3E5A4B; }
  .hl { background: linear-gradient(transparent 58%, #F2C14E 58%); padding: 0 6px; }
  .orange { color: #B5651D; }
  .code { font-family: monospace; font-size: 40px; background: #1F3B2D; color: #F3ECDD; border-radius: 22px; padding: 40px 44px; line-height: 1.6; margin-top: 60px; }
  .code b { color: #F2C14E; font-weight: 400; }
  .frames { display: grid; grid-template-columns: repeat(8, 1fr); gap: 12px; margin-top: 70px; }
  .fr { aspect-ratio: 9/16; border-radius: 10px; background: #E2D7C1; }
  .fr.on { background: #1F3B2D; }
  .wave { display: flex; align-items: center; gap: 12px; height: 300px; margin-top: 60px; }
  .wave i { flex: 1; background: #B5651D; border-radius: 8px; }
  .term { font-family: monospace; font-size: 52px; background: #1F3B2D; color: #F3ECDD; border-radius: 22px; padding: 48px; margin-top: 70px; }
  .term .c { display: inline-block; width: 28px; height: 56px; background: #F2C14E; vertical-align: middle; }
  .footer { position: absolute; bottom: 90px; left: 96px; right: 96px; display: flex; justify-content: space-between; font-size: 30px; color: #7A6F5C; font-weight: 600; }
  .progress { position: absolute; top: 0; left: 0; height: 12px; background: #B5651D; }
</style>
</head>
<body>
<div class="progress" id="prog"></div>

<div class="scene" id="s1">
  <div class="tag">Termux Reel Studio</div>
  <div class="big" id="s1a">Write HTML.</div>
  <div class="big orange" id="s1b">Get a reel.</div>
</div>

<div class="scene" id="s2">
  <div class="mid" id="s2a">Every frame is a <span class="hl">pure function of time</span>.</div>
  <div class="code" id="s2b">window.<b>seek</b>(t) → frame<br>window.<b>SCENES</b> → voice-over</div>
</div>

<div class="scene" id="s3">
  <div class="tag">Rendered on your phone</div>
  <div class="mid" id="s3a">Chromium + FFmpeg,<br>right inside Termux.</div>
  <div class="frames" id="frames"></div>
  <div class="small" style="margin-top:40px" id="s3b">1080 × 1920 · 30 fps · H.264</div>
</div>

<div class="scene" id="s4">
  <div class="tag">AI voice-over</div>
  <div class="mid" id="s4a">Each scene lasts exactly<br>as long as its <span class="hl">narration</span>.</div>
  <div class="wave" id="wave"></div>
</div>

<div class="scene" id="s5">
  <div class="big" id="s5a">One</div>
  <div class="big orange" id="s5b">command.</div>
  <div class="term" id="s5c">$ reel new<span class="c" id="cur"></span></div>
</div>

<div class="footer"><span>github.com/Bimobudimantoro</span><span>termux-reel-studio</span></div>

<script>
window.SCENES = [
  { id: 's1', narasi: 'Write an HTML file. Get a vertical video.' },
  { id: 's2', narasi: 'Every frame is a pure function of time, and each scene carries its own narration.' },
  { id: 's3', narasi: 'Headless Chromium and FFmpeg render it, right on your Android phone, inside Termux.' },
  { id: 's4', narasi: 'An AI voice reads the script, and every scene stretches to match the voice.' },
  { id: 's5', narasi: 'All of it, with one command.' },
];

// ===== Timeline engine (keep as is) =====
let S = {};
window.setTimeline = function (durs) {
  let t = 0; S = {};
  SCENES.forEach((s, i) => { S[s.id] = [t, t + durs[i]]; t += durs[i]; });
  window.TOTAL = t;
};
setTimeline(SCENES.map(s => Math.max(2.5, s.narasi.split(/\s+/).length / 2.3 + 0.7)));
const A = id => S[id][0];
const D = id => S[id][1] - S[id][0];
const clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
const ease = x => 1 - Math.pow(1 - clamp(x), 3);
const $ = id => document.getElementById(id);
function sceneFade(el, t, a, b) { el.style.opacity = Math.min(ease((t - a) / 0.35), 1 - ease((t - (b - 0.35)) / 0.35)); }
function rise(el, t, start, dur = 0.5, dy = 50) { const p = ease((t - start) / dur); el.style.opacity = p; el.style.transform = `translateY(${(1 - p) * dy}px)`; }

for (let i = 0; i < 16; i++) { const d = document.createElement('div'); d.className = 'fr'; $('frames').appendChild(d); }
const frames = [...$('frames').children];
for (let i = 0; i < 28; i++) $('wave').appendChild(document.createElement('i'));
const bars = [...$('wave').children];

window.seek = function (t) {
  $('prog').style.width = (t / window.TOTAL * 100) + '%';
  for (const s of SCENES) sceneFade($(s.id), t, S[s.id][0], S[s.id][1]);

  rise($('s1a'), t, A('s1') + 0.1, 0.45, 80);
  rise($('s1b'), t, A('s1') + D('s1') * 0.45, 0.45, 80);

  rise($('s2a'), t, A('s2') + 0.1);
  rise($('s2b'), t, A('s2') + D('s2') * 0.4);

  rise($('s3a'), t, A('s3') + 0.1);
  rise($('frames'), t, A('s3') + 0.4);
  frames.forEach((f, i) => f.classList.toggle('on', t > A('s3') + D('s3') * 0.25 + i * D('s3') * 0.035));
  rise($('s3b'), t, A('s3') + D('s3') * 0.6);

  rise($('s4a'), t, A('s4') + 0.1);
  rise($('wave'), t, A('s4') + 0.4);
  bars.forEach((b, i) => { const k = t - A('s4'); b.style.height = (30 + 70 * Math.abs(Math.sin(k * 5 + i * 0.7) * Math.sin(k * 2.3 + i * 0.31))) + '%'; });

  rise($('s5a'), t, A('s5') + 0.1, 0.45, 80);
  rise($('s5b'), t, A('s5') + 0.45, 0.45, 80);
  rise($('s5c'), t, A('s5') + D('s5') * 0.4);
  $('cur').style.opacity = Math.floor(t * 2.5) % 2 ? 0 : 1;
};
seek(0);
</script>
</body>
</html>
```
````

## Tips

- Put your recurring brand rules (colors, footer, tone, language) into the STYLE line once and reuse it, or save the whole box as a Project/Custom instruction so each day you only send the topic.
- Visual variety per reel: split bars, counting numbers, grids that light up, checklists, before/after, timelines.
- If a render looks off, open the HTML in any desktop browser and call `seek(5)` in the console to inspect a frame.
