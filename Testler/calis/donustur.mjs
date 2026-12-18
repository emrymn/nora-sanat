// Z22c: Çalış'ın Gör · Öğren · Atölye verisi. Emre'nin Atlas-Claude-Dore paketindeki 02-Calis klasörünü (Calis.html,
// Ogren.html, db.json, designs.json, routes.json, Dersler.json, toolsByEra.json) sitenin katalog anahtarlarıyla
// `calis_paketi.json`'a çevirir; eşleşmeyenleri ayrı rapora yazar.
//
//   node Testler/calis/donustur.mjs <02-Calis klasörü> <sanat-atlasi/data> <çıktı.json> <rapor.md>
//
// - Dönemlerin ortak anahtarı db.json sırası ve adı (`akim`): uygulamadaki dönem adlarıyla aynı.
// - Gör (routes.json): 67 eserin 61'i sitenin yürüyüşlerinden (data/yuruyus.json: aynı nokta metinleri); görseli o
//   yürüyüşün yerel görseli, koordinatlar o görsele göre. Kalanlar katalogda sanatçı + Türkçe adla bulunur.
// - Öğren (Dersler.json; Ogren.html `units` ile aynı): görsel kimlikleri prototipe özel, eserler sanatçı + adla bulunur.
// - Atölye (toolsByEra.json, Calis.html `subject`): k=3 Mona Lisa, k=1 Gör'ün ilk eseri, öteki dönemlerde kapak eseri.
// - Prototip görselinin en-boy oranı `oran`'da; katalogdaki görsel %3'ten farklıysa `farkliKirpim` (koordinat uygulanmaz).
// - Görseller pakete gömülmez: uygulama sitenin yerel görselini (R2) kullanır.
import fs from 'node:fs'
import path from 'node:path'

const [paket, veri, cikti, rapor, hizaDosyasi] = process.argv.slice(2)
if (!paket || !veri || !cikti || !rapor) {
  console.error('kullanım: donustur.mjs <02-Calis> <data> <çıktı.json> <rapor.md> [hizalar.json]'); process.exit(2)
}
const okuJ = (f) => JSON.parse(fs.readFileSync(f, 'utf8'))
const p = (f) => path.join(paket, f)

// ---- Prototipten diziler (görseller yalnız oran ölçmek için okunur)
function dizi(html, bas) {
  const i = html.indexOf(bas); if (i < 0) throw new Error(bas + ' yok')
  let j = html.indexOf('[', i), d = 0, s = null
  for (let k = j; k < html.length; k++) {
    const c = html[k]
    if (s) { if (c === '\\') { k++; continue } if (c === s) s = null; continue }
    if (c === '"' || c === "'" || c === '`') s = c
    else if (c === '[') d++
    else if (c === ']' && --d === 0) return html.slice(j, k + 1)
  }
}
function nesne(html, bas) {
  const i = html.indexOf(bas); if (i < 0) throw new Error(bas + ' yok')
  let j = html.indexOf('{', i), d = 0, s = null
  for (let k = j; k < html.length; k++) {
    const c = html[k]
    if (s) { if (c === '\\') { k++; continue } if (c === s) s = null; continue }
    if (c === '"' || c === "'" || c === '`') s = c
    else if (c === '{') d++
    else if (c === '}' && --d === 0) return html.slice(j, k + 1)
  }
}
function boyut(b) {
  if (b[0] === 0xff && b[1] === 0xd8) {
    let i = 2
    while (i < b.length) {
      if (b[i] !== 0xff) { i++; continue }
      const m = b[i + 1]
      if (m >= 0xc0 && m <= 0xcf && m !== 0xc4 && m !== 0xc8 && m !== 0xcc) return [b.readUInt16BE(i + 7), b.readUInt16BE(i + 5)]
      i += 2 + b.readUInt16BE(i + 2)
    }
  }
  if (b.toString('ascii', 0, 4) === 'RIFF') {
    const t = b.toString('ascii', 12, 16)
    if (t === 'VP8 ') return [b.readUInt16LE(26) & 0x3fff, b.readUInt16LE(28) & 0x3fff]
    if (t === 'VP8L') { const v = b.readUInt32LE(21); return [(v & 0x3fff) + 1, ((v >> 14) & 0x3fff) + 1] }
    if (t === 'VP8X') return [b.readUIntLE(24, 3) + 1, b.readUIntLE(27, 3) + 1]
  }
  if (b[0] === 0x89) return [b.readUInt32BE(16), b.readUInt32BE(20)]
  return null
}
const veriBoyu = (url) => {
  const i = (url || '').indexOf('base64,'); if (i < 0) return null
  return boyut(Buffer.from(url.slice(i + 7, i + 7 + 60000), 'base64'))
}
const yuvarla = (x, n = 3) => Math.round(x * 10 ** n) / 10 ** n
const oranOlc = (url) => { const b = veriBoyu(url); return b ? yuvarla(b[0] / b[1]) : null }

const calis = fs.readFileSync(p('Calis.html'), 'utf8')
const ogren = fs.readFileSync(p('Ogren.html'), 'utf8')
const rotaHam = JSON.parse(dizi(calis, 'const routes='))
const dbHam = JSON.parse(dizi(calis, 'const db='))
const mona = calis.match(/const mona='([^']*)'/)[1]
const sanatHam = JSON.parse(nesne(ogren, 'const art='))
const birimler = JSON.parse(dizi(ogren, 'units=['))
const routes = okuJ(p('routes.json')), db = okuJ(p('db.json')), tasarimlar = okuJ(p('designs.json'))
const dersler = okuJ(p('Dersler.json')), araclar = okuJ(p('toolsByEra.json'))

// ---- Sitenin kataloğu (Testler/donemler/donustur.mjs ile aynı kurallar)
const oku = (f) => okuJ(path.join(veri, f))
const sanatciListesi = oku('sanatcilar.json')
const sanatcilar = new Map(sanatciListesi.map((s) => [s.id, s]))
const onbellek = oku('eserler_onbellek.json').sanatcilar
const trAdlar = oku('eser_adlari_tr.json').adlar
const yerel = oku('yerel_gorseller.json').gorseller
const oranlar = oku('gorsel_oranlari.json').oranlar
const yuruyus = oku('yuruyus.json').eserler
const dosyaNormal = (a) => {
  let s = (a || '').trim()
  if (/%[0-9A-Fa-f]{2}/.test(s)) try { s = decodeURIComponent(s) } catch {}
  if (s.toLowerCase().startsWith('file:')) s = s.slice(5)
  s = s.replace(/ /g, '_'); return s ? s[0].toUpperCase() + s.slice(1) : s
}
const yerelAd = (g) => {
  const v = g.d ? dosyaNormal(g.d) : (g.i || g.u || '')
  return yerel[`${g.k}:${v}`] || yerel[`${g.k}:${g.d || g.i || g.u || ''}`] || null
}
const norm = (x) => (x || '').toLowerCase().replace(/[’‘]/g, "'").replace(/ı/g, 'i').normalize('NFKD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, ' ').trim()
const cikarilan = new Set((oku('cikarilan_gorseller.json').anahtarlar || []).map((x) => x.normalize('NFC')))
const duzeltme = oku('eser_duzeltmeleri.json')
const kopyalar = oku('kopya_eserler.json').sanatcilar || {}
const cikarAnahtari = (g) => (g.k === 'commons' ? dosyaNormal(g.d).toLowerCase() : `${g.k}:${g.d || g.i || g.u || ''}`).normalize('NFC')
function kurallar(sid, l) {
  l = l.map((e) => ({ ...e, ham: e.ham.filter((g) => !cikarilan.has(cikarAnahtari(g))) })).filter((e) => e.ham.length)
  const cikar = new Set((duzeltme.cikar?.[sid] || []).map((x) => x.qid))
  const gc = duzeltme.gorsel_cikar?.[sid] || {}
  l = l.filter((e) => !(e.qid && cikar.has(e.qid))).map((e) => {
    const atilan = e.qid && gc[e.qid] ? new Set(gc[e.qid].map((x) => dosyaNormal(x).toLowerCase().normalize('NFC'))) : null
    return atilan ? { ...e, ham: e.ham.filter((g) => !(g.k === 'commons' && atilan.has(cikarAnahtari(g)))) } : e
  }).filter((e) => e.ham.length)
  const yer = new Map(l.map((e, i) => [e.anahtar, i])), sil = new Set()
  for (const c of kopyalar[sid] || []) {
    const si = yer.get(c.sil), ki = yer.get(c.kalan)
    if (si === undefined || ki === undefined || si === ki || sil.has(c.kalan)) continue
    sil.add(c.sil)
  }
  return l.filter((e) => !sil.has(e.anahtar)).map((e) => ({ ...e, gorseller: e.ham.map(yerelAd) }))
}
const gorselAnahtari = (g) => g?.k === 'commons' ? 'c:' + dosyaNormal(g.d).toLowerCase() : `${g?.k}:${g?.i || g?.u}`
const katalogOnbellegi = new Map()
function katalogEserleri(sid) {
  if (katalogOnbellegi.has(sid)) return katalogOnbellegi.get(sid)
  const l = (onbellek[sid]?.eserler || []).map((e) => {
    const g = e.gorseller || []
    const anahtar = e.kurs ? gorselAnahtari(g[0]) : e.qid ? 'q:' + e.qid : gorselAnahtari(g[0])
    return { anahtar, qid: e.qid, baslik: e.baslik || '', tr: trAdlar[e.qid || ''] || trAdlar[`${sid}|${e.baslik}`] || '', ham: g }
  })
  if (!onbellek[sid]) for (const k of sanatcilar.get(sid)?.kurs_eserleri || []) {
    if (!k.commons_dosya) continue
    const g = { k: 'commons', d: dosyaNormal(k.commons_dosya) }
    if (l.some((e) => e.anahtar === 'c:' + g.d.toLowerCase())) continue
    l.push({ anahtar: 'c:' + g.d.toLowerCase(), qid: null, baslik: k.baslik, tr: '', ham: [g] })
  }
  const s = kurallar(sid, l)
  katalogOnbellegi.set(sid, s)
  return s
}

// ---- Sanatçı adı → kimlik
const adHaritasi = new Map(sanatciListesi.map((s) => [norm(s.ad), s.id]))
// İki elli ya da atölye işi: katalogdaki ana sanatçıya bağlanır (künyede paketteki ad kalır)
const SANATCI_ELLE = {
  'Simone Martini ve Lippo Memmi': 'simone-martini',
  'Robert Campin’in atölyesi': 'robert-campin',
  'Frans Hals ve Pieter Codde': 'frans-hals',
  // Kısa adlar (dönemin sanatçı listesinde yok): katalogdaki tek karşılığı
  'Tiziano': 'titian',
  'David': 'jacques-louis-david',
}
function sanatciBul(ad, kisiler = []) {
  if (SANATCI_ELLE[ad]) return SANATCI_ELLE[ad]
  const n = norm(ad)
  if (adHaritasi.has(n)) return adHaritasi.get(n)
  // db.json'daki kısa adlar (Leonardo, van Gogh): dönemin sanatçı listesindeki tam adla
  const tam = kisiler.find((k) => norm(k) === n) || kisiler.find((k) => ` ${norm(k)} `.includes(` ${n} `))
  if (tam && adHaritasi.has(norm(tam))) return adHaritasi.get(norm(tam))
  const tum = sanatciListesi.filter((s) => ` ${norm(s.ad)} `.includes(` ${n} `))
  return tum.length === 1 ? tum[0].id : null
}

// ---- Eser eşleştirme
// Elle eşleşenler. Adı tutmayanlar ve aynı adlı birden çok sürümü olanlar: sürüm, prototip görseli sitenin görseliyle
// karşılaştırılarak seçildi (hizala.py'nin ilintisi parantezde). `yok`: katalogda doğru görsel yok, görsel gösterilmez.
const ESER_ELLE = {
  'sofonisba-anguissola|Satranç Oyunu': { qid: 'Q23008305' },                         // Satranç Oynayan … Kız Kardeşleri
  'frans-hals|Yüzbaşı Reael’in Birliği': { qid: 'Q5779800' },                         // De magere compagnie
  'angelica-kauffman|Gracchus Kardeşlerin Annesi Cornelia': { tr: 'Gracchusların Annesi Kornelia' },
  'cimabue|Meleklerle Çevrili Meryem ve Çocuk İsa': { qid: 'Q1608116' },              // Louvre Maestà (Gotik kapağı)
  // Gör'ün ilk eseriyle aynı triptik (adla bulunan Q5815959 yalnız iki panel; 0,93)
  'simone-martini|Müjde': { anahtar: 'c:simone_martini_and_lippo_memmi_-_the_annunciation_and_two_saints_-_wga15010.jpg' },
  'giuseppe-maria-crespi|Pire Arayan Kadın': { qid: 'Q18685524' },                     // Louvre sürümü (1,00); WGA5774 başka
  'paul-cezanne|Kâğıt Oynayanlar': { anahtar: 'met:https://images.metmuseum.org/CRDImages/ep/web-large/DP231550.jpg' }, // Met, dört figür (0,99)
  'gustave-moreau|Beliriş': { qid: 'Q3818663' },                                       // Google Art Project sürümü (1,00); sitenin yürüyüşü Fogg'unkini kullanır
  'jean-honore-fragonard|Salıncak': { qid: 'Q2629559' },                               // Wallace (1,00); NGA'daki başka resim
  'rosso-fiorentino|Çarmıhtan İndiriliş': { yok: 'Katalogdaki görsel Sansepolcro’daki Deposizione; Volterra’daki Çarmıhtan İndiriliş katalogda yok' },
}
const eksikler = [], elleSecilen = []
function katalogdaBul(sid, ad) {
  const l = sid ? katalogEserleri(sid) : []
  const n = norm(ad.split(' (')[0]), tam = norm(ad)
  return l.find((x) => x.tr && (norm(x.tr) === tam || norm(x.tr) === n))
    || l.find((x) => norm(x.baslik) === tam || norm(x.baslik) === n)
    || l.find((x) => x.tr && norm(x.tr.split(' (')[0]) === n)
    || l.find((x) => n.length > 5 && ` ${norm(x.tr)} `.includes(` ${n} `))
    || l.find((x) => n.length > 5 && ` ${norm(x.baslik)} `.includes(` ${n} `))
    || null
}
function eserKaydi(yer, sanatciAdi, ad, oran, { sid = null, yuruyusSid = null } = {}) {
  const e = { ad, sanatci: sid || yuruyusSid, sanatciAdi, oran: oran ?? 0 }
  const elle = ESER_ELLE[`${sid || yuruyusSid}|${ad}`]
  let m = null, gorsel = null
  if (elle?.yok) {
    eksikler.push({ yer, sanatciAdi, ad, neden: elle.yok })
    e.katalogDisi = elle.yok
    return e
  }
  if (elle) {
    m = katalogEserleri(e.sanatci).find((x) => (elle.qid && x.qid === elle.qid) || (elle.tr && x.tr === elle.tr) || (elle.anahtar && x.anahtar === elle.anahtar)) || null
    if (!m) hata(`${yer}: elle eşleşme katalogda yok`)
    elleSecilen.push(`${yer}: ${sanatciAdi}, ${ad} → \`${m.anahtar}\``)
  } else if (yuruyusSid) {
    const y = yuruyus[yuruyusSid]
    gorsel = y.gorsel
    m = katalogEserleri(yuruyusSid).find((x) => (y.qid && x.qid === y.qid) || x.gorseller.includes(y.gorsel)) || null
  } else {
    m = katalogdaBul(sid, ad)
  }
  if (!m) {
    eksikler.push({ yer, sanatciAdi, ad, neden: sid ? 'katalogda eser bulunamadı' : 'sanatçı katalogda yok' })
    e.katalogDisi = sid ? 'eşleşmedi' : 'sanatçı katalogda yok'
    if (gorsel) e.gorsel = gorsel
    return e
  }
  e.anahtar = m.anahtar
  gorsel = gorsel || m.gorseller.find(Boolean)
  if (gorsel) e.gorsel = gorsel
  return e
}

// Gör: rota bir site yürüyüşü mü (aynı nokta metinleri)
const metinden = new Map()
for (const [sid, y] of Object.entries(yuruyus)) for (const n of y.noktalar || []) metinden.set(norm(n.metin).slice(0, 80), sid)
const rotaSid = (w) => {
  const s = new Set(w[3].map((n) => metinden.get(norm(n.metin).slice(0, 80))).filter(Boolean))
  return s.size === 1 ? [...s][0] : null
}

// ---- Denetimler: paketin parçaları birbirini tutuyor mu
const hata = (m) => { throw new Error(m) }
if (db.length !== 24 || routes.length !== 24 || dersler.length !== 24 || araclar.length !== 24 || tasarimlar.length !== 24) hata('24 dönem değil')
dersler.forEach((d, k) => { if (d.donem !== db[k].name) hata(`Dersler ${k}: ${d.donem} ≠ ${db[k].name}`) })
routes.forEach((r, k) => r.forEach((w, j) => {
  const h = rotaHam[k][j]
  if (h[0] !== w[0] || h[1] !== w[1] || JSON.stringify(h[3]) !== JSON.stringify(w[3])) hata(`routes ${k}/${j} Calis.html ile farklı`)
}))
const dersSayisi = dersler.reduce((n, d) => n + d.dersler.length, 0)
if (dersSayisi !== 74) hata(`ders sayısı ${dersSayisi}`)
const rotaEser = routes.reduce((n, r) => n + r.length, 0), rotaNokta = routes.reduce((n, r) => n + r.reduce((m, w) => m + w[3].length, 0), 0)
if (rotaEser !== 67 || rotaNokta !== 355) hata(`rota ${rotaEser}/${rotaNokta}`)
// Ogren.html `units` = Dersler.json
dersler.forEach((d, k) => d.dersler.forEach((l, i) => {
  const u = birimler[k][i]
  if (u[0] !== l.baslik || u[1] !== l.metin || u[2] !== l.ekBaslik || u[3] !== l.ekMetin) hata(`Ogren.html ${k}/${i} metni farklı`)
  l.eserler.forEach((e, j) => {
    const w = u[4 + j]
    if (!w || sanatHam[w[0]][1] !== e.ad || w[1] !== e.odakX || w[2] !== e.odakY || w[3] !== e.genislik) hata(`Ogren.html ${k}/${i}/${j} eser farklı`)
  })
}))
// CSV (kontrol kopyası): metinler aynı mı
const csv = fs.readFileSync(p('Ogren-Anlam-Metinler.csv'), 'utf8').replace(/^\uFEFF/, '')
function csvSatirlari(s) {
  const satirlar = []; let alan = '', satir = [], tirnak = false
  for (let i = 0; i < s.length; i++) {
    const c = s[i]
    if (tirnak) { if (c === '"') { if (s[i + 1] === '"') { alan += '"'; i++ } else tirnak = false } else alan += c; continue }
    if (c === '"') tirnak = true
    else if (c === ',') { satir.push(alan); alan = '' }
    else if (c === '\n' || c === '\r') { if (c === '\r' && s[i + 1] === '\n') i++; satir.push(alan); satirlar.push(satir); satir = []; alan = '' }
    else alan += c
  }
  if (alan || satir.length) { satir.push(alan); satirlar.push(satir) }
  return satirlar
}
const csvFarklari = []
const csvL = csvSatirlari(csv).slice(1).filter((x) => x.length > 8)
if (csvL.length !== 74) csvFarklari.push(`CSV ${csvL.length} satır`)
for (const [donem, sira, , eser1, , eser2, baslik, metin, ekBaslik, ekMetin] of csvL) {
  const l = dersler.find((d) => d.donem === donem)?.dersler[+sira - 1]
  if (!l) { csvFarklari.push(`${donem} ${sira}: JSON'da yok`); continue }
  for (const [a, b, ad] of [[baslik, l.baslik, 'ders'], [metin, l.metin, 'ana metin'], [ekBaslik, l.ekBaslik, 'ek başlık'], [ekMetin, l.ekMetin, 'ek metin']]) {
    if (norm(a) !== norm(b)) csvFarklari.push(`${donem} ${sira}: ${ad} farklı`)
  }
  if (norm(eser1) !== norm(l.eserler[0]?.ad) || norm(eser2) !== norm(l.eserler[1]?.ad)) csvFarklari.push(`${donem} ${sira}: eser adı farklı`)
}

// ---- Atölye
const ikinciBasliklar = ['Halenin biçimi', 'Anahtarların yeri', 'Dışbükey cam', 'Bakışın sınırı', 'Renk grupları', 'Parmakların dili', 'Gölgenin ağırlığı', 'Kapıdaki adam', 'Dantelin ışığı', 'Ekmek kabuğu', 'Taştaki yazı', 'Sıcak ve soğuk', 'Hareket yayı', 'Eğilen başlar', 'İnsanın ölçeği', 'Bitkilerin rengi', 'Kürk ve kadife', 'Üç duruş', 'Güneşin değeri', 'Dağ ve dalga', 'Boya izleri', 'Kayığın ölçeği', 'İki desen', 'Göğün sıcaklığı']
if (calis.indexOf(ikinciBasliklar.map((x) => `'${x}'`).join(',')) < 0) hata('Atölye ikinci başlıkları Calis.html ile farklı')
const TURLER = new Set(['gold', 'close', 'grid', 'glass', 'soft', 'pan', 'distance', 'trace', 'axis', 'stretch', 'wave', 'beam', 'shadow', 'pool', 'window', 'fog', 'mist', 'earth', 'pastel', 'gray', 'sat', 'warm', 'heat', 'print', 'edge'])
// labPaths (Calis.html): iz sürme denemelerinin yolu
const izYollari = Function('return ' + nesne(calis, 'const labPaths='))()
function deneme(k, n) {
  const [tur, sol, sag, ham] = araclar[k].slice(1 + 4 * n, 5 + 4 * n)
  if (!TURLER.has(tur)) hata(`bilinmeyen Atölye türü ${tur}`)
  const m = ham.match(/ (\d+) (\d+) ([\d.]+)$/)
  const d = { tur, baslik: n ? ikinciBasliklar[k] : araclar[k][0], sol, sag, yonerge: ham.replace(/ \d+ \d+ [\d.]+$/, '') }
  if (m) d.yakin = m.slice(1).map(Number)
  if (tur === 'close' && !d.yakin) hata(`${k}/${n}: yakınlaşma koordinatı yok`)
  if (tur === 'trace') { if (!izYollari[k]) hata(`${k}: iz yolu yok`); d.iz = izYollari[k] }
  return d
}

// ---- Dönemler
const LENS = [[51, 27, 2.9], [40, 51, 2.2], [50, 30, 3.7], [50, 39, 1.7], [51, 74, 2.4], [53, 81, 2.3], [55, 45, 1.7], [55, 56, 3.4], [49, 30, 1.45], [35, 52, 1.6], [46, 61, 2.6], [29, 49, 2.3], [22, 54, 2.6], [45, 39, 2.1], [73, 41, 2.2], [42, 73, 2.2], [50, 18, 2.1], [47, 55, 1.4], [61, 40, 1.6], [62, 71, 2.4], [50, 36, 2], [37, 84, 2.6], [37, 46, 2.4], [50, 50, 1.3]]
const KAVIS = ['kemer', 'kare', 'oval', 'kemer', 'kemer', 'egri', 'kare', 'kare', 'oval', 'kare', 'kare', 'oval', 'oval', 'kemer', 'basik', 'kemer', 'kemer', 'kare', 'dalgali', 'kare', 'oval', 'kemer', 'kare', 'kare']
if (calis.indexOf('const [x,y,z]=' + JSON.stringify(LENS)) < 0) hata('LENS tablosu Calis.html ile farklı')
let gorSay = 0, yuruyustenSay = 0
const donemler = db.map((d, k) => {
  const [spec, ...basliklar] = tasarimlar[k].split('|')
  const [duzen, yazi, zemin, metin, cizgi] = spec.split(' ')
  const kisiler = d.people || []
  const gor = routes[k].map((w, j) => {
    const [sanatciAdi, ad, yil, noktalar] = w, h = rotaHam[k][j]
    const ys = rotaSid(w)
    if (ys) yuruyustenSay++
    gorSay += noktalar.length
    const sid = ys || sanatciBul(sanatciAdi, kisiler)
    const eser = eserKaydi(`Gör · ${d.name} · ${j + 1}`, sanatciAdi, ad, oranOlc(h[4]), { sid, yuruyusSid: ys })
    return { eser, yil, kirpim: h[5], noktalar: noktalar.map((n) => ({ ad: n.ad, x: n.x, y: n.y, w: n.w, h: n.h, metin: n.metin })) }
  })
  const ogrenDersleri = dersler[k].dersler.map((l, i) => ({
    baslik: l.baslik, metin: l.metin, ekBaslik: l.ekBaslik, ekMetin: l.ekMetin,
    eserler: l.eserler.map((e, j) => {
      const id = birimler[k][i][4 + j][0]
      const sid = sanatciBul(e.sanatci, kisiler)
      return {
        eser: eserKaydi(`Öğren · ${d.name} · ${i + 1}.${j + 1}`, e.sanatci, e.ad, oranOlc(sanatHam[id][0]), { sid }),
        yil: e.yil, odak: [e.odakX, e.odakY], genislik: e.genislik,
      }
    }),
    kaynaklar: l.kaynaklar.map(([tur, ad, adres]) => ({ tur, ad, adres })),
  }))
  // Atölye konusu (`subject(k)`)
  let atolyeEseri
  if (k === 3) atolyeEseri = eserKaydi(`Atölye · ${d.name}`, 'Leonardo da Vinci', 'Mona Lisa', oranOlc(mona), { sid: 'leonardo-da-vinci' })
  else if (k === 1) atolyeEseri = gor[0].eser
  else atolyeEseri = eserKaydi(`Atölye · ${d.name}`, d.painter, d.art, oranOlc(dbHam[k].img), { sid: sanatciBul(d.painter, kisiler) })
  return {
    sira: k, akim: d.name, tarih: d.era, renk: d.color, altin: d.gold,
    gorunus: { duzen, yazi, zemin: '#' + zemin, metin: '#' + metin, cizgi: '#' + cizgi, kavis: KAVIS[k], mercek: LENS[k] },
    basliklar,
    aciklamalar: d.caption,
    ogrenSanatcisi: d.learn ? { ad: d.learn, sid: sanatciBul(d.learn, kisiler) } : null,
    gor, ogren: ogrenDersleri,
    atolye: { ad: araclar[k][0], eser: atolyeEseri, denemeler: [deneme(k, 0), deneme(k, 1)] },
  }
})

// ---- Koordinatları sitenin görseline çevir (hizala.py). Prototipteki koordinatlar prototipe gömülü görsele göre;
// `kutu` = o görselin sitenin görselindeki yeri. Güvenilir hiza yoksa ve eser sitenin bir yürüyüşündeyse, aynı metinli
// noktaların sitedeki koordinatlarından eksen başına doğrusal uyum kurulur. İkisi de yoksa `farkliKirpim`.
const hizalar = hizaDosyasi ? okuJ(hizaDosyasi).hizalar : null
const ESIK = 0.75
const hizaOzeti = { ayni: 0, kaydirildi: 0, noktalarla: 0, uygulanmadi: [] }
const yuvarla4 = (x) => Math.round(x * 1e4) / 1e4
function uyum(ciftler) {
  // x' = a·x + b (en küçük kareler); ciftler: [[x, x'], …]
  const n = ciftler.length, sx = ciftler.reduce((t, [x]) => t + x, 0), sy = ciftler.reduce((t, [, y]) => t + y, 0)
  const sxx = ciftler.reduce((t, [x]) => t + x * x, 0), sxy = ciftler.reduce((t, [x, y]) => t + x * y, 0)
  const a = (n * sxy - sx * sy) / (n * sxx - sx * sx), b = (sy - a * sx) / n
  return { a, b, hata: Math.max(...ciftler.map(([x, y]) => Math.abs(a * x + b - y))) }
}
const noktaUyumu = new Map()
if (hizalar) donemler.forEach((d, k) => d.gor.forEach((g, j) => {
  const y = yuruyus[g.eser.sanatci]
  if (!y || y.gorsel !== g.eser.gorsel) return
  const es = g.noktalar.map((n) => [n, y.noktalar.find((m) => norm(m.metin) === norm(n.metin))]).filter(([, m]) => m)
  if (es.length < 3) return
  const ux = uyum(es.map(([n, m]) => [n.x + n.w / 2, m.x + m.w / 2])), uy = uyum(es.map(([n, m]) => [n.y + n.h / 2, m.y + m.h / 2]))
  if (ux.hata < 0.05 && uy.hata < 0.05) noktaUyumu.set(g.eser.gorsel, { kutu: [ux.b, uy.b, ux.a, uy.a], site: y, ux, uy })
}))
function donusum(anahtar, e) {
  if (!hizalar || !e.gorsel) return null
  const h = hizalar[anahtar]
  if (h && h.ilinti >= ESIK) return { kutu: h.kutu, yontem: h.kutu.join() === '0,0,1,1' ? 'ayni' : 'kaydirildi' }
  const u = noktaUyumu.get(e.gorsel)
  if (u) return { kutu: u.kutu, yontem: 'noktalarla', site: u.site }
  return null
}
const cevir = (t, x, y) => [yuvarla4(t[0] + x * t[2]), yuvarla4(t[1] + y * t[3])]
function uygula(anahtar, e, yer, f) {
  const d = donusum(anahtar, e)
  if (!e.gorsel) return
  if (!d) { e.farkliKirpim = true; hizaOzeti.uygulanmadi.push(`${yer}: ${e.sanatciAdi}, ${e.ad}`); return }
  hizaOzeti[d.yontem]++
  if (oranlar[e.gorsel]) e.oran = oranlar[e.gorsel]
  f(d.kutu, d)
}
if (hizalar) donemler.forEach((d, k) => {
  d.gor.forEach((g, j) => uygula(`gor:${k}/${j}`, g.eser, `Gör · ${d.akim} · ${j + 1}`, (t, dn) => {
    g.noktalar = g.noktalar.map((n) => {
      // Güvenilir hiza yoksa sitedeki aynı metinli noktanın kendi koordinatları
      const m = dn.yontem === 'noktalarla' ? dn.site.noktalar.find((x) => norm(x.metin) === norm(n.metin)) : null
      if (m) return { ...n, x: m.x, y: m.y, w: m.w, h: m.h }
      const [x, y] = cevir(t, n.x, n.y)
      return { ...n, x, y, w: yuvarla4(n.w * t[2]), h: yuvarla4(n.h * t[3]) }
    })
    const [cx, cy] = cevir(t, g.kirpim[0], g.kirpim[1])
    g.kirpim = [Math.max(0, cx), Math.max(0, cy), Math.min(1, yuvarla4(g.kirpim[2] * t[2])), Math.min(1, yuvarla4(g.kirpim[3] * t[3]))]
  }))
  d.ogren.forEach((l, i) => l.eserler.forEach((e, j) => uygula(`ogren:${k}/${i}/${j}`, e.eser, `Öğren · ${d.akim} · ${i + 1}.${j + 1}`, (t) => {
    e.odak = cevir(t, e.odak[0], e.odak[1])
    e.genislik = yuvarla4(e.genislik * t[2])
  })))
  const a = d.atolye
  uygula(`atolye:${k}`, a.eser, `Atölye · ${d.akim}`, (t) => {
    for (const dn of a.denemeler) {
      if (dn.yakin) { const [x, y] = cevir(t, dn.yakin[0] / 100, dn.yakin[1] / 100); dn.yakin = [yuvarla4(x * 100), yuvarla4(y * 100), dn.yakin[2]] }
      if (dn.iz) dn.iz = dn.iz.map(([x, y]) => cevir(t, x, y))
    }
  })
})

const sonuc = {
  kaynak: 'Atlas-Claude-Dore paketi, 02-Calis (Calis.html, Ogren.html, db.json, designs.json, routes.json, Dersler.json, toolsByEra.json); Testler/calis/donustur.mjs',
  donemler,
}
fs.writeFileSync(cikti, JSON.stringify(sonuc) + '\n')

// ---- Rapor
const say = (f) => donemler.reduce((n, d) => n + f(d), 0)
const hepsi = (d) => [...d.gor.map((g) => g.eser), ...d.ogren.flatMap((l) => l.eserler.map((e) => e.eser)), d.atolye.eser]
const satirlar = [
  '# Çalış paketi: eşleşme raporu',
  '',
  `Kaynak: Atlas-Claude-Dore paketi, 02-Calis. \`Testler/calis/donustur.mjs\` yazar (Testler/calis/README.md).`,
  '',
  `- 24 dönem (db.json sırası ve adı), Gör: ${rotaEser} eser · ${gorSay} ayrıntı (${yuruyustenSay} eser sitenin yürüyüşlerinden), Öğren: ${dersSayisi} ders, Atölye: 48 deneme.`,
  `- Katalogda bulunan: ${say((d) => hepsi(d).filter((e) => e.anahtar).length)} / ${say((d) => hepsi(d).length)} eser kaydı.`,
  `- Ogren.html \`units\` ile Dersler.json aynı (metin, eser adı, odak, genişlik). CSV kontrol kopyası: ${csvFarklari.length ? csvFarklari.length + ' fark' : 'aynı'}.`,
  '',
  '## Katalogda bulunamayanlar',
  '',
  eksikler.length ? '| Yer | Sanatçı | Eser | Neden |\n|---|---|---|---|\n' + eksikler.map((e) => `| ${e.yer} | ${e.sanatciAdi} | ${e.ad} | ${e.neden} |`).join('\n') : 'Yok.',
  '',
  'Bu eserler ekranda görselsiz kalmaz: kart yerine adı ve sanatçısı yazılı boş çerçeve gösterilir; görsel uydurulmaz.',
  '',
  '## Elle seçilen eşleşmeler',
  '',
  'Adı tutmayan ya da aynı adlı birden çok sürümü olan eserler (sürüm, prototip görseli sitenin görseliyle karşılaştırılarak seçildi):',
  '',
  elleSecilen.map((x) => '- ' + x).join('\n'),
  '',
  '## Koordinatlar (hizala.py)',
  '',
  hizalar ? `Prototipteki koordinatlar sitenin görseline çevrildi: ${hizaOzeti.ayni} görsel aynı, ${hizaOzeti.kaydirildi} görsel kırpım farkıyla kaydırıldı, ${hizaOzeti.noktalarla} görselde sitenin yürüyüşündeki aynı noktalardan uyum kuruldu (ilinti ${ESIK}'in altında: başka fotoğraf).` : 'hizalar.json verilmedi: koordinatlar prototip görseline göre.',
  '',
  hizaOzeti.uygulanmadi.length ? 'Çevrilemeyen (koordinat uygulanmaz, `farkliKirpim`):\n\n' + hizaOzeti.uygulanmadi.map((x) => '- ' + x).join('\n') : 'Çevrilemeyen yok.',
  '',
  '## CSV farkları',
  '',
  csvFarklari.length ? csvFarklari.map((x) => '- ' + x).join('\n') : 'Yok.',
  '',
]
fs.writeFileSync(rapor, satirlar.join('\n'))
console.log(`${donemler.length} dönem, ${rotaEser} eser / ${gorSay} ayrıntı (${yuruyustenSay} yürüyüş), ${dersSayisi} ders, ${eksikler.length} eksik, hiza ${JSON.stringify({ ...hizaOzeti, uygulanmadi: hizaOzeti.uygulanmadi.length })}, CSV ${csvFarklari.length} fark`)
