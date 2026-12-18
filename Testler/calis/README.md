# Çalış paketi (Z22c)

Atlas-Claude-Dore teslim paketinin `02-Calis` klasöründen Çalış'ın Gör · Öğren · Atölye verisi:
`Paketler/NoraCekirdek/Sources/NoraCekirdek/Calis/Paket/calis_paketi.json` (`CalisPaketi`).

Kaynaklar: `Calis.html` (routes, db, mona, labPaths, stageLab başlıkları, LENS tablosu), `Ogren.html` (`art`, `units`),
`db.json`, `designs.json`, `routes.json`, `Dersler.json`, `toolsByEra.json`. `Ogren-Anlam-Metinler.csv` yalnız
denetlenir (metinler Dersler.json'la aynı olmalı).

## Yeniden üretme

Paket ve sitenin `data/` + `gorseller/k/` klasörleri gerekir (sanat-atlasi deposunun kopyası).

```bash
node Testler/calis/donustur.mjs <02-Calis> <sanat-atlasi/data> Paketler/NoraCekirdek/Sources/NoraCekirdek/Calis/Paket/calis_paketi.json Testler/calis/EKSIKLER.md
```

```bash
python3 -I Testler/calis/hizala.py <02-Calis> <sanat-atlasi/gorseller/k> Paketler/NoraCekirdek/Sources/NoraCekirdek/Calis/Paket/calis_paketi.json Testler/calis/hizalar.json
```

```bash
node Testler/calis/donustur.mjs <02-Calis> <sanat-atlasi/data> Paketler/NoraCekirdek/Sources/NoraCekirdek/Calis/Paket/calis_paketi.json Testler/calis/EKSIKLER.md Testler/calis/hizalar.json
```

1. `donustur.mjs` paketi okur, 24 dönemi, 67 eseri / 355 ayrıntıyı, 74 dersi ve 48 denemeyi denetler (sayılar ya da
   adlar tutmazsa durur) ve eserleri sitenin kataloğuyla eşleştirir: önce sitenin yürüyüşü (`data/yuruyus.json`,
   ayrıntı metinleri aynıysa), sonra sanatçı + ad, aynı adlı sürümlerde elle seçilen (`ESER_ELLE`). Bulunamayanlar
   ve elle seçilenler `EKSIKLER.md`'ye yazılır.
2. `hizala.py` prototipin gömülü görsellerini sitenin 400'lük kopyalarıyla karşılaştırır (ızgara araması + ilinti):
   prototip görseli sitenin görselinin hangi bölgesi (`kutu`). Paketteki koordinatlar prototip görsellerine göre;
   siteninkiler kimi eserde farklı kırpılmış.
3. `donustur.mjs` hizalarla yeniden çalışır: Gör noktaları, kırpım, Öğren odağı/genişliği, Atölye yakınlaşması ve iz
   yolu sitenin görseline göre yazılır. Güvenilir hizası olmayan eserde (ilinti < 0,75) sitenin yürüyüşündeki aynı
   ayrıntıların merkezlerinden en küçük kareler; o da yoksa eser `farkliKirpim` işaretlenir (bugün yok).

Prototipteki görsel kimlikleri prototipe özel; eşleşme sanatçı ve eser adıyla. Uygulamaya HTML ya da prototip
görseli girmez: görseller sitenin R2 / yerel görselleri.

## Testler

- `CalisPaketiTests` (NoraCekirdek): sayılar, dönem adları (`DonemTasarimlari.hepsi` ilk 24), katalog eşleşmesi
  (`Ornekler/calis/katalog/`, `ornek_katalog.mjs` ile sitenin data/'sından yalnız paketin eserleri), koordinat
  sınırları, kamera kırpımı, Öğren yerleşimi, Atölye kuralları.
- Atölye boyasının kâhini: `atolye_kahin.mjs` prototipin `paint()` işlevini olduğu gibi çalıştırır; renk ve ışık
  türlerinin 60 örneği `Ornekler/calis/atolye_ornekleri.json`. `AtolyeBoyasi.boya` aynı baytları vermeli (±1).

```bash
node Testler/calis/ornek_katalog.mjs <sanat-atlasi/data> Paketler/NoraCekirdek/Sources/NoraCekirdek/Calis/Paket/calis_paketi.json Paketler/NoraCekirdek/Tests/NoraCekirdekTests/Ornekler/calis/katalog
```

```bash
node Testler/calis/atolye_kahin.mjs <02-Calis> Paketler/NoraCekirdek/Tests/NoraCekirdekTests/Ornekler/calis/atolye_ornekleri.json
```
