// Z21: AtlasDonemler prototipinin 24 dönem sayfasını 390 × 844'te açıp dönemden döneme değişen görünüş ölçülerini
// (kapak yüksekliği, başlık boyu ve hizası, dönemin hikâyesi başlığı, çerçeve, sanatçı kemerleri, imza) çıkarır.
//   NODE_PATH=<playwright> node Testler/donemler/olc.mjs <AtlasDonemler/index.html> > olculer.json
// Çıktı donustur.mjs'nin dördüncü girdisidir.
import { createRequire } from 'node:module'

const { chromium } = createRequire(import.meta.url)('playwright')

const html = process.argv[2]
const b = await chromium.launch(process.env.CHROMIUM ? { executablePath: process.env.CHROMIUM } : {})
const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1, reducedMotion: 'reduce' })
await p.goto('file://' + html)
await p.waitForTimeout(400)
const ids = [2, ...Array.from({ length: 23 }, (_, i) => i + 4)]
const out = {}
for (const j of ids) {
  await p.evaluate((j) => { page(j); document.querySelectorAll('.reveal').forEach((e) => e.classList.remove('reveal')) }, j)
  await p.waitForTimeout(120)
  out[j] = await p.evaluate(() => {
    const st = (s) => { const e = document.querySelector(s); return e ? getComputedStyle(e) : null }
    const kutu = (s) => { const e = document.querySelector(s); if (!e) return null; const r = e.getBoundingClientRect(); return [r.width, r.height] }
    const px = (v) => Math.round(parseFloat(v) * 100) / 100
    const aile = (v) => v.split(',')[0].trim().replace(/"/g, '')
    const bicim = (r) => {
      if (!r || r === '0px') return 'kose'
      if (r === '50%') return 'elips'
      let m = r.match(/^50% 50% 0px 0px \/ (\d+)% \1% 0px 0px$/); if (m) return 'kemer:' + m[1]
      m = r.match(/^(\d+)px \1px (\d+)px \2px$/); if (m) return 'kubbe:' + m[1] + ':' + m[2]
      if (r.startsWith('55% 45% 64% 36%')) return 'leke'
      return r
    }
    // rgb(), rgba() ve color-mix'in verdiği color(srgb r g b / a) → #rrggbb, saydamsa #rrggbbaa
    const hex = (v) => {
      let n, a = 1
      const c = v.match(/^color\(srgb ([\d.]+) ([\d.]+) ([\d.]+)(?: \/ ([\d.]+))?\)/)
      if (c) { n = c.slice(1, 4).map((x) => Math.round(+x * 255)); if (c[4] !== undefined) a = +c[4] }
      else { const m = v.match(/[\d.]+/g) || []; n = m.slice(0, 3).map(Number); if (m[3] !== undefined) a = +m[3] }
      const h = (x) => Math.round(x).toString(16).padStart(2, '0')
      return '#' + n.map(h).join('') + (a < 1 ? h(a * 255) : '')
    }
    const kenar = (c) => {
      const w = parseFloat(c.borderTopWidth); if (!w || c.borderTopStyle === 'none') return null
      return { tur: c.borderTopStyle === 'double' ? 'cift' : 'duz', kalinlik: w, renk: hex(c.borderTopColor) }
    }
    const h1 = st('h1'), hd = st('header>div'), ch = st('.chron h2'), cr = st('.chron'), wf = st('.wings .face')
    const sg = st('.wings .signed'), cf = st('.cast .face'), lh = st('.lens h2'), ex = st('.exhibit7 h2')
    const o = {
      kapak: px(kutu('header')[1]),
      baslik: { boy: px(h1.fontSize), hiza: hd.textAlign === 'center' ? 'orta' : 'sol', buyuk: h1.textTransform === 'uppercase',
        dikey: h1.writingMode.startsWith('vertical'),
        alt: px(hd.bottom), sol: px(hd.left) },
      hikayeBasligi: { yazi: aile(ch.fontFamily), boy: px(ch.fontSize), hiza: ch.textAlign === 'center' ? 'orta' : 'sol',
        buyuk: ch.textTransform === 'uppercase', agirlik: +ch.fontWeight, aralik: px(ch.letterSpacing) || 0 },
      kemer: { bicim: bicim(wf.borderRadius), en: px(kutu('.wings .face')[0]), boy: px(kutu('.wings .face')[1]), kenar: kenar(wf) },
      imza: { yazi: aile(sg.fontFamily), boy: px(sg.fontSize) },
    }
    if (o.baslik.dikey) o.baslik.kartus = { zemin: hex(hd.backgroundColor), yazi: hex(hd.color), kenar: kenar(hd) }
    const c = kenar(cr); if (c) o.cerceve = { ...c, ic: [px(cr.paddingTop), px(cr.paddingLeft)] }
    if (cf) o.yuz = { bicim: bicim(cf.borderRadius), boy: px(kutu('.cast .face')[0]), kenar: kenar(cf) }
    if (aile(lh.fontFamily) !== 'e' || lh.textTransform === 'uppercase') o.uslupBasligi = { yazi: aile(lh.fontFamily), boy: px(lh.fontSize), buyuk: lh.textTransform === 'uppercase' }
    if (ex && ex.textTransform === 'uppercase') o.oneCikanBuyuk = true
    // Sanatçılar başlığı (`.salon h2`) ve ilk üç kemerin yüksekliği, kayması, eğimi (`.a21 .wings a:nth-child(2)` vb.)
    const sh = st('.salon h2'), ink = getComputedStyle(document.querySelector('main')).color
    o.duvarBasligi = { yazi: aile(sh.fontFamily), boy: px(sh.fontSize), agirlik: +sh.fontWeight, buyuk: sh.textTransform === 'uppercase',
      aralik: px(sh.letterSpacing) || 0, ...(sh.color !== ink ? { renk: hex(sh.color) } : {}) }
    o.kemerler = [...document.querySelectorAll('.wings a')].map((a) => {
      const c = getComputedStyle(a), m = (c.transform.match(/matrix\(([^)]+)\)/) || [])[1]?.split(',').map(Number)
      const egim = m ? Math.round(Math.atan(m[2]) * 180 / Math.PI * 10) / 10 : 0
      return { boy: px(a.getBoundingClientRect().height), kayma: px(c.translate === 'none' ? 0 : c.translate.split(' ')[1] || 0), egim, oran: +c.flexGrow }
    })
    o.kemerAraligi = px(st('.wings').columnGap) || 0
    const wo = st('.wings .face'); if (parseFloat(wo.outlineWidth) && wo.outlineStyle !== 'none') o.kemerCizgisi = { tur: wo.outlineStyle === 'double' ? 'cift' : 'duz', kalinlik: px(wo.outlineWidth), renk: hex(wo.outlineColor) }
    // Palet şeridi (`.pal`)
    const pl = st('.pal'), ps = st('.pal span')
    o.palet = { boy: px(pl.height), ara: px(pl.columnGap) || 0, yuvarlak: ps.borderRadius !== '0px', egim: pl.transform !== 'none' }
    // İki eserde üslup kutusu (`.lens`)
    const ln = st('.lens')
    o.uslupKutusu = { kenar: kenar(ln), yuvarlak: px(ln.borderTopLeftRadius) || 0, ic: [px(ln.paddingTop), px(ln.paddingLeft)] }
    // Kapak: başlığın sol çizgisi ve dönüşü, kapak resminin yatay odağı, kesim ve alt çizgi
    const sol = parseFloat(hd.borderLeftWidth)
    if (sol && hd.borderLeftStyle !== 'none' && !o.baslik.dikey) o.baslik.cizgi = { tur: hd.borderLeftStyle === 'double' ? 'cift' : 'duz', kalinlik: sol, renk: hex(hd.borderLeftColor), ic: px(hd.paddingLeft) }
    const hm = (hd.transform.match(/matrix\(([^)]+)\)/) || [])[1]?.split(',').map(Number)
    if (hm) o.baslik.aci = Math.round(Math.atan2(hm[1], hm[0]) * 180 / Math.PI * 10) / 10
    const he = st('header')
    if (he.clipPath !== 'none') o.kapakKesimi = (he.clipPath.match(/[\d.]+%/g) || []).map((x) => parseFloat(x))
    if (parseFloat(he.borderLeftWidth)) o.kapakSolu = { kalinlik: px(he.borderLeftWidth), renk: hex(he.borderLeftColor) }
    if (parseFloat(he.borderBottomWidth)) o.kapakAlti = { tur: he.borderBottomStyle === 'double' ? 'cift' : 'duz', kalinlik: px(he.borderBottomWidth), renk: hex(he.borderBottomColor) }
    return o
  })
}
console.log(JSON.stringify(out, null, 1))
await b.close()
