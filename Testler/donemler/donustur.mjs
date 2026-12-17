// Z21: Galeri › Akımlar iç sayfalarının verisi. Emre'nin AtlasDonemler paketindeki (Claude-24-08-09) index.html'in
// `const D=[...]` dizisini ve `init9`/`ground`/`motif`/`ornament`/`filigree`/`awaken`'daki dönem tablolarını,
// paketteki dosya adları yerine sitenin katalog anahtarlarıyla `donem_sayfalari.json`'a çevirir.
//
//   node Testler/donemler/donustur.mjs <AtlasDonemler klasörü> <sanat-atlasi/data> <çıktı.json> [olculer.json]
//
// - Eserler sitenin kataloğunda (data/eserler_onbellek.json, sanatcilar.json kurs_eserleri) sanatçı kimliği + başlıkla
//   bulunur; `akim-<16 hex>.webp` adlı dosyalar zaten katalogdaki yerel görselin adıdır. Elle eşleşenler `ELLE`'de.
// - Katalogda olmayan eserler `katalogDisi` ile işaretlenir; görselleri sitede yerel adla (`gorsel`, sanat-atlasi #321).
// - Paket görselinin en-boy oranı `oran`'da: kılavuzlar (yüzde koordinatlar) yalnız aynı kırpmadaki görsele uygulanır.
// - olculer.json: prototipin 390 pt genişlikte hesaplanmış stilleri (Testler/donemler/olc.mjs); verilmezse gorunus boş.
import fs from 'node:fs'
import path from 'node:path'

const [paket, veri, cikti, olcuDosyasi] = process.argv.slice(2)
if (!paket || !veri || !cikti) { console.error('kullanım: donustur.mjs <paket> <data> <çıktı> [olculer.json]'); process.exit(2) }

// ---- Prototipten D ve tablolar
const html = fs.readFileSync(path.join(paket, 'index.html'), 'utf8')
function dizi(bas) {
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
const D = JSON.parse(dizi('const D='))
const nesne = (bas) => {
  const i = html.indexOf(bas); let j = html.indexOf('{', i), d = 0
  for (let k = j; k < html.length; k++) { if (html[k] === '{') d++; else if (html[k] === '}' && --d === 0) return html.slice(j, k + 1) }
}
const nick = JSON.parse(nesne('const nick='))
const ayarlar = Function('return ' + nesne('const settings='))()          // ground(j)
const alanlar = Function('return ' + nesne('const points={'.slice(0, -1)))()  // init9 points
const izler = Function('return ' + nesne('const tracks={'.slice(0, -1)))()    // init9 tracks
const isinlar = JSON.parse(dizi('const rays='))
const motifler = JSON.parse(dizi('const motifs=').replace(/'/g, '"'))
const susler = JSON.parse(dizi('const unit=').replace(/'/g, '"'))
const motifSay = JSON.parse(html.match(/let count=(\[[^\]]*\])\[j-2\]/)[1])
const motifTur = JSON.parse(html.match(/,k=(\[[^\]]*\])\[j-2\];return/)[1])
const susTur = JSON.parse(html.match(/let k=(\[[^\]]*\])\[n-2\]/)[1])
const siluet = JSON.parse(html.match(/\.join\(','\)\+'\)'/) && html.match(/'polygon\(evenodd,0 0,100% 0,100% 100%,0 100%,0 0,'\+(\[\[[^\]]*\](?:,\[[^\]]*\])*\])/)[1])
const filigranlar = {
  kemer: html.match(/const arch='([^']*)'/)[1],
  dalga: html.match(/const wave='([^']*)'/)[1],
  yaprak: html.match(/const leaf='([^']*)'/)[1],
  cerceve: html.match(/:'(M4 183V4H196V183M9 71V9H78M122 9H191V71)'/)[1],
}

// ---- Sitenin kataloğu
const oku = (f) => JSON.parse(fs.readFileSync(path.join(veri, f), 'utf8'))
const sanatcilar = new Map(oku('sanatcilar.json').map((s) => [s.id, s]))
const onbellek = oku('eserler_onbellek.json').sanatcilar
const trAdlar = oku('eser_adlari_tr.json').adlar
const yerel = oku('yerel_gorseller.json').gorseller
const oranlar = oku('gorsel_oranlari.json').oranlar
const kunye = oku('kunye.json').kunye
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
const norm = (x) => (x || '').toLowerCase().replace(/’/g, "'").replace(/ı/g, 'i').normalize('NFKD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, ' ').trim()
// Sitenin eser kuralları (js/eserler.js; Swift'te `EserKurallari.isle`): çıkarılan görseller, elle düzeltmeler, kopyalar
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
// js/gorsel.js gorselAnahtari
const gorselAnahtari = (g) => g?.k === 'commons' ? 'c:' + dosyaNormal(g.d).toLowerCase() : `${g?.k}:${g?.i || g?.u}`
function katalogEserleri(sid) {
  const l = (onbellek[sid]?.eserler || []).map((e) => {
    const g = e.gorseller || []
    // js/eserler.js onbellekEseri: kurs eserinin anahtarı her zaman ilk görselinki (Commons değilse met:/aic:… olur)
    const anahtar = e.kurs ? gorselAnahtari(g[0]) : e.qid ? 'q:' + e.qid : gorselAnahtari(g[0])
    return { anahtar, qid: e.qid, baslik: e.baslik || '', tr: trAdlar[e.qid || ''] || trAdlar[`${sid}|${e.baslik}`] || '', ham: g }
  })
  if (!onbellek[sid]) for (const k of sanatcilar.get(sid)?.kurs_eserleri || []) {
    if (!k.commons_dosya) continue
    const g = { k: 'commons', d: dosyaNormal(k.commons_dosya) }
    if (l.some((e) => e.anahtar === 'c:' + g.d.toLowerCase())) continue
    l.push({ anahtar: 'c:' + g.d.toLowerCase(), qid: null, baslik: k.baslik, tr: '', ham: [g] })
  }
  return kurallar(sid, l)
}

// Elle eşleşenler: prototipin Türkçe adı katalogdaki adla tutmuyor; görseller yan yana bakıldı, en-boy oranları aynı
const ELLE = {
  '4|4-0.webp': { gorsel: '81d42a6367d9c07c' },      // Masaccio, Kutsal Üçleme = The Holy Trinity (fresk)
  '4|4-1.webp': { gorsel: 'cc5ee0df4b390d18' },      // Domenico di Michelino = Q9201581
  '4|story0.webp': { gorsel: '2f17966fb9b738b4' },   // Uccello, San Romano (Londra paneli) = Q18564234
  '9|9-1.webp': { gorsel: '8295423c12b95915' },      // Carracci, Baküs ile Ariadne'nin Zaferi = Farnese tavanı Q3998957
  '16|16-2.webp': { gorsel: 'cba7efe328d094ed' },    // Kauffman, Cornelia
}
// Katalogda yok: görselleri yalnız pakette (Kaynaklar.txt). Depoya eklenmedi, Emre'ye soruldu (ISLER Z21).
// Katalogda olmayan eserler: nedeni ve görselin sitedeki yerel adı (paketteki görselin kendisi, aynı kırpım; 400'lük
// depoda, 1280 ve en büyük kopya R2'de: sanat-atlasi #321). Kataloğa eser olarak eklenmedi.
const DISARIDA = {
  '17|17-1.webp': ['Katalogda yok: William Blake, Günlerin Kadimi (The Ancient of Days)', '190596ff74f4e8a5'],
  '19|story3.webp': ['Sanatçı katalogda yok: Antoine-Jean Gros', 'b14d4c8c6bc70af6'],
  '21|story4.webp': ['Katalogda yok: Edgar Degas, Dans Sınıfı (Orsay, 1874); katalogdaki "Opera\'da Dans Dersi" başka resim', 'f57d0751a57a863a'],
}
const KOPYA_GORSELI = '672a8a7ac278e640'

function webpBoyu(dosya) {
  const b = fs.readFileSync(dosya); const tur = b.toString('ascii', 12, 16)
  if (tur === 'VP8 ') return [b.readUInt16LE(26) & 0x3fff, b.readUInt16LE(28) & 0x3fff]
  if (tur === 'VP8L') { const v = b.readUInt32LE(21); return [(v & 0x3fff) + 1, ((v >> 14) & 0x3fff) + 1] }
  if (tur === 'VP8X') return [b.readUIntLE(24, 3) + 1, b.readUIntLE(27, 3) + 1]
  throw new Error('webp? ' + dosya)
}
const yuvarla = (x, n = 3) => Math.round(x * 10 ** n) / 10 ** n

const eksikler = []
function eser(j, d, ad, sanatciAdi, dosya) {
  const k = d.people.indexOf(sanatciAdi)
  const sid = k >= 0 ? d.ids[k] : null
  const [w, h] = webpBoyu(path.join(paket, dosya))
  const e = { ad, sanatci: sid, sanatciAdi, oran: yuvarla(w / h) }
  const anahtar = `${j}|${dosya}`
  if (DISARIDA[anahtar]) { [e.katalogDisi, e.gorsel] = DISARIDA[anahtar]; return e }
  const l = sid ? katalogEserleri(sid) : []
  let m = null
  if (ELLE[anahtar]) m = l.find((x) => x.gorseller.includes(ELLE[anahtar].gorsel))
  else if (dosya.startsWith('akim-')) m = l.find((x) => x.gorseller.includes(dosya.slice(5, -5)))
  if (!m && !ELLE[anahtar]) {
    const n = norm(ad)
    m = l.find((x) => x.tr && norm(x.tr) === n) || l.find((x) => norm(x.baslik) === n) || l.find((x) => n && norm(x.baslik + ' ' + x.tr).includes(n))
  }
  if (!m) { eksikler.push(`${anahtar} ${ad} · ${sanatciAdi}`); e.katalogDisi = 'eşleşmedi'; return e }
  e.anahtar = m.anahtar
  const g = (ELLE[anahtar]?.gorsel) || (dosya.startsWith('akim-') ? dosya.slice(5, -5) : m.gorseller.find(Boolean))
  if (g) {
    e.gorsel = g
    const o = oranlar[g]
    if (o && Math.abs(o - e.oran) / e.oran > 0.03) e.farkliKirpim = true
  }
  return e
}

const olculer = olcuDosyasi ? JSON.parse(fs.readFileSync(olcuDosyasi, 'utf8')) : {}
const kaynak = (l) => (l || []).map(([ad, adres]) => ({ ad, adres }))
const nokta = (p) => ({ ad: p.name, x: p.xy[0], y: p.xy[1], not: p.note })

const donemler = []
D.forEach((d, j) => {
  if (!d) return
  const eserler = d.works.map(([ad, s, f]) => eser(j, d, ad, s, f))
  const st = d.story
  const hikayeEseri = eser(j, d, st.eser, st.sanatci, st.file)
  const det = d.detail
  const g = ayarlar[j]
  const lab = d.lab
  const L = { tur: lab.mode, ad: lab.name, basliklar: lab.labels, notlar: lab.notes }
  if (alanlar[j]) L.alanlar = alanlar[j].map(([x, y, w, h]) => ({ x, y, en: w, boy: h }))
  if (izler[j]) L.izler = izler[j]
  if (lab.mode === 'rays') { L.isinlar = isinlar.map(([x, y]) => ({ x, y })); L.kacis = { x: 49.21, y: 46.97 } }
  if (lab.mode === 'fold') L.kenar = j === 2 ? 23 : 26
  if (lab.mode === 'silhouette') L.siluet = siluet.map(([x, y]) => ({ x, y }))
  if (lab.mode === 'depth') L.derinlik = j === 17 ? [89, 55] : [80, 51]
  if (lab.mode === 'axis') L.cizgi = 'M51 89 L51 9'
  if (lab.mode === 'fall') L.cizgi = 'M88 6 Q72 28 62 40 T40 81'
  const o = olculer[j] || {}
  const x = {
    akim: d.title, sira: j, donem: d.era, baslik: d.sub, tarih: d.date,
    anlatim: d.body,
    uslupBasligi: d.heading,
    isaretler: d.signs.map(([eser, metin]) => ({ eser, metin })),
    cift: d.pair, secili: d.pick,
    komsular: d.near.map((z) => D[z].title),
    eserler,
    sanatcilar: d.people.map((ad, k) => ({ id: d.ids[k], ad, kisa: nick[ad] || ad, portre: !!(kunye[d.ids[k]]?.portre) })),
    renk: { murekkep: d.ink, zemin: d.bg, altin: d.gold, palet: d.colors, yikama: ['#' + g[0], '#' + g[1]] },
    yazi: d.font,
    sekil: {
      motif: { adet: motifSay[j - 2], tur: motifTur[j - 2] },
      sus: susTur[j - 2],
      gravur: { yol: g[2], adet: g[3], renk: '#' + (j === 22 ? g[0] : g[1]), kalinlik: j === 21 ? 3 : 1.2 },
      filigran: j === 2 ? 'kemer' : [7, 8, 15, 18, 24, 25].includes(j) ? 'yaprak' : [12, 17, 21, 22, 23, 26].includes(j) ? 'dalga' : 'cerceve',
      madalyon: [2, 18, 25].includes(j) ? 'rozet' : 'motif',
      maske: [2, 3, 15, 18, 25].includes(j) ? 'elips' : [4, 6, 13, 16, 19].includes(j) ? 'perde' : 'kose',
      toz: [2, 3, 25, 23, 24].includes(j) ? 'hale' : [12, 21, 22].includes(j) ? 'su' : [7, 15, 18].includes(j) ? 'yaprak' : 'toz',
      kapakOdagi: [7, 14, 25].includes(j) ? 22 : 46,
    },
    gorunus: o,
    kaynaklar: kaynak(d.sources),
    inceleme: {
      cizgi: d.svg, aciklama: d.why, gozlem: d.observation, ders: d.lesson,
      noktalar: d.points.map(nokta), icgoruler: d.insight,
      // Ek noktalı eserler ve Kaynaklar satırları (`[r.detail, ...Object.values(r.extra)]`)
      ekler: Object.fromEntries(Object.entries(d.extra).map(([k, v]) => [k, {
        noktalar: (v.points || []).map(nokta), baslik: v.ref?.baslik || '', lisans: v.license || '', kaynak: v.src || '',
        atif: v.credit || v.attribution || '',
      }])),
    },
    yakindan: {
      baslik: det.title, eser: { ...eserler[4] }, eserBasligi: det.ref?.baslik || '', noktalar: det.points.map(nokta),
      lisans: det.license, kaynak: det.src, atif: det.credit || det.attribution || '', dayanak: kaynak(det.dayanak),
    },
    hikaye: { baslik: st.baslik, eser: hikayeEseri, anlatim: st.anlatim, dayanak: kaynak(st.dayanak) },
    oneCikan: { odak: { x: d.focus7[0], y: d.focus7[1], ad: d.focus7[2] }, lab: L },
  }
  if (d.copy8) {
    const [w, h] = webpBoyu(path.join(paket, d.copy8))
    x.kopya = { ad: 'Son Akşam Yemeği · yaklaşık 1520', sanatciAdi: 'Giampietrino', oran: yuvarla(w / h),
      kaynak: d.sources.find(([t]) => t.startsWith('Giampietrino'))?.[1] || '',
      gorsel: KOPYA_GORSELI, katalogDisi: 'Katalogda yok: Giampietrino kopyası (Royal Academy)' }
  }
  donemler.push(x)
})

const sonuc = {
  surum: 1,
  kaynak: 'AtlasDonemler (Claude-24-08-09) index.html const D; katalog: sanat-atlasi data/ ' + (process.env.SA_COMMIT || ''),
  sekiller: { motifler, susler, filigranlar },
  donemler,
}
fs.writeFileSync(cikti, JSON.stringify(sonuc, null, 1) + '\n')
console.error(`${donemler.length} dönem, eşleşmeyen: ${eksikler.length}`)
for (const e of eksikler) console.error('  ' + e)
