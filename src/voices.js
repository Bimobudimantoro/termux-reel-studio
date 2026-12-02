// Voice sampler: several Gemini voices in one clip so you can pick by ear.
// Usage: node src/voices.js out.mp4   (env DAFTAR=Voice1,Voice2,...)
const { spawnSync } = require('child_process');
const fs = require('fs'), path = require('path'), os = require('os');
const DAFTAR = (process.env.DAFTAR || 'Achird,Zubenelgenubi,Sadachbia,Charon,Algieba,Orus').split(',');
const OUT = process.argv[2] || 'voices.mp4';
const KAL = 'Gaji kamu sering habis, sebelum tanggal dua puluh? Tenang, itu belum tentu salah kelola. Kamu cuma masih di mode bertahan hidup.';
const { bacakan } = require('./voice');
const sh = (c, a) => { const r = spawnSync(c, a, { encoding: 'utf8' }); if (r.status !== 0) throw new Error((r.stderr || '').slice(-300)); };
(async () => {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'cs-')); const list = [];
  for (const [i, v] of DAFTAR.entries()) {
    process.env.GVOICE = v;
    process.stdout.write(`${i + 1}. ${v}`);
    const f = path.join(tmp, `v${i}.wav`);
    const r = await bacakan(`Ini suara ${v}. ${KAL}`, f);
    if (r.mesin !== 'gemini' && r.mesin !== 'palsu') { console.log('\nGemini tidak jalan, contoh dibatalkan. Cek kunci: reel key'); process.exit(1); }
    console.log(`  ${r.durasi.toFixed(1)} dtk`);
    const p = path.join(tmp, `p${i}.wav`);
    sh('ffmpeg', ['-y', '-loglevel', 'error', '-i', f, '-af', 'apad=pad_dur=1', '-ar', '44100', '-ac', '1', p]);
    list.push(`file '${p}'`);
  }
  fs.writeFileSync(path.join(tmp, 'l.txt'), list.join('\n'));
  sh('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', path.join(tmp, 'l.txt'), path.join(tmp, 'all.wav')]);
  sh('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'lavfi', '-i', 'color=c=0xF3ECDD:s=540x960:r=10', '-i', path.join(tmp, 'all.wav'),
    '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-af', 'loudnorm=I=-15', '-c:a', 'aac', '-shortest', OUT]);
  fs.rmSync(tmp, { recursive: true, force: true });
  console.log('OK ' + OUT + '  (urutan: ' + DAFTAR.join(', ') + ')');
})().catch(e => { console.error('GAGAL:', e.message); process.exit(1); });
