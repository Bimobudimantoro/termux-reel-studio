# to_gallery <file> — save a file to the phone's Download folder (shows in Gallery)
# without Termux storage permission: serve it once on 127.0.0.1 and let the browser download it.
to_gallery() {
  local f="$1"
  [ -f "$f" ] || { echo "File tidak ada: $f"; return 1; }
  node -e '
const http=require("http"),fs=require("fs"),path=require("path");
const f=process.argv[1], name=path.basename(f); let done=false;
const type=name.endsWith(".mp4")?"video/mp4":"application/octet-stream";
http.createServer((q,r)=>{
  if(q.url!=="/"){r.writeHead(404);return r.end();}
  r.writeHead(200,{"Content-Type":type,"Content-Disposition":"attachment; filename=\""+name+"\"","Content-Length":fs.statSync(f).size,"Connection":"close"});
  const s=fs.createReadStream(f); s.pipe(r);
  s.on("end",()=>{ if(done)return; done=true; setTimeout(()=>{console.log("Terkirim: "+name+" -> folder Download (cek Galeri)");process.exit(0)},3000); });
}).listen(8765,"127.0.0.1",()=>console.log("Membuka browser untuk mengunduh "+name+" ..."));
setTimeout(()=>{console.log("Waktu habis (2 menit). Ulangi: reel gallery "+f);process.exit(0)},120000);
' "$f" &
  sleep 1
  termux-open-url "http://127.0.0.1:8765/"
  wait 2>/dev/null
}
kegaleri() { to_gallery "$@"; }
