# Z22c: Prototip görsellerini sitenin görselleriyle hizalar. Paketteki koordinatlar (Gör noktaları, Öğren odakları,
# Atölye yakınlaşmaları) prototipe gömülü görsele göre yazılmış; o görsel çoğu eserde sitenin görselinin aynısı, kimi
# eserde başka bir kırpım. Bu betik her prototip görselinin sitenin görselinde hangi dikdörtgene düştüğünü bulur
# (`[x, y, en, boy]`, sitenin görseline göre 0…1) ve `hizalar.json`'a yazar; donustur.mjs koordinatları buna göre çevirir.
#
#   python3 -I Testler/calis/hizala.py <02-Calis> <sanat-atlasi/gorseller/k> <calis_paketi.json> <hizalar.json>
#
# - Sitenin görselleri deponun 400 piksellik kopyaları (gorseller/k/<yerel ad>.jpg); R2'deki büyükleri aynı kırpımda.
# - Yöntem: iki görsel gri tona çevrilip küçültülür; sitenin görselinde aynı en-boy oranlı dikdörtgenler denenir (ya da
#   tersine, sitenin görseli prototipin içinde), normalize edilmiş ilinti en yüksek olan seçilir, sonra incelikle
#   iyileştirilir. İlinti 0,80'in altındaysa eşleşme güvenilmez sayılır (`guvenli: false`): koordinat uygulanmaz.
import base64, io, json, re, sys
import numpy as np
from PIL import Image

paket, site, paketJson, cikti = sys.argv[1:5]


def dizi(html, bas):
    i = html.index(bas)
    j = html.index('[', i)
    d, s, k = 0, None, j
    while k < len(html):
        c = html[k]
        if s:
            if c == '\\':
                k += 2
                continue
            if c == s:
                s = None
        elif c in '"\'`':
            s = c
        elif c == '[':
            d += 1
        elif c == ']':
            d -= 1
            if d == 0:
                return html[j:k + 1]
        k += 1


def nesne(html, bas):
    i = html.index(bas)
    j = html.index('{', i)
    d, s, k = 0, None, j
    while k < len(html):
        c = html[k]
        if s:
            if c == '\\':
                k += 2
                continue
            if c == s:
                s = None
        elif c in '"\'`':
            s = c
        elif c == '{':
            d += 1
        elif c == '}':
            d -= 1
            if d == 0:
                return html[j:k + 1]
        k += 1


def veri(url):
    return Image.open(io.BytesIO(base64.b64decode(url.split('base64,', 1)[1]))).convert('L')


calis = open(f'{paket}/Calis.html', encoding='utf8').read()
ogren = open(f'{paket}/Ogren.html', encoding='utf8').read()
rotalar = json.loads(dizi(calis, 'const routes='))
db = json.loads(dizi(calis, 'const db='))
mona = re.search(r"const mona='([^']*)'", calis).group(1)
sanat = json.loads(nesne(ogren, 'const art='))
birimler = json.loads(dizi(ogren, 'units=['))
P = json.load(open(paketJson, encoding='utf8'))

N = 40  # karşılaştırma ızgarasının kısa kenarı


def gri(im, en, boy):
    a = np.asarray(im.resize((en, boy), Image.BILINEAR), dtype=np.float32)
    a = a - a.mean()
    return a / (a.std() + 1e-6)


def ilinti(kaynak, kutu, hedef):
    """kaynak görselin kutu (piksel) parçası hedef ızgaraya göre ne kadar benziyor"""
    x, y, w, h = kutu
    if w < 4 or h < 4:
        return -1
    parca = kaynak.crop((x, y, x + w, y + h))
    return float((gri(parca, hedef.shape[1], hedef.shape[0]) * hedef).mean())


def ara(buyuk, kucuk):
    """kucuk görseli buyuk görselin içinde arar: en iyi (x, y, w, h) piksel kutusu ve ilinti"""
    W, H = buyuk.size
    r = kucuk.width / kucuk.height
    en, boy = (round(N * r), N) if r >= 1 else (N, round(N / r))
    hedef = gri(kucuk, en, boy)
    eniyi = (-1, None)
    for olcek in np.linspace(0.62, 1.0, 20):
        w = min(W, H * r) * olcek
        h = w / r
        for x in np.linspace(0, W - w, 9):
            for y in np.linspace(0, H - h, 9):
                c = ilinti(buyuk, (x, y, w, h), hedef)
                if c > eniyi[0]:
                    eniyi = (c, (x, y, w, h))
    # inceltme
    c, (x, y, w, h) = eniyi
    adim = max(W, H) / 40
    while adim > 0.25:
        iyilesti = False
        for dx, dy, dw in [(adim, 0, 0), (-adim, 0, 0), (0, adim, 0), (0, -adim, 0), (0, 0, adim), (0, 0, -adim)]:
            nw = w + dw
            nh = nw / r
            nx, ny = x + dx - dw / 2, y + dy - dw / (2 * r)
            if nx < -0.5 or ny < -0.5 or nx + nw > W + 0.5 or ny + nh > H + 0.5 or nw < 8:
                continue
            k = ilinti(buyuk, (nx, ny, nw, nh), hedef)
            if k > c + 1e-5:
                c, x, y, w, h, iyilesti = k, nx, ny, nw, nh, True
        if not iyilesti:
            adim /= 2
    return c, (x, y, w, h)


def kucult(im, kenar=150):
    o = kenar / max(im.size)
    return im.resize((max(8, round(im.width * o)), max(8, round(im.height * o))), Image.BILINEAR) if o < 1 else im


def hizala(proto, gorsel):
    s = kucult(Image.open(f'{site}/{gorsel}.jpg').convert('L'))
    proto = kucult(proto)
    # Aynı görsel mi: oranlar %1,5 içinde ve bütün görsel aynı ızgarada çok benziyor
    if abs(proto.width / proto.height - s.width / s.height) / (s.width / s.height) < 0.015:
        c0 = float((gri(proto, 48, 48) * gri(s, 48, 48)).mean())
        if c0 >= 0.93:
            return {'kutu': [0, 0, 1, 1], 'ilinti': round(c0, 3), 'guvenli': True}
    # 1) prototip, sitenin görselinin bir parçası
    c1, (x, y, w, h) = ara(s, proto)
    a = [x / s.width, y / s.height, w / s.width, h / s.height]
    # 2) sitenin görseli, prototipin bir parçası: prototip kutusu sitenin koordinatlarında 1'den büyük
    c2, (px, py, pw, ph) = ara(proto, s)
    b = [-px / pw, -py / ph, proto.width / pw, proto.height / ph]
    c, kutu = (c1, a) if c1 >= c2 else (c2, b)
    return {'kutu': [round(v, 4) for v in kutu], 'ilinti': round(c, 3), 'guvenli': c >= 0.80}


sonuc = {}
for k, d in enumerate(P['donemler']):
    for j, g in enumerate(d['gor']):
        if g['eser'].get('gorsel'):
            sonuc[f'gor:{k}/{j}'] = hizala(veri(rotalar[k][j][4]), g['eser']['gorsel'])
    for i, l in enumerate(d['ogren']):
        for j, e in enumerate(l['eserler']):
            if e['eser'].get('gorsel'):
                sonuc[f'ogren:{k}/{i}/{j}'] = hizala(veri(sanat[str(birimler[k][i][4 + j][0])][0]), e['eser']['gorsel'])
    a = d['atolye']['eser']
    if a.get('gorsel'):
        url = mona if k == 3 else rotalar[1][0][4] if k == 1 else db[k]['img']
        sonuc[f'atolye:{k}'] = hizala(veri(url), a['gorsel'])
    print(k, d['akim'], file=sys.stderr)

json.dump({'aciklama': 'Testler/calis/hizala.py: prototip görselinin sitenin görselindeki yeri ([x, y, en, boy], 0…1)',
           'hizalar': sonuc}, open(cikti, 'w', encoding='utf8'), ensure_ascii=False, indent=0)
dusuk = {k: v for k, v in sonuc.items() if not v['guvenli']}
print(len(sonuc), 'görsel,', len(dusuk), 'güvenilmez:', ', '.join(f"{k} {v['ilinti']}" for k, v in dusuk.items()))
