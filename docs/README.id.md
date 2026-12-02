<p align="center"><img src="../assets/header.png" alt="Termux Reel Studio" width="100%"></p>

# Panduan Bahasa Indonesia

**Termux Reel Studio** mengubah satu file HTML menjadi video vertikal 1080×1920 lengkap dengan suara narasi AI. Semua proses jalan di HP Android lewat Termux, tanpa aplikasi edit video dan tanpa PC.

[← Kembali ke README (English)](../README.md)

---

## 1. Pasang sekali (cara paling gampang)

1. Pasang **Termux** dari F-Droid atau GitHub (versi Play Store sudah usang).
2. Buka Termux, tempel perintah ini, lalu Enter:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/Bimobudimantoro/termux-reel-studio/main/install.sh | bash
   ```

3. Tunggu sampai selesai (5–15 menit, tergantung internet). Kalau ditanya `Y/n`, tekan **Enter**.
4. Saat diminta **kunci Gemini**:
   - Buka **aistudio.google.com/apikey** → *Create API key* → salin.
   - Tempel di Termux (tidak akan terlihat), lalu Enter.
   - Mau lewati? Tekan Enter saja. Video tetap bersuara pakai suara cadangan (Edge TTS).
5. Coba render demo:

   ```bash
   reel demo
   ```

   Browser akan terbuka dan menyimpan `demo.mp4` ke folder **Download** (muncul di Galeri).

## 2. Tiap hari: dari buka Termux sampai video jadi

1. Buka [`AI-PROMPT.md`](AI-PROMPT.md), salin kotak prompt, isi **TOPIC** dan **STYLE**, lalu kirim ke AI (Claude, Gemini, ChatGPT).
2. Salin **seluruh jawaban AI** (teks di luar kode ikut tersalin tidak apa-apa).
3. Buka Termux, ketik:

   ```bash
   reel new
   ```

4. **Tekan lama** layar → **Paste** → **Enter** → tombol **CTRL** lalu huruf **d**.
5. Tunggu 3–5 menit. Jangan tutup Termux.
6. Browser terbuka → video `reelNN.mp4` tersimpan di **Galeri**. Caption tercetak di Termux, tinggal disalin.
7. Upload ke Reels / Shorts / TikTok.

> ⚠️ Yang ditempel ke Termux adalah **jawaban AI**, bukan prompt. Kalau salah tempel, program berhenti sendiri dengan pesan **STOP**.

## 3. Perintah

| Perintah | Fungsi |
|---|---|
| `reel new` | Tempel jawaban AI → video bersuara → Galeri |
| `reel new 5` | Ulang video nomor 5 |
| `reel gallery file.mp4` | Kirim ulang video ke Galeri |
| `reel key` | Ganti kunci Gemini |
| `reel voices` | Dengar 6 contoh suara (memakai 6 jatah kuota) |
| `reel demo` | Render video demo |
| `reel update` | Perbarui ke versi terbaru |

## 4. Ganti suara

Suara bawaan: **Zubenelgenubi** (laki-laki, santai). Ganti permanen, misalnya ke Charon:

```bash
echo 'export GVOICE=Charon' >> ~/.bashrc && source ~/.bashrc
```

**Soal kuota Gemini gratis:** ada batas permintaan per hari (lihat di Google AI Studio → Rate limit). Satu video = satu permintaan. Kalau kuota habis, semua adegan otomatis pakai suara cadangan supaya tidak campur. Kuota reset sekitar pukul 15.00 WIB.

## 5. Kalau ada masalah

| Muncul tulisan | Solusi |
|---|---|
| `STOP: that is the PROMPT` | Kirim prompt ke AI dulu, lalu tempel **jawabannya**. |
| `Gemini gagal (kuota harian habis)` | Tunggu reset sekitar 15.00 WIB, lalu `reel new 5` (nomor videonya). |
| `Chromium tidak ketemu` | `pkg install x11-repo && pkg install chromium` |
| Video tidak masuk Galeri | `reel gallery ~/reels/reel05.mp4` lalu izinkan unduhan. |
| Muncul `GAGAL` warna lain | Foto layarnya, buka *Issue* di GitHub repo ini. |
