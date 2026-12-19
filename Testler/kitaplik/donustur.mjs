// Z22a · Doré kitaplığı: Atlas-Claude-Dore paketinin 01-Dore/katalog.json'u (tasarımın kitapları, sırası ve
// metinleri) + sanat-atlasi `scripts/dore/eslesme.json` (@8c2c40d, sanat-atlasi #322: her gravürün doğrulanmış
// görseli ve durumu) → `Paketler/NoraCekirdek/Sources/NoraCekirdek/Galeri/Kitaplik/kitapliklar.json`.
//
// Kurallar (paketin 00-OKU.md'si):
// - Kimlik görselin kendisidir (`Gorsel.anahtar`: "c:<commons dosyası>", "yerel:<16 hex>", "nga:<IIIF>"),
//   örnek sıra numarası değil. Katalog bir gün Doré'nin eserlerini getirirse uygulama aynı görselle eşleştirir.
// - Yalnız doğrulanmış görseller girer: durum `tamam`, `dusuk` (kimliği doğru, çözünürlüğü düşük) ve `degisti`
//   (sitenin seçtiği başka gravür, başlığı ve yeri onunla). `kontrol` (kimliği şüpheli) ve `yok` girmez; hepsi
//   EKSIKLER.md'de. Müze ve yıl yalnız tasarımda yazılıysa; yeni müze ya da yıl eklenmez.
// - Konu kimlikleri sitenin data/ikonografi.json'unda olmalı; hedefi girmeyen konu bağı düşer (raporda).
//
// Çalıştırma (depo kökünde):
//   node Testler/kitaplik/donustur.mjs <paket>/01-Dore/katalog.json <sanat-atlasi>/scripts/dore/eslesme.json <sanat-atlasi>/data
import fs from 'node:fs'
import path from 'node:path'

const [katalogYolu, eslesmeYolu, veriYolu] = process.argv.slice(2)
if (!veriYolu) { console.error('kullanım: donustur.mjs katalog.json eslesme.json <site>/data'); process.exit(1) }
const oku = (p) => JSON.parse(fs.readFileSync(p, 'utf8'))
const katalog = oku(katalogYolu)
const eslesme = oku(eslesmeYolu)
const veri = (ad) => oku(path.join(veriYolu, ad))
// Tam setler (sanat-atlasi scripts/dore/tam_setler.json, eslesme.json'un yanında): bir kitabın bütün gravürleri metindeki
// sırayla (Dante). Tasarımın gravürleri görsel anahtarıyla eşleşip kendi başlık ve yerini korur; ötekiler sona değil yerine girer.
const tamYolu = path.join(path.dirname(eslesmeYolu), 'tam_setler.json')
const tamSetler = fs.existsSync(tamYolu) ? oku(tamYolu).kitaplar : {}

// SiteYazisi.dosyaNormal
function dosyaNormal(ad) {
  let s = (ad || '').trim()
  if (/%[0-9A-Fa-f]{2}/.test(s)) { try { s = decodeURIComponent(s) } catch {} }
  if (s.toLowerCase().startsWith('file:')) s = s.slice(5)
  s = s.replaceAll(' ', '_')
  return s ? s[0].toUpperCase() + s.slice(1) : s
}
// Gorsel.anahtar (Modeller.swift)
function anahtar(g) {
  if (g.k === 'commons') return 'c:' + dosyaNormal(g.d).toLowerCase()
  return g.k + ':' + (g.i || g.u || 'undefined')
}
const slug = (s) => s.toLocaleLowerCase('tr').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replaceAll('ı', 'i')
  .replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')
const yilSayisi = (t) => { const m = /(\d{4})/.exec(t || ''); return m ? +m[1] : null }

const KABUL = new Set(['tamam', 'dusuk', 'degisti'])
const eksikler = []

// Görsel: uygulamanın `Gorsel`i. Internet Archive taramaları sitede yalnız yerel adla durur (gorseller/k, R2 b/ d/)
function gorsel(m) {
  const g = m.gorsel
  if (g.k === 'ia') return { k: 'yerel', i: g.ad, l: g.l || 'Kamu malı', s: g.s }
  if (g.k === 'commons') return { k: 'commons', d: g.d }
  if (g.k === 'nga') return { k: 'nga', i: g.i }
  if (g.k === 'gutenberg') return { k: 'gutenberg', u: g.u, l: 'Kamu malı', s: m.tasarim_kaynagi }
  throw new Error('bilinmeyen görsel türü ' + g.k)
}

// "Şövalyenin dönüşü" → sitenin seçtiği I.1 gravürü: notundaki "Başlık: …" ve "I.n"
function degisen(m, kayit) {
  const b = /Başlık:\s*([^.;]+)$/.exec(m.not || '')
  const y = /yerine I\.(\d+)/.exec(m.not || '')
  if (b) kayit.b = b[1].trim()
  if (y) kayit.y = 'I. kısım · ' + y[1] + '. bölüm'
}

const [gA, eA] = [katalog.alanlar, katalog.eser]
const alan = (dizi, ad, liste) => dizi[liste.indexOf(ad)]
const gruplar = katalog.gruplar
const kitaplar = []
const tablolar = []
// tasarımdaki (grup, sıra) → girdiyse anahtar
const konumAnahtari = new Map()

for (let gi = 0; gi < gruplar.length; gi++) {
  const g = gruplar[gi]
  const ad = alan(g, 'ad', gA)
  const eserler = alan(g, 'eserler', gA)
  const kitapMi = gi < eslesme.kitaplar.length
  const tabloMu = !kitapMi && ad === 'Tablolar ve çizimler'
  if (!kitapMi && !tabloMu) continue // Newgate avlusu: karşılaştırma, aşağıda
  const kaynak = kitapMi ? eslesme.kitaplar[gi].eserler : eslesme.tablolar
  if (kitapMi && eslesme.kitaplar[gi].ad !== ad) throw new Error('kitap sırası tutmuyor: ' + ad)
  const liste = []
  eserler.forEach((x, j) => {
    const baslik = alan(x, 'başlık', eA)
    const m = kaynak[j]
    if (!m || m.baslik !== baslik) throw new Error('eser sırası tutmuyor: ' + ad + ' ' + baslik)
    if (!KABUL.has(m.durum) || !m.gorsel) {
      eksikler.push({ grup: ad, sira: j + 1, baslik, durum: m.durum, not: m.not || '', gorsel: m.gorsel ? (m.gorsel.d || m.gorsel.u || m.gorsel.i) : '' })
      return
    }
    const gr = gorsel(m)
    const kayit = { a: anahtar(gr), b: baslik }
    // Kitap içi yer sitenin eşleşmesinden (tasarımdaki yanlışı düzeltir: Şövalyenin dönüşü I.7 değil I.5), yoksa tasarımdan
    const yer = (kitapMi && m.yer) || alan(x, 'konum veya yıl', eA)
    if (yer) kayit.y = yer
    const muze = alan(x, 'müze', eA)
    if (muze && (m.muze === undefined || m.muze === muze)) kayit.m = muze
    if (m.durum === 'degisti') degisen(m, kayit)
    kayit.g = gr
    if (m.durum === 'dusuk') eksikler.push({ grup: ad, sira: j + 1, baslik, durum: 'dusuk (girdi)', not: m.not || '', gorsel: gr.d || gr.u || gr.i })
    if (m.durum === 'degisti') eksikler.push({ grup: ad, sira: j + 1, baslik, durum: 'degisti (girdi: ' + kayit.b + ', ' + kayit.y + ')', not: m.not || '', gorsel: gr.d })
    konumAnahtari.set(gi + ':' + j, kayit.a)
    liste.push(kayit)
  })
  if (tabloMu) { tablolar.push(...liste); continue }
  const tam = kitapMi && tamSetler[ad]
  if (tam) {
    const tasarim = new Map(liste.map((k) => [k.a, k]))
    const yeni = tam.map((t) => {
      const gr = gorsel(t)
      const a = anahtar(gr)
      const d = tasarim.get(a)
      if (d) { tasarim.delete(a); return d }
      const kayit = { a, b: t.baslik }
      if (t.yer) kayit.y = t.yer
      kayit.g = gr
      return kayit
    })
    if (tasarim.size) throw new Error('tam sette tasarımın gravürü yok: ' + ad + ' ' + [...tasarim.keys()].join(', '))
    liste.splice(0, liste.length, ...yeni)
  }
  if (!liste.length) { eksikler.push({ grup: ad, sira: 0, baslik: '(kitabın hiçbir gravürü doğrulanmadı: kitap gösterilmez)', durum: '', not: '', gorsel: '' }); continue }
  kitaplar.push({ id: slug(ad), ad, yazar: alan(g, 'yazar', gA), yil: +alan(g, 'yıl', gA), renk: alan(g, 'renk', gA), tanitim: alan(g, 'tanıtım', gA), eserler: liste, sira: gi })
}
// Yayın yılına göre; aynı yıl katalog sırasıyla (Array.sort kararlı)
kitaplar.sort((a, b) => a.yil - b.yil || a.sira - b.sira)
kitaplar.forEach((k) => delete k.sira)

// Konular: sitenin konu kimlikleri
const konuKimlikleri = new Set((veri('ikonografi.json').konular || []).map((k) => k.id))
const [kA] = [katalog.konuAlanlari]
const konular = []
for (const k of katalog.konular) {
  const id = alan(k, 'konu kimliği', kA), gi = +alan(k, 'grup', kA), j = +alan(k, 'sıra', kA)
  const baslik = alan(gruplar[gi], 'eserler', gA)[j][0]
  if (!konuKimlikleri.has(id)) { eksikler.push({ grup: 'Konular', sira: 0, baslik: id + ' → ' + baslik, durum: 'konu sitede yok', not: '', gorsel: '' }); continue }
  const a = konumAnahtari.get(gi + ':' + j)
  if (!a) { eksikler.push({ grup: 'Konular', sira: 0, baslik: id + ' → ' + baslik, durum: 'hedef eser girmedi', not: '', gorsel: '' }); continue }
  konular.push({ k: id, ad: alan(k, 'ad', kA), a })
}

// Prototipteki üç bağ (Dore-Kaynak.txt `related`): Fırtınadaki âşıklar → tablo; Cehennem'in sonu → Araf ve Cennet;
// Londra → Van Gogh karşılaştırması
const bul = (grup, baslik) => {
  const gi = gruplar.findIndex((g) => alan(g, 'ad', gA) === grup)
  const j = alan(gruplar[gi], 'eserler', gA).findIndex((x) => x[0] === baslik)
  return konumAnahtari.get(gi + ':' + j)
}
const ilgili = []
const firtina = bul('Cehennem', 'Fırtınadaki âşıklar'), tablo = bul('Tablolar ve çizimler', 'Paolo ile Francesca')
if (firtina && tablo) ilgili.push({ a: firtina, h: tablo, yazi: 'Doré’nin Paolo ile Francesca tablosu' })
const gecisler = []
if (kitaplar.some((k) => k.id === 'cehennem') && kitaplar.some((k) => k.id === 'araf-ve-cennet'))
  gecisler.push({ kitap: 'cehennem', hedef: 'araf-ve-cennet', yazi: 'Araf ve Cennet’e geç' })

// Newgate avlusu: Doré'nin gravürü (tasarımın Commons dosyası) + Van Gogh'un kataloğundaki eseri
const vg = veri('eserler_onbellek.json').sanatcilar['vincent-van-gogh']?.eserler || []
const vgEser = vg.find((e) => e.qid === 'Q1132723')
const newgate = gruplar.find((g) => alan(g, 'ad', gA) === 'Newgate avlusu')
let karsilastirma = null
if (vgEser && newgate && kitaplar.some((k) => k.id === 'londra-bir-hac')) {
  const [ng] = alan(newgate, 'eserler', gA)
  // Sitenin doğruladığı görsel (eslesme.karsilastirma, BnF taraması) varsa o; yoksa tasarımın Commons dosyası
  const sk = (eslesme.karsilastirma || []).find((x) => x.baslik === ng[0])
  const dogrulandi = !!(sk && KABUL.has(sk.durum) && sk.gorsel)
  const dosya = dogrulandi ? sk.gorsel.d : decodeURIComponent(ng[3].split('/File:')[1])
  const g = { k: 'commons', d: dogrulandi ? dosya : dosya.replaceAll('_', ' ') }
  karsilastirma = {
    kitap: 'londra-bir-hac',
    yazi: 'Van Gogh’un yorumuyla karşılaştır',
    baslik: 'Van Gogh’un hikâyesinden',
    metin: 'Van Gogh, Saint-Rémy’deyken Doré’nin Newgate avlusunu renkle yeniden kurdu. Çemberin önünde, yüzünü bize dönen mahkûmu iki eserde de bulabilirsin.',
    dore: { a: anahtar(g), b: ng[0], y: '1872', g },
    karsi: { sid: 'vincent-van-gogh', a: 'q:' + vgEser.qid },
    hikaye: { sid: 'vincent-van-gogh', q: vgEser.qid },
  }
  if (!dogrulandi) eksikler.push({ grup: 'Newgate avlusu', sira: 1, baslik: ng[0], durum: 'girdi, görsel tasarımın Commons dosyası', not: 'sitenin eşleşmesinde (karsilastirma) durumu yok: dosya adı doğrulanmadı', gorsel: dosya })
} else {
  eksikler.push({ grup: 'Newgate avlusu', sira: 0, baslik: 'karşılaştırma', durum: 'girmedi', not: vgEser ? 'Londra kitabı yok' : 'Van Gogh’un Q1132723 eseri katalogda yok', gorsel: '' })
}

const sonuc = {
  surum: 1,
  kaynak: 'Atlas-Claude-Dore 01-Dore/katalog.json + sanat-atlasi scripts/dore/eslesme.json ve tam_setler.json (Dante tam seti)',
  kitapliklar: { 'gustave-dore': { kitaplar, tablolar, konular, ilgili, gecisler, karsilastirma } },
}
const cikti = 'Paketler/NoraCekirdek/Sources/NoraCekirdek/Galeri/Kitaplik/kitapliklar.json'
fs.writeFileSync(cikti, JSON.stringify(sonuc, null, 1) + '\n')

const satir = (e) => `| ${e.grup} | ${e.sira || ''} | ${e.baslik} | ${e.durum} | ${e.not.replaceAll('|', '/')} | ${e.gorsel ? '`' + e.gorsel + '`' : ''} |`
const gravur = kitaplar.reduce((n, k) => n + k.eserler.length, 0)
fs.writeFileSync('Testler/kitaplik/EKSIKLER.md', [
  '# Doré kitaplığı: eksik ve değişen eşleşmeler',
  '',
  `Üreten: \`Testler/kitaplik/donustur.mjs\`. Tasarım: 10 kitap · 47 gravür, 19 tablo ve çizim, 13 konu bağı.`,
  `Uygulamaya giren: ${kitaplar.length} kitap · ${gravur} gravür, ${tablolar.length} tablo ve çizim, ${konular.length} konu bağı` +
    `${karsilastirma ? ', Newgate karşılaştırması' : ''}.`,
  '',
  'Girmeyenler `kontrol` (kimliği şüpheli) ya da `yok` (görsel bulunamadı); `dusuk` girdi ama çözünürlüğü düşük.',
  'Site (sanat-atlasi #322) bir eşleşmeyi düzeltirse `eslesme.json` dosyasını yenileyip betiği yeniden çalıştır.',
  '',
  '| Grup | Sıra | Eser | Durum | Not | Görsel |',
  '|---|---|---|---|---|---|',
  ...eksikler.map(satir),
  '',
].join('\n'))
console.log(`${kitaplar.length} kitap, ${gravur} gravür, ${tablolar.length} tablo, ${konular.length} konu bağı, ${eksikler.length} rapor satırı`)
