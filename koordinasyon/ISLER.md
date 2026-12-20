# Nora Sanat → tamamen Swift: iş dağılımı

Bu dosya Claude ve ChatGPT'nin ortak iş listesi ve raporudur. Oturumlar birbirini görmez; **her şey burada yazılıdır.**
Her iş ayrı bir oturumda yapılır. **İşi bitiren, bu dosyada kendi işinin durumunu ve devir notunu yazar** (rapor budur).

**Kim ne yapar:**
| Şerit | Araç | Görev |
|---|---|---|
| **K** | Claude (iki hesap) | Temel işler (T1–T3, Z2, Z3) ve **her PR'ın denetimi** |
| **G** | ChatGPT (Codex) | Görsel ağırlıklı ekranlar: G2–G5. G1'i Gemini bitiriyor (PR #8) |
| **C** | ChatGPT (Codex) | Çalışma ağırlıklı ekranlar: C1–C5 |

G ve C şeritlerinin işleri **birbirinden ayrıdır**: farklı sekmeler, farklı klasörler (K6). Aynı dosyaya dokunmazlar.
İkisi de artık ChatGPT'de; iki ayrı ChatGPT oturumunda aynı anda yürüyebilirler.

**Hedef.** Sanat Atlası'nın (`emrymn/sanat-atlasi`, yayında `sanat-atlasi.pages.dev`) bütün ekranlarını Swift ile yeniden yazmak.
- Geçiş **sekme sekme** olur. Taşınmamış sekmeler o güne kadar sitenin kendisini (WKWebView) gösterir. Uygulama her an kullanılabilir kalır.
- Sitenin görünüşü ve davranışı korunur.
- Bitince web görünümü kalkar.

---

## Oturum kuralları

### Başlarken
0. **Hangi işi yapacağını kullanıcı söyler** ("T3'ü yap", "G1'i yap"). Mesajda iş adı yoksa kendin seçme; kullanıcıya hangisini istediğini sor. (Önceden "sıradaki işi al" deniyordu: iki oturum aynı anda başlayınca ikisi de T1'i yaptı, biri boşa gitti.)
1. `git checkout main && git pull`. Sonra `CLAUDE.md`'yi, bu dosyanın tamamını ve işinin bölümünü oku.
2. **Bağımlılıklar** sütunundaki işler `bitti` değilse başlama. Kullanıcıya hangi işin beklendiğini söyle.
3. **Açık PR'lara bak** (GitHub'da Pull requests, ya da `gh pr list`). Başlığında aynı iş kimliği (ör. "T3") olan açık PR varsa **başlama**: kullanıcıya o PR'ı söyle.
4. Sanat Atlası'nı salt okunur indir ve işinin kaynak dosyalarını oku. Commit'ini not et (`git -C <yol> rev-parse --short HEAD`):
   ```bash
   git clone --depth 1 https://github.com/emrymn/sanat-atlasi /tmp/sa
   ```
5. Dal aç: `is/<ID>-<kısa-ad>`, örneğin `is/T2-ilerleme`.
6. İlk commit'te tablodaki durumunu `sürüyor (Araç, tarih)` yap. Örnek: `sürüyor (ChatGPT, 2026-11-21)`.
7. Hemen **taslak PR** aç; başlığı iş kimliğiyle başlasın (ör. "T3 · Kabuk"). Öbür araçlar ne yapıldığını açık PR'lardan görür.

### Bitirirken
1. CI yeşil olmalı (PR'da yalnız `derle`: çekirdek testleri + derleme, ~6 dk). Ekranı değiştiren işte PR'a `ekran` etiketini ekle; ekran görüntüleri o zaman alınır (1–2 saat). Görüntülere bak: ekran sitedekine/tasarıma benziyor mu? Etiketsiz PR'ların görüntüleri birleşince main'de alınır.
2. Bu dosyada iki şeyi güncelle:
   - Tablodaki durum: `PR açık (#n)`.
   - İşinin altındaki **Devir notu**: ne yapıldı, ne kaldı, tuzaklar, kaynak commit, sonraki işe ipucu.
3. Kullanıcıya şunları yaz:
   - PR linki.
   - Telefonda neyi deneyeceği (README'deki deneme listesine de ekle).
   - G ya da C işiyse: "Şimdi Claude'a denetlet."
4. **Hiçbir araç kendi PR'ını birleştirmez.** Sıra şöyle:
   1. CI yeşil.
   2. Claude denetimi (aşağıda) "onay".
   3. Kullanıcı "birleştir" der.
5. Birleşince durumu `bitti (#n)` yap. Bunu bir sonraki oturum da yapabilir.

### Bilgisayarında Xcode yoksa (ChatGPT ve Claude için aynı)
- Oturumlar bulutta (Linux) çalışır. iOS orada derlenemez, derlemeyi GitHub Actions yapar (`.github/workflows/ios-derle.yml`).
- Paket testleri Linux'ta çalışabilir: `swift test --package-path Paketler/NoraCekirdek` (Swift kuruluysa).
- CI sonucunu göremiyorsan PR'ı öyle bırak ve devir notuna "CI sonucu görülmedi" yaz. Denetçi Claude CI'ı okur.
- Kâhin (`Testler/kahin`) tarayıcı ister. Çalıştıramıyorsan beklenen değer dosyasını boş bırakma: devir notuna "kâhin denetçide" yaz. Denetçi Claude üretir.

### Çakışmasız çalışma
- Her iş **yalnız kendi klasörlerine** dokunur (bkz. K6).
- Ortak dosyalara (Kabuk, Tema, `IlerlemeKoprusu`, `Package.swift`, `project.pbxproj`) yalnız **Temel** işleri (Claude) dokunur.
- G işleri `NoraSanat/Ekranlar/{Galeri,Bugun,Yolculuk,Goruntuleyici}/`, C işleri `NoraSanat/Ekranlar/{Calis,Ben}/` altında çalışır. Mantık için `NoraCekirdek/<Konu>/` alt klasörleri de aynı biçimde ayrılır.
- Bir şerit işi ortak dosyada küçük bir değişikliğe ihtiyaç duyarsa önce `main`'i çeker. Değişikliği küçük tutar ve devir notunda yazar.
- Bu dosyada yalnız **kendi satırını ve kendi bölümünü** değiştir. Böylece iki PR aynı satıra dokunmaz.

## Denetim (Claude)
Kullanıcı yeni bir Claude oturumunda şunu yazar: *"koordinasyon/ISLER.md'deki denetim kurallarıyla PR #n'i denetle"*. Denetçi:
1. PR'ı ve işin bu dosyadaki bölümünü okur. Sitenin karşılık gelen kaynak dosyalarını açar.
2. CI'ı okur. Kırmızıysa kökünü bulur ve düzeltmeyi aynı dala gönderir.
3. Davranışı sitenin davranışıyla karşılaştırır:
   - Eksik özellik var mı?
   - Yanlış kural var mı? (çeldirici, vade, adlar, yıl, görsel adresi)
   - Site ilerlemesine yanlış yazma var mı? (K2: bilinmeyen alanlar korunmalı)
   - Kâhin testi eksikse yazar.
4. Ekran görüntülerini sitedeki aynı ekranla yan yana koyar.
5. Sonucu iki yere yazar:
   - **PR'a yorum:** maddeler halinde bulgular.
   - **Bu dosyada, işin bölümüne bir satır:** `Denetim: Claude, tarih — onay | düzeltme istendi (n madde) — yorum linki`.
6. Küçük ve kesin düzeltmeleri kendisi gönderir. Büyük olanları PR yorumunda bırakır; işi yapan araç aynı dalda düzeltir.
7. Onay verdiyse kullanıcıya "birleştir dersen birleştiririm" der. **Birleştirmeyi yalnız kullanıcı açıkça isterse yapar.**


---

## Mimari kararlar

**K1 · Sekme sekme geçiş.**
- Uygulama yerli bir `TabView` olur: Bugün, Yolculuk, Galeri, Çalış. Bunlara ek olarak Ben/Ayarlar.
- `Kabuk/Gecis.swift`'teki `yerliSekmeler` listesinde olmayan sekme, sitenin o adresini gösterir (`#/`, `#/harita`, `#/gozat`, `#/pekistir`).
- Site tek bir WKWebView'dir: Nora Sanat çerçevesi (`WebKabugu`), titreşim, rozet ve tekrar köprüleri.
- Bir sekmenin bütün işleri bitince adı `yerliSekmeler`'e eklenir.

**K2 · İlerlemenin tek kaynağı geçiş boyunca sitedir.**
- Kayıt `localStorage['sanat-atlasi:ilerleme']` içindedir. Şeması `js/depo.js` (`varsayilanIlerleme`, `ilerlemeDogrula`).
- Swift tarafı `Ilerleme` modelini **bilmediği alanları da koruyarak** okur ve yazar (ham JSON sözlüğü + tipli erişim).
- `IlerlemeKoprusu` okuma ve yazmayı sitenin kendi modülleriyle yapar. Böylece site ile Swift ekranları hep aynı veriyi görür; yedek ve IndexedDB yansısı da sitenin kodundan geçer.
  - Okuma: `const o = await import('/js/ekranlar/ortak.js'); o.d.ilerleme`.
  - Yazma: `Object.assign(o.d.ilerleme, yeni); o.kaydet();`.
  - Aynı adres aynı modül örneğini verir. Bu yöntem `Testler/kahin`'de denendi.
- **Z2**'de kayıt Swift'e taşınır ve WKWebView kalkar.

**K3 · Veri siteden gelir, uygulamaya gömülmez.**
- `data/*.json` siteden indirilir ve önbelleğe alınır. Örnek kalıp: `NoraCekirdek/TabloYukleyici.swift`. Görseller R2'den gelir (`data/gorsel_kaynagi.json`).
- Böylece Qwen'in ya da ChatGPT'nin eklediği içerik Xcode olmadan uygulamaya gelir.
- İnternet yoksa son indirilen veri kullanılır.

**K4 · Mantık `Paketler/NoraCekirdek`'e girer ve kâhinle sınanır.**
- Saf kurallar pakete girer: tekrar, çeldirici, seçim, adres çözme. Linux'ta `swift test` geçmeli.
- Beklenen değerler canlı sitenin kendi modüllerinden alınır (bkz. `Testler/kahin/README.md`).
- Her dosyanın başında kaynak yazılır: `// Kaynak: sanat-atlasi js/leitner.js @ <commit>`.

**K5 · Görünüş sitedeki gibi.**
- Renkler ve ölçüler `css/app.css`'teki `:root` değişkenlerinden alınır. Tasarım dili sitede `TASARIM_DILI.md`'de.
- Temalar: Gece (varsayılan), Gündüz ve Gündüz renkleri (`js/gunduzRenk.js`).
- Yazı tipleri sitedekiyle aynı ya da en yakın iOS karşılığı.
- Arayüz SwiftUI ile yazılır ve iOS'un kendi hissini verir: kaydırma, geçişler, menüler.

**K6 · Klasör sahipliği.**
- Ekranlar: `NoraSanat/Ekranlar/<Sekme>/…`. Mantık: `Paketler/NoraCekirdek/Sources/NoraCekirdek/<Konu>/…` (SwiftPM alt klasörleri kendiliğinden alır).
- Testler `Tests/NoraCekirdekTests/<Konu>Tests.swift`, örnekler `Ornekler/<konu>/`.
- Her ekranın bir DEBUG açılış argümanı olur: `-ekran <ad>`. CI bununla ekran görüntüsü alır; işi yapan `.github/workflows/ios-derle.yml`'e kendi adımını ekler.

**K7 · Site değişmeye devam eder.**
- Her iş taşıdığı site dosyalarını ve commit'ini devir notuna yazar.
- Sonradan sitede o dosyalar değişirse farkı şununla görülür:
  ```bash
  git -C /tmp/sa log <commit>..HEAD -- <dosyalar>
  ```
- Bu farklar **Y (yetişme)** işi olarak taşınır.

---

## İş listesi

**Şeritler:**
- Her araç **kendi şeridindeki** işleri yapar: Claude K; ChatGPT G ve C. Hangi işi yapacağını kullanıcı mesajında adıyla verir.
- Bağımlılığı bitmemiş işe başlanmaz. G ve C, temel (T1–T3) birleşene kadar bekler. Sadece G1, T1'den sonra başlayabilir.
- Aynı anda yürüyebilecek işler tablodaki bağımlılıklardan okunur. İki oturuma aynı iş verilmez.
- Tahmini süreler "oturum" cinsindendir. Bir oturum bir PR demektir.

| ID | İş | Şerit | Bağımlılık | Oturum | Durum |
|----|----|-------|------------|--------|-------|
| T1 | Site verisi ve görsel adresleri | K | – | 1–2 | bitti (#4) |
| T2 | İlerleme köprüsü + tekrar kuralları | K | – | 1–2 | bitti (#5) |
| T3 | Kabuk: yerli sekmeler, tema, görsel önbelleği | K | T1, T2 | 1 | bitti (#6) |
| G1 | Tam ekran görüntüleyici | G | T1 | 1–2 | bitti (#8) |
| C1 | Pekiştirme oturumu (kartlar, sorular) | C | T2, T3 | 2 | bitti: C1a (#7), C1b (#9), C1c (#14) |
| G2 | Galeri: akımlar, sanatçı, eserler, arama, koleksiyon | G | T3, G1 | 2–3 | bitti (#11); görünüş G2b'de |
| C1c | Pekiştirme: tanışma ve eksik adımlar | C | C1b | 1 | bitti (#14) |
| C2 | Çalış ana ekranı | C | C1 | 1 | bitti (#16) |
| G2b | Galeri: görünüş sitedeki gibi (K5) | G | G2, C4b | 1 | bitti (#15) |
| G3 | Başyapıtlar: liste ve yakın okuma | G | G2 | 1 | bitti (#19) |
| C3 | Dersler (Gör, Öğren, Ayırt et) + eser dersleri | C | C2, G1 | 2 | bitti (#22) |
| G4 | Bugün (Tuval) + resmin içinde yürüyüş | G | T3, G1 | 2 | bitti (#18); görünüş G4b'de |
| G4b | Bugün: görünüş sitedeki gibi (perde, alttaki ayrıntıda yakınlaşma, tur kartı) | G | G4 | 1 | bitti (#25) |
| C4 | Ben: İlerleme, Ayarlar, yedekle/geri yükle | C | T3 | 1–2 | bitti (#10) |
| C4b | Ben: görünüş sitedeki gibi (K5) | C | C4, T4 | 1 | bitti (#13) |
| G5 | Yolculuk haritası + Zaman | G | T3, C1 | 2 | bitti (#20): G5a ChatGPT, G5b (görünüş) Claude |
| Z3a | Yolculuk cilası | G | G5 | 1 | bitti (#27) |
| C5 | Çevrimdışı görseller (21 GB) | C | C4 | 1 | bitti (#21) |
| T4 | Yerli sekme çubuğu sitenin çubuğu gibi | K | T3 | 1 | bitti (#12) |
| T5 | Hareket izni penceresi çıkmasın | K | T3 | 1 | bitti (#17) |
| T6 | Çalış yerli sekme | K | C3 | 1 | bitti (#23) |
| T7 | Bugün + Yolculuk yerli; sekmesiz adresler yerli ekrana | K | G4b, G5 | 1 | bitti (#26) |
| T8 | CI'ı paralel makinelere böl (ekran görüntüleri) | K | T7 | 1 | bitti (#28) |
| Z2 | İlerlemeyi Swift'e al, WKWebView'i kaldır | K | hepsi | 1 | bitti (#36) |
| Z3 | Cila + sitedeki son değişikliklere yetişme | K | Z2 | 1 | bekliyor |
| Z3b | Ders ve yazı cilası | C | C3 | 1 | bitti (#29) |
| Z3c | Galeri ve Çalış zemininde tablonun iki renginden süzme | K | G3, C2 | 1 | bitti (#32) |
| Z3d | Süzme telefonda görünmüyordu: renkler canlı, süzme güçlü | K | Z3c | 1 | bitti (#33) |
| Z3e | Telefonda görülen iki hata: Galeri çarkı (iOS 18 kaydırma), Yolculuk dönem köprüsü | K | G2b, Z3a | 1 | bitti (#37) |
| Z3f | Dönemin harfi: akım başlığı ve harita dönem adları (js/harfler.js, İş 48) | K | G2b, Z3a | 1 | bitti (#38) |
| Z3o | Kilit ekranı ve StandBy widget'ı, Spotlight (sanatçı ve akım), Siri ve Kısayollar (dört eylem) | K | Z3n | 1 | bitti (#48) |
| Z3i | Bugün cilası: sekmeye yeniden dokununca süzülerek başa dönüş (kullanıcı isteği; sitede yok), eğimin yumuşatması ve ışığı (js/egim.js TABLO_IZ, .egim-isik), "Yeni sürüm var mı?" bütün veriyi yeniler | K | T7 | 1 | bitti (#41) |
| Z3r | Bugün: yarının tablosunun büyük kopyası bugünden iner; telefonda varsa açılışta doğrudan büyük kopya | K | Z3n | 1 | bitti (#50) |
| Z3t | Bugün: yürüyüş kaydında `"bugun": false` olan sanatçı günün havuzuna girmez (sitenin `yuruyusHavuzu`; Berlinghieri) | K | Z3r | 1 | bitti (#53) |
| Z3v | Bugün → "Paylaş": günün tablosu tek görsel (hikâye 1080×1920, gönderi 1080×1350), tasarım Yön 4 (PR #54; yeni, sitede yok) | K | Z3t | 1 | bitti (#57) |
| Z3j | Telefon geri bildirimi: çark ışığı ve alt payı, Galeri bölüm geçişi, arama büyüyerek, sekme girişi, Çalış kapak yürüyüşü (İş 191), Bugün açılış sırası, Gündüz süzmesi | K | Z3i | 1 | bitti (#42) |
| Z3k | Çark ışığı kutuda kesilmiyor (üst kenarda düz bant kalıyordu) | K | Z3j | 1 | bitti (#43) |
| Z3s | Çevrimdışı indirme telefonu kasmasın: parça hazırlığı arka planda, `tahminiBayt` düzenli ifadesiz | K | Z3n | 1 | bitti (#51) |
| Z3l | Galeri akım sayfası: renk şeridi (`paletBirlestir`) ve eğik yazılar (Archivo eğilerek, Newsreader'ın italiği) | K | Z3k | 1 | bitti (#44) |
| Z3m | Ekran rengi (ekranRengi) ve Başyapıtlar odaklı kırpma | K | Z3l | 1–2 | bitti (#46) |
| Z3n | Ben panosu sahnenin dibinde (sitede padding-top 16; uygulama eski 120'yi koyuyordu), Yolculuk hapının yanındaki madalyon kalktı (sitede yok) | K | Z3k | 1 | bitti (#45) |
| Z3p | İncele yeniden (İş 180) | K | Z3o | 1 | bitti (#52) |
| Z3q | Karşılaştırma kartları: başyapıt kaydı olmayan öneriye sanatçının katalogundan birebir tutan eserin görseli (kullanıcı isteği; sitede yok) | K | Z3n | 1 | bitti (#49) |
| Z3u | Çalış ana ekranı Neon'un "Yön 4 · Bugünün oturumu" tasarımıyla (kullanıcı onayladı; dal `neon/calis-tasarim`, PR #55) | K | Z3t | 1 | bitti (#58) |
| Z3w | Galeri › Akımlar Neon'un "Yön 2 · Kemerlerin yayı" tasarımıyla (Emre seçti; dal `neon/galeri-akimlar-2`, PR #60) | K | Z3u | 1 | bitti (#61) |
| Z3x | Ayarlar Neon'un "Yön 2 · Kompakt fihrist ve yapışkan bölüm şeridi" tasarımıyla (kullanıcı seçti; dal `neon/ayarlar-tasarim`, PR #63); uygulama içinde Hatırlatma ve Yenilikler | K | Z3p | 1 | bitti (#64) |
| Z3z | Akımlar şeridi akıcılık: kaydırırken her karede değişen bulanıklık/parlaklık/gölge yarıçapı ve katalog taraması kalktı (Emre: "kasıyor") | K | Z3w | 1 | bitti (#69) |
| Z3z2 | Akımlar şeridi akıcılık 2: kartın kapağı her karede aranıyordu; kaydırmaya bağlı görünüş `visualEffect` ile (Emre: "hala kasıyor") | K | Z3z | 1 | bitti (#72) |
| Z3z3 | Akımlar şeridi akıcılık 3: kaydırırken üst Galeri sayfası (zemin, renk geçişi) yeniden kurulmasın; `sira` şerit durunca (Emre: "hâlâ kasıyor") | K | Z3z2 | 1 | bitti (#76) |
| Z3y | Yolculuk bölüm turu › soru ekranı Neon'un "Yön 3 · Geniş Tuval" üstü ve "Şık 5 · El Yelpazesi" şıklarıyla (Emre seçti; dal `neon/soru-tasarim`, PR #67) | K | Z3w | 1 | bitti (#68) |
| Y1 | Sesli rehberli bakış (yeni özellik) | K | G1, G4 | 1 | bitti (#47) |
| Z4a | Dinleyerek bak (Y1) yeniden: Neon'un "Yön 3 · Canlı Ses · Kelime Akışı" tasarımı (dal `neon/dinle-tasarim`, PR #70), nefesli yay kamera, doğal ses (Gemini "Fola", R2) + kelime kelime altyazı | K | Y1 | 1 | bitti (#71) |
| Z4b | Hikâyeler sekmesi (yeni, sitede yok): Neon'un "Yön 2 · Substack Minimal" tasarımı (dal `neon/hikayeler-tasarim-3`, PR #75); çubuk 5 sekme (Bugün · Hikâyeler · Çalış · Galeri · Yolculuk), Ben sağ üstteki kişi düğmesinde; okuma içinde dinleme (Z4a'nın sesi) | K | Z4a | 1 | bitti (#77) |
| Z4c | Dinleyerek bak sade: süre seçimi yok (bütün içerik), kısa aralar, 1× / 1,5× / 2× hız; × durum çubuğunun altında (Emre) | K | Z4a | 1 | bitti (#78) |
| Z4e | Hikâyeler 4. tur: Neon PR #83'ün karışığı (Yön 2 ana ekran: öne çıkanlar, devam et, sonra oku; arşiv: en yeni · dönem · beğendiklerim; beğeni/sonra oku; Yön 1 tam ekran çalar: bölümler, uyku, metin, hız, sıradaki/otomatik) + dinlerken arka planda bölümün eseri, daha fazla eser | K | Z4b | 1 | bitti (#84) |
| Z4f | Emre'nin düzeltmeleri: çubuk Bugün · Hikâyeler · Yolculuk · Çalış · Galeri; Hikâyeler ana ekranı bütün hikâyelerin kapak ızgarası (süzgeç: Tümü · Dönem · Beğendiklerim · Sonra oku; üstte Devam et); dinleme büyük eser + altyazı (kelime kelime); okurken dinlenen paragraf renkle ilerler | K | Z4e | 1 | bitti (#85) |
| Z4g | Hikâyeler öne çıkanlar (Neon): üstte Çalış'taki gibi tam ekran öne çıkanlar (5 sayfa, Oku/Dinle, 8 sn otomatik geçiş, kaydırınca buzlu cam üst çubuk), altta Devam et + Bütün hikâyeler ızgarası | — | Z4f | 1 | bitti (#86) |
| Z4h | Hikâyeler'e "Diziler" rafı (Neon): `data/diziler.json`, öne çıkanlardan sonra yatay dizi rafı (3'lü kapak kolajı), dizi sayfası, mevcut `HikayeOkuma`/`HikayeCalari` ile bölüm okuma ve dinleme (`qid` + `commons`), ses yoksa Dinle gizli | — | Z4g | 1 | bitti (#89) |
| Z4i | Hikâyeler'i uygulamaya bağla (Emre: "daha bütüncül"): sanatçı sayfasında hikâye kartı ve "Dizilerde", Yolculuk durak penceresinde konunun hikâyeleri, Bugün'de günün sanatçısının hikâyesi, okumanın sonunda "Galeride" | K | Z4h | 1 | bitti (#90, 2026-11-28) |
| Z4j | Yazı takımı denemesi (Emre v0'da seçti): Playfair Display · EB Garamond · Outfit ve Syne · EB Garamond · Jost; Ayarlar'da "Yazı takımı", CI'da iki takımın ekran görüntüleri | K | Z4i | 1 | bitti (#91, 2026-11-28) |
| Z4k | Yazı karması (Emre üç takımın görüntülerinden parça seçti): büyük adlar Bodoni, küçük başlıklar Playfair, hikâye başlığı Newsreader, okuma EB Garamond, arayüz Jost, hikâye girişi Outfit; Ayarlar'da "Karma", CI'da karma görüntüleri. Onaylanınca varsayılan olur, öteki takımlar silinir | K | Z4j | 1 | bitti (#92, 2026-11-28) |
| Z4l | "Diziler" → "Temalar" (Emre istedi; kategori yok): raf başlığı, sayım, arama, sanatçı sayfasındaki "Temalarda", okumada geri düğmesi, tema sayfası; veri ve kod adları (dizi) değişmedi | K | Z4k | 1 | bitti (#93, 2026-11-28) |
| Z4m | Hikâyeler'de dönem rafları (Emre Gemini'nin Öneri A'sını seçti, dal claude/tasarim-hikayeler): altı dönem rafı (akım sırasına göre, `HikayeRaflari` + test), her rafta "Tümü (n)" ve "Bu dönemin teması" köprüsü; Emre'nin eki: "Tümünü gör" (bütün hikâyeler, dönem başlıklarıyla). Eski "Tümü/Dönem" ızgarası kalktı | K | Z4l | 1 | bitti (#94, 2026-11-28) |
| Z4n | Yazı karması varsayılan ve tek takım: Ayarlar\'daki "Yazı takımı" denemesi kalktı, Archivo ve Syne dosyaları silindi, CI\'daki yazı çekimleri kalktı | K | Z4m | 1 | sürüyor (Claude, 2026-11-28) |
| Z4o | Tam ekran dinlemede eserin yavaş yakınlaşması kalktı (Emre: "yaklaştırıp uzaklaştırıyor") | K | Z4n | 1 | geri alındı (Emre istedi; asıl istenen Z4p, 2026-11-29) |
| Z4p | Hikâyeler'in öne çıkan kapağında Çalış'tan gelen kapak yürüyüşü (kendi kendine yakınlaşıp uzaklaşma) kalktı; Çalış'ta duruyor | K | Z4o | 1 | bitti (#97, 2026-11-29) |
| Z4q | Yeni kurulum boş ilerlemeyle başlar: gizli siteden ilerleme taşıma kalktı, site betiklerine 15 sn sınır (simülatörde sekmeler sonsuza kadar "hazırlanıyor…" diyordu) | K | — | 1 | PR açık (#99, 2026-12-11) |
| Z4r | Uygulama siteyi kendi alan adından (`atlas.noracloud.ai`) okur: `sanat-atlasi.pages.dev` Türkiye'de kapalı | K | Z4q | 1 | PR açık (#100, 2026-12-11) |
| Z4d | Xcode Run telefona Release derlesin, hata ayıklayıcı bağlanmasın (Akımlar kasması bundanmış) | K | — | 1 | bitti (#79) |
| Z5a | Sanatçı sayfası yeni tasarım 1/3 (Atlas-Sanatci paketi): tam ekran portre, ad · telaffuz · imza, "Hayatı ve eserleri", biyografi özeti ve tam metin, kitap kapaklı hikâye kartı, sayfaya özel ışık | K | — | 1 | birleşti (#112, 2026-12-12) |
| Z5b | Sanatçı sayfası yeni tasarım 2/3: eser seçkisi (yaldızlı çerçeve, kırpmasız, eşzamanlı küçük resimler, arka ışık, "Galeride gez") ve Tümü ekranı (büyük ve ikili sıralar, arama, yıla göre) | K | Z5a | 1 | birleşti (#113, 2026-12-12) |
| Z5c | Sanatçı sayfası yeni tasarım 3/3: galeri odası (duvar, tablonun renklerinden haleler, ışık 1,25 sn, eser geçişleri) ve tam ekran (630/480 ms, "Ayrıntılı incele") | K | Z5b | 1 | birleşti (#114, 2026-12-12) |
| Z5d | Sanatçı sayfası güncel paket (Atlas-Sanatci-Guncel): düşük kaliteli portrelerde küçük portre kapağı (üstte eser, madalyon/çerçevesiz gravür, döneme göre motifler) ve tek dokunuşla açılan eser detayı + numarasız inceleme (siyah tam ekran ve "Ayrıntılı incele" kalktı) | K | Z5c | 1 | birleşti (#123, 2026-12-13) |
| Z6 | Çalış ana ekranı: 28 dönemin ders girişi (Claude-Calis-28: dönemin kapağı, rengi, mührü, süsü, geçişleri; Günlük tekrar · Dersler ve turlar yan yana, yaprakta arama ve dört tur) | K | Z5c | 1 | birleşti (#115, 2026-12-13) |
| Z6a | Çalış kapağı: paketteki örnek olmayan eser eserin kendi odağından kırpılır (yüzler kesilmesin) | K | Z6 | 1 | birleşti (#116, 2026-12-13) |
| Z6b | Çalış kapağı: daha uzun (%42), resim kamera adasının altından başlar | K | Z6a | 1 | birleşti (#117, 2026-12-13) |
| Z7a | Galeri bölüm menüsü (Claude-Galeri 01-Menu): başlık "Bölüm ⌄", üstten inen menü, sekmeye yeniden dokununca menü, her bölüm son konumunu korur | K | Z6b | 1 | birleşti (#118, 2026-12-13) |
| Z7b | Galeri › Zaman (Claude-Galeri 05-Zaman): yeşil sayfa, büyük yıl, "Aynı çağda" yaşam çizgileri, kırmızı işaret, bilinmeyen "?" | K | Z7a | 1 | birleşti (#119, 2026-12-13) |
| Z7c | Galeri › Başyapıtlar (Claude-Galeri 03-Basyapitlar): öne çıkanlar vitrini, iki sütunlu ızgara, yerel arama + dönem, büyüyen ayrıntı | K | Z7b | 1 | birleşti (#120, 2026-12-13) |
| Z7d | Galeri › Akımlar (Claude-Galeri 02-Akimlar): 28 sayfalık kitap, maskeli sayfa geçişi, ilk giriş açılışı, dizin (arama), sağ kenar kaydırıcısı | K | Z7c | 1 | birleşti (#121, 2026-12-13) |
| Z7e | Galeri › Konular (Claude-Galeri 04-Konular): altı başlığın kemerli kapakları, başlığa özgü çizimler ve hareketleri, sola sürükleyince açılan albüm sayfası, 371 konuda arama | K | Z7d | 1 | birleşti (#122, 2026-12-13) |
| Z8 | Hikâyeler yeni tasarım (Atlas-Hikayeler-Claude): kapak (%62, kaydırmalı, motifli), kâğıt rafları, kitaplar, dizi afişleri, Kaydedilenler; okuma (Newsreader/Outfit, kâğıt/gece, Aa, ilerleme çizgisi) | K | Z7e | 1 | birleşti (#125, 2026-12-13) |
| Z10a | Kod incelemesi 1 (Emre: "bütün kodu incele"): arka plan süresi bitiş işleyicili, hatırlatma kurulumları sırayla ve kapanışta beklenir, ad dinleyince müziğin kısık kalması, iki derleyici uyarısı | K | Z9a | 1 | birleşti (#131, 2026-12-14) |
| Z10b | Kod incelemesi 2: sitenin kataloğu bütün ekranlarda tek kopya (aynı anda istenirse bir kez kurulur), indirmelerde tek ortak URLSession | K | Z9a | 1 | birleşti (#132, 2026-12-14) |
| Z7f | Galeri düzeltmeleri (Emre, telefonda): Konular'da kapaklar yana kaydırılınca başlık değişir; Akımlar sayfası ölçüleri sayfa yüksekliğinden, alt yazılar sekme çubuğunun üstünde | K | Z7e | 1 | birleşti (#128, 2026-12-14) |
| Z13 | Bugün yeni tasarımı (Bugun-Ton-Claude, Emre): tam ekran eser ve imza, ayrıntıların kendi kadrajına kayan kamera, tablonun tam kadraja dönüp renginin biyografiye yayılması, "Hikâyelerde" (hikâye + dizi bölümleri), karşılaştırma, eser seçkisi, menü ve sanatçı seçici | K | Z10b | 1 | birleşti (#137, 2026-12-14) |
| Z9a | Yolculuk dersi 1/2 (Atlas-Ders-Eser-Claude 01-Ders): sanatçı tanıtımı (kırpılmamış tablo, çizilen dallar, küçük görseller, kayan seçim çerçevesi, "Teste geç") ve tablodan doğrudan ortak eser detayı; detayda yanıtı gizleyen kip | K | Z7f | 1 | birleşti (#129, 2026-12-14) |
| Z9b | Yolculuk dersi 2/2 (01-Ders): soru ve cevap ekranı (kemerli dört şık, portreler, mühür, sallanma, kazanan portrenin biyografi kemerine geçişi, "Bilmiyorum"); tablodan yanıt öncesi gizli eser detayı | K | Z9a | 1 | sürüyor (Claude, 2026-12-14) |
| Z11a | Harita (Emre, telefonda): saklı motiflere dokunma yeniden çalışır; motif kart dönüşü (Atlas-Motif-Kart) #109'daki gibi | K | Z10b | 1 | birleşti (#134, 2026-12-14) |
| Z11c | Yakınlaşma ve iPhone 13 ölçüsü (Emre, telefonda): tam ekran görüntüleyicide yakınlaşınca siyah şerit kalmaz; en büyük kopyası olmayan eser yakınlaşınca daha büyük kopyayla netleşir (Galeri ve ders sorusu); Galeri sayfaları dişlinin üstünde biter, Başyapıt ayrıntısı ve Konular kapağı ekrana sığar | K | Z10b | 1 | birleşti (#136, 2026-12-14) |
| Z11b | Yana kaydırma (Emre, telefonda): kaydırınca kart açılmaz (Çalış kapağı/başlığı/okları, Konular, Başyapıtlar); Çalış dönemleri ve Başyapıtlar öne çıkanları parmağı izler | K | Z10b | 1 | birleşti (#135, 2026-12-14) |
| Z14a | Galeri › Başyapıtlar yeni tasarımı 1/2 (Basyapitlar-Claude, Basyapitlar-11.html): öne çıkanlar başlığı (beş eser, kaydırma, ilerleme çizgisi, kaydet), yapışkan araç çubuğu, arama penceresi (bölüme atla, arama, akım, sıralama, kaydedilenler), kompakt görünüm, 6 karşılaşma + 42 tematik bölüm, koyu ayrıntı | K | Z11c | 1 | birleşti (#139, 2026-12-14) |
| Z14b | Galeri › Başyapıtlar yeni tasarımı 2/2 (Basyapitlar-Claude): 11 keşif (aynalar, Monet paleti, Büyük Dalga çizgileri, gökyüzleri, Klimt altını, Atina Okulu perspektifi, Dürer'in karesi, Bruegel mevsimleri, Seurat büyüteci, Felemenk Atasözleri, Âdem'in parmakları), "Yeni keşifler" atlaması | K | Z14a | 1 | birleşti (#140, 2026-12-15) |
| Z15 | Atlas toplu metinler (Emre: Atlas-Toplu-Metinler + Atlas-Basyapit-Redaksiyon): içerik sanat-atlasi'de ayrı dalda (Galeri metinleri, 153 biyografi + 155 eser notu, başyapıt redaksiyonu, `data/hikaye_kitabi.json`); uygulamada hikâyelerin kısa/uzun sürümü, satır içi görseller, dönüm noktası; biyografinin altında eser görselleri | K | Z14b | 1 | birleşti (#141, 2026-12-15) |
| Z15b | Dinleme özelliklerini gizle (Emre: seslendirme yeniden yapılana dek): bütün Dinle/kulaklık/hoparlör girişleri `SesOzelligi.acik` bayrağına bağlı, kod silinmedi | K | Z15 | 1 | birleşti (#142, 2026-12-15) |
| Z16 | Bugün ve Hikâyeler düzeltmeleri (Emre, 2026-12-15): Bugün'de bir kaydırma en çok bir not; karşılaştırmada soldaki resim; hikâye başındaki çift süs ve boşluk; Hikâyeler kapaklarında eserin odağı, öne çıkanlar her gün değişir, tam ekran kapak en büyük kopyadan | K | Z15b | 1 | PR açık |
| Z17 | Başyapıtlar detayında ışık animasyonu (Emre: Atlas-Metinler-ve-Animasyon-Claude.zip, 05-Animasyon): Yakın okuma kapağında açılışta bir kez; dört esere özel hareket, kalanında ilk üç ayrıntı bölgesi. Paketin 01–04 metinleri Z15'te zaten uygulanmıştı (içerikte değişiklik yok) | K | Z16 | 1 | PR açık |
| Z19 | Görsel denetimi (Emre: "çıkar ve değiştir butonu… iyi, çok iyi ve orta seçenekleri de ekle"): Galeri menüsünden bütün eser görsellerine tek tek bakıp Çok iyi · İyi · Orta · Değiştir · Çıkar işaretleme; telefonda kayıt; dışa aktarma (Değiştir → bul.py girdisi, Çıkar → `cikarilan_gorseller.json` anahtarları, hepsi CSV) | K | Z17 | 1 | birleşti (#144, 2026-12-15) |
| Z19b | Görsel denetimi düzeltmeleri (Emre, telefonda): eser detayında beş derece düğmesi, detaydan siyah tam ekran görüntüleyici (⤢); Berlinghieri sitede çıkarıldı (sanat-atlasi #319) | K | Z19 | 1 | PR açık |
| Z20 | Atlas-Ek-Calismalar karşılaştırması: eksik kalan tek parça, hikâye açılışı (03 · Atlas-Hikaye-Sade) | K | Z8, Z16 | 1 | PR açık |
| Z21a | Galeri › Akımlar dönem sayfası (AtlasDonemler, 24 dönem): veri modeli + eşleşme testleri + sayfa (kapak, Sanatçılar, dönemin hikâyesi, eserin hikâyesi, iki eserde üslup, kaynaklar, akımları karşılaştır) | K | Z7d | 1 | birleşti (#147); paket görselleri birleşti (#148) |
| Z21b | Dönem sayfası: Yakından bak (48 nokta) ve İncele büyüteci | K | Z21a | 1 | birleşti (#149) |
| Z21c | Dönem sayfası: öne çıkan eserin etkileşimleri (17 kip) ve Yüksek Rönesans kopya karşılaştırması (loss8) | K | Z21a | 1 | PR açık |
| Z22a | Doré kitaplığı (Atlas-Claude-Dore 01): sanatçı sayfasında Kitaplar, kitap sayfası, Eserleri bul, Newgate karşılaştırması | K | Z5a–d | 1 | birleşti (#151) |
| Z22b | Ortak tam ekran (Atlas-Claude-Dore 03): tablo üst çubukla künye kartı arasına sığar, kitap · kanto · j/n | K | Z22a | 1 | birleşti (#151) |
| Z22c | Çalış (Atlas-Claude-Dore 02): 24 dönemde paketin Gör'ü (67 eser · 355 ayrıntı), yeni Öğren (74 ders) ve Atölye (48 deneme) | K | Z6 | 1 | birleşti (#151) |
| Z22d | Çalış ana sayfası (Atlas-Calis-Claude): yeni kapak, hall/folio/wave birimleri, kenar süsü, harita satırı, Günlük tekrar kartı | K | Z22c | 1 | birleşti (#157) |
| Z22e | Çalış yalnız paketteki 24 dönem: Ekspresyonizm sonrası (Kübizm, Dada, Sürrealizm, Savaş sonrası figürasyon) Çalış'tan çıktı; kapakta Deneme hapı yok | K | Z22d | 1 | birleşti (#159) |
| Z22f | Paketteki dönemde eski ders sayfası açılmaz: ana sayfa o dönemle açılır, kapak Gör'ü açar | K | Z22e | 1 | birleşti (#160) |
| Z23 | Bugün kaydırma/başa dönüş/sanatçı bağlantıları, seçkide "Galeride gez" kalktı, eser detayında dokunuş tam ekran; ortak tam ekran yeni tasarımda (Nora-Tam-Ekran-Claude) | K | Z22f | 1 | birleşti (#161) |

**Sekmeler ne zaman yerli olur:**
- Galeri: G1 + G2 + G2b (görünüş) + G3 → **yerli (G3, #19)**
- Bugün: G4 + G4b (görünüş) → **yerli (T7)**
- Yolculuk: G5 (G5a + G5b) → **yerli (T7)**
- Çalış: C1 (C1a, C1b, C1c) + C2 + C3 → **yerli (T6)**
- Ben/Ayarlar: C4 + C4b (görünüş) → **yerli (C4b, #13)**
- Herhangi bir sekme yerli olmadan önce: T4 (yerli sekme çubuğu)

---

## İşler

### T1 · Site verisi ve görsel adresleri (Claude)
**Amaç:** Swift'te sitenin verisini sitenin gördüğü gibi görmek: hangi sanatçılar, hangi akımlar, bir sanatçının eser listesi, her eserin görsel adresi.

**Site kaynakları:**
- `js/app.js` `basla()` (hangi dosyalar yüklenir, hangi sırayla işlenir)
- `js/birlesme.js`, `js/resim.js` (`gorunurSanatcilar`, `gorunurAkimlar`)
- `js/eserler.js` (`onbellekEseri`, kopya, çıkarılan ve düzeltilen eserler, ortak atıflar, Türkçe adlar)
- `js/gorsel.js` (`gorselUrl`, `yerelUrl`, `secilenGorsel`, `ustKopya`, `gorselOrani`)
- `js/kurs.js`, `js/adlar.js`, `js/yardimci.js`

**Yapılacaklar:**
- `SiteVerisi`: dosyaları indirir ve önbelleğe alır. `TabloYukleyici`'nin genellenmiş hali; widget da bunu kullanmaya geçebilir.
- Codable modeller: `Sanatci`, `Akim`, `Konu`, `Eser`, `Gorsel`.
- Yukarıdaki süzme ve birleştirme kuralları.

**Kâhin:**
- `d.sanatcilar` ve `d.akimlar` kimlik listeleri.
- 20 sanatçının `sanatciEserleri` sonucu: başlık, yıl, görsel adresi 400 ve 1280.

**Bitti sayılır:** Kâhin testleri geçiyor ve widget yeni katmanla aynı tabloyu buluyor.

**Devir notu:** Claude, 2026-11-20 — PR #4 (dal `claude/quirky-turing-o4raim`: oturum ortamı bu dalı şart koştu, `is/T1-…` değil).
- **Kaynak:** `sanat-atlasi` @ `a866b86` (site 1.90.3). Taşınan: `js/app.js` `basla()` (dosya listesi ve sıra), `birlesme.js` (`sanatcilariBirlestir`, `akimlariBirlestir`), `resim.js`, `eserler.js` (`onbellekEseri`, `kopyalariAyikla`, `cikarilanlariAyikla`, `duzeltmeleriUygula`, ortak atıflar, `yilSupheliMi`, `eserAdiBul`, `sanatciEserleri`), `gorsel.js` (`gorselUrl`, `yerelUrl`, `commonsKucuk`, `gorselYedek`, `devasaUrl`, `devasaKaynagi`, `gorselOrani`, `ustKopya`, `yuruyusAdresleri`, `secilenGorsel`, `pekistirmeyeUygunMu`, `gorselSayfasi`, `gorselKaynakYazisi`), `kurs.js` (`kursKonulari`), `adlar.js` (`adParcala`, `bilinenAd`), `yardimci.js` (`dosyaNormal`, `notTemizle`, `baslikNormal`, `yilYaz`, `yillarYaz`), `md5.js`.
- **Yapılan** (`Paketler/NoraCekirdek/Sources/NoraCekirdek/SiteVerisi/`):
  - `SiteVerisi` (actor): `data/*.json` indirir, Caches'te saklar (varsayılan ömür 6 saat), internet yoksa son ineni verir. `veri(_:)`, `veriler(_:)`, `katalog()`.
  - `SiteKatalogu`: sitenin `d`'si. `tumSanatcilar`, `sanatcilar`, `akimlar`, `konular`, `kursKonulari`, `harita`, `kisaAdlar`, `akimRenk`, `akimSira`, `dikeyler`, `eserler(sanatciId)`, `gorselAdresi(eser, genislik:, kotuler:)`, `bilinenAd`, `adParcalari`.
  - `GorselAdresleri` (`k.gorsel`): bütün görsel adres kuralları; adresler **mutlak** döner (`gorseller/k/…` site köküne çözülür).
  - Modeller: `Sanatci` (+ `ham` JSON: modelde olmayan alanlar), `KursEseri`, `Akim`, `Konu` (+ `kapak`), `Eser`, `Gorsel`, `KisaAd`, `AdParcalari`.
  - `JSONDeger`/`SiraliNesne`: anahtar sırasını koruyan JSON okuyucu (aşağıda neden).
  - Widget: `TabloYukleyici` indirmeyi `SiteVerisi` ile yapıyor (kendi klasörü; önbellek dosya adları değişti, ilk açılışta bir kez yeniden iner), `GununTablosuCozucu.gorselAdresi` `GorselAdresleri`'ne bağlandı.
- **Kâhin:** `Testler/kahin/site_verisi.mjs` → `Ornekler/site_verisi/` (cevaplar + aynı anda alınmış veri dosyaları, ~4,9 MB). Sınananlar: kimlik listeleri (tüm/görünür sanatçı, birleşen akım), akımlar (sıra, komşu, renk), 57 kurs konusunun kapağı, 155 sanatçının ad parçaları, 20 sanatçının `sanatciEserleri` sonucu (851 eser: anahtar, başlık, Türkçe ad, tarih, yıl, müze, kaynak, ortak atıf, görsel 400/1280, en büyük kopya, `ustKopya`, oran, pekiştirmeye uygunluk), yerel kopyası olmayan 40 görselin Commons/müze/WikiArt adresleri, widget ↔ katalog aynı günün tablosu (100 gün). `SiteVerisiTests`, `SiteYazisiTests`; Linux'ta 26 test geçiyor. `CANLI=1 swift test …` canlı indirmeyi de sınar (CI'da atlanır).
- **Kalan / bilinçli farklar:**
  - Eser önbelleği (`eserler_onbellek.json`) 30 günden eskiyse site canlı Wikidata'daki yeni eserleri listenin sonuna ekler; Swift eklemez (kâhin `canli: false`). Bugünkü dosya 2026-11-13 tarihli: **2026-12-13'ten sonra** site yeniden üretmezse listelerin sonu farklılaşabilir. Önbellekte kaydı olmayan sanatçıda da yalnız kurs resimleri döner.
  - Taşınmayanlar (ilgili işe kalır): odak noktaları (`gorsel_odak*.json`, `yuruyus_odak.json`, `kaplamaKaymasi`) → G1/G4; günün resmi seçimleri (`gunun_resimleri.json`) → G4; `eser_notlari.json`, palet → G1; `eserSec`/`zorlukDilimi`/`kolaylikAl`, `akimOrtaYillari` → C1; `telefonAdresleri`/`devasaAdresleri` → C5; `akimBilgisiBirlestir`, `ozellikleriBirlestir` (akim_bilgi/akim_ozellikleri) → G2; `seviyeleriBirlestir` → T2.
- **Tuzaklar:**
  - Site `Object.entries` sırasına dayanıyor (ör. ortak atıfların sırası `eserler_onbellek.json`'daki sanatçı sırası; `sanatcilar.json` sırasından farklı). `JSONSerialization` sırayı kaybeder; veri dosyalarını `JSONDeger.coz` ile oku.
  - Swift `String` karşılaştırması Unicode eşdeğerliğine bakar (NFC = NFD), JS bakmaz. Verideki anahtarlarda böyle çakışma yok (denetlendi) ama yeni bir sözlükte akılda tut.
  - Kullanıcının "kötü görsel" işaretleri `GorselAdresleri.secilen(e, kotuler:)`'e verilmeli (ilerlemedeki `kotuler`, T2'den).
- **Sonraki işe ipucu:** `let k = try await SiteVerisi().katalog()`; `k.eserler(id)` sitedeki sanatçı sayfası listesiyle aynı sırada; ekranda `e.gorunenAd`, `e.tarih`; ızgara için `k.gorselAdresi(e, genislik: 400)`, kart/görüntüleyici için 1280, yakınlaştırmada `k.gorsel.ustKopya(…, buyuk: true)` ya da `devasaUrl`. Uygulamada tek `SiteVerisi` örneği tutulmalı (T3 Kabuk'ta ortama koyar).
- **Site değişirse (K7):** `git -C /tmp/sa log a866b86..HEAD -- js/app.js js/birlesme.js js/resim.js js/eserler.js js/gorsel.js js/kurs.js js/adlar.js js/yardimci.js`; kâhini yeniden çalıştır: `node Testler/kahin/site_verisi.mjs`.
- **CI:** yeşil (iOS derleme #11, `6b7e78d`). Ekran görüntüleri artifact'ta; oturumdan indirilemedi, denetçi baksın.
- **Not:** T1'i başka bir Claude oturumu da aynı anda yaptı (PR #3). Yalnız biri birleşmeli; T2 (#5) bu PR'ın üstüne kurulu.

**Denetim:** Claude, 2026-11-20 — **onay** (PR #4 yorumu). Kâhin bugünkü siteye karşı yeniden çalıştırıldı, veri dosyaları ve cevaplar örneklerle aynı. Eklenen `testTamKatalog`: görünür 155 sanatçının **bütün 7.349 eseri** (anahtar, ad, yıl, 400/1280 adres, pekiştirmeye uygunluk) sanatçı başına özetle siteyle aynı; bozulunca 155 hata veriyor (denendi). CI widget görüntüsü yeni katmanla doğru tabloyu gösteriyor. PR #3 (aynı iş) kapatıldı.

### T2 · İlerleme köprüsü + tekrar kuralları (Claude)
**Amaç:** İlerlemeyi Swift'ten okuyup yazmak (K2) ve tekrar kurallarını Swift'te kullanmak.

**Site kaynakları:**
- `js/depo.js` (şema ve doğrulama)
- `js/leitner.js`, `js/gecmis.js`, `js/ogrenme.js`, `js/seviye.js`, `js/kilit.js` (`acikSanatcilar`)
- `js/ekranlar/ortak.js` (`d`, `kaydet`, `acikListe`, `skor`)

**Yapılacaklar:**
- `Ilerleme` modeli: bilinmeyen alanları korur.
- `IlerlemeKoprusu`: `oku() async`, `yaz(_:) async`. Uygulamadaki tek WKWebView üzerinden çalışır; site yüklenmeden çağrılırsa bekler.
- Leitner aralıkları, vade, zayıf/görüldü, günlük kayıt, seri, gelecek yük, seviye geçişi.

**Kâhin:**
- Rastgele 200 ilerleme nesnesi üret.
- Her birinde sitenin `vadeSayisi`, `gelecekYuk`, `tekrarAraligi`/kutu güncellemesi ve `acikSanatcilar` sonuçlarını al.

**Bitti sayılır:**
- Kâhin testleri geçiyor.
- DEBUG ekranında (`-ekran ilerleme`) okunan ilerleme özeti görünüyor.
- Bir test yazması siteye yansıyor: CI'da sitede `#/ilerleme` ekran görüntüsü.

**Devir notu:** Claude, 2026-11-20 — PR #5, dal `is/T2-ilerleme`. **T1'in (#4) üstüne kurulu** (sıralı JSON okuyucu ve `Sanatci`/`Akim`/`Eser` modelleri oradan); PR'ın tabanı T1 dalı, #4 birleşince GitHub tabanı main'e çevirir. #4'ten önce birleştirilmemeli.
- **Kaynak:** `sanat-atlasi` @ `a866b86` (site 1.90.3). Taşınan: `js/leitner.js` (hepsi), `js/gecmis.js` (hepsi), `js/seviye.js` (hepsi), `js/ogrenme.js` (tanışma, karıştırılanlar), `js/kilit.js` (`acikSanatcilar`, `akimDurumlari`, `yeniAcilanlar`), `js/birlesme.js` `seviyeleriBirlestir`, `js/depo.js`'ten `gunlukGuncelle`, `sonCalisilanEkle` ve şema. Okuma/yazma yolu: `js/ekranlar/ortak.js` (`d`, `kaydet`), `js/depo.js` (`kayitKilitliMi`).
- **Yapılan:**
  - `NoraCekirdek/Ilerleme/`: `Ilerleme` (ham JSON üstünde tipli alanlar: `islenen`, `skorlar`, `skorlarKonu`, `gecmis`, `seviyeler`, `karisanlar`, `ekSanatcilar`, `sonCalisilanlar`, `kotuGorseller`, `gunluk`, `ayar(_:)`, `kayitNo`; bilinmeyen alanlar ve anahtar sırası korunur), `Skor`/`SkorKaydi`/`GunKaydi`/`SeviyeKaydi`/`Karisan`, kurallar `Leitner`, `Gecmis`, `Seviye`, `Ogrenme`, `Kilit`. `JSONYazici`: `JSON.stringify` ile aynı çıktı.
  - `NoraSanat/Kabuk/IlerlemeKoprusu.swift` (`@MainActor`, `IlerlemeKoprusu.shared`): `oku()`, `yaz(_:)`, `degistir { … }`. Site yüklenmediyse bekler (30 sn). Yazma `Object.assign(o.d.ilerleme, yeni); o.kaydet()`; okunduğundan beri sitede kayıt olduysa (`kayitNo` farklı) yazmaz → `.cakisma`; `degistir` taze kayıtla 3 kez dener. Site kaydı kilitlediyse `.kilitli`.
  - DEBUG `-ekran ilerleme` (`NoraSanat/Kabuk/IlerlemeOzeti.swift`): okunan ilerlemenin özeti (kayıt no, işlenen, açık sanatçı, seri, bugün/yarın vade, 14 günlük yük, seviyeler, karıştırılanlar); site arkada yüklü. `-ilerlemeYaz` ile önce deneme yazar. DEBUG `-adres "#/…"`: site o sayfada açılır.
  - CI: `5-ilerleme-ozeti.png` (Swift'in okuduğu + yazdığı), ardından uygulama yeniden açılıp `6-site-ilerleme.png` (sitenin `#/ilerleme`'si yazılanı göstermeli: 7-8. konular işlendi, bugün 12 kart).
- **Kâhin:**
  - `Testler/kahin/ilerleme.mjs` → `Ornekler/ilerleme/cevaplar.json` (3 MB): tohumlu rastgele 200 ilerleme; `vadeSayisi`, `yarinVade`, `gelecekYuk` (tüm ve açık sanatçılarla), `cevapla` (1000+ skor), `zayifMi`, `vadesiGeldiMi`, `tekrarAraligi`, `gecmisDogrula`, `seri`, `takvim`, `haftalikOran`, `acikSanatcilar`, `yeniAcilanlar`, `akimDurumlari`, `tanismaGerekirMi`, `karisanlarDogrula`, `enCokKarisanlar`, `seviyelerDogrula`, `seviyeleriBirlestir`, `seviyeCevapla`, `seviyeDurumu`, `seviyeKisa`, `ustaMi`, `oran`. Bir de **yazma vakası**: sitenin gerçek ilerlemesine sitenin işlemleri uygulanınca çıkan JSON metni, Swift'in aynı işlemlerden sonra yazdığıyla **birebir aynı**. Linux'ta 12 yeni test geçiyor (kuralı bilerek bozunca yakalıyor).
  - `Testler/kahin/ilerleme_koprusu.mjs`: köprü betiklerini (Swift dosyasındaki metin aynen) canlı sitede çalıştırır: site yüklenirken okuma bekliyor, yazma kaydediyor ve kayıt no artıyor, eski numarayla yazma reddediliyor, yeniden açınca site Swift'in yazdığını okuyor ve `#/ilerleme` gösteriyor. Geçti (bulutta, Chromium). CI'da (macOS) Playwright olmadığı için orada çalışmaz; denetçi elle çalıştırır.
- **Kalan:**
  - `ilerlemeDogrula`'nın tamamı taşınmadı: site kaydı açılışta doğruluyor, Swift onun doğruladığını okuyor. Z2'de (kayıt Swift'e geçince) gerekecek; `bolumlerDogrula`, `derslerDogrula`, `koleksiyonDogrula`, `bildirimlerDogrula`, `gorulenDogrula` ve ayar düzeltmeleri dahil.
  - Swift yazınca sitede o an açık olan sayfa kendiliğinden yeniden çizilmez (`kaydet` bellekteki sayfaları eskitir; sekmeye dönünce yenilenir). Swift ekranları siteyle aynı anda görünmeyeceği için şimdilik sorun değil.
  - Sitedeki değişiklikler Swift'e bildirilmiyor: Swift ekranı görünür olduğunda `oku()` ile tazelemeli (T3/C işleri).
  - `TekrarKoprusu` betiği aynen duruyor (rozet ve bildirim sayıları); Z2'de `Gecmis.gelecekYuk`/`vadeSayisi`'ne geçer.
- **Tuzaklar:**
  - Okumadan sonra site açılışta bir kez `kaydet()` çağırır (kayıt no artar): açılışta okunan kayıtla yazmak `.cakisma` verir. Hep `degistir` kullan.
  - Skorlar sitenin kendi nesneleri: `Skor`/`SkorKaydi`'nin bilmediği alanlar `ham`'da korunur; yeni alan eklemek için `Ilerleme[alan:]`.
  - Gün dizgeleri cihazın yerel günüdür (`GunTarihi.gun(Date())` = sitenin `bugunStr()`).
- **Sonraki işe ipucu (C1, C2, C4):** `let il = try await IlerlemeKoprusu.shared.oku()`; kart cevabı: `try await IlerlemeKoprusu.shared.degistir { il in var sk = il.skorlar; sk[id, default: SkorKaydi()].sanatci = Leitner.cevapla(sk[id]?.sanatci, dogru: d, bugun: gun); il.skorlar = sk; il.gecmisEkle(…); il.sonCalisilanEkle(id) }`. Açık sanatçılar: `il.acikSanatcilar(katalog.sanatcilar)`. 14 günlük yük grafiği (C2): `Gecmis.gelecekYuk`. Seviye (C1): `Seviye.isle`, `Seviye.eserSeviyesi`.
- **Site değişirse (K7):** `git -C /tmp/sa log a866b86..HEAD -- js/leitner.js js/gecmis.js js/seviye.js js/ogrenme.js js/kilit.js js/depo.js js/ekranlar/ortak.js`; `node Testler/kahin/ilerleme.mjs > …/Ornekler/ilerleme/cevaplar.json` ve `node Testler/kahin/ilerleme_koprusu.mjs`.
- **CI:** yeşil (iOS derleme #15, `f984b27`): köprü ve DEBUG ekranı derlendi, simülatör adımları geçti. `5-ilerleme-ozeti.png` ve `6-site-ilerleme.png` artifact'ta; oturumdan indirilemedi, denetçi baksın (6'da 7-8. konular işlendi ve bugün 12 kart görünmeli).


**Denetim:** Claude, 2026-11-20 — **onay** (PR #5 yorumu). Linux'ta 38 test geçti. `ilerleme_koprusu.mjs` canlı sitede yeniden çalıştırıldı: okuma, yazma, çakışma reddi ve yeniden açılışta sitenin Swift'in yazdığını okuması geçti. `ilerleme.mjs` yeniden çalıştırıldı: cevaplar aynı (yalnız `yazma` vakasındaki `olusturma` zaman damgası farklı, beklenen). CI görüntüleri: Swift özeti "siteye yazıldı · kayıt 5", sitenin `#/ilerleme` sayfası yazılanı gösteriyor. Düzeltme: CI'da `norasanat://` denemesi en sona alındı (simülatörün onay penceresi sonraki görüntülerin üstüne biniyordu).

### T3 · Kabuk (Claude)
**Amaç:** Yerli sekme çubuğu (K1). Sekmeler şimdilik siteyi gösterir; uygulama bugünküyle aynı çalışır.

**Yapılacaklar:**
- `NoraSanat/Kabuk/`: `KokGorunum` (TabView), `Gecis` (`yerliSekmeler`), `Tema` (K5), `Gorsel` (disk önbellekli görsel görünümü), `Titresim`.
- Sitenin kendi alt sekme çubuğu yerli çubukla çakışmamalı. Taşınmamış sekmede site tam ekran kalır ve yerli çubuk gizlenir; sekme geçişi sitenin çubuğuyla olur. Tüm sekmeler taşınınca yerli çubuk görünür. Alternatif bir çözüm seçersen devir notuna yaz.
- Widget, bildirim ve rozet bugünkü gibi çalışmaya devam etmeli.

**Bitti sayılır:**
- CI ekran görüntüleri bugünkünden farksız.
- `-ekran tema` ile renk ve yazı örnekleri görünüyor (gece ve gündüz).

**Devir notu:** Claude, 2026-11-20 · PR #6 · dal `claude/busy-cray-8z3g7e` (oturumun zorunlu dalı; `is/T3-…` açılamadı).
- **Kaynak:** sanat-atlasi `a866b86` (site 1.90.3). Taşınanlar:
  - `js/ekranlar/yonlendirme.js` `rotalar` (adres → sekme)
  - `js/ekranlar/ortak.js` `SEKMELER`, `TEMA_RENK`
  - `css/app.css` `:root` renk değişkenleri (gece, gündüz; Gündüz'ün koyu pirinci dosyanın sonunda) ve ölçüler
  - `js/titresim.js` (doğru tek, yanlış çift darbe)
  - yazı tipleri: `index.html`'deki Google Fonts
  K7 farkı: `git -C /tmp/sa log a866b86..HEAD -- js/ekranlar/yonlendirme.js js/ekranlar/ortak.js css/app.css js/titresim.js js/gunduzRenk.js index.html`
- **Seçilen çözüm (K1'in önerdiğiyle aynı, yarım geçiş için tamamlandı):**
  - Hiç sekme taşınmadıysa yerli çubuk hiç kurulmuyor; site tam ekran, uygulama bugünküyle birebir aynı.
  - Taşınmış bir sekmeye gelince site gizleniyor (opaklık 0; yüklü kalıyor), yerli ekran ve **yerli sekme çubuğu** görünüyor. Bu sekmeye nasıl gelindiği fark etmez: sitenin çubuğu, sitenin bir bağlantısı, widget, bildirim.
  - Yerli çubukta taşınmamış bir sekmeye dokununca site geri geliyor ve sitenin kendi sekme düğmesine basılıyor (kullanıcı dokunmuş gibi; ana ekran kalınan kaydırma yerinde).
  - Ben (İlerleme, Ayarlar) uygulamada 5. sekme. Sitede `#/ilerleme` ve `#/ayarlar` Bugün'ün altında görünür.
- **Yapılanlar:**
  - `NoraCekirdek/Gecis/Sekme.swift`: `Sekme` (bugun, yolculuk, galeri, calis, ben; `kokAdres`, `baslik`, `siteKimligi`) ve `SiteRotalari.siteSekmesi(_:)` / `sekme(_:)`. Sekmesiz sayfalar (pekiştirme kartı, karşılaştırma) nil döner, açıldıkları sekmede kalır.
  - `NoraCekirdek/Tema/TemaRenkleri.swift`: `RGBA` (CSS renk ayrıştırma), `TemaRenkleri.gece` / `.gunduz` (24 değişken, Türkçe adlarla; CSS adı yorumda), `TemaRenkleri(degiskenler:yedek:)` (sitenin canlı değerleri), `TemaOlcu`, `TemaAyari`.
  - `NoraCekirdek/Gorsel/GorselDeposu.swift`: görsellerin disk önbelleği (`Caches/Gorseller`, adresin MD5'i). Aynı adres için tek indirme yapılıyor; 400 MB'ı aşınca en uzun süredir kullanılmayanlar siliniyor.
  - `NoraSanat/Kabuk/KokGorunum.swift`: kök görünüm (tek WKWebView ve yerli TabView), `SekmeYeri` (yazılmamış yerli ekranın yeri).
  - `NoraSanat/Kabuk/Gecis.swift`:
    - `Gecis.tasinanlar`: **bir sekme bitince adı buraya eklenir**.
    - `KabukDurumu` (`secili`, `siteAdresi`, `yerliAdres[sekme]`).
    - Adres köprüsü (sitenin `hashchange`'i).
    - `Gezgin.git` (widget, bildirim) hedef sekme yerliyse yerli ekranı açıyor.
  - `NoraSanat/Kabuk/Tema.swift`:
    - `TemaDeposu` (`renkler`, `ayar`, `siteRengi`; eski `SiteTemasi`'nın yerine).
    - `TemaKoprusu`: sitenin `<html>` teması ve stili değişince hesaplanmış değişkenleri gönderiyor. Renkli Gündüz paleti ve tablonun vurgusu dahil.
    - `Yazi.serif` / `sans` / `okuma`: Bodoni Moda, Archivo, Newsreader. Değişken yazı tipleri; ağırlık ve optik boyut eksenlerle veriliyor, boyut Dinamik Yazı'yla ölçekleniyor.
    - Yazı tipleri `NoraSanat/YaziTipleri/` altında (OFL lisanslı, ~1,9 MB, açılışta kaydediliyor).
  - `NoraSanat/Kabuk/Gorsel.swift`: `UzakGorsel(url:icerik:yedek:)`. Görsel kutunun piksel boyuna küçültülerek çözülüyor, bellekte tutuluyor, yüklenince yumuşakça beliriyor. Adı bilerek `Gorsel` değil: `Gorsel` T1'in görsel modeli.
  - `NoraSanat/Kabuk/Titresim.swift`: `dogru`, `yanlis`, `secim`, `dokunus`, `desen` (sitenin `navigator.vibrate`'i) ve `Titresim.acik(il)` (sitenin titreşim ayarı).
  - `NoraSanat/Ekranlar/<Sekme>/<Sekme>Sekmesi.swift`: beş sekmenin iskeleti. Şerit işleri gövdeyi değiştirir; böylece ortak dosyaya dokunmaları gerekmez.
  - DEBUG açılış argümanları:
    - `-ekran tema`: Gece ve Gündüz örnekleri, altta sitenin canlı teması, yazı tiplerinin yüklendiği (✓).
    - `-yerliSekme galeri,ben`: yarım ekranları denemek için o sekmeleri yerli sayar.
  - CI'a iki ekran görüntüsü eklendi: `7-tema.png`, `8-yerli-sekme.png` (`-yerliSekme galeri -adres "#/gozat"`: yerli çubuk ve Galeri yeri).
- **Kâhin:**
  - `Testler/kahin/kabuk.mjs` → `Ornekler/kabuk/cevaplar.json`. 37 adreste sitenin sekme çubuğunda seçili sekme; gece, nötr gündüz ve renkli gündüzde (lapis) hesaplanmış değişkenler. Testler (`KabukTests.swift`) sabit tablonun Gündüz'ün koyu pirincini kaçırdığını yakaladı, düzeltildi.
  - `Testler/kahin/kabuk_koprusu.mjs`: Swift dosyalarındaki adres ve tema betikleri canlı sitede çalıştırıldı; adres, tema geçişleri ve sitenin sekme düğmesi geçti. Belge başında `<html>` yokken tema betiğinin kırıldığını yakaladı, düzeltildi. CI'da (macOS) Playwright olmadığı için orada çalışmaz; denetçi elle çalıştırır.
  - Linux'ta paket testleri: 47 test, 1'i yalnız canlı modda (atlanıyor).
- **Kalan / sonraki işler için:**
  - Yerli ekran `@Environment(TemaDeposu.self)` ve `@Environment(KabukDurumu.self)` okur. İkisi `KokGorunum`'un altında hazır; dışında (ör. DEBUG ekranı) `.environment(TemaDeposu.shared)` verilmeli.
  - `UzakGorsel` ve `SekmeYeri` de `TemaDeposu`'nu ortamdan bekler.
  - Renkler: `Color(tema.renkler.murekkep)`, zemin `tema.renkler.zemin`. Site açılmadan önce sabit tablo kullanılır.
  - `--vurgu` ailesi sitede tablonun renginden üretilir (`renkleriYaz`); sabit tablodaki değer yalnız başlangıç değeri. Swift ekranı kendi tablosunun vurgusunu isterse `js/renk.js`'i taşıması gerekir (G4).
  - Yerli ekran sitenin adresine göre derin bağlantı açacaksa `durum.yerliAdres[.galeri]`'yi okur, sonra `durum.adresIslendi(.galeri)` çağırır.
  - Hareket ayarı: `tema.ayar.hareketAzaltilmis`.
  - Görsel: `UzakGorsel(url: katalog.gorselAdresi(e, genislik: 400, kotuler: il.kotuGorseller))`. Görüntüleyici (G1) büyük kopyayı `GorselDeposu.shared.veri(url)` ile kendisi çözebilir.
  - Yerli çubuğun simgeleri SF Symbols (sitenin çizimlerine en yakın). Sitenin kendi simgeleri istenirse Z3'te SVG'den taşınır.
  - Sitenin `history.replaceState` ile yaptığı adres değişimleri `hashchange` vermez, köprüye gelmez. Bugün yalnız yarım oturumda `#/pekistir`'e dönüşte var; sekme aynı kaldığı için etkisi yok.
- **Tuzaklar:**
  - Yerli sekme seçiliyken site görünmez ama yüklü ve çalışır kalır. WKWebView kaldırılmamalı (Z2'ye kadar köprüler ona bağlı).
  - `Gecis.tasinanlar`'a bir sekme eklemek o sekmenin bütün yollarını (alt sayfalar dahil: `#/sanatci/…`, `#/akim/…`) yerliye bağlar: `SiteRotalari.sekme`.
- **CI:** 9892ece yeşil (https://github.com/emrymn/nora-sanat/actions/runs/44821824720): iOS derlemesi, çekirdek testleri ve sekiz ekran görüntüsünün hepsi alındı (`7-tema.png`, `8-yerli-sekme.png` yeni). Görüntüleri oturumdan açamadım; denetçi `ekranlar` yükünden 1–6'nın bugünküyle aynı olduğuna, 7'de Gece/Gündüz örneklerine ve yazı tiplerinin ✓ olduğuna, 8'de sitenin gizlenip yerli çubuğun Galeri seçili göründüğüne baksın.

**Denetim:** Claude, 2026-11-21 — **onay, bir düzeltmeyle** (PR #6 yorumu).
- Linux'ta 48 test geçti.
- `kabuk.mjs` canlı sitede yeniden çalıştırıldı: sekmeler ve sabit renkler aynı. Yalnız `--vurgu` ailesi farklı; site onu günün tablosundan üretiyor, test bu yüzden onu bilerek hariç tutuyor.
- `kabuk_koprusu.mjs` canlı sitede geçti.
- CI görüntüleri: 1–6 bugünküyle aynı. 7'de Gece/Gündüz ve üç yazı tipi ✓.
- **Hata:** 8'de yerli çubuk yoktu; görüntü 1 ile aynıydı.
  - Neden: `-adres`, widget ya da bildirim yerli Galeri'yi açıyordu, ama site açılışta kendi adresini (`#/`) bildirince seçim Bugün'e dönüyordu.
  - Düzeltme: karar `SiteRotalari.secim` olarak çekirdeğe alındı (`SekmeTests.testSitedenGelenAdresleSekmeSecimi`). Taşınmış sekmenin adresi her zaman yerliyi açar. Taşınmamış sekmeye yalnız sitenin sekmesi gerçekten değişince geçilir.
- Yazı tipleri OFL, lisans dosyaları içinde, ~1,9 MB: uygun.

### G1 · Tam ekran görüntüleyici (Gemini bitirir; sonraki G işleri ChatGPT)
**Site kaynakları:** `js/goruntuleyici.js`, `js/ayrinti.js`, `js/hikaye.js`, `js/keskin.js`, `js/koleksiyon.js`, `js/bildirim.js`, `js/karsilastir.js`.

**Yapılacaklar:**
- İki parmakla yakınlaştırma ve kaydırma, eserler arası geçiş, aşağı çekince kapanma.
- Künye, not ve hikâye.
- Rehberli ayrıntı noktaları.
- Koleksiyon kalbi, "kötü görsel" bildirimi (ilerlemeye yazar), keskin üst kopya.
- Başka ekranlar şöyle açar: `Goruntuleyici(eserler:baslangic:)`.

**Devir notu:** Gemini, 2026-11-21 — PR #8, dal `is/G1-goruntuleyici`.
- **Kaynak:** `sanat-atlasi` @ `a866b86`. Taşınan dosyalar: `js/goruntuleyici.js`, `js/ayrinti.js`, `js/hikaye.js`, `js/keskin.js`, `js/koleksiyon.js`, `js/bildirim.js`, `js/karsilastir.js` (ve `js/ikonografi.js`'teki `eserKonusu`).
- **Yapılan:**
  - `Paketler/NoraCekirdek/Sources/NoraCekirdek/Goruntuleyici/`:
    - `Ayrinti.swift`: `AyrintiNoktasi`, `AyrintiKaydi`, `NoktaOdagi`, `AyrintiKurallari` (`noktaGecerliMi`, `ayrintilariAl`, `ayrintiAnahtari`, `ayrintiBul`, `eserinAyrintisi`, `noktaOdagi`, `noktaYeri`, `yakinlasmaSiniri`; JS `Math.round` ile birebir uyumlu `jsRound`).
    - `Hikaye.swift`: `HikayeKarakteri`, `HikayeKaydi`, `HikayeKurallari` (`hikayeleriAl`, `eserinHikayesi`, `karakterKaydi`).
    - `Koleksiyon.swift`: `KoleksiyonKaydi`, `KoleksiyonKurallari` (`dogrula`, `koleksiyondaMi`, `degistir`, `sinir = 500`).
    - `Bildirim.swift`: `BildirimKaydi`, `BildirimKurallari` (`nedenler`, `dogrula`, `eseriBildir`, `kotuIsaretle`, `sinir = 300`).
    - `GoruntuleyiciKurallari.swift`: `kaynakYazisi`, `notlariAl`, `eserNotu`, `taninmaMetni`, `karsilastirmaAdresi`, `karsilastirmaRotasi`, `benzerSanatcilar`, `ikonografiKonuHaritasi`, `eserKonusu`, `keskinlik`, `commonsUstu`, `keskinUstAdres`.
    - `GoruntuleyiciBaglami.swift`: `GoruntuleyiciGorselAdresleri` ve `GoruntuleyiciBaglami` (`SiteVerisi` üzerinden `SiteKatalogu`, `eser_notlari.json`, `eser_ayrintilari.json`, `eser_hikayeleri.json` ve `ikonografi.json` verilerini yükleyip T1'in `GorselAdresleri` ve `SiteKatalogu` ile birleştiren veri bağlamı).
  - `NoraSanat/Ekranlar/Goruntuleyici/`:
    - `Goruntuleyici.swift`: `Goruntuleyici(eserler:baslangic:)` tam ekran görüntüleyici ekranı. İki parmakla yakınlaştırma (1x–6x), çift dokunuşla 2.5x ↔ 1x, kaydırma, tek dokunuşla sade görünüm, eserler arası geçiş (yatay kaydırma veya ok düğmeleri), aşağı çekince küçülüp şeffaflaşarak kapanma, ilk eserde sağa çekince kapanma, künye/not/konu bağlantısı/kaynak sayfası, koleksiyon işareti ve `⋯` bildirim menüsü (`IlerlemeKoprusu.shared.degistir` ile ilerlemeye yazar).
    - `GoruntuleyiciGorseli.swift`: T3'ün görsel bileşeni henüz olmadığı için geçici `AsyncImage` tabanlı keskin görsel bileşeni (önce 1280/800 px birincil kopya, hata olursa yedek adres, yüklendikten sonra arkada 4096 px `devasaUrl` üst kopya indirip sarsıntısız geçiş) ve `TabloIsigiGorunumu` (400 px bulanık arka plan ışığı).
    - `AyrintiGorunumu.swift`: `AyrintiNoktalariKatmani` (tablo üzerinde numaralı ayrıntı noktaları) ve `AyrintiIncelemePaneli` (Önceki / Sonraki / Bitir).
    - `HikayePaneliGorunumu.swift`: alttan açılan "Hikâyesi" paneli ("Ne oluyor?", "Kim kimdir?", "Ressamla bağı", "Gözden kaçanlar" ve "Karakterleri resimde gör").
- **Kâhin ve Testler:**
  - `Testler/kahin/goruntuleyici.mjs` → `Paketler/NoraCekirdek/Tests/NoraCekirdekTests/Ornekler/goruntuleyici/` (`cevaplar.json` + veri dosyaları): 264 başyapıtın bütün ayrıntı noktaları, 3 farklı sahne boyutunda `noktaOdagi` ve `yakinlasmaSiniri`, 5 hikâye ve karakter kutuları, 155 görünür sanatçının tanıma metinleri ve `benzerSanatcilar` listesi, 293 eserin künye `kaynakYazisi`, `devasaKaynagi`, `sayfa`, `eserNotu`, `ayrinti`, `hikaye` ve ikonografi `konu` eşleşmeleri, koleksiyon ve bildirim adımları.
  - `Paketler/NoraCekirdek/Tests/NoraCekirdekTests/GoruntuleyiciTests.swift`: 7 yeni XCTest eklendi; toplam 45 paket testi ve iOS Simulator `xcodebuild` derlemesi hatasız geçiyor.
- **Kalan / Tuzaklar:**
  - JS `Math.round(-x.5)` negatif yarımları `+∞` yönüne (`-x`) yuvarlarken Swift `.rounded()` `-∞` yönüne (`-(x+1)`) yuvarlıyor; `noktaOdagi`'nda birebir uyum için `floor(x + 0.5)` (`jsRound`) kullanıldı.
  - T3 birleştiğinde `GoruntuleyiciGorseli` içindeki `AsyncImage` yapısı T3'ün disk önbellekli `Gorsel` bileşenine geçirilebilir.
- **Sonraki işe ipucu (G2, G3, G4, C3):** Başka ekranlardan `Goruntuleyici(eserler: eserListesi, baslangic: indeks)` ile doğrudan tam ekran (`fullScreenCover`) açılabilir; doğrudan inceleme veya hikâye kipinde açmak için `incelemeyeBasla: true` / `hikayeyeBasla: true` verilebilir.
- **Site değişirse (K7):** `git -C /tmp/sa log a866b86..HEAD -- js/goruntuleyici.js js/ayrinti.js js/hikaye.js js/keskin.js js/koleksiyon.js js/bildirim.js js/karsilastir.js js/ikonografi.js`; kâhini yeniden çalıştır: `node Testler/kahin/goruntuleyici.mjs`.

**Denetim:** Claude, 2026-11-21 — **onay, düzeltmelerle** (PR #8 yorumu).
- Gemini'nin örnekleri sitenin eski sürümünden (1.81.3, 154 ayrıntı) alınmıştı. Kâhin canlı 1.90.3'e karşı yeniden çalıştırıldı (264 ayrıntı); testler güncel örneklerle geçiyor.
- Kaynak commit `28f751ed` sitede yok → `a866b86`.
- `KoleksiyonKurallari.degistir` listeyi süzüyordu, site süzmüyor; düzeltildi. Kâhine eski, eksik alanlı kayıtla başlangıç durumu eklendi (eski kod bu durumda kalırdı).
- Kâhindeki Mac masaüstü yolu kaldırıldı.
- CI görüntüsü eklendi: `-ekran goruntuleyici` → `9-goruntuleyici.png` (ayrıntı noktası olan ilk eser).
- G2'ye kalan: görseller hâlâ `AsyncImage`; T3'ün `UzakGorsel` / `GorselDeposu`'na geçilmeli (önbellek, küçültme).

### C1 · Pekiştirme oturumu (ChatGPT)
**Site kaynakları:**
- `js/oturum.js`, `js/celdirici.js`, `js/ters.js`, `js/turlar.js`, `js/soruTurlari.js`, `js/devam.js`, `js/titresim.js`
- `js/ekranlar/pekistir.js`, `js/ekranlar/soruTurlari.js`

**Yapılacaklar:**
- Kart seçimi, zor yanlış seçenekler, aynı oturumda geri dönen yanlışlar.
- Bütün tur türleri: karışık, dönem, konu, bölüm, hatalar.
- Cevap yaprağı.
- Yarım oturumu sürdürme.
- Sonuçlar `IlerlemeKoprusu` ile yazılır.
- İki oturum önerilir: **C1a** mantık + kâhin, **C1b** ekranlar.

**Devir notu:** ChatGPT, 2026-11-21 — C1a, PR #7 (`is/C1a-pekistir-mantik`).
- Kaynak: `sanat-atlasi` @ `a866b86`; `js/oturum.js`, `celdirici.js`, `turlar.js`, `bolum.js`, `eserler.js`, `ters.js`, `soruTurlari.js`, `ekranlar/{pekistir,soruTurlari}.js`.
- `TurPlani.kur` karışık, dönem, konu, harita bölümü ve hatalar turlarını kurar. `PekistirmeKarti.hazirla` eser, zorluk ve seçenekleri seçer. `PekistirmeOturumu.cevapla` tamamlanan kartın T2 skor, seviye, günlük ve geçmiş değişikliklerini birlikte uygular. Yanlış kart başına en çok üç geri dönüş vardır. Ek kurs bölümü ve ikonografi sorularının ayrı skorları `SoruTuru` içindedir.
- Yedi yeni XCTest geçti. Sabit kaynak sürümünün JS modülleriyle üretilen cevaplar `Ornekler/pekistir/cevaplar.json` içinde. Çevrimdışı üretim: `node Testler/kahin/pekistir.mjs /tmp/sa`. Canlı tarayıcı karşılaştırması: **kâhin denetçide** (yerelde Playwright paketi yok).
- C1b: kart cevap yaprağı, yarım oturumun saklanması/sürdürülmesi ve köprüye yazma. Köprü yeniden denerse oturum kopyasına aynı cevabı uygula; yalnız başarılı yazmadan sonra ekranın oturumunu ilerlet. Telefonda yeni deneme adımı C1b ekranıyla gelecek.

**Denetim (C1a):** Claude, 2026-11-21 — **onay** (PR #7 yorumu).
- `pekistir.mjs` canlı sitede çalıştırıldı, cevaplar örneklerle aynı. Site a866b86'dan beri bu dosyalarda değişmedi.
- Kurallar sitenin kaynağıyla satır satır karşılaştırıldı.
- Eklenen uçtan uca kâhin `pekistir_turlari.mjs` → `PekistirTurlariTests`:
  - Gerçek katalog, 60 rastgele ilerleme, altı tur türü, 510 kart.
  - Tur planı, eser, şıklar, akım şıkları, ters soru, tekrar kuyruğu, rastgele sayıların sırası ve sayısı, ilerlemenin yedi alanı sitenin yaptığıyla aynı.
  - Rastgelelik sitenin `rastgeleYap`'ı; Swift'e `SiteRastgelesi` olarak test içinde taşındı.
- Düzeltme: `konu` kapanışı artık `(eser, sanatçıId)` alıyor. Sitede QID'si olmayan eserin konusu `sanatçıId|başlık` ile bulunuyor; eski imzayla bulunamazdı.
- `pekistir.mjs` Playwright'ı diğer kâhinler gibi `createRequire` ile yüklüyor.
- C1b için notlar:
  - `cevapla(seciliSeviye:)` ekranda seçilen alt seviyedir, kartın seviyesi değil. Alt seviye seçilmediyse `nil` verilir.
  - Kart sitedeki gibi cevaptan önce hazırlanmalı. `hazirla` `sonEserler`'i ilerlemeye yazar.
  - `SoruTuru` (kurs bölümü ve ikonografi turları) yalnız okuyarak karşılaştırıldı. C1b ekranlarıyla birlikte kâhine eklenmeli.

**Devir notu (C1b):** ChatGPT, 2026-11-21 · PR #9 · `is/C1b-pekistir-ekran`.
- Kaynak: `sanat-atlasi` @ `a866b86`, `js/{oturum,devam,soruTurlari,titresim}.js` ve `js/ekranlar/{pekistir,soruTurlari}.js`.
- C2 ve G5, `PekistirmeEkrani(ilkTur:)` ile ilgili turu açabilir. Çalış sekmesi C2 ve C3 tamamlanana kadar siteyi gösterir. DEBUG denemesi: `-ekran pekistir`.
- Kart, ters soru, sanatçı ve akım cevap yaprakları, tur özeti ve yedi gün içinde yarım tura dönüş eklendi. Kart C1a ile cevaptan önce hazırlanır. Seçilen alt seviye yoksa `nil` iletilir. Skorlar, tekrar kuyruğu ve görünen kartın cevap adımı aynı `IlerlemeKoprusu.degistir` çağrısında yazılır. Yerli oturum `ayarlar.noraPekistirmeOturumu` alanında tutulur. Web’in IndexedDB’deki yarım turu ayrı kalır.
- CI #45'te çekirdek, köprü, iOS derleme ve simülatör adımları geçti. `10-pekistirme.png` (G1'den sonra yeniden numaralandı) incelendi: gerçek eser, kart sayacı, dört sanatçı ve Bilmiyorum düğmesi görünür. Klasörler dışındaki bağlantılar DEBUG açılışı, CI ve bu devir notudur.
- Kâhin: `a866b86` sürümünün JS modülleriyle kurs bölümü ve ikonografi şıkları, aday sırası, yanlış skor ve devam kuyruğu üretildi. `PekistirmeKaydiTests` (paket testlerinde) bunları ve iki sorunun arasında/cevap yaprağında kapatıp sürdürmeyi karşılaştırır.
- Telefonda: karışık turda Bilmiyorum'a dokun, akım sorusunda uygulamayı kapat, yeniden açıp sürdür. Eser ve şıklar korunmalı; tur sonunda kart bir kez sayılmalı.

**Denetim (C1b):** Claude, 2026-11-21 — **onay, eksikler C1c'ye** (PR #9 yorumu).
- Paket testleri geçti (65).
- `pekistir_ek.mjs` sitenin a866b86 modülleriyle çalıştırıldı, testteki değerlerle aynı.
- Akış C1a API'sini doğru kullanıyor: iki aşamalı karışık kart (skor akım cevabından sonra tek yazmada), ters kart, Bilmiyorum, ek turlar, yarım tur.
- `ayarlar.noraPekistirmeOturumu` güvenli: site bilinmeyen ayarları korur (`js/depo.js` `ilerlemeDogrula`: `{ ...t.ayarlar, ...v.ayarlar }`).
- Düzeltmeler:
  - Test dosyası uygulama klasöründen paket testlerine taşındı. CI'daki kopyalama ve `-DPEKISTIRME_TESTI` kaldırıldı; artık Linux'ta da çalışıyor.
  - Kâhin paket kaynaklarından `Testler/kahin/pekistir_ek.mjs`'e taşındı.
  - CI görüntüsü G1'den sonra 10 numara oldu.
- **Eksik (sitenin `js/ekranlar/pekistir.js` akışına göre) → C1c.** Ekran yalnız DEBUG'da açıldığı için telefonda etkisi yok, ama Çalış yerli olmadan önce tamamlanmalı.

### C1c · Pekiştirme: tanışma ve eksik adımlar (ChatGPT)
**Site kaynakları:** `js/ekranlar/pekistir.js` (`kartCiz`, `tanismaGoster`, `konuTanismaGoster`, `tanismaCiz`, `baskaEser`, `ipucuMetni`, `karsiSeritHtml`, `seviyeTamamHtml`, `seviyeHaplari`, `ozetCiz`, `sergiyeEkle`), `js/ogrenme.js` (`tanismaGerekirMi`, `tanismaEserleri`).

**Yapılacaklar** (C1b'nin ekranına, aynı klasörlerde):
- **Tanışma.**
  - Karışık, dönem ve hatalar turunda yeni sanatçının (`tanismaGerekirMi`) kartından önce "Yeni sanatçı · önce tanış" ekranı.
  - Tanışmada üç eser gösterilir (`tanismaEserleri`); bu eserler o turda sorulmaz (`PekistirmeKarti.hazirla(tanismadaGorulen:)`).
  - Konu turunda `plan.tanisma` arka arkaya, turdan önce.
  - `ayarlar.tanisma == false` ise tanışma yok.
- **Başka eser** düğmesi (`baskaEser`).
- **Cevap yaprağı.**
  - İpucu ("Nasıl tanırım?", `tanima_notlari.json`).
  - Karıştırılan ikili şeridi (`karsiSeritHtml`).
- **Seviye.**
  - Dönem turunda alt seviye seçimi (`seviyeHaplari`).
  - Seviye atlayınca gösterim (`seviyeTamamHtml`).
- **Tur özeti.** Sitedeki gibi: oran, sergi, geçilen seviyeler.
- **Sayaç.** Eseri bulunamayan kart sitede `ilerle` ile atlanır ve sayaçta kalır; `simdikiniAtla` kartı kuyruktan siliyor. Sayaç sitedeki gibi olmalı.
- **Görünüş (K5).** Kart ve cevap yaprağı sitenin kartına benzesin: tipografi, kart çerçevesi, şık düğmeleri, ilerleme çubuğu. CI'da aynı turun sitedeki görüntüsüyle yan yana karşılaştır.
- Kâhin: tanışma eserleri ve `tanismadaGorulen` ile kart seçimi `pekistir_turlari.mjs` kalıbıyla.

**Devir notu:** Claude, 2026-11-21 · PR #14 · dal `claude/affectionate-bell-ognrcy` (oturumun zorunlu dalı). C şeridinin işi; kullanıcı Claude'a verdi. Aynı anda C4b başka bir Claude oturumunda sürdüğü için `Ekranlar/Ben/` ve `Gecis.swift`'e dokunulmadı.
- **Kaynak:** sanat-atlasi `a866b86` (site 1.90.3; bu dosyalar o günden beri değişmedi). Taşınan: `js/ekranlar/pekistir.js` (`kartCiz`, `tanismaGoster`, `konuTanismaGoster`, `tanismaCiz`, `tanismaVitrin`, `gecDugme`, `baskaEser`, `ipucuMetni`, `akimiAciklarMi`, `karsiSeritHtml`, `kutuSatiri`, `seviyeSatiri`, `seviyeHaplari`, `seviyeSec`, `ozetCiz`, `gecenlerHtml`, `eylemKarti`, `kartGoster`, `tersGoster`, `kartpostalAc`), `js/ogrenme.js` (`tanismaGerekirMi`, `tanismaEserleri`), `js/bolum.js` (`bolumEserleri`), `js/karsilastir.js` (`notlariAl`, `taninmaMetni`). Görünüş: `css/app.css` (`.soru-ust`, `.ince-cubuk.parcali`, `.soru-sahne`, `.soru-isik`, `.hale-nefes`, `.secenek`, `.alt-yaprak`, `.tanisma*`, `.gec-*`); ölçüler sitenin hesaplanmış stillerinden (Playwright, iPhone 15 Pro).
  K7 farkı: `git -C /tmp/sa log a866b86..HEAD -- js/ekranlar/pekistir.js js/ogrenme.js js/bolum.js js/karsilastir.js css/app.css`
- **Çekirdek** (`NoraCekirdek/Pekistir/`):
  - `TurKaydi`: kart tanışması (karışık, dönem, hatalar; `ayarlar.tanisma === false` ise yok), konu turunun turdan önceki tanışmaları (`tanisma`, `tanismaGec`, `tanismaGeri`); gösterilenler o turda sorulmaz (`tanismaGorulen` → `PekistirmeKarti.hazirla(tanismadaGorulen:)`). Bölüm turu için de tanışma eserleri seçiliyor (`bolumEserleri`), ama bölüm işaretleri (`tanitimGoruldu`, grup) G5'e kaldı.
  - `baskaEser` (en çok dört kez), `seviyeHaplari` / `seviyeSec`, kart başına `seviye`, `karisan`, `seviyeSonucu`, `akimCevabi`; turda `gecenler`, `sonResim`, `gorunenKonum` (cevaptan sonra sayaç aynı kartta kalır), `bitti`.
  - **Sayaç:** eseri bulunamayan kart artık kuyruktan silinmiyor; site gibi atlanıp sayaçta kalıyor (`simdikiniAtla`).
  - Yeni alanların hepsi isteğe bağlı: C1b'nin sakladığı yarım tur çözülüyor (`testEskiKayitCozulur`).
  - `PekistirmeVerileri`: `tanima_notlari.json`, `ipucu` (`ipucuMetni`), `konu`, `kolaylikFn`. `CevapYazilari`: yaprak, tanışma ve özet metinleri.
- **Ekran** (`Ekranlar/Calis/Pekistir/`):
  - `TanismaGorunumu`: kartela, vitrin + şerit, görüntüleyici, Nasıl tanırım?, ileri düğmesi; konu turunda çentikler ve geri.
  - `KartGorunumu`: üst satır, parçalı çubuk, seviye hapları, eserin ışığı ve hale, harfli şıklar, Bilmiyorum, görsel açılmazsa başka eser. Ters soru: levha, kartpostallar, büyük görünümde "Bu eser". Cevap yaprağı: sonuç, bilgi, ipucu (Devamı/Kısalt), karıştırılan ikili şeridi, Karşılaştır, Ayrıntılar (tekrar kutusu, seviye, kaynak), Sanatçı ve Sonraki.
  - Tur özeti: x / n, not, seviye atlayan dönemler, Bir tur daha, Tuval'e dön. `PekistirmeOgeleri`: ortak parçalar (`PkEtiket` vb.; C4b ile ad çakışmasın diye önekli).
- **Kâhin:** `Testler/kahin/pekistir_tanisma.mjs` → `Ornekler/pekistir/tanisma.json`: 60 durum, 464 adım (66 kart tanışması, 10 konu tanışması, 70 başka eser, atlanan kart, 19 seviye atlama, ısınma, ters). `PekistirTanismaTests` akışı `TurKaydi` ile yürütüyor: tanışma eserleri, tanışmadan sonra kart seçimi, başka eser, sayaç ve kuyruk, karıştırma sayısı, seviye sonucu, gecenler, rastgele sayıların sayısı, ilerlemenin yedi alanı sitenin yaptığıyla aynı. Kural bilerek bozulunca yakalıyor (`tanismaGorulen` verilmezse 17 kartta, eski `simdikiniAtla` ile atlanan kartta). Linux'ta 80 test geçiyor.
- **Bilinçli farklar / kalan:**
  - Karışık kartta site seviye ve karıştırma sayısını birinci soruda yazar; burada (C1a'dan beri) kart bitince tek yazmada gider, yaprak için önceden hesaplanır. Sonuç aynı.
  - Tanışmadaki "Dinle" (okunuş, `dinleEkle`) ve hareketler (geç animasyonu, yaldız yaprakları, sayarak yazma) yok → Z3.
  - "Sanatçı", "Karşılaştır" ve "Tuval'e dön" `Gezgin.shared.git` ile sitenin adresine gider. Çalış yerli olunca (C2) bu adresler yerli değilse pekiştirmeden çıkılmalı.
  - Bölüm turunun sergisi ve `seviyeTamamHtml` (yıldızlar, madalyon) yalnız harita bölümünde; bölüm turu henüz menüde yok → **G5**.
  - Kurs bölümü ve ikonografi turlarının yaprağı sade (sitede ayrı ekran, `js/ekranlar/soruTurlari.js`) → C2.
  - `PekistirmeEkrani` kendisi `.sekmeCubuguGizli` çağırmaz (DEBUG'da `KabukDurumu` ortamda yok). Onu yerleştiren ekran (C2), sitedeki gibi tur sürerken çubuğu gizlemeli.
- **CI:** d941528 yeşil (https://github.com/emrymn/nora-sanat/actions/runs/44883231600): çekirdek testleri, iOS derlemesi, simülatör adımları. Yeni görüntüler: `10a-pekistirme-ilk.png` (tanışma), `10-pekistirme.png` (kart), `10c-pekistirme-yaprak.png` (yanlış şıktan sonra yaprak; açılışlar arası aynı tur sürüyor, yarım tur da sınanmış oluyor), `10s-site-pekistirme.png` (aynı adreste sitenin turu). Sitenin Playwright görüntüleriyle (tanışma, kart, yaprak) yan yana bakıldı: düzen, yazı tipleri, renkler, şıklar, yaprak ve tanışma düğmesi aynı. Düzeltilen: tanışma düğmesinin halkası taşıyordu.
- **Telefonda:** README'deki C1c maddesi (`-ekran pekistir`). Çalış henüz yerli değil; telefonda değişen bir şey yok.

**Denetim (C1c):** Claude, 2026-11-21 — **onay** ([PR #14 yorumu](https://github.com/emrymn/nora-sanat/pull/14#issuecomment-7060261746)). Linux'ta 85 test geçti (main ile birlikte). `pekistir_tanisma.mjs` canlı sitede yeniden çalıştırıldı: çıktı örnekle aynı (yalnız `olusturma` zaman damgası). CI görüntülerinde tanışma, kart ve yaprak sitenin düzeninde. Küçük eksik: tanışmadaki okunuş satırı (`IPA`) da yok, "Dinle" ile birlikte Z3'te.

### G2 · Galeri (ChatGPT)
**Site kaynakları:**
- `js/ekranlar/gozat.js`, `js/ekranlar/akim.js` + `js/akim.js`, `js/ekranlar/arama.js` + `js/arama.js`
- `js/ekranlar/koleksiyon.js`
- `js/ikonografi.js`, `js/tanimaKirpim.js`, `js/temsil.js`, `js/harfler.js`, `js/cerceve.js`, `js/kunye.js`, `js/imza.js`, `js/tasarim.js`

**Kapsam:**
- Akım çarkı ve akım sayfası.
- Sanatçı sayfası ve eser ızgarası.
- Konular ve ikonografi.
- Arama ve Koleksiyonum.

**Devir notu:** ChatGPT, 2026-11-21 — [PR #11](https://github.com/emrymn/nora-sanat/pull/11), dal `is/G2-galeri`.
- Kaynak: `sanat-atlasi` @ `a866b86`, `js/ekranlar/{gozat,akim,arama,koleksiyon}.js`, `js/{akim,arama,ikonografi,temsil,birlesme,basyapit,cerceve,tasarim,kunye,imza,tanimaKirpim}.js`.
- Galeri, T1 kataloğundan akımlar çarkını, salonları, sanatçı künyesini, eser ızgarasını, ikonografi konularını, dört gruplu aramayı ve koleksiyon duvarını kurar. Kilit ve koleksiyon T2 köprüsünden okunur. Görüntüleyici kapanınca kalpteki değişiklik duvara yansır. G1 ana görseli, yedeği, keskin kopyayı ve arka ışığı T3 görsel çözücüsünden alır.
- Kâhin: `node Testler/kahin/galeri.mjs <site-deposu>`; argümansız çalıştırıldığında Playwright ile canlı siteyi kullanır. `GaleriTests` aynı katalogda arama gruplarını, sıraları, birleşen akım bilgisini, kapakları, dörtlüleri, konuları ve eser eşleşmelerini denetler.
- Telefonda Debug: `-yerliSekme galeri -adres "#/gozat"`. Çarkı kaydır, açık salonda sanatçıya gir, ikinci eseri açıp kalbe dokun. Koleksiyonum'da aynı eseri açıp kalbi kaldır ve duvara dön. Aramada Türkçe ve özgün eser adını dene. CI: `-galeriSayfa "#/gozat"` ile gerçek yerli kabukta `galeri.png`; OCR açık salonun giriş düğmesini doğrular, `4-url-calis` son görüntüdür.
- G3 için: Galeri’nin tamamını etkinleştirme kararı G3 sonunda. Başyapıt arama sonucu yakın okuma içeriğine bağlanır. G3 kendi liste ve yakın okuma ekranlarını getirince bu hedef ortaklaştırılabilir. Galeri üst şeridindeki Başyapıtlar ve Zaman, G3/G5 bağlanana kadar sitenin okuma sayfasını açar.

**Denetim (G2):** Claude, 2026-11-21 — **davranış onay; görünüş G2b'ye** ([PR #11 yorumu](https://github.com/emrymn/nora-sanat/pull/11#issuecomment-7060261876)). `swift test` geçti. `galeri.mjs` hem site deposuyla hem canlı sitede çalıştırıldı: çıktı örnekle birebir aynı (canlı kip `playwright-core` arıyordu, `playwright` yapıldı). Görünüş sitedekinden belirgin farklı (çark kartı, yazılar, salon/konu/sanatçı sayfaları çoğunlukla iOS listeleri; CI'da yalnız çark görüntüsü). Galeri yerli olmadığı için telefonda değişen yok. GaleriKatalogu'ndaki temsil kopyaları G2b'de `Temsil.swift`'e geçmeli.

### G2b · Galeri: görünüş sitedeki gibi (ChatGPT şeridi; kullanıcının isteğiyle Claude)
**Site kaynakları:** `js/ekranlar/{gozat,akim,arama,koleksiyon,ortak,bugun}.js`, `css/app.css` (Galeri bölümleri), sitede `TASARIM_DILI.md`.

**Yapılacaklar:** G2'nin ekranları (`NoraSanat/Ekranlar/Galeri/`) sitenin sayfalarına benzesin (PR #11 denetimi). Ölçüler hesaplanmış stillerden; CI'da her ekran için site (`-yalnizSite`) ve yerli yan yana. Ben'in ortak parçaları yeniden kullanılır; temsil kuralları `NoraCekirdek/SiteVerisi/Temsil.swift`'ten.

**Devir notu:** Claude, 2026-11-21 · [PR #15](https://github.com/emrymn/nora-sanat/pull/15) · dal `claude/great-darwin-3hounp` (oturumun zorunlu dalı). G şeridi işi; kullanıcının isteğiyle Claude yaptı.
- **Kaynak:** sanat-atlasi `a866b86` (site 1.90.3). Taşınanlar:
  - `js/ekranlar/gozat.js`: `gozAtUst`, `gozAt`, `carkHtml`, `carkKur`, `onizlemeleriDoldur`, `akimSayfasi`, `sanatciSatiri`, `sanatciSayfasi`, `tumEserler`, `basyapitBaglariniDoldur`, `karsilastirSecici`, `karsilastirmaSutunu`, `karsilastirSayfasi`, `konularCiz`, `knGovdeCiz`, `knSahne`, `knKart`, `hepsineBak`, `bsySahneBagla`, `konuSayfasi`, `konuSahnesiniDoldur`, `metniKatla`, `konuGalerisiAc`
  - `js/ekranlar/akim.js`: `kimlikDoldur`, `bolumBasligi`, `tanimaNotlari`, `eserIzgarasi`, `pekistirDugmesi`, `dugmeBilgisi`, `donemHikayesi`, `konuDizini`, `akimKarsilastirSayfasi`, `USLUPLAR`, `TEKNIKLER`; `js/akim.js` `DORTLU_SECIMI`, `enBilinenEserler`
  - `js/ekranlar/arama.js`, `js/ekranlar/koleksiyon.js` (üst), `js/ekranlar/bugun.js` (`seritUst`, `eserSeridi`, `notBolumleri`, `donemCizelgesi`), `js/ekranlar/ortak.js` (`sayfaZemini`, `ust`, `akimRenk`, `isimHtml`), `js/kunye.js`, `js/imza.js`, `js/temsil.js` (`AKIM_KAPAK`), `js/ikonografi.js` (`kapakSec`), `js/harita.js` (`BOLGELER`), `js/yardimci.js` (`bulunmaEki`), `js/tasarim.js` (`YOLLAR`)
  - `css/app.css`: `.gz-ust`, `.arama-hapi`, `.arama-kalp`, `.bolumler`, `.hale`, `.bsy-hale`, `.bsy-desen` (+ `--desen` SVG'leri), `.cark*`, `.zaman-kart`, `.akim-dizin*`, `.akim-sahne*`, `.akim-bolum*`, `.akim-hikaye*`, `.akim-ipucu*`, `.akim-eser*`, `.donem-dugme*`, `.donem`, `.akim-komsu*`, `.akim-konu-dizin`, `.akim-karsi*`, `.sanatci-ust`, `.isim-blok`, `.ad-*`, `.portre-arka`, `.imza`, `.dinle`, `.ipa`, `.serit-ust`, `.eserler`, `.eser`, `.tumu`, `.izgara`, `.bolum`, `.satir`, `.kucuk-kare`, `.basyapit-bag`, `.karsilastir-sec`, `.kars*`, `.by-*`, `.konu-*`, `.arama-alan`, `.arama-ipucu`
  - Ölçüler canlı sitenin hesaplanmış stillerinden (Playwright, iPhone 15 Pro 393 pt, Gece; `getComputedStyle` + `getBoundingClientRect`).
  K7 farkı: `git -C /tmp/sa log a866b86..HEAD -- js/ekranlar/gozat.js js/ekranlar/akim.js js/akim.js js/ekranlar/arama.js js/ekranlar/koleksiyon.js js/ekranlar/bugun.js js/ekranlar/ortak.js js/kunye.js js/imza.js js/temsil.js js/ikonografi.js js/harita.js css/app.css`
- **Çekirdek:**
  - `SiteVerisi/Temsil.swift`: `akimKapak` (`AKIM_KAPAK`), `dortluSecimi` (`DORTLU_SECIMI`), `kapakSec`, `enBilinenEserler`. `GaleriKatalogu`'ndaki satır içi kopyalar (`temsil`, Gotik QID'i, Puvis seçimi) kalktı: `konuKapagi` → `Temsil.kapakSec`, `carkKapagi` → `Temsil.akimKapak` + `Temsil.enBilinen`, `dortlu` → `enBilinenler` (sanatçısıyla birlikte; "sanatçıId|başlık" anahtarı da tanınır, sıralama kararlı).
  - Tuzak: sitenin `kapakSec`'inde "eşitlikte kurs eseri öne" koşulu hiç tutmuyor (`onbellekEseri` nesnelerinde `kurs` alanı yok). Swift de uygulamıyor; `galeri.mjs` kapakları bunu doğruladı (bir konu farklı çıkıyordu).
  - `SiteYazisi.bulunmaEki` ("Konu 3'te açılır"; G2 "işlenince açılır" yazıyordu). Testler: `testBulunmaEkiSitedekiyle` (sitenin modülünden 20 değer), `testKapakSec`. Linux'ta 88 test (1 atlanan).
- **Ekranlar** (`NoraSanat/Ekranlar/Galeri/`):
  - `GaleriGorunusu.swift`: `GaleriSimge`/`GaleriIkon` (sitenin SVG'leri), `SayfaZemini` (hale + dönem deseni), `GaleriUst` + `BolumHaplari`, `GaleriSayfaUst` (`.ust`), `SanatciUst`, `VurguEtiket`, `GaleriSatir` (`.satir`), `Rozet`, `GaleriListe`, `EserKarti`, `DonemCizelgesi`, `GaleriBolum`, `OkumaMetni`; kenardan kaydırarak geri (gizli gezinme çubuğunda da).
  - `Desenler/desen-<dönem>@3x.png`: `css/app.css` `--desen` SVG'lerinden 288 px karolar (Playwright'la çizildi); `--ink` %4 ile döşenir.
  - `GaleriAna.swift`: kemerli kartların yatay şeridi (210 × 269.7, 22 aralık; komşu `translateY(30k) scale(1 − 0.2k)`, kemer opaklığı 1 − 0.55k, yazı 1 − 1.6k), "Işık" çarkı (yarıçap 700, 12°, 2°'de bir çentik, dönen adlar, ışıklı nokta, 01 / 28), parmakla çevirme ve dokunma, "Bütün akımlar" dizini.
  - `AkimSalonu.swift`: sahne, künye, dönemin hikâyesi, mercekli "Nasıl tanınır?", en bilinen eserler, ustalar, "Bu dönemi pekiştir" kartı, dönem, "Yan yana koy", tipik konular; üsluba göre bölüm başlıkları (Orta Çağ altın baş harf, Rönesans ortalı, Barok…). `AkimKarsilastir`.
  - `SanatciKunyesi.swift` (yeniden): büyük ad, tam ad, silik portre, altın imza (maske), Dinle ve IPA, yıllar · kurs, seviye satırı. `SanatciSayfasi.swift`: sanatçı, `EserSeridi`, `TumEserler` (`IkiSutunDuvar`), `SanatciKarsilastir`.
  - `KonuSayfalari.swift`: `KonularSayfasi` (yapışkan grup sekmeleri, öne çıkanlar kartı 6 sn'de bir döner, şeritler, "Hepsine bak"), `KonuSayfasi` (sahne, başlık, özet, katlanan hikâye, tanıma kartları ve kırpımlar, duraklar, "Bütün resimler" yaprağı).
  - `AramaKoleksiyon.swift`: arama (altı çizili Bodoni alan, dört grup, en çok 8, "ve n sonuç daha"), Koleksiyonum (G2'nin duvarı yeni üstle).
  - `GaleriSekmesi.swift`: gezinme çubuğu her sayfada gizli; sayfalar `GaleriEylemleri` ve `GaleriResim` ile kuruluyor. `GaleriCarki.swift` silindi.
  - Karşılaştırma sayfaları sitedeki gibi sekmesiz (`.sekmeCubuguGizli`).
- **Ortak dosyalarda küçük değişiklik:** `NoraSanatApp.swift` (DEBUG): `GaleriKarsilastirma.siteyiKaydir()`.
- **CI karşılaştırması:** yerli `-yerliSekme galeri -adres "#/gozat" -galeriSayfa <adres> [-galeriKaydir dizin|eserler|pekistir]`, site `-yalnizSite -adres <adres> [-galeriKaydir …]`. Yerli ekran hazır olunca `tmp/galeri-hazir` yazar. Görüntüler: `galeri-<ad>.png`, `site-galeri-<ad>.png`, `galeri-yan-yana-<ad>.png` (solda site): ana, ana-dizin, akim, akim-eserler, akim-pekistir, sanatci, eserler, konular, konu, ara, koleksiyon, karsilastir, akim-karsilastir. Eski `galeri.png` adımı bunun içinde (ana ekranda "Salona gir" OCR'ı).
- **CI:** a36f435 yeşil (https://github.com/emrymn/nora-sanat/actions/runs/44894994139). İlk koşu derlemede kaldı (çark tek kapanışta tür denetimi süresini aşıyordu → küçük açık türlü parçalar). `galeri-yan-yana-*.png` on üçüne de bakıldı: Galeri üstü, kemerli kart, akım salonu (sahne, hikâye, eserler, pekiştir kartı, dönem), sanatçı, tüm eserler, konular, konu, arama, koleksiyon ve iki karşılaştırma sitedekiyle aynı düzen, yazı tipi ve renklerde. Sonra düzeltilen: çark ~40 pt yukarıdaydı (sitede öğe 479.9), dönen adlar yayın üstüne oturmuyordu; dizinde kilitli satırlar fazla soluktu; akım karşılaştırmada maddeler numarasızdı; konu sahnesi kısaydı (`min(62vh, 520)`), özetin “ işareti yoktu.
  - 5743b49 yeşil (https://github.com/emrymn/nora-sanat/actions/runs/44897472471): çark ve dönen adlar, konu sahnesi ve “ işareti sitedekiyle aynı yerde. Bu koşuda yerli `galeri-ana.png`'nin üstünde arkadaki gizli sitenin "Harekete ve Yöne Erişmek İstiyor" penceresi çıktı (WKWebView'in izin isteği, G2b'nin değil; önceki koşuda yoktu). Galeri yerli olunca site arkada bu izni istememeli → G3 / Z2.
- **Bilinen farklar / kalan:**
  - Tüm eserler duvarında sıra farklı: sitede CSS `columns` (sütun sütun akar), burada kısa olan sütuna.
  - Akımın kendi yazı tipi (`harfUygula`, ör. Gotik'te Grenze Gotisch) yok; başlık Bodoni.
  - Akım paleti (`eserPaleti`, eser görsellerinden renk) ve sanatçı/konu sayfasının eserden gelen rengi (`ekranRengi`) yok; hale `--vurgu` ile.
  - "Bu dönemi pekiştir" sahnesindeki dönem tekniği gösterisi (mozaik, vitray… parçaları) yok; yalnız eser kemerde. Dada'nın kesik harfleri yok.
  - Giriş hareketleri (`data-gozcu` belirmeleri, desen geçişi dışında), çark önizlemelerindeki üç küçük çerçeve (sitede de gizli) yok.
  - Başyapıtlar ve Zaman G3 / G5'e kadar sitenin sayfasını yaprakta açar; yakın okuma (`#/basyapit/…`) sade yerli sayfa.
  - Koleksiyon duvarının asılı tablo görünüşü G2'deki gibi (sitenin `.asi-cerceve` çerçeveleri yaklaşık).
- **Tuzaklar:**
  - Gezinme çubuğu gizli: geri hareketi için `UINavigationController` jest temsilcisi (GaleriGorunusu.swift sonu) bütün uygulamada geçerli.
  - Çark: şeridin konumu `PreferenceKey` ile okunur; çark çevrilirken konum parmaktan gelir ve şerit en yakın akıma kayarak izler.
  - Ben'de de `EserDuvari` var; Galeri'ninki `IkiSutunDuvar`.

**Denetim (G2b):** Claude, 2026-11-21 — **onay** ([PR #15 yorumu](https://github.com/emrymn/nora-sanat/pull/15#issuecomment-7067177100)). 88 test geçti; `galeri.mjs` ve `temsil.mjs` canlı sitede örneklerle aynı. 13 yan yana görüntünün hepsi sitenin düzeninde. Küçük: sanatçıda "Notlarımdan" etiketi altın (sitede gri); `UINavigationController` eklentisi bütün uygulamayı etkiliyor (Z3). Yan bulgu: gizli site hareket izni penceresi açabiliyor (`WebKabugu` temsilcisi `.grant` dönmesine rağmen) → ayrı iş.

### C2 · Çalış ana ekranı (ChatGPT)
**Site kaynakları:** `js/ekranlar/calisma.js`, `js/deste.js`.

**Kapsam:** Bugünün dersi kartı, günlük tekrar, başka turlar, 14 günlük yük grafiği.

**Devir notu:** Gemini, 2026-11-21 · [PR #16](https://github.com/emrymn/nora-sanat/pull/16) · dal `is/C2-calis`. Gemini'nin hakkı bitince notu ve CI düzeltmesini denetçi Claude yazdı (2026-11-22).
- **Kaynak:** sanat-atlasi `a866b86`: `js/ekranlar/{ders,pekistir,soruTurlari,calisma,gozat,bugun}.js`, `js/{ders,dersIcerik,bolum,oturum,soruTurlari,ikonografi,gecmis,deste,sallanma,egim}.js`, `css/app.css` (`.ders-*`, `.calis-*`, `.tur-izgara`, `.pk-*`, `.salon`, `.hedef-sec`).
- **Çekirdek** (`NoraCekirdek/Calis/`): `CalisKurallari` (tur önizlemesi `turOzeti`, soru turları, 14 günlük yük, konum yazısı), `CalisDersKurallari` (ders planı, Gör → Öğren → Ayırt et adımları, harita bölümleri), `DesteFizigi` (destenin yaylı sarkacı ve eğim). Kâhin `Testler/kahin/calis.mjs` → `Ornekler/calis/cevaplar.json` (+ `ders_kaynaklari.json`); `CalisTests` (94 test, Linux).
- **Ekranlar** (`Ekranlar/Calis/`): `CalisSekmesi` (ana / Turlar / ders alt sayfaları, adresle açılış, tur sürerken `.sekmeCubuguGizli`), `CalisAnaGorunumu` (bugünün dersi kartı, günlük tekrar, Çalışma masan: Dersler / Başka turlar, kilitli dersler, harita satırı, 14 gün), `DonemTurlariGorunumu` (bugünkü tur destesi, günlük hedef, yarım kalan tur, döneme göre salonlar), `CalisDersSayfasi`. `PekistirmeEkrani` dışarıdan model ve `disAdreseGit` alıyor (C1c'nin C2 maddeleri).
- **CI:** `-yerliSekme calis,ben -adres "#/pekistir" [-calisSayfa donem] [-calisKaydir turlar|yuk|salon]`, hazır olunca `tmp/calis-hazir`; `yan-yana-calis-*.png` (solda site). Kâhin yalnız bu dalda canlı sitede koşar (libm farkı için 11 haneye yuvarlanır).
- **Kalan:** Dersin adımları (Gör, Öğren, Ayırt et ekranları) hâlâ sitenin sayfasını açar → **C3**. Çalış C3 bitince yerli olur. Yerli "Yarım kalan tur" kartı uygulamanın kendi kaydından (`noraPekistirmeOturumu`) gelir; site bu kaydı bilmediği için sitedeki ekranda görünmez.

**Denetim (C2):** Claude, 2026-11-22 — **onay** ([PR #16 yorumu](https://github.com/emrymn/nora-sanat/pull/16)). 94 test geçti; `calis.mjs` canlı sitede yeniden çalıştırıldı, cevaplar örnekle aynı. Yan yana görüntülerde Çalış ana ekranı, Başka turlar ve 14 gün sitenin düzeninde; yerli ekran biraz daha iri (Z3). CI kırmızıydı: Turlar ekranında OCR başlığı resmin üstünde okuyamıyordu ("Turu başlat" aranıyor). Gemini'nin Galeri görüntülerini bu dalda atlatan koşulu kaldırıldı.

### G3 · Başyapıtlar (ChatGPT şeridi; kullanıcının isteğiyle Claude)
**Site kaynakları:** `js/basyapit.js`, `js/basyapitSayfa.js`, `js/ekranlar/basyapit.js`.

**Kapsam:** Liste (dönem sekmeleri), yakın okuma sayfası, yan yana karşılaştırma.

**Devir notu:** Claude, 2026-11-21 · [PR #19](https://github.com/emrymn/nora-sanat/pull/19) · dal `claude/happy-keller-hfidv4` (oturumun zorunlu dalı). G2b (#15) birleşti; main ile birleştirildi. Aynı anda C2 başka oturumda sürdüğü için `Ekranlar/Calis/`'e dokunulmadı.
- **Kaynak:** sanat-atlasi `a866b86` (site 1.90.3). Taşınanlar:
  - `js/basyapit.js`: `basyapitlariAl`, `basyapitBul`, `sanatcininBasyapitlari`, `eserEslestir`, `oneCikanlar`, `gorunenBaslik`
  - `js/basyapitSayfa.js`: hepsi (`sade`, `noktalariYerlestir`, `kirpim`, `sozlukAl`, `kunyeSatirlari`, `karsilastirmalariAl`, `terimIsaretle`, `dersBolumleri`, `okumaDakikasi`)
  - `js/ekranlar/basyapit.js`: `basyapitSayfasi`, `ayrintiHtml`, `kunyeHtml`, `yanYanaAc`, `dersiBagla`, `basyapitDersSayfasi`
  - `js/ekranlar/gozat.js`: `basyapitVeri`, `basyapitAdresi`, `basyapitListesi`, `bsyGruplari`, `bsyGovdeCiz`, `bsySahne`, `bsyKart`, `bsySahneBagla`, `eserRozetleri`
  - `js/eserDersi.js`: `yayinAl`, `dersKlasoru`, `dersDurumu`, `dersGorunurMu`, `dersYolu`, `temizle`, `satirIci`, `mdHtml`; `js/ekranlar/eserDersi.js` `dersinDurumu`; `js/hikaye.js` `hikayeHtml`; `js/harita.js` `BOLGELER`; `js/temsil.js` `temsilOlabilir`
  - `css/app.css`: `.by-*`, `.bsy*`, `.hikaye-bolum`, `.eser-rozet*`, `.vitrin-akim`, `.serit-son`. Ölçüler canlı sitenin **hesaplanmış** stillerinden (Playwright, iPhone 15 Pro, Gece).
  K7 farkı: `git -C /tmp/sa log a866b86..HEAD -- js/basyapit.js js/basyapitSayfa.js js/ekranlar/basyapit.js js/ekranlar/gozat.js js/eserDersi.js js/hikaye.js css/app.css`
- **Çekirdek** (`NoraCekirdek/Basyapit/`):
  - `Basyapit.swift`: `Basyapit` (`gorunenBaslik`, `ozgunSatiri`, `adres`), `BasyapitKurallari` (`al` = `basyapitlariAl` + temsil dışı eleme, `bul`, `sanatcinin`, `eser`, `sonraki`, `oneCikanlar`, `gruplar`), `Donem` (`BOLGELER`, `bolgeBul`).
  - `BasyapitSayfasi.swift`: sayfanın saf yardımcıları ve `metinler` (sitenin `terimleriIsle` sırası: bölüm metni, o bölümün tek ayrıntısının açıklaması, sonra ayrıntılı anlatım).
  - `EserDersi.swift`: `DersYayini` (kapı), `DersMetni.temizle`, `satirIci`, `mdHtml`. C3 (eser dersleri) de kullanabilir.
  - `MetinBloklari.swift`: sitenin ürettiği HTML'i (kaçırılmış metin, `mdHtml`, `terimIsaretle`) ekran için bloklara çevirir.
  - `JSDuzen.swift`: JS düzenli ifadeleri; JS'te `\b`/`\w` ASCII'dir (Türkçe harf sözcük dışı), ICU'da Unicode. Desenlerde `⟨b⟩`, `⟨w⟩` ASCII karşılığa çevrilir.
  - `GaleriKatalogu.basyapitlar` artık `[Basyapit]` (G2'deki satır içi süzme ve "Q3947103" kalktı; `notTemizle` uygulanıyor).
- **Kâhin:** `node Testler/kahin/basyapit.mjs` (canlı site, Playwright) → `Ornekler/basyapit/` (`basyapitlar.json` ve `dersler.json` girdi, `cevaplar.json` cevap; ~5 MB). 263 başyapıt: liste, 9 dönem grubu, 210 öne çıkan durumu (3 açıklık × 7 gün × Hepsi ve her dönem), her sayfa için eser eşleşmesi, ayrıntı kaydı, ayrıntıların bölümlere yerleşimi, her noktanın 3 oranda iki kırpımı, ders durumu, künye (dersli/derssiz), sözlük, karşılaştırmalar, `temizle`, ders bölümleri, okuma dakikası, terim işaretli bütün HTML'ler (106 dersin hepsi); kenar durumları (`gorunenBaslik`, `sade`, `mdHtml`, `temizle`, `terimIsaretle`). `BasyapitTests` (6 test) bunları karşılaştırır; ayrıntı yerleşiminde kural bilerek bozulunca 445 hata. Linux'ta 94 test (1 atlanan).
- **Ekranlar** (`NoraSanat/Ekranlar/Galeri/`):
  - `BasyapitListesi.swift`: Galeri üstü (Başyapıtlar seçili), yapışkan dönem sekmeleri, `BasyapitSahnesi` (372 px, 6 sn'de bir döner, rozetler), Hepsi'de dönem şeritleri ("n eser ›", "Hepsine bak"), dönemde akım başlıkları ve `.ritim` ızgara; `bsyKart` (kilit etiketi, rozetler, akım noktası). `EserRozetleri`.
  - `YakinOkuma.swift`: kapak (kenardan kenara, %74, dik tabloda başlık 64 pt biner), kalp, başlık (akım → akım sayfası, sanatçı → sanatçı sayfası), hikâye, bölümler ve ayrıntı kırpımları (dokununca görüntüleyici o ayrıntıda), ayrıntı yoksa "Yakından bak" maddeleri, "Daha derine in" kartı ve aynı sayfada ayrıntılı anlatım, karşılaştırmalar, künye, sözlük, sıradaki, not; başlık çıkınca üst cam çubuk, altta "Yakından bak · n ayrıntı" hapı, terime dokununca sözlük kartı. `DersDeposu` (yayın ve ders dosyaları), `MetinGorunumu` (HTML blokları → `Text`; terimler `nora-terim://` bağlantısı, noktalı pirinç altı çizgi), `CamDugme`, `DoluDugme`, `OkumaBolumu`.
  - `YanYana.swift`: iki eser üst üste, cam etiketler, kapat, kart ve "Eserin sayfası".
  - `GaleriSekmesi.swift`: `GaleriYolu.basyapitlar / okuma / okumaDers` (`#/basyapitlar`, `#/basyapit/<k>`, `#/basyapit/<k>/ders`); Başyapıtlar hapı yerli listeyi, arama ve sanatçı sayfasındaki yakın okumalar yerli sayfayı açar (G2'nin geçici sade sayfası kalktı). `GaleriEylemleri.goruntule(eser, incele, nokta)`. Zaman G5'e kadar siteyi yaprakta açar. `GaleriGecisi.sekmeler`.
- **Ortak dosyalarda küçük değişiklikler:**
  - `Kabuk/Gecis.swift`: `tasinanlar = BenGecisi.sekmeler ∪ GaleriGecisi.sekmeler` (**Galeri artık yerli**; DEBUG `-yalnizSite` site).
  - `SiteVerisi.kokDosyasi(yol)`: `data/` dışındaki dosyalar (ders klasörleri), önbellekli; .json değilse JSON denetimi yok.
  - `Goruntuleyici(incelemeNokta:)` (G1): inceleme açılınca doğrudan o ayrıntıya gider (`incelemeNokta`).
  - `GaleriGorunusu.swift`: `GaleriSimge.kitap`, `.cik`.
- **CI:** `galeri-yan-yana-*.png` (solda site, sağda yerli): `basyapitlar`, `basyapitlar-serit`, `basyapitlar-donem` (Rönesans), `okuma` (Elçiler), `okuma-ayrinti`, `okuma-derin` (`#/basyapit/Q1212937/ders`), `okuma-son` (künye, sözlük), `yan-yana` (Q979440'ın ilk resimli karşılaştırması). `-galeriKaydir serit|donem|okuma-ayrinti|okuma-derin|okuma-son|yanyana`; sitede tıklanacaklar `||` ile sırayla. 8b (sitenin çubuğu) artık `-yalnizSite` ile (Galeri yerli).
  - 600ba95 yeşil (https://github.com/emrymn/nora-sanat/actions/runs/44940413401). İlk koşu derlemede kaldı: `.ritim` satırlarını kuran tek ifade tür denetimi süresini aşıyordu → ayrı işlev. Main'e G2b squash birleşince çakışma çıktı (içerik aynıydı), giderildi.
  - Sekiz yan yana görüntünün hepsine bakıldı: Galeri üstü, dönem sekmeleri, öne çıkan kart ve rozetler, dönem şeritleri, Rönesans ızgarası (geniş kart, kilit etiketi), Elçiler'in kapağı, başlığı, hikâyesi, ayrıntı şeritleri, ayrıntılı anlatım, künye ve sözlük kutuları, yan yana karşılaştırma sitedekiyle aynı düzen, yazı tipi ve renklerde. Sonra düzeltilen (3e0f10d): "Yakından bak" hapı dişli dilin altında kalıyordu (49 pt), öne çıkan kartta seçili nokta pirinç değildi, yan yanada üst resim durum çubuğunun altından başlıyordu. 9213f9c yeşil (https://github.com/emrymn/nora-sanat/actions/runs/44943856095): hap dişlinin üstünde, sitedekinden ~11 pt aşağıda (kabul edildi).
  - Yerli sayfada başlık kayınca üst cam çubuk görünüyor; sitenin CI görüntüsünde (`scrollIntoView` atlamasıyla) görünmüyor. Davranış sitenin koduyla aynı (başlık ekrandan çıkınca).
- **Bilinen farklar / kalan:**
  - Görsel odağı (`odakliGorsel`, yüzün çevresinden kırpma) yok: kartlar ortadan kırpılıyor (G2b'de de böyle).
  - Kapak oranı yerel kopya oranından (`gorsel_oranlari.json`); oranı bilinmeyen eserde kapak 4:5 sayılır ve ayrıntı kırpımları çıkmaz (site resmi indirip ölçüyor).
  - Ayrıntılı anlatım kapatılıp yeniden açılınca site ilk açılışta işaretlenen terimleri ikinci kez işaretlemiyor; burada işaretler korunuyor.
  - Sitede terimler ders gelince, ayrıntı açıklamaları resim oranı gelince işlenir (sıra yarışa bağlı); burada hep belge sırası.
  - Giriş hareketleri (`data-gozcu`, kartların yükselmesi), sahne noktalarının dolma animasyonu, `ekranRengi` (eserden gelen hale rengi) yok; hale `--vurgu`.
  - Yan yanada resim alanlarının zemini `--surface` (`UzakGorsel`'in zemini; sitede sayfa zemini).
  - Gizli sitenin hareket izni penceresi (G2b denetimi) bu işte ele alınmadı → ayrı iş.

**Denetim (G3):** Claude, 2026-11-22 — **onay; Galeri yerli** (PR #19 yorumu). Linux'ta 94 test geçti. `basyapit.mjs` canlı sitede yeniden çalıştırıldı: `basyapitlar`, `dersler`, `cevaplar` örneklerle birebir aynı. Sekiz yan yana görüntüde liste, dönem şeritleri, öne çıkan kart, yakın okuma (kapak, hikâye, ayrıntılar, derin anlatım, künye, sözlük) ve yan yana sitedekiyle aynı. İki yerli görüntüde hareket izni penceresi vardı: dal T5'ten önceydi; main (T5) alındı.

### C3 · Dersler (ChatGPT)
**Site kaynakları:**
- `js/ders.js`, `js/dersIcerik.js`, `js/eserDersi.js`, `js/kamera.js`
- `js/ekranlar/ders.js`, `js/ekranlar/dersVerisi.js`, `js/ekranlar/eserDersi.js`
- `basyapit-dersleri/` (Markdown → SwiftUI)

**Devir notu:** Claude, 2026-11-22 · [PR #22](https://github.com/emrymn/nora-sanat/pull/22) · dal `claude/eager-brahmagupta-tnbnm5` (oturumun zorunlu dalı). C şeridi işi; kullanıcının isteğiyle Claude yaptı.
- **G3'e dayanır:** dal G3'ün son hâlinden (PR #19, onaylı ama birleşmemiş) açıldı. Önce #19 birleşmeli; sonra bu PR'ın farkı yalnız C3 kalır.
- **Kaynak:** sanat-atlasi `a866b86`: `js/kamera.js`, `js/ekranlar/ders.js` (gorAdimi … adimSonu, olaylariBagla), `js/ders.js`, `js/dersIcerik.js`, `js/ekranlar/dersVerisi.js`, `js/tasarim.js` (`roma`), `css/app.css` (`.ders-ust`, `.ders-gor*`, `.ders-noktalar`, `.ders-ogren`, `.ders-kanit*`, `.ders-aciklama`, `.ders-ayirt`, `.ders-ikili*`, `.ders-fark*`, `.ders-son*`, `.ders-alt-cubuk`, `--ders-*`, `html .ders-dugme.dolu` → `--pg-asil` = `--vurgu-acik`).
- **Çekirdek** (`NoraCekirdek/Calis/DersAdimlari.swift`): `DersKamerasi` (gorusAlani, durusa, kameraYolu, egri, kameraEgrisi, kameraKareleri, `hedef` = gorHedef), `DersAdimKurallari` (gorEserleri: `gorPlani`'nın tam kayıtlı hâli; gorKareleri, gorBaslangici, gorYazilari, gorIlerle; roma, Öğren/Ayırt et başlık ve düğme yazıları, cumleKaynagi; ustEtiketi, sonYazisi, sonrakiAdim, dersBittiYazisi; yuruyusEserAdi, kisaAd).
- **Kâhin:** `Testler/kahin/ders_adimlari.mjs` sitenin kendi ekranlarını gezer (bütün konular işlenmiş geçici profil): 28 dersin her Gör karesi (yazılar ve kameranın kurduğu duruş), Gör'ün kaldığı yerden açılışı (8 oran), her Öğren maddesi, her Ayırt et ikilisi, adım sonları; 26 kamera yolu, eğriler, `roma`. `DersAdimlariTests` (4 test). Linux'ta paketin bütün testleri geçti (104). Kamera ölçüleri tarayıcının yazı çizimine bağlı olduğundan CI'da yeniden üretilmez.
- **Ekranlar** (`Ekranlar/Calis/Ders/`): `DersAdimEkrani` (adım seçimi, adım sonu, Gör'süz ders, ders yoksa/kilitliyse `CalisDersSayfasi`), `DersGorAdimi` (koyu sahne; kamera Canvas + TimelineView ile `kameraYolu`'nu örnekler, yeni resim yerine oturur ve eskisiyle çapraz solar, büyük kopya arkadan gelir; metin solup yükselir; Hareket kapalıyken anında), `DersOgrenAdimi`, `DersAyirtAdimi` (sol/sağ rastgele; cevaptan sonra esere dokununca görüntüleyici), `DersAdimOrtak` (üst, çizgiler, düğme, alt çubuk, adım sonu, renkler). İlerleme `PekistirmeModeli.dersAdimiIsle` → `IlerlemeKoprusu` (`adimIsle`, yalnız artar).
- **Bağlantılar:** `CalisSekmesi` `AltSayfa.adim(akım, adım)`; `#/pekistir/ders/<akım>/<adım>` yerli adıma gider, adım ekranında sekme çubuğu gizli. Bugünün dersi kartındaki halkalar ve devam satırı, ders sayfasındaki adım satırları ve devam düğmesi adımları açar (önceki devam düğmesi yanlışlıkla dönem turunu başlatıyordu). Adımdan adıma geçiş yer değiştirir; geri ders sayfasına döner.
- **Eser dersleri:** sitede ayrı ekran yok; başyapıt sayfasının içinde "Daha derine in" (`#/basyapit/<anahtar>/ders`, İş 188). G3'te yerli (`YakinOkuma`, `DersDeposu`, `EserDersi.swift`). `js/eserDersi.js`'teki `kanitDizini` ve `sorulariAl`'ı site ekranları kullanmıyor; taşınmadı.
- **Görünüş (K5):** ölçüler canlı sitenin hesaplanmış stillerinden (393 pt, Gece). CI: `-yerliSekme calis,ben -adres "#/pekistir/ders/Gotik[/adım]" -calisSayfa ders:Gotik[:adım]`, hazır olunca `tmp/ders-hazir`; `ders-yan-yana-{ders,gor,ogren,ayirt}.png` (solda site), ayrıca yalnız yerli `ders-ayirt-cevap.png` (`-dersCevapla`: soldaki esere dokunur; ilerleme yazdığı için en sonda).
- **Kalan:** Çalış'ı yerli sekmelere eklemek (`Gecis.tasinanlar`; bu işte Kabuk'a dokunulmadı). Site Gör'de eserin palet rengini (`ekranRengi`) dolu düğmeye verir; yerli taraf temanın `vurguAcik`'ini kullanır (Kabuk sitenin canlı değişkenlerini okuyorsa aynıdır).
- **Tuzaklar:** Gör'ün ölçü birimi resmin ilk (1280) kopyasının boyudur; büyük kopya gelince ölçü değişmez (sitede de `img.style.width` sabit). Kamera hedefi üst çubuğun altı + 8 ile panelin üstü − 8 arasıdır; panel yazıya göre uzayıp kısalınca kamera yeniden kurulur.
- **CI:** derleme ve paket testleri yeşil. İş süresi 40 → 60 dk yapıldı: G3 + C2 görüntüleri tek başına ekran görüntüsü adımını 36 dk'ya çıkarıyor, C3 ~5 dk ekliyor (40 dk'da C3'e sıra gelmeden iptal oluyordu). Ders sayfasının dolu düğmesi C2'de köşeli ve pirinçti, sitedeki gibi hap ve `--vurgu-acik` yapıldı.
  - **Düzeltme (2026-11-22, Claude):** ilk koşulardaki "yerli" Gör/Öğren/Ayırt et görüntüleri aslında sitenin kendisiydi (o yüzden piksel piksel aynıydı). `Sekme.swift`'in rota tablosunda adım adresleri sekmesiz (`nil`); Kabuk `-adres "#/pekistir/ders/<akım>/<adım>"` ile gelen adresi siteye bırakıyor. CI artık yerli ekranı `-adres "#/pekistir" -calisSayfa ders:Gotik:<adım>` ile açıyor. Yerli adım ekranlarının gerçek yan yana karşılaştırması bu düzeltmeden sonraki koşuda; denetimdeki "yan yana aynı" bulgusu adım ekranları için bu yüzden geçersiz.
  - **Gerçek yan yana (PR #24, 2026-11-22):** yerli Gör, Öğren, Ayırt et ve cevaplı Ayırt et (fark sütunları) sitedeki düzende. Farklar: çok satırlı serif başlıklarda satır arası yerlide açık (Bodoni'nin kendi satırı 1.525 em, sitede 1.1–1.15; SwiftUI eksi `lineSpacing`'i yok sayıyor, denendi; çözüm UILabel + `maximumLineHeight` gibi ortak bir yazı bileşeni, Z3); Bodoni başlıklar yerlide biraz dar düşüyor, satır kırılımı bir sözcük kayabiliyor; dolu düğmenin rengi o an temanın `vurguAcik`'i (site o sayfada nötr `--vurgu-acik`'i gösteriyordu) → Z3.
  - **Çalış yerli olurken (Gecis işi):** sitenin içinden gelen `#/pekistir/ders/<akım>/<adım>` adresleri Çalış'a yönlendirilmeli (bugün siteye gider). Uygulamanın kendi düğmeleri adımları zaten doğrudan açıyor.

**Denetim (C3):** Claude, 2026-11-22 — **onay** (PR #22 yorumu). Linux'ta 104 test geçti. `ders_adimlari.mjs` canlı sitede yeniden çalıştırıldı: tek fark Ayırt et'te iki eserin hangi yanda durduğu (sitede rastgele; test sıradan bağımsız karşılaştırıyor), o ayıklanınca cevaplar örnekle aynı. Yan yana görüntülerde ders sayfası, Gör, Öğren ve Ayırt et sitedekiyle aynı; ders sayfasının dolu düğmesi sitede eserin rengini (`ekranRengi`) alıyor, yerlide temanın altını (Z3). Çalış'ın yerli olması (`Gecis.tasinanlar`) ayrı küçük işte (Claude).

### G4 · Bugün (ChatGPT)
**Site kaynakları:**
- `js/ekranlar/bugun.js`, `js/yuruyus.js`, `js/egim.js`, `js/gunduzRenk.js`, `js/renk.js`, `js/gunun.js`
- Seçim kuralı Swift'te zaten var: `NoraCekirdek/GununSanatcisi.swift`.

**Kapsam:**
- Günün tablosu, perde açılışı.
- Resmin içinde yürüyüş (kaydırdıkça ayrıntıdan ayrıntıya), eğim hareketi.
- Hayatı, bugünkü tur kartı.

**Devir notu:** ChatGPT, 2026-11-21 · [taslak PR #18](https://github.com/emrymn/nora-sanat/pull/18) · `is/G4-bugun`.
- Kaynak: sanat-atlasi `a866b86`, `js/ekranlar/bugun.js`, `js/yuruyus.js`, `js/egim.js`, `js/gunun.js`, `js/gunduzRenk.js`, `js/renk.js` ve `css/app.css`. Günlük seçim mevcut `GununTablosuCozucu` ve `GununSanatcisi` üzerinden. Ayarlar'da o gün için seçilmiş sanatçı da geçerli. Odaklar sitenin `adlaOdak/yuruyusEki` yordamlarından, renkli Gündüz mevcut tema köprüsünden gelir.
- Kapakta perde, kısa ad, varsa imza, Hayatı ve kayda göre Hikâyesi/İncele; tam ekran G1. Yürüyüşte kırpma sınırları, ölçülen kart yüksekliğine göre üst/alt konum, hareketi azaltma ve jiroskop; Hayatı'nda serbest kaydırma, kaynak, günün turu, eserler, okunuş ve başa dönüş. Tur sayısı kabuğun gerçek rozetinden okunur.
- K5: Playwright/WebKit, iPhone 15 Pro, 393 × 852. Kapak kenarı 24 pt, soyadı 64 pt (tek satıra sığarken en az 34 pt), eser 17 pt, eylemler en az 48 pt; ayrıntı kartında başlık 26/29,12 ve metin 18/27 pt. Ben'in `cssSatir`, `Etiket`, `BenIkon` parçaları ile Galeri'nin `GaleriIkon` ve okunuş kuralları kullanılır.
- Kâhin: `Testler/kahin/bugun.mjs` (yerelde salt okunur site deposu, CI'da canlı site); iki resim oranı, üç ayrıntı konumu ve iki kart yüksekliği, sekiz kamera karesi, sekiz izleme adımı, jiroskop ve beş tur kartı. `BugunTests` ayrıca aynı güne özel sanatçı seçimini, eski/geçersiz seçimin geri dönüşünü ve G1'e verilen eseri sınar.
- Telefonda DEBUG `-yerliSekme bugun -adres "#/"` ile açılır. Resme, varsa Hikâyesi'ne veya İncele'ye dokun; kaydırarak ayrıntılar ile Hayatı'nı aç, turu başlat. Gerçek iPhone'da hareket düğmesi ve yana/öne eğim denenmeli. CI aynı adresi `-yalnizSite` ile de açar; `ekranlar/yan-yana-bugun.png` solda site, sağda yerli. `-bugunKaydir` ile aynı sanatçı ve adımda `yan-yana-bugun-ayrinti-alt.png`, `-ayrinti-ust.png`, `-hayati.png`, `-eserler.png` ve `-tur.png` çekilir. Site, DEBUG `-siteBetik` ile gerçek WebView içinde bölüme kayar. CI `tmp/site-betik` sonucundaki sanatçı ve adımı okuyup site görüntüsünü alır; ardından yerli ekran kendi hesapladığı konumu doğrular. Görüntüler CI arşivindedir. `4-url-calis.png` son çekimdir. Normal sürümde etkinleştirme ortak `Gecis.swift` entegrasyonuna kalır.


- **Claude ekleri (GPT hakkı bitince, 2026-11-22):** `-siteBetik` istisnasında `WKJavaScriptExceptionMessage` yazılır (CI günlüğünde görünsün); `bugun-site-cekimi.mjs` öğe ekran dışında kalırsa `scrollIntoView` ile bir kez daha dener. CI 3156c15 yeşil: beş bölümün site/yerli çifti alındı.

**Denetim (G4):** Claude, 2026-11-22 — **onay; Bugün henüz yerli değil, görünüş G4b'ye** (PR #18 yorumu). İlk denetimin 3 maddesi yapıldı (her bölüm için yan yana, base64 yok, `Gecis.swift`'e dokunulmadı). Yan yana: kapak ve üstteki ayrıntı kartı sitedekiyle aynı. Farklar (G4b): alttaki ayrıntıda sitede kamera ayrıntıya yaklaşıyor, yerlide tablonun tamamı; Hayatı/eserler/tur'da sitede yazının arkası koyulaşıyor ve üst şerit (tarih, Ben) duruyor, yerlide resim parlak kalıyor ve yazı durum çubuğuna biniyor; tur kartında sayı kutusu ve ok sitedekinden farklı.

### G4b · Bugün: görünüş sitedeki gibi
- Yukarıdaki denetimin farkları. Yöntem G2b gibi: `yan-yana-bugun-*.png` çiftleri birebir olana kadar. `Gecis.swift`'e dokunma; Bugün'ün yerli olması G4b denetiminden sonra Claude'da (K).

**Devir notu:** Claude, 2026-11-22 · [taslak PR #25](https://github.com/emrymn/nora-sanat/pull/25) · dal `claude/g4b-bugun-screen-8zq61x` (oturumun zorunlu dalı). G şeridi işi; kullanıcının isteğiyle Claude yaptı. G4 (#18) main'de olmadığı için dal origin/main + `is/G4-bugun` birleşimi üstünde; #18 birleşince PR farkı yalnız G4b'ye iner.
- **Kaynak:** sanat-atlasi `a866b86`: `js/yuruyus.js` (`yuruyusBaslat`: `boya`, `kare`, `perdeYaz`), `js/egim.js` (`egimBaslat`, `egimDegeri`), `js/ekranlar/bugun.js` (`ustHtml`, `kapakHtml`, `yuruyusSonu`, `yuruyusKur`), `js/ekranlar/ortak.js` `kunye`, `js/kunye.js` `dinleEkle`, `css/app.css` (`.bugun-ust`, `.bugun-tarih`, `.bugun-ben`, `.yur-sahne::after`, `.yur-bulanik`, `.bugun-yuruyus > .bugun-ust::before`, `.yur-noktalar`, `.yur-kart`, `.yur-hayat`, `.yur-son*`, `.yur-tur*`, `.yur-deste*`, `.yur-karo*`, `.yur-harf`, `.yur-kare*`, `.isim-ek`, `.yur-basa*`, `.bugun-notlar .egim-dugme`). Ölçüler canlı sitenin hesaplanmış stillerinden (Playwright, 393 pt).
  K7: `git -C /tmp/sa log a866b86..HEAD -- js/yuruyus.js js/egim.js js/ekranlar/bugun.js js/ekranlar/ortak.js js/kunye.js css/app.css`
- **Kök neden (G4 denetimindeki farkların çoğu):** kaydırma konumu okunmuyordu. İçeriğin arkasındaki `GeometryReader` tercihi kaydırınca güncellenmiyordu; kayma hep 0 kaldı. Bu yüzden kamera ayrıntıya yaklaşmıyor, perde koyulaşmıyor, yürüyüşte sekme çubuğu ve hareket düğmesi duruyordu. Şimdi `BugunKaymaIzi`: iOS 18'de `onScrollGeometryChange`, iOS 17'de içeriğin `.scrollView` uzayındaki yeri (`onGeometryChange`).
- **Eğim:** sitede eğim izni gerekmiyorsa ayar açıkken hemen dinlenir ve `egimDegeri()` ilk örnekten önce `{0, 0}` döner; resim her yandan 26 px taşar. Yerlide `izin` düğmeye basılana kadar kapalıydı ve ilk jiroskop örneği bekleniyordu; aslan karesindeki ~30 pt dikey fark bu paydan (CI günlüğünde site dönüşümü `perspective … translate3d(-26px, …)`). Artık `algilama` = ayar açık; `BugunHareketi.baslat` değeri hemen `.zero` yapar; simülatörde `varMi` sitenin `egimVar()`ı gibi doğru.
- **Görünüş:** sahne gradyanı `rgba(18,17,16)` .5/0/0/.8/.96; buğu malzeme + `rgba(18,17,16,.6)`, saydamlığı perde (resmin kendisine `.blur` bantlı ve karanlık çıktı). Üst şerit: tarih 11.5/600 aralık 2.3 `#aca498`, Ben `rgba(18,17,16,.5)`; Hayatı'na inerken arkasında `::before` perdesi (0.92 → 0, ekran üstünden şeridin 40 pt altına). Hareket düğmesi kapakta (kapakla kayar). Yürüyüş noktaları pirinç. Ayrıntı kartı malzeme + `rgba(24,22,20,.5)`, 1 px `rgba(235,229,218,.14)` çizgi (boyuta dahil).
- **Hayatı ve son** (`BugunHayati.swift`, baştan): h2 34/37.4, metin 19/29.45, kaynak 13/18.2 `--yur-ikincil` (alt 40); künye `BugunTablosu.sonKunye` (yıllar · akım, pirinç, testli); "Resmi gezdin." 40/42; tur kartı (deste 70 × 66, ±8° kartlar `#4e3d2c`/`#6d5236`, sayı kartı `#26221e` + pirinç 1.5, halkalı ok 40); iki karo (harf halkası 52, 2 × 2 kareler 30 × 26, en az 150, eşit boy); Dinle/IPA (Galeri'deki `.isim-ek` gibi); Başa dön halkası 56 + BAŞA DÖN 11/600 aralık 2.2.
- **Tuzak:** Newsreader'ın iOS'taki doğal satırı ~1.0247 × boyut (ortak `cssSatir`'ın varsaydığı 1.0 değil). Hayatı'nın uzun metninde satır başına +0.47 pt, 20 satırda ~10 pt kayma ölçüldü. Bugün'de yerel `bugunOkumaSatiri` kullanılıyor; ortak `Yazi.Aile.satirOrani` (Ben, T4 dosyası) Z3'te düzeltilmeli (uzun okuma metinlerini etkiler).
- **CI:** site betiği (`Testler/bugun-site-cekimi.mjs`) Hayatı içindeki gerçek kaydırmayı (`konum`) ve ölçüleri (`H`, alt pay, kart, resim dönüşümü) döndürür; yerli `-bugunKonum` ile aynı yere gider (iOS 18 `ScrollPosition`, yalnız DEBUG), kamera hedefe oturunca `tmp/bugun-durum`'a kayma/adım/çerçeve yazar, günlükte `yerli <bölüm>: …`. Eserler OCR sözcüğü `Izgara` (karonun başlığı sitede de sekme çubuğunun arkasında).
- **Yan yana** (e415f90, eğimden önce): kapak, iki ayrıntı, Hayatı, eserler, tur aynı düzen, yazı ve renkte; satırlar ±1 pt. Kalan fark aslan karesinde kameranın 26 px payıydı (yukarıda).
- **Kalan / bilinen:** tur kartındaki parıltı (`yur-parilti`) ve dokunma hareketleri (deste açılır, ok kayar) yok. Hareket düğmesinin basılı/basısız simge tonu yok. Gündüz temasında yürüyüş renkleri sabit koyu (sitede de `.bugun-yuruyus` her temada koyu).
- **Ortak dosya:** dokunulmadı (`Gecis.swift` dahil). Bugün'ün yerli olması denetimden sonra Claude'da.

**Denetim (G4b):** Claude, 2026-11-22 — **onay** (PR #25 yorumu). CI e415f90 yeşil (eğim payı düzeltmesi 387cf47 sonrası CI birleştirmeden önce); altı yan yana görüntü (kapak, alttaki ve üstteki ayrıntı, Hayatı, eserler, tur) sitedekiyle birebire yakın. G4 squash ile girdiği için main'le çakışma Claude'da çözüldü (taban 0f8bd91; sonuç farkı dalın G4b farkıyla aynı).

### C4 · Ben (ChatGPT)
**Site kaynakları:** `js/ekranlar/ilerleme.js`, `js/ekranlar/ayarlar.js`, `js/ekranlar/hizliAyar.js`, `js/kurs.js`, `js/yenilikler.js`, `js/rozet.js`.

**Kapsam:**
- Konular ("işlendi").
- Akım doğruluk çubukları, en zayıflar.
- Bütün ayarlar.
- Yedekle ve geri yükle: **sitenin JSON biçimiyle aynı**, eski yedekler çalışmalı.

**Devir notu:** ChatGPT, 2026-11-21 — PR #10, `is/C4-ben`.
- Kaynak: `sanat-atlasi` @ `a866b86`; `js/ekranlar/{ilerleme,pano,ayarlar,hizliAyar}.js`, `js/{depo,devam,kurs,gunduzRenk,rozet,yenilikler}.js`.
- Ben yerli sekmedir. İlerleme kurs konularını ve toplu işaretlemeyi, açık sanatçıları, kalıcıları, vadeyi, çalışma geçmişini, akım doğruluklarını, zayıfları ve karıştırılanları gösterir. Normal okumalar ve değişiklikler T2 köprüsünden geçer; renkler ve yazılar T3 temasındandır.
- Ayarlar günlük kart, tanışma, tema, gündüz rengi, yazı boyutu, hareket, rozet, eğim, titreşim, günün sanatçısı, geliştirici modu ve cihaz araçlarını içerir. C5'e kadar çevrimdışı görsellerin indirme, durdurma ve silme işlemleri mevcut site deposunda yürür.
- Yedek panoya veya JSON dosyasına alınır. Yapıştırılan ya da dosyadan seçilen eski/yeni yedeği sitenin `yedekCoz` işlevi doğrular. Konu ve skor sayıları gösterilip onay alınır. Onaydan beri kayıt değişmişse geri yükleme durur. Yarım oturum da sitenin doğrulamasından ve IndexedDB yolundan geçer.
- `Testler/kahin/ben.mjs` geçici tarayıcı profilinde gerçek siteyi çalıştırır. Pano, zayıf sırası, konu/ayar değişiklikleri, eski ve zarflı yedek, yarım oturum, hatalı JSON yapısı, çakışma ve geliştirici modundan dönüş sınanır. `BenTests` aynı örnekleri Swift kurallarına uygular.
- Telefonda: Ben'den bir konuyu işaretle; Ayarlar'dan gündüz rengini değiştir. Yedek al, bir ayarı değiştir, yedeği denetle ve onayla; önceki ayar ve konu sayısı geri gelmeli. DEBUG: `-adres "#/ilerleme"` veya `-adres "#/ayarlar" -benSayfa ayarlar`. CI görüntüleri: `ben-ilerleme.png`, `ben-ayarlar.png`. T2'nin web görüntüsü ayrı alınır ve `4-url-calis` en sondadır.

**Denetim (C4):** Claude, 2026-11-21 — **onay; Ben henüz yerli değil, görünüş C4b'ye** (PR #10 yorumu).
- Paket testleri geçti.
- `ben.mjs` canlı sitede çalıştırıldı, cevaplar aynı. Kâhin Swift dosyasındaki yedek, geri yükleme ve geliştirici betiklerini sitenin içinde gerçekten çalıştırıyor.
- Geri yükleme güvenli: yedeği sitenin `yedekCoz`'u çözüyor, onaydan beri `kayitNo` değiştiyse duruyor.
- **Görünüş K5'e uymuyor.** CI görüntülerinde Ben standart iOS listesi: sistem başlığı, sitenin kolajı, büyük rakamları ve tipografisi yok. Telefonda Ben'e her girişte görünür bir gerileme olurdu.
  - Bu yüzden `Gecis.tasinanlar` boş kaldı; yerli Ben yalnız DEBUG `-yerliSekme ben` ile açılıyor (CI görüntüleri böyle alınıyor).
  - Görünüş **C4b**'de düzeltilecek.
- Yerli sekme çubuğu (T3) sitenin yüzen çubuğuna benzemiyor → **T4** (Claude). Hiçbir sekme T4'ten önce yerli olmaz.

### C4b · Ben: görünüş sitedeki gibi (ChatGPT)
**Site kaynakları:** `js/ekranlar/{ilerleme,pano,ayarlar}.js`, `css/app.css` (Ben ve ayarlar bölümleri), sitede `TASARIM_DILI.md`.

**Yapılacaklar:**
- C4'ün ekranları (`NoraSanat/Ekranlar/Ben/`) sitenin Ben ve Ayarlar sayfalarına benzesin:
  - üstte eser kolajı;
  - "Kursun neresindesin" büyük serif rakamlar;
  - Sanatçı / Kalıcı / Tekrar sütunları;
  - son 12 hafta ızgarası;
  - bölüm başlıkları sitenin küçük büyük harfli etiketleri gibi.
- Yazılar `Yazi.serif/sans/okuma`, renkler `TemaDeposu`.
- Karşılaştırma görüntüsü: CI'da aynı adreste sitenin (`-yalnizSite`) ve yerli ekranın görüntüsü yan yana alınsın.
- Bitince `Gecis.tasinanlar = BenGecisi.sekmeler`; ama T4 bitmeden değil.

**Devir notu:** Claude, 2026-11-21 · PR #13 · dal `claude/happy-euler-f36zti` (oturumun zorunlu dalı). C şeridi işi; kullanıcının isteğiyle Claude yaptı.
- **Kaynak:** sanat-atlasi `a866b86` (site 1.90.3). Taşınanlar:
  - `js/ekranlar/ilerleme.js`: `ilerlemeSayfasi`, `parcalar`, `eserDuvari`, `siradakiKonuHtml`, `kursBolumleriHtml`, `konuKarti`, `kitapKapagi`, `karisanlarBolumu`, `tanisKartiHtml`, `konuIsaretle`
  - `js/ekranlar/calisma.js`: `takvimHtml`, `oranGrafigi`, `yukGrafigi`, `koleksiyonBagi`
  - `js/ekranlar/pano.js`: `seviyeIziHtml`, `kutuPipHtml`; `js/ekranlar/ortak.js`: `ust`, `etiket`, `tabloDugme`, `akimNoktasi`
  - `js/ekranlar/ayarlar.js`: `ayarlarSayfasi` ve bölümleri (sıra, yazılar); `js/tasarim.js`: `YOLLAR` (geri, ileri, işaret, kilit, doğru, karşılaştır, kapat, hareket, mühür, kum saati), `pgDisk`
  - `css/app.css`: `.ilr-*`, `.duvar*`, `.etiket`, `.bolum-baslik`, `.ust*`, `.calisma-takvim`, `.tk`, `.grafik*`, `.satir`, `.siradaki*`, `.isle-ince`, `.kilitli-kare`, `.kurs-kip`, `.salon-raf*`, `.destek`, `.kitap*`, `.konu-karti*`, `.konu-portre`, `.akim-kart*`, `.cevapsiz-akimlar`, `.hatalar-satir`, `.zayif-*`, `.kutu-pip`, `.sv-iz`, `.secim-hap`, `.tanis-*`, `.eser-dugme`/`.ed-*`, `.ayar`, `.parcali`, `.adimlayici`, `.konu`, `.anahtar`, `.dugme`, `.dugme.ince`, `.pg-disk`
  - Ölçüler canlı sitenin **hesaplanmış** stillerinden alındı (Playwright, 393 pt, Gece; css dosyasında aynı seçici birkaç kez eziliyor, son değer geçerli).
  K7 farkı: `git -C /tmp/sa log a866b86..HEAD -- js/ekranlar/ilerleme.js js/ekranlar/calisma.js js/ekranlar/pano.js js/ekranlar/ayarlar.js js/ekranlar/ortak.js js/tasarim.js css/app.css`
- **Yapılanlar** (hepsi `NoraSanat/Ekranlar/Ben/`):
  - `BenGorunusu.swift`: ortak parçalar. `BenSimge`/`BenIkon` (sitenin SVG'leri), `Etiket` (11 px, 0.2em, Türkçe büyük harf), `BolumBasligi`, `BenUst` (yuvarlak geri, 48 px başlık, sağ düğme), `YuvarlakDugme`, `Ayrac`, `HapDugme` (`.dugme` / `ince`), `PigmentDisk`, `ParcaliSecim`, `AnahtarBicimi` (`.anahtar`; konu kartında mürekkep renkli), `AnahtarYazisi`, `KucukHap`, `OranCubugu`, `KutuPip`, `SeviyeIzi`, `AkimNoktasi`, `AyarBolumu`, `AyarAciklamasi`.
  - `BenSekmesi.swift`: `List` yerine `ScrollView`. Sahne (kayan `EserDuvari`, üst, pano, `TabloDugme` "Tekrar bekliyor"), sonra takvim, grafikler, Koleksiyonum / Ayarlar satırları, sıradaki konu, kitaplık, akımlar, zayıflar. Ayarlar sitedeki gibi ayrı sayfa (yandan kayar). Açık sekmeye yeniden dokunma başa kaydırır, Ayarlar'dan Ben'e döner.
  - `BenGrafikler.swift`: `CalismaTakvimi` (7×12, akım renkli kare, bugün çerçeveli), `CalismaEgrileri` (sitenin SVG'leri `Canvas`'la aynı ölçüde), `BenSatiri`.
  - `BenKitaplik.swift`: `SiradakiKonu` (kilitli kareler, dolan "İşlendi yap"), `KursKitapligi` (kip, bölüm rafı, Roma rakamı, halka, kitaplar; sıradaki kitaba kayar), `KonuKarti` (portreler, İşlendi anahtarı, "1–n arası hepsi işlendi").
  - `BenAkimlar.swift`: `AkimBolumu` (resimli kartlar, seviye etiketi, Sırayla/Zayıf önce, cevapsız haplar), `ZayifBolumu` (karıştırılanlar, Hatalarım turu, zayıflar), `TanisKarti` (Ö6; C4'te yoktu), `AkisDuzeni`.
  - `BenAyarlari.swift` + `BenAraclari.swift` + `BenCevrimdisi.swift`: sitenin sırası ve yazıları. Değişken yazılar (günün sanatçısı, sürüm, yenilikler, hata sayısı, elle odaklar, yürüyüş sayısı, eğim izni, gündüz rengi örnekleri) sitenin modüllerinden tek betikle okunuyor (`AyarBilgisi.betik`). Çevrimdışı bölüm sitede varsa görünür (artık açılır kapanır değil).
  - `BenDeposu.yap/degistir(bitti:)`: işlemden sonra yeni ilerlemeyle çağrılır (Tanış kartı için).
  - Davranış, köprü betikleri (`benYedekAl`, `benGeriYukle`, `benGelistirici`) ve kâhin C4'teki gibi; `ben.mjs` değişmedi.
- **Ortak dosyalarda küçük değişiklikler:**
  - `Kabuk/Gecis.swift`: `tasinanlar = BenGecisi.sekmeler` (**Ben artık yerli**; DEBUG `-yalnizSite` site). `KabukDurumu.dilGizle(_:sekme:)` / `dilGorunur` (T4'ün önerisi).
  - `Kabuk/YerliSekmeCubugu.swift`: dil `dilGorunur` değilse gizli.
  - `NoraSanatApp.swift` (DEBUG): `BenKarsilastirma.siteyiKaydir()`.
- **CI karşılaştırması:** `-benKaydir kurs|akim|yedek` (DEBUG) yerli ekranı ve siteyi (`-yalnizSite`) aynı bölüme kaydırır; yerli ekran hazır olunca `tmp/ben-hazir` yazar. CI her biri için `site-*.png`, `ben-*.png` ve ikisinin birleşimi `yan-yana-*.png` üretir (solda site, sağda yerli): ilerleme, ilerleme-kurs, ilerleme-akim, ayarlar, ayarlar-yedek.
- **Denetim düzeltmeleri (PR #13 yorumları):**
  1. Küçük görsel kuralı: `katalog.eserler(id).first` yerine sitenin `enBilinen` kuralı. Çekirdek `SiteVerisi/Temsil.swift`: `Temsil.disi` (`TEMSIL_DISI`), `olabilir` (`temsilOlabilir`), `enBilinen`, `kucukGorsel`, `bilinirlikSirasi`, `siradaki` (`eserKareleriDoldur`); `SiteKatalogu.kucukGorselAdresi` / `eserGorselAdresi`. Kitap kapakları, portreler, sıradaki konunun kareleri, Tanış kartı, zayıflar, akım kartları ve eser duvarı bunu kullanıyor; "Tekrar bekliyor" yelpazesi bilinirlik sırasıyla 0–2. eser, zemin `3 + gün % 7`.
     Kâhin `Testler/kahin/temsil.mjs` → `Ornekler/temsil/cevaplar.json` (155 sanatçı; 43'ünde site ilk eseri değil başka bir eseri seçiyor; 25 "kötü görsel" durumu; Berlinghieri'nin temsil dışı panosu). `TemsilTests` (5 test).
  2–4. Ayarlar: başlık 40 px (`.ust h1`; Ben'de 48). Bodoni Moda'nın kendi satır yüksekliği 1.525 em, sitede CSS `line-height` 1.2 → `cssSatir(aile, boyut, satir)` ile satır yükseklikleri CSS'e eşitlendi (ayar başlığı 26.4, açıklama 19.5 + 7.2 boşluk, anahtar yazıları 20.25 / 16.875). Gündüz rengi kutuları 72 pt, 13 px. "Nötr kâğıt" örneği sitedeki gibi iki renkli (`.renk-ornek.notr`). Yazı boyutu açıklaması vardı ama sekme çubuğunun altında kalıyordu; ölçek düzelince görünür.
- **CI:** 84e605e yeşil (https://github.com/emrymn/nora-sanat/actions/runs/44884426437); son ince ayar commit'i sonrası yeniden koşar.
  - İlk koşular: `UIFont.TextStyle.caption` yok (`.caption1`); Ayarlar'da yerli koddan çağrılan `izinVarMi()` iOS hareket izni penceresini açıp ekranı kapattı → betikten çıkarıldı.
  - `yan-yana-*.png` beşine de bakıldı: Ben'in başı, kitaplık, akımlar, Ayarlar ve Yedek bölümleri sitedekiyle aynı düzende, aynı yazı tipleri ve renklerde. Büyük rakamın boşluğu ve Ayarlar açıklamalarının satır aralığı sonradan sıkılaştırıldı.
  - Bilinen küçük farklar: bazı kitap kapakları sitedekinden farklı eser (kapak dosyası yoksa ilk sanatçının en bilinen eseri; site aynı kuralı izliyor ama eser sırası farklı olabilir); "Nötr kâğıt" örneği düz daire (sitede ikiye bölünmüş); duvarın eserleri farklı (sitede sıra rastgele kayıyor).
- **Kalan / sonraki işler için:**
  - Sitedeki giriş hareketleri (kitapların rafa dizilmesi, sayıların sayarak gelmesi, kitap parıltısı, sıradaki konunun kayarak gelmesi) yok; yalnız duvar kayması, İşlendi dolması, kart açılması ve Tanış kartı hareketli. Z3'te.
  - Sitede işaretlemeden sonra çıkan kısa bildirimler (`bildir`: "Açıldı: …") yok (C4'te de yoktu).
  - Ayarlar'daki iletiler sitedeki gibi bölümün altında değil, iOS uyarısıyla (C4'teki gibi).
  - Gündüz'de pano kartı ve gölgeler yaklaşık; CI görüntüleri yalnız Gece.
- **Tuzaklar:**
  - Ayarlar açılınca gizli site `#/ayarlar`'a gider (çevrimdışı indirme durumu sitenin sayfasından okunuyor). Bu yüzden yerli Ben'in adresi de `#/ayarlar` olur; sorun değil, ama C5'te indirme Swift'e geçince bu kalkmalı.
  - `EserDuvari` `TimelineView` ile döner; Ben seçili değilken, Ayarlar açıkken ve hareket azaltılmışken durur.

**Denetim (C4b):** Claude, 2026-11-21 — **onay, düzeltmelerden sonra** ([1](https://github.com/emrymn/nora-sanat/pull/13#issuecomment-7059887616), [2](https://github.com/emrymn/nora-sanat/pull/13#issuecomment-7060050613)). İlk CI kırmızıydı: Ayarlar açılışta `izinVarMi()` çağırıp iOS hareket izni penceresini açıyordu (C4b oturumu düzeltti). İstenen: küçük görseller sitenin `enBilinen` kuralıyla (`Temsil.swift`, `temsil.mjs` canlı sitede yeniden çalıştırıldı, 155 sanatçı aynı), yazı boyutu açıklaması, nötr kâğıt diski, Ayarlar ölçüleri. Son CI'ın yan yana görüntülerinde Ben, kitaplık, akımlar ve Ayarlar sitedekiyle aynı. **Ben, telefonda ilk yerli sekme.**

### T4 · Yerli sekme çubuğu sitenin çubuğu gibi (Claude)
- `KokGorunum`'un yerli çubuğu sitenin yüzen, yuvarlak köşeli çubuğuna benzesin: aynı simgeler (SVG'den), aynı yerleşim, Çalış rozeti.
- Siteden yerliye geçişte çubuk yerinde kalıyormuş gibi görünsün.

**Devir notu:** Claude, 2026-11-21 · PR #12 · dal `claude/cool-albattani-hix2af` (oturumun zorunlu dalı).
- **Kaynak:** sanat-atlasi `a866b86` (site 1.90.3). Taşınanlar:
  - `js/ekranlar/ortak.js`: `SEKMELER`, `SEKME_IKONU`, `sekmeleriCiz`, `sekmeRozeti`, `sekmeSurukle`
  - `js/ekranlar/hizliAyar.js`: dişli dil ve yaprak
  - `js/tasarim.js`: `YOLLAR`, `ikon()`
  - `css/app.css`: `.sekmeler`, `#sekmeler` (İş 190), `.sekme-isaret`, `.sekme-rozet`, `.hizli-dil`, `.hizli-yaprak`, `--sekme-h`, `--sekme-alt`
  K7 farkı: `git -C /tmp/sa log a866b86..HEAD -- js/ekranlar/ortak.js js/ekranlar/hizliAyar.js js/tasarim.js css/app.css`
- **Yapılanlar:**
  - Çekirdek `Gecis/SekmeCubugu.swift`:
    - `SekmeCubugu.sekmeler`: sitedeki 4 sekme. Ben seçiliyken sitedeki gibi Bugün seçili görünür.
    - `Simge`: sitenin SVG'leri, olduğu gibi kopyalandı.
    - `Yerlesim`: çubuk, sekmeler, simge, dil ve rozetin yeri; CSS'in hesabıyla, güvenli alan dahil.
    - `enYakin` / `surukle`: dokunuş ve sürükleme.
  - Çekirdek `HizliAyar`: tema ve hareket seçenekleri, günlük kart 5…100.
  - Çekirdek `Gecis/SVGYolu.swift`: küçük SVG okuyucu (path/rect/circle; yaylar kübik eğriye çevrilir).
  - `Kabuk/YerliSekmeCubugu.swift`:
    - Cam çubuk (`--tab-bg` + blur, mürekkep %14 kenar), kayan hap (0.45 s yaylı eğri).
    - Parmakla sürükleme, seçili simgede zıplama, Çalış rozeti, dişli dil.
    - Hareket kapalıysa ya da iOS'ta azaltılmışsa animasyon kısalır.
  - `Kabuk/HizliAyarYapragi.swift`: Tema, Hareket, Günlük kart ±5, Bütün ayarlar (`#/ayarlar`).
  - `Kabuk/SekmeCubuguKoprusu.swift`: rozet (`turBilgisi('karisik').toplam`) ve hızlı ayar okuma/yazma betikleri. Sitenin yaprağı gibi yazar: `kaydet()`, `temaUygula()`.
  - `KokGorunum`:
    - Sistemin sekme çubuğu gizli (`.toolbar(.hidden, for: .tabBar)`).
    - Her yerli sekmenin altında çubuk kadar boşluk (`safeAreaInset`).
    - Yerli çubuk site görünürken de kurulu ve saydam: hap sitenin seçimini izler, yerliye geçince oradan kayar.
  - `Gecis.sekmeyeGecBetigi` (`Gezgin.sekmeyeGec(s, onceki:, bas:)`): yerliden siteye geçerken sitenin hapı önce hareketsiz yerli hapın yerine konur, sonra yeni sekmeye kayar. Site zaten o sekmedeyse (`bas: false`) yalnız hap kayar.
  - `KabukDurumu`:
    - `calisRozeti`, `rozetiYenile()`: adres değişince, site yüklenince, ilerleme yazılınca ve uygulama öne gelince yenilenir. Site hazır değilse saniyede bir yeniden dener.
    - `yenidenDokunma[sekme]`: açık sekmeye yeniden dokunma sayacı.
    - `cubuguGizle` / `.sekmeCubuguGizli(_:sekme:)`, `hizliAcik`.
  - SF Symbols simgeleri (`Sekme.simge`) kaldırıldı.
- **Kâhin:**
  - `Testler/kahin/sekme_cubugu.mjs` → `Ornekler/sekme_cubugu/cevaplar.json`. İçinde:
    - simgelerin işaretlemesi ve `getBBox()` sınır kutusu;
    - 393×852, 320×568, 430×932, 820×1180'de çubuk, sekmeler, hap, simge, dil ve rozet yerleri;
    - hızlı ayar seçenekleri, günlük kart sınırları (yaprağın kendi + / − düğmeleriyle).
    - Ayrıca Swift'teki köprü betiklerini canlı sitede çalıştırır: rozet sitenin rozetiyle aynı (8 = 8); tema, hareket ve kart yazılıyor, `localStorage`'a gidiyor.
  - `SekmeCubuguTests` (7 test): sınır kutuları 0,01, yerleşim 0,01 içinde siteyle aynı.
  - `kabuk_koprusu.mjs` artık `Gecis.sekmeyeGecBetigi`'ni dosyadan okuyor. Hapın 3'ten 2'ye ve `bas: false` ile 0'dan 2'ye kaydığını sınıyor; geçti.
  - Linux'ta paket testleri: 75 test, 1'i yalnız canlı modda (atlanıyor).
- **CI:** 784596e yeşil (https://github.com/emrymn/nora-sanat/actions/runs/44873522825).
  - Yeni görüntüler: `8b-site-cubuk.png` (aynı adreste sitenin çubuğu) ve `8c-hizli-ayar.png`.
  - `8-yerli-sekme.png` ile `8b`'nin alt kısımları yan yana bakıldı: çubuk, simgeler, hap, rozet ve dil aynı yerde ve aynı görünüşte.
  - `ben-ilerleme.png`'de yerli çubukta Bugün seçili (sitedeki gibi).
  - Düzeltmeler: ilk koşuda rozet yoktu (site hazır olmadan soruluyordu); ikincide rozet simgenin üstündeydi. İkisi düzeltildi.
- **Kalan / sonraki işler için:**
  - Hiçbir sekme hâlâ yerli değil. T4 bitti, artık `Gecis.tasinanlar`'a sekme eklenebilir.
  - Yerli ekranlar:
    - Açık sekmeye yeniden dokunmayı `.onChange(of: durum.yenidenDokunma[.galeri])` ile dinleyip köke dönsün ya da başa kaysın (sitede en başa kaydırır).
    - Sitede çubuğun gizlendiği sayfalarda (sekmesiz: karşılaştırma, pekiştirme kartı) `.sekmeCubuguGizli(true, sekme: …)` kullansın. `fullScreenCover` zaten çubuğun üstüne çıkar.
  - **C4b için:** Sitede `#/ayarlar`'da dişli dil gizli (`HizliAyar.dilGorunur`). Yerli Ben'in Ayarlar sayfası kabuğa görünmüyor; Ben, Ayarlar açıkken kabuğa bildirmeli. Önerim: `KabukDurumu`'na küçük bir `dilGizli` bayrağı. Şimdilik dil orada da görünüyor.
  - Yürüyüşte (G4) sitede çubuk aşağı kayıp kaybolur (`yuruyus-icinde`). Bu `cubuguGizle` ile yapılabilir; kayma animasyonu henüz yok.
  - Gündüz'de çubuğun gölgesi yaklaşık: `--golge-rgb` yerine mürekkep %14. Renkli Gündüz'de çubuk sitenin `--tab-bg`'sini `TemaKoprusu`'ndan alıyor.
- **Tuzaklar:**
  - Hızlı ayar yazımı sitenin `d.ilerleme`'sine doğrudan yazar (sitenin yaprağı gibi), `IlerlemeKoprusu.degistir`'den geçmez. Kayıt kilidini site `kaydet()`'te kendisi denetler.
  - Yerli çubuk yazıları Dinamik Yazı'yla büyümez (sitede de sabit 11 px); çubuk yüksekliği sabit 62.

### G5 · Yolculuk + Zaman (ChatGPT)
**Site kaynakları:**
- `js/harita.js`, `js/bolum.js`, `js/ekranlar/harita.js`, `js/surukleKapat.js`, `js/sallanma.js`
- `js/zaman.js`, `js/ekranlar/zaman.js`

**Devir notu:** Claude, 2026-11-22 · [PR #20](https://github.com/emrymn/nora-sanat/pull/20) · dal `is/G5-yolculuk`. İş iki parça: **G5a** (ChatGPT: çekirdek, kâhin, ilk ekranlar ve CI karşılaştırması) ve **G5b** (kullanıcının isteğiyle Claude: ara denetimdeki 11 maddeyle görünüş sitedeki gibi). ChatGPT not yazmamıştı; ikisini de bu not anlatıyor.
- **Kaynak:** sanat-atlasi `a866b86` (site 1.90.3). Taşınanlar:
  - `js/harita.js`: `BOLGELER`, `W`, `H`, `ARA`, `SEPYA_PAY`, `SEPYA_GECIS`, `vakit`, `haritaKur`, `sepyaSiniri`, `yolcuYeri`, `yolcuYolu` (tek parça), adres kalıpları
  - `js/ekranlar/harita.js`: `haritaSayfasi`, `durakHtml`, `madalyonHtml`, `siradakiSeviye`, `siradakiIs`, `motifHtml`, `resimHtml`, `gecisHtml`, `yolcuHtml`, `yuru`, `konumaKaydir`, `kaydirmaIzle` (dönem göstergesi), `kursRozetiHtml`, `kursPenceresi`, `durakPenceresi` (1.89 "G2"), `motifPenceresi`, `motifEseri`, `kapakDoldur`, `motifKapakDoldur`, `olaylariBagla`
  - `js/bolum.js`: `bolumKaydi`, `gectiMi`, `yildizSayisi`, `bolumSonucuIsle`, `gorulenGruplar`, `tanismaGrubuGoruldu`, `tanitimGoruldu`, `BOLUM_SORU`, `BOLUM_GECME` (bölümleri kurmak ve kilitler C2'nin `CalisDersKurallari`'nda)
  - `js/ekranlar/pekistir.js` (bölüm dalı): `konuTanismaGoster`, `kartCiz` (`tanitimIsaret`), `kartiBitir`, `sergiyeEkle`, `grupOzeti`, `bolumOzeti`, `seviyeTamamHtml`, `tamamlananDonem`, `pkUst`, `kipKisa`, `BOLUM_SV_AD`, `BOLUM_YONELME`
  - `js/zaman.js`, `js/ekranlar/zaman.js` (hepsi)
  - `css/app.css`: `.harita-ust`, `.harita-ozet`, `.kurs-rozet*`, `.harita-vakit`, `.harita-zaman*`, `.harita-durak*`, `.durak-halka`, `.durak-yildizlar`, `.durak-kilit`, `.durak-etiket`, `.harita-gecis-yazi*`, `.harita-resim.sepya`, `.harita-pencere*`, `.hp-kapak*`, `.hp-basla`, `.kurs-pencere`, `.kurs-siradaki`, `.motif-kapak`, `#uygulama .hp2*`, `.ozet`, `.grup-ozet`, `.bolum-sonuc`, `.sergi-*`, `.asi*`, `.seviye-tamam`, `.st-*`, `.skor*`, `.yol*`, `.durak-nokta`, `.durak-ad`, `.gecis*`, `.sonuc-harita`, `.zm-*`
  K7 farkı: `git -C /tmp/sa log a866b86..HEAD -- js/harita.js js/bolum.js js/ekranlar/harita.js js/ekranlar/pekistir.js js/zaman.js js/ekranlar/zaman.js css/app.css`
- **Çekirdek** (`NoraCekirdek/Yolculuk/`):
  - `YolculukHaritasi.kur`: durakların dönemi, meydanı, sembolü, ölçüsü, kilit yazısı ve kaydı (`haritaKur` + `bolumDurumlari`, İş 191 ders kapısıyla). `YolcuPatikasi`: öğrencinin patikası, süresi, pozu. `ZamanKadrani`: `yasayanlar`, `yogunluk`, `yuzyilEvresi`, başlangıç yılı.
  - `BolumTuru.swift` (G5b'de yeniden): `BolumKurallari` (kayıt, yıldız, `sonucuIsle`, `grubuGoruldu`, `tanitimGoruldu`, `gorulenGruplar`), `BolumSonucu`, `BolumTuru` (pekiştirme turu `TurKaydi` + yalnız ilk denemelerin sergisi + bitişte kayıt; `baslik` = `kipKisa`, `tanismaYazilari`).
  - Kâhin `node Testler/kahin/yolculuk.mjs /tmp/sa` (sitenin kendi modülleri) → `Ornekler/yolculuk/cevaplar.json`: bütün durakların adı, sanatçıları, grupları, yeri, sembolü, kilit yazısı, yıldızı; yedi yılın evresi ve yaşayanları; 75 cetvel çubuğu; grup ve tanıtım işaretleri; beş `bolumSonucuIsle` dönüşü (G5b ekledi; öbür cevaplar aynı kaldı). `YolculukTests` (3 test). `Testler/kahin/yolculuk-olculeri.mjs` hesaplanmış ölçüleri yazar (CI'da yalnız bu dalda ayrı iş).
- **Ekranlar** (`NoraSanat/Ekranlar/Yolculuk/`):
  - `YolculukSekmesi.swift`: harita (dokuz dönem alttan üste; köprülerde yüzyıl, elmaslı çizgi, ad, "n bölüm · k açık"; son açık durağın üstü sepya), durak madalyonu (halka genişlik + 34, yıldız / 3 pirinç; üç yıldız; kilitlide kesik halka ve kilit; `scale 1.14`), "buradasın" etiketi, öğrenci ve yürüyüş, saklı motif alanları, sabit kurs rozeti, gündüz/gece, ortadaki döneme göre değişen dönem göstergesi. Açılışta "buradasın" durağının üstü ekranın %55'inde (`konumaKaydir`).
  - `YolculukPencereleri.swift`: sekme çubuğunun 10 üstünde yüzen, aşağı çekince kapanan kartlar: `DurakPenceresi` (hp2: bulanık kapak zemini, kapak, tek beyaz düğme, gruplar, seviyeler, Orta eserleri, Akım sayfası; kilitlide kilit yazısı ve "Derse git"), `KursPenceresi` (Türkçe konu adı `konular_tr.json`, "k sanatçı açılacak", İşlendi yap, Bütün konular), `MotifPenceresi` (yaldız çerçeveli eser ve künye levhası, dokununca görüntüleyici; uzun hikâye `harita_motifler.json`).
  - `BolumTuruEkrani.swift`: `BolumOyunu` (tur `noraYolculuk-<id>`'ye yazılır, yarım kalırsa aynı seviyede sürer). Tanışma ve sorular Çalış'ın `TanismaGorunumu` / `KartGorunumu`'yla (sitede de aynı pekiştirme ekranı); tur sonu yerli: `GrupOzeti`, `BolumSonucuGorunumu` (sergi duvarı, madalyon, yıldızlar, dönem kutlaması, skor, salonlar, geçiş hapları).
  - `ZamanEkrani.swift`: **Galeri'nin sekmesi** (`GaleriYolu.zaman`, `#/zaman`; G3'ün Safari yaprağı kalktı): yapışkan panel, cetvel (çubuklar, çentikler, ibre, kenarlarda solma), akım akım liste.
- **Ortak dosyalarda küçük değişiklikler:**
  - `Calis/Pekistir/PekistirmeModeli.swift`: isteğe bağlı `disEylem`, `turBasligi`, `tanismaYazilari` (yalnız Yolculuk verir; Çalış'ta davranış aynı). `KartGorunumu`, `TanismaGorunumu` başlığı ve tanışma yazılarını buradan alır.
  - `Galeri/GaleriSekmesi.swift`: `GaleriYolu.zaman`; `SiteBolumu` ve `SFSafariViewController` kalktı.
  - `Hatirlatici.swift`: DEBUG `-izinSorma` (CI'da bildirim izni penceresi çıkmasın). `NoraSanatApp.swift`: DEBUG `YolculukProva.siteyiHazirla()` (eski Obj-C kurucu `YolculukSiteProva.m` silindi).
  - `Gecis.swift`'e dokunulmadı: **Yolculuk hâlâ yerli değil**; denetimden sonra Claude ekler.
- **CI karşılaştırması:** `-yolculukProva <ad>`; solda site (`-yalnizSite`), sağda yerli (`-yerliSekme yolculuk`; Zaman `-adres "#/zaman"` ile yerli Galeri'de). Hazır olunca `tmp/yolculuk-hazir`. Görüntüler `yan-yana-yolculuk-<ad>.png`: harita, zaman, kurs, motif, kilit, durak, tanisma, soru, cevap, grup-sonu, sergi, seviye-tamam. Tur provaları durak 4-1'de (Erken Rönesans), ilerleme yerlide yalnız bellekte; sitede sonda `geri-yukle`. Her açılışta `-izinSorma`.
- **Bilinen farklar / kalan:**
  - Hareketler: durakların yere konması, nabız, kıvılcımlar ve ışık sütunu, köprülerin kaydırmaya bağlı sis/yarık hareketi, sergide asılış ve sallanma (`sallanma.js`), yıldızların sırayla gelişi, yaldız yaprakları yok. Gündüz/gece geçişi anında.
  - Sembollerin ayak ölçümü (`ayakOlc`) yok: halka sembolün ortasında. Kontur filtresi (`#durak-kontur`) yerine açık bir gölge.
  - "Buradasın" hapı (şimdiki durak ekrandan çıkınca) yok. Köprü adları dönemin harfiyle (`harfUygula`) değil, Bodoni.
  - Sergide çerçeve türleri (`cerceveTipi`: kemer, tabernakel, barok…) yok, hepsi vurgu degradesi. "Hareketi aç" düğmesi yok.
  - Bölüm turunda sekme çubuğu görünür kalır (sitede de görünür).
- **Tuzaklar:**
  - `.position` uygulanan görünüm bütün kabı kaplar: `scrollTo` hedefi olarak dolguyla yerleştirilmiş ayrı 1×1 görünüm (`"konum"`) kullan.
  - Tur kaydı `BolumTuru` Codable; yeni alan eklersen isteğe bağlı yap (eski kayıt çözülemezse tur sıfırdan başlar).
- **CI:** a3a4da5 yeşil (https://github.com/emrymn/nora-sanat/actions/runs/45038413846): çekirdek 115 test (1 atlanan), derleme, bütün görüntüler. İlk koşu derlemede kaldı (`AkisDuzeni` adı Ben'dekiyle çakışıyordu → `OrtaliAkis`). On iki `yan-yana-yolculuk-*.png`'ye bakıldı: kurs, motif, durak, kilit ve Zaman sitedekiyle neredeyse birebir (aynı kart, yazı, renk, kırılım); tanışma, soru, cevap aynı bileşen (sorulan eser rastgele, farklı); grup sonu, sergi, seviye tamam sitenin düzeninde; hiçbirinde izin penceresi yok. Sonra düzeltilen: harita "buradasın"a kaymıyordu (ilk `scrollTo` düzenden önce; sitedeki gibi iki kez), grup sonu başlığı 48 → 40.


**Denetim (G5):** Claude, 2026-11-22 — **onay** (PR #20 yorumu). Linux'ta 115 test geçti; `yolculuk.mjs` site deposunda (`a866b86`) yeniden çalıştırıldı, çıktı `yolculuk/cevaplar.json` ile aynı. İlk ara denetimin 11 maddesi G5b'de yapıldı: 12 yan yana görüntüde harita, durak, kilit, kurs, motif, grup sonu, seviye tamam, sergi ve Zaman sitedekine çok yakın; Zaman Galeri'nin altında; bildirim penceresi yok; `.m` dosyası kalktı. Kalan küçük farklar (Z3'e): harita ilk kaydırma konumu ve üstteki durak simgesi; Tanış'ta sitede eser tam genişlik en üstte, yerlide üst şerit + başlık + çerçeveli eser; grup sonu başlığı yerlide büyük (3 satır, sitede 2); soru/cevapta eser sitedekinden küçük; sergide "Hareketi aç" düğmesi yok.

### Z3a · Yolculuk cilası (ChatGPT)

**Devir notu:** [PR #27](https://github.com/emrymn/nora-sanat/pull/27). Kaynak `sanat-atlasi@a866b86`, `js/ekranlar/harita.js`, `js/ekranlar/pekistir.js`, `js/sallanma.js` ve `css/app.css`.
- Harita dönemlerin yerleşimi tamamlandığında şimdiki durağın üst kenarına kayar. Kurs hapının yanındaki madalyon aynı durağın penceresini açar.
- Tanış ekranında tam genişlikte eser önce gelir. Küçük eser seçimi, büyütme ve sanatçılar arasında ilerleme korunur.
- Grup özeti başlığı 34 pt. Soru görseli ekran yüksekliğine göre, cevap görseli de başlık, seçenekler ve cevap yaprağından kalan alana göre boyutlanır.
- Sergide hareket düğmesi tablolara yer açar. Telefonda hareket açıldıktan sonra eğim asılara yansır. Hareketi azalt ayarı etkinse veya eğim kapalıysa algılayıcı başlamaz.
- Telefonda haritayı açıp madalyona dokun, bir grupla tanış, soruyu yanıtla ve sergide hareketi açıp telefonu eğ. Görünüş karşılaştırması için CI arşivindeki `yan-yana-yolculuk-{harita,tanisma,grup-sonu,soru,cevap,sergi}.png` dosyaları kullanılır.

### C5 · Çevrimdışı görseller (ChatGPT şeridi; kullanıcının isteğiyle Claude)
**Site kaynakları:** `js/devasaOnbellek.js`, Ayarlar'daki "En büyük kopyaları telefona indir" (`js/ekranlar/ayarlar.js`), `js/gorsel.js`, `js/eserler.js` `gosterilenGorseller`.

**Kapsam:** Arka planda indirme, boyut ve ilerleme göstergesi, durdurma, silme. İndirilenler uygulamanın görsel önbelleğinde önce kullanılır, internet yokken de görünür.

**Devir notu:** Claude, 2026-11-22 · [PR #21](https://github.com/emrymn/nora-sanat/pull/21) · dal `claude/eager-ramanujan-l5weox` (oturumun zorunlu dalı). C şeridi işi; kullanıcının isteğiyle Claude yaptı.
- **Kaynak:** sanat-atlasi `a866b86` (site 1.90.3). Taşınanlar:
  - `js/gorsel.js`: `devasaSuz`, `suzulduMu`, `devasaAdresleri`, `telefonAdresleri`, `tahminiBayt`, `telefonToplamBayt`, `B_ORTALAMA_BAYT`, `K_ORTALAMA_BAYT`
  - `js/eserler.js`: `gosterilenGorseller`
  - `js/ekranlar/ayarlar.js`: Ayarlar'daki `data-test="devasa-indir"` bölümü, `devasaBilgisi`, `devasaGoster`, `devasaIndir` (parça seçimi, `d.devasaIndirme`, bitiş kuralları), `devasaSurdur`, `devasaSil`, durdurma
  - `js/devasaOnbellek.js`: `kaliciYaz/Oku`, `kaliciAdresler` (listede olmayanların silinmesi, %20 koruması), `kaliciSil`, `defterAdi` (dosya adı kalıbı), `PARCA`
  - `css/app.css`: `.ayar .dugme`, `progress`, `.mesaj`, `.mesaj.hata`, `.mesaj.tamam`
  K7 farkı: `git -C /tmp/sa log a866b86..HEAD -- js/gorsel.js js/eserler.js js/ekranlar/ayarlar.js js/devasaOnbellek.js`
- **Çekirdek** (`NoraCekirdek/Cevrimdisi/`):
  - `CevrimdisiListe`: indirme listesi sitedeki sırayla (en büyük kopyalar, en büyüğü olmayanların 1280'likleri, bütün 400'lükler, kalan 1280'likler), `tahminiBayt`, `toplamBayt`, `parca(telefonda:)` (parça planı: ~0,7 GB ya da 1000 dosya, kaçıncı / kaç parça). Bugün: **5624 eser, 19 402 dosya, 21,0 GB, 33 parça** (iş tablosundaki "321 MB" eskiydi).
  - `CevrimdisiDurumu` (`d.devasaIndirme`, `bitir`), `CevrimdisiGorunum` (Ayarlar'ın açıklaması, iletisi, ileti rengi, İndir / Durdur / Telefondan sil düğmeleri, çubuk), `gb`.
  - `CevrimdisiDepo`: Application Support/CevrimdisiGorseller (Caches değil: iOS yer daralınca silmesin; iCloud yedeğine girmez). Dosya adı adresin türü ve adı (`d-<ad>[-sürüm].jpg`, `b-…`, `k-…`): klasörün listesi hangi adreslerin telefonda olduğunu söyler, defter gerekmez. `telefondakiler` listede olmayan eski sürümleri siler (sitedeki %20 korumasıyla).
  - `SiteKatalogu.gosterilenGorseller()`; `SiteKatalogu.onbellekSirasi` ve `GorselAdresleri.devasaListesi` eklendi (sıra için; T1 dosyalarında küçük değişiklik).
  - `GorselDeposu` (T3): bir adresi önce `CevrimdisiDepo`'da arar (`veri`, `diskte`). `UzakGorsel`, görüntüleyici ve büyük kopya hep buradan geçtiği için indirilenler internetsiz de görünür.
- **Uygulama** (`NoraSanat/Ekranlar/Ben/`):
  - `CevrimdisiIndirici.swift`: arka plan `URLSession` (`com.emrymn.norasanat.cevrimdisi`). Bir parçanın dosyaları birden verilir (aynı sunucuya 3 bağlantı, 90 sn zaman aşımı), parça bitince sıradaki başlar; uygulama arka plandayken ve iOS onu kapatınca da sürer, iş bitince iOS uygulamayı uyandırır, sıradaki parça orada verilir. Kullanıcı uygulamayı kaydırıp kapatırsa iOS görevleri iptal eder: açılışta kaldığı yerden sürer (sitenin `devasaSurdur`'u; işaret `UserDefaults` `cevrimdisi.surdur`, durum `cevrimdisi.durum`, liste `Application Support/CevrimdisiListe.json`). İnen dosya, yanıt 2xx ve `image/` ise temsilcide hemen yerine taşınır; yer yoksa indirme durur ("Telefonda yer kalmadı").
  - Açılışta sitenin eski indirmesi durdurulur ve sürdürme işareti (`sanat-atlasi:devasa-surdur`) silinir: gizli site artık arkada ayrıca indirmez. "Telefondan sil" sitenin eskiden IndexedDB'ye indirdiklerini de siler.
  - `BenCevrimdisi.swift`: bölüm `CevrimdisiIndirici` ve `CevrimdisiGorunum`'la; sıra sitedeki gibi (açıklama, düğmeler, çubuk, ileti). **C4b tuzağı kalktı:** Ayarlar açılınca gizli site artık `#/ayarlar`'a gitmiyor, bölüm sitenin sayfasını okumuyor.
  - `NoraSanatApp.swift` (ortak, küçük): `@UIApplicationDelegateAdaptor(NoraSanatUygulamaTemsilcisi.self)` (`handleEventsForBackgroundURLSession`; açılışta `baslat()`).
- **Kâhin:** `Testler/kahin/cevrimdisi.mjs` → `Ornekler/cevrimdisi/cevaplar.json`. Önce canlı sitenin veri dosyalarının `Ornekler/site_verisi/`'ndekilerle aynı olduğunu denetler (Swift testi listeyi oradan kurar). Sınananlar: listenin sayıları, **19 402 adresin sıralı MD5'i** ve her 97. adres, toplam bayt, `tahminiBayt`; sekiz "telefondakiler" kümesiyle parça planı (`devasaIndir`'in parça kodu kâhinde aynen); Ayarlar'ın açıklaması (telefonda 0 ve 5 görsel: sitenin IndexedDB'sine sahte kayıt) ve on indirme durumunun iletisi, ileti sınıfı, düğmeleri, çubuğu (sayfa her durumda yeniden çizilip okunur). `CevrimdisiTests` (8 test); Linux'ta paket testleri: 96 test, 1 atlanan. Listenin sırası bilerek bozulunca yakalıyor.
- **Bilinçli farklar:**
  - Açıklamanın "Wi-Fi’de indir." sonrası: sitede "her parçadan sonra uygulama kendini yenileyip…, iPhone kapalı uygulamanın indirmesine izin vermiyor"; uygulamada "uygulamadan çıksan da arka planda sürer; kaydırıp kapatırsan bir dahaki açışında kaldığı yerden devam eder" (`CevrimdisiGorunum.indirmeNotu`). Test o cümleye kadar karşılaştırır.
  - Parça bitince sitede sayfa yenilenir; burada sıradaki parça hemen başlar ("Parça 2 / 33 bitti · … Sıradaki parça başlıyor…").
  - Sitenin indirme izi / hata günlüğü (`izBirak`, `hataEkle`, `depoDurumu`, defter doğrulaması) yok: dosya sistemi güvenilir, defter gerekmiyor. "Kaydedilemedi" iletisinde sitenin hata adı yerine dosya sistemi hatası yazar.
  - Ekran açık tutma (`wakeLock`) yok: arka planda indiği için gerek yok.
  - Sitenin önceden IndexedDB'ye indirdikleri Swift'e taşınmaz (WebKit deposundan GB'larca veriyi köprüden geçirmek pratik değil); yerli ekranlar onları kullanmaz, taşınmamış site sekmeleri kullanmaya devam eder. Telefonda ikisi birden yer kaplayabilir; "Telefondan sil" ikisini de siler.
- **Tuzaklar:**
  - Arka plan oturumu tek kimlikle kurulur (`baslat()`, bir kez). Uygulama arka planda yeniden açılınca görevlerin sonuçları görev listesinden önce gelebilir (`erkenBiten`).
  - CI simülatöründe arka plan oturumu her dosyada `NSURLErrorDomain -1` (bilinmeyen hata) veriyor (arka plan aktarım servisi sanal makinede çalışmıyor). Böyle bir oturum hatasında (`-1`, `-996`, `-997`, paylaşılan kap) o dosya uygulama içi oturumla yeniden denenir ve o açılış boyunca uygulama içi oturum kullanılır (arka plana geçince `beginBackgroundTask` ile biraz süre). Telefonda arka plan oturumunun gerçekten çalıştığı (uygulamadan çıkınca sayının artması) yalnız telefonda sınanabilir; README'deki deneme listesinde.
  - Liste 19 bin adres: `toplamBayt` bir kez hesaplanır; her çizimde listeyi dolaşma.
- **CI:** 4ae9e00 yeşil (https://github.com/emrymn/nora-sanat/actions/runs/45012346929).
  - `yan-yana-ayarlar-cevrimdisi.png` (`-benKaydir cevrimdisi`, solda site): başlık, açıklama (sayılar aynı: 5624 eser, 19402 dosya, 21,0 GB, Telefonda: 0 / 19402), İndir düğmesi sitedeki gibi; yalnız "Wi-Fi’de indir." sonrası bilinçli farklı. OCR "Telefonda: 0 / " denetler.
  - `c5-cevrimdisi-indi.png` (`-cevrimdisiIndir -cevrimdisiParca 2`): iki en büyük kopya gerçekten indi (`d-8f8ae43f7bffc40f.jpg` 4,7 MB, `d-00061aac1c2ec3d5.jpg`), ekranda "Telefonda: 2 / 19402", "Telefondan sil" ve "Parça 1 / 3213 bitti". CI dosya sayısını ve OCR "bitti"yi denetler.
  - İlk koşular: arka plan oturumu simülatörde `NSURLErrorDomain -1` verdi (iki dosya da hata) → uygulama içi oturuma geri dönüş eklendi (tuzaklarda).
  - Öbür görüntüler (Ben, Galeri, Çalış, T5) eskisi gibi alındı.

**Denetim (C5):** Claude, 2026-11-22 — **onay** (PR #21 yorumu). Linux'ta 96 test geçti. `cevrimdisi.mjs` canlı sitede yeniden çalıştırıldı: cevaplar örnekle aynı (19 402 adresin sıralı MD5'i dahil). `yan-yana-ayarlar-cevrimdisi`: bölüm sitedekiyle aynı (yalnız bilinçli farklı indirme notu); `c5-cevrimdisi-indi`: iki en büyük kopya gerçekten indi, "Telefondan sil" ve ilerleme iletisi görünüyor. C4b'nin `#/ayarlar` tuzağı kalktı. Arka plan oturumunun telefonda çalıştığı yalnız telefonda sınanabilir (README).

### T5 · Hareket izni penceresi çıkmasın (Claude)
- Sorun: site (ya da yerli koddan çağrılan betik) `DeviceMotionEvent.requestPermission()` isteyince iOS'un "Harekete ve Yöne Erişmek İstiyor" penceresi çıkıyordu (C4b'nin ilk CI'ı, G2b'nin 5743b49 koşusu). `WebKabugu`'daki temsilci `.grant` dönüyordu ama `async` biçimiydi.
- Yapılan: temsilci tamamlama bloklu biçime geçti. CI: `-yalnizSite -hareketIzniDene` ile site izin ister; sonuç `granted` olmalı ve ekranda pencere (OCR "Erişmek") olmamalı (`t5-hareket-izni.png`).

**Devir notu:** Claude, 2026-11-21 · PR #17 · dal `claude/T5-hareket-izni`.
- `NoraSanat/WebKabugu.swift`: `Koordinator.webView(_:requestDeviceOrientationAndMotionPermissionFor:initiatedByFrame:decisionHandler:)` → `.grant`. DEBUG `-hareketIzniDene`: sayfa yüklenince `requestPermission()` çağrılır, sonuç `tmp/hareket-izni`'ye yazılır.
- CI (6a123c4 yeşil): "hareket izni: granted", görüntüde pencere yok. Bu adım artık her PR'da koşar; temsilci bozulursa CI kırmızı olur.
- Not: eski `async` biçimin neden yetmediği kesin değil (iki koşuda pencere çıktı, her koşuda değil). Yeni biçimle izin isteği hiç bekletilmeden cevaplanıyor.
- Telefonda: Bugün'de "Telefonu eğince tablo oynasın" açıkken uygulamayı kapatıp aç; izin sorusu çıkmamalı.

### T6 · Çalış yerli sekme (Claude)
- C1 + C2 + C3 bitti; Çalış `Gecis.tasinanlar`'a girer (`CalisGecisi.sekmeler`, `CalisSekmesi.swift`; DEBUG `-yalnizSite` ile site).
- CI: sitenin pekiştirme görüntüsü (`10s-site-pekistirme`) artık `-yalnizSite` ile; `4-url-calis` (widget → `norasanat://calis`) yerli Çalış'ı açar.

**Devir notu:** Claude, 2026-11-22. Bağlantılar C2/C3'te hazırdı (`yerliAdres[.calis]`, `yenidenDokunma`, `.sekmeCubuguGizli`); yalnız kayıt ve CI. Yerli olmayan sekmeler: Bugün (G4) ve Yolculuk (G5).

### T7 · Bugün ve Yolculuk yerli sekme (Claude)
- G4 + G4b ve G5 bitti; `BugunGecisi`, `YolculukGecisi` `Gecis.tasinanlar`'a girer. **Beş sekme de yerli**: site görünmez, yalnız ilerleme köprüsü için arkada (Z2'ye kadar). DEBUG `-yalnizSite` ile site.
- `SiteRotalari.yerliSekme` (testli): sitede sekmesiz sayfalar da yerli sekmeye gider: `#/pekistir/…` (tur, ders adımları; C3 #24 notu) Çalış'a, `#/karsilastir/…`, `#/akim-karsilastir/…` Galeri'ye. `#/pekistir/bolum/<id>/<seviye>` (Yolculuk bölüm turu) nil. `Gezgin.git` → `yerliyeGit` bunu kullanır: Galeri'deki "Pekiştir" (`#/pekistir/donem/<akım>`) T6'dan beri gizli siteye gidiyordu, artık yerli Çalış'ta turu açar.
- `SiteRotalari.secim`: sitenin bildirdiği adres öncekiyle aynıysa seçim değişmez. Bugün yerli olunca sitenin açılıştaki "#/" bildirimi widget'la açılmış sekmeyi Bugün'e çeviriyordu.

**Devir notu:** Claude, 2026-11-22. Bilinen: siteden yerli Yolculuk'a gelen adres yalnız haritayı açar (durak/bölüm adresle açılmaz).

### T8 · CI'ı paralel makinelere böl (Claude)
- Ekran görüntüsü adımı tek simülatörde sırayla ~55 dk (102 görüntü; G5 ile ~70, sınır 75). Uygulama bir kez derlenir (artifact), Ben / Galeri / Çalış+dersler / Bugün / Yolculuk / genel kontroller ayrı macOS işlerinde aynı anda çekilir. Depo açık: macOS dakikası ücretsiz.
- `derle` işi: kâhinler, paket testleri, derleme, uygulamanın içi; `.app` → `uygulama` arşivi. `ekran` matrisi (`galeri-1`, `galeri-2`, `calis`, `yolculuk`, `genel`, `ben`, `bugun`; uzunlar önce) her biri kendi simülatöründe `Testler/ci/ekran.sh <grup>`; görüntüler `ekranlar-<grup>` arşivinde (adlar eskisi gibi).
- Her grup temiz simülatörle başlar: ilk açılış, sonra (Ben, Galeri, Çalış, Yolculuk) T2'nin deneme ilerlemesi. Yeni ekran adımı eklerken ilgili grubun işlevine yaz; widget adresi (`4-url-calis`) `genel`in sonunda kalmalı.
- PR'ların CI'ını beklerken tek bir "derle" yerine bütün kontrol koşularına bak (8 iş).
- İlk koşu (c14c543): derle 3 dk; gruplar 10–23 dk; hesapta aynı anda çalışan macOS işi sınırlı (başka PR'ların CI'ıyla paylaşılıyor), bu yüzden toplam 51 dk. Galeri (23 dk) ikiye bölündü.

### Z3c · Galeri ve Çalış zemininde tablonun iki rengi (Claude)
- Kullanıcının isteği (2026-11-22): "başyapıtlarda arkaplanda ışıklı hale vardı… renk süzmeleri şeklinde". Kaynak: kullanıcının tasarım tuvali "Başyapıt Sayfası — Bütüncül Tasarım" (2026-11-16, Galeri · Başyapıtlar ve 1 · Açılış): `.zemin`'de tablonun iki renginden süzme, sol üstte %24 → %6 → 0 (120% 60%), sağ altta %16 → 0 (90% 50%). Sitede bu tek renge (vurgu) indi, İş 192'de üçte birine düştü (%10/%5). **Bilinçli fark, yalnız uygulama** (kullanıcı seçti).
- `TabloRenkleri.cift` (çekirdek, testli): tablonun 24 × 24 kopyasında 12 ton dilimi; ikisi de ağır ve en az 60° ayrık ikili, ağır olan sol üste; tasarımdaki açıklık/doygunluğa getirilir. Elçiler: kırmızı-kahve + zeytin yeşili (perde küçük kopyada zeytin).
- Kullanıcı: "o süzmeyi Çalış ve Galeri kısmının bütün arka planlarında istiyorum". Tasarım tuvalinde de Galeri · Akımlar (altın + mavi, Giotto) ve Çalış (mavi + altın) aynı zeminde.
- `SayfaZemini(tablo:alan:)`: sayfanın ana tablosundan iki süzme (Gündüz'de %60'ı). Ana tablo: Akımlar'da çarkın seçili salonunun kapağı, akım salonunda en bilinen eser, sanatçı sayfasında en bilinen eseri, konu sayfasında kapak, Başyapıtlar'da öne çıkan kartta görünen tablo, başyapıt sayfasında o tablo. Çalış'ın her sayfasında bugünün dersinin kapağı. Ana tablosu olmayan sayfalar (arama, koleksiyon, konular, bütün eserler, karşılaştırmalar) bölümde son bakılan tablonun renklerini sürdürür (`ZeminTablosu`); hiç yoksa eski tek renkli hale.
- Çalış'taki eski üst hale (`CalisSayfaHalesi`) kalktı.

### Z2 · Swift'e devir (Claude)
**Kapsam:**
- İlerleme tek seferlik Swift deposuna taşınır (Application Support'ta JSON; şema aynı kalır, yedek uyumlu).
- WKWebView ve `WebKabugu` kalkar.
- `TekrarKoprusu`'nun işi `Hatirlatici`'ye geçer: sayılar doğrudan Swift'ten hesaplanır.
- App-Bound Domains kaldırılır.

**Plan (kullanıcı onayladı, 2026-11-22):** üç PR.
- **Z2a · kurallar** (uygulama değişmez): `IlerlemeKurallari` (js/depo.js doğrulama, varsayılan, yedek metni/çözümü, günlük, son çalışılanlar, yedek hatırlatması, en yeni kayıt, geliştirici modu) ve `IlerlemeDosyasi` (Application Support'ta `ilerleme.json` + `onceki.json`, artan `kayitNo`, çakışma, bozuk kaydı saklama, okunamazsa kilit).
- **Z2b · geçiş**: ilk açılışta site ilerlemesi bir kez okunup Swift dosyasına yazılır (site verisi silinmez). `IlerlemeKoprusu` aynı arayüzle dosyaya döner; Ben'in site betikleri (yedek, geri yükleme, ayar bilgisi, hareket izni…), rozet, tema/hareket ayarları ve `TekrarKoprusu` sayıları Swift'ten. Site yalnız taşıma için yüklenir.
- **Z2c · temizlik**: `WebKabugu`, köprüler, App-Bound Domains kalkar; site yalnız DEBUG `-yalnizSite` ile (CI karşılaştırmaları).
- Kullanıcı Z2b'yi yüklemeden önce Ben → Ayarlar → Yedekle ile yedek alır; yükledikten sonra işlenen konular, tekrar sayısı ve yarım turun aynı olduğuna bakar.

**Z2a devir notu:** Claude, 2026-11-22.
- `NoraCekirdek/Ilerleme/IlerlemeKurallari.swift`: kurallar JSONDeger üzerinde, sitenin alt doğrulamaları dahil (karisanlar, seviyeler + birleşen akımlar, dersler, geçmiş, koleksiyon, harita görülenleri, bölümler, bildirimler). JS ayrıntıları birebir: `parseInt`, doğruluk, `{...x}` yayılımı (dizi/metin), `Math.round`, UTF-16 sıralama ve uzunluk. Bilinmeyen üst düzey alanlar sitedeki gibi atılır (Swift'e özel her şey `ayarlar` içinde durmalı: ör. `calis.tur`).
- Kâhin `Testler/kahin/depo.mjs` (Node, tarayıcısız): 413 doğrulama vakası (96'sı sitenin hata metniyle), 25 yedek metni, 15 çözüm, 57 küçük kural, 20 en yeni kayıt, 12 geliştirici aç/kapat. Hepsi aynı.
- Tuzak: sitenin doğrulaması tam sabit değil (`derslerDogrula` günü olup ilerlemesi 0 olan adımı ilk geçişte `{i:0}` bırakır, ikincide siler); test "iki geçişten sonra sabit".
- `IlerlemeDosyasi` testleri: yaz/oku, önceki kopya, çakışma, bozuk ana kayıttan öncekine dönüş (bozuk dosya saklanır), hiçbir kopya okunamazsa kilit.

**Z2b devir notu:** Claude, 2026-11-22.
- `IlerlemeKoprusu` (`oku`, `yaz`, `degistir` aynı): kayıt `Application Support/Ilerleme/ilerleme.json`. İlk çağrıda dosya yoksa sitenin `d.ilerleme`'si okunup doğrulanır ve yazılır (taşıma; site kaydı okuyamayıp kilitlediyse `kayitKilitliMi` taşınmaz, `.kilitli`). Site açılmazsa `.siteYok`, sonraki çağrıda yeniden denenir; boş ilerleme hiç yazılmaz.
- **Ayna:** her yazımdan sonra `aynaBetigi` kaydı sitenin belleğine ve deposuna yazar (`kaydet`, `temaUygula`). Sitenin hâlâ okuduğu şeyler bu sayede doğru: `TemaKoprusu` (renkler), `SekmeCubuguKoprusu.rozet`, `TekrarKoprusu` (localStorage), Ben'in site betikleri (`benBetigi`), CI'daki `-yalnizSite` karşılaştırmaları. Site betiği çalıştırmadan önce `aynaBitsin()`.
- Swift'e geçenler: Yedekle (`yedekAl`: `sonYedek` + `yedekMetni`), yedeği denetle (`yedekCoz`), Geri yükle (`geriYukle`: numara denetimi, kilit açılır), Geliştirici modu (`gelistirici`; konu/bölüm listeleri hâlâ siteden), hızlı ayarlar (`SekmeCubuguKoprusu.ayarlar/yaz`).
- Sitenin yarım oturumu (`d.yarim`) taşınmaz: yerli turlar zaten `ayarlar['calis.tur']`'da. Yedekteki `yarimOturum` yok sayılır.
- Kâhin `ilerleme_koprusu.mjs`: taşıma okuması ve ayna canlı sitede (Chromium) geçti.
- Z2c'ye kalan site okumaları: `TemaKoprusu` (renkli Gündüz, tablonun vurgusu: js/renk.js), rozet (`turBilgisi`), `TekrarKoprusu` (takvim), Ben: ayar bilgisi, günün sanatçısı değiştirme, hata günlüğü, elle odaklar, hareket izni, geliştirici listeleri; `BugunDeposu` odak/gündüz rengi.
- **Z2c-2 devir notu** (Claude, 2026-11-23): js/renk.js + js/gunduzRenk.js + kontrast Swift'te: `ResimRengi`, `GunduzPaleti` (`Tema/ResimRengi.swift`), `TemaRenkleri.hesapla/zeminHex`; kâhin `renk.mjs` (70 tablo, 200 renk). Uygulamada `NoraSanat/Kabuk/TemaHesabi.swift`: ayarlar kayıttan, vurgu günün tablosunun paletinden (sitenin `gununRengi`'si; görsel yoksa akım rengi), otomatik Gündüz tablonun renk ailelerinden; paletler UserDefaults'ta saklanır (açılışta beklemeden). `TemaKoprusu` ve themeColor gözlemi kalktı. Fark: site her ekranda o ekranın eserinden renk alır (`ekranRengi`); uygulama şimdilik her yerde günün rengini kullanır (daha önce de gizli sitenin o anki rengiydi).
- **Z2c-3a devir notu** (Claude, 2026-11-23): Ben → Ayarlar ve Bugün siteye sormaz. `OdakVerisi` (js/gorsel.js odak önceliği, `yuruyusEki`; `Bugun/OdakVerisi.swift`, testli), `GununSanatcisi.baska`, `GununTablosuCozucu.havuz`; uygulamada `ElleOdaklar` (UserDefaults; sitenin localStorage'ındakiler site yüklenince bir kez alınır), `BenDeposu.ayarBilgisi/baskaSanatci/siteSurumu/veriyiYenile/gelistiriciListeleri`. Kalkanlar: hata günlüğü ve Yenilikler bölümleri (sitenin kendi günlüğü ve sürüm notları), hareket izni (CoreMotion izin istemez), `d.oturum = null` / `temaUygula` betikleri. Kalan: "Sırayla ortala" sitenin görüntüleyicisini açıyor → Z2c-3b (yerli "Odağı işaretle"), sonra site kalkar.
- **Z2c-3b devir notu** (Claude, 2026-11-23): site uygulamadan kalktı: `WebKabugu.gerekli` (ilerleme dosyası yoksa — taşıma —, cihazdaki elle odaklar henüz alınmadıysa ya da DEBUG `-yalnizSite`) değilse `KokGorunum` siteyi hiç kurmaz; `hazirSite` beklemeden `siteYok`, ayna yapılmaz. Site yüklenince `IlerlemeKoprusu.siteYuklendi()` dosyadaki kaydı bir kez siteye yazar (CI'daki site karşılaştırmaları güncel veriyi görür). Görüntüleyicide yerli "Odağı işaretle" / "Bitti" / "Otomatiğe dön", Tuval çerçevesi ve odak durumu (geliştirici modunda ve `ortalama`'da); Ayarlar → "Sırayla ortala" yerli görüntüleyiciyi açar (`BenDeposu.yuruyusEserleri`). Sitenin cihazdaki deposu (localStorage, IndexedDB) silinmez: eski ilerlemenin yedeği olarak durur. Kalan Z3 işleri: site her ekranda o ekranın eserinden renk alır (`ekranRengi`), uygulama günün rengini; App-Bound Domains ve DEBUG karşılaştırma altyapısı CI için kalır.

**Z2c planı** (Claude, 2026-11-23; kullanıcı: "direkt sen yap hepsini"):
- **Z2c-1 · sayaçlar**: Çalış rozeti (`CalisKurallari.turBilgisi`), simge rozeti (`Gecmis.vadeSayisi`/`yarinVade`) ve tekrar takvimi (`TekrarTakvimi.hesapla`, kâhin `tekrar_takvimi.mjs`) Swift'te: `NoraSanat/Kabuk/SayacDeposu.swift`. `TekrarKoprusu.swift`, sitenin rozet/izin köprüleri ve `sekme_cubugu.mjs`'nin köprü bölümü kalktı.
- **Z2c-2 · renkler**: js/renk.js (`paletHesapla`, `vurguSec`, `renkTemasi`, `tonlariHesapla`) ve js/gunduzRenk.js (`resimdenPalet`, hazır paletler) Swift'e; `TemaDeposu` renkleri siteden değil ayarlardan ve günün tablosundan hesaplar.
- **Z2c-3 · site kalkar**: Ben'in kalan betikleri, Bugün odak rengi, Galeri/Ben bekleme betikleri; `WebKabugu` yalnız DEBUG `-yalnizSite`'ta.

### Z3 · Cila + yetişme (Claude)
**Kapsam:**
- K7'ye göre sitedeki değişikliklerin taşınması.
- Erişilebilirlik (VoiceOver, Dinamik Yazı).
- Son karşılaştırma: sitedeki her ekranla yan yana ekran görüntüsü.

**Devir notu:** –

### Z3b · Ders ve yazı cilası
- C3 (PR #24 yan yanası) ve G4b'deki "Tuzak"tan kalan farklar: Ders Gör ve Öğren adımlarının görünüşü, ortak `Yazi.Aile.satirOrani` (Newsreader).
- `Gecis.swift`, `Kabuk/`, `Ekranlar/Yolculuk/` ve `.github/workflows/ios-derle.yml`'e dokunulmaz.

**Devir notu:** Claude, 2026-11-22 · [PR #29](https://github.com/emrymn/nora-sanat/pull/29) · dal `is/Z3b-ders`. C şeridi işi; kullanıcının isteğiyle Claude yaptı.
- **Kaynak:** sanat-atlasi `a866b86`: `css/app.css` (`h1, h2, h3 { text-wrap: balance }`, `.ders-ust`, `.ders-gor .ders-ust`, `--ust-bosluk`, `.ders-gor-panel`, `.ders-gor-panel h2`, `.ders-alt-cubuk`, `.ders-madde`, `.ders-soru`), `js/ekranlar/ders.js` (`gorAdimi`, `ogrenCiz`, `altCubuk`).
  K7: `git -C /tmp/sa log a866b86..HEAD -- css/app.css js/ekranlar/ders.js`
- **Kök neden (Gör'de büyük eser + aşağıdaki panel, Öğren'de görünmeyen Açıklama):** Kabuk (`KokGorunum`) her yerli sekmeye sekme çubuğu kadar alt pay ekliyor (`safeAreaInset`, ~74 pt); adım ekranında çubuk gizliyken de kalıyordu. Gör paneli ve Öğren'in alt çubuğu 74 pt yukarıdaydı; Gör'de kamera alanı daraldığı için eser büyük, Öğren'de Açıklama alt çubuğun altında. `DersAdimEkrani` artık bu payı yok sayar (`ignoresSafeArea(.container, edges: .bottom)`) ve yalnız pencerenin alt güvenli alanını koyar (`safeAreaPadding`), sitedeki `env(safe-area-inset-bottom)` gibi. Kabuk'a dokunulmadı; çubuğu gizleyen öbür yerli ekranlarda da aynı pay olabilir (ör. Pekiştirme, Karşılaştır) → Z3'te Kabuk'ta genel çözüm (çubuk gizliyken pay 0).
- **Gör üst çubuğu:** `.ders-gor .ders-ust`'ta `--ust-bosluk` çubuğun kendi dolgusu ve `min-height: 52px` border-box: içerik ortalanmaz. `DersAdimUst(sahne: true)` en az yüksekliksiz (4 pt yukarı; site 77.3, yerli 81 → 77.3).
- **`CssBaslik` (`DersAdimOrtak.swift`):** çok satırlı serif başlık; her sözcük ayrı `Text`, `CssBaslikDuzeni` (Layout) açgözlü kırar, birden çok satırda satır sayısını artırmayan en dar genişliği arar (`text-wrap: balance`), her satırı CSS `line-height` yüksekliğinde, yazı ortada dizer. Bodoni'nin 1.525 em'lik kendi satırı artık başlık satır arasını açmıyor (C3'teki "SwiftUI eksi lineSpacing'i yok sayıyor" sorunu). Kullananlar: Gör başlığı (28/30.8), Öğren maddesi (27/31.05), Ayırt et sorusu (26/29.9). Erişilebilirlikte tek öğe (metnin tamamı). Başka ekranlardaki çok satırlı Bodoni başlıklar da buna geçebilir (gerekirse ortak bir yere taşınır).
- **`Yazi.Aile.satirOrani`:** Newsreader 1.0 → 1.0247 (G4b'deki ölçüm). Bugün'ün yerel `bugunOkumaSatiri`'si kalktı, iki yer `cssSatir(.okuma, …)`'ya bağlandı (Bugün görüntüleri piksel piksel aynı kaldı). Uzun okuma metinlerinde satır başına ~0.4 pt daralma: Galeri Karşılaştır'da Giotto sütunu sitedekiyle aynı yerde bitiyor (önce ~6 pt aşağıdaydı). Yolculuk da `cssSatir(.okuma)` kullanıyor, dosyalarına dokunulmadı.
- **CI 0f1c683 yeşil.** Yan yana: Gör (eser, başlık "Aziz Maxima ve Aziz / Ansanus ile Müjde (Triptik)", metin, noktalar, düğme) ve Öğren (başlık "Altın zemin ve ahşap / pano üzerine tempera", Açıklama, alt çubuk) sitedekiyle ±1–2 pt. Eski koşuyla karşılaştırma: Ben, Ayarlar, Bugün, Çalış ana/turlar/yük/salon, Galeri ana/konu/ara aynı; Ayırt et, İlerleme, Turlar'daki farklar rastgele seçilen resimler (düzen aynı).
- **Kalan:** dolu düğmenin rengi yerlide temanın `vurguAcik`'i, site o sayfada nötr `--vurgu-acik` (C3'ten, Z3). Öğren'de eserin alt yazısı (Archivo 13) bir sözcük farklı kırılıyor ("Sahneler ·" / "· 1235"). Kanıt kutusu ~2 pt aşağıda (Archivo'nun 1.088 oranı yuvarlaması).


**Denetim:** Claude, 2026-11-21 — **onay** (PR #12 yorumu).
- Linux'ta 75 test geçti.
- `sekme_cubugu.mjs` ve `kabuk_koprusu.mjs` canlı sitede yeniden çalıştırıldı: cevaplar aynı. Rozet köprüsü sitenin rozetiyle aynı (8 = 8).
- CI: `8-yerli-sekme` ile `8b-site-cubuk` alttan kesilip üst üste kondu; simgeler, yerleşim, hap, Çalış rozeti ve dişli dil birebir. `8c-hizli-ayar` sitenin üslubunda.
- 1–10 ve Ben görüntüleri eskisi gibi. Telefonda hiçbir sekme yerli değil, uygulama aynı.
- Hızlı ayar yaprağı kapsam dışı değil: sitenin çubuğundaki dişli dil onu açıyor.
### Z3p · İncele yeniden (Claude)
Sitenin İş 180'i (15 Kasım, commit `f185307a` "İş 180: İncele yeniden" ve sonrası): görüntüleyicinin İncele kipi numaralı noktalar,
alt panel ve Önceki/Sonraki/Bitir yerine yazısız kamera, buzlu yazı kartı ve ilerleme çubuğu. Hikâye kipi (İş 169) de aynı görünüm.

**Devir notu:** Claude, 2026-11-24 · [PR #52](https://github.com/emrymn/nora-sanat/pull/52) · dal `claude/Z3p-incele`. Kaynak: sanat-atlasi `cca62eb` (`KARARLAR.md` "İş 180",
`js/goruntuleyici.js` `incelemeBaslat`/`genelBakis`/`incelemeYaz`/`kartPayi`/`noktayaGit`, `js/ayrinti.js` `noktaOdagi`,
`css/app.css` sonundaki İş 180 bölümü). K7: `git -C /tmp/sa log cca62eb..HEAD -- js/goruntuleyici.js js/ayrinti.js css/app.css`
- **Çekirdek (`AyrintiKurallari`, `Ayrinti.swift`):** `noktaOdagi(..., alan: IncelemeAlani?)` (sitedeki `alan: { ust, alt }`):
  ayrıntı kartın ve düğmelerin dışındaki boşluğa sığar ve onun ortasına konur; kart varken kısa görsel de kayabilir, kenardaki
  ayrıntı kartın payı kadar fazladan kayar. Ayrıca `kartUstte` (ortası alt %38'de → kart üstte), `kartUstSatiri` ("2 / 6",
  "6 ayrıntı"), `halkaOrani`, `genelBakisKaymasi`. Testler: `GoruntuleyiciTests.testAlanliNoktaOdagiVakalar` (sitenin birim
  testi ve kenar vakaları; değerler sitenin `js/ayrinti.js`'iyle alındı), `testIncelemeKartiKurallari`,
  `testAlanliNoktaOdagiKahin` (kâhinin `alanliSahneler`'i; yoksa atlanır).
- **Kâhin:** `Testler/kahin/goruntuleyici.mjs`'e `alanliSahneler` (4 sahne × alan) ve her noktada `alanliOdaklar` eklendi.
  **Kâhin denetçide:** bu oturumda canlı siteye erişilemedi, `cevaplar.json` yeniden üretilmedi; `testAlanliNoktaOdagiKahin`
  şimdilik atlanır. Denetçi `node Testler/kahin/goruntuleyici.mjs` çalıştırıp cevapları eklesin.
  **Denetçi (2026-11-25):** kâhin sanat-atlasi `78a8d7c` (yerel sunucu) karşısında çalıştırıldı; `cevaplar.json`'a yalnız
  `alanliSahneler` ve `alanliOdaklar` eklendi (geri kalanı ve beş veri dosyası bire bir aynı), test artık atlanmıyor.
- **Görünüm (`AyrintiGorunumu.swift`):** `AyrintiNoktalariKatmani` görünmez 44 pt dokunma alanı (numara, halka, karartma yok).
  `IncelemeKarti`: buzlu kart (malzeme + `rgba(24,22,20,.52)`, saydamlığı azalt açıkken .92), Archivo üst satır, Bodoni 24/1.12
  başlık (`CssBaslik`), Newsreader 17 metin; başlığa dokununca katlanır. `IncelemeDugmeleri`: geri, parçalı çubuk (etkin parça
  2.4 kat), halkalı ilerle (60 pt). `IncelemeKucultDugmesi`: kapat düğmesinin solunda.
- **`Goruntuleyici.swift`:** kart tek örnek, ayrıntıya göre üste (üst çubuğun 12 altı) ya da düğmelerin 14 üstüne yaslanır; her
  adımda 0.45 s bekleyip süzülerek belirir (`keyframeAnimator`). Kartın, düğmelerin ve üst çubuğun çerçevesi sahnenin koordinatında
  ölçülür (`sahneCercevesi`), `kartPayi` sitedeki gibi (+12 ara). Kamera bir sonraki çizimi bekleyip (50 ms) kurulur, yeni istek
  eskisini iptal eder. Genel bakışta tablo kartın üstündeki boşluğa kayar; sürükleme bırakılınca oraya döner. İncelemede tablonun
  ışığı 0.85. Hareket azaltılmışsa (sistem ya da sitenin hareket ayarı) kamera ve kart anında.
- **CI:** `9b-incele-genel`, `9c-incele-ayrinti` (`-ekran goruntuleyici -incele n`). Koşu 45364620910 yeşil (derleme, çekirdek
  testleri, yedi ekran işi). Ekran görüntüleri bu oturumdan indirilemedi (artifact deposuna erişim kapalı): **denetçi 9b ve 9c'ye baksın**
  (kart altta/üstte, düğmeler, kameranın ayrıntıyı kartın dışında tutması).
- **Tuzaklar:** Swift bu oturumda derlenemedi (Linux'ta Swift yok); CI'ın ilk koşusuna bak. Kart ölçüsü bir kare gecikmeli
  geldiği için kamera 50 ms sonra başlar. İki parmakla yakınlaştırma ya da çift dokunuş sonrası `sifirla` genel bakışın kaymasını
  sıfırlar (sitede de `sinirla` alanı bilmez). Eylem satırındaki "İncele · N nokta" yazısına dokunulmadı (Y1 aynı satıra
  "Dinleyerek bak" ekliyor; birleşince çakışmasın diye).
- **Y1 ile:** "Dinleyerek bak" düğmesi main'de değil (`claude/Y1-dinle`, PR açık). Bu dal main'den açıldı; Y1'in değiştirdiği
  satırlara (eylem satırı, `fullScreenCover`) dokunulmadı, `ekran.sh` ve README'de ekler Y1'inkilerden ayrı yerlerde.

### Z3m · Ekran rengi ve odaklı kırpma (Claude)
**Devir notu:** Claude, 2026-11-24 · [PR #46](https://github.com/emrymn/nora-sanat/pull/46) · dal `claude/Z3m-ekran-rengi`. Z3l'in (#44) üstüne kuruldu (`TemaHesabi.pikseller` orada dışa açıldı); #44 birleşince main dala alındı.
- **Kaynak:** sanat-atlasi `cca62eb`: `js/ekranlar/ortak.js` (`ekranRengi`, `renkSabitle`, `gununRengi`, `eserPaleti`, `renkleriYaz`, `odakliGorsel`, `odagaKaydir`, `kucukGorsel { odak }`, `odaklariYukle`), `js/renk.js` (`paletGetir`, `renkTemasi`), `js/gorsel.js` (`paletUrl`, `gorselOdakNoktasi`, `gorselOdagi`), çağıranlar: `js/ekranlar/gozat.js` (`sanatciSayfasi`, `tumEserler`, `konuSayfasi`, `karsilastirSayfasi`, Başyapıtlar kartı ve sahnesi), `js/ekranlar/basyapit.js` (`basyapitSayfasi`, sıradaki ve kıyas görselleri), `js/ekranlar/ders.js` (`kapaklariDoldur`), `js/ekranlar/pekistir.js` (`kartCiz`, ters soru), `js/ekranlar/soruTurlari.js`, `js/ekranlar/akim.js` (sahne).
  K7: `git -C /tmp/sa log cca62eb..HEAD -- js/ekranlar/ortak.js js/renk.js js/gorsel.js js/ekranlar/gozat.js js/ekranlar/basyapit.js js/ekranlar/ders.js js/ekranlar/pekistir.js js/ekranlar/soruTurlari.js`
- **Ekran rengi** (`NoraSanat/Kabuk/EkranRengi.swift`): `.ekranRengi(url:yedek:notr:)` ortamdaki `TemaDeposu`'nun yerine aynı temayı, vurgusu o eserin paletinden bir kopya koyar (`TemaRenkleri.ekran`, çekirdek, testli). Ekranın kendi gövdesi de `tema.renkler` okuduğu için değiştirici ekranın **dışında**, kurulduğu yerde verilir. Palet gelene kadar önceki renk durur (sitede de); görsel açılmazsa yedek (`ResimRengi.eserPaleti`), yedek yoksa nötr; eser de yedek de yoksa ortamın rengi. Geçiş 0,45 sn, hareket azaltılmışsa (ayar ya da sistem) anında. Paletler bellekte (`EkranPaletleri`).
  - Galeri (`GaleriSekmesi.hedefSayfa`): sanatçı, tüm eserler, karşılaştırma (ilk eser, yedek akım rengi), konu (kapak, yedek `#8A827A`), yakın okuma (eser, yedek akım rengi).
  - Çalış (`CalisSekmesi`): giriş bugünün dersinin kapağından (`CalisAnaGorunumu.dersler`, gövdedeki hesap buraya çıkarıldı), ders sayfası ve adımları o dersin kapağından (sitede adımlar renk yazmaz, ders sayfasının rengi sürer). Kapak yoksa renk değişmez.
  - Pekiştirme ve soru turu kartları (`PekistirmeEkrani`): sorulan eser, yedek yok; ters soruda cevaptan önce nötr. Değiştirici kartın `.id`'sinin dışında: kart değişince önceki kartın rengi yenisi gelene kadar durur.
  - Sekme ana ekranları, Pekiştir menüsü (dönem turları), tanışma ve öbürleri günün rengini (`TemaHesabi`) taşır.
- **Odaklı kırpma:** `OdakliKirpim.yerlesim` (çekirdek, testli): `object-fit: cover; object-position: x% y%` (taşan pay × yüzde; odak yoksa ortadan). `OdakVerisi.odak(eser, adresler:, kotuler:)`: gösterilen görselin yerel adıyla odak. `UzakGorsel(odak:)` (isteğe bağlı), `GorselOdaklari` (odak dosyaları bir kez; cihazdaki elle odaklar her okumada), `OdakliGorsel`; Galeri'de `GaleriResim.odakli(e, boy)`: Başyapıtlar kartları ve öne çıkan sahne, yakın okumada sıradaki ve kıyas görselleri, akım sahnesi.
- **Ortak dosyalarda küçük değişiklik:** `Tema.swift` (`TemaDeposu.gunduz`, iki `init`, `uygula(gunduz:)`), `TemaHesabi.swift` (`gunduz: g` geçiyor), `Gorsel.swift` (`UzakGorsel.odak`).
- **Bilinen farklar / kalan:**
  - Sitede `--vurgu` belgenin kökünde değişir, sekme çubuğu da dahil; uygulamada yalnız ekranın altı (sekme çubuğu vurgu kullanmıyor, fark görünmez). Sitenin Gündüz'deki `--golge-rgb`'si (`golgeyiYaz`) taşınmadı (uygulamada karşılığı yok).
  - Palet adresi 400'lük kopya (`gorselAdresi(e, 400)`); sitenin `paletUrl`'si yerel kopyası olmayan Commons görselinde `commonsKucuk(PALET_GENISLIGI)` kullanır. 64 piksele küçültüldüğü için palet aynı ya da çok yakın.
  - Paletler cihazda saklanmıyor (sitede IndexedDB); uygulama açıldıktan sonra her eser bir kez hesaplanır.
  - Odaklı kırpma Yolculuk'taki Zaman kartlarında (`gozat.js` zaman fonu) ve Çalış'taki ders/salon kapaklarında yok (o dosyalar bu işin dışında / başka oturumda). Yakın okumanın kapağı sitede de kırpılmaz.
- **Ayrıca:** sanatçı künyesindeki "Dinle" yazısı sitedeki gibi `--vurgu-acik` (`.isim-ek .dinle`; önce vurgu ile mürekkebin karışımıydı, eserin rengi görünmüyordu).
- **CI:** abf7c6d yeşil (8 iş, 151 çekirdek testi). İlk koşu derlemede kalmıştı (`CalisAnaGorunumu`'nda yardımcıya taşınan `bugunkuAkim`). Galeri yan yana görüntülerinde (sanatçı, akım) düzen siteyle aynı.


### Z3y · Yolculuk soru ekranı: Geniş Tuval + El Yelpazesi (Claude)
**Devir notu:** Claude, 2026-11-25 · [PR #68](https://github.com/emrymn/nora-sanat/pull/68) · dal `claude/Z3y-soru-ekrani`.
- **Kaynak:** yeni tasarım; sitede yok, kâhin yerine davranış testi ve CI görüntüsü var. Tasarım dalı `neon/soru-tasarim` (PR #67, birleştirilmedi, yalnız referans). Emre iki parça seçti:
  - üst kısım: **Yön 3 · Geniş Tuval** (`tasarim/soru/yon-3.html`);
  - şıklar: **Şık 5 · El Yelpazesi** (`tasarim/soru/sik-5.html`, `BENIOKU.md` "Üçüncü Tur" ve titreşim tablosu, `goruntuler/sik-5-*.png`, `yon-3-*.png`).
- **Çekirdek** `NoraCekirdek/Yolculuk/SoruYelpazesi.swift`, testi `SoruYelpazesiTests`:
  - `aci`, `dusus`: dört kartta −8.5/−2.8/+2.8/+8.5° ve 8/1/1/8 pt; başka kart sayısında aynı yay.
  - `kart(i, adet:, basili:, hareketAz:)`: basılı kart −24 pt, 0°, ×1,08, en üstte; ötekiler %48. Hareket azaltılmışsa yalnız sönme var.
  - `olcu(genislik:, yukseklik:, adlar:)`:
    - Yükseklik 700'den kısaysa küçük düzen. Sabit alt yükseklik 260 / 228, kart boyu 146 / 126.
    - Kart genişliği yatay taşma olmayacak en büyük değer (dönük uç kartın taşması dahil; 390'da 93 pt, tasarımda 90).
    - Yazı boyu 13,5'ten 11'e kadar denenir: en uzun ad en çok 2 satır olmalı, hiçbir sözcük ortasından kırılmamalı.
    - Cevaptan sonraki iki kart 158 × 112 (küçükte 152 × 98).
  - `satirSayisi` / `yaziGenisligi`: Archivo için yaklaşık harf enleri, %3 payla. "Rogier van der Weyden" 390'da 12,5 pt'de 2 satır; tasarımın 90 pt kartında 3 satırdı.
  - `noktalar`: en çok 12 nokta, daha uzun turda ince çubuk. `kalanlar`: D3, yalnız doğru ve seçilen şık.
- **Ekran** (`BolumSoruKarti`; `SoruUstu`, `TurCubugu`, `SecenekDugmesi` Yolculuk'ta artık kullanılmıyor, Çalış'ta aynen):
  - Üst çubuk 52 pt: cam × (`Turdan çık`), birleşik hap (`sayac`; noktalar + "n / N"), pirinç seviye.
  - Eser alanı = ekran − 52 − sabit alt yükseklik. `SoruGorseli` kırpmaz, köşe 16. Esere dokununca `Titresim.secim` ve adı gizli büyütme. Görsel açılmazsa `baskaEser` (bugünkü gibi).
  - Başlık satırı: "Bu eser kimin?" / "Hangi akım?", karışık turda pirinç "Soru 1 / 2" / "Soru 2 / 2", sağda "Bilmiyorum" (`bilmiyorum`).
  - Yelpaze: `MuzeKarti` (elmas, ad, alt çizgi, pirinç iç çerçeve; akım sorusunda çift çizgi). Gündüz'de keten doku (`Canvas`).
    - Basılı an bir `ButtonStyle` ile (`KartBasisi`); parmak karttan çekilirse seçilmez. Titreşim `Titresim.secim`.
    - Erişilebilirlik: "Şık N, ad"; kimlikler `sik-0…3`, grup kimliği `sanatci-secenekleri` / `akim-secenekleri`.
  - Cevaptan sonra: yelpaze aşağı kayıp söner; `KartArkasi` y ekseninde 90°'den döner (`rotation3DEffect`). Yeşil/mercan mühür ve "Doğrusu" / "Seçtiğin" görünür.
  - Geçiş satırı: durum (`sonuc`; `CevapYazilari.sonuc/akimSonucu`, tekrar notu küçük) ve tek dolu düğme (`sonraki`: "Hangi akım?" / "Sonraki" / "Turu bitir"). "Hangi akım?"da `Titresim.dokunus`. Cevap VoiceOver'a duyurulur.
  - Doğru ve yanlış titreşimi zaten `BolumOyunu.yap(.cevapla)` içindeydi.
  - Hareket azaltılmışsa (ayar ya da sistem) bütün geçişler animasyonsuz.
- **Cevap yaprağı:** içerik aynı (doğru sanatçı, eser, ipucu, Yan yana bak / Karşılaştır, Ayrıntılar, Sanatçı).
  - Sonuç satırı ve "Sonraki kart" düğmesi yapraktan geçiş satırına taşındı; iki kez görünmesin diye.
  - Yaprak sabit alanın altında, `ScrollView` içinde; cevaptan önce kaydırma kapalı. Kartlar döndükten 0,52 sn sonra ekran yaprağın başı görüntünün %80'ine gelene kadar kayar.
  - Eser küçülmez, yalnız yukarı kayar. Emre "hiç kaymasın" derse `onChange(of: cevaplandi)` içindeki `scrollTo` silinir.
- **Hale:** `SoruHalesi`, iki radyal geçiş: vurgu ve vurguKoyu. Vurgu `BolumTuruEkrani`'nde `.ekranRengi(url:)` ile sorulan eserin paletinden gelir (Pekiştirme'deki gibi; `.id`'nin dışında). Ters kartta renk değişmez. Eski `SoruIsigi` + `HaleNefes` bu ekranda yok.
- **Ortak dosyada küçük değişiklik:** `PekistirmeOgeleri.swift` → `SoruGorseli.kose` (varsayılan 4), yüklenirken yer tutucunun eni `enGenis`'i aşmaz.
- **Tasarımdan farklar:**
  - Geçilen noktalar pirinç (tasarımda yeşil): turda kart kart sonuç saklanmıyor.
  - Zeminde dönem deseni yok.
  - Kartlar ekrana göre genişliyor.
  - Yaprak ayrı bir parça olarak sabit alanın altında; Yön 3'teki gibi tepsinin kendisi genişlemiyor.
- **CI** (`Testler/ci/ekran.sh`, yolculuk): `soru` / `cevap` yan yana görüntüleri eskisi gibi.
  - Yeni: yalnız yerli `-yolculukProva cevap-yanlis`; ilk sorusunda yanlış şık seçilir. Görüntü: `yerli-yolculuk-cevap-yanlis.png`; OCR "Seçtiğin" sözünü arar.
  - Linux'ta Swift yok; derleme ve `swift test` yalnız CI'da.
- **CI:** `cc0a04f` yeşil (8 iş).
  - İlk koşu `SoruYelpazesiTests.testSatirSayisiSozcukKirar`'da kırmızıydı: harf harf bölünen sözcüğün son satırı sayılmıyordu. Kod düzeltildi, test değişmedi.
  - `yerli-yolculuk-cevap-yanlis` OCR çıktısı: "1/9 Kolay · Bu eser kimin? · Andrea Mantegna Seçtiğin · Sandro Botticelli Doğrusu · × Yanlış · Sonraki > · bu kart 3-5 kart sonra yine gelecek". Altında yaprağın ipucu da görünüyor (kaydırma çalışıyor).
  - Görüntülere (`ekranlar-yolculuk` → `yerli-yolculuk-soru.png`, `-cevap.png`, `-cevap-yanlis.png`) bu oturumdan bakılamadı. Yelpaze, Gündüz ve küçük ekran Emre ya da denetçi tarafından görülmeli.

### Z3z3 · Akımlar şeridi akıcılık 3 (Claude)
**Devir notu:** Claude, 2026-11-26 · dal `claude/Z3z3-akimlar-akici`. Z3z2'den sonra Emre yine "kasıyor" dedi.
- **Kalan neden** (kodda): şerit her akım geçişinde `sira` bağını yazıyordu (`konumYaz` ve `scrollPosition` → `onChange(secim)`). `sira` GaleriSekmesi'nin `sayfa`'sı: her geçişte bütün `anaSayfa` yeniden kuruluyor (`Kilit.akimDurumlari`, üst çubuk, `carkKapagi`) ve `SayfaZemini` yeni tablonun rengini indirip tam ekran radyal geçişleri (Gündüz'de `multiply`) 0,8 sn canlandırıyordu; bu, kaydırmanın tam ortasına denk geliyordu.
- **Düzeltme** (`GaleriAna.swift`): şeridin kendi `@State yerel` sırası (kılavuz, eylem yuvası, erişilebilirlik, çekmece) anında; `sira` yalnız şerit dururken (`SeritEvresi`: iOS 18 `onScrollPhaseChange` → `.idle`). Dokunarak geçişte (`git`) ikisi birlikte. iOS 17'de eski davranış.
- **Görünüş farkı:** zeminin rengi ve dönem deseni kaydırma bitince geçer (önceden kaydırırken).

### Z3z2 · Akımlar şeridi akıcılık 2 (Claude)
**Devir notu:** Claude, 2026-11-25 · dal `claude/Z3z2-akimlar-akici`. Z3z'den sonra Emre "çark hala kasıyor" dedi.
- **Neden** (kodda bulundu): kaydırırken `konum` (`@State`) her karede değişiyor, `KemerSalonlari`'nin bütün gövdesi yeniden kuruluyordu. Bu gövdede görünen her kart için `kapak(salon.ad)` → `GaleriKatalogu.carkKapagi` çağrılıyordu: bütün sanatçıları süzüp sıralıyor, eserleri tarıyor. Yani her karede kart başına bir katalog taraması.
- **Düzeltme** (`GaleriAna.swift`):
  - Kapak adresleri `@State kapaklar` ile bir kez (açılışta, açık akım ya da bozuk görsel değişince) hesaplanıyor.
  - Konum `@Observable SeritKonumu`'nda; yalnız kılavuz çizimi (`KilavuzCizimi`) ve eylem yuvasının saydamlığı (`EylemSoluklugu`) okuyor.
  - Kartın eğimi, ölçeği, düşüşü, saydamlığı, yazının sönmesi, çerçeve, peçe ve gölge saydamlığı `visualEffect` ile kartın şeritteki yerinden (`seritteKart`: (kartın ortası − şeridin ortası) / adım) çizim sırasında hesaplanıyor; gövde kaydırırken kurulmuyor. Formüller `KemerYayi.kart`'ta, değişmedi.
- **Görünüş farkı:** yok; yalnız uçta esnek taşmada kart da hafifçe eğilir (önceden konum sınırlanıyordu).

### Z3z · Akımlar şeridi akıcılık (Claude)
**Devir notu:** Claude, 2026-11-25 · dal `claude/Z3z-akimlar-akici`. Emre telefonda Akımlar şeridinin kastığını söyledi.
- **Neden:** `KemerSalonlari` kaydırırken her karede `konum` değişiyor; her kartta `.blur(radius:)` (komşu bulanıklığı), `.brightness`, `.shadow(radius:)` yarıçapı da her karede değişiyordu → kapak görseli her karede yeniden bulanıklaştırılıp gölgesi yeniden hesaplanıyordu. Ayrıca her kartın yazısı her karede katalogu süzüyordu (`KemerYayi.yillar`).
- **Düzeltme** (`GaleriAna.swift`): kapak katmanı kaydırmadan bağımsız ve `drawingGroup` ile tek dokuya çiziliyor; kilitli kapağın bulanıklığı sabit (`kilitBulanikligi`), komşu bulanıklığı kalktı (tasarımda yoktu, yalnız soluyorlardı; `KemerYayi.Kart.bulaniklik` çekirdekte duruyor, ekranda kullanılmıyor); parlaklık kapağın üstünde siyah bir peçe; gölge sabit yarıçaplı ayrı bir katmanda, yakınlık yalnız saydamlıkta. Kilit mührünün malzemesi (`ultraThinMaterial`) `drawingGroup` içinde çizilmediği için düz cam rengi. Yıllar `@State yillar` ile bir kez hesaplanıyor.
- **Görünüş farkı:** komşu kartlar artık bulanık değil, yalnız küçük ve soluk.

### Z3w · Galeri › Akımlar: Kemerlerin yayı (Claude)
**Devir notu:** Claude, 2026-11-25 · [PR #61](https://github.com/emrymn/nora-sanat/pull/61) · dal `claude/Z3w-galeri-akimlar`. Yeni tasarım, sitede yok (sitede hâlâ çark var; kâhin yerine davranış testi ve CI görüntüsü). Kaynak: dal `neon/galeri-akimlar-2` (PR #60, birleştirilmedi, yalnız referans), Emre **Yön 2**'yi seçti: `tasarim/galeri-akimlar-2/yon-2.html` (`cizKonum`, `centikCiz`), `BENIOKU.md` "Yön 2", `goruntuler/yon-2-{gece,gunduz,gecis}.png`.
- **Çekirdek** `NoraCekirdek/Galeri/KemerYayi.swift` (Z3w, `KemerYayiTests`, 11 test): `kart(fark:acik:hareketAz:)` (ölçek 0,89 + 0,11·yakınlık, yay düşüşü 15, eğim fark·2,6° en çok ±3,2°, opaklık, dış çerçeve opaklığı, komşu bulanıklığı 2,4 pt, parlaklık, yazı opaklığı/kayması; hareket azaltılmışsa eğim, kayma, bulanıklık 0), `konum(yol:)`, `oturma`, `komsu` (kılavuz), `eylemOpakligi` (açık↔kilitli sınırında %38'e söner), `centikler` (kılavuz çentikleri, genişliğe ölçekli), `yillar` (en erken doğum – en geç ölüm), `durum`.
- **Ekran** (`GaleriAna.swift` → `KemerSalonlari`; `AkimCarki`/`CarkTekeri` ve kullanılmayan `GaleriCarki.swift` kalktı): yatay `ScrollView` şerit (234 × 278 kemer, aralık 18, `viewAligned`; dikey sürükleme sayfanın), çift ince çerçeve, kilitli kapak hep bulanık + cam kilit mührü, kemere bağlı yazı (dönem sembolü + yıllar, 31 pt ad, durum). Sabit eylem yuvası: "Salona gir" ya da "N sanatçı · yakında" hapı. Işık kılavuzu 52 pt (Canvas: yay, çentikler, ışık; iki yanda önceki/sonraki akımın adı, ortada dönem); yalnız düğmeler, sürükleme jesti yok. Erişilebilirlik: kılavuz "Akımlar çarkı", değer "n / 28, ad", ayarlanabilir eylem. "Bütün akımlar · 28 salon" → `.sheet` (%78 / büyük, buzlu cam = `.ultraThinMaterial` + `yuzey`), dönem grupları (`DonemSembolu`, tasarımın SVG'leri), satıra dokununca çekmece kapanır, şerit o akıma gider.
- **Zemin:** `SayfaZemini(ortaHale: true)`: tablonun birinci renginden ortada üçüncü hale (yon-2 `.zemin-hale`). Hale ve desen geçişi var olan `ZeminTablosu`/`TabloRengi` animasyonuyla.
- **Tasarımdan farklar:** kılavuzun iki yanı dönem değil **önceki/sonraki akım** (görev: "dokununca önceki ya da sonraki akıma geçer"; yazı da gideceği yeri söylesin diye). Kılavuzda yatay süpürme yok (dikey kaydırmayı hiç engellemesin). Komşu kartlara bulanıklık eklendi (tasarımda yalnız soluyordu). Durum her zaman "N / M sanatçı açık".
- **CI:** `-galeriKaydir dizin` → `dizinAcik` çekmeceyi açar, sayfa tetiğe kayar, sonra `galeri-hazir`. Ana ekranda "Salona gir" ilk ekranda (şerit 416 + yuva). Linux'ta Swift yok: derleme ve `swift test` yalnız CI'da. 46920d4 yeşil (8 iş; `swift test` dahil). `galeri-1` ana ekran OCR: "1210-1427 Gotik 9 / 9 sanatçı açık Salona gir > Orta Çağ Bütün akımlar • 28 salon Erken Rönesans". Ekran görüntülerine (`ekranlar-galeri-1` → `galeri-ana.png`, `galeri-ana-dizin.png`) bu oturumdan bakılamadı: Gece/Gündüz ve çekmeceyi Emre ya da denetçi görmeli. main (Y1 #47, Z3p #52) dala merge edildi.

---

### Z3v · Bugün → Paylaş kartı (Claude)
**Devir notu:** Claude, 2026-11-24 · [PR #57](https://github.com/emrymn/nora-sanat/pull/57) · dal `claude/Z3v-paylas-karti`. Yeni özellik, sitede yok (kâhin yerine davranış testi ve CI görüntüsü). Tasarım: dal `neon/paylas-karti-tasarim` (PR #54, birleştirilmedi, yalnız referans), Emre **Yön 4**'ü ("Perde ve ayrıntı") seçti: `tasarim/paylas-karti/yon-4.html`, `goruntuler/yon-4-*.png`.
- **Geometri çekirdekte** (`NoraCekirdek/Bugun/PaylasKarti.swift`, `PaylasKartiTests`, 10 test): `kirpim` (yürüyüş kırpımı; geçersizse bütün tablo, `YuruyusKamerasi` kuralı), `yerlesim` (tablo kırpımı "cover" ile kaplar, Bugün'deki odak — `adlaOdak`: yuruyus_odak / elle odak — kutunun `hedef` noktasına gelir, kırpımın dışı görünmez), `alan` (noktanın 0–1 x, y, w, h'si → tablonun çizildiği dikdörtgene göre kutuda), `kapak` (ayrıntı odakla görünen paya — kapağın %93'ü — sığmıyorsa odak ayrıntının ortasına alınır; o da sığmazsa çerçeve yok), `kareKirpim` (not kartındaki kare: ayrıntının ortasında, %6 payla, tablonun içinde), `noktaSirasi` (yürüyüşte açık nokta, değilse ilki), `dosyaAdi`, `sanatciYil`. Neon'un HTML'indeki kayma burada yok: çerçeve elle yüzde değil, tablonun gerçek yerleşiminden.
- **Görünüm** (`NoraSanat/Ekranlar/Bugun/BugunPaylas.swift`): `PaylasIcerigi` (hepsi `BugunDeposu`/`BugunTablosu`'ndan: ad `s.tablo.eser`, `PaylasKarti.sanatciYil`, `s.akim` — `BugunTablosu`'na eklendi —, nokta, `depo.odak`, `depo.kirp`, akımın dönem karosu `GaleriDonem`), `PaylasMalzemesi` (tablo önce `GorselCozucu`/`GorselDeposu`'ndan büyük kopya, 2560 px, `UIImage` olarak yüklenir; inemezse Bugün'ün gösterdiği; kare kırpım `CGImage.cropping`), `PaylasKartiGorunumu` (Yön 4'ün CSS ölçüleri; yazılar `Yazi.uiFont` ile Dinamik Yazı'sız), `ImageRenderer` scale 1 → 1080 px. Renkler yalnız `TemaRenkleri`'nden: tablonun üstündeki hap, çerçeve ve büyüteç temanın koyu ucu (Gece'de `zemin`, Gündüz'de `murekkep`) zemin + açık ucu yazı (tasarımda iki temada da koyu hap, krem çerçeve). Cam (`backdrop-filter`) ImageRenderer'da çizilmediği için yarı saydam `yuzey` (%72 / %88).
- **Bugün'de:** üst çubukta Ben'in solunda aynı cam daire (`square.and.arrow.up`, erişilebilirlik kimliği `bugun-paylas`): dolu düğme değil, yürüyüşün her adımında görünür. Yaprak (`PaylasYapragi`): Hikâye / Gönderi seçimi (Hikâye varsayılan), önizleme, `ShareLink` (dosya `tmp/Paylas/<boy>/nora-sanat-<tarih>.png`; ad iki boyda aynı olduğu için alt klasörler). Tema o anki tema (renkli Gündüz ve vurgu dahil); tema değişince kart yeniden çizilir.
- **CI** (`Testler/ci/ekran.sh`, bugun): DEBUG `-paylasKartiCiz` kartın iki boyunu ve iki temasını (`TemaRenkleri.sabit`) `tmp/paylas-<boy>-<tema>.png`'ye yazar ve yaprağı açar; betik PNG'leri `ekranlar/paylas-*.png` olarak artifact'a koyar, boyları yazdırır (`sips`), `bugun-paylas-yaprak.png` ekran görüntüsü alır ve hikâye/Gece'de OCR ile "Sanat Atlas" arar.
- **CI:** a95b156 yeşil (8 iş; derleme ilk denemede kuyrukta iptal oldu, yeniden çalıştırıldı). `ekran (bugun)`: dört PNG 1080×1920 / 1080×1350; o günün tablosu Bruegel, *Karda Avcılar*. Kartın OCR'ı: "Günün tablosu · Kuzey Rönesansı · Karda Avcılar · Pieter Bruegel (Yaşlı) · 1565 · Yorgun avcılar · Üç avcı ve köpekleri omuzları düşük… · Sanat Atlası · sanat-atlasi.pages.dev". Bugün kapağının OCR'ında paylaş dairesi BEN'in yanında. PNG'ler oturumdan indirilemedi: tasarımla (yon-4-*.png) yan yana bakışı denetçi / Emre yapsın (`ekranlar-bugun` → `paylas-*.png`, `bugun-paylas-yaprak.png`).
- **Bilinen farklar:** zemin deseni akımın dönem karosu (Galeri'nin 96 px karosu; tasarımda 144 px), hale tek renk pirinç (tasarımda tablonun iki rengi). Uzun not metni hikâyede 8, gönderide 5 satırda kesilir; uzun eser adı iki satıra sığacak kadar küçülür.

---

### Z3u · Çalış ana ekranı: Bugünün oturumu (Claude)
**Devir notu:** Claude, 2026-11-24 · [PR #58](https://github.com/emrymn/nora-sanat/pull/58) · dal `claude/Z3u-calis-oturum`.
- **Kaynak:** Neon'un tasarımı, dal `neon/calis-tasarim` (PR #55, birleştirilmedi): `tasarim/calis/yon-4.html`, `BENIOKU.md` "Yön 4", `goruntuler/yon-4-{gece,gunduz}.png`. Kullanıcı olduğu gibi onayladı. Davranış sitenin kurallarından (sanat-atlasi `a866b86`: `js/ekranlar/ders.js`, `soruTurlari.js`, `calisma.js`); yeni bir site kuralı taşınmadı.
- **Ekran** (`CalisAnaGorunumu`): kenardan kenara kapak (`KapakYuruyusu` aynen; "Çalış", "~N dk · Konu N'desin" hapı = `ders-konum`, eser künyesi), bugünün dersi (düğümlü iz + soluk Harita, davet, tek dolu düğme `ders-devam`, "Ardından günlük tekrar" ipliği, tekrar kartı `karisik-dugme`), hafıza ritmi (2×7 boncuk, güne dokununca satır, yarın), dönem yolu (omurga, `ders-kilitli`, yolculuk ufku + akım yayı), derinleşmek istersen (`hatalar-satir`, `tur-*`; kutular en az 92 pt). Devam kartı, boş durum, "hepsi bitti" kartı korundu. Kapak üstü yazı/hap renkleri iki temada aynı sabitler (`KapakUstu`), gerisi `tema.renkler`.
- **Çekirdek** `NoraCekirdek/Calis/CalisOturumu.swift` (Z3u, yeni, sitede yok): ders süresi (Gör ayrıntısı 20 sn, Öğren özelliği 60 sn, Ayırt ikilisi 60 sn; süren adımda 1 − i), kapak hapı = ders kalanı + `TurOzeti.yaklasikDakika`; ritim günleri/yazıları, boncuk çapı, dönem yolu yazıları, akım yayı. `CalisOturumuTests` (10).
- **CalisSekmesi:** `masaSekmesi` (Dersler / Başka turlar) kalktı → `kaydirHedefi` (`"turlar"`). `CalisKarsilastirma.kaydir(_:)` tek argüman; `tekrar`, `yuk`, `turlar` çapaları üst çubuk payıyla (`kaydirmaCapasi`).
- **Tasarımdan farklar:** gün notları tasarımda elle yazılmıştı; uygulamada yalnız "en yoğun gün" / "dinlenme günü". "N konu kaldı" = açılacağı konu − işlenen en büyük konu. Devam düğmesinin süresi yalnız sıradaki adımın.
- **CI:** e2d74db yeşil (8 iş; galeri-2 ve genel ilk koşuda başlamadan iptal edilmişti, bir kez yeniden koştu). `calis-calis` ve `t7-acilis-calis`'ta OCR "Bugünün dersi" buldu. Ekran görüntülerine (`ekranlar-calis`) bu oturumdan bakılamadı: Gece/Gündüz kullanıcı ya da denetçi bakmalı. Yan yana görüntülerde solda hâlâ sitenin eski Çalış'ı var (bilinçli fark).
- **Kalan:** süre sabitleri telefonda denenince ayarlanabilir.

### Z3x · Ayarlar: kompakt fihrist ve yapışkan bölüm şeridi (Claude)
**Devir notu:** Claude, 2026-11-25 · [PR #64](https://github.com/emrymn/nora-sanat/pull/64) · dal `claude/Z3x-ayarlar`.
- **Kaynak:** Neon'un tasarımı, dal `neon/ayarlar-tasarim` (PR #63, birleştirilmedi, yalnız referans): `tasarim/ayarlar/yon-2.html`, `BENIOKU.md` ("Yön 2" ve ayar yerleştirme haritası), `goruntuler/yon-2-{gece,gunduz}.png`. Emre Yön 2'yi seçti. Davranış eskisi gibi (C4b, C5, Z2c-3); site karşılığı `js/ekranlar/ayarlar.js`, `js/yenilikler.js` (sanat-atlasi `7cf00b8`, site 1.90.3).
- **Ekran** (`NoraSanat/Ekranlar/Ben/`): `BenAyarlari` (üst: geri, 32 pt "Ayarlar", sağda sitenin sürümü; yapışkan bölüm şeridi; Görünüş, Çalışma, Yedek), `BenAraclari` (`HatirlatmaBolumu`, `HakkindaBolumu` + `YeniliklerYapragi`, `GelismisBolumu`, `HataGunluguDeposu`), `BenCevrimdisi` (kart), `AyarParcalari` (yeni: kart, simgeli satır, açılır satır, anahtar, mini parçalı, adım düğmesi, cam hap, tek dolu hap, seçenek satırı, ince ilerleme, 19 çizgi simge). Eski `AyarBolumu`/`ParcaliSecim`/`AnahtarBicimi`/`HapDugme` `BenGorunusu`'nda duruyor (Ben'in başka yerleri `HapDugme`'yi kullanabilir).
- **Şerit:** sayfanın içinde yer tutucu, şerit ZStack'te üstte çizilir ve `max(0, yeri)`'ne oturur (yapışınca durum çubuğunun arkası da şeridin zemini). Dokununca `scrollTo(grup)`; çapa grubun başlığı; `scrollTo` başlığı kaydırma alanının (44 + 16) / yükseklik oranına hizalar, başlık şeridin 16 pt altına gelir (negatif dolgulu çapa denendi, SwiftUI yok saydı: başlık şeridin altında kalıyordu). Kaydırma gözcüsü grup başlıklarının yerinden; dokunuştan sonra 0,7 sn kilitli; sayfanın sonunda tepeye varamayan kısa gruplarda dokunulan grup (ekrandaysa) seçili kalır. Çapa adları `AyarGrubu.rawValue` (`gorunus` … `gelismis`); CI'ın `-benKaydir yedek|cevrimdisi`'si aynı.
- **Hatırlatma (yeni, uygulamanın içinde):** aç/kapa ve saat (07:00–23:00 ızgarası) `Hatirlatici.ayarla` ile aynı UserDefaults anahtarlarına (`hatirlatma`, `hatirlatmaSaati`) yazılır ve bildirimler hemen yeniden kurulur; iPhone Ayarlar'dan değişince satır `UserDefaults.didChangeNotification` ile güncellenir. Açınca izin hemen sorulur; izin kapalıysa dipnot iPhone Ayarlar'ın yolunu söyler. Simge rozeti bu gruba taşındı (davranış aynı). Kurallar `NoraCekirdek/Ben/HatirlatmaAyari.swift` (test Settings.bundle'ın `DefaultValue`/`Values`/`Titles`'ını okuyup karşılaştırır). `Hatirlatici` saati artık 7–23'e sıkıştırır (eskiden 0–23; Settings.bundle zaten 7–23 veriyordu).
- **Yenilikler (yeni):** tek kaynak site: `js/yenilikler.js` `SiteVerisi.kokDosyasi` ile iner (çevrimdışıyken son inen; "Denetle" yeniden indirir) ve `Yenilikler.coz` (küçük JS dizgi okuyucusu) ile çözülür. Kâhin `Testler/kahin/yenilikler.mjs` sitenin modülüyle `Ornekler/yenilikler/`'e dosyanın kopyasını ve cevapları (84 not, `yenilikYazisi`, `gosterilecekler` örnekleri) yazar. Bugün'deki "Yenilikler notu" (sitenin `gosterilecekler` + `sonSurum`'u) taşınmadı; kural çekirdekte hazır (`Yenilikler.gosterilecekler`).
- **Hata günlüğü (Gelişmiş):** sitenin günlüğü Z2c-3'te kalkmıştı. Uygulamanın kendi günlüğü: `BenDeposu.hata` ve çevrimdışı indirmenin parça sonu hataları `HataGunlugu`'na (çekirdek, en çok 50, art arda aynı hata tek kayıt) yazılır; Kopyala (JSON) / Temizle.
- **Çevrimdışı:** satırın özeti `CevrimdisiOzeti` (çekirdek: "n / N görsel · x / y GB", yüzde aşağı yuvarlanır, bitmeden %100 yazmaz). Sitenin uzun açıklaması (`CevrimdisiGorunum.bilgi`, "Telefonda: n / N" CI'ın aradığı yazı) kartın altında dipnot.
- **Tek dolu düğme:** "İlerlemeni yedekle" (`BirincilHap`). Öbürleri `CamHap`; "Telefondan sil" ve "Temizle" kırmızı yazılı cam hap.
- **Renkler** yalnız `tema.renkler`'den; tasarımın türetilmiş değişkenleri karıştırılarak: `--surface-2` = yüzey + %4 mürekkep, `--border-ince` mürekkep %8,5, `--simge-zemin` mürekkep %6, anahtar düğmesi Gece'de mürekkep / Gündüz'de yüzey. Gündüz rengi pulları `TemaHesabi.gunduzOrnekPaleti` (Nötr kâğıt sitenin sabit pulu).
- **Çekirdek testleri:** `AyarlarTests` (Yenilikler kâhin + okuyucu, hatırlatma ↔ Settings.bundle, ayar yazıları, hata günlüğü, çevrimdışı özeti).
- **CI** (`Testler/ci/ekran.sh`, ben): `ayarlar:hatirlatma` (OCR "Simge rozeti"; OCR ı'yı i okur, aranan sözde ı olmamalı) ve `ayarlar:hakkinda` (OCR "Yenilikler"), yalnız yerli; Gündüz: kayıttaki tema Gündüz yapılıp `ben-ayarlar-gunduz.png` (OCR "Gündüz rengi") ve `ben-ayarlar-gunduz-yedek.png` (OCR "lerlemeni yedekle"), sonra Gece'ye döner.
- **CI:** `4754224` yeşil (iOS derleme #306, 8 iş; main birleştirilmiş hali). `ekran (ben)`: Ayarlar'ın üstü ("Gündüz rengi"), Hatırlatma ("Simge rozeti"), Hakkında ("Yenilikler"), Gündüz üst ve Yedek ("lerlemeni yedekle") OCR'da; şeritten kayınca grup başlıkları şeridin altında görünüyor. Önceki kırmızılar: `Yenilikler.swift` iç içe kapanışta `$0`; OCR'ın ı'yı i okuması; Gündüz adımından sonra C5'in `terminate`'i. Ekran görüntülerine (`ekranlar-ben`) bu oturumdan bakılamadı: Gece/Gündüz'ü tasarımla (yon-2-*.png) denetçi ya da Emre yan yana koysun.
- **Tasarımdan farklar:** zemindeki nokta dokusu, hale ve dönem deseni yok (Ben'in zemini); önizlemenin tablosu katalogdan (Arnolfini Portresi bulunamazsa boş kutu). Yedek'e kısa bir dipnot eklendi. Swift bu ortamda kurulamadı: derleme ve testler yalnız CI'da.

## Yeni özellikler (Y): sitede olmayan, iPhone'a özgü

Taşımadan ayrıdır; sitede karşılığı olmadığı için kâhin yerine davranış testi ve CI görüntüsü yeter. Şerit iş verilince seçilir.

### Y1 · Sesli rehberli bakış
**Fikir (kullanıcı, 2026-11-21):** Bir tabloya dokunmadan, uzun ve yavaş bakmak. Rehber sesle anlatır, tablo kendiliğinden ayrıntıdan ayrıntıya süzülür.

**Yapılacaklar:**
- **Kaynak.** Var olan içerik kullanılır:
  - G1'in ayrıntı noktaları (`eser_ayrintilari.json`, `AyrintiKurallari.noktaOdagi`);
  - G4'ün resmin içinde yürüyüşü (`yuruyus.json`);
  - eser notu ve hikâye (`eser_notlari.json`, `eser_hikayeleri.json`).
- **Akış.**
  - Açılışta tablonun tamamı ve künyesi okunur.
  - Sonra her noktaya yavaşça yaklaşılır (20–40 sn), noktanın metni okunur, kısa bir sessizlik bırakılır.
  - En sonda tablonun tamamına dönülür.
  - Süre seçilir: 3 / 5 / 10 dk. Nokta yoksa yalnız not ve hikâyeyle, tablo üzerinde yavaş gezinerek.
- **Ses.**
  - `AVSpeechSynthesizer`, Türkçe ses; telefonda varsa "gelişmiş" ses seçilir.
  - Arka planda kesintisiz çalar (ses oturumu).
  - Kilit ekranında ve kulaklıkta duraklat / sonraki (`MPRemoteCommandCenter`, Now Playing'de tablonun resmi).
  - Sessiz seçeneği: yalnız yazı altyazı gibi.
- **Ekran.**
  - Mod sürerken sönmez (`isIdleTimerDisabled`).
  - Hareket azaltılmışsa yakınlaşma yerine yumuşak geçiş.
  - StandBy'da ve AirPlay'de (televizyon) tam ekran.
- **Bitiş.** "En çok neye baktın?" gibi kısa bir soru ya da o sanatçının tekrar kartı.
- **Giriş yerleri.** Görüntüleyicide "Dinleyerek bak" düğmesi; günün tablosu; widget ve Siri ("günün tablosuna bak").

**Devir notu:** Claude, 2026-11-24 · PR #47 (dal `claude/Y1-dinle`). main @ `8570f83` (#44) üstüne; #45 ve #46 o gün henüz birleşmemişti, onların dosyalarına dokunulmadı.
- **Çekirdek** (`NoraCekirdek/Dinle/DinlemePlani.swift`, `DinlemeTests`: 12 test, gerçek veriyle de):
  - `DinlemePlani.kur(kaynak, sure:)` → adımlar: `acilis` (tablonun tamamı; künye "Ad. Sanatçı, tarih." + eser notu) → `anlati` (hikâyenin "Ne oluyor?" paragrafları, sığarsa) → `nokta` (sırayla) → `anlati` (ressamla bağı, gözden kaçanlar; sığarsa) → `sessiz` (söz yok, en çok 60 sn) → `kapanis` (tablonun tamamı, "Şimdi tablonun tamamına bir kez daha bak.").
  - Öncelik noktalarda: önce sığan noktalar (en az bir tane), sonra hikâye. Kalan süre noktaların yaklaşmasını 40 sn'ye kadar uzatır, sonra sessiz bakış. Plan seçilen süreyi aşmaz (tek uzun nokta dışında).
  - Her adım: `yaklasma` (kameranın varış süresi), `gecikme` (söz ne zaman başlar), `konusma` (tahmini; harf/12 + cümle başına 0,35 sn), `sessizlik`. Nokta: gecikme 3, sessizlik 5, toplam 20–40 sn.
  - `DinlemeKurallari.kaynak(...)`: noktalar `eser_ayrintilari.json` → `yuruyus.json` (`yuruyusNoktalari`: aynı sanatçının kaydı, QID ya da görselin yerel adı tutarsa) → hikâyenin kutulu karakterleri. Önceki kaynakta aynı adlı ya da ≥ 0,5 örtüşen nokta atlanır; bir kaynağın kendi noktaları olduğu gibi kalır.
  - Nokta yoksa anlatılar `gezintiKutulari` arasında dolaşır (tablonun %60'ı, yumuşak yakınlaşma).
- **Ekran** (`NoraSanat/Ekranlar/Dinle/`):
  - `DinleEkrani`: kurulum (3/5/10 dk, "Sesli / Yalnız altyazı"; `@AppStorage` `dinleSuresi`, `dinleSessiz`), oynatma (altyazı kartı, önceki/duraklat/sonraki, adım çizgisi), bitiş ("En çok neye baktın?" + ayrıntı hapları, "Yeniden dinle", "Bitir"). Kamera `AyrintiKurallari.noktaOdagi(pay 0,72, enCok 4)`; ayrıntı altyazı kartının üstündeki alana ortalanır. Tabloya dokununca arayüz gizlenir (kamera tam ekrana göre yeniden ortalanır). Hareket azaltılmışsa: sön (0,8 sn) → yer değiştir → belir (1,2 sn). `isIdleTimerDisabled` açılışta açık, kapanışta kapalı; ev çubuğu gizli. Görsel önce 1280, sonra devasa 4096 kopya.
  - `DinleOynatici`: 0,1 sn'lik saat yalnız oynarken işler; duraklatınca söz `pauseSpeaking(.word)`, kamera animasyonu (SwiftUI) durmaz, hedefine varır. "Önceki": adımın ilk 3 sn'sinde bir önceki adım, sonra adımın başı. Kilit ekranı/kulaklık: `MPRemoteCommandCenter` oynat, duraklat, aç/kapa, sonraki, önceki; Now Playing: eser adı, sanatçı, "Dinleyerek bak", süre, geçen süre, bölüm sırası, tablonun resmi. Ses kesintisinde duraklar (sürdürmeyi kullanıcı yapar). Sessiz seçenekte ses oturumu ve kilit ekranı denetimleri açılmaz.
  - `DinleSesi`: `AVSpeechSynthesizer`, en iyi Türkçe ses (`quality` en yüksek: premium > gelişmiş > varsayılan), hız 0,9 × olağan. Ses oturumu `.playback` + `.spokenAudio` (sessiz moddayken de duyulur, öbür sesleri durdurur). Söz aralarında `AVAudioEngine` sessiz bir tamponu döngüde çalar: yoksa iOS uygulamayı arka planda askıya alır ve akış kilit ekranında durur.
- **Ortak dosyalarda küçük ekler:** `Goruntuleyici.swift` (`dinleAcik`, eylem satırında "Dinleyerek bak": `ViewThatFits` ile yer yoksa yalnız simge; `fullScreenCover`), `BugunSekmesi.swift` (`Acilis.dinle`, haplardan sonra kulaklık düğmesi), `NoraSanatApp.swift` (DEBUG `-ekran dinle`), `Config/Info.plist` (`UIBackgroundModes: audio`), `Testler/ci/ekran.sh` (genel grup: `9d-dinle-kurulum`, `9e-dinle-ayrinti` = `-ekran dinle -dinleAdim 1`, sessiz).
- **Yapılmayanlar (sonraki iş):** widget ve Siri girişi ("günün tablosuna bak": App Intent + `norasanat://dinle`), StandBy ve AirPlay için özel düzen (tam ekran örtü olduğu için yansıtmada da tam ekran; ayrıca denenmedi), bitişte sanatçının tekrar kartı. Planın konuşma süresi tahmin; gerçek sesle süre ±%15 kayabilir (söz bitmeden adım geçmez, yalnız toplam uzar/kısalır).
- **Tuzaklar:** `Ornekler/yuruyus.json` eski biçim (noktalarda koordinat yok); testler `Ornekler/site_verisi/yuruyus.json`'ı kullanır. Söz durdurulunca gelen geç "bitti" haberi yeni sözü bitirmesin diye `DinleSesi` sözün kimliğini tutar.
- **CI:** yeşil (iOS derleme #249, `13581b6`: derleme, çekirdek testleri, 7 ekran grubu). `9d-dinle-kurulum` OCR'da: "DİNLEYEREK BAK · Assisi'li Aziz Franciscus ve Yaşamından Sahneler · Bonaventura Berlinghieri · 1235 · 3 dk 5 dk 10 dk · Sesli / Yalnız altyazı · 8 ayrıntı · yaklaşık 5 dk · Başla" (ayrıntılar + yürüyüş birleşti). `9e-dinle-ayrinti` (sessiz, 1. adımdan) arşivde; oturumdan indirilemedi, denetçi baksın. Gerçek ses, kilit ekranı ve kulaklık denetimleri simülatörde sınanmadı: telefonda denenmeli.

**Denetim (Z4b):** Claude, 2026-11-26 — onay, iki düzeltmeyle (bu dalda): hızlar Z4c'ninkiyle aynı (1× / 1,5× / 2×; önce 1 → 1,25 → 1,5 → 0,85 idi, 2× yoktu); "Dinleyerek bak" sesli açılınca hikâye çaları kapanır (önce iki ses üst üste biniyordu, kilit ekranı komutları ikisine birden gidiyordu). Ses parçaları `ses_uret.py` `hikaye_parcalari` ile satır satır karşılaştırıldı: aynı sıra ve kurallar. Ben'e Galeri'den doğrudan düğme yok (Bugün ya da Hikâyeler'den).

### Z4d · Run Release derlesin (Claude)
**Devir notu:** Claude, 2026-11-26 · dal `claude/Z4d-release-calistir`. Üç akıcılık düzeltmesinden (Z3z, Z3z2, Z3z3) sonra da Emre "kasma geçmedi" dedi.
- **Neden:** paylaşılan şemanın Run'ı Debug derliyordu (`-Onone`) ve LLDB bağlıydı; telefondaki uygulama hep böyle kuruluyordu. Emre şemayı elle Release + "Debug executable" kapalı yapınca kasma geçti (telefonda doğrulandı).
- **Değişiklik:** `NoraSanat.xcscheme` → `LaunchAction` Release, hata ayıklayıcı yok (PosixSpawn). Test ve CI etkilenmez (CI `-configuration Debug` verir; `#if DEBUG` açılış argümanları yalnız CI/simülatör içindir).
- **Not:** Xcode'da hata ayıklamak gerekirse Edit Scheme → Run → Debug + Debug executable geçici açılır.

### Z4c · Dinleyerek bak sade: tek tip, kısa aralar, hız (Claude)
**Devir notu:** Claude, 2026-11-26 · dal `claude/Z4c-dinle-sade`. Emre: "3/5/10 dk tek tip olsun, metinler arası bekleme uzun olmasın, 2× ekleyelim"; "× çok yukarıda".
- **Çekirdek:** `DinlemePlani.tam(_:dizin:)`: açılış, bütün "Ne oluyor?", bütün noktalar, ressamla bağı ve gözden kaçanlar, kapanış; sessiz bakış ve noktada 20 sn kuralı yok. Aralar `DinlemeKurallari.Tam` (söz arası 0,8 sn, nokta gecikmesi 1,2 sn, en az 4 sn; kapanış 2,5 sn). `hizlar` = [1, 1,5, 2]. Testler `DinlemeTamTests`. Eski `kur(_:sure:)` ve `DinlemeSuresi` duruyor (testli), ekranda kullanılmıyor.
- **Oynatıcı:** `hiz`; kayıt `AVAudioPlayer.enableRate/rate` (perde korunur, çalarken değişir), telefonun sesi `rate × hiz` (sonraki sözden), adım saati `0,1 × hiz` (aralar ve tahmini süreler de hızlanır); Now Playing hızı.
- **Ekran:** süre seçicinin yerinde hız seçici (başlangıçta ve denetimlerde; `@AppStorage("dinleHizi")`). Bitiş özeti planın gerçek süresinden.
- **×:** ekran `ignoresSafeArea` içinde olduğu için `safeAreaPadding(.top)` 0 veriyordu; üst çubuk pencerenin üst güvenli alanı kadar aşağıda (`ustBosluk`).

### Z4a · Dinleyerek bak yeniden: Yön 3 + doğal ses (Claude)
**Devir notu:** Claude, 2026-11-25 · [PR #71](https://github.com/emrymn/nora-sanat/pull/71) · dal `claude/Z4a-dinle`. Emre Y1'in ekranını, kamera hareketini ve robotik sesi beğenmedi.
- **Kaynak:** Neon'un tasarımı, dal `neon/dinle-tasarim` (PR #70, birleştirilmedi, yalnız referans): `tasarim/dinle/yon-3.html`, `kamera.js`, `BENIOKU.md`, `goruntuler/yon-3-*.png`. Ses sözleşmesi: sanat-atlasi `scripts/ses_uret.py` (PR #238). `data/ses_dizini.json` canlı sitede yoksa ya da kayıt R2'de yoksa uygulama AVSpeech'le çalışır. CI'da dizin ve kayıtlar erişilebilirdi: açılışı Fola okudu (`3d81bdeecae32258`).
- **Çekirdek** (`NoraCekirdek/Dinle/`):
  - `DinleSesKaydi.swift`: `SesAnahtari` (NFC → Python `\s` boşlukları — U+2028, NBSP dahil, sabit liste — tek boşluk → `noktala` → saf Swift SHA-1, ilk 16 hane), `SesDizini` (`ses_dizini.json`, adresler `<gorsel_kaynagi adres>/<klasor>/<anahtar>.mp3|.json`), `AltyaziAkisi` (zamanlama dosyası; kod noktası → UTF-16; kaydı olmayan metne betiğin `kelime_zamanlari` kuralıyla tahmini akış; `cumle(kelime:)` cümle cümle, uzun cümle 22 kelimelik parçalar).
  - `DinlemePlani.kur(_:sure:dizin:)`: kaydı olan parçada gerçek süre (`DinlemeAdimi.kayit` anahtar, `metin` kaydınki). Notun kaydı varsa açılışın metni yalnız not (künye ekranda); yoksa eskisi gibi künye + not. Sıra ve bütçe aynı; dizin yok/boşsa plan Y1'inkiyle birebir (test).
  - `DinleKamerasi.swift`: kamera.js'in sabitleri ve eğrileri; `hedef` (pay 0,56, 1,48–2,68, piksel sınırı `kaynakEn·1,18/(tabanW·dpr)` — tasarımdan farklı olarak sınır 1,48'in altındaysa sınır kazanır), kenar sınırlaması, `KameraGecisi` (yay A = clamp(0,16 + 0,62·d), sin(π·t^0.88)^1.55; konum bezier(0.42,0,0.18,1), ölçek bezier(0.36,0,0.20,1); süre clamp(2,8 + 2,6·d, 2,9, 4,4); süzülme 1 − exp(−τ/2,2)), `KameraSaati` (fren 6,5 s⁻¹, değişimde hız saklanır: kesintisiz). Yön 3 değerleri: odak %42, tam %37, kenar 18. Tasarımdan ek: başlangıç/bitişte tablo ekranın en çok %54'ü (dikey tablolar başlığa girmesin).
  - Testler: `DinleSesTests` (beklenenler betiğin kendi fonksiyonlarından: "Şimdi tablonun tamamına bir kez daha bak." → `06595c992253ae11`), `DinleKamerasiTests`.
- **Ekran** (`NoraSanat/Ekranlar/Dinle/`): `DinleEkrani` Yön 3 (başlangıç, kelime akışı, denetimler 3,5 sn, ray, bitiş — "En çok neye baktın?" ve haplar yok). Kamera `TimelineView(.animation)` içinde tek dönüşüm (`scaleEffect` + `offset`), ışık `Canvas` (degrade; bulanıklık/gölge yok); bitişte 3,2 sn sonra kare döngüsü durur, başlangıçta hiç çalışmaz. Hareket azaltılmışsa (sistem, uygulama ayarı) ya da VoiceOver açıksa iki katman 0,9 sn çapraz geçiş. Altyazı geçişi alt %22, en koyu %55 (`tema.renkler.zemin`); okunurluk sabit yarıçaplı yazı gölgesi. Renkler `TemaDeposu`'ndan (önceden hep koyu). `DinleSesKaynagi` (aktör): dizin `SiteVerisi`'nden, kayıtlar Caches/DinleSes'e, plan başında arkada (en çok 3 eşzamanlı), adımda inmemişse 3 sn bekler, sonra AVSpeech. `DinleSesi`: `AVAudioPlayer` ya da AVSpeech (en iyi Türkçe ses, `willSpeakRange` → kelime). Kilit ekranı/Now Playing aynı. Süre ve ses oynarken değişebilir (`planiDegistir`, `sesiDegistir`).
- **CI** (`ekran.sh` genel): `9d-dinle-kurulum` (OCR "Dinlemeye ba"), `9e-dinle-ayrinti`, `9e-dinle-ayrinti-gunduz`, `9f-dinle-denetim` (OCR "Kapan"), `9g-dinle-bitis` (OCR "Tur tamam"); `-dinleSesYok -dinleSesli`: `tmp/dinle-ses`'te "adim 0 acilis: AVSpeech" olmalı (R2 yokken dönüş); ardından R2'li deneme yalnız yazdırılır.
- **CI:** `8bc0f5f` yeşil (iOS derleme #318, 8 iş; çekirdek 226 test, `DinleSesTests` ve `DinleKamerasiTests` dahil). OCR: başlangıç "Sesli rehber • Dinleyerek bak · Assisi'li Aziz Franciscus… · Bonaventura Berlinghieri • 1235 · 8 ayrıntıda yaklaşık 5 dakikalık sakin bir bakış · 3 dk 5 dk 10 dk · Sesli · Dinlemeye başla"; denetim "Stigmatayı alış · …altyazı… · 3 10 · 4:33 · Açılış Ayrıntılar Kapanış"; bitiş "Tur tamamlandı · … · 8 ayrıntı • 5 dakikalık altyazılı bakış · Bir daha · Kapat". Ses: "R2 yok → adim 0 acilis: AVSpeech", "R2 → adim 0 acilis: Fola". Görüntü arşivi (`ekranlar-genel` → `9d…9g-dinle-*.png`, `9e-dinle-ayrinti-gunduz.png`) bu oturumdan indirilemedi: Gündüz geçişini ve kamerayı tasarımla (yon-3-*.png) denetçi ya da Emre yan yana koysun.
- **Kalan / tuzaklar:** ilk commit'in iletisinde model adı kaldı (force-push yasak, düzeltilemedi). Zamanlama "tahmini" (betik süreyi harflere paylaştırıyor): ses ile vurgu arasında kayma olursa betikte düzeltilmeli. Zemin deseni ve hale (tasarımda) yok. Linux'ta Swift yok: derleme ve testler yalnız CI'da.

### Z4b · Hikâyeler sekmesi (Claude)
**Devir notu:** Claude, 2026-11-26 · [PR #77](https://github.com/emrymn/nora-sanat/pull/77) · dal `claude/gifted-archimedes-lpubr8` (oturumun dalı). Sitede bu sekme yok: kâhin yerine davranış testi.
- **Kaynak:** tasarım Neon'un "Yön 2 · Substack Minimal"i (Emre seçti; dal `neon/hikayeler-tasarim-3`, PR #75, birleştirilmeyecek): `tasarim/hikayeler-3/yon-2.html`, `ortak.css`, `BENIOKU.md` "Yön 2", `goruntuler/yon-2-*.png`. Veri sanat-atlasi @ `1f54a6c`: `data/sanatci_hikayeleri.json` (13 hikâye; 55'e çıkacak, uygulama değişmeden alır), `eserler_onbellek` + `eser_adlari_tr` (katalog), `ses_dizini.json` (513 hikâye parçası R2'de). Ses sözleşmesi `scripts/ses_uret.py` `hikaye_parcalari`.
- **Emre'nin değişikliği:** sekme çubuğu 5 sekme: Bugün · Hikâyeler · Çalış · Galeri · Yolculuk (sıra değişti). Ben sekme değil (Emre: "Ben sekmesi olmasın"); Yön 2'deki ayrı yuvarlak Ben kapsülü yapılmadı. Hikâyeler'in ana ekranının sağ üstünde arama ve kişi düğmesi (`BenDugmesi`); Ben bulunduğun sekmenin üstünde tam ekran sayfa olarak açılır (`KokGorunum` `BenSayfasi`, sağdan kayarak; çubuk ve küçük çalar gizli). İçeride `Sekme.ben` ve `secili == .ben` kaldı (Ben'in kendi kodu ve `#/ilerleme` adresleri değişmesin diye), ama `TabView`'de değil. Açıldığı sekme `KabukDurumu.benOncesi`: altta o durur, geri düğmesi ve sol kenardan kaydırma oraya döner (önceden hep Bugün). **Not:** Galeri'de bugün kişi düğmesi yok (Ben yalnız Bugün'ün "BEN" düğmesinden ve Hikâyeler'den açılıyor); Galeri/Çalış/Yolculuk'a da konacaksa ayrı iş.
- **Çekirdek** (`NoraCekirdek/Hikayeler/`, testler `HikayelerTests`, örnekler `Ornekler/hikayeler/`):
  - `SanatciHikayesi.swift`: veri modeli (`HikayeVerisi.coz`, dosyadaki sıra korunur; bozuk kayıt atlanır), `paragraflar` (giriş + bölümler + kapanış; okuma yeri ve vurgu bu numarayla), `kapakQid` (ilk bölümün ilk eseri), `bloklar` (okuma ekranı: bölümün i. eseri i. paragrafın ardında; paragraftan fazla eser bölüm sonunda; boş bölüm — Rembrandt'ın verisindeki paragrafsız "Kapanış" — ekranda yok).
  - `HikayeSesi.swift`: `parcalar` (betiğin sırası: başlık, alt başlık, giriş, bölüm başlığı (yılsız) + paragraflar, kapanış; `duzgun` sonrası boş ve tekrar atlanır; "bag" ve bağlantılar okunmaz), süre (kayıt varsa gerçek, yoksa Z4a'nın `okumaSuresi` tahmini), `gecen`/`yer`/`atla` (±15 sn parça sınırlarını aşar), hız (`DinlemeKurallari.hizlar`: 1 → 1,5 → 2, Dinleyerek bak ile aynı), saat yazısı.
  - `HikayeAkisi.swift`: `OkumaYeri` (paragraf, toplam, bitti, dinlemedeki parça ve an; Codable), `ilerle` (geri kaydırma yeri geri almaz; sona gelince bitti), `dinlendi`, `sirala` (yarım kalanlar en üstte, en son dokunulan önce; gerisi dosya sırası), `durum` (Yeni ≤ 7 gün `olusturma` · "N dk kaldı" · Okundu), `ara` (sanatçı adı/başlık, Türkçe küçük harf, aksan duyarsız), `baglantilar` (id'si olan ve hikâyesi bulunan, kendisi ve tekrar yok, en çok 4; id'siz bağlantı kart olmaz), `okumaDakikasi` (kelime / 160), `alanAdi`.
  - Beklenen ses değerleri betiğin kendi `hikaye_parcalari`/`duzgun`/`anahtar`'ından (Vermeer 38, Van Gogh 38, Rembrandt 43 parça; anahtarlar birebir; Vermeer 1581 sn → 26 dk dinleme, 3132 kelime → 20 dk okuma).
  - `Sekme.hikayeler`, `HikayeAdresi` ("#/hikayeler", "#/hikaye/<sanatçı>": widget/Spotlight/küçük çalar için uygulamanın kendi adresi), `SekmeCubugu.sekmeler` 5'li, `siteSekmeleri` (sitenin 4'lüsü: kâhin testi bununla), `Yerlesim(sayi:rozetSira:)`, `Simge.hikayeler` (Neon'un açık kitap simgesi).
- **Ekran** (`NoraSanat/Ekranlar/Hikayeler/`):
  - `HikayeDeposu`: hikâyeler `SiteVerisi`'nden (K3), katalog `SayacDeposu.katalogu()`, ses dizini `DinleSesKaynagi.dizin()`, kötü işaretli görseller ilerlemeden; okuma yerleri UserDefaults `hikayeYerleri` (ilerleme kaydına girmez, yedeğe girmez).
  - `HikayelerSekmesi` + `HikayeAna`: yapışkan "Hikâyeler" başlığı, arama ve Ben; satır: sanatçı · yıllar + durum, 16:10 kapak (16 köşe), başlık (ilki 27, öbürleri 24), alt başlık, "N dk okuma · N dk dinleme", yarımsa ince pirinç çizgi. `HikayeArama`: tam ekran, sanatçı/başlık.
  - `HikayeOkuma`: başta Newsreader 31 başlık, alt başlık, çizgiler arasında sanatçı · yıllar + süreler ve sağda "Dinle" hapı; kapak eser künyesiyle (ilk bölümün ilk eseri; metinde ikinci kez çıkmaz). Paragraflar Newsreader 19/1,74; ara başlık (pirinç yıllar + Newsreader 24); eserler kırpılmadan tam genişlikte (`TamGorsel`), altında Türkçe ad (`gorunenAd`), yıl, müze, "Bu dönemle bağı". Yapışkan üst: geri, kayınca sanatçının adı, kulaklık (dinlemeyi açar/kapatır). Sonda bağlantılı yazılar (kartlar) ve kaynaklar (alan adı, dokununca Safari). Okuma yeri `scrollPosition` ile ekranın üstündeki bloktan; açılınca kalınan paragrafa kayar. Okurken sekme çubuğu yok.
  - `HikayeCalari` (tek, uygulama genelinde): parça parça; kaydı varsa Fola (`DinleSesKaynagi.kayit`, inmemişse 3 sn bekler), yoksa AVSpeech (Z4a'nın `DinleSesi`'yle). ±15 sn kayıtta parçanın içinden (`cal(_:bas:)`), telefon sesinde o andaki kelimeden. Hız kayıtta anında (`AVAudioPlayer.rate`), telefon sesinde sonraki sözden. Okunan paragraf vurgulanır (öbürleri %44), ekran paragraf değişince onu izler, dinlerken paragrafa dokunmak oradan okutur. Kilit ekranı/Now Playing (oynat/duraklat, ±15). Dinlemenin yeri okuma yerine yazılır (her parçada ve 5 sn'de bir).
  - `HikayeIcCalar` (okumada altta ince cam çalar: ilerleme, bölüm adı, süre, hız · −15 · oynat · +15 · kapat), `HikayeMiniCalar` (`KokGorunum`'da, çubuğun 10 pt üstünde; okuma ekranı dışında her yerde; dokununca yazının okunan paragrafına).
- **Ortak dosyalarda küçük değişiklikler** (Temel işi): `Gecis.swift` (`HikayelerGecisi`, `benOncesi`, `cubukSirasi`), `KokGorunum.swift` (sekme ve küçük çalar), `YerliSekmeCubugu.swift` (hap `cubukSirasi`'nda), `BenSekmesi.swift` (geri: `benOncesi`), `KokGorunum.swift` (Ben `TabView`'den çıktı, sayfa), `DinleSesi.swift` (yalnız ekleme: `hiz`, `cal(_:bas:)`; varsayılanlarla Z4a'nın davranışı aynı).
- **CI** (`ekran.sh`, yeni grup `hikayeler`, iş akışının matrisinde): `hikayeler-ana` (OCR "Karanl": Caravaggio'nun başlığı), `-okuma` ("Sessizlik"), `-okuma-eser` ("nemle ba"), `-dinleme` ve `-dinleme-gunduz` ("Han Duman": çalardaki bölüm adı), `-son` ("Kaynaklar"), `-mini` ("Johannes Vermeer"); ses: `-dinleSesYok -hikayeSesli` → `tmp/hikaye-ses`'te "AVSpeech" olmalı; R2'li deneme yalnız yazdırılır. DEBUG argümanları `HikayeProva`'da.
- **CI sonucu:** `97c8826` yeşil (iOS derleme, run 45784472402: derle + 8 ekran grubu; `genel` makine beklerken iptal olmuştu, yeniden çalıştırılınca geçti). OCR: dinlemede çalar "Han Dumanından Tarih Resmine · 1× · 3:31 / 26:21", son "Bağlantılı yazılar · Vincent van Gogh · On Yılda Yanan Fırça · 1853–1890 • 21 dk okuma · Kaynaklar …", küçük çalar Bugün'ün üstünde "Johannes Vermeer • Han Dumanından… · 1641'de işlerini büyüten Reynier…", çubuk "Bugün Hikâyeler Çalış Galeri Yolculuk". Ses: "R2 yok → parca 2: AVSpeech", "R2 → parca 2: Fola". Görüntü arşivi (`ekranlar-hikayeler`) bu oturumdan açılamadı: tasarımla (yon-2-*.png) yan yana bakmayı denetçi ya da Emre yapsın.
- **Kaynaklar toplu:** aynı alan adı tek satır (Emre: "topla"; Vermeer'de essentialvermeer.com 9 kez geçiyordu): `HikayeAkisi.kaynaklar`, ilk geçtiği yerde, dokununca o alandaki ilk sayfa.
- **Kalan / tuzaklar:** Linux'ta Swift yok (indirme ağda kapalı): derleme ve testler yalnız CI'da. Hikâye çalarken "Dinleyerek bak" (Z4a) sesli açılırsa hikâye kapanır (`DinleOynatici.baslat` → `HikayeCalari.shared.kapat()`, yer kaydedilir): iki ses üst üste binmez, kilit ekranı komutları tek çalarda kalır. T4'ün site/yerli çubuk karşılaştırması (`8-yerli-sekme`, `9-site-sekme`) artık 4'e karşı 5 sekme. Okuma yerinin "geri alınmaz" kuralı bilinçli: yazıyı yeniden okumak için baştan kaydırmak yeri sıfırlamaz. `-hikayeTema gunduz` açılıştaki tema hesabından sonra uygulanır; görüntü Gece çıkarsa yarış budur.

### Z4e · Hikâyeler 4. tur: öne çıkanlar, devam et, arşiv, beğeni, tam ekran çalar (Claude)
**Devir notu:** Claude, 2026-11-27 · [PR #84](https://github.com/emrymn/nora-sanat/pull/84) · dal `claude/keen-euler-nms21d`. Emre: "öne çıkanlar kısmı olsun, devam et kısmı olsun, bu medya oynatıcıda daha çok kontrol olsun, sonra arşiv kısmı olsun, beğenme kısmı falan olsun, Substack'e benzesin"; Neon'un 4. turundan (dal `neon/hikayeler-tasarim-4`, PR #83, birleştirilmeyecek) karışığı seçti: Yön 2'nin ana ekranı, Yön 1'in tam ekran çaları, Yön 2'nin çalardaki "Sıradaki" satırı. Ekleri: "dinleme modunda arkaplanda resim olsun", "genel olarak resimleri arttırabilir miyiz".
- **Çekirdek** (`NoraCekirdek/Hikayeler/HikayeVitrini.swift`, testler `HikayeVitriniTests`):
  - `HikayeKitapligi` (beğenilen, sonra oku; tarihli, Codable): sıralar en son eklenen önce; bitirilen yazı "Sonra oku"da görünmez.
  - `HikayeVitrini`: `enYeni` (oluşturma günü, aynı gün dosyada sonraki önce), `oneCikanlar` (en yeni, bitmemiş, 5), `yeniler` ("Yeni" etiketi yalnız son 7 günün en yeni 4'ünde; önce 60 yazının hepsinde vardı), `devamEt` (yarım kalanlar, dinleme mi okuma mı), `donemler` (doğum yılı sırası, yüzyıla göre grup "XV. yüzyıl"), `siradaki`.
  - `HikayeSesi.bolumIsaretleri`: giriş, her bölüm (bölüm başlığı parçasından), kapanış; süreler parçalardan. Paragrafsız son bölüm (Rembrandt'ın boş "Kapanış"ı) kapanışla birleşir.
- **Ekran** (`NoraSanat/Ekranlar/Hikayeler/`):
  - `HikayeAna` (baştan): Öne çıkanlar (büyük 16:10 kart, eserin üstünde sanatçı · Yeni ve başlık; altında özet, süreler, kalp, yer imi; yanında yatay şerit), Devam et (dinlemedeyse dokununca çalar kalınan yerden tam ekran açılır, okumadaysa yazı), Sonra oku (en çok 4), Tüm hikâyeler → `HikayeArsiv` (gezinti yolunda `"arsiv"`).
  - `HikayeArsiv`: En yeni · Dönem (yapışkan yüzyıl başlıkları) · Beğendiklerim (boşsa açıklama). Satır `HikayeListeSatiri` (kare kapak, başlık, sanatçı · yıllar, süreler + durum, sağda kalp ve yer imi).
  - `HikayeTamCalar` (`KokGorunum`'da `fullScreenCover`, `HikayeCalari.tamEkran`): arka planda o an dinlenen bölümün eseri (bulanık, temanın zemini üstte), ortada aynı eser kırpılmadan ve adı; bölümde birden çok eser varsa 14 sn'de bir yumuşakça değişir (hareket azaltılmışsa geçişsiz). Başlık, sanatçı, bölüm adı, kalp, yer imi; ilerleme çubuğu bölüm çentikli, sürüklenir (sürüklerken o anın bölümü yazar; VoiceOver'da ±15 sn); önceki bölüm · −15 · oynat · +15 · sonraki bölüm; Sıradaki satırı ve Otomatik düğmesi (UserDefaults `hikayeOtomatik`, ilk açılışta açık; uyku zamanlayıcı kuruluysa otomatik geçiş yok); altta Hız (menü: 1× / 1,5× / 2×, Z4c'nin hızları) · Bölümler (yaprak: bölümler ve sıradakiler) · Uyku (15/30/45 dk, 1 saat, bölüm sonunda) · Metin (yaprak: metin sesle akar, paragrafa dokununca oradan, "Okumaya dön"). Üstte küçült ve AirPlay; aşağı çekince kapanır.
  - Küçük çalara dokununca artık tam ekran çalar (önce yazıya dönüyordu; "Yazıya dön" erişilebilirlik eylemi duruyor). Okumadaki ince çalarda bölüm adına dokununca da.
  - `HikayeCalari`: `git(sn)`, `bolumeGit`, `oncekiBolum` (3 sn kuralı), `sonrakiBolum`, `hizSec`, uyku zamanlayıcı (süre saatte, "bölüm sonunda" akışta), otomatik sonraki (2 sn sonra; kalınan yerden), kilit ekranında ilerleme çubuğunu sürükleme (`changePlaybackPositionCommand`).
  - `HikayeOkuma`: yazının sonunda Beğen · Sonra oku · Paylaş (başlık, sanatçı, alt başlık metni) çubuğu; "Daha fazla eser" (katalogdan, yazıda anılmayan 12 eser, yatay şerit); yazıdaki ya da şeritteki esere dokununca tam ekran görüntüleyici (`Goruntuleyici`, eserler arasında kaydırılır).
  - `HikayeDeposu`: kitaplık UserDefaults `hikayeKitapligi` (ilerleme kaydına ve yedeğe girmez, okuma yerleri gibi), `durum` ("Yeni" süzgeci), `kalanDakika` (dinlemedeyse kalan dinleme), `bolumEserleri`, `digerEserler`, `hikayeEserleri`.
- **CI** (`ekran.sh` `hikayeler`): `ana` OCR "kanlar" (Öne çıkanlar; önce Caravaggio'nun başlığıydı, artık en üstte en yeni yazı), `son` "Daha fazla", yeni `arsiv` ("En yeni"), `arsiv-donem` ("XIII": Giotto), `ana-devam` ("Devam et"; `-hikayeDevam` Vermeer dinlemede, Rembrandt okumada yarım, Goya sonra oku, Vermeer beğenildi), `arsiv-begendiklerim` ("Evde Kurulan"), `calar` ve `calar-gunduz` ("Otomatik"; `-hikayeCalar johannes-vermeer`: 3. bölümde duraklatılmış). Okuma yeri yazan çekimler sonda.
- **CI sonucu:** `aeba208` yeşil (run 45976680273: derle + 8 ekran grubu). OCR: ana "Öne çıkanlar · Gustave Caillebotte • Yeni · Yağmurlu Bulvarların Unutulan Mimarı … Tüm hikâyeler 60 yazı"; arşiv "En yeni · Dönem · Beğendiklerim", yalnız 4 yazıda "Yeni"; dönem "XIII. yüzyıl · Giotto … XIV. yüzyıl · Jan van Eyck … XV. yüzyıl"; devam "Dinleme • 18 dk kaldı · Gürültülü Bir Evde… · Okuma • 6 dk kaldı · Gölgeyi Yontan Adam"; son "Beğen · Sonra oku · Paylaş · Daha fazla eser · yazıda anılmayan 12 eser"; çalar "Şimdi dinleniyor · Küçük Sokak • 1658 · … Gün Işığının ve Mekânın Keşfi · 5:29 −20:40 · Sıradaki Gustave Courbet · Otomatik · 1× Hız Bölümler Uyku Metin". Görüntü arşivi bu oturumdan indirilemedi (blob alanı kapalı): Emre telefonda bakar.
- **Kalan / tuzaklar:** Linux'ta Swift yok: derleme ve testler yalnız CI'da. Hız seçenekleri Emre'nin Z4c kararıyla aynı kaldı (Neon 0,8–2 arası 6 hız önermişti). Atlama ±15 (kilit ekranıyla aynı; Neon +30 önermişti). Yazıların bölümlerine daha çok eser eklemek veri işi (sanat-atlasi `hikaye_ekle.py`); burada yalnız katalogdaki öbür eserler gösteriliyor.

### Z4f · Hikâyeler: ızgara, büyük ekran altyazılı dinleme, renkle ilerleyen okuma; sekme sırası (Claude)
**Devir notu:** Claude, 2026-11-27 · [PR #85](https://github.com/emrymn/nora-sanat/pull/85) · dal `claude/keen-euler-nms21d`. Emre (Z4e'yi telefonda görünce): "alttaki sekme sıralamasını bugün yolculuk çalış ve galeri şeklinde yap" (Hikâyeler ikinci kaldı, kendisi seçti); "çok sıra sıra olmuş, ben bütün hikâyeler gözüksün istiyorum"; "dinleme kısmında resim büyük ekran altta altyazı gibi hikâye anlatımı olsun"; "okuma kısmında da okunan yeri belli edecek şekilde renkle ilerlesin". Başlıkların ve bölüm adlarının sadeleştirilmesi ("çok yapay zekâ duruyor", "çok şairane") veri işi: sanat-atlasi'de (Neon yazar, Claude denetler); uygulama değişmeden alır.
- **Sekmeler:** `SekmeCubugu.sekmeler` = Bugün · Hikâyeler · Yolculuk · Çalış · Galeri (Çalış'ın rozeti dördüncü sekmede; testler güncellendi).
- **Ana ekran** (`HikayeAna`, baştan): yapışkan başlık, varsa Devam et (yatay küçük kartlar; dinlemedeyse çalar kalınan yerden tam ekran açılır), süzgeç hapları (Tümü: en yeni sırası · Dönem: yüzyıl başlıklı · Beğendiklerim · Sonra oku), iki sütunlu `HikayeKutusu` ızgarası (4:5 kapak, köşede Yeni/N dk kaldı/Okundu, yarımsa altta çizgi; sanatçı, başlık, süreler). Z4e'nin Öne çıkanları, Tüm hikâyeler satırı ve ayrı `HikayeArsiv` sayfası kalktı.
- **Tam ekran çalar** (`HikayeTamCalar`, baştan): koyu sahne; bölümün eseri bütün ekranda kırpılmadan (14 sn'de yavaşça %7 yakınlaşır; hareket azaltılmışsa yok; bölümde birden çok eser varsa 14 sn'de bir geçer); altta bölüm adı · eser adı ve okunan cümle (Newsreader 22) kelime kelime: söylenen beyaz, kalan soluk (`AltyaziAkisi.cumle` + yeni `ayir`). Arkada aynı eserin renkleri bulanık hale (Emre: "arkadaki renk halesi gitmiş"; Z4e'deki gibi). Resme ya da altyazıya dokununca denetimler (ilerleme, önceki bölüm · −15 · oynat · +15 · sonraki bölüm, Hız · Bölümler · Uyku · Metin) gizlenir/açılır; altyazı hep kalır. Üstte küçült, sanatçı/başlık (uyku kuruluysa kalan süre), kalp, AirPlay. Sıradaki ve Otomatik "Bölümler" yaprağında.
- **Zemin (Emre: "arkadaki renk halesi ve semboller hiçbirinde yok"):** Hikâyeler ana ekranı ve okuma artık Galeri'nin `SayfaZemini`'nde: tablonun iki renginden hale + sanatçının döneminin sembol deseni (okumada yazının kapağı ve sanatçısı; ana ekranda en yeni yazınınki). Ana ekranın yapışkan başlığı buzlu cam. `ZeminTablosu.Alan.hikayeler` (Galeri'nin son tablosunu değiştirmesin).
- **Okuma:** dinlenen paragrafta söylenmiş kelimeler pirinç, kalanı mürekkep (`HikayeOkuma.paragrafYazisi`).
- **Çalar:** `HikayeCalari.akis` (kayıtta kaydın kelime zamanlaması, yoksa tahmini), `gecerliAkis`, `kelime`; saat 120 ms (önce 250).
- **Çekirdek:** `AltyaziAkisi.ayir(kelime:aralik:)` (okunan/kalan; boşluk ve noktalama korunur), test `AltyaziAyirmaTests`.
- **Renkler (Emre seçti):** "pirinç rengi olmasın, çok Claude duruyor … ben seçeyim". Renk seçme sayfasında (claude.ai artifact, Gece/Gündüz önizlemeli) Emre'nin seçtiği zemin, yüzey, kenar, üç yazı tonu, vurgu (eski `--pirinc`), doğru, yanlış: `TemaRenkleri.gece`/`.gunduz` artık bunlar (sitenin sabitlerinin üstüne yazılır; türevler — saydam zeminler, `--notr-*`, `--tab-bg` — aynı oranlarla yeni renklerden). Sitenin kendi sabitleri `siteGece`/`siteGunduz` (kâhin testi onlarla). Emre: "günün resmiyle uyumluluğu ve arkaplandaki renk halesini kaldırma": günün tablosundan gelen vurgu (`ekran`/`hesapla`) ve renkli Gündüz eskisi gibi üstte; `zeminHex` yeni zeminleri verir (vurgu kontrastı onlara göre). Görüntüleyicinin ve başyapıt listesinin sabit pirinci de yeni Gece vurgusu.
- **Sonra:** Emre görüntüleri görüp "güzel" dedi; ana ekranın yeniden tasarımı (üstte Çalış'taki gibi kenardan kenara Öne çıkanlar, altında devamı) Neon'a verildi.
- **CI** (`hikayeler`): OCR'lar başlıktan bağımsız (başlıklar değişecek): `okuma` "1632", `dinleme` "1653", `ana` "Sonra oku", `donem` "XIII", `begendiklerim` "Vermeer", `calar` "Bölümler"; `-hikayeSuzgec` (yerine `-hikayeArsiv` kalktı).

### Z4g · Hikâyeler öne çıkanlar (Neon)
**Devir notu:** 2026-11-27 · dal `neon/hikayeler-one-cikanlar`. Emre: "Üstte öne çıkanlar olacak, altta da devamı olacak. Öne çıkanlar kısmı Çalış kısmındaki gibi üstü tüm ekran olacak."
- **Öne çıkanlar (`HikayeAna.oneCikanSahne`):** durum çubuğunun altına kadar uzanan kenardan kenara eser görseli (`KapakYuruyusu` yakınlaşması, üstte `KapakUstu.golge` hafif gölge, altta Çalış'ın 140 pt eğrisiyle `SayfaZemini` halesi ve dönem desenine pürüzsüz erime). `depo.oneCikanlar` (en yeni bitirilmemiş 5 yazı) yatay sayfalama (`scrollTargetBehavior(.paging)`), her sayfada sanatçı · yıllar, Newsreader başlık, en çok 2 satır alt başlık, "Oku" (dolu) ve "Dinle" (`calar.baslat(h); calar.tamEkran = true`) düğmeleri. Sayfa noktaları (dokunulabilir, VoiceOver ayarlanabilir); hareket azaltılmamışsa 8 sn'de bir kendiliğinden sonraki sayfa, kullanıcı dokununca/kaydırınca durur.
- **Üst çubuk:** görselin üstünde "Hikâyeler" (`KapakUstu.yazi`), arama ve Ben düğmeleri; aşağı kaydırınca (`onGeometryChange`) buzlu cam ince üst çubuk açılır ("Hikâyeler", arama, Ben).
- **Devamı:** varsa Devam et şeridi, "Bütün hikâyeler" ara başlığı (+ yazı sayısı), süzgeç hapları (Tümü · Dönem · Beğendiklerim · Sonra oku) ve iki sütunlu `HikayeKutusu` ızgarası (Tümü'nde öne çıkanlar da kalır). Arka planda `SayfaZemini` (aktif öne çıkan yazının kapağı ve dönemi) korundu.
- **Dokunulan dosyalar:** `NoraSanat/Ekranlar/Hikayeler/HikayelerSekmesi.swift`, `NoraSanat/Ekranlar/Calis/CalisAnaGorunumu.swift` (yalnız `KapakUstu` ve `KapakYuruyusu`'ndan `private` kaldırıldı), `koordinasyon/ISLER.md`.
- **Doğrulama:** iPhone 17 simülatöründe derlendi ve Gece / Gündüz (üst ve aşağı kaydırılmış) dört ekran görüntüsüyle doğrulandı.
- **Sonra:** Claude denetledi (derle yeşil), Emre ekran görüntülerine bakıp "güzel olmuş" dedi; birleştirildi (#86).

### Z4i · Hikâyeleri uygulamaya bağlamak (Claude)
**Devir notu:** Claude, 2026-11-28 · [PR #90](https://github.com/emrymn/nora-sanat/pull/90) · dal `claude/Z4i-hikaye-baglari`. Emre: "bu hikâyeleri harita kısmına da bağlamak istiyorum, uygulamayı daha bütüncül hale getirmek istiyorum; ressamın sayfası onun hikâyesi kısmına göndersin". Seçtikleri: sanatçı sayfası, Yolculuk haritası, Bugün, hikâyeden geri bağlantı.
- Yeni `Hikayeler/HikayeKopruleri.swift`: `HikayeKoprusu` (Oku → `KabukDurumu.yerliyeGit(HikayeAdresi.yazi)` ile Hikâyeler'de açılır; Dinle → bulunduğun yerde tam ekran çalar; dizi bölümü; Galeri'de sanatçı sayfası), `HikayeKopruRengi` (tema / Bugün / harita paletleri), `SanatciHikayeKarti` (kapak, başlık, süreler, Oku · Dinle), `SanatciDiziBolumleri` ("Dizilerde"), `HikayeSeridi` (yatay kapaklar).
- Yerleri: `SanatciSayfasi` künyenin altı; `DurakPenceresi` en altta "Hikâyeler" şeridi (dokununca pencere kapanır); `BugunHayati` "Resmi gezdin"de sanatçı sayfası/eserler karolarının altı (site ile yan yana çekimlerde tur ve karoların yeri değişmesin); `HikayeOkuma` sonunda "Galeride" (sanatçı ya da dizinin sanatçıları → Galeri). Eserlere dokununca görüntüleyici zaten açılıyordu.
- Çekirdek: `DiziKatalogu.sanatcininBolumleri` (+ test). `HikayeDeposu` Hikâyeler sekmesi açılmadan da yüklensin diye bu ekranlar `yukle()` çağırır (bir kez iner).
- CI: hikayeler grubunda `kopru-sanatci` (Vermeer), `kopru-sanatci-dizi` (Michelangelo), `kopru-galeride` (`-hikayeKaydir galeride`); yolculuk grubunda `yerli-yolculuk-durak-hikayeler` (`-pencereAlta`). Z4h'den beri kırmızı olan hikayeler grubu da düzeldi: ana ekran OCR'ı "Diziler", süzgeçli ve Devam et çekimleri ilgili yere kayar, okuma sonu LazyVStack çizildikten sonra yeniden kaydırılır.
- **Tuzaklar:** boş görünüm `.task`'ı çalıştırmaz: kart yoksa depoyu ebeveyn yükler (sayfa, pencere, Bugün). LazyVStack'te iç kimliğe (`galeride`) ancak blok çizilince kaydırılır.

### Z4h · Hikâyeler'e "Diziler" rafı (Neon)
**Devir notu:** 2026-11-28 · dal `neon/diziler`. Kaynak veri biçimi: `sanat-atlasi` `diziler/PLAN.md` ve `data/diziler.json` (PR #280 `claude/dizi-dueller` @ `57257c3`; `Düellolar`, 3 bölüm).
- **Veri ve indirme:** `HikayeDeposu.indir` artık `SiteVerisi.veri(DiziVerisi.dosya)` ile `data/diziler.json`'ı `sanatci_hikayeleri.json` ile aynı yoldan indirir ve önbelleğe alır (K3; sitede henüz yayınlanmadıysa ya da dosya yoksa raf sessizce gizlenir).
- **Çekirdek (`Paketler/NoraCekirdek`):**
  - `Hikayeler/Dizi.swift`: `Dizi`, `DiziBolumu`, `DiziKatalogu`, `DiziVerisi.coz`, `DiziIlerleme`, `DiziKurallari` (`sirala`: yarım kalanlar en başta, başlanmamışlar dosya sırasında, bitenler sonda; `kapakEserleri`: bölümlerden dönüşümlü en çok 3 tekil eser; `ilerleme` ve `bolumDurumu`; `siradakiBolum` ve `siradaki`; `toplamOkumaDakikasi`; `donemSanatcisi`; `ara`; `commonsEseri`).
  - `Hikayeler/SanatciHikayesi.swift`: `HikayeEseri`'ne opsiyonel `sanatci` ve `commons` (Wikimedia Commons dosya adı) + `kimlik` eklendi; `SanatciHikayesi`'ne opsiyonel `dizi`, `sanatcilar`, `bolumSirasi`, `kapakEseri` ve `ilgiliSanatcilar` eklendi (mevcut sanatçı hikâyeleriyle tam uyumlu).
  - `Hikayeler/HikayeSesi.swift`: `sesVarMi` ve `dinlenebilir` (sanatçı hikâyelerinde ses yoksa telefonun sesi sürer; dizi bölümlerinde ses kaydı henüz yoksa `false` → ses eklendiğinde otomatik açılır).
  - `Gecis/Sekme.swift`: `HikayeAdresi.dizi(_:)`, `diziBolumu(_:_:)`, `diziYolu(_:)` (`#/dizi/<dizi>` ve `#/dizi/<dizi>/<bolum>`).
  - Testler: `DizilerTests.swift` (5 test grubu) ve `Ornekler/hikayeler/diziler.json`; tüm paket testleri (271 test, 0 hata) geçti.
- **Ekranlar (`NoraSanat/Ekranlar/Hikayeler/`):**
  - `DiziSayfasi.swift` (yeni): `DiziKolaj` (3'lü editoryal kolaj / ikili / tek kapak), `DiziKarti` (tek dizide tam genişlik, çok dizide yatay kaydırmalı kart; durum rozeti, bölüm sayısı ve toplam süre, açıklama, ilerleme çizgisi), `DiziSayfasi` (kapak kolajı, başlık, açıklama, ilerleme özeti, başla/devam et düğmesi ve sırayla bölümler: numara, başlık, alt başlık, sanatçı adları, süre, okundu/yarım işareti; `SayfaZemini` halesi ve dönem deseniyle).
  - `HikayelerSekmesi.swift`: `HikayeRota` (`.yazi`, `.dizi`, `.bolum`), `HikayeAna`'da öne çıkanlar + Devam et'ten sonra, "Bütün hikâyeler"den önce `Diziler` rafı; `HikayeArama` dizi bölümlerini de arar.
  - `HikayeOkuma.swift`, `HikayeDeposu.swift`, `HikayeCalari.swift`, `HikayeCalarGorunumu.swift`, `HikayeTamCalar.swift`: yeni okuyucu/çalar yazılmadan mevcut yapılar dizi bölümlerini, çoğul sanatçı adlarını, `qid` + `commons` eserlerini (kurs eserinden künye + R2/Commons küçük resim) ve dizi içi sıradaki bölümleri destekleyecek biçimde genişletildi. Ses kaydı olmayan bölümlerde `Dinle` düğmesi (başlık ve üst çubuk) gizlenir.
- **Doğrulama:** `swift test` (271/271 yeşil), iPhone 17 simülatöründe `CODE_SIGNING_ALLOWED=NO` ile derlendi, Gece ve Gündüz'de 4×2 = 8 ekran görüntüsü (ana ekranda raf, dizi sayfası, bölüm okuma ve kaydırılmış hâli) alındı. `project.pbxproj`'a dokunulmadı.
- **Not:** `data/diziler.json` canlı sitede henüz yayınlanmadığı için (sanat-atlasi PR #280 birleşmeyi bekliyor) simülatörde `SiteVerisi` önbellek yoluna (`Library/Caches/SiteVerisi/diziler.json`) konularak sınandı.

### Z4q · Yeni kurulum siteyi beklemesin (Claude)
**Devir notu:** Claude, 2026-12-11 · [PR #99](https://github.com/emrymn/nora-sanat/pull/99) · dal `claude/Z4q-yeni-kurulum`. Emre simülatörde yeni kurulumu denedi: Bugün "Günün tablosu yüklenemedi" dedi, Hikâyeler, Yolculuk, Çalış ve Galeri sonsuza kadar "… hazırlanıyor…" dedi; telefonda sorun yok.
- **Neden:** dosya yoksa `IlerlemeKoprusu.yuklu` ilerlemeyi gizli siteden taşımayı (`tasi`, `okumaBetigi`) bekliyordu; `callAsyncJavaScript`'in süre sınırı yok, sekmelerin ilk yüklemesi buna bağlıydı. Telefonda dosya olduğu için bu yol hiç çalışmıyordu. Ayrıca `SiteVerisi.veri` inemeyen dosyada eski kopyaya döndüğü için telefon indirme sorunlarını gizler (değişmedi).
- **Ne değişti:**
  - `IlerlemeDosyasi.okuYaDaBaslat`: kayıt yoksa `IlerlemeKurallari.varsayilan` yazılır; okunamayan kaydın üstüne yazılmaz (+2 test, `IlerlemeKurallariTests`).
  - `IlerlemeKoprusu.yuklu` taşıma yerine bunu kullanır; yeni kurulumda `ElleOdaklar.yeniKurulum()` alındı işaretini koyar. `tasi()` silindi; `okumaBetigi` kullanılmıyor ama duruyor.
  - `WebKabugu.gerekli` = dosya var ve elle odaklar alınmadı (ya da DEBUG `-yalnizSite`). Yeni kurulumda site hiç açılmaz.
  - `calistir`: ayna betiği en çok `betikSuresi` (15 sn) bekler, sonra `.siteYok`. `benBetigi` (Ben'in betikleri) ayrı çağrı ve süresiz kaldı; yalnız site açıkken çalışır, önce süreli aynayı bekler.
  - Yeni kurulumun boş ilerlemesi sitenin başlangıç konularıyla başlar (`data/baslangic_ilerleme.json`: 1-6, 9, 10, 11; sitenin `ilerlemeYukle`'si gibi). `IlerlemeKurallari.baslangicKonulari` dosyayı okur, `okuYaDaBaslat(…, islenen:)` yazar; köprü dosyayı en çok `baslangicSuresi` (8 sn) bekler, inmezse boş başlar (+1 test). İlk sürümde liste boştu: yeni kurulumda Çalış "Henüz açık sanatçı yok" diyordu (PR #100'ün `ekran (calis)` işi bunu yakaladı).
- **Değişmeyen:** dosyası olan kurulum (Emre'nin telefonu) aynı yoldan açılır; ilerlemeye dokunulmaz.
- **Bugün hatası (Emre'nin isteğiyle, G klasörüne dokunuldu; açık PR'larla çakışma yok):** kodda simülatöre özgü bir neden bulunamadı: bütün adresler https, ATS ayarı yok, süreler makul (veri 20 sn, görsel 30 sn). Telefon eski kopyayla indirme sorunlarını gizlediği için asıl neden görünmüyordu. Şimdi:
  - `AgHatasi` (NoraCekirdek): URLError, HTTP durumu ve indirme hatalarının kısa Türkçe nedeni (+test).
  - `SiteVerisi.sonHata`: son inemeyen dosyanın "sunucu: dosya · neden"i; `sonHatayiSil` (+test).
  - `BugunDeposu`: "Yeniden dene"de eski hata kalkar, gösterge çıkar; hata olunca nedeni (veri dosyası ya da görsel; görsel için bir kez daha denenip nedeni alınır) hatanın altında görünür ve Ayarlar → Gelişmiş → Hata günlüğü'ne ("bugun") yazılır.
- **Kalan:** asıl ağ nedeni Emre'nin Mac'inde görülecek (simülatörde hatanın altındaki satır). Öbür sekmelerin hata ekranları nedeni henüz göstermiyor.
- **Bilinen sınır:** Z2b öncesi bir sürümden doğrudan güncellenen, ilerleme dosyası olmayan bir kurulum artık boş başlar; sitedeki eski veri silinmez ama taşınmaz. Bilinen tek kurulum (telefon) çoktan taşındı: sekmeleri dosyadan okuyor.
- **CI:** `derle` 563bd0a'da yeşil (iki yeni test geçti). Bu oturumda Swift yoktu.

### Z4r · Site kendi alan adından (Claude)
**Devir notu:** Claude, 2026-12-11 · [PR #100](https://github.com/emrymn/nora-sanat/pull/100) · dal `claude/Z4r-alan-adi` (Z4q'nun üstünde; #99'dan sonra birleşir).
- **Neden:** Z4q'nun hata satırı Emre'nin simülatöründe "sanat-atlasi.pages.dev: data/ikonografi.json · Sunucu zamanında cevap vermedi" dedi. Emre'nin Mac'inde `curl` 30 sn'de zaman aşımına uğradı; telefonun Safari'sinde adres ne Wi-Fi'de ne mobil veride açıldı. Haberlere göre Cloudflare Pages (`*.pages.dev`) Türkiye'de 25 Kasım 2025'ten beri erişime kapalı (kaçak maç yayınları kararı). Telefon eski kopyalarla çalıştığı için fark edilmemişti; aynı kod GitHub'ın (ABD) simülatöründe sorunsuz.
- **Ne değişti:** `SiteVerisi.site` = `https://atlas.noracloud.ai/`. Veri dosyaları, sitenin kendi görselleri (`GorselAdresleri` kökü), imzalar ve widget (`TabloYukleyici`) buradan türer.
  - Bugün → Paylaş kartının imzası (`BugunPaylas.swift`) da `atlas.noracloud.ai` yazar (Emre'nin isteğiyle, 2026-12-12): kartı alan kişi eski adresi Türkiye'de açamıyordu. CI'daki OCR denetimi yalnız "Sanat Atlas"ı arar.
- **Testler:** kâhin cevapları site eski adresteyken alındığı için `SiteKatalogu(dosyalar:kok:)` eklendi; `SiteVerisiTests` ve `CevrimdisiTests` katalogu `SiteVerisiTests.kahinKoku` (eski adres) ile kurar, karşılaştırma aynı sıkılıkta. `testKaynakYoksaSitedenKucukKopya` öneki `SiteVerisi.site`'tan alır.
- **Bilerek değişmeyen:** `WebKabugu.adres` (gizli site) eski adreste: sitenin localStorage kaydı adrese bağlı, taşınırsa telefondaki eski kayıt (elle odaklar) okunamaz. `WKAppBoundDomains` bu yüzden değişmedi.
- **Ön şart (Emre):** Cloudflare → Workers & Pages → sanat-atlasi → Custom domains → `atlas.noracloud.ai`. Bu yapılmadan birleştirilirse uygulama hiçbir yerde veri indiremez; CI `ekran` işleri de kırmızı olur.
- **Denenmedi:** koddaki öbür `pages.dev` yazımları aranamadı (bu oturumda kod araması kapalıydı); `SiteVerisi.site`'tan türemeyen sabit bir adres varsa eski adreste kalır. Sitenin kendi kodunda (`emrymn/sanat-atlasi`) `pages.dev` yazıyorsa ayrıca bakılmalı. `-yalnizSite` karşılaştırmalarında site eski adresten, yerli ekran yeni adresten okur; görsel adresleri farklı çıkabilir.

### GPT incelemesi düzeltmeleri: A ve B oturumları (Claude)
Kaynak: GPT'nin tasarım raporu (`Nora-Inceleme.html`, 2026-12-11); iddialar main 5ff1c6a'da doğrulandı. İş iki hesaba bölündü: A (Çalış · Ben · Kurs) ve B (Galeri · Hikâyeler · Yolculuk). Ana oturum denetleyip birleştirir; ISLER ve README'yi o yazar.

- **A1 · Onaysız silme/işleme ve yedek akışı** · Claude (A oturumu), 2026-12-12 · [PR #103](https://github.com/emrymn/nora-sanat/pull/103) · dal `claude/A-onaylar`.
  - Yarım tur × "Turu sil? n/m kart tamamlandı" sorar.
  - "1–N arası hepsi işlendi" yalnız işlenmemiş konuları sayar ve açılacak sanatçı sayısını söyler (`BenPanosu.topluIsleme`, testli).
  - Yedek: birincil düğme "Dosyalar'a kaydet". `sonYedek` yalnız dosya kaydı başarılı olunca yazılır (`yedekKaydedildi`). Panoya kopyalamak ikincil ve tarih yazmaz.
  - Siteden fark: sitede "Yedekle" tarihi hep yazar.
  - `IlerlemeKoprusu.yedekAl()` kalktı, yerine `yedekMetni()` geldi.
- **B1 · Koleksiyon tek simge; "Adı dinle" / "Hikâyeyi dinle"** · Claude (B oturumu), 2026-12-12 · [PR #105](https://github.com/emrymn/nora-sanat/pull/105) · dal `claude/B-koleksiyon-dinle`.
  - Eser koleksiyonu her yerde yer imi (`KoleksiyonSimgesi`): görüntüleyici, Yakın okuma, Galeri girişi. Kalp yalnız hikâye beğenisi. Sitede Galeri'deki işaret kalp.
  - Boş koleksiyon metni yön söylemiyor: "üstteki yer imine".
  - Künye ve Bugün'de ad okuyan düğme "Adı dinle". Hikâye kartında "Hikâyeyi dinle · N dk".
- **A2 · Ben/Çalış netliği** · Claude (A oturumu), 2026-12-12 · [PR #104](https://github.com/emrymn/nora-sanat/pull/104) · dal `claude/A-netlik`.
  - Ben panosu Sanatçı · Kalıcı (ⓘ açıklama) · Tekrar · Yeni. Tekrar ve Yeni Çalış'ın karışık tur özetinden (`CalisKurallari.turBilgisi`). Eski "Tekrar" sitenin `vade`'siydi. Tur düğmesinin başlığı `BenPanosu.turBasligi`.
  - "İşlendi yap" → "Kursta bu konuyu bitirdim": önce `KonuBitirmeOnizlemesi` (girecek sanatçılar), sonra "Evet, bitirdim". Ben › Sıradaki konu ve Yolculuk › Kurs penceresi.
  - Geliştirici modu: Ben ve Çalış başlığında "DENEME" hapı. Ayarlar üstünde durum kartı ve "Modu kapat". `Ilerleme.gelistiriciModu`.
  - Ben hizası: sayılara `cssSatir` (sitenin `line-height: 1`), pano ~29 pt kısaldı.
  - Tuzak: `KonuBitirmeOnizlemesi` `BenKitaplik.swift`'te; Yolculuk da kullanıyor.
- **B2 · Yanlış cevapta ilk ipucu; hikâye sonunda "Sıradaki · Burada dur"** · Claude (B oturumu), 2026-12-12 · [PR #106](https://github.com/emrymn/nora-sanat/pull/106) · dal `claude/B-yolculuk-hikaye-sonu`.
  - Yolculuk'ta yanlış ya da "bilmiyorum" cevabında ipucunun ilk cümlesi "Sonraki"nin üstünde görünür. Kartlar o an 36 pt alçalır; kalan cümleler yaprakta.
  - Karışık kartta ipucu sitedeki gibi bütünüyle gizlenmez; yalnız akımı ele veren cümleler çıkar (`CevapYazilari.cumleler`, `akimiGizle`, `ilkIpucu`, testli).
  - Tam ekran çalarda yazının son 15 sn'sinde "Sıradaki · Burada dur". `buradaDur` yalnız o dinlemeyi etkiler; `hikayeOtomatik` değişmez.
- **B3 · Harita madalyonu, süzgeçler ve açılış konumu sitedeki gibi** · Claude (B oturumu), 2026-12-12 · [PR #107](https://github.com/emrymn/nora-sanat/pull/107) · dal `claude/B-site-farklari`. Site @ 3e1224e Playwright'la ölçüldü.
  - Halka = sembol + 54 (sitenin `padding-inline: 10px`'i).
  - Süzgeçler: açık 1.2, şimdiki 1.1, kilitli sıcak sepya.
  - Haritanın alt kenar boşluğu kalktı: dipte siyah şerit yok, dipteki durakta açılış doğru.
  - Konum işareti `scale: 1.14` payıyla.
  - Değiştirilmedi: Galeri akım sayfasındaki palet şeridi ve italik eser adı zaten iki tarafta var (CI `galeri-yan-yana-akim`). Tanış'taki ad başlığı sitede de var; yerli ekran vitrini öne alıyor (Emre bunu seçti).
- **Denetim:** Claude (ana oturum), 2026-12-12. Beşi de onaylandı (sıra A1 → B1 → A2 → B2 → B3); üçü, birleştirme sırası A1 → B1 → A2. A1 ve A2 aynı dosyalara dokunuyor, çakışmasız.
- **Kalan:**
  - Tanış sırası: Emre 2026-12-12'de uygulamadakini seçti (büyük eser üstte, ad altında); siteye çevrilmez. Metnin alttaki karta girmesi Z4s'de (PR #108).
  - Grup 3 (çevrimdışı paketler, karşılaştırma, yıl girişi …) sonraya.

### S · Soru ekranı: Çalış'ta yeni tasarım, uzun adlar, grup sonu hatırası (Claude)
**Devir notu:** Claude, 2026-12-12 · dal `claude/soru-sayfasi`. Kaynak: Nora-Inceleme (12 Aralık) öneri 12 ve ek bulgu 04; Emre: "çalış kısmı da eski".
- **Çalış:** `PekistirmeEkrani` ters olmayan kartta `BolumSoruKarti`'nı kullanır (Z3y'nin Geniş Tuval + El Yelpazesi). Ters kart `KartGorunumu`'nda kalır. CI adımları (`-pekistirAdim`) modelle yürüdüğü için değişmedi.
- **Uzun adlar:** `BolumSoruKarti.izgara`: `dynamicTypeSize >= .xLarge` ya da `SoruYelpazesi.olcu(...).satir > 2` ise şıklar 2×2 ızgarada (aynı `MuzeKarti`, eğiksiz, 15 pt, en çok 3 satır). Cevap kartında ad o düzende 3 satıra iner.
- **Grup sonu:** `GrupHatirasi.sec` (çekirdek, `GrupHatirasiTests`): en çok yanlış yapılan sanatçının ilk yanlış eseri; hatasız turda son eser. `bakis`: "Nasıl tanırım?" ipucunun ilk cümlesi. `GrupOzeti`'nde düğmelerin altında kart; × ile kapanır, "Büyüt" tam ekran. Puan, sergi, kilit değişmez.
- **Görülmedi:** ızgara büyük yazıda, hatıra kartı; CI'da görüntü adımı yok.


### G3 · İnceleme grup 3: yıl girişi, karşılaştırma, ilk kullanım (Claude)
**Devir notu:** Claude, 2026-12-12 · dal `claude/grup3-kesif`. Kaynak: Nora-Inceleme 10, 08, ek 03 (sitede yoklar).
- **10 · Yıl girişi:** `ZamanEkrani` yıla dokununca uyarı penceresinde sayı klavyesi; `ZamanKadrani.yilCoz`/`aralik` (testli). Aralık dışında "Bu yıl cetvelde yok". Okların altında adım yazılı.
- **08 · Karşılaştırma:** `SanatciKarsilastir` satır satır: adlar → ilk eserler yan yana → ilk "Nasıl tanırım?" cümleleri (`CevapYazilari.ilkIpucu`), "Tam metni oku" → kalan eserler. `.xLarge` ve üstünde sanatçılar alt alta. Fark adımları ("01/03 · Kumaş") içerik gerektirdiği için yapılmadı.
- **ek 03 · İlk kullanım:** açık sanatçı yoksa Çalış'ta "Kursta nerede kaldın?" menüsü (`BenPanosu.topluIsleme` onayı, `PekistirmeModeli.konulariIsle`); "Önce eserlere göz at" dönemlere gider.
- **06 · Çevrimdışı paketler:** `CevrimdisiPaket` (tüm arşiv / dönem / koleksiyon, çekirdek, `CevrimdisiPaketTests`). Liste paketlerin birleşimi; paket silinince `CevrimdisiDepo.yalnizBunlariTut` kalan birleşimin dışındakileri siler (ortaklar kalır). Kayıt yoksa eski kurulum `[.hepsi]` sayılır, telefondaki eski indirme silinmez. Ek alan `ekBayt`, boş yer `volumeAvailableCapacityForImportantUsage`, Wi-Fi istek başına `allowsCellularAccess`. İndirme sürerken paket silinmez (önce Durdur). Kâhin (`cevrimdisi.mjs`) tüm arşiv listesini denetlemeye devam eder.
- **Görülmedi:** dördü de simülatörde/telefonda; CI'da görüntü adımı yok.
### Z5a · Sanatçı sayfası: portre, biyografi, hikâye (Claude)
**Devir notu:** Claude, 2026-12-12 · dal `claude/Z5a-sanatci-profili`. Kaynak: Emre'nin yüklediği `Atlas-Sanatci-Paket.zip` (Claude-Atlas-Sanatci.txt madde 1–4 ve 6, Atlas-Sanatci-Referans.pdf s. 1–2, Atlas-Akis.mp4, Atlas-Oyku.mp4, web prototipi Atlas-Oyku.js). Sitede yok; uygulamaya özel.
- **Yeni `Galeri/SanatciProfili.swift`:** `SanatciKapagi` (tam ekran portre 1,6 sn'de aydınlanır; ad 350 ms, yıllar 500 ms, imza 620 ms, düğme 800 ms gecikmeyle belirir; adın yanında 44 pt altın hoparlör, IPA yalnız ses çalarken), `SanatciBiyografisi` (akım etiketi → salon, iki satırlık altın baş harf `BasHarfliMetin`, "Biyografiyi oku" → `BiyografiSayfasi` tam metin ve kaynak), `HikayeKitapKarti` (kitap kapağı, başlık, Oku/Dinle süreleri; ses yoksa Dinle, hikâye yoksa kart yok), `SanatciIsigi` (yalnız bu sayfada Gece/Gündüz, 1,25 sn; genel tema ayarı değişmez).
- **`SanatciSayfasi`:** `SanatciAkisi` tek akış: kapak → biyografi (`id("biyografi")`) → hikâye → Temalarda → eserler ve eski bölümler (notlar, Nasıl tanırım, yakın okuma, dönem, karşılaştır, önemli eserler). "Hayatı ve eserleri": 85 ms sonra 1,13 sn'de biyografiye kayar; hareket azaltılmışsa hemen. Ders bilgisi (yıllar · Kursta Konu, seviye satırı) biyografinin altında. Eski `SanatciKunyesi` kullanılmıyor (Z5c'de silinecek).
- **Çekirdek:** `Biyografi` (`biyografiler.json`; özet ilk paragrafın baş cümleleri, 220–380 karakter; testli `BiyografiTests`). `GaleriKatalogu.ekDosyalar`: biyografi dosyası gelmezse Galeri yine açılır.
- **Daha önce yapılmış, tekrarlanmadı:** okuyucunun kitap açılışı (HikayeOkuma `KapakAcilisi`, -51°, 750 ms; Animasyonlar 2).
- **Kalan (Z5b, Z5c):** eser seçkisi (yaldızlı çerçeve, küçük resimler, renk haleleri, "Galeride gez"), Tümü ekranı (büyük ve ikili sıralar, arama, yıla göre), galeri odası (ışık 1,25 sn, haleler, tam ekran 630/480 ms, "Ayrıntılı incele").
- **Görülmedi:** simülatör görüntüsü `ekran` etiketiyle; telefonda deneme listesi Z5a-1…4.
### Z5b · Sanatçı sayfası: eser seçkisi ve Tümü (Claude)
**Devir notu:** Claude, 2026-12-12 · dal `claude/Z5b-eser-seckisi` (Z5a'nın üstünde). Kaynak: Claude-Atlas-Sanatci.txt madde 5 (`.vgakis`, `.vgamb`, `.vgasma`, `.vgiz`, `.vgarsiv`, `diz()`), Atlas-Sanatci-Referans.pdf s. 3–4.
- **Yeni `Galeri/EserSeckisi.swift`:** `EserSeckisi` en bilinen beş eser yatay sayfalarda (`.paging`); askı clamp(242, %37, 340) pt, tablo en çok %83 × clamp(214, %33, 308), kırpmasız, `YaldizCercevesi` (altı halka + gölge, yerleşimde yer kaplamaz). Kaydırırken askı −11° × uzaklık döner (hareket azaltılmışsa dönmez). "01 / 05" sayaç, ad (Bodoni 24–34), "tarih · müze" (müze yoksa yalnız tarih). Küçük resimler 46 × 55, kaydırmayla eşzamanlı; dokununca o esere kayar. Arkada seçili eserin bulanık ışığı 0,65 sn'de değişir (eserin piksellerine filtre yok). Çerçeveye dokununca görüntüleyici o eserden; "Galeride gez" seçili eserden başlar.
- **`TumEserler` yeniden:** yapışkan üst çubuk (geri · SANATÇI · ara), "Eserler" Bodoni 41, "n eser"/"Eser bulunamadı", "Yıla göre sırala"/"Önerilen sıraya dön"; her beşinci eser yaldızlı çerçevede tam genişlik (en çok ekranın %52'si), aradakiler ikişer; ilk altı kart 55 ms arayla 480 ms'de belirir. Görüntüleyici süzülmüş/sıralanmış listeyle açılır. Eski iki sütunlu duvar (`IkiSutunDuvar`) konu sayfalarında duruyor.
- **Çekirdek:** `SeckiKurallari` (seçki, sayaç, alt satır, Türkçe küçük harfle arama, yıla göre kararlı sıra, büyük/ikili sıralar; testli `SeckiKurallariTests`).
- **Sayfada:** eski "Eserleri · n" şeridinin yerine seçki; eseri olmayan sanatçıda bölüm hiç çıkmaz (madde 7, boş bölüm yok). `EserSeridi` artık kullanılmıyor (Z5c'de silinecek).
- **Kalan (Z5c):** galeri odası (ışık 1,25 sn, renk haleleri, çerçeveden tam ekrana 630/480 ms, "Ayrıntılı incele"); şimdilik "Galeride gez" ve çerçeve mevcut görüntüleyiciyi açar.
- **Görülmedi:** simülatör görüntüsü `ekran` etiketiyle; telefonda deneme listesi Z5b-1…3.
### Z5c · Sanatçı sayfası: galeri odası ve tam ekran (Claude)
**Devir notu:** Claude, 2026-12-12 · dal `claude/Z5c-galeri-odasi` (Z5b'nin üstünde). Kaynak: Claude-Atlas-Sanatci.txt madde 6 (`.oda`, `.vgduvar`, `hale(j)`, `.cer`, `gez(j)`, `degis()`, `buyut()`, `.vgyakin`), Atlas-Hale.mp4, Referans s. 5.
- **Yeni `Galeri/GaleriOdasi.swift`:** `GaleriOdasi` sayfanın üstünde açılır (altındaki kaydırma yeri korunur, sekme çubuğu kalır). Duvar Gece #293831, Gündüz #e7d5b7 (ince dikey çizgiler, tepe ışığı, Gündüz parıltısı); ışık düğmesi sayfanın ışığını 1,25 sn'de (.42,0,.25,1) değiştirir, simge 610 ms'de döner. Gündüz'de duvara tablonun renklerinden dört hale düşer (0,72 sn'de değişir). `AltinCerceve` kalın pervaz; tablo kırpılmaz, filtre yok. Açılışta dokunulan çerçeveden %42 ölçekle 690 ms'de yerine gelir; künye 230 ms, alt sıra 240 ms sonra belirir. Önceki/sonraki, küçük resimler ya da askıda 45 pt kaydırma: eski çerçeve 535 ms'de −110% ve 13° ile çıkar, yenisi 45 ms sonra 650 ms'de girer.
- **`TamEkranEser`:** çerçeveden 630 ms'de (.32,0,.16,1) büyür, kapanışta 480 ms'de aynı yere döner; zemin 510/440 ms, yazı ve kapat düğmesi 310 ms sonra 335 ms (dönüşte 175 ms). "Ayrıntılı incele" mevcut görüntüleyiciyi açar. Odadaki çerçeve ve Tümü'ndeki eserler bunu kullanır.
- **Bağlantılar:** seçkide çerçeve → oda o eserden (uçarak), "Galeride gez" → oda seçili eserden.
- **Çekirdek:** `TabloRenkleri.hale` (en ağır üç ton dilimi, canlı aralığa getirilir; testli). Uygulamada `TabloRengi.hale` (adres başına bir kez; piksel çıkarımı `cift` ile ortak).
- **Silindi:** kullanılmayan `SanatciKunyesi.swift` ve `EserSeridi` (`SanatciUst` konu sayfalarında kullanıldığı için duruyor).
- **Görülmedi:** simülatör görüntüsü odayı açmaz (dokunma gerekir); telefonda deneme listesi Z5c-1…3.
### Z5d · Sanatçı sayfası: küçük portre kapağı ve eser detayı (Claude)
**Devir notu:** Claude, 2026-12-13 · dal `claude/eloquent-cannon-bdi9rx`. Kaynak: Emre'nin yüklediği `Atlas-Sanatci-Guncel.zip` (BASLA.txt; 01-Profil/Claude.txt, 02-Portre/Claude.txt + LorenzettiYeni.html/.jpg + portreler.json, 03-Eser/Claude.txt + Eser.html/.css/.js + Eser.jpg + Inceleme.jpg/.mp4). Sitede yok. 01-Profil'in tamamı Z5a–c'de yapılmıştı; korundu, tekrarlanmadı (madde 5'teki "tabloya dokununca eser detayı" bu işte).
- **02 · Küçük portre kapağı** (`Galeri/KucukPortreKapagi.swift`, çekirdek `Galeri/PortreKapagi.swift`): `PortreKapagi.duzen` kararı veriden verilir (görsel inmeden; kapak açılırken iki tasarım arasında zıplamaz). Kural: hedef ekranı doldurmak için gereken piksel genişliği/yüksekliği kaynağın boyutlarına ayrı ayrı bölünür, büyüğü 3'ü aşarsa küçük kapak. Kalibrasyon: yoğunluk en çok 2x (sitenin portreleri 600 × 792; 3x'le hepsi 3,23'te eşiği aşardı; 2x'le iyi portreler 2,15'te tam ekran kalır, Picasso 278 × 367 → 4,64). Kaynak boyu künyedeki `portre_en` ve sitenin 792/600 oranı. Sanatçı kimliğiyle tercih: portreler.json'daki 43 "Küçük portre önerisi" (`PortreKapagi.tercihler`, neden ile); "Çerçeveli gravür" olanlar `.gravur` (dış kare çerçeve yok, kâğıt zemine karışır: çizgiler aydınlıktan saydamlığa çevrilip sepya/Gece'de açık altın boyanır), öbürleri oval madalyon. Portresi olmayan sanatçı mevcut kapakta (eserle) kalır.
  - Görünüm: üstte en bilinen eser odağına göre (`resim.odakli`), dokununca eser detayı; eser yoksa dönem rengi + motif. Kâğıt kemeri, madalyon, iki yanda motif (ortası maskeli; 1,6 sn'de çizilir), dönem, ad + 44 pt hoparlör (IPA ses boyunca), yıllar, imza (mürekkep renginde, 1,1 sn'de soldan), "Hayatı ve eserleri". Motif akıma göre (`PortreMotifi.motif`: Gotik/Romanesk/Antik → kemerler; Kübizm, Dada, Sürrealizm, Ekspresyonizm, Sembolizm, Art Nouveau → kırık düzlem; Empresyonizm, Post-Empresyonizm, Ukiyo-e, Hollanda Altın Çağı, Realizm → masa/natürmort; kalanı → manzara ve kent). Sol haleler eserin renginden. Önizlemenin "Tam ekranla karşılaştır" ve örnek değiştirme okları alınmadı.
- **03 · Eser detayı** (`Goruntuleyici/EserDetayi.swift`, çekirdek `Goruntuleyici/EserDetayKurallari.swift`): seçkide çerçeve, galeri odasında çerçeve, kapaktaki eser ve Tümü'ndeki kartlar tek dokunuşla açar (`EserDetayAcilisi`, `.eserDetayi(...)`). Eser bütün koleksiyonda kalıcı kimliğiyle (`anahtar`, yoksa QID) bulunur; sayaç "01 / 36". Tablo dokunulan çerçeveden 430 ms'de yerine gelir; kapatınca aynı eserde ve normal ölçekteyse aynı çerçeveye döner, değilse solar; örtü animasyonsuz açılıp kapanır (aynı anda tek örtü; galeri odası altta açık kalır). Görsele dokunulan noktaya 2,4 kat yakınlaşır, sürükleyerek gezilir, yeniden dokununca sıfırlanır; çimdik 1…6; normal ölçekte yana kaydırma (45 pt, 1,3 oran) eser değiştirir, değişince yakınlaşma/inceleme/hikâye/mesaj sıfırlanır. Altında ‹ Yakınlaştır › , sanatçı · yıl, başlık (50 karakterden uzunsa küçük), özgün ad, eser notu (yoksa akım), "n ayrıntı | Dinle" (`DinleEkrani`, gerçek ses), "Resmin hikâyesi" (mevcut panel, "Karakterleri resimde gör" incelemeyi açar), "Konunun hikâyesi" (Galeri › konu), "Müze · Kaynak ↗" (kaynak sayfası), "Bu görsel hatalı mı?" (bildirim menüsü), koleksiyon (kaydet). Yüksek çözünürlük: önce 1280'lik kopya, 4096'lık en büyük kopya inince yerine geçer (`KeskinGorsel`). Renkler Eser.css (Gündüz/Gece, sayfanın ışığıyla); haleler tablonun renklerinden.
  - **Numarasız inceleme** (Inceleme.jpg/mp4 öncelikli): üstte kaydet · "Ayrıntılar" · kapat (esere döner); metnin doğal yüksekliği ölçülür, kalan yükseklik (en az 210) odaklanılan görsele. Kadraj `incelemeKadraji`: görsel kutunun genişliğinde, ölçek kutuyu dikeyde doldurur ve ayrıntıyı %92'ye sığdırır (en çok 4), kenarda sınırlanır; prototipin `n===0?2.55`, `n===4?0` ayarları alınmadı. Altta ‹ ince ilerleme çizgisi ›, sonda "Bitir"; görselde ya da metinde yana kaydırma. Görsele dokununca esere döner.
- **Kaldırılanlar:** `TamEkranEser`, `TamEkranAcilisi` (siyah önizleme ve "Ayrıntılı incele"). Galeri odası "Ayrıntılı incele" yerine detay açar. Öbür sekmelerdeki `Goruntuleyici` değişmedi.
- **Testler:** `EserDetayiTests` (yakınlaşma/sürükleme/çimdik sınırları, inceleme kadrajı, kaydırma kararı, sayaç, kalıcı kimlik, portre kararı + kalibrasyon, motif seçimi ve SVG yolları). Yerelde Swift yok (indirme ağı kapalı); derleme ve testler CI'da.
- **Görülmedi:** simülatör ekranı (detay dokunma ister; CI ekran adımı eklenmedi, `GaleriSekmesi` açık Z7c–e PR'larıyla çakışmasın diye). Telefonda deneme listesi Z5d-1…6.
### Z6 · Çalış: 28 dönemin ders girişi (Claude)
**Devir notu:** Claude, 2026-12-13 · dal `claude/Z6-calis-donemler`. Kaynak: Claude-Calis-28 paketi (Claude.txt, Calis.pdf, Calis.jpg, Kaynak/index.html `items`, `pathsByEra`, `shapes`, `wing`, `.seal`, `show()`).
- **Çekirdek:** `Calis/DonemTasarimlari.swift`: 28 dönemin mavisi/altını, kapak odağı, mühür yaprağı ve biçimi, `tamGoster` (3, 24, 27), esere özgü ipucu, kenar süsü (`pathsByEra`, `repeat()` açılmış). `muhur`, `sus` (390×160, aynalı; ilk dönem özgün kanat ve mühür), `eserOzel` (kapak eseri paketteki örnekle aynıysa odak + ipucu, değilse nil), `eslesir` (Türkçe küçük harf, dönem + sanatçı adı), `dugmeYazisi`, `adimIpucu`. Testler `DonemTasarimlariTests`.
- **Ekran (`CalisAnaGorunumu`):** kapak (boyun %36'sı; 16 sn `KapakYuruyusu`, merkezi eserin odağı; hareket kapalıysa durur), "Çalış" + saat "Bugün · N dk" (oturum süresi), imza; kemerli içerik, mühür, süs, üst yazı ("Bugünün dersi · N dk" / "Dönem dersi · 05 / 28"), ‹ başlık ›, künye (açık sanatçı sayısı · ayrıntı/adım/tamam), adımlar (`dersAdimlari`: Gör içeriği yoksa Öğren'le başlar) + Harita (yalnız ders bitince açık), ipucu, tek dolu düğme (adımı açar; süren adımda "… adımına devam", biten adımda "yeniden aç"), Günlük tekrar | Dersler ve turlar. Dönem geçişi yatay kaydırma, oklar ya da VoiceOver ayarı; resim .25→1 / 24 px 520 ms, yazılar 0→1 / 14 px 400 ms.
- **Yaprak (`CalisDonemGirisi.swift`):** Dönemler (arama, iki sütun kemerli katalog, seçilende altın çizgi + ✓, kilitliler soluk ve kilitli) ve Turlar (Döneme göre, Bölüm turu, Konu turu, Karşılaştır; hata varsa Hatalarım). Tur yaprak kapanınca açılır.
- **Kaldırılanlar:** hafıza ritmi (takvim), dönem yolu, derinleşmek istersen; `calis:yuk` ekran görüntüsü. Kilitli dönem: ipucunda kilit yazısı, düğme "Konuları gör" (`#/ilerleme`). Çekirdekteki eski ritim/yay işlevleri kaldı (kullanılmıyor).
- **Kararlar:** Gece temasında başlık mavisi ve altın açılır, düğme koyu mavide kalır. Kapak eseri gerçek veriden (`dersKapakEseri`; kilitli derste akımın en bilinen eseri). Üst yazı büyük harf değil (uygulamanın üst yazıları gibi; OCR "Bugünün dersi").
- **Görülmedi:** dönem geçişleri, kaydırma ve yaprak telefonda denenmeli: Z6-1…Z6-5.
- **Z6a (2026-12-13):** telefonda Raphael kapağı ortadan kırpılıp Meryem'in yüzü üstte kalıyordu. Paketteki örnek eser değilse odak artık `GorselOdaklari` (gorsel_odak.json, yüz bulma, elle işaretlenen), yoksa [50, 30]; yakınlaşmanın merkezi de bu. Yaprak kataloğu da aynı odağı kullanır.
- **Z6b (2026-12-13):** telefonda yüz hâlâ kamera adasının altındaydı. Kapak boyu %36 → %42 (≥890: %44, <745: %36; 290…440 pt); resim durum çubuğunun altından başlar, üst şeritte aynı resmin bulanık koyu kopyası.
### Z7a · Galeri bölüm menüsü (Claude)
**Devir notu:** Claude, 2026-12-13 · dal `claude/Z7a-galeri-menu`. Kaynak: Emre'nin yüklediği `Claude-Galeri.zip` (Claude.txt; 01-Menu: Claude.txt, nav.js `openGallery`, nav.css `#switcher`, BolumSec.jpg, Menu.mp4; 04-Konular/ClaudeAlbum.txt menü açıklaması). Sitede yok. Z7 paketi beş parça: Z7a menü, sonra Zaman, Başyapıtlar, Akımlar (28 sayfa), Konular (albüm). 06-Sanatci Z5a–c'de yapıldı; tekrarlanmadı.
- **Çekirdek** `Galeri/GaleriBolumu.swift` (`GaleriBolumuTests`): `GaleriBolumu` (dört bölüm, ad, menü alt satırı: Başyapıtlar gerçek yakın okuma sayısı, Konular "Aynı konu, farklı sanatçılar"), `GaleriMenuSecimi.karar` (dışarı/× kapatır; seçili satır kapatır, ayrıntıdaysa bölümün başına döner; başka satır geçer), `GaleriBolumHafizasi` (bölüm başına saklı yığın).
- **`GaleriUst`:** "Galeri" + cam arama hapı + dört bölüm sekmesi (`BolumHaplari`, silindi) yerine bölüm adı + ⌄ (menü), Akımlar'da "Dizin" (eski cam çekmeceyi açar), arama, Koleksiyonum; Akımlar ve Zaman'da alt çizgi. Arama yine dokunulan yerden büyüyerek açılır.
- **`GaleriMenusu` (yeni):** tam ekran örtü (sekme çubuğu da bulanır), panel 340 ms (.19,.7,.21,1) 26 pt yukarıdan; kapanış 200 ms. Kapaklar: Akımlar şimdiki salonun kapağı, Başyapıtlar açık sanatçının ilk yakın okuması, Konular ilk konunun kapağı, Zaman seçili yılda yaşayan ilk açık sanatçının küçük görseli.
- **`GaleriSekmesi`:** dört bölümün kökü üst üste yaşar (bir kez açılan bölüm kaydırma yerini korur); `yol` yalnız ayrıntı sayfaları. `#/basyapitlar`, `#/konular/<tür>`, `#/zaman` adresleri ve sayfa içi bağlantılar bölüme geçer (`yoluAc`, `git`). Sekmeye yeniden dokunma artık köke dönmez, menüyü açar. Zaman'ın yılı Galeri'de (`ZamanEkrani` `@Binding yil`).
- **Görülmedi:** menü açılışı ve bulanıklık simülatörde/telefonda; CI'daki `galeri-*` görüntüleri başlığı yeni biçimde gösterir (site karşılaştırması artık birebir değil). Telefonda deneme listesi Z7a-1…4.

### Z7b · Galeri › Zaman: Aynı çağda (Claude)
**Devir notu:** Claude, 2026-12-13 · dal `claude/Z7b-zaman` (Z7a'nın üstünde). Kaynak: Claude-Galeri 05-Zaman (Claude.txt, zm.png, year.png, Zaman.js `timeline`, Zaman.css `.lives`, `.zm-*` üzerine yazılanlar).
- **Çekirdek** `ZamanKadrani.cagEkseni` (yılın ±25'i ve bilinen doğum/ölümler, onluk yuvarlama), `cizgi` (0…1; bilinmeyen uç türetilmez, seçili yılda başlar/biter, `tahmini`), `yillar` ("? – 1416"). Testler `ZamanCagiTests` (zm.png'deki dört sanatçı → 1370…1480). Listeye kimin gireceği (`yasayanlar`) sitedeki kural olarak değişmedi.
- **Ekran:** akım grupları yerine "Aynı çağda" (başlık, açıklama, eksen uçları, satırlar: 40 pt yuvarlak görsel, Bodoni ad, yıllar, 5 pt iz + çizgi + 2 × 11 kırmızı işaret). Çizgiler yıl değişince ilk yedisi 40 ms arayla 450 ms'de soldan açılır. Panel yapışmaz; yıl 76 Bodoni yeşil, oklar 54 pt, cetvel işareti kırmızı. Renkler `ZamanRenkleri` (açık tema Zaman.css; koyu tema aynı tonların açığı). İpucu satırı kalktı (`.zm-ipucu{display:none}`); yıl girişi ve "±10 yıl" yazıları duruyor (Nora-İnceleme 10).
- **Görülmedi:** simülatör/telefon; Z7b-1…3.

### Z7c · Galeri › Başyapıtlar: vitrin ve ızgara (Claude)
**Devir notu:** Claude, 2026-12-13 · dal `claude/Z7c-basyapitlar` (Z7b'nin üstünde). Kaynak: Claude-Galeri 03-Basyapitlar (Claude.txt, master.jpg, detail.jpg, motion.js, opening.js) ve 04-Konular/folioTemplate `draw()` Başyapıtlar dalı.
- **Çekirdek** `BasyapitVitrini`: `duz` (Türkçe küçük, aksansız), `ara` (ad + özgün ad + sanatçı), `sirala` (eserin `sl`'i, kararlı), `baslik` ("Sonuçlar" / dönem / "Tüm Eserler"), `ortalanir` (4n+2, 4n+3), `not` (ilk "bak" ipucu, yoksa özetin ilk cümlesi), `adim` (sarmalı). Testler `BasyapitVitriniTests`.
- **Ekran:** eski dönem hapları, dönem şeritleri ve büyük kart (`BasyapitSahnesi`) kalktı. Öne çıkanlar `BasyapitKurallari.oneCikanlar` (değişmedi); dönem filtresi `donem` bağı (`GaleriSekmesi`'nde, korunur). Başlıkta arama düğmesi yerel arama (`GaleriUst.ara` + `aramaEtiketi`), `ekGorunum` dönem menüsü. Ayrıntı katmanı `matchedGeometryEffect` (610 / 480 ms), "Yakından incele" → `.okuma`. DEBUG kaydırma kimlikleri ("serit", "donem") duruyor.
- **Görülmedi:** simülatör/telefon; Z7c-1…4.

### Z7d · Galeri › Akımlar: akımların kitabı (Claude)
**Devir notu:** Claude, 2026-12-13 · dal `claude/Z7d-akimlar` (Z7c'nin üstünde). Kaynak: Claude-Galeri 02-Akimlar (Claude.txt, Atlas28.js, 28-Akim.pdf, Akis28.mp4, AkimlarGiris.mp4).
- **Çekirdek** `Galeri/AkimKitabi.swift` (`AkimKitabiTests`): prototipin `layouts` + `artDirection` + `notes`'u akımın adına bağlı tablo (sıra değişse de tasarım korunur; tabloda olmayan akım sırasındaki temel düzeni alır, notu yerine kilit/sayı yazısı); öğe sırası (`parcalar`), başlık yüzü ve boyu, geçiş (`gecis`: %6 kayma, maske merkezi 1,14 − 1,28 × ilerleme, kenar %28; `sadeGecis`), kâğıt karışımı, bırakınca hedef (bir seferde bir sayfa), kaydırıcı, dizin araması (ad/yıl, yıl aralığı). Test tablodaki 28 adın verideki akımlar olduğunu da denetler.
- **Ekran:** `AkimKitabiGorunumu.swift` (kitap, sayfa, açılış, kaydırıcı, dizin yaprağı) ve `AkimKitabiStili.swift` (24 özel görünüş: biçimler, çerçeveler, zeminler, yazı yüzleri). `konum` `Animatable` sahnede canlanır; görünür yalnız iki sayfa. Başlık kitabın içinde, kâğıdın karışık rengini alır; koyu temada başlık şeridi temanın zemini, sayfalar basılı kâğıt olarak açık kalır.
- **Kaldırıldı:** `GaleriAna.swift` (Z3w kemer şeridi, ışık kılavuzu, "Bütün akımlar" çekmecesi). `KemerYayi` çekirdekte duruyor (yıllar ve kilit yazısı kullanılıyor). CI: ana Galeri ekranında OCR artık "Sonraki ak…" arar; `ana-dizin` dizin yaprağını açar.
- **Görülmedi:** simülatör/telefon; Z7d-1…5. Özel görünüşler prototipin CSS'inden ölçüyle çevrildi; PDF ile yan yana bakılıp ince ayar gerekebilir.

### Z7e · Galeri › Konular: konuların albümü (Claude)
**Devir notu:** Claude, 2026-12-13 · dal `claude/Z7e-konular` (Z7d'nin üstünde). Kaynak: Claude-Galeri 04-Konular (ClaudeAlbum.txt, folio.js/css, gestures.js, motifs.js, SVG/, AtlasAlbum.jpg, AtlasAlbum.mp4).
- **Çekirdek** `Galeri/KonuAlbumu.swift` (`KonuAlbumuTests`): altı başlığın örnek konusu (prototipteki sıra numaraları yerine konu kimliği: adam-and-eve, madonna-and-child, saint-jerome, birth-of-venus, shakespeare, dance-of-death), soru öznesi, kapak kırpımı, renkler; kapakların yeri (`kapak`), ad ve italik alt ad (`adParcalari`), sıralama (örnek başa), geniş kart ve satırlar, arama (başlık + konu adı, aksansız), sürükleme eşikleri (%24), CSS eğrisi (`bezier`, `asama`) ve süreler. `Galeri/SVGCizim.swift`: paketteki SVG'leri (viewBox, iç içe g dönüşümleri, M L H V C S Q T A Z) okuyan küçük okuyucu; `KonuMotifleri.swift` 18 çizimin (alt kenar, kemer, ayraç) metni. Test bütün çizimlerin okunduğunu ve yol sayılarını denetler.
- **Ekran:** `KonuAlbumuGorunumu.swift` (kapak destesi, iç sayfa, arama) ve `KonuMotifi.swift` (çizimlerin Canvas'ta çizimi: `trimmedPath` ile çizgi çizme, grup kutusu çevresinde dönüş/ölçek/kayma; başlığa özgü hareketler `KonuMurekkebi`; hale lekeleri `Hale`). Hareketler tek bir saatle (`TimelineView`) zamandan hesaplanır; sürüklerken açılışın ilk 770 ms'si parmağa bağlı. Hareketi Azalt'ta doğrudan son görünüm. `#/konular/<tür>` albümü doğrudan o başlıkta açık getirir.
- **Kaldırıldı:** `KonularSayfasi` ve `OneCikanlar` (site tasarımı Konular listesi). Tek konu sayfası (`KonuSayfasi`) aynen duruyor; `turAdi` ona taşındı. CI: `konular-ic` görüntüsü (`#/konular/mitoloji`) eklendi.
- **Koyu tema:** tasarımda yok; Akımlar gibi sayfalar basılı kâğıt olarak açık kalır, başlık şeridi temanın zemini.
- **Görülmedi:** simülatör/telefon; Z7e-1…5. Yerleşim prototipin CSS'inden ölçüyle çevrildi; video ve AtlasAlbum.jpg ile yan yana bakılıp ince ayar gerekebilir.

### Z7f · Galeri düzeltmeleri: Konular kaydırma, Akımlar ölçüsü (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z7f-galeri-duzeltme`. Kaynak: Emre'nin telefondaki (iPhone 13, 390 × 844) iki bulgusu.
- **Konular:** kapakların üstünde başlayan yatay sürükleme artık başlıklar arasında gezer (sola sonraki, sağa önceki, uçlarda sarar); kapaklar parmağı yarı hızla izler, bırakınca genişliğin %18'i ya da hızlı itiş yeterli (`KonuAlbumu.kapakAdimi`, `sonraki`, `kapakKaymasi`, testli). Kapakların dışında sola sürükleme eskisi gibi albümü açar, albümde sağa sürükleme kapağa döner. Dikey hareket (`yonu`) kaydırmaya kalır; dokunmalar 7 pt'den kısa olduğu için düğmelere gider. Kapak alanı sahnenin adlı koordinatında ölçülür (`onGeometryChange`). "Dönemler" kapak şeridi diye okundu; konu sayfasındaki "Aynı hikâye, n kez" şeridi zaten kendi yatay kaydırmasıyla duruyor.
- **Akımlar:** `AkimKitabi.olcu(sayfaYuksekligi:)` (testli): `vh` = sayfa yüksekliği / 80 (prototipte sayfa ekranın %80'i), 676 pt'den kısa sayfada bütün `vh`/`vw` ölçüleri birlikte küçülür (en çok 0,8), dip satırı 34…42 ve içeriğin dibe bıraktığı pay yükseklikten (eski sabit 168, 52, 48, 42 kalktı). `cubukTasmasi`: sayfa alanının altı sekme çubuğunun üstüne taşarsa alan kısalır (çubuğun yeri `SekmeCubugu.Yerlesim` kuralı). Sayfa basılı düzen olduğu için yazı boyu `.large`'da sınırlı (dizin ve VoiceOver etkilenmez).
- **Görülmedi:** telefonda; Z7f-1…2.

### Z9b · Yolculuk dersi: soru ve cevap ekranı (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z9b-ders-sorusu`. Kaynak: aynı paket (`Atlas-Ders-Eser-Claude.zip`, 01-Ders: Ders.js soru/cevap aşamaları, Kemerler.jpg).
- `NoraSanat/Ekranlar/Yolculuk/DersSorusu.swift`: Yolculuk'ta `ters == nil` kartlar bunu kullanır. Çalış'ın `BolumSoruKarti`'na dokunulmadı.
- Şık portreleri `kunye.json` → `kunye[id].portre` (`DersPortreleri.shared`); portre yoksa baş harf. Uzun adlar kemerin altında üç satıra kadar iner, gerekirse biraz küçülür.
- Cevap sırası tasarımdaki gibi: 275 ms mühür, 475 ms sallanma/sönme, 220 ms sonra kazanan portre biyografi kemerine geçer (matchedGeometry). Hareketi Azalt'ta geçişler kapalı.
- Tabloya dokunmak ortak `EserDetayi`'ni açar; yanıt verilmeden `gizli` kipte (ad ve açıklama saklı), sonra tam.
- "Ayrıntılar" (Leitner kutusu, seviye, kaynak) ve karşılaştırma şeridi `BolumSoruKarti`'nın mantığından kopyalandı; ikisi değişirse birlikte güncellenmeli.
- Akım sorusu ("Hangi akım?") aynı ekranda ikinci soru olarak gelir.
- **Görülmedi:** simülatör/telefon; Z9b-1…5.

### Z9a · Yolculuk dersi: sanatçı tanıtımı ve eser detayı (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z9a-ders-tanitimi`. Kaynak: Emre'nin yüklediği `Atlas-Ders-Eser-Claude.zip` (BASLA.txt; 01-Ders: Ders.js, Ders.css, Tanitim.jpg, Tanitim.mp4, Kemerler.jpg; 02-Eser/Galeri-Referansi.txt ortak görüntüleyici için). Sitede yok. Paket iki parça: Z9a tanıtım + eser detayı bağlantısı, Z9b soru ve cevap ekranı. 02-Eser'in detay tasarımı Z5d'de yapılmıştı (`EserDetayi`); tekrarlanmadı, derse bağlandı.
- **Çekirdek** `Yolculuk/DersTasarimi.swift` (`DersTasarimiTests`): üst yazılar ("KUZEY RÖNESANSI", "2. Bölüm · Orta"), küçük görsel seçimi (uçlarda sarar), 45 pt kaydırma, yön, "Sanatçı n / N", düğme yazıları, "Teste geç" kuralı, ad parçaları (ilk sözcük italik, parantezli ek), soru kuralları (Z9b), tablo yükseklikleri (`100dvh − 500`, kısa ekranda `− 458`), süslerin SVG'si (dallar, taç yaprakları, halkalar; `SVGCizim` ile okunur) ve portre kemeri.
- **Ekran** `Yolculuk/DersTanitimi.swift`: bölüm turunun konu tanışması (`tanismaBekliyor`) yeni tasarımla; kart tanışması `BolumTanismasi`'nda kaldı. Tablo kırpılmaz (`.fit`), arkasında dallar 1,48 sn'de çizilir; tablo yukarıdan asılarak gelir (0,87 sn), ad soldan yazılır (0,96 sn), küçük görseller 65 ms arayla döner, künye 0,38–0,6 sn'de süzülür. Küçük görsele dokunma ya da tabloda 45 pt yana kaydırma eseri değiştirir: yeni eser 50 pt'den gelir, eskisi 46 pt'ye gider, seçim çerçevesi aynı anda kayar. "Nasıl tanırım?" (`model.ipucu`) hep görünür; veri yoksa bölüm çıkmaz. "Sıradaki sanatçı" / "Teste başla" (soru yoksa "Haritaya dön"); sayfa sola süzülüp (0,34 sn) sonraki sanatçıya geçer. Önceki sanatçıya dönüş (‹) korundu. "Teste geç": `BolumOyunu.tanitimiAtla` kalan sanatçıları "Sıradaki"deki gibi görülmüş sayar. Ortak parçalar `DersOrtak.swift` (zemin, renkler, yazı yüzleri, süs, çizgi, düğme).
- **Eser detayı:** tabloya tek dokunuş ortak `EserDetayi`'ni seçili eserden açar (siyah önizleme, ikinci örtü ya da "incele" düğmesi yok; liste sanatçının gösterilen eserleri). Kapatınca aynı esere ve sanatçıya dönülür; ilerleme değişmez. `EserDetayi` artık `EserGorselKaynagi` alır (Galeri'de `GaleriResim`, derste turun kataloğu) ve `gizli` kipini bilir: yalnız sorulan eser, yakınlaştırma ve gezinme; sanatçı, başlık, açıklama, inceleme, dinleme, hikâye, konu, kaynak, kaydet ve öbür eserler gizli, erişilebilirlik etiketi "Sorulan eser" (Z9b kullanır).
- **Kararlar:** tasarım açık kâğıt; Gece temasında da sayfa açık kalır (Akımlar, Konular gibi). Hareketi Azalt'ta bütün hareketler kapalı, son görünüm.
- **Görülmedi:** simülatör/telefon; Z9a-1…4.

### Z8 · Hikâyeler yeni tasarımı (Claude)
**Devir notu:** Claude, 2026-12-13 · dal `claude/ecstatic-faraday-ty842o`. Kaynak: Atlas-Hikayeler-Claude paketi (Claude.txt, Kaynak/Hikayeler.css, Kaynak/Hikayeler.js, Motifler/*.svg, 01-Ana-Sayfa.jpg, 02-Raf.jpg, 03-Okuma.jpg).
- **Çekirdek** `Hikayeler/HikayeMotifi.swift` (motif çizimleri: Vermeer inci+deniz kabuğu, Van Gogh yıldızlı girdaplar, Rembrandt gravür paketin SVG'lerinden; öbür sanatçılar dönemine göre kemer, defne, kurdele, dalga, ışık; renkler paketten ya da kapak tablosundan) ve `HikayeTasarimi.swift` (başlığın eğik son sözcüğü, kapak/kitap ölçüleri, Aa 18–24, ilerleme, kitap adı, ilk harf, kâğıt renkleri). Testler `HikayeTasarimiTests` (motifler paketin SVG noktalarıyla karşılaştırılır).
- **Ekran:** `HikayeTasarim.swift` (yazı, kâğıt teması `HikayeKagidi`, motif `Canvas`'ı, mürekkep geçişi, kâğıt zemini, kitap, raf, afiş, satır, sayfa başı). `HikayelerSekmesi` (kapak: 8 sn'de bir kayan, dokununca/Oku'yla açılan; Devam et, Sanatçı hikâyeleri rafı + Tümü, Hikâye dizileri, Dönemler), `DonemRaflari` (kitap rafları, liste sayfası, Kaydedilenler = Sonra oku + Beğendiklerim), `HikayeOkuma` (kâğıt, ay/güneş, Aa, ayraç = Sonra oku, 2 pt ilerleme, ilk harf, ✧ kuralları, eser künyesi + bağ notu; dinleme, kalınan yer, kaynaklar, bağlantılar, tam ekran görüntüleyici aynen). Hareket azaltılınca kapak/mürekkep geçişleri ve otomatik kayma yok.
- **Kaldırıldı:** süzgeç hapları (`HikayeAna.Suzgec`) ve `HikayeKutusu` ızgarası; "Temalar" başlığı tasarımdaki gibi "Hikâye dizileri" oldu. CI: `-hikayeSuzgec` artık Kaydedilenler'i açar; yeni çekimler `ana-gunduz`, `ana-asagi`, `okuma-gunduz`, `kaydedilenler`.
- **Görülmedi:** simülatör/telefon (ekranlar CI'da); ilk harfin satır hizası, kapakta Gündüz'de durum çubuğu rengi, uzun başlıklar küçük iPhone'da.

### Z10a · Kod incelemesi 1: arka plan, hatırlatma, ses (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z10a-arka-plan-ses`. Kaynak: Emre'nin "uygulamadaki bütün kodu incele, sorunlu yerleri düzelt" isteği. Davranış ve tasarım değişmedi; Z9b'nin dosyalarına (`BolumTuruEkrani`, `DersSorusu`) dokunulmadı.
- **Arka plan süresi** `Kabuk/ArkaPlanSuresi.swift`: `beginBackgroundTask` hep bitiş işleyicisiyle. Kapanışta (`KokGorunum`, `.background`) ve çevrimdışı parça hazırlığında (`CevrimdisiIndirici.parcaBaslat`) işleyici yoktu; süre dolarsa iOS uygulamayı sonlandırırdı.
- **Hatırlatma:** `Hatirlatici.planla` kurulumları sıraya koyar (`planGorevi`). Önceden iki kurulum iç içe geçebiliyordu: hatırlatma kapatılırken öbür kurulum (ör. izin penceresinde bekleyen) bildirimleri eski ayarla yeniden kuruyordu. `takvimGeldi` ve yeni `rozetYaz` artık bekletilir; `SayacDeposu.hatirlatmalariYenile` onları bekler, böylece kapanışta arka plan süresi bildirimler ve rozet kurulduktan sonra kapanır (önceden iş `Task`'a atılıp hemen bitiyordu).
- **Ad dinleme** `AdOkuyucu`: oturum `duckOthers` ile açılıp hiç kapanmıyordu; bir adı dinledikten sonra arkadaki müzik kısık kalıyordu. Okuma bitince (oynatıcı ve konuşma temsilcileri) ya da `durdur()`'da kısma kalkar ve oturum kapanır (`notifyOthersOnDeactivation`); hikâye çalıyorsa oturum ona kalır.
- **Uyarılar:** `EserSeckisi` `scrollTransition` kapanışında ana aktördeki `sakin` (Swift 6'da hata), `CevrimdisiIndirici.paketSil`'de kullanılmayan dönüş.
- **İncelemede görüldü, bu parçada değil:** main'de `ekran (bugun)` (yerli "tur" çekimi sitenin kaydırma konumuyla kayıyor, "Bugünkü" görünmüyor) ve `ekran (ben)` (C5: CI'da paket seçilmeden indirme başlıyor, liste boş) uzun süredir kırmızı.
- **Görülmedi:** telefonda; Z10a-1…2.

### Z10b · Kod incelemesi 2: ortak katalog ve oturum (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z10b-ortak-veri`. Kaynak: Emre'nin "bütün kodu incele" isteği. Davranış değişmedi; ekran dosyalarına dokunulmadı.
- **Sorun:** `SiteVerisi()` 16 yerde ayrı ayrı kuruluyor (Galeri, Bugün, Ben, Yolculuk, Hikâyeler, Dinle, Çalış, sayaçlar, tema, Spotlight, her görüntüleyici açılışı). Her örnek kendi `URLSession`'ını açıyordu (hiçbiri kapatılmıyordu) ve `katalog()` çağıran her örnek 13 JSON dosyasını okuyup kataloğu ayrıca kuruyor, bellekte ayrı bir kopyasını tutuyordu.
- **Çözüm:** `SiteVerisi.ortakOturum` (ayarlar aynı: 20 sn, yerel önbelleksiz) ve `SiteVerisi.kataloglar` (`OrtakBellek<SiteKatalogu>`, anahtar klasör + kök): katalog `omur` (6 sa) boyunca bütün örneklerde ortak, aynı anda gelen istekler tek kurulumu bekler, hata saklanmaz. `hepsiniEskit` (Ayarlar › Denetle) artık ortak kataloğu da unutur: bütün ekranlar yeni veriyi alır (önceden yalnız Ben'in örneği). `sonHata` örneğe özgü kaldı (Bugün kendi hatasını gösterir). Widget kendi klasörüyle ayrı anahtar alır. Testler `OrtakBellekTests`.
- **Görülmedi:** telefonda; Z10b-1.

### Z13 · Bugün yeni tasarımı: "Bugün · Ton" (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z13-bugun-ton`. Kaynak: Emre'nin yüklediği `Bugun-Ton-Claude.zip` (Claude-Bugun-Ton.txt, Bugun-Ton.html: `layout()`, `update()`, `load()`, `related()` ve CSS; Bugun-Ton.mp4 Van Gogh'un son ayrıntısından biyografiye geçiş; Bugun-Ton.jpg). Proje kuralı yalnız Galeri'ye dokunmaktı; bu iş Emre'nin açık isteğiyle Bugün'ü değiştirir, öbür sekmelere dokunulmadı. Z11/Z12 öbür iş parçacığında (#134–#136) olabileceği için Z13.
- **Çekirdek** `Bugun/BugunSahnesi.swift` (`BugunTonuTests`): `BugunSahnesi` prototipin kamerası (kapak kadrajı, tablonun tamamı, ayrıntı kadrajları; `durum(y)` resim yeri, `--glow`, resmin sönmesi, `--veil`, başlık/ad/metin belirmesi, imza silmesi, yükselme, kapak, kırpma/maske, iç şerit, not saydamlığı ve kayması). Kâhin `Testler/kahin/bugun_ton.mjs` prototipin fonksiyonlarını aynen çalıştırır (6 sanatçı × 3 ekran, Ornekler/bugun/ton.json). Hareketi Azalt'ta yakınlaşma yok (Emre): bütün notlar tablonun tamamı, adımlar arası ara değer yok. `BugunTonu`: biyografi özeti/devamı (prototipin regex'i), kâğıttaki ad, kapak ad boyu (imzasızda büyük, 20 harften uzunda küçük), not yazı boyları ve sıkışık kuralı, kapak/seçki/not alt payları (sekme çubuğu ve ayar dili hesaba katılır), sekme çubuğunu saklama, tablonun renginden koyu pigment. `BugunYapragi`: sanatçının hikâyesi + `sanatcilar`'ında geçtiği dizi bölümleri. `BugunTablosu.kaynakAdresi` eklendi.
- **Ekran** `Bugun/`: `BugunSekmesi` (sayfa; sahne kaydırılan bölümde yapışık, konumunu aynı yerleşim geçişinde `GeometryReader` ile okur), `BugunSahne` (tablo, kapak, notlar, üst şeritler), `BugunKagidi` (biyografi + zemin, `BuyukHarfliParagraf` ile ilk harf; "Hikâyelerde" `BugunRafi`; karşılaştırma `BugunKarsilastirma`; seçki `BugunSeckisi`), `BugunMenusu` (menü ve sanatçı seçici), `BugunOrtak` (renkler, yazılar, prototipin SVG simgeleri; `YurRenk` buraya taşındı). `BugunHayati.swift` (Resmi gezdin, tur kartı, 2 × 2 kareler) kalktı; tur, sanatçı sayfası, İncele, Hikâyesi, Dinle, Paylaş, eğim ve Ben menüye taşındı. Kapakta dinle = Dinleyerek bak (`DinleEkrani`), tam ekran ve tabloya dokunma = `Goruntuleyici`; seçki/karşılaştırma eserleri `Goruntuleyici(eserler:baslangic:)`. Kaydet = Koleksiyon (`KoleksiyonKurallari`). Sanatçı seçici Ayarlar'daki gibi `gununDegisim` yazar (havuz `GununTablosuCozucu.havuz`).
- **Renkler:** gövde #e2d8c9, vurgular #e1bb82, imza #ecc997 (Emre); pigment tablonun ortalama renginden koyulaştırılır (`BugunTonu.pigment`; prototipte sanatçı başına elle yazılmış ton vardı, uygulamada örnek veri gömülmedi).
- **Kararlar:** prototipin alt menüsü yerine uygulamanın sekme çubuğu; prototipin "Paylaş"ı uygulamanın paylaş kartı. Karşılaştırmada sayfa kaydırması bozulmasın diye yalnız çizginin çevresi sürüklenir, başka yere dokunmak çizgiyi oraya getirir. Küçük kareler ve sondaki soru eklenmedi (Emre).
- **CI:** `ekran (bugun)` siteyle yan yana çekimi bıraktı (tasarım ayrıldı); `-bugunKaydir kapak|ayrinti|hayati|hikayeler|karsilastir|eserler` Van Gogh, Giorgione (imzasız) ve Fra Angelico (imzasız, hikâyesiz) ile. `Testler/bugun-site-cekimi.mjs` kalktı.
- **Görülmedi:** simülatör/telefon; Z13-1…7. Not yükseklikleri ölçülünce kamera yeniden kurulur; ilk karede tahmini yükseklik.
### Z11a · Harita: saklı motiflere dokunma (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z11a-harita-motif`. Kaynak: Emre'nin telefondaki bulgusu ("haritada gizli resimlere tıklama gitmiş") ve yüklediği `Atlas-Motif-Kart.zip` (Claude-Motif-Kart.txt, Atlas-Motif-Kart.js, video).
- **Sorun:** #109'da motif düğmesi saydam bir alan + arkasında (`background`) ölçü için `GeometryReader` olarak yazılmış, dokunma arkadakine konmuştu. Öndeki `contentShape`li saydam alan dokunuşu alıyor ama eylemi yoktu; motifler hiç açılmıyordu.
- **Çözüm:** `MotifDugmesi` (YolculukSekmesi.swift): dokunma alanı motifin kendisi, ekrandaki yeri `onGeometryChange` ile ölçülür; yer `offset` yerine dolguyla verilir (ölçülen kutu motifin gerçek yeri).
- **Tasarım paketi:** Atlas-Motif-Kart.js'teki kart dönüşü (kesit ön yüz 360 ms, %42'de 12°, sonda 90°; tablo arka yüz 430 ms / 360 ms gecikme; pencere 230 ms sonra 340 ms; yazılar 515 ms + 33 ms; sade kipte 140 ms solma; tablo 320 ms'de hazır değilse 190 ms solma; harita sabit; hareket kapalı/azaltılmışsa yok) #109'da `MotifKarti`/`MotifKesiti`/`KartArkaYuzu` olarak zaten vardı; değerler karşılaştırıldı, aynı. Durak etiketi motifi örtmez (`etiketUstte`). Videodaki dokunma göstergesi ve gizli etiket yalnız video için; uygulamaya alınmadı.
- **Görülmedi:** telefonda; Z11a-1.
### Z11c · Yakınlaşma ve iPhone 13 ölçüsü (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z11c-yakinlasma-alt-bosluk`. Kaynak: Emre'nin telefondaki bulguları (iPhone 13): "resimlerde yaklaşma bozuk, çizgiler siyah şerit kalıyor" (Ophelia, tam ekran), "soru kısmında da var" (ders sorusunda eser detayı, yakınlaşınca bulanık), "Galeri sayfaları iPhone 13'e göre değil, Yakından incele ayarların altında kalıyor".
- **Siyah şerit** (`Goruntuleyici`): #109'un giriş hareketi (`GoruntuleyiciGirisi`) kırpımı yakınlaşmadan *sonra* uyguluyordu; kırpım görselin büyümemiş çerçevesine yapıldığından yakın görüntü ilk şeridin içinde kalıyordu. Giriş hareketi artık yakınlaşmadan önce.
- **Bulanıklık:** en büyük kopyası (d/) olmayan eserde en çok 1280 px'lik kopya vardı; 2–3 kat büyütünce bulanık. Çekirdek `GorselAdresleri.yakinKopyalar` (`YakinKopyaTests`, uygulamaya özgü, sitede yok): d/ varsa o; Commons'ta 3840 sonra 1920 px küçük resim (Wikimedia'nın hazır basamakları; görsel küçükse 3840 yoktur, 1920 denenir), NGA'da IIIF 3000 px. `GoruntuleyiciGorselAdresleri.yakin`. Tam ekran görüntüleyici (`GoruntuleyiciGorseli`) ve eser detayı (`KeskinGorsel`, ders sorusu da bunu kullanır) yalnız yakınlaşınca indirir. Eser detayında yakın görüntünün kutuya kırpılması tasarımın kendisi (Eser.js), değişmedi.
- **Alt pay:** kabuk her sekmeye sekme çubuğu kadar pay ekliyor; çubuğa binen dil (dişli, 20 pt) dışarıda kalıyordu. `GaleriSekmesi` bütün Galeri sayfalarına `SayfaSigdirma.dilPayi` (20 pt) ekler (öbür sekmeler değişmedi).
- **Başyapıt ayrıntısı:** tablo yazılardan kalan yere sığar (`SayfaSigdirma.gorselBoyu`: sayfa − yazı bloğu − 84; en az %28, en çok %51 — eskisi hep %51); yazı bloğu `onGeometryChange` ile ölçülür. Uzun notta sayfa yine kayar. Alt boşluk 45 → 24.
- **Konular kapağı:** kemerli kapağın boyu sayfanın kendi yüksekliğinden (`KonuAlbumu.kapakBoyu`: sayfa − 350, kısa ekranda − 300); kaydırma ipucu ekranda kalır. iPhone 13'te kapak ~290 → ~240 pt.
- **Görülmedi:** telefonda; Z11c-1…4. Yazı bloklarının payları (350/300) ölçüyle değil koddan tahmin; telefonda ipucu hâlâ kesiliyorsa artırılmalı.
### Z11b · Yana kaydırma: kaydırınca açılma, öne çıkanlar (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z11b-kaydirma`. Kaynak: Emre'nin telefondaki bulguları: "Çalış'ta sağa sola kaydırma sorunlu", "Konular'da sağa kaydırınca içine giriyor", "Başyapıtlar'da öne çıkanlar hiç sağa sola kaymıyor". Çalış'a Emre'nin isteğiyle (yalnız bu kaydırma için) dokunuldu.
- **Kök:** kaydırılan kartlar `Button`; SwiftUI düğmesi parmak düğmenin içinde kaldıkça sürüklemeden sonra da eylemini çalıştırıyor. Çalış'ta kapağı/başlığı kaydırınca yeni dönemin dersi açılıyordu, oktan başlayan kaydırma iki dönem atlıyordu; Konular'da ortadaki kapağı ya da albümde bir konuyu kaydırınca açılıyordu; Başyapıtlar'da kaydırınca ayrıntı açılıyordu (vitrin "kaymıyor" görünüyordu).
- **Çekirdek** `Hareket/YatayKaydirma.swift` (`YatayKaydirmaTests`): `DokunmaSuzgeci` (kaydırma sürerken ve bıraktıktan 0,35 sn sonrasına dek dokunma geçersiz; sistem sürüklemeyi iptal ederse kilit 1 sn'de kalkar), `YatayKaydirma.yonu` (8 pt), `adim` (44 pt ya da genişliğin %12'si; hızlı itiş), `kayma` (parmağın yarısı, en çok %30).
- **Ekranlar:** `CalisAnaGorunumu` (kapak, başlık, oklar; resim ve yazı parmağı izler, eşik 48 → 44 pt, en az mesafe 24 → 8 pt), `KonuAlbumuGorunumu` (bütün düğmeler `dokun { }` ile), `BasyapitListesi` (vitrin: resim %40, ad %60 oranında izler; oklar korundu).
- **Görülmedi:** telefonda; Z11b-1…3.

### Z14a · Galeri › Başyapıtlar: sergi düzeni (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z14a-basyapit-sergisi`. Kaynak: Emre'nin yüklediği `Basyapitlar-Claude.zip` (01-Claude.txt, Kaynak.html = Basyapitlar-11.html'in okunur sürümü, Eserler.json, Basyapitlar.jpg, Basyapitlar-Secmeler.jpg, üç video). HTML gömülmedi; yazılar ve görseller uygulamanın kataloğundan (`galeri.basyapitlar`, `basyapitlar.json`). İş iki parça: Z14a sergi, Z14b 11 keşif.
- **Çekirdek** (`Basyapit/Sergi/`, `BasyapitSergisiTests`): `SergiVerisi` Eserler.json'un 264 anahtarı (prototip numarası → kalıcı anahtar), kurulu on bir blok (`render()`), 42 bölüm (`chapters`, başlık, motif, ipucu), öne çıkan beş eser. `BasyapitSergisi.sira` (`lead` + düzende olmayanlar verideki sırayla: katalog büyürse yeni eser sonda, kaybolmaz; "q:" önekli anahtar da eşleşir), `sec` (`matches`: kaydedilenler, akım, sanatçı + ad + yıl araması, yıl `parseInt || 3000`, sanatçı adı Türkçe sırayla), `duzen` (kurulu bloklar, bölüm satırları `folio`, kalanlar `while(a.length)` kuralları; süzülmüşse yalnız kalanlar düzeni), `hedefBlok` (`#jump`), `kaydirma` (45 pt), başlık ölçüleri. Eksik eser varsa blok kalanlarla kurulur.
- **Arayüz:** `BasyapitSergiGorunumu` (eski `BasyapitListesi` kalktı; `BasyapitBaglami` buraya taşındı) ve `SergiSatirlari` (satır stilleri, bölüm kâğıtları, motifler, gökyüzü/dal/tarama/yarım ton/altın desen süsleri, palet). Başlıkta "Başyapıtlar ⌄" Galeri bölüm menüsünü açar (öbür Galeri bölümlerindeki gibi). Kaydetme uygulamanın koleksiyonuna yazar (`KoleksiyonKurallari`, Görüntüleyici ile aynı liste); "Yalnızca kaydettiklerim" bunu süzer. Ayrıntı prototipin koyu `#read` sayfası; "Sanatçı · yıl · müze" satırının altına "Yakından incele →" eklendi (yakın okumaya geçiş korunsun ve Z11c'deki gibi ilk ekranda görünsün diye). Durum çubuğunun zemini başlık görünürken koyu, sonra kâğıt.
- **Değişen davranış:** Z7c'nin dönem menüsü, "Henüz kursta yok" etiketi ve hikâye/inceleme rozetleri tasarımda yok, kalktı. Öne çıkanlar artık tasarımın beş eseri (biri bile yoksa eski `oneCikanlar`).
- **Görülmedi:** simülatör/telefon; Z14a-1…5. Süslerin yerleri CSS'ten ölçüyle çevrildi; ekran görüntüleriyle yan yana bakılıp ince ayar gerekebilir. Z11b'nin (#135) öne çıkanlar kaydırması ve Z11c'nin ayrıntı sığdırması eski `BasyapitListesi`'ndeydi; yeni başlıkta tabloya dokunma `onTapGesture` (sürükleme dokunma sayılmaz), kaydırma prototipin 45 pt kuralı; ayrıntı tam sayfa ve kayar, geçiş bağlantısı üstte.

### Z14b · Galeri › Başyapıtlar: on bir keşif (Claude)
**Devir notu:** Claude, 2026-12-14 · dal `claude/Z14b-basyapit-kesifler` (Z14a'nın üstünde). Kaynak: `Basyapitlar-Claude.zip` (Kaynak.html `labs`, `addStudy`, `mount`, `.lens`, `.stage`, `.study`; Kesifler.mp4, Yeni-Kesifler.mp4, Yansimalar.mp4).
- **Çekirdek** `Basyapit/Sergi/SergiKesifleri.swift` (`SergiKesifleriTests`): `SergiKesfi.bul` (kurulu bölümde stile, tematik bölümde esere göre; on birinin hepsi sergide bir kez), düğme yazıları; `KesifYakinlik` (CSS `translate + scale + transform-origin`) ve `KesifOlculeri` (iki ayna, iki gökyüzü, Âdem 5.7×, atasözü noktaları 3.2× ve alt kenar sınırı, büyüteç 0.39 / 3.6× konumları, dalga ve perspektif yolları, ışıltılar); `SihirliKare` (satır/sütun/köşegen, toplam 34); `PikselBoyama.palet` ve `altin` (prototipin piksel kuralları, RGBA üzerinde).
- **Arayüz** `SergiKesifGorunumleri.swift`: görselin üstünde `KesifGorseli` (yakınlaşma `visualEffect` ile görselin kendi kutusunda, çizgiler `trim` ile sırayla, altın ve palet katmanı görselin 700 px kopyasından), satırın altında `KesifPaneli` (düğme; tematik bölümlerde çalışma alanı: kare, sürüklenen çizgi, büyüteç, sekmeli atasözleri, Âdem metni). Sürüklemeler yatay kilitli (`YatayKaydirma.yonu`): dikey hareket sayfayı kaydırır; dokunarak da konum seçilir; VoiceOver'da ayarlanabilir. Görsellere dokunmak keşif açıkken de ayrıntıyı açar. Arama penceresinde "Yeni keşifler" bölümü beş keşfe atlar. Altın keşfi 3.4 s sonra kendiliğinden kapanır (prototipteki gibi).
- **Görülmedi:** simülatör/telefon; Z14b-1…4. Prototip açılan paneli ekrana kaydırıyordu; burada kaydırılmıyor. Ayna parlaklığı CSS `brightness(1.28)` yerine SwiftUI'nin toplamsal `brightness(0.12)`'si.

### Z15 · Atlas toplu metinler: hikâye kitabı ve biyografi eserleri (Claude)
**Devir notu:** Claude, 2026-12-15 · dal `claude/Z15-atlas-toplu-metinler`. Kaynak: Emre'nin yüklediği `Atlas-Toplu-Prompt.txt`, `Atlas-Toplu-Metinler.zip` (01-Hikayeler, 02-Galeri, 03-Biyografiler) ve `Atlas-Basyapit-Redaksiyon.zip`. Proje kuralı yalnız Galeri'ydi; bu iş Emre'nin açık isteğiyle Hikâyeler'e de dokunur (yalnız içerik için gereken kadar).
- **İçerik (sanat-atlasi, dal `claude/atlas-toplu-metinler`, temel af282ec, yayın yok):** paketlerin kendi `uygula.py`'leri önce kontrol, sonra `--yaz` (hiçbirinde çakışma yok). Galeri 943 alan (akım, tanıma, gizli eser, başyapıt özeti ve bölüm başlıkları); biyografiler 153 + eser notları 135 yenilendi, 20 eklendi; redaksiyon basyapitlar 1456 + eser_ayrintilari 1180 alan. Biyografilere `eserler` (paketin eserAnahtarlari) ve kaynak notu (eski Vikipedi etiketi `onceki_kaynak`'a). Yeni `data/hikaye_kitabi.json` (paketin book.json'u); eski `sanatci_hikayeleri.json` ve `diziler.json` yedek olarak aynen duruyor. Ayrıntılı rapor o dalda `reports/atlas-toplu-metinler/RAPOR.md`.
- **Çekirdek** `Hikayeler/HikayeKitabiVerisi.swift` (`HikayeKitabiTests`, gerçek dosyadan üç kayıt): satır → bölüm (başlıklı satır yeni bölüm, başlıksız devam; dönüm noktası "Dönüm noktası · dönem"), eser satırının metninden hemen sonra (`HikayeEseri.sonra`, `kitap`), anahtarlar aynen ("london" gibi). Sanatçı hikâyesinde eski başlık kalır (paketin `name`'i sanatçının adı), alt başlık ve kaynaklar paketten; dizi bölümünde ad da paketten. `SanatciHikayesi.bloklar` başlıksız bölümde ara başlık koymaz; eski veride kural aynı. `Biyografi.eserler` + `eserleriBul` (`BiyografiEserleriTests`).
- **Ekran:** `HikayeDeposu` `hikaye_kitabi.json`'u da indirir; varsa hikâyeler ve dizi bölümleri uzun sürüm, `kisaSurum` seçki; yoksa eski metin. Eser önce katalogdan (QID, bütün katalogda da), yoksa paketin görseli ve künyesi. `HikayeOkuma`: başta "Kısa oku / Uzun okuma" ve "Dönüm noktası ↓"; kitap yazısında baştaki ayrı kapak yok (görseller satırlarında). Kısa okurken okuma yeri yazılmaz; dinlemek uzun sürüme geçer. `BiyografiSayfasi` metnin altında eserleri gösterir, dokununca eser detayı.
- **Ses:** eski kayıtlar metnin sha1'iyle anıldığından yeni metinle eşleşmez, otomatik çalmaz: hikâyelerde 4748 paragraftan 3'ünün kaydı var (sanatçı hikâyesinde sistem sesi, dizi bölümünde Dinle gizli); biyografi ve yeni eser notlarında kayıt yok; eski ayrıntı notlarının 1180 kaydı ve eser notlarının 85 kaydı artık kullanılmıyor.
- **Görülmedi:** simülatör/telefon; Z15-1…4. İçerik canlıya gitmedikçe (sanat-atlasi main) uygulama eski metinleri gösterir.


### Z15b · Dinleme özellikleri gizli (Claude)
**Devir notu:** Claude, 2026-12-15 · dal `claude/Z15b-dinleme-gizli`. Emre: "dinleme özelliği olan her şeyi çıkar, kulaklık sembolü falan; seslendirmeyi yapınca geri koyarız". Z15 metinleriyle eski kayıtlar uyuşmuyor.
- **Ne yapıldı:** `NoraSanat/Kabuk/SesOzelligi.swift` (`acik = false`). Bağlananlar: `HikayeDeposu.dinlenebilir` (hikâye okuma, öne çıkan kapak, sanatçı kartı, dizi satırları), "Devam et"te dinlemede kalınan yazı okumaya açılır, dizi rozetinde kulaklık yerine kitap; Görüntüleyici ve eser detayı "Dinleyerek bak"/"Dinle"; Bugün kapağı ve menüsü; Galeri ve Bugün'de adın okunuşu (hoparlör).
- **Geri getirmek:** `SesOzelligi.acik = true`; başka değişiklik gerekmez. Ses kodu ve CI kancaları (`-ekran dinle`) yerinde.
- **Görülmedi:** simülatör/telefon; Z15b-1.
### Z16 · Bugün kaydırması ve Hikâyeler düzeltmeleri (Claude)
**Devir notu:** Claude, 2026-12-15 · dal `claude/project-thread-leoxwl`. Emre (ekran görüntüleriyle): "ana sayfada detay için her iniş daha yavaş olsun, yanlışlıkla iki sayfa iniyor", "ikinci resim çıkmıyor", "hikâyelerde her hikâyede boş kısım var"; sonra "hikâyelerdeki resimler ortalı değil, öne çıkanlar her gün değişsin, önerilenlerin kapak fotosu kaliteli olsun". Proje kuralı yalnız Galeri'ydi; Bugün ve Hikâyeler Emre'nin açık isteği.
- **Bugün kaydırma:** `BugunSahnesi.duraklar` (kapak, her not, biyografinin başı) ve `yaslanma(baslangic:hedef:)` (`BugunAdimTests`): bir el hareketi en çok bir durak; savurmak da yalnız bir sonrakine; adımın %12'sinden kısa çekiş yerine döner; biyografide serbest, aşağıdan yukarı savrulunca biyografinin başında durur. Ekranda `BugunAdimDavranisi` (ScrollTargetBehavior). Prototipte kaydırma serbestti; bu bilinçli sapma.
- **Karşılaştırma:** soldaki günün eseri artık sahnede zaten yüklü resimle (`UzakGorsel.hazir`); iki görsele de `yedek` (Commons 800) verildi. Atina Okulu'nun 1280 px kopyası (b/…-2f2ce9e5) açılmıyordu, yedeği yoktu; bulut ortamından R2'ye erişilemediği için kopyanın kendisi denetlenemedi.
- **Hikâye başı:** kitabın uzun sürümü doğrudan ara başlıkla başlıyor; başlığın altındaki kural ile ara başlığın kuralı arka arkaya boşluk bırakıyordu. `SanatciHikayesi.basKuraliGerekir` (`HikayeKitabiTests.testBasKurali`).
- **Kapaklar:** `HikayeSatiri.kapakEser`; `HikayeDeposu.kapakOdagi/eserOdagi` (`GorselOdaklari`: gorsel_odak.json, yüz bulma, elle odak) bütün hikâye kapaklarında ve dizi afişlerinde sabit [50, 30] yerine. Öne çıkanlar `HikayeVitrini.gununOneCikanlari` (bitirilmemişler her gün 5 kaydırılarak döner). Tam ekran kapak `GorselAdresleri.kapakKopyasi` (en büyük kopya: d/, Commons 3840, NGA 3000; kitap görselinde b/ → d/), açılmazsa 1280 px.
- **Görülmedi:** simülatör/telefon; Z16-1…4.
### Z17 · Başyapıtlar detayında ışık (Claude)
**Devir notu:** Claude, 2026-12-15 · dal `claude/project-thread-leoxwl` (Z16 ile aynı PR). Kaynak: Emre'nin yüklediği `Atlas-Tek-Prompt.txt` ve `Atlas-Metinler-ve-Animasyon-Claude.zip`.
- **Metinler (sanat-atlasi):** 01 `book.json` mevcut `data/hikaye_kitabi.json` ile birebir aynı (102 kaydın short/full'u, 1302 eser); 02 ve 03 `uygula.py` "0 alan" (Z15'te uygulanmış); 04'te kalan 4 kayıt (eser_ayrintilari Q4693305/3, Q219344/4, Q45585/4, Q151047/4) Z15'te bilerek uygulanmamıştı: deponun denetimini (`scripts/ayrinti/denetle.py`, 2–3 cümle) bozuyorlar (bkz. sanat-atlasi reports/atlas-toplu-metinler/RAPOR.md). Bu yüzden içerikte değişiklik yok (sanat-atlasi#316 kapatıldı).
- **Çekirdek** `Basyapit/EserIsigiKurali.swift` (`EserIsigiTests`, gerçek 264 kayıt): dört özel eser, süreler (açılış 4.9 s, seçim 1.55 s), bölgeler (0–1, sol üst; geçersiz nokta sıfır dikdörtgen), gösterilir mi (kayıt yoksa ya da kayıt başka görsel için işaretlenmişse yok).
- **Ekran:** `Galeri/EserIsigi.swift` paketin SwiftUI taslağı; değişen: her açılışta bir kez (arka plandan dönünce ya da ekran dönünce yeniden başlamaz), uygulamanın Hareketi azalt ayarı da durdurur. `YakinOkuma` kapağında resmin kırpılmamış çerçevesine `.overlay`, aynı kaydırmayla. Kapakta yakınlaştırma ve ayrıntı seçimi yok; seçim hep nil. Tam ekran görüntüleyicide (ayrıntı seçimi orada) bağlanmadı. Web (`Isik.js`) bağlanmadı.
- **Görülmedi:** simülatör/telefon; Z17-1. Dört özel eser farklı ekran boyutlarında görsel olarak incelenmedi.

### Z19 · Görsel denetimi (Claude)
**Devir notu:** Claude, 2026-12-15 · dal `claude/project-thread-k9w9vn`. Emre: "uygulamaya çıkar ve değiştir butonu ekle, ben bütün resimlere tek tek bakacağım… bunları kaydeden bir sistem ayarla", sonra "iyi, çok iyi ve orta seçenekleri de ekle, bunları daha sonra kullanırız". Sitede yok.
- **Çekirdek** `Galeri/GorselDenetimi.swift` (`GorselDenetimiTests`): `GorselDenetimSirasi.liste` her eserin gösterilen görseli (`secilen`, kötü işaretleri dışında), akımlar → sanatçılar → eserler sırasıyla, tekil; kimlik = yerel ad (16 hex). `GorselIsaretleri` (aynı düğme işareti kaldırır, JSON kaydı, sayılar) ve üç dışa aktarma: `degistirCSV` (sanat-atlasi `scripts/gorsel_bul/bul.py` `SUTUNLAR`, grup = degistir), `cikarJSON` (`data/cikarilan_gorseller.json` biçimi, eserler.js `cikarAnahtari`), `tumuCSV` (puanlar dahil). Kâhin: `bul.py liste` (sanat-atlasi PR #318, 447f4ca) aynı örnek dosyalarla, her 20. satır (`Ornekler/gorsel_denetimi/bul_liste.json`): kimlik, `mevcut_url`, `kaynak`, wikidata.
- **Ekran** `Galeri/GorselDenetimEkrani.swift`: Galeri menüsünün altında küçük "Görsel denetimi" satırı (dört bölüm satırı değişmedi). Görsel (1280 px), künye, beş düğme; işaretleyince sıradakine (varsayılan: sıradaki işaretsiz) geçer; yana kaydırma ve ‹ › komşu görsel; iki dokunuş görüntüleyicide yakından bakış; sanatçıya atlama (işaretli/toplam); dışa aktarma sayfası (sayılar + dört dosya paylaşma). Kayıt `Application Support/GorselDenetimi/gorsel_isaretleri.json`, son bakılan görsel UserDefaults `gorselDenetimiSon`.
- **Bilerek yok:** uygulama hiçbir görseli kendisi gizlemez/silmez, R2'ye yazmaz. `cikarilacaklar.json` siteye elle eklenir (sonra yayın); `degistir.csv` ile `python3 scripts/gorsel_bul/bul.py calistir degistir.csv`. Ayarlar'da gizleme anahtarı yok (tek kullanıcı; Galeri dışına dokunulmadı).
- **Görülmedi:** simülatör/telefon; Z19-1…3. Linux'ta Swift yok: çekirdek testleri yalnız CI'da.

- **Z19b** (aynı gün, Emre ekran görüntüleriyle: "berlingeriyi toptan çıkar, sanatçı sayfasında tam ekran bakamıyorum, derecelendirme şeyleri yok"): `EserDetayi`'de rayın altında `GorselDereceSeridi` (aynı kayıt; yanıt gizliyken yok) ve rayda ⤢ ile `Goruntuleyici` (Z5d'de kalkan siyah tam ekran; kapanınca detay o esere geçer). `DenetimGorseli(eser:gorsel:adresler:sanatci:akim:)` sıradakiyle aynı kimlik (`testDetaydakiGorselSiradakiyleAyni`). Berlinghieri: sanat-atlasi `eser_turleri.json` `ana_ugras_disi` (#319), uygulamada kod yok; site yayınlanınca kaybolur. Goruntuleyici klasörüne Emre'nin açık isteğiyle dokunuldu.

- **Z20** (2026-12-17, Emre: "Atlas-Ek-Calismalar paketini mevcut uygulamayla karşılaştır, yalnız eksikleri uygula; haritaya dokunma, dönem sayfalarında AtlasDonemler esas"): klasör klasör karşılaştırıldı. Zaten uygulanmış: 01 Hikâyeler (motif/raf, okuma içi görseller, okuma yeri, kaydet — Z8/Z16), 02 gizli resim kartı (Z11a), 03 sekme geçişi (`YerliSekmeCubugu.hapHareketi`), 04 sanatçı (Z5a–d), 05 ders/eser (Z9a/b), 06 Bugün (Z13), 07 Galeri menü/Konular/Zaman (Z7a/b/e/f), 10 metin (Z15; yalnız karşılaştırma). Eksik olan yalnız **hikâye açılışı**: `HikayeOkuma`'da eski toplu belirme (`rise .45s`) kalktı; `HikayeAcilisi` ile kapak eseri sol kenardan `rotateY(-51°)`, karartma ve .35 saydamlıktan 750 ms'de açılır, baş satırları 410 ms (135 + sıra·75 ms gecikme) 15 pt aşağıdan, metin blokları 490 ms sonra 350 ms'de belirir; eğri `cubic-bezier(.22,.68,.18,1)`. Sistem Hareketi Azalt ya da uygulamanın Hareket ayarı sade/kapalıysa hiç oynamaz. Haritaya, Galeri dönem sayfalarına dokunulmadı (AtlasDonemler paketi bu oturumda yoktu). 08/09 klasörleri pakette yoktu.

### Z21a · Galeri › Akımlar: dönem sayfası (Claude)
**Devir notu:** Claude, 2026-12-17 · dal `claude/modest-dirac-z67yyx`. Kaynak: Emre'nin istemi (Z21) ve iki paketi: `AtlasDonemler.zip` (index.html: çalışan tasarım; Hikayeler, Kesifler, Odaklar, EksikAyrintilar, YeniEserler, Gorseller JSON'ları, Kaynaklar.txt, 11 OFL yazı) ve `Claude-24-08-09.zip` (00-OKU.txt, 01-Donemler/Claude.txt). Paketteki 08 (Başyapıtlar) ve 09 (Çalış) eski kopya: dokunulmadı.
- **Veri** (`Paketler/NoraCekirdek/Sources/NoraCekirdek/Galeri/Donemler/`): `donem_sayfalari.json` uygulamayla gelir (paket kaynağı); `DonemSayfasi.swift` Codable model, düzen kuralları (`DonemDuzeni`) ve süslerin SVG'leri (`DonemCizimleri`: motif, gravür, süs, kapak süsü, rozet; prototipin `motif`, `ground`, `ornament`, `filigree`, `awaken` fonksiyonlarıyla aynı). Dosya adları yerine katalog anahtarları (`q:`/`c:`) ve yerel görsel adı. Üretim: `Testler/donemler/donustur.mjs` (prototipin `D`'si + sanat-atlasi `data/`, 83ad67b; sitenin çıkarma/düzeltme/kopya kuralları uygulanmış), ölçüler `olc.mjs` (Playwright, 390 pt'de dönem dönem hesaplanan CSS: başlık boyu, kemerler, yüzler, çerçeveler, palet), örnek katalog `ornek_katalog.mjs` → `Tests/.../Ornekler/donemler/`. Site ya da paket değişirse üçü yeniden çalıştırılır (kullanım dosyaların başında).
- **Eşleşme** (`DonemSayfalariTests`): 24 dönemin (2, 4…26; Uluslararası Gotik `Birlesme` ile Gotik'te) 169 sanatçısı ve 165 eserinin hepsi katalogda, anahtar ve görsel aynı. Katalog dışında kalan dört görsel pakette var (Kaynaklar.txt'te lisanslı) ama **depoya eklenmedi, R2'ye yazılmadı**: Romantizm 1. eser (Blake, *Ancient of Days*), Akademizm ve Oryantalizm hikâyesi (Gros), Empresyonizm hikâyesi (Degas, *Dans Dersi*) ve Yüksek Rönesans'ın Giampietrino kopyası (`copy8`, Z21c'nin loss8'i). Şimdilik adıyla boş çerçeve. **Emre'ye soru:** bu dört görsel siteye (ya da depoya) eklensin mi?
  - **Cevap (Emre, 2026-12-17):** dördü siteye eklendi (sanat-atlasi #321: kataloğa eser olarak değil, yerel adla; 400'lük kopya depoda, 1280 ve en büyük kopya R2'de; paketteki görselin kendisi, kırpım aynı). Dönüştürücü katalog dışı kayıtlara ve kopyaya `gorsel` yazıyor: Blake `190596ff74f4e8a5`, Gros `b14d4c8c6bc70af6`, Degas `f57d0751a57a863a`, Giampietrino `672a8a7ac278e640`. Uygulamada `Gorsel(k: "yerel", i: ad)` (yalnız uygulamada; `GorselAdresleri.yerelAd` adı doğrudan kullanır) ve `DonemEseri.paketEseri`: sayfada ve Görüntüleyici'de bu görseller, kataloğa eklenmeden. Kılavuz katalog dışı esere de uygulanabilir (`kilavuzUyar` yalnız oran ve `farkliKirpim`'e bakar). Not: Blake'in sitedeki oranı 0,78, paketteki 0,75 (%4); bu eserde kılavuz yok (iki eserde üslup), sorun değil. Aynı yeniden üretimde Dante (Erken Rönesans 1. eser) sitenin #320'deki yeni görseline (`cc5ee0df4b390d18`) bağlandı; veri ve örnek katalog sanat-atlasi 6666ccf'den.
- **Kılavuz kuralı:** çizgi ve noktalar yalnız aynı kırpımdaki ve oranı %3 içinde tutan görsele (`DonemEseri.kilavuzUyar`). Rokoko hikâyesi (Fragonard, *Salıncak*) ve Neoklasisizm 1. eser (West, *Wolfe'un Ölümü*) katalogda başka kırpım: `farkliKirpim`; kılavuz taşıyan eserlerin hepsi aynı kırpımda (`testKilavuzluEserlerAyniKirpimda`).
- **Yönlendirme** (`GaleriSekmesi.hedefSayfa`): `.akim(ad)` D'de varsa `DonemSayfasiGorunumu`, yoksa eski `AkimSalonu` (Antik Yunan ve Roma, Romanesk, Kübizm, Dada, Sürrealizm, Savaş sonrası figürasyon; karar: eski sayfada kalırlar). Akımlar kitabı (`AkimKitabiGorunumu`), liste ve harita değişmedi. `GaleriEylemleri`'ne iki eylem: `yerineGec` ("Sonraki akım": sayfanın yerine, yığın büyümez) ve `akimlar` ("☰ Akımlar": Akımlar bölümünün başına).
- **Sayfa** (`NoraSanat/Ekranlar/Galeri/Donem/`): kapak (dönemin maskesiyle açılış, kapak süsü çizilerek, Gotik/Kuzey/Neoklasik/Art Nouveau kıvılcım, Romantizm/Sembolizm sis, Hollanda/Empresyonizm/Ukiyo-e su, Post-Empresyonizm/Ekspresyonizm esinti; Ukiyo-e dikey kartuş, Art Nouveau çift çizgi, Ekspresyonizm eğik başlık), palet şeridi, künye ve İncele, Sanatçılar (ilk üç kemer, öbürleri iki sütun; portre `kunye` → yoksa sanatçının bu sayfadaki eseri ◇ → katalogdaki ilk eseri → baş harfler; dokununca `eylem.git(.sanatci(id))`, sayfası olmayan sanatçı dokunulmaz), folyo (süs, dönemin hikâyesi: ilk harf TextKit dışlamasıyla iki satır; eserin hikâyesi açılır, "Tam ekranda incele" `eylem.goruntule`; iki eserde üslup; süs; Kaynaklar; süs), Akımları karşılaştır ("Yan yana" penceresi), alt düğmeler, üstte okuma çizgisi, zemin (üç ışık, 1400 pt'lik yıkamalar, kenar ve büyük gravürler; karolar bir kez resme çizilir, sayfa boyunda maske yok). Dönem yazıları `DonemStili.swift`.
- **Yazılar:** paketin sekiz yeni OFL yazısı `NoraSanat/YaziTipleri/` (+ `OFL-*.txt`), `Yazi.kaydet()` kaydeder; EB Garamond, Jost, Bodoni Moda zaten vardı (aynı dosyalar).
- **Bilerek yok:** prototipin sol üstteki dönem seçicisi (yerinde geri), kapaktaki toz ve madalyon (prototipin son CSS'inde `display:none`), zeminin salınımı (`bloom`, `sway`) ve kâğıt dokusu, Erken/Yüksek Rönesans üslup kutusundaki konik ışınlar, puan/tahmin/doğru cevap/renk ayırma. İncele şimdilik eseri Görüntüleyici'de açar; büyüteç ve Yakından bak Z21b'de, öne çıkan eser Z21c'de (yerleri kodda işaretli).
- **Hareket:** Hareketi Azalt ya da uygulamanın Hareket ayarı (`HareketAzaltildi.mi`) maske, süs çizimi, palet, sahne ve belirmeleri son hâlinde gösterir. VoiceOver: başlıklar, sanatçılar (tam ad; portre yerine eser), eserler, açılır bölümlerin durumu.
- **CI:** `ekran.sh` galeri: `akim-eserler`/`akim-pekistir` kalktı (Gotik artık dönem sayfası); yerine `akim-hikaye`, `akim-uslup` ve Yüksek Rönesans, Ukiyo-e, Art Nouveau, Ekspresyonizm kapakları.
- **Görülmedi:** simülatör/telefon; Z21a-1…6. Linux'ta Swift yok: derleme ve testler yalnız CI'da. Ölçüler 390 pt'de alındı; başlık boyu genişlikle ölçeklenir, kemerler ve yüzler ölçüldüğü gibi.

### Z21b · Dönem sayfası: Yakından bak ve İncele stüdyosu (Claude)
**Devir notu:** Claude, 2026-12-17 · dal `claude/Z21b-yakindan-bak` (katalog dışı görseller PR'ının üstünde). Kaynak: AtlasDonemler index.html `sampleHTML`, `placeDetail`, `gallery7(4, true)`, `inspectArt(0)`; ölçüler prototipin 390 × 844'teki hesaplanmış stillerinden.
- **Yakından bak** (`DonemYakindan.swift`): dönemin hikâyesinin son bölümü (beşinci eser, 24 × 2 = 48 nokta). Eser en çok 338 pt yüksek; iki iğne (44 pt), iki yuvarlak pencere (78 pt, noktanın çevresi 2,7 kat; seçili olmayan %84 ve soluk), seçili noktanın notu (340 ms'de belirir), "Ayrıntıyı büyüt". Zeminde dönemin motifi (%8, karolar). Üslup kutusu artık her dönemde 36 pt aşağıda.
- **Ayrıntıyı büyüt**: mevcut Görüntüleyici'nin rehberli incelemesi. `Yakindan.inceleme(e)` (NoraCekirdek) her noktayı ortasında durduğu bir kutuya çevirir (görselin 0,3'ü: Görüntüleyici %78 payla sığdırdığından prototipteki 2,65 kata denk; kenara yakın noktada kutu daralır, işaret noktanın üstünde kalır). `GaleriEylemleri.ayrintida` → `AcilanEserler.kayit`: kayıt sitedeki kayıtların önüne eklenir, inceleme seçili noktada açılır. Esere dokununca bütün hâliyle tam ekran (`gallery7(4)`).
- **İncele stüdyosu** (`DonemIncelemeStudyosu.swift`, tam ekran): kapak resmine ya da "İncele"ye dokununca (prototipte de ikisi `study()`). "Çizgiler" kılavuzu 1,85 saniyede çizer (100 × 100 kutusu esere gerilir), "Mercek" 2,65 kat (`DonemMercegi`, ölçülen değerlerle test), nokta menüsü, alttaki not (`Inceleme.not`: içgörü, kılavuzun açıklaması, noktanın notu, yönergeler). Etkin araca yeniden dokununca kapanır. Görsel bir kez 1920 px yüklenir, mercek de onu büyütür. Küçük ekranda kaydırılır. Renk ayırma alınmadı.
- **Kılavuz denetimi** (`DonemOrtami.kilavuzlu`): seçilen görsel paketteki görselin kendisi ve oranı %3 içinde değilse (kullanıcı görseli "kötü" işaretlediyse) iğne, pencere, çizgi ve mercek noktaları gösterilmez; adlar, notlar ve mercek kalır, "Ayrıntıyı büyüt" eseri bütün açar.
- **Hareketi Azalt / Hareket ayarı**: kılavuz tam, not ve mercek geçişsiz. VoiceOver: iğneler ve pencereler adıyla, seçili olan "seçili"; not değişince okunur; stüdyoda alan ayarlanabilir öğe (yukarı/aşağı kaydırınca mercek gezer).
- **Ekran görüntüsü**: `akim-yakindan` (Gotik, bölüme kayar) ve `akim-incele` (stüdyo açılır).
- **Görülmedi:** simülatör/telefon (Z21b-1…4); derleme ve testler yalnız CI'da.

### Z21c · Dönem sayfası: öne çıkan eser ve Yüksek Rönesans kopyası (Claude)
**Devir notu:** Claude, 2026-12-17 · dal `claude/Z21c-one-cikan-eser` (Z21b'nin üstünde). Kaynak: AtlasDonemler index.html `feature7`, `init9` (`draw`, `perspective`, `move9`), `loss8`; ölçüler prototipin CSS'inden (`.exhibit7`, `.lab9`, `.slide8`).
- **Öne çıkan eser** (`DonemOneCikan.swift`): ikinci süsten sonra, kaynaklardan önce. Başlık, sanatçı, etkileşimin adı ve yönergesi; görsel en çok 304 pt yüksek. Görseli yatay sürüklemek, alttaki sürgü ve üç başlık **tek ilerlemeyi** (0–1) paylaşır; başlığa dokununca ilerleme 770 ms'de oraya gider (`u²(3−2u)`), not başlıkla değişir. Dikey sürükleme sayfayı kaydırır (yalnız ışınlarda görsel her yöne sürüklenir, prototipteki gibi). "Yalın hâli" bütün katmanları geçici gizler; herhangi bir dokunuş incelemeye döndürür. "Tam ekran" eseri Görüntüleyici'de açar.
- **17 kip** (`DonemSayfasi.Lab`, NoraCekirdek `DonemLaboratuvari.swift`, testli): fold (iki kanat iç kenarından menteşeli kapanır), rays (dokuz perspektif çizgisi ve kaçış noktası), axis/beam/trail/fall/scale (üç durak arasında kayan aydınlık elips, axis/fall/trail'de çizgi), ranks/horizon/echo (üç iz sırayla), bands/depth (kayan aydınlık şerit), veil/frame (zemin renginde perde), silhouette (figürün dışı karartılır, sonra açılır), distance (yakından uzağa), contrast. 24 dönem 17 kipin hepsini kullanır.
- **Yüksek Rönesans ışınları**: sürüklerken ilerleme sona gider ve çizgiler parmağa toplanır; bırakınca 640 ms'de kaçış noktasına döner (`1−(1−k)³`).
- **loss8** (`DonemKopyaKarsilastirmasi`): eserin hikâyesinin ilk paragrafından sonra "İki resim, bir ipucu · Kapının ardında". Giampietrino kopyası (yerel görsel `672a8a7ac278e640`) bugünkü duvar resminin üstünde, çizgi sürüklenir ya da dokunulur (açılışta %27); etiketler, açıklama ve "Kopyanın tamamı" (tam ekran) korunur. Kaynak bağlantısı Kaynaklar'da. Görsellerin kutudaki yeri `DonemKopyaKutusu` (testli).
- **Kılavuz denetimi**: katmanlar yüzde koordinatlı olduğundan yalnız `DonemOrtami.kilavuzlu` görsele uygulanır (contrast hariç); değilse görsel yalın, başlıklar ve notlar çalışır. loss8 iki görsel de paketteki kırpım ve oranda değilse gösterilmez.
- **Hareketi Azalt / Hareket ayarı**: başlık geçişi, ışınların dönüşü ve not geçişi anında. VoiceOver: sahne ve sürgü ayarlanabilir öğe (yukarı/aşağı kaydırınca başlıklar arasında geçer, değeri başlığın adı), başlıklar "seçili", "Yalın hâli" seçili durumuyla; loss8 kutusu %5'lik adımlarla.
- **Bilerek yok:** puan, tahmin, doğru cevap, renk ayırma; prototipte `display:none` olan madalyon.
- **Ekran görüntüsü**: `akim-one-cikan` (Gotik, kanatlar) ve `akim-isinlar` (Yüksek Rönesans).
- **Görülmedi:** simülatör/telefon (Z21c-1…4); derleme ve testler yalnız CI'da. Kanatların katlanma yönü ve derinliği (SwiftUI `rotation3DEffect` ile CSS `perspective: 680px` yaklaşık eşdeğer) telefonda bakılmalı.

### Z22 · Atlas-Claude-Dore: Doré kitaplığı, ortak tam ekran, Çalış (Claude)
**Devir notu:** Claude, 2026-12-18 · dal `claude/exciting-johnson-6dqz6v` (PR #151). Kaynak: Emre'nin yüklediği `Atlas-Claude-Dore.zip` (00-OKU, 01 Doré, 02 Çalış, 03 ortak tam ekran; 04 eski referans: dokunulmadı).
- **Z22a/b Doré**: `kitapliklar.json` (`Testler/kitaplik/donustur.mjs`, paketin katalog.json'u + sanat-atlasi #322'nin doğrulanmış eşleşmeleri). Tasarımın 10 kitap · 47 gravüründen 9 kitap · 35 gravür, 14 tablo, 11 konu bağı girdi; Kaybolmuş Cennet'in hiçbir gravürü doğrulanmadığı için kitap gösterilmez. Girmeyenler ve düşük çözünürlüklüler `Testler/kitaplik/EKSIKLER.md`'de. IA görselleri sanat-atlasi #322 birleşince gelir; Newgate eşleşmesi doğrulanmadı.
  - **Veri yenilendi (Claude, 2026-12-19, sanat-atlasi #322 birleşti @8c2c40d):** 10 kitap · 47 gravür, 15 tablo, 13 konu bağı ve Newgate karşılaştırması (BnF taraması f313) girdi. Dönüştürücü kitap içi yeri artık sitenin eşleşmesinden alıyor (Şövalyenin dönüşü I.5); Külkedisi gravürü Emre'nin kararıyla "Cam ayakkabı" başlığıyla. Site kataloğu Doré'nin eserlerini de getiriyor; kitaplık kayıtları onlarla görsel ya da yerel adla eşleşir (çift eser yok). Kaynak adlarına `ia`, `gutenberg` eklendi. Girmeyenler (3 WikiArt tablosu, Glynn Vivian kopyası) `Testler/kitaplik/EKSIKLER.md`'de.
- **Z22c Çalış**: `calis_paketi.json` (`Testler/calis/donustur.mjs`, `hizala.py`). Dönemler db.json sırasıyla uygulamanın ilk 24 dönemi; Atölye üçüncü adımın (`ayirt`) yerinde, adı `CalisPaketi.adimAdi`. İlerleme, günlük tekrar, kilit ve harita kuralları değişmedi (24 dönemin hepsinde site adımları Gör · Öğren · Ayırt et). Paketsiz dört dönem (Kübizm, Dada, Sürrealizm, Savaş sonrası figürasyon) sitenin dersiyle sürer.
  - Gör: routes.json'un eserleri ve ayrıntıları; metinle otomatik odak (dokunma istenmez), genel bakış eserin tamamı, ayrıntıda kamera eserin kırpımında kalır. Koordinatlar sitenin görsellerine çevrildi (203 aynı, 28 kaydırıldı, 7 başka fotoğraf: yürüyüşün noktalarıyla uyum).
  - Öğren (`PaketOgrenAdimi`): iki eser (tam görünümde sığar, ayrıntıda oran korunur), ana anlatım, hep açık ek metin, kaynaklar (162, Safari'de), içindekiler, ⤢ tam ekran. Eski teach/ask/Ayırt et başlıkları taşınmadı. Rosso'nun Volterra *Çarmıhtan İndiriliş*'i katalogda yok: adıyla boş çerçeve (`Testler/calis/EKSIKLER.md`).
  - Atölye (`PaketAtolyeAdimi`): iki deneme, `AtolyeBoyasi` (paint() türleri; renk/ışık 60 kâhin örneğiyle sınandı), kaydırıcı ve resmin üstünde parmak, Sıfırla ve Özgün eser hep erişilebilir, giriş hareketi (Hareketi Azalt'ta yok), altın varakta isteğe bağlı eğim (`0.5 + gamma/60`).
  - Açılış (`CalisAnaGorunumu`): adım adları, ipucunda adımın içeriği, düğme yazıları, künyede ayrıntı sayısı. **Yapılmadı:** designs.json'un açılış görünümü (kahraman alan, hall/folio/wave birimleri); bugünkü açılış korunuyor. Ayrı iş olarak açılabilir.
- **Ekran görüntüsü**: `ders-yan-yana-*` Gotik'te; Gotik paket dönemi olduğundan sağdaki yerli ekran artık paketin Gör/Öğren/Atölye'si, soldaki site eski dersi (birebir karşılaştırma değil). `ayirt-cevap` Atölye'de cevap vermez, ilk hâli gösterir.
- **Görülmedi:** simülatör/telefon (Z22-1…8). Linux'ta Swift yok: derleme ve testler yalnız CI'da. Telefonda bakılmalı: eğim (CoreMotion), titreşim, gerçek parmak hareketleri, Atölye boyamasının Debug derlemedeki hızı, çevrimdışı görsel.
- **Z22d Çalış ana sayfası** (Atlas-Calis-Claude, 00-CLAUDE.md): paketin veri ve HTML dosyaları Z22c'ninkilerle bayt bayt aynı; eksik kalan yalnız `designs.json`'un açılış görünümüydü. Kapak: `clamp(300, 44dvh, 440)`, dönemin tarihi, dönemin yazısıyla adı (boyu `CalisAnaDuzeni.baslikBoyu`), "ressam · N sanatçı" (gerçek açık sanatçı sayısı), iki yuvarlak ok, "Dersler ve turlar" hapı. Gövde: `calis_susler.json` (prototipin `period()` işlevinden `Testler/calis/susler.mjs` ile düzleştirildi; 24 dönem, Playwright'la özgün SVG'yle karşılaştırıldı), üç birim dönemin düzeninde, açıklamalar gerçek veriden (Gör `gorOzeti`, Öğren "N ders", Atölye aracın adı), "Dersin sonunda harita sınavı" satırı (kilitliyse açılış yazısı, ders bitince harita daveti), Günlük tekrar. İlerleme, kilit, tekrar, tema (koyu temada `PaketRenkleri` açık zeminleri çevirir) ve Hareketi Azalt korunur. Paketsiz dört dönem Z6 gövdesiyle (Ayırt et) sürer.


### Z23 · Bugün düzeltmeleri, sanatçı seçkisi ve Nora ortak tam ekran (Claude)
**Devir notu:** Claude, 2026-12-20 · dal `claude/bugun-tam-ekran`. Kaynak: Emre'nin telefondaki bulguları ve `Nora-Tam-Ekran-Claude.zip` (Claude.txt, Eser.html: sekiz örnek).
- **Bugün kaydırma:** `BugunAdimDavranisi` başlangıç olarak sistemin önerdiği varışı (`originalTarget`) kullanıyordu; fark hep 0 olduğundan hızlı savurma en yakın durağa, çoğu zaman geldiği yere dönüyordu ("hızlıca kaydırınca iptal ediyor, ikincide gidiyor"). Artık bırakılan yer (`BugunAnlikKayma`); `BugunSahnesi.yaslanma` değişmedi.
- **Başa dönüş:** sekmeye yeniden dokununca ya da "Başa"da, bir buçuk adımdan uzaktaysa sayfa 0,28 sn'de koyulaşır, örtünün arkasında başa atlanır, kapak 0,55 sn'de belirir ve açılış yazısı yeniden oynar (kamera ayrıntılardan hızla geçmez). Yakındaysa eski kaydırma.
- **Sanatçı bağlantıları:** kapaktaki ad ve biyografideki ad sanatçı sayfasını açar (kapaktaki ad önceden biyografiye kayıyordu). Bugün'den açılan sanatçı sayfası ve "Tümü" sayfasından geri çıkınca Bugün'e dönülür (`KabukDurumu.donusSekmesi`, Galeri yığın derinliği altına inince).
- **Sanatçı sayfası:** seçkideki "Galeride gez" kalktı (galeri odası kodu duruyor, açılmıyor). Eser detayında tabloya tek dokunuş tam ekranı açar; yakınken dokunuş tümüne döner; yerinde yakınlaşma rayın "Yakınlaştır"ı ve çimdikle.
- **Ortak tam ekran (`Goruntuleyici`):** Eser.html'e göre yeniden: koyu zemin, tablonun ışığı ve perde; kaydet · "‹ 01 / 08 ›" · kapat; tablo üst çubukla alt panel arasına sığar (yazı örtmez). Ana kipte sanatçı, ad, "tarih · akım", Doré'de kitap/kanto satırı (`kunyeEkleri`); ayrıntısı olan eserde ⓘ · "N ayrıntıyı keşfet" · ⋯, olmayanda "— Eser hakkında" · ⋯. Bilgi kipi (yukarı kaydır ya da ⓘ): özgün ad, eser notu, Hikâyesi, Dinle (ses açıksa), Konu, müze, kaynak. Ayrıntı kipi: kamera noktayı panelin üstündeki sahneye sığdırır (0,95 sn), metin altta, geri/"Sonraki ayrıntı"/"Esere dön", yana kaydırınca sıradaki ayrıntı. Tek dokunuş sade görünüm, çift dokunuş dokunulan yere 2,5 kat, çimdik sade görünüme geçer; yakınken sürükleme taşır, küçükken yana kaydırma sıradaki eser, aşağı kapatır. "⋯": Yalnızca eseri göster, Dinleyerek bak, Görseli paylaş (prototipteki "indir" yerine), Bu görsel hatalı mı?, geliştiricide/"Sırayla ortala"da Odağı işaretle. Vurgu rengi tablonun baskın renginden (`EserTonu.vurgu`, testli). Eski İş 180 yazı kartı ve görünmez nokta alanları artık kullanılmıyor (`AyrintiGorunumu.swift` duruyor).
- **Görülmedi:** telefon. Linux'ta Swift yok; derleme ve testler CI'da.

### Fikir havuzu (henüz iş değil)
- Bildirimde soru (tekrar hatırlatmasında resim ve şıklar)
- Spotlight'ta sanatçı ve eser araması
- Kilit ekranı ve StandBy widget'ı
- Kısayollar / Siri eylemleri
- Günün tablosu duvar kâğıdı (Kısayollar otomasyonu)
- Müzeye yaklaşınca bildirim
- Paylaş menüsü
- Paylaşılabilir eser kartı
- Görsel Arama (Live Text)
- Arka planda çevrimdışı indirme (C5 ile)
- Etkileşimli widget
- Kamerayla tablo tanıma (büyük)
- Gerçek boyutta AR (büyük)
- Mac'te açma
- Apple Watch (büyük)

