// Çalış ana sayfası: dönemlerin süs desenleri (Atlas-Calis-Claude paketi, Calis.html `period()` › `#rays`).
// Prototipin kendi `period()` işlevini sahte bir DOM'da 24 dönem için çalıştırır, çıkan SVG'yi düzleştirir (g dönüşümleri
// uygulanır; yay, Q/T/S, H/V, daire → M/L/C/Z mutlak komutlar) ve uygulamanın okuyacağı JSON'u yazar.
//   node Testler/calis/susler.mjs <Atlas-Calis-Claude>/Calis-Kaynak.txt
// Çıktı: Paketler/NoraCekirdek/Sources/NoraCekirdek/Calis/Paket/calis_susler.json
//   donemler[k] = { kenar, dolgu, oyma: [d], oymaDolgu: [{d, saydam}], cerceve, isik }  (viewBox 390 × 530, üstü −26 pt)
import fs from 'node:fs'

const kaynak = fs.readFileSync(process.argv[2], 'utf8')
const bas = kaynak.indexOf('function period(d,k){')
const son = kaynak.indexOf('\nfunction show(', bas)
if (bas < 0 || son < 0) throw new Error('period() bulunamadı')
const designsSatiri = /const designs=(\[.*?\])\n/s.exec(kaynak)
if (!designsSatiri) throw new Error('designs bulunamadı')
const designs = JSON.parse(designsSatiri[1])

// Sahte DOM: period() yalnız birkaç öğeye dokunur; #rays'in innerHTML'ini yakalarız
let rays = ''
const ogeler = {}
const ogeYap = () => new Proxy({ style: { setProperty() {} }, dataset: {}, querySelectorAll: () => [], textContent: '' }, {
  get(t, k) { return k in t ? t[k] : (k === 'innerHTML' ? '' : undefined) },
  set(t, k, v) { t[k] = v; return true },
})
const q = (s) => {
  if (s === '#rays') return { set innerHTML(v) { rays = v } }
  if (s === '.units') return { querySelectorAll: () => [ogeYap(), ogeYap(), ogeYap()] }
  return (ogeler[s] ??= ogeYap())
}
const times = (n, f) => Array.from({ length: n }, (_, i) => f(i)).join('')
const routeSummary = () => ''
// eslint-disable-next-line no-new-func
const period = new Function('q', 'times', 'designs', 'routeSummary', kaynak.slice(bas, son) + '\nreturn period')(q, times, designs, routeSummary)

// MARK: SVG düzleştirme
const carp = (a, b) => [a[0] * b[0] + a[2] * b[1], a[1] * b[0] + a[3] * b[1], a[0] * b[2] + a[2] * b[3], a[1] * b[2] + a[3] * b[3],
  a[0] * b[4] + a[2] * b[5] + a[4], a[1] * b[4] + a[3] * b[5] + a[5]]
const BIRIM = [1, 0, 0, 1, 0, 0]
function donusum(s) {
  let m = BIRIM
  for (const [, ad, arg] of s.matchAll(/(\w+)\(([^)]*)\)/g)) {
    const n = arg.trim().split(/[\s,]+/).map(Number)
    if (ad === 'translate') m = carp(m, [1, 0, 0, 1, n[0], n[1] || 0])
    else if (ad === 'scale') m = carp(m, [n[0], 0, 0, n.length > 1 ? n[1] : n[0], 0, 0])
    else if (ad === 'rotate') {
      const r = n[0] * Math.PI / 180, c = Math.cos(r), si = Math.sin(r)
      const rot = [c, si, -si, c, 0, 0]
      m = n.length > 2 ? carp(carp(carp(m, [1, 0, 0, 1, n[1], n[2]]), rot), [1, 0, 0, 1, -n[1], -n[2]]) : carp(m, rot)
    } else throw new Error('dönüşüm: ' + ad)
  }
  return m
}
const uygula = (m, [x, y]) => [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]]

// d → mutlak [['M',x,y],['L',x,y],['C',x1,y1,x2,y2,x,y],['Z']]
function mutlak(d) {
  const s = d.match(/[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?/g) || []
  const out = []
  let i = 0, k = '', cx = 0, cy = 0, sx = 0, sy = 0, kq = null, kc = null
  const say = () => Number(s[i++])
  const bayrak = () => Number(s[i++])
  while (i < s.length) {
    if (/[a-zA-Z]/.test(s[i])) k = s[i++]
    const rel = k === k.toLowerCase(), K = k.toUpperCase()
    const ox = rel ? cx : 0, oy = rel ? cy : 0
    if (K === 'Z') { out.push(['Z']); cx = sx; cy = sy; kq = kc = null; continue }
    if (K === 'M') { cx = say() + ox; cy = say() + oy; sx = cx; sy = cy; out.push(['M', cx, cy]); k = rel ? 'l' : 'L'; kq = kc = null; continue }
    if (K === 'L') { cx = say() + ox; cy = say() + oy; out.push(['L', cx, cy]); kq = kc = null; continue }
    if (K === 'H') { cx = say() + ox; out.push(['L', cx, cy]); kq = kc = null; continue }
    if (K === 'V') { cy = say() + oy; out.push(['L', cx, cy]); kq = kc = null; continue }
    if (K === 'C') {
      const a = [say() + ox, say() + oy, say() + ox, say() + oy, say() + ox, say() + oy]
      out.push(['C', ...a]); kc = [a[2], a[3]]; kq = null; cx = a[4]; cy = a[5]; continue
    }
    if (K === 'S') {
      const c1 = kc ? [2 * cx - kc[0], 2 * cy - kc[1]] : [cx, cy]
      const a = [say() + ox, say() + oy, say() + ox, say() + oy]
      out.push(['C', ...c1, ...a]); kc = [a[0], a[1]]; kq = null; cx = a[2]; cy = a[3]; continue
    }
    if (K === 'Q' || K === 'T') {
      const kn = K === 'Q' ? [say() + ox, say() + oy] : (kq ? [2 * cx - kq[0], 2 * cy - kq[1]] : [cx, cy])
      const x = say() + ox, y = say() + oy
      out.push(['C', cx + 2 / 3 * (kn[0] - cx), cy + 2 / 3 * (kn[1] - cy), x + 2 / 3 * (kn[0] - x), y + 2 / 3 * (kn[1] - y), x, y])
      kq = kn; kc = null; cx = x; cy = y; continue
    }
    if (K === 'A') {
      const rx = say(), ry = say(), aci = say(), buyuk = bayrak(), yon = bayrak(), x = say() + ox, y = say() + oy
      out.push(...yay(cx, cy, rx, ry, aci, buyuk, yon, x, y)); cx = x; cy = y; kq = kc = null; continue
    }
    throw new Error('komut: ' + k)
  }
  return out
}

// SVG yayı → kübik eğriler (W3C F.6.5)
function yay(x1, y1, rx, ry, aci, fa, fs, x2, y2) {
  if (rx === 0 || ry === 0) return [['L', x2, y2]]
  const f = aci * Math.PI / 180, c = Math.cos(f), s = Math.sin(f)
  const dx = (x1 - x2) / 2, dy = (y1 - y2) / 2
  const x1p = c * dx + s * dy, y1p = -s * dx + c * dy
  rx = Math.abs(rx); ry = Math.abs(ry)
  const l = x1p * x1p / (rx * rx) + y1p * y1p / (ry * ry)
  if (l > 1) { rx *= Math.sqrt(l); ry *= Math.sqrt(l) }
  const sg = fa === fs ? -1 : 1
  const kok = Math.sqrt(Math.max(0, (rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p) / (rx * rx * y1p * y1p + ry * ry * x1p * x1p)))
  const cxp = sg * kok * rx * y1p / ry, cyp = sg * kok * -ry * x1p / rx
  const cxx = c * cxp - s * cyp + (x1 + x2) / 2, cyy = s * cxp + c * cyp + (y1 + y2) / 2
  const acii = (ux, uy, vx, vy) => Math.atan2(ux * vy - uy * vx, ux * vx + uy * vy)
  let t1 = acii(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry)
  let dt = acii((x1p - cxp) / rx, (y1p - cyp) / ry, (-x1p - cxp) / rx, (-y1p - cyp) / ry)
  if (!fs && dt > 0) dt -= 2 * Math.PI
  if (fs && dt < 0) dt += 2 * Math.PI
  const n = Math.ceil(Math.abs(dt) / (Math.PI / 2)), h = dt / n, out = []
  const nokta = (t) => [cxx + rx * Math.cos(t) * c - ry * Math.sin(t) * s, cyy + rx * Math.cos(t) * s + ry * Math.sin(t) * c]
  const turev = (t) => [-rx * Math.sin(t) * c - ry * Math.cos(t) * s, -rx * Math.sin(t) * s + ry * Math.cos(t) * c]
  const al = 4 / 3 * Math.tan(h / 4)
  for (let j = 0; j < n; j++) {
    const a = t1 + j * h, b = a + h, p0 = nokta(a), p1 = nokta(b), d0 = turev(a), d1 = turev(b)
    out.push(['C', p0[0] + al * d0[0], p0[1] + al * d0[1], p1[0] - al * d1[0], p1[1] - al * d1[1], p1[0], p1[1]])
  }
  return out
}

const daire = (cx, cy, r) => `M${cx - r} ${cy}A${r} ${r} 0 1 0 ${cx + r} ${cy}A${r} ${r} 0 1 0 ${cx - r} ${cy}Z`
const yuvarla = (v) => { const r = Math.round(v * 10) / 10; return Object.is(r, -0) ? 0 : r }
function yaz(komutlar, m) {
  return komutlar.map(([k, ...a]) => {
    if (k === 'Z') return 'Z'
    const p = []
    for (let j = 0; j < a.length; j += 2) p.push(...uygula(m, [a[j], a[j + 1]]).map(yuvarla))
    return k + p.join(' ')
  }).join('').replace(/ -/g, '-')
}

// İç içe <g>, <path>, <circle>; sınıf: etch (oyma), beam (ışık); fill'li yol dolgu
function duzlestir(svg) {
  const yigin = [{ m: BIRIM, sinif: '' }]
  const parcalar = []
  for (const [etiket] of svg.matchAll(/<\/?[a-z]+[^>]*>/g)) {
    if (etiket.startsWith('</g')) { yigin.pop(); continue }
    const ad = /^<(\w+)/.exec(etiket)?.[1]
    const oz = Object.fromEntries([...etiket.matchAll(/([\w-]+)="([^"]*)"/g)].map((x) => [x[1], x[2]]))
    const ust = yigin.at(-1)
    if (ad === 'g') {
      yigin.push({ m: oz.transform ? carp(ust.m, donusum(oz.transform)) : ust.m, sinif: oz.class || ust.sinif })
      if (etiket.endsWith('/>')) yigin.pop()
      continue
    }
    if (ad !== 'path' && ad !== 'circle') continue
    const d = ad === 'circle' ? daire(+oz.cx, +oz.cy, +oz.r) : oz.d
    parcalar.push({ sinif: ust.sinif, d: yaz(mutlak(d), ust.m), dolgu: oz.fill || null, saydam: oz.opacity ? +oz.opacity : null })
  }
  return parcalar
}

const donemler = []
for (let k = 0; k < 24; k++) {
  rays = ''
  period({ era: '', name: '', painter: '', count: 0, pair: [], img: '' }, k)
  const p = duzlestir(rays)
  const ilk = p[0]
  if (!ilk || ilk.dolgu !== 'var(--bg)') throw new Error('kenar dolgusu yok: ' + k)
  const disari = p.slice(1).filter((x) => !x.sinif)
  donemler.push({
    k,
    dolgu: ilk.d,
    oyma: p.filter((x) => x.sinif === 'etch' && !x.dolgu).map((x) => x.d),
    oymaDolgu: p.filter((x) => x.sinif === 'etch' && x.dolgu).map((x) => ({ d: x.d, saydam: x.saydam ?? 1 })),
    kenar: disari.map((x) => x.d),
    isik: p.filter((x) => x.sinif === 'beam').map((x) => x.d),
  })
}
const cikti = 'Paketler/NoraCekirdek/Sources/NoraCekirdek/Calis/Paket/calis_susler.json'
fs.writeFileSync(cikti, JSON.stringify({ kaynak: 'Atlas-Calis-Claude Calis.html period() #rays, Testler/calis/susler.mjs', viewBox: [0, 0, 390, 530], ust: -26, donemler }) + '\n')
const boy = fs.statSync(cikti).size
console.log(`${donemler.length} dönem, ${(boy / 1024).toFixed(0)} KB →`, cikti)
for (const d of donemler) console.log(d.k, 'oyma', d.oyma.length, 'dolgu', d.oymaDolgu.length, 'kenar', d.kenar.length, 'ışık', d.isik.length)
