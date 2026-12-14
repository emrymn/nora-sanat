// Z13 · Bugün yeni tasarımı: prototipin (Bugun-Ton-Claude.zip → Bugun-Ton.html) `layout()` ve `update()` hesabı ile
// `load()`'daki biyografi kesimi aynen; DOM yerine sayılar. Çıktı: NoraCekirdekTests/Ornekler/bugun/ton.json
// Çalıştırma: node Testler/kahin/bugun_ton.mjs <girdi.json>
// Girdi: { sanatçı: {name, bio, focus, zoom, crop, ratio, points: [[x, y, w, h]], title} } (prototipin `db`'sinden)
import { readFileSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

const girdi = JSON.parse(readFileSync(process.argv[2], 'utf8'))
const clamp = (v, l = 0, h = 1) => Math.max(l, Math.min(h, v)), ease = t => t * t * (3 - 2 * t)

// layout(): notların üst kenarları (offsetTop) dışarıdan
function layout(d, W, H, tops) {
  const stride = Math.round(H * .74), overlap = Math.round(H * .7)
  const [cx, cy, cw, ch] = d.crop, R = d.ratio
  function frame(x, y, w, area, whole = false) {
    const h = w / R, off = (z, a, b) => a > b ? (a + b) / 2 : clamp(z, a, b)
    return { w, x: off(W / 2 - x * w, W - (cx + cw) * w, -cx * w), y: off(area * .46 - y * h, area - (cy + ch) * h, -cy * h), area, whole }
  }
  let first = frame(d.focus[0] / 100, d.focus[1] / 100, Math.max(W / cw, H * R / ch) * d.zoom, H)
  first.y = clamp(H * .36 - d.focus[1] / 100 * first.w / R, H - (cy + ch) * first.w / R, -cy * first.w / R)
  const frames = [first]
  const points = [{}, ...d.points.map(([x, y, w, h]) => ({ x, y, w, h }))]
  tops.forEach((top, i) => {
    const area = top - 18, p = points[i]
    if (!i) {
      let w = Math.min(W * .94, (area - 69) * R)
      frames.push({ x: (W - w) / 2, y: 60 + (area - 60 - w / R) / 2, w, area, whole: true })
    } else {
      let w = Math.min(W * .92 / p.w, (area - 42) * R * .93 / p.h, W * 5.5)
      w = Math.max(w, W / cw)
      let f = frame(p.x + p.w / 2, p.y + p.h / 2, w, area)
      if (p.x + p.w / 2 > cx + cw || p.x + p.w / 2 < cx) f.x = clamp(W / 2 - (p.x + p.w / 2) * w, W - w, 0)
      if (p.y + p.h / 2 > cy + ch || p.y + p.h / 2 < cy) f.y = clamp(area / 2 - (p.y + p.h / 2) * w / R, area - w / R, 0)
      frames.push(f)
    }
  })
  return { stride, overlap, frames, n: tops.length }
}

// update(): stil değerleri sayı olarak
function update(d, W, H, L, y) {
  const { stride, frames, n } = L
  const k = clamp(y / stride, 0, n), i = Math.floor(k), a = frames[i], b = frames[Math.min(i + 1, n)]
  const t = ease(clamp((k - i - .105) / .79))
  const mix = (x, z) => x + (z - x) * t, area = mix(a.area, b.area), width = Math.exp(mix(Math.log(a.w), Math.log(b.w)))
  const pos = axis => {
    const x = axis === 'x', A = x ? W / 2 : a.area / 2, B = x ? W / 2 : b.area / 2
    return mix(A, B) + width * mix((a[axis] - A) / a.w, (b[axis] - B) / b.w)
  }
  const exit = clamp((y - stride * n) / H)
  const pull = ease(clamp(exit / .64)), blend = (v, w) => v + (w - v) * pull
  const fit = Math.min(W * .9, H * .35 * d.ratio)
  const w = blend(width, fit)
  const phase = (base, range) => ease(clamp((exit - base) / range))
  const op = clamp(1 - k * 1.8)
  return {
    y, k, exit, x: blend(pos('x'), (W - fit) / 2), ry: blend(pos('y'), (H * .45 - fit / d.ratio) / 2), w,
    glow: pull * .56, canvas: 1 - phase(.38, .48), veil: phase(.025, .235), title: phase(.21, .25),
    name: phase(.29, .28), body: phase(.39, .29), wipe: (100 - 100 * ease(clamp((exit - .24) / .41))) / 100,
    rise: 24 * (1 - ease(clamp(exit / .49))), hero: op,
    clip: Math.max(0, H - blend(area, H * .51) - 12),
    maskA: blend(area, H * .51) - 54 * (1 - op) * (1 - pull), maskB: blend(area, H * .51) + 14,
    inside: (1 - op) * (1 - clamp(exit * 5)),
    notes: L.frames.slice(1).map((_, j) => Number(Math.round(k) === j + 1) * (1 - clamp(exit * 6))),
    shift: L.frames.slice(1).map((_, j) => clamp(-(k - j - 1) * 32, -16, 16)),
  }
}

function bio(text) {
  let txt = text.trim(), cut = txt.search(/(?<=.{180})[.!?](?:\s|$)/)
  if (cut < 0 || cut > 450) cut = txt.length > 400 ? txt.lastIndexOf(' ', 360) : txt.length
  return { ozet: txt.slice(0, cut + 1) + (txt[cut] === ' ' ? '…' : ''), devam: txt.slice(cut + 1).trim() }
}

function parts(name) {
  const split = name.lastIndexOf(' ')
  return name.includes('(') ? [name.split(' (')[0], name.slice(name.indexOf('('))] : split > 0 ? [name.slice(0, split), name.slice(split + 1)] : ['', name]
}

const ekranlar = [[390, 844, 34], [375, 667, 0], [430, 932, 34]]
const sahneler = []
for (const [id, d] of Object.entries(girdi)) {
  for (const [W, H, alt] of ekranlar) {
    // Notların üst kenarı: altta `6.4svh + güvenli alan`, not yüksekliği sırayla 150…230
    const notAlti = H <= 704 ? 34 : H * .064 + alt
    const tops = [0, ...d.points].map((_, i) => H - notAlti - (150 + (i * 37) % 90))
    const L = layout(d, W, H, tops)
    const ys = []
    for (let s = 0; s <= L.n; s++) for (const f of [0, .3, .5, .8]) ys.push(Math.round((s + f) * L.stride * 10) / 10)
    for (const e of [.1, .3, .5, .7, .9, 1.1]) ys.push(Math.round((L.stride * L.n + e * H) * 10) / 10)
    sahneler.push({ id, W, H, oran: d.ratio, kirp: d.crop, odak: d.focus, yakin: d.zoom, noktalar: d.points, tops,
      adim: L.stride, bindirme: L.overlap, kareler: L.frames.map(f => [f.x, f.y, f.w, f.area]),
      durumlar: ys.map(y => update(d, W, H, L, y)) })
  }
}
const metinler = Object.values(girdi).map(d => d.bio).concat([
  'Kısa bir hayat. İki cümle.',
  'A'.repeat(150) + ' ' + 'b '.repeat(140) + 'son',
  ('Uzun bir cümle ' + 've devamı '.repeat(30)).trim() + '. Sonra ikinci cümle geliyor ve bitiyor.',
])
const out = {
  sahneler,
  biyografiler: metinler.map(t => ({ metin: t, ...bio(t) })),
  adlar: Object.values(girdi).map(d => d.name).concat(['Rembrandt', 'Pieter Bruegel (Yaşlı)', 'Jan van Eyck'])
    .map(n => ({ ad: n, parca: parts(n) })),
}
const hedef = fileURLToPath(new URL('../../Paketler/NoraCekirdek/Tests/NoraCekirdekTests/Ornekler/bugun/ton.json', import.meta.url))
writeFileSync(hedef, JSON.stringify(out))
console.log(hedef, sahneler.length, 'sahne')
