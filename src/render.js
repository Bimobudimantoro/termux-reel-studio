// termux-reel-studio — render an HTML reel (window.seek/SCENES contract) + narration to MP4 1080x1920.
// Usage: node src/render.js input.html output.mp4
// Env: TTS=edge | GVOICE=<gemini voice> | NOVOICE=1 | FPS=30 | CHROME=<path>
const puppeteer = require('puppeteer-core');
const { spawnSync, spawn, execSync } = require('child_process');
const fs = require('fs'), path = require('path'), os = require('os');
const { bacakanSemua } = require('./voice');

const [src, out] = process.argv.slice(2);
if (!src || !out) { console.log('Pakai: node render.js input.html output.mp4'); process.exit(1); }
const FPS = parseInt(process.env.FPS || '30', 10);
const LEAD = 0.2, TAIL = 0.4;   // jeda sebelum & sesudah tiap adegan (detik)

const sh = (cmd, args) => { const r = spawnSync(cmd, args, { encoding: 'utf8' }); if (r.status !== 0) throw new Error(cmd + ' gagal: ' + (r.stderr || '').slice(-400)); return r.stdout; };

function findChrome() {
  for (const c of [process.env.CHROME, 'chromium-browser', 'chromium', 'google-chrome']) {
    if (!c) continue;
    try { return execSync(`command -v ${c}`).toString().trim(); } catch {}
  }
  throw new Error('Chromium tidak ketemu. Pasang: pkg install x11-repo && pkg install chromium');
}

(async () => {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'vf-'));
  const browser = await puppeteer.launch({ executablePath: findChrome(), headless: true,
    args: ['--no-sandbox', '--disable-gpu', '--disable-dev-shm-usage', '--force-device-scale-factor=1', '--hide-scrollbars'] });
  const page = await browser.newPage();
  await page.setViewport({ width: 1080, height: 1920, deviceScaleFactor: 1 });
  await page.goto('file://' + path.resolve(src));
  await new Promise(r => setTimeout(r, 500));

  const scenes = await page.evaluate(() => (window.SCENES || []).map(s => s.narasi || ''));
  let segs = null;
  if (scenes.length && !process.env.NOVOICE) {
    try {
      console.log(`Membuat suara (${scenes.length} adegan)...`);
      const h = await bacakanSemua(scenes, tmp);
      segs = h.map((x, i) => ({ f: x.f, d: x.durasi, slot: Math.max(2.2, LEAD + x.durasi + TAIL + (i === scenes.length - 1 ? 0.8 : 0)) }));
      segs.forEach((s, i) => console.log(`  adegan ${i + 1}: ${s.d.toFixed(1)} dtk`));
      console.log(`  suara: ${h[0].mesin === 'gemini' ? 'Gemini ' + (process.env.GVOICE || 'Zubenelgenubi') : h[0].mesin === 'edge' ? 'Ardi (cadangan)' : h[0].mesin}`);
      await page.evaluate(ds => window.setTimeline(ds), segs.map(s => s.slot));
    } catch (e) {
      console.log(`\nPERINGATAN: suara gagal (${e.message}). Video dibuat TANPA suara.`);
      segs = null;
    }
  }

  const total = await page.evaluate(() => window.TOTAL);
  const n = Math.round(total * FPS);
  const silent = segs ? path.join(tmp, 'video.mp4') : out;
  const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', String(FPS), '-c:v', 'png', '-i', '-',
    '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-preset', 'veryfast', '-crf', '20', '-movflags', '+faststart', silent], { stdio: ['pipe', 'inherit', 'inherit'] });
  const t0 = Date.now();
  for (let i = 0; i < n; i++) {
    await page.evaluate(t => window.seek(t), i / FPS);
    const buf = await page.screenshot({ type: 'png' });
    if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r));
    if (i % FPS === 0) process.stdout.write(`\rRender gambar ${Math.round(i / n * 100)}%  `);
  }
  ff.stdin.end(); await new Promise(r => ff.on('close', r));
  await browser.close();
  console.log(`\rRender gambar 100% (${total.toFixed(1)} dtk video) dalam ${Math.round((Date.now() - t0) / 1000)} dtk`);

  if (segs) {
    console.log('Menggabungkan suara...');
    const list = [];
    segs.forEach((s, i) => {
      const w = path.join(tmp, `p${i}.wav`);
      sh('ffmpeg', ['-y', '-loglevel', 'error', '-i', s.f, '-af', `adelay=${Math.round(LEAD * 1000)}:all=1,apad`, '-t', s.slot.toFixed(3), '-ar', '44100', '-ac', '1', w]);
      list.push(`file '${w}'`);
    });
    fs.writeFileSync(path.join(tmp, 'list.txt'), list.join('\n'));
    const voice = path.join(tmp, 'voice.wav');
    sh('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', path.join(tmp, 'list.txt'), '-c', 'copy', voice]);
    // sedikit kehangatan: EQ ringan + kompresi lembut + normalisasi volume standar medsos
    sh('ffmpeg', ['-y', '-loglevel', 'error', '-i', silent, '-i', voice, '-c:v', 'copy',
      '-af', 'highpass=f=70,equalizer=f=180:t=q:w=1:g=2,acompressor=threshold=-20dB:ratio=2.5:attack=10:release=200,loudnorm=I=-15:TP=-1.5:LRA=9',
      '-c:a', 'aac', '-b:a', '160k', '-ar', '44100', '-shortest', '-movflags', '+faststart', out]);
  }
  fs.rmSync(tmp, { recursive: true, force: true });
  console.log(`OK ${out}${segs ? ' (dengan suara)' : ' (tanpa suara)'}`);
})().catch(e => { console.error('GAGAL:', e.message); process.exit(1); });
