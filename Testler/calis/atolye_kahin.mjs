// Z22c: Atölye boyasının kâhin örnekleri. Atlas-Claude-Dore Calis.html'deki `paint()` işlevini olduğu gibi alır,
// sahte bir tuvalle küçük bir örnek görüntü üzerinde çalıştırır ve renk/ışık türlerinin çıktısını yazar. Swift'teki
// `AtolyeBoyasi.boya` (NoraCekirdek) aynı girdiyle aynı baytları vermeli (AtolyeBoyasiTests).
//
//   node Testler/calis/atolye_kahin.mjs <02-Calis klasörü> <çıktı.json>
//
// Biçim türleri (yakınlaşma, ayna, dalga, cam, yumuşatma) gerçek tuvalin `drawImage` ölçeklemesine bağlı; onlar
// geometriyle (bölge, katman) ayrıca sınanır.
import fs from 'node:fs'
import path from 'node:path'

const [paket, cikti] = process.argv.slice(2)
if (!paket || !cikti) { console.error('kullanım: atolye_kahin.mjs <02-Calis> <çıktı.json>'); process.exit(2) }
const html = fs.readFileSync(path.join(paket, 'Calis.html'), 'utf8')
function govde(bas) {
  const i = html.indexOf(bas); if (i < 0) throw new Error(bas + ' yok')
  let j = html.indexOf('{', i), d = 0, s = null
  for (let k = j; k < html.length; k++) {
    const c = html[k]
    if (s) { if (c === '\\') { k++; continue } if (c === s) s = null; continue }
    if (c === '"' || c === "'" || c === '`') s = c
    else if (c === '{') d++
    else if (c === '}' && --d === 0) return html.slice(i, k + 1)
  }
}
const paintKodu = govde('function paint(){')
const limit = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v))

// Örnek görüntü: 12 × 8, altın, mavi, koyu, açık ve gri tonlar karışık (her türün dallarına girsin)
const en = 12, boy = 8
const taban = []
for (let y = 0; y < boy; y++) for (let x = 0; x < en; x++) {
  const r = (x * 53 + y * 29 + 40) % 256, g = (x * 31 + y * 47 + 90) % 256, b = (x * 17 + y * 71 + 10) % 256
  const altin = (x + y) % 4 === 0
  taban.push(altin ? 214 : r, altin ? 168 : g, altin ? 74 : b, 255)
}

const TURLER = ['gold', 'beam', 'shadow', 'pool', 'window', 'fog', 'mist', 'earth', 'pastel', 'gray', 'sat', 'warm', 'heat', 'print', 'edge']
const DEGERLER = [0, 0.25, 0.52, 1]
const ornekler = []
for (const tur of TURLER) for (const t of DEGERLER) {
  let yakalanan = null
  const ctx = {
    drawImage() {}, save() {}, restore() {}, beginPath() {}, arc() {}, fill() {}, stroke() {}, lineTo() {}, fillRect() {},
    translate() {}, scale() {},
    getImageData() { return { data: new Uint8ClampedArray(taban) } },
    putImageData(o) { yakalanan = Array.from(o.data) },
  }
  const lab = { base: {}, ctx, t, k: 0, type: tur, canvas: { width: en, height: boy }, data: new Uint8ClampedArray(taban), original: false, coords: null }
  const paint = new Function('lab', 'limit', `${paintKodu}; return paint`)(lab, limit)
  paint()
  if (!yakalanan) throw new Error(`${tur} çıktı vermedi`)
  ornekler.push({ tur, t, piksel: yakalanan })
}
fs.writeFileSync(cikti, JSON.stringify({ kaynak: 'Atlas-Claude-Dore Calis.html paint(); Testler/calis/atolye_kahin.mjs', en, boy, taban, ornekler }) + '\n')
console.log(`${ornekler.length} örnek`)
