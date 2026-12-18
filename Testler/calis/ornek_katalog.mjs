// Z22c: CalisPaketiTests için küçük katalog örneği. sanat-atlasi data/'sından yalnız Çalış paketinin (Gör, Öğren, Atölye)
// eserlerinin sanatçıları ve eserleri (kopya eşleri dahil) alınır; dosya biçimleri aynı kalır.
// Testler/donemler/ornek_katalog.mjs'in aynısı; yalnız eserler calis_paketi.json'dan toplanır.
// Kullanım: node Testler/calis/ornek_katalog.mjs <sanat-atlasi/data> <calis_paketi.json> <çıktı klasörü>
import fs from 'node:fs'
import path from 'node:path'

const [veri, paketDosyasi, cikti] = process.argv.slice(2)
fs.mkdirSync(cikti, { recursive: true })
const oku = (f) => JSON.parse(fs.readFileSync(path.join(veri, f), 'utf8'))
const yaz = (f, x) => fs.writeFileSync(path.join(cikti, f), JSON.stringify(x) + '\n')
const paket = JSON.parse(fs.readFileSync(paketDosyasi, 'utf8'))

const idler = new Set()
const anahtarlar = new Set(), gorseller = new Set()
for (const d of paket.donemler) {
  if (d.ogrenSanatcisi?.sid) idler.add(d.ogrenSanatcisi.sid)
  const eserler = [...d.gor.map((g) => g.eser), ...d.ogren.flatMap((l) => l.eserler.map((e) => e.eser)), d.atolye.eser]
  for (const e of eserler) {
    if (e.sanatci) idler.add(e.sanatci)
    if (e.anahtar) anahtarlar.add(e.anahtar)
    if (e.gorsel) gorseller.add(e.gorsel)
  }
}
const kopya = oku('kopya_eserler.json')
for (const sid of Object.keys(kopya.sanatcilar)) {
  if (!idler.has(sid)) { delete kopya.sanatcilar[sid]; continue }
  for (const c of kopya.sanatcilar[sid]) if (anahtarlar.has(c.kalan) || anahtarlar.has(c.sil)) { anahtarlar.add(c.kalan); anahtarlar.add(c.sil) }
}

const dosyaNormal = (a) => {
  let s = (a || '').trim()
  if (/%[0-9A-Fa-f]{2}/.test(s)) try { s = decodeURIComponent(s) } catch {}
  if (s.toLowerCase().startsWith('file:')) s = s.slice(5)
  s = s.replace(/ /g, '_'); return s ? s[0].toUpperCase() + s.slice(1) : s
}
const yerel = oku('yerel_gorseller.json')
const gAnahtar = (g) => [`${g.k}:${g.d ? dosyaNormal(g.d) : (g.i || g.u || '')}`, `${g.k}:${g.d || g.i || g.u || ''}`]
const tutulanGorsel = new Set()

const onbellek = oku('eserler_onbellek.json')
const yeniSanatcilar = {}
const qidler = new Set(), basliklar = new Set()
for (const [sid, v] of Object.entries(onbellek.sanatcilar)) {
  if (!idler.has(sid)) continue
  const eserler = v.eserler.filter((e) => {
    const g = e.gorseller || []
    const a = e.kurs ? 'c:' + dosyaNormal(g[0]?.d).toLowerCase() : e.qid ? 'q:' + e.qid : g[0]?.k === 'commons' ? 'c:' + dosyaNormal(g[0].d).toLowerCase() : `${g[0]?.k}:${g[0]?.i || g[0]?.u}`
    return anahtarlar.has(a) || g.some((x) => gAnahtar(x).some((k) => gorseller.has(yerel.gorseller[k])))
  })
  for (const e of eserler) {
    for (const g of e.gorseller || []) gAnahtar(g).forEach((k) => yerel.gorseller[k] && tutulanGorsel.add(k))
    if (e.qid) qidler.add(e.qid)
    basliklar.add(`${sid}|${e.baslik}`)
  }
  yeniSanatcilar[sid] = { ...v, eserler }
}
yaz('eserler_onbellek.json', { ...onbellek, sanatcilar: yeniSanatcilar })

const sanatcilar = oku('sanatcilar.json').filter((s) => idler.has(s.id))
for (const s of sanatcilar) for (const k of s.kurs_eserleri || []) if (k.commons_dosya) gAnahtar({ k: 'commons', d: k.commons_dosya }).forEach((x) => yerel.gorseller[x] && tutulanGorsel.add(x))
yaz('sanatcilar.json', sanatcilar)
yaz('yerel_gorseller.json', { ...yerel, gorseller: Object.fromEntries(Object.entries(yerel.gorseller).filter(([k]) => tutulanGorsel.has(k))),
  buyuk: (yerel.buyuk || []).filter((k) => tutulanGorsel.has(k)) })

const oranlar = oku('gorsel_oranlari.json')
// Katalog dışı eserlerin görselleri (yerel adla) de: oranları kılavuz denetimi için
const adlar = new Set([...[...tutulanGorsel].map((k) => yerel.gorseller[k]), ...gorseller])
const oranAnahtarlari = Object.keys(oranlar.oranlar || {})
yaz('gorsel_oranlari.json', { ...oranlar, oranlar: Object.fromEntries(oranAnahtarlari.filter((k) => adlar.has(k)).map((k) => [k, oranlar.oranlar[k]])),
  ...(oranlar.dikeyler ? { dikeyler: oranlar.dikeyler.filter((k) => adlar.has(k)) } : {}) })

const tr = oku('eser_adlari_tr.json')
yaz('eser_adlari_tr.json', { ...tr, adlar: Object.fromEntries(Object.entries(tr.adlar).filter(([k]) => qidler.has(k) || basliklar.has(k))) })
yaz('kopya_eserler.json', kopya)
for (const f of ['akimlar.json', 'konular.json', 'eser_turleri.json', 'cikarilan_gorseller.json', 'eser_duzeltmeleri.json', 'kisa_adlar.json'])
  fs.copyFileSync(path.join(veri, f), path.join(cikti, f))
