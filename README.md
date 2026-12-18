# Nora Sanat

**Sanat Atlası**'nın iPhone uygulaması. Ana ekranda **Nora Sanat** adıyla durur.

Uygulama, Sanat Atlası'nı (`sanat-atlasi.pages.dev`) Safari'nin çubukları olmadan, tam ekran açan küçük bir Swift çerçevesidir. Sanat Atlası'nın kendisi ayrı depoda (`emrymn/sanat-atlasi`) durur ve orada geliştirilir. Oraya gelen her yenilik **Xcode'a gerek kalmadan** uygulamaya da gelir.

- **İnternetsiz de açılır.** Bir kez internetle açtıktan sonra sitenin önbelleği uygulamanın içinde de çalışır.
- İlerlemen ve ayarların uygulamanın içinde kalıcı olarak saklanır.
- **Doğru/yanlış titreşimi** iPhone'un kendi titreşim motoruyla çalışır: doğruda tek, yanlışta çift titreşim.
- "Silinsin mi?" gibi sorular iOS'un kendi pencereleriyle gelir.
- Wikipedia, müze sayfaları gibi dış linkler Safari'de açılır.
- Kenardan kaydırarak geri gidebilirsin.
- **Ana ekran widget'ı "Günün tablosu":** Bugün ekranındaki tablonun aynısı, her gece yenilenir. Dokununca Nora Sanat açılır.
- **Tekrar hatırlatması:** Tekrarı gelen sanatçı varsa her gün seçtiğin saatte "Bugün 12 sanatçı tekrarını bekliyor" bildirimi.
- **Simge rozeti:** Sitedeki Ayarlar → *Simge rozeti* artık Nora Sanat'ın simgesinde çalışır.

## Mac'te ilk kurulum (bir kere)

Podcast uygulamasında yaptığının aynısı. Apple ID'n Xcode'a zaten ekli.

```bash
cd ~ && git clone https://github.com/emrymn/nora-sanat.git
```

```bash
cd ~/nora-sanat && ./kur.sh
```

```bash
open NoraSanat.xcodeproj
```

iPhone'u bağla, üstten iPhone'unu seç ve **▶**'a bas. İlk açılışta telefon "güvenilmeyen geliştirici" derse: **Ayarlar → Genel → VPN ve Aygıt Yönetimi** → Apple Development … → **Güven**.

> **Ücretsiz Apple ID ile en çok 3 uygulama** yüklenebilir ve her biri 7 günde bir Xcode'dan yeniden yüklenmelidir (▶). Verilerin silinmez.
> Widget, uygulamanın içinde gelir; ayrı bir uygulama sayılmaz. Ama Apple'da ayrı bir kimlik (App ID) açar. Ücretsiz hesapta haftada en çok 10 kimlik açılabilir; Podcast + Nora Sanat + widget bunun içinde rahat kalır.

## Widget'ı ekleme

1. Ana ekranda boş bir yere basılı tut → sol üstte **Düzenle** → **Widget Ekle**.
2. Listede **Nora Sanat**'ı bul. Küçük, orta ya da büyük boyutu seç → **Widget Ekle**.
3. İlk açılışta internet gerekir: tabloyu ve görselini siteden kendisi indirir. Sonra her gece yarısı yenilenir.

Widget, Bugün ekranındaki tabloyla aynı kuralla seçer. Uygulamada "başka bir sanatçı getir" dersen widget yine günün asıl tablosunu gösterir.

## Tekrar hatırlatması

- İlk açılışta, tekrarı gelen bir sanatçın varsa iPhone **bildirim izni** sorar: **İzin Ver**.
- Bildirim her gün **20:00**'de gelir, yalnızca o gün tekrar bekleyen sanatçı varsa. Turu bitirdiysen o günün bildirimi kendiliğinden kalkar.
- Saati değiştirmek ya da kapatmak için: iPhone **Ayarlar → Uygulamalar → Nora Sanat → Tekrar hatırlatması**.
- Bildirime dokununca Nora Sanat **Çalış** sekmesinde açılır.
- Sayılar Sanat Atlası'nın kendi ilerlemenden hesaplanır (sitenin "tekrar bekliyor" sayısıyla aynı). Sitenin koduna dokunulmadı.
- Simgede sayı görmek istersen: Nora Sanat'ta **Ayarlar → Simge rozeti**'ni aç.

## İlerlemeni Safari'deki Atlas'tan taşıma

Safari'den ana ekrana eklediğin **Atlas** ile Nora Sanat verilerini paylaşamaz. Bir kere taşıman gerekiyor:

1. Ana ekrandaki eski **Atlas**'ı aç. **Ayarlar** (sağ üstteki dişli) → **Yedekle**'ye bas. İlerlemen panoya kopyalanır.
2. **Nora Sanat**'ı aç. **Ayarlar → Yedeği geri yükle** kutusuna yapıştır ve onayla.
3. İlerlemenin geldiğini gördükten sonra eski Atlas simgesini silebilirsin.

## Güncelleme

- **Sanat Atlası'ndaki yenilikler:** Hiçbir şey yapman gerekmez. Uygulama açılınca gelir. Sanat Atlası "yeni sürüm hazır" derse **Yenile**'ye bas.
- **Nora Sanat çerçevesindeki değişiklikler** (seyrek):

  ```bash
  cd ~/nora-sanat && git pull
  ```

  Sonra Xcode'da **▶**.

## Telefonda deneme listesi

- [ ] (Z21a-1) Galeri › Akımlar › Gotik: yeni dönem sayfası açılır. Kapak resmi kemer biçiminde açılır, üstüne altın süs çizilir, kıvılcımlar yanıp söner; başlık Gotik yazısıyla. Solda geri, sağda ⤢ (eser tam ekran). Renk şeridi soldan uzar; "Sanatçı · tarih" satırına ve "İncele"ye dokununca eser tam ekranda açılır.
- [ ] (Z21a-2) Sanatçılar: ilk üç sanatçı kemerlerde, öbürleri iki sütun. Birine dokun → sanatçı sayfası. Portresi olmayan sanatçıda eseri görünür, köşesinde ◇. iPhone 13'te ve küçük ekranda adlar taşmıyor, kemerler sığıyor mu?
- [ ] (Z21a-3) Dönemin hikâyesi: ilk paragrafın ilk harfi büyük ve altın, metin yanından akar. "Eserin hikâyesi"ne dokun: resim büyür, hikâye açılır; "Tam ekranda incele" eseri açar, "Hikâyeyi kapat ↑" kapatıp oraya döner. İki eserde üslup: eserlere dokununca tam ekran. "Kaynaklar" açılır, bağlantılar Safari'de.
- [ ] (Z21a-4) En altta "Akımları karşılaştır" → bir akım: "Yan yana" penceresi, alttaki satır o akıma geçer. "Sonraki akım →" sayfayı sıradaki dönemle değiştirir (geri Akımlar'a döner); Ekspresyonizm'de "Başa dön" Gotik'i açar; "☰ Akımlar" Akımlar listesine döner.
- [ ] (Z21a-5) Birkaç dönemi gez (Yüksek Rönesans, Rokoko, Ukiyo-e dikey başlık, Art Nouveau, Ekspresyonizm eğik başlık): yazı, renk, kemer biçimi ve zemin gravürü dönemden döneme değişir. Hareketi Azalt açıkken (ya da Ayarlar'da Hareket kapalı) her şey son hâlinde ve hareketsiz.
- [ ] (Z21a-6) Kübizm ya da Sürrealizm gibi pakette olmayan bir akım eski akım sayfasında açılır. VoiceOver'da kapak, sanatçılar ve bölümler okunur.
- [ ] (Z21-gorsel) Romantizm › İki eserde üslup'ta Blake'in *Günlerin Kadimi*, Akademizm ve Empresyonizm'in "Eserin hikâyesi"nde Gros ve Degas görselleri görünür; dokununca tam ekranda açılır, yakınlaşınca net.
- [ ] (Z21b-1) Bir dönemde (ör. Gotik) dönemin hikâyesinin sonunda "Yakından bak": eserin üzerinde iki iğne, altında iki yuvarlak pencere. İğneye ya da pencereye dokun: seçili olan büyür, öbürü soluklaşır, alttaki not değişir. Pencerede iğnenin çevresi büyütülmüş görünür mü, iğne doğru yerde mi?
- [ ] (Z21b-2) "Ayrıntıyı büyüt": eser tam ekranda açılır, seçili ayrıntıya yaklaşır ve notu kartta görünür; öbür noktaya geçilebilir. Esere dokununca (iğnenin dışına) eser bütün hâliyle tam ekranda.
- [ ] (Z21b-3) Kapak resmine ya da "İncele"ye dokun: koyu stüdyo açılır. "Çizgiler" kılavuzu eserin üzerine çizer; "Mercek" büyüteci açar, alttaki iki ada dokununca mercek oraya gider, resmin üzerinde parmakla gezdirilir. Etkin araca yeniden dokununca kapanır; × kapatır. Renk ayırma yok.
- [ ] (Z21b-4) Hareketi Azalt açıkken kılavuz hemen tam, mercek ve notlar animasyonsuz. iPhone SE gibi küçük ekranda stüdyo kaydırılabiliyor, düğmeler kesilmiyor mu? VoiceOver iğneleri ve araçları adıyla okuyor mu?
- [ ] (Z22-1) Bir Doré sayfasında (Galeri › sanatçı) Kitaplar | Tablolar ve çizimler: kitap aç, oklar ve kaydırma gravürler arasında geçer, şerit ve konu bağları çalışır. Eserleri bul: arama, koleksiyon, Van Gogh karşılaştırması (Newgate).
- [ ] (Z22-2) Tam ekran: uzun adlı bir tabloda görsel üst çubukla künye kartı arasına sığar, yazı tabloyu örtmez; gravürde "kitap · kanto · j/n" satırı (kantosu olmayanda kanto yazmaz).
- [ ] (Z22-3) Çalış › Gotik › Gör: metin değişince görüntü kendiliğinden ayrıntıya gider; ilk ve son eserde geri/ileri doğru. Yüksek Rönesans gibi inceleme noktalı bir eserde de aynı mı?
- [ ] (Z22-4) Öğren: iki eser yan yana, "ayrıntı/tamamı" geçişinde tamamı sığar, ayrıntıda oran bozulmaz. Ek metin hep görünür, kaynak Safari'de açılır, "k / n" içindekileri açar, ⤢ tam ekran. Maniyerizm'de Rosso'nun eseri adıyla boş çerçeve.
- [ ] (Z22-5) Atölye: kaydırıcı ve resmin üstünde parmak aynı değeri değiştirir, Sıfırla ve Özgün eser hep görünür (küçük ekranda kaydırarak). Gotik altın varakta telefonu eğ: ışık kayar; eğim yoksa kaydırıcı yeter.
- [ ] (Z22-6) Hareketi Azalt açıkken Öğren geçişi ve Atölye giriş hareketi yok. Açık ve koyu temada üç adımın yazısı okunuyor mu?
- [ ] (Z22-7) Bir adımı yarıda bırak, uygulamayı kapat-aç: kaldığın yerden sürer; üç adım bitince dönem tamamlanır, günlük tekrar ve kilitler eskisi gibi.
- [ ] (Z22-8) Uçak kipinde (önbellekte olmayan) bir derste görseller boş çerçeveye düşer, ekran çökmez. Kübizm gibi paketsiz bir dönem hâlâ sitenin Gör · Öğren · Ayırt et'i.
- [ ] (Z21c-1) Bir dönemde kaynaklardan önceki "Öne çıkan eser": görseli yatay sürükle, alttaki sürgüyü kaydır ya da üç başlıktan birine dokun; üçü aynı ilerlemeyi oynatır, not başlıkla değişir. Dikey sürükleme sayfayı kaydırıyor mu? "Yalın hâli" katmanları gizler, "İncelemeye dön" geri getirir; "Tam ekran" eseri açar.
- [ ] (Z21c-2) Kipleri gez: Gotik (altın kanatlar açılıp kapanır), Maniyerizm (aydınlık elips ve iz), İspanyol Barok (mızraklar sırayla çizilir), Romantizm (kat kat şerit), Empresyonizm (perde sağdan çekilir), Art Nouveau (elbisenin sınırı), Post-Empresyonizm (yakından uzağa), Ekspresyonizm (karşıtlık). Çizgiler ve gölgeler resimdeki doğru yerde mi?
- [ ] (Z21c-3) Yüksek Rönesans: ışınları parmakla sürükle; çizgiler parmağa toplanır, bırakınca kaçış noktasına döner. "Eserin hikâyesi"ni aç: ilk paragraftan sonra "Kapının ardında", çizgiyi sağa sürükleyince Giampietrino kopyasında İsa'nın ayakları görünür; "Kopyanın tamamı" kopyayı tam ekranda açar.
- [ ] (Z21c-4) Hareketi Azalt açıkken başlık geçişi ve ışınların dönüşü anında. VoiceOver'da sahne ve sürgü yukarı/aşağı kaydırmayla başlıklar arasında geçiyor, başlığın adını okuyor mu?
- [ ] (Z20) Hikâyeler'de kapaklı bir yazı aç: kapak eseri soldan kitap kapağı gibi açılır, üstteki satırlar sırayla yükselir, metin ardından belirir. Ayarlar'da Hareket sade/kapalıyken (ya da iPhone'da Hareketi Azalt açıkken) yazı doğrudan, hareketsiz açılır.
- [ ] (S1) Çalış › Pekiştir'de bir tur başlat: soru ekranı Yolculuk'taki gibi (geniş eser, altta yelpaze kartlar, "Bilmiyorum"); cevapla, yaprak ve "Sonraki" eskisi gibi çalışır. Ters soru ("Bu sanatçının hangisi?") eski düzende kalır.
- [ ] (S2) iPhone'da yazı boyunu büyüt (Ayarlar › Ekran › Metin Boyutu, ortanın iki adım üstü): soru şıkları iki sütunlu ızgaraya geçer, "Piero della Francesca" gibi adlar kısalmaz; cevaptan sonra adlar üç satıra kadar iner.
- [ ] (S3) Yolculuk'ta bir grubun tanışmasını bitir: 8/8 ekranında düğmeler yerinde, altında "Gruptan bir eser" kartı (yanlış yaptıysan en çok karıştırdığın sanatçının eseri), bakış cümlesi ve "Büyüt"; × ile kapanır, puan değişmez.
- [ ] (G3-1) Galeri › Zaman: yıla dokun, sayı klavyesiyle 1656 yaz → cetvel oraya gider. 3000 yazınca "Bu yıl cetvelde yok" ve aralık (1250–2000) çıkar. Okların altında "−10 yıl / +10 yıl" yazar.
- [ ] (G3-2) Bir sanatçı sayfasından Karşılaştır: iki ad, hemen altında iki eser yan yana, sonra iki kısa "Nasıl tanırım?" cümlesi; "Tam metni oku" ikisini birden açar. Büyük yazıda iki sanatçı alt alta.
- [ ] (G3-3) Boş ilerlemeyle (yeni kurulum) Çalış: "Kursta nerede kaldın?" menüsünden konu seç → onayda kaç konu ve kaç sanatçı yazar; "Evet" deyince Çalış dolar. "Önce eserlere göz at" ilerlemeye dokunmaz.
- [ ] (G3-4) Ben › Ayarlar › Çevrimdışı: "Dönem seç"ten bir akım seç → ek alan ve cihazdaki boş yer görünür, "… görsellerini indir". İkinci bir dönem ya da Koleksiyonum ekle; uçak modunda o eserler açılır. Bir paketi sil: öbür paketin eserleri hâlâ çevrimdışı açılır. "Yalnız Wi-Fi" açıkken mobil veride inmez. (Eskiden tüm arşivi indirdiysen "Tüm arşiv" paketi olarak görünür.)
- [ ] (Animasyon 1) Yolculuk'ta bir durağa dokun: eser ince yaldız çerçevede hafif eğik belirir, yukarı yerleşirken pencere açılır; ad, yıldızlar, başla düğmesi ve satırlar sırayla gelir. Durağın altındaki etiket söner. Pencereyi aşağı çekerek ve ✕ ile kapat: eskisi gibi. İnternetsizken kapak yoksa pencere yalnız solarak açılır.
- [ ] (Animasyon 2) Haritada yakındaki bir durağa dokun: yolcu yürürken hafifçe salınır, harita büyümez, iz kalmaz. Haritada güneşli yerlerde, suda ve Orta Çağ göğündeki yıldızlarda yavaş ışık (gece güneş ışığı yok). Sağ üstteki dönem adına dokun, başka dönem seç: harita kayar, ortada dönemin adı kısa süre görünür.
- [ ] (Animasyon 3) Bugün: yakınlaşma bitince sanatçının adı aşağıdan açılır, imza soldan sağa yazılır gibi gelir (imzası olmayan sanatçıda eser satırı solarak gelir).
- [ ] (Animasyon 4) Galeri: bir akıma gir, resim kemer biçiminde açılıp ekrana yayılır. Sanatçı sayfasında ad soldan açılır, hikâye kartı ve eserler sırayla yükselir. "Tümünü göster"de ekrandaki eserler yukarıdan sırayla açılır; aşağı kaydırınca yeniden oynamaz. Bir esere dokun: tablo küçük resmin yerinden büyür, künye biraz sonra yükselir.
- [ ] (Animasyon 5) Çalış › bir ders › Gör: ilk eser ortadan yanlara açılır, yazı biraz sonra gelir; "Ayrıntılara bak" eskisi gibi yaklaşır.
- [ ] (Animasyon 6) Alt sekmelerde başka sekmeye dokun: yaldızlı hap yeni yere kayarken hafifçe uzayıp oturur, seçilen simge kendine özgü küçük hareketi yapar (Yolculuk'un yolu çizilir). Peş peşe hızlı dokun: hap olduğu yerden devam eder, iki seçim işareti görünmez. Hareket "Sade"de hap yalnız parlar.
- [ ] (Animasyon 7) Yolculuk'ta saklı motife dokun: harita yerinde kalır, motifin parçası yaldız çizgili bir kart olup pencereye doğru kayarak döner, arka yüzünde tablo yerine oturur; yazılar ardından gelir. Pencereyi aşağı çekerek ve ✕ ile kapat, tabloya dokunup tam ekran aç: eskisi gibi. "Buradasın" etiketi bir motifin üstüne düşüyorsa durağın üstünde durur.
- [ ] (Animasyon 8) Bir hikâyeyi aç: kapak resmi kitap kapağı gibi soldan açılır, etiket-başlık-yazar sırayla gelir.
- [ ] (Z5a-1) Galeri'de bir sanatçıya gir (ör. Van Gogh): portre bütün ekranı kaplar ve yavaşça aydınlanır; ad, yıllar, imza ve "Hayatı ve eserleri" sırayla gelir. Adın yanındaki altın hoparlöre dokun: ad okunur, okunurken IPA görünür.
- [ ] (Z5a-2) "Hayatı ve eserleri"ne dokun: sayfa biyografiye kayar; kayarken parmağınla dur, animasyon durur. Biyografi özetinin baş harfi altın ve iki satır boyunda. "Biyografiyi oku" tam metni ve kaynağı açar.
- [ ] (Z5a-3) Biyografinin altında hikâye kartı: kitap kapağı, başlık, Oku/Dinle süreleri. Kapağa ya da Oku'ya dokun → hikâye kitap gibi açılır; Galeri'ye dönünce sayfa aynı yerde. Dinle oynatıcıyı açar. Hikâyesi olmayan sanatçıda kart yok, sesi olmayanda Dinle yok.
- [ ] (Z5a-4) Sağ üstteki güneş/ay: sayfa 1,25 sn'de Gündüz/Gece ışığına geçer; başka sekmeye geçince uygulamanın teması değişmemiştir. Hareket "Kapalı"yken geçiş anında. Büyük yazıda ad ve biyografi taşmaz; VoiceOver hoparlörü "adın okunuşunu dinle" diye okur.
- [ ] (Z5b-1) Sanatçı sayfasında hikâyenin altındaki "Eserler": tablo yaldızlı çerçevede, kırpılmamış; altında "01 / 05", ad ve "tarih · müze". Yana kaydır: askı hafifçe döner, alttaki küçük resimlerden seçili olan altın kenarlı olur, arkadaki renkli ışık esere göre değişir. Küçük resme dokununca o esere kayar.
- [ ] (Z5b-2) Çerçeveye dokun → eser tam ekran açılır; "Galeride gez" → görüntüleyici seçili eserden başlar.
- [ ] (Z5b-3) "Tümü (n)": üstte geri · SANATÇI ADI · büyüteç; her beşinci eser büyük ve çerçeveli, aradakiler ikişer. Büyütece dokun, "gece" ya da bir yıl yaz → liste süzülür, sayı değişir. "Yıla göre sırala" ↔ "Önerilen sıraya dön". Hareket "Kapalı"yken kartlar beklemeden görünür.
- [ ] (Z5c-1) Seçkide çerçeveye dokun: çerçeve galeri odasında yerine uçar; üstte "GALERİ · 01 / 05". ‹ › ile, küçük resimlerle ya da tabloyu yana kaydırarak eser değiştir: eski çerçeve döner gibi çıkar, yenisi girer; ad ve yıl sonra belirir. Sol üst geri → sanatçı sayfası aynı yerde.
- [ ] (Z5c-2) Odada ay/güneş: duvar 1,25 sn'de kâğıt rengine döner, tablonun renklerinden haleler belirir (tablonun kendisi değişmez). Geri dönünce sayfa da aynı ışıkta.
- [ ] (Z5c-3, yerini Z5d-3 aldı) Odada ya da Tümü'nde esere dokun: tablo koyu zeminde büyür; ✕ ile aynı yere küçülerek döner. "Ayrıntılı incele" eski yakınlaştırmalı görüntüleyiciyi açar. Hareket "Kapalı"yken hepsi anında.
- [ ] (Z5d-1) Portresi bulanık ya da kötü kırpılmış bir sanatçı aç (ör. Ambrogio Lorenzetti, Masaccio, Cézanne, Picasso): üstte sanatçının kendi eseri, altında kâğıt kemeri; ortada portre (Lorenzetti'de kare kart olmadan gravürün kendi süsleri, öbürlerinde oval madalyon), iki yanda döneme göre ince çizgiler. Net portreli sanatçı (ör. Van Gogh, Rembrandt) eskisi gibi tam ekran. Açılırken iki tasarım arasında zıplama yok.
- [ ] (Z5d-2) Küçük kapakta: üstteki esere dokun → eser detayı. Hoparlör adı okur, IPA ses boyunca görünür; "Hayatı ve eserleri" biyografiye kayar. Ay/güneş ile kapak da ışığa uyar (Gece'de gravür açık renkli çizgiler).
- [ ] (Z5d-3) Seçkide çerçeveye, galeri odasında çerçeveye ya da Tümü'nde bir esere tek dokun: siyah ara ekran olmadan eser detayı açılır, tablo çerçeveden yerine gelir; sayaç "01 / n" bütün eserlerin içinde. ✕ ile tek seferde aynı yere dönülür (ilk ve ikinci eserle, çerçeveden ve küçük görselden dene).
- [ ] (Z5d-4) Detayda tabloya dokun → o noktaya yakınlaşır; sürükleyerek gez; yeniden dokun → sıfırlanır; iki parmakla yakınlaştır. Normal ölçekte tabloyu yana kaydır ya da ‹ › → eser değişir, yakınlaşma sıfırlanır. Uzun başlıkta yazı küçülür; kısa ekranda (SE) her şey kaydırılarak okunur.
- [ ] (Z5d-5) "n ayrıntı": üstte yalnız kaydet, "Ayrıntılar", ✕; görsel ayrıntıya odaklanır, metin altta; ‹ › ya da yana kaydırma ile ilerle, ince çizgi dolar, sonda "Bitir" → eser detayı. ✕ ya da görsele dokunmak da esere döndürür.
- [ ] (Z5d-6) "Dinle" sesli rehberi açar; "Resmin hikâyesi", "Konunun hikâyesi", "Müze · Kaynak ↗", kaydet (koleksiyon) ve "Bu görsel hatalı mı?" çalışır. VoiceOver'da tablo "Yakınlaştır / Önceki eser / Sonraki eser" eylemleriyle; Hareket "Kapalı"yken geçişler anında.
- [ ] (Z6-1) Çalış: kapakta bugünün dersinin eseri yavaşça yakınlaşıp uzaklaşır (16 sn); üstte "Çalış" ve saat simgeli "Bugün · N dk". Hareket "Kapalı"yken resim durur.
- [ ] (Z6-2) Kapağı ya da başlığı yana kaydır veya başlığın yanındaki ‹ › oklara dokun: dönem değişir; resim, renkler, mühür, kenar süsü ve imza dönemine göre gelir (28 dönem, sonda başa döner). Kilitli dönemde ipucu "Konu N'de açılır", düğme "Konuları gör".
- [ ] (Z6-3) Adımlara (Gör, Öğren, Ayırt et, Harita) dokun: ipucu ve düğme değişir; düğme o adımı açar. Biten adımda yeşil ✓; Harita ders bitmeden soluk ve kapalı. Gör'ü olmayan derste ilk adım Öğren.
- [ ] (Z6-4) "Günlük tekrar" ile "Dersler ve turlar" yan yana; Günlük tekrar karışık turu açar, kart sayısı ve süre doğru.
- [ ] (Z6-5) "Dersler ve turlar": Dönemler'de ara (ör. "monet", "barok"), bir döneme dokun → yaprak kapanır, o dönem gelir. Turlar'da dört tur (Döneme göre, Bölüm, Konu, Karşılaştır) mevcut ekranları açar.
- [ ] (Z7a-1) Galeri'de sol üstteki bölüm adına (ör. "Akımlar ⌄") dokun: üstten "Galeri" menüsü iner, arka (sekme çubuğu dahil) bulanıklaşır. Dört satır: Akımlar, Başyapıtlar ("N eser"), Konular ("Aynı konu, farklı sanatçılar"), Zaman; kapaklar gerçek eserler, seçili satır renkli ve ✓.
- [ ] (Z7a-2) Galeri seçiliyken alttaki Galeri sekmesine yeniden dokun: aynı menü açılır. Dışarıya, ×'e ya da seçili satıra dokununca kapanır; bir sanatçı sayfasındayken seçili satır bölümün başına döner.
- [ ] (Z7a-3) Son konum: Akımlar'da bir sanatçıya gir, menüden Zaman'a geç, yılı değiştir, Başyapıtlar'da biraz kaydır; Akımlar'a dönünce sanatçı sayfası, Zaman'a dönünce aynı yıl, Başyapıtlar'a dönünce aynı kaydırma yeri.
- [ ] (Z7a-4) Akımlar başlığındaki "Dizin" akım dizinini açar; arama ve yer imi (Koleksiyonum) her bölümde başlıkta. VoiceOver'da başlık "Akımlar, Galeri bölümlerini açar" der.
- [ ] (Z7b-1) Galeri › Zaman: sayfa açık yeşil (koyu temada koyu), büyük yeşil yıl, yanlarda yuvarlak ‹ › (±10 yıl), "N sanatçı hayatta", cetvelin işareti kırmızı. Panel artık sayfayla birlikte kayar.
- [ ] (Z7b-2) "Aynı çağda": her sanatçının yaşam çizgisi aynı ölçekte (üstte iki uçta yıllar), kırmızı işaret seçili yılda; yılı değiştirince çizgiler soldan açılır. Doğumu bilinmeyen (ör. Limbourg kardeşler) "? – 1416" ve çizgisi seçili yıldan solarak başlar.
- [ ] (Z7b-3) Satıra dokununca sanatçı sayfası; kilitli sanatçıda kilit ve "Konu N'de açılır", dokunulmaz. VoiceOver satırı ad, yıllar ve yaşla okur.
- [ ] (Z7c-1) Galeri › Başyapıtlar: üstte "Öne çıkanlar" (tam genişlik resim, kenarları yumuşak), italik ad, "Sanatçı · yıl", altta ‹ ›; sola/sağa kaydırınca da değişir. İlk girişte resim ortadan açılır, yazılar sırayla gelir; geri dönünce yeniden oynamaz.
- [ ] (Z7c-2) "Tüm Eserler · n eser": iki sütun, görseller kırpılmadan; dörtlü öbekte 2. ve 3. eser satırında ortada. Kursta olmayanda "Henüz kursta yok", hikâye/inceleme rozetleri duruyor.
- [ ] (Z7c-3) Başlıkta 🔍 yerel aramayı açar (eser, özgün ad, sanatçı; Türkçe harf duyarsız) → "Sonuçlar"; ayar düğmesi dönem seçer (sayılarıyla), seçili dönemde düğme vurgulu.
- [ ] (Z7c-4) Esere dokununca görsel ayrıntıya büyür (yazılar arkadan gelir): akım, italik ad, sanatçı · yıl, ✦, kısa not; "Yakından incele →" yakın okumayı açar, "← Başyapıtlar" geri büyüterek döner.
- [ ] (Z7d-1) Galeri › Akımlar artık bir kitap: her akım bir sayfa (28), her sayfanın kendi düzeni ve kâğıt rengi (28-Akim.pdf). Romantizm'de tablo başlıkla açıklama arasında bütünüyle, ortada.
- [ ] (Z7d-2) Yukarı/aşağı kaydırınca iki sayfa üst üste durur, az kayar; yeni sayfa alttan yükselen yumuşak kenarla açılır. Hızlı fiske bir sayfa geçer; geri kaydırınca tersine. Hareketi Azalt açıkken düz sayfalama.
- [ ] (Z7d-3) İlk girişte (yalnız bir kez): Gotik'in tarih çizgisi aşağıdan yukarı uzar, resim soldan açılır ve renklenir, başlık, açıklama ve dip sırayla gelir (~1,4 sn). Dokununca ya da kaydırınca hemen biter, dokunuş geçerli olur.
- [ ] (Z7d-4) Sayfaya dokununca akımın salonu açılır; kilitli akımda "Kilitli" yazar, dokunulmaz. Dipteki "Sonraki akım ↓" bir sonrakine geçer, son sayfada "Başa dön ↑".
- [ ] (Z7d-5) Sağ kenardaki ince çizgide sürükleyince balonda akımın adı, yılları ve sırası; bırakınca oraya gider. Başlıktaki "Dizin": arama (ad ya da yıl, ör. "1650"), küçük kapaklı liste, bulunulan akım kırmızı italik.
- [ ] (Z7e-1) Galeri › Konular: üstte "Aynı konuyu farklı sanatçıların gözünden keşfet.", ortada kemerli büyük kapak, iki yanda küçük komşuları; altında başlık (italik), "X'i nasıl resmettiler?", "N eseri incele →", ayraç, altı başlık yazısı ve "N konuyu görmek için sola kaydır".
- [ ] (Z7e-2) Yan kapağa ya da bir başlık yazısına dokununca o başlık ortaya kayar; arka plan rengi ve çizimler (yapraklar, yıldızlar, aslan, deniz kabuğu ve güller, perdeler, kum saati) değişir ve yeniden çizilir. "N eseri incele" örnek konunun sayfasını açar.
- [ ] (Z7e-3) Ortadaki kapağa, başlığa ya da alttaki oka dokununca, ya da sola sürükleyince başlığın albümü açılır: hale yayılır, başlık belirir, ayraç çizilir, ilk kart ortadan iki yana açılır, ötekiler sırayla gelir. Yavaş sürüklerken açılış parmağı izler; %24'ten az sürüklenirse kapağa döner.
- [ ] (Z7e-4) Albümde ilk kart örnek konu (tam genişlikte), sonrakiler iki sütunda, son satırda tek kalan genişler; alternatif ad italik alt satırda. Karta dokununca konu sayfası açılır. "‹ Tüm başlıklar" ya da sağa sürükleme kapağa döndürür.
- [ ] (Z7e-5) Büyüteç Konular'da "Konu ara" alanını açar; yazınca bütün konular (371) başlık başlık süzülür. Hareketi Azalt açıkken hareketsiz, doğrudan son görünüm.
- [ ] (Z7f-1) Galeri › Konular: kemerli kapakların üstünde parmağı sola kaydır: sonraki başlık ortaya gelir, sağa kaydırınca önceki (Diğer'den sonra Eski Ahit). Kapakların altında sola sürükleme albümü yine açar; sayfa yukarı-aşağı kayar, kapağa ve yazılara dokunmak eskisi gibi.
- [ ] (Z7f-2) Galeri › Akımlar (iPhone 13 ve küçük ekran): sayfa ekrana sığar; "01 / 28 — Sonraki akım ↓" sekme çubuğunun üstünde okunur. Büyük iPhone'da sayfa eskisi gibi; yazı boyu büyükken de alt yazılar taşmaz.
- [ ] (Z9a-1) Yolculuk'ta bir bölüm tanıtımı aç: krem sayfa, üstte "× · KUZEY RÖNESANSI / 2. Bölüm · Orta · Teste geç"; tablo kırpılmadan, arkasındaki dallar çizilerek gelir; ad soldan yazılır; altta "Nasıl tanırım?" ve "Sanatçı 1 / N".
- [ ] (Z9a-2) Küçük görsele dokun ya da tabloda parmağı yana kaydır: tablo değişir, seçim çerçevesi aynı anda kayar; sonuncudan sonra başa sarar.
- [ ] (Z9a-3) Tabloya dokun: eser detayı doğrudan o eserden açılır (siyah ara ekran yok); yakınlaştır, kapat: aynı eserde, aynı sanatçıda kalırsın.
- [ ] (Z9a-4) "Sıradaki sanatçı" sayfayı sola süzerek değiştirir; sonuncuda "Teste başla". "Teste geç" kalan sanatçıları atlayıp sorulara geçer. Hareketi Azalt açıkken hareketsiz.
- [ ] (Z9b-1) Yolculuk'ta bir soruya gel: tablo süslü çerçevede, altta "Bu eser kimin?" ve dört kemerli şık (portre ya da baş harf); "Soru n / N" ve seviye üstte.
- [ ] (Z9b-2) Doğru şıkkı seç: ✓ mühür basılır, diğerleri söner, kazanan portre biyografi kemerine kayar; ad, eser adı ve not görünür; "Sonraki soru" / "Hangi akım?" / "Sonuçları gör".
- [ ] (Z9b-3) Yanlış şık seç: × mühür ve sallanma, doğru şık işaretlenir. "Bilmiyorum" doğruyu gösterir, yanlış sayılır.
- [ ] (Z9b-4) Yanıtlamadan tabloya dokun: eser detayı açılır ama eserin adı ve açıklaması gizli; yanıtladıktan sonra açınca tam görünür. Kapatınca aynı soruda kalırsın.
- [ ] (Z9b-5) Çalış sekmesindeki sorular eski görünümünde kalır; Hareketi Azalt açıkken ders soruları hareketsiz.
- [ ] (Z6a-1) Çalış kapağında (ör. Yüksek Rönesans, Raphael) yüzler görünür; yakınlaşma yüzün çevresinde olur.
- [ ] (Z6b-1) Çalış kapağı daha uzun; resim saatin/kamera adasının altından başlar, yüz kesilmez. Yakınlaşma sürerken de üst şerit koyu kalır.
- [ ] (Animasyon hepsi) Ayarlar › Hareket "Kapalı" ya da iPhone'da Hareketi Azalt açıkken hiçbiri oynamaz, her şey hemen görünür.
- [ ] (Z10a-1) Arkada müzik (ya da podcast) çalarken bir sanatçı sayfasında adın yanındaki "Dinle"ye dokun: ad okunurken müzik kısılır, ad bitince eski sesine döner (önceden kısık kalıyordu).
- [ ] (Z10a-2) Ayarlar › Hatırlatma'yı kapat, uygulamayı kapat: ertesi gün hatırlatma gelmez. Yeniden aç: seçtiğin saatte gelir; simge rozeti uygulamadan çıkınca doğru sayıyı gösterir.
- [ ] (Z10b-1) Uygulamayı kapatıp aç, Bugün, Galeri, Yolculuk, Hikâyeler ve Çalış'ı sırayla aç: hepsi eskisi gibi dolar (ilk açılış biraz daha hızlı olabilir). Ayarlar › Hakkında › Denetle'den sonra Galeri de yeni veriyi gösterir.
- [ ] (Z13-1) Bugün (iPhone 13 ve küçük/büyük ekran): tablo tam ekran; altta sanatçının adı, imzası varsa altın renkli imza (soldan yazılarak), "Eser · yıl", dinle ve tam ekran; "Resmin içinde gezin ⌄". Uzun adlar iki satıra sığar; imzasız sanatçıda (ör. Giorgione, Fra Angelico) ad daha büyük. Yazılar sekme çubuğunun ve ortadaki ayar dilinin üstünde.
- [ ] (Z13-2) Aşağı kaydır: önce tablonun tamamı ve notu, sonra her ayrıntıya kendi kadrajında yakınlaşır (not altta değişir); yukarı kaydırınca aynı yoldan geri döner. "↑ Bugün" başa, "Hayatı ↓" biyografiye götürür. Van Gogh'la dene (Ayarlar › Başka bir sanatçı getir ya da menü › Sanatçıyı değiştir).
- [ ] (Z13-3) Son ayrıntıdan sonra tablo yumuşakça tam kadraja döner ve söner; rengi koyulaşarak biyografinin zeminine yayılır (beyaz geçiş ya da sert çizgi yok). Sırayla "✧ RESSAMIN HAYATI" ve imza, ad ve tarihler, metin belirir. "Hayatını okumaya devam et" açılır; kaynak bağlantısı Safari'de.
- [ ] (Z13-4) "Hikâyelerde": sanatçının hikâyesi ve geçtiği dizi bölümleri yana kayar, sağda "1 / n"; karta dokununca Hikâyeler'de okuma açılır (eser görselleriyle). Hikâyesi olmayan sanatçıda (ör. Fra Angelico) bu bölüm hiç yer tutmaz.
- [ ] (Z13-5) "Nasıl tanırım?": iki eserin arasındaki çizgiyi sürükle ya da bir yere dokun; altında iki künye ve tanıma notu. "Eser seçkisi" yana kayar, esere dokununca tam ekran; "Seçkinin tamamı" Galeri'de sanatçının eserlerini açar; "Başa dön" ve "Bugünün bölümleri".
- [ ] (Z13-6) Sağ üstte yer imi eseri Koleksiyonum'a ekler/çıkarır; "⋯" menüsü: bölümler, Paylaş, Sanatçıyı değiştir (arama; "Günün sanatçısına dön"), Sanatçı sayfası, Bugünkü tur, İncele, Dinleyerek bak, eğim ayarı, Ben.
- [ ] (Z13-7) Hareketi Azalt açıkken yakınlaşma yok: tablo hep bütün görünür, ayrıntı ince altın çerçeveyle gösterilir; geçişler ve imza animasyonu oynamaz. Sekme çubuğu kapakta ve seçkide görünür, arada aşağı inerken saklanır, yukarı çıkarken görünür.
- [ ] (Z11a-1) Yolculuk haritasında saklı bir motife (resmin içindeki küçük gizli ayrıntı) dokun: motifin parçası kart gibi dönüp penceredeki tabloya dönüşür, pencere açılır. Hareket kapalıyken pencere düz açılır. "Buradasın" etiketi motifin üstüne binmez.
- [ ] (Z11c-1) Bir eseri tam ekran aç (ör. Ophelia), iki parmakla ya da çift dokunuşla yakınlaş: tablo bütün ekrana büyür, üstte ve altta siyah şerit kalmaz; gezinince kenarlar kesilmez. Açılış ve kapanış hareketi eskisi gibi.
- [ ] (Z11c-2) Yolculuk'ta soruda tabloya dokun, "Yakınlaştır": bir an sonra görüntü netleşir (bulanık kalmaz). Galeri'de eser detayında da aynı.
- [ ] (Z11c-3) Galeri › Başyapıtlar'da bir esere dokun (ör. Medusa'nın Salı): "Yakından incele" kaydırmadan görünür, dişlinin altında kalmaz. Uzun notlu eserde sayfa kayar.
- [ ] (Z11c-4) Galeri'nin bütün bölümlerinde (Konular kapağı, Akımlar, Zaman, Başyapıtlar listesi, sanatçı sayfası) en alta kaydır: son öğe dişlinin ve sekme çubuğunun üstünde biter. Konular kapağında "sola kaydır" ipucu kaydırmadan görünür.
- [ ] (Z11b-1) Çalış: kapağı ya da dönemin adını sağa sola kaydır: resim ve ad parmağı izler, bırakınca bir dönem geçer; kaydırınca ders açılmaz. ‹ › oklarının üstünden kaydırmak tek dönem geçer. Kapağa dokununca ders eskisi gibi açılır.
- [ ] (Z11b-2) Galeri › Konular: ortadaki kapağı ve albümde bir konuyu sağa sola kaydır: içine girmez. Dokununca eskisi gibi açılır.
- [ ] (Z11b-3) Galeri › Başyapıtlar: "Öne çıkanlar"ı sağa sola kaydır: resim ve ad parmağı izler, bırakınca sonraki/önceki esere geçer; ayrıntı açılmaz. Oklar ve dokunup açma eskisi gibi.
- [ ] (Z14a-1) Galeri › Başyapıtlar: üstte tam genişlik tablo (Elçiler), "✦ ÖNE ÇIKANLAR", italik ad, "Sanatçı · yıl", "01 / 05"; ‹ › ya da yana kaydırınca beş eser arasında döner, alttaki ince çizgi ilerler. Sağ üstteki işaret eseri kaydeder; "Başyapıtlar ⌄" Galeri bölüm menüsünü açar. Tabloya dokununca koyu ayrıntı açılır (✕ ile geri).
- [ ] (Z14a-2) Aşağı kaydır: "Tüm eserler 264 ⌄" çubuğu üstte yapışık kalır. Sırayla "İki bakış", Son Akşam Yemeği, "Geceye doğru" (lacivert, yıldızlı), Büyük Dalga, "Doğanın içinde" (dal çizilir), Monet (palet), "Yansımalar", "Yağmur altında", "Dansın iki hâli", Öpücük (altın desen), Atina Okulu; sonra renkli kâğıtlarda "Karşılaşmalar 07 … 48" (motifli başlık, ✧ ipucu). Satırlar ekrana girerken bir kez yukarı süzülür.
- [ ] (Z14a-3) 🔍 ya da başlık "Koleksiyonda ara" penceresini açar: "Sergide bir bölüme git" (ör. "Son sahne") oraya kaydırır; arama (ör. "munch", "1889"), akım, sıralama (yıl, sanatçı), "Yalnızca kaydettiklerim · n"; "n eseri göster" uygular, başlık "Sonuçlar" / "Kaydedilenler" olur. "Temizle" ve ✕ (değişiklik uygulanmaz) çalışıyor; sonuç yoksa "Eser bulunamadı · Tüm eserleri göster".
- [ ] (Z14a-4) Izgara düğmesi kompakt görünüme geçer (üç sütun, kare); yeniden basınca sergi. En altta "Başa dön ↑". Son öğe dişlinin üstünde biter (iPhone 13).
- [ ] (Z14a-5) Ayrıntıda akım, ad, "Sanatçı · yıl · müze", özet ve "Yakından bak" maddeleri; işaret kaydeder (koleksiyonda da görünür); "Yakından incele →" yakın okumayı açar, geri dönünce sergi aynı yerde. Hareketi Azalt açıkken geçişler hareketsiz; VoiceOver'da öne çıkanlarda yukarı/aşağı kaydırma eseri değiştirir.
- [ ] (Z14b-1) Başyapıtlar sergisinde: "Yansımalar"da "Aynalara yaklaş" iki tabloyu aynalara büyütür ("Tablolara dön" geri); "Geceye doğru"da "Gökyüzlerini karşılaştır" iki tabloyu gökyüzüne büyütür, altında not açılır; Büyük Dalga'da "Dalganın izini sür" çizgileri sırayla çizer; Atina Okulu'nda "Kaçış noktasını bul" çizgiler ve parlayan nokta.
- [ ] (Z14b-2) Monet'de bir renk lekesine dokun: tabloda o renk aydınlanır, gerisi kararır, altında açıklama; aynı lekeye yeniden dokununca söner. Öpücük'te "Altın varağı ışıldat": altın desenler soldan sağa parlar, yıldızlar yanıp söner, bitince düğme eski yazısına döner.
- [ ] (Z14b-3) "Saklı işaretler"de "Sihirli kareyi çöz": sayılara dokun, satır/sütun/çapraz sekmeleri; toplam hep 34. "Yılın renkleri"nde "Mevsimleri karşılaştır": çizgiyi yana sürükle (aşağı sürükleyince sayfa kayar). "Bir pazar günü"nde "Renkleri büyüt": büyüteci sürükle. Felemenk Atasözleri'nde Çatı / Mavi pelerin / Çukur sekmeleri tabloyu oraya yaklaştırır ve atasözünü yazar. "Başlangıç"ta "Parmaklara yaklaş" Âdem'in parmaklarına büyütür.
- [ ] (Z14b-4) 🔍 › "Sergide bir bölüme git" › "Yeni keşifler" altındaki beş seçenek ilgili bölüme götürür. Hareketi Azalt açıkken keşifler hareketsiz açılır (altın %38, yıldızlar sabit); VoiceOver'da çizgi ve büyüteç yukarı/aşağı kaydırmayla ayarlanır.
- [ ] (Z15-1) İçerik yayına çıktıktan sonra Hikâyeler'de Caravaggio'yu aç: başta "Kısa oku" ve "Dönüm noktası ↓"; görseller metnin arasında, 1601 Londra ve 1606 Milano Emmaus'ları ayrı resimler; "Dönüm noktası ↓" Tomassoni bölümüne (28 Mayıs 1606) atlar, ardından "Aynı sofraya beş yıl sonra" gelir.
- [ ] (Z15-2) Gauguin'de dönüm noktası "Aline'den gelen son haber": önce Bir Daha Asla, haberden sonra Nereden Geliyoruz? resmi. "Kısa oku" kısa sürüme geçer (iki uzun metin üst üste yok), "Uzun okuma" geri döner; küçük ekranda düğmeler kesilmez.
- [ ] (Z15-3) Bir dizi bölümü aç (ör. Dostluklar › Kesilen Portre): yeni başlık ve metin, Dinle görünmez (eski kayıt yeni metinle uyuşmuyor). Sanatçı hikâyesinde Dinle sistem sesiyle okur, eski kaydı çalmaz.
- [ ] (Z15-4) Galeri › bir sanatçı › "Biyografiyi oku": paragraflar ayrı, altında eser görseli (Angelica Kauffman'da Cornelia); görsele dokununca sayfa kapanır, eser detayı açılır. Kaynak satırı "Sanat Atlası metni (… kaynak denetimi bekliyor)".
- [ ] (Z15b-1) Hiçbir yerde kulaklık, hoparlör ya da "Dinle"/"Dinleyerek bak" görünmez: Bugün kapağı ve ⋯ menüsü, eser detayı, tam ekran görüntüleyici, Galeri sanatçı kapağı (adın yanı), Hikâyeler (öne çıkan, okuma üstü, Devam et, dizi bölümleri). Okuma her yerde çalışır.
- [ ] (Z16-1) Bugün: tabloda notlar arasında aşağı savur: her seferinde yalnız bir sonraki not gelir, iki not atlanmaz; kısa çekip bırakınca bulunduğu nota döner. Son nottan sonra biyografinin başında durur; biyografide kaydırma serbest.
- [ ] (Z16-2) Bugün › "Nasıl tanırım? Yan yana iki eser": iki resim de görünür (Raphael'de solda Atina Okulu).
- [ ] (Z16-3) Bir hikâye aç (ör. Raphael): "Kısa oku / Dönüm noktası" altında tek süs, ardından hemen ilk bölüm; iki süs arasında boşluk yok.
- [ ] (Z16-4) Hikâyeler: üstteki büyük kapak keskin (bulanık değil), kapaklarda yüzler/özne kadrajda; öne çıkanlar ertesi gün başka hikâyelerle gelir.
- [ ] (Z17-1) Galeri › Başyapıtlar › Yıldızlı Gece, Arnolfini, Çığlık, Mona Lisa ve herhangi bir başka eser: açılışta resmin üstünde ~5 sn'lik hafif ışık bir kez geçer (Yıldızlı Gece'de girdap ve yıldızlar; diğerlerinde ilk üç ayrıntı sırayla). Uygulamayı arka plana alıp dönünce yeniden oynamaz; Hareketi azalt açıkken hiç oynamaz.
- [ ] (Z19-1) Galeri › başlığa dokun (bölüm menüsü) › en alttaki "Görsel denetimi": ilk işaretsiz görsel açılır, üstte "1 / N · 0 işaretli". Beş düğmeden birine dokun: rozet görünür, kısa bir an sonra sıradaki işaretsiz görsele geçer. Aynı düğmeye yeniden dokununca işaret kalkar.
- [ ] (Z19-2) Yana kaydır ya da ‹ ›: önceki/sonraki görsel (işaretliyi düzeltmek için). "Sanatçı" ile bir sanatçıya atla (işaretli/toplam sayısı). İki kez dokununca görüntüleyicide yakından bak. Uygulamayı tamamen kapatıp aç: işaretler ve kalınan yer duruyor.
- [ ] (Z19-3) Paylaş simgesi: sayılar doğru; "Dört dosyayı paylaş" ile Mac'e AirDrop/Dosyalar'a kaydet. `degistir.csv` yalnız Değiştir'leri, `cikarilacaklar.json` yalnız Çıkar'ları içerir; `gorsel_isaretleri.csv` hepsini.
- [ ] (Z19-4) Galeri › bir sanatçı › Eserler › bir esere dokun: rayın altında beş derece düğmesi; birine dokununca dolu görünür, Görsel denetimi'nde de aynı işaret. Raydaki ⤢ siyah tam ekranı açar (çimdik, yana kaydırma); kapatınca detay son bakılan esere geçer. Site yayınlandıktan sonra Berlinghieri hiçbir yerde görünmez.
- [ ] (B2) Yolculuk'ta bilerek yanlış cevap ver: "Sonraki"nin üstünde ipucunun ilk cümlesi; karışık kartta akımın adı geçmez. Hikâyeyi tam ekran dinle, sonuna sar: son 15 sn'de "Sıradaki · Burada dur"; "Burada dur" deyince yazı bitince durur.
- [ ] (B3) Yolculuk haritası: madalyon halkaları daha iri, kilitli semboller sıcak sepya; en dibe kaydırınca altta siyah şerit yok.
- [ ] (A1) Çalış'ta yarım kalan turun ×'i "Turu sil?" sorar; Vazgeç turu korur. Ben › Kurs konuları › "1–N arası hepsi işlendi" önce yalnız işlenmemiş konuları sayar. Ayarlar › Yedek › "Dosyalar'a kaydet": kaydedince "Son yedek: bugün"; vazgeçince ya da panoya kopyalayınca tarih değişmez.
- [ ] (A2) Ben panosunda Tekrar ve Yeni, Çalış'taki "… tekrar · … yeni" ile aynı; Kalıcı'ya dokununca açıklama. "Kursta bu konuyu bitirdim" önce gelecek sanatçıları gösterir (Ben ve Yolculuk › kurs penceresi). Geliştirici modu açıkken Ben ve Çalış'ta "DENEME", Ayarlar'ın üstünde "Modu kapat".
- [ ] (B1) Koleksiyon her yerde yer imi: Galeri sağ üst, büyük görüntüleyici sol üst, Yakın okuma sağ üst. Sanatçı sayfasında "Adı dinle" ve hikâye kartında "Hikâyeyi dinle · N dk"; Bugün'ün sonunda "Adı dinle".
- [ ] (Z4 mini-kapat) Bir hikâyeyi dinlemeye başla, başka sekmeye geç: alttaki küçük çalarda ✕ çaları kapatır (hikâyeye dönünce kaldığın yerden sürer). Bugün'ün sonunda adın yanındaki "Dinle": hikâye duraklar, ad okunur.
- [ ] (Z4 ad-dinle) Bir sanatçı sayfasında ve Bugün'ün sonunda adın yanındaki "Dinle": ad duyulmalı. Kayıt artık önce bütün indirilip çalınıyor (sunucu parça isteklerini desteklemediği için AVPlayer açamıyordu); yine açılmazsa telefonun sesiyle okunur. Caravaggio ile dene. Hâlâ ses yoksa Mac'te Xcode'la çalıştırırken konsolda "nora.adokuyucu" satırını bana gönder.
- [ ] Ana ekrandaki simgenin altında **Nora Sanat** yazıyor.
- [ ] Açılınca Tuval geliyor. Üstte saat/pil çubuğu okunuyor, altta sekme çubuğu tam görünüyor (çentik ve alt çizgi üstüne binmiyor).
- [ ] Sekmeler, kaydırma ve tam ekran görüntüleyici çalışıyor.
- [ ] Atölye'de bir tur: doğru cevapta tek, yanlışta çift titreşim (Ayarlar'da titreşim açıkken).
- [ ] Ayarlar'da bir "silinsin mi?" sorusu iOS penceresiyle çıkıyor, **Vazgeç** çalışıyor.
- [ ] Bir sanatçının Wikipedia linki Safari'de açılıyor.
- [ ] Uçak modunu aç, uygulamayı yukarı kaydırıp kapat, tekrar aç. Yine açılıyor.
- [ ] Yedek geri yükleme sonrası ilerleme görünüyor.
- [ ] Widget galerisinde **Nora Sanat → Günün tablosu** var. Üç boyutta da tablo, adı, ressamı ve yılı görünüyor. Bugün ekranındakiyle aynı tablo.
- [ ] Widget'a dokununca Nora Sanat Bugün ekranında açılıyor.
- [ ] (T1 sonrası) Güncellemeden sonra widget'ı bir kez internetteyken yenile (ana ekranda bekle): tablo yine geliyor. Sonra uçak modunda da görünmeye devam ediyor.
- [ ] (T2 sonrası) Uygulama her zamanki gibi açılıyor; Ben sekmesinde ilerlemen (işlenen konular, seri, tekrar sayısı) aynen duruyor. Bir tur çöz: sayılar artıyor, uygulamayı kapatıp açınca kalıyor.
- [ ] Bildirim izni soruldu. iPhone Ayarlar → Uygulamalar → Nora Sanat'ta **Tekrar hatırlatması** (Hatırlat, Saat) var.
- [ ] Saati bir sonraki saat başına al (örneğin şimdi 20:40 ise 21:00), Nora Sanat'ı aç ve kapat: o saatte "Bugün N sanatçı tekrarını bekliyor" geliyor. N, Çalış'taki sayıyla aynı.
- [ ] Bildirime dokununca Çalış sekmesi açılıyor.
- [ ] Nora Sanat'ta Ayarlar → **Simge rozeti** açılabiliyor ve simgede sayı çıkıyor.
- [ ] (T3) Uygulama eskisi gibi açılıyor: sekmeler, titreşim, Gece/Gündüz geçişi, saat çubuğunun rengi aynı. Gündüz'e geçince saat/pil çubuğu koyu yazıya dönüyor.
- [ ] (T4) Uygulama yine eskisi gibi (henüz hiçbir sekme yerli değil). Xcode'da Scheme → Run → Arguments'a `-yerliSekme galeri` ekleyip çalıştır:
  - Sitenin çubuğunda Galeri'ye dokun: çubuk yerinde kalıyor, yalnız hap Galeri'ye kayıyor (yerli Galeri yeri açılır).
  - Yerli çubukta Yolculuk'a dokun: site geri geliyor, hap kaymaya devam ediyor; çubuk zıplamıyor.
  - Simgeler, yazılar, Çalış'taki sayı sitedekiyle aynı. Parmağı çubukta gezdir: hap parmağı izliyor.
  - Ortadaki dişliye dokun (ya da yukarı çek): Hızlı ayarlar açılıyor. Gündüz'e geç: renkler değişiyor; Günlük kart +/− site Ayarlar'ında da aynı.
- [ ] (C1c) Çalış hâlâ sitenin. Xcode'da Arguments'a `-ekran pekistir` ekleyip çalıştır (yerli pekiştirme, karışık tur):
  - Hiç sorulmamış sanatçıda önce "Yeni sanatçı · önce tanış" geliyor: üç eser, şeritte dokununca vitrin değişiyor, vitrine dokununca görüntüleyici açılıyor. "Soruya geç": sorulan eser tanışmadakilerden biri değil.
  - Kart sitedeki gibi: üstte × ve sayaç, parçalı çizgi, harfli dört şık, Bilmiyorum. Yanlış şık: yaprakta ipucu, "Karşılaştır" ve Ayrıntılar (tekrar kutusu, seviye).
  - Aynı ikiliyi ikinci kez karıştır: yaprakta "Bu ikisini 2. kez karıştırdın" ve iki sanatçının ikişer eseri.
  - Ayarlar'da Tanışma kapalıyken yeni sanatçıda tanışma gelmiyor.
  - Tur bitince "x / n kart doğru", seviye atlayan dönem varsa listesi, "Bir tur daha".
- [ ] (C4b) Ben artık yerli. Bugün'de sağ üstteki Ben düğmesine dokun:
  - Üstte kayan eser duvarı, "Ben" başlığı, büyük konu sayısı, Sanatçı / Kalıcı / Tekrar sütunları sitedeki gibi. Altta yerli sekme çubuğu, Bugün seçili.
  - Son 12 hafta karelerinde bugünkü kare çerçeveli; çalıştığın günler akımın renginde.
  - Sıradaki konuda **İşlendi yap**: düğme dolup "İşlendi" oluyor, sonra sıradaki konu geliyor; yeni sanatçı açıldıysa altta "… yeni sanatçı açıldı · Tanış" kartı çıkıyor.
  - Kurs kitaplığında bir kitaba dokun: kart altında açılıyor; "Dokununca işaretle"de kitaba dokunmak konuyu doğrudan işaretliyor.
  - Akım kartları, "Zayıf önce", en zayıf sanatçılar ve "Hatalarım turu" dokununca doğru yere gidiyor.
  - Dişliye dokun: Ayarlar açılıyor, alttaki dişli dil gizleniyor. Tema, gündüz rengi, yazı boyutu, hareket hapları ve anahtarlar sitedeki gibi; değiştirince site de aynı ayarı gösteriyor. Geri düğmesi Ben'e döndürüyor.
  - Yedekle, ayarı değiştir, yedeği yapıştırıp **Geri yükle**: onay sorusu çıkıyor, önceki ayar geri geliyor.
- [ ] (C5) Ben → Ayarlar → **En büyük kopyaları telefona indir** (indirme artık uygulamanın kendisinde):
  - Açıklamada "5624 eserin … (19402 dosya) · toplam 21,0 GB. Telefonda: 0 / 19402" gibi sayılar var (sayılar siteyle aynı).
  - Wi-Fi'deyken **İndir**: altında çubuk ve "Telefonda n / 19402 · Parça 1 / 33 · ~… GB" ilerliyor; **Durdur** çıkıyor.
  - Uygulamadan çık (ana ekrana dön), birkaç dakika sonra geri gel: sayı arkada da artmış olmalı.
  - **Durdur**: "Durduruldu: n görsel indirildi…". Yeniden **İndir** kaldığı yerden sürüyor.
  - Uygulamayı yukarı kaydırıp kapat, yeniden aç: yarım kalan indirme kendiliğinden sürüyor (Ayarlar'ı açınca sayı artıyor).
  - Birkaç parça indikten sonra uçak modunu aç: Ben'in eser duvarı, kitap kapakları ve tam ekran görüntüleyicide indirilmiş eserler (büyük kopya dahil) yine açılıyor.
  - **Telefondan sil** → "silinsin mi?" → **Sil**: "Silindi.", Telefonda: 0. (Sitenin eskiden indirdikleri de silinir.)
  - iPhone Ayarlar → Genel → iPhone Saklama Alanı → Nora Sanat: "Belgeler ve Veriler" inenler kadar büyüyor, silince küçülüyor.
- [ ] (G2b) Galeri (G3'ten beri yerli sekme):
  - Üstte "Galeri", cam arama hapı ve kalp; altında Akımlar / Başyapıtlar / Konular / Zaman sekmeleri sitedeki gibi.
  - Kemerli kartı parmakla kaydır: komşu kart küçük ve soluk, ortaya oturan büyüyor; alttaki çark ve "01 / 28" birlikte dönüyor, zemin deseni dönem değişince değişiyor. Çarkı parmakla çevir: kartlar onu izliyor.
  - "Bütün akımlar" dizini açılıp kapanıyor. "Salona gir": sahne, hikâye ("Devamını oku"), mercekli tanıma, eserler, sanatçılar, "Tura başla" kartı (Çalış'ta dönem turu açılıyor), dönem, yan yana koy, tipik konular.
  - Sanatçıda büyük ad, Dinle, eser şeridi, "Tümünü göster" (iki sütun), Karşılaştır. Konular'da sekmeler kayarken üstte yapışık kalıyor; öne çıkan kart kendiliğinden değişiyor.
  - Kenardan sağa kaydırınca bir önceki sayfaya dönüyor.
- [ ] (G3) Galeri → **Başyapıtlar**:
  - Üstte dönem sekmeleri yapışık kalıyor; büyük "Öne çıkan" kart 6 sn'de bir değişiyor (rozetler: Hikâye, n ayrıntı). Her dönemin şeridi yana kayıyor, sonunda "Hepsine bak".
  - Bir döneme dokun: akım başlıkları ve iki sütun (beşte biri geniş kart); "Henüz kursta yok" etiketi kurstaki konuna göre.
  - Bir esere gir (ör. Elçiler): tablo kenardan kenara; kalbe dokun, Koleksiyonum'da görünmeli. Aşağı kaydırınca üstte cam çubuk beliriyor, küçük resme dokununca başa dönüyor.
  - Metnin arasındaki ayrıntı kırpımlarına dokun: görüntüleyici o ayrıntıda açılıyor. Alttaki "Yakından bak · n ayrıntı" incelemeyi baştan açıyor.
  - "Okumayı sürdür": ayrıntılı anlatım aynı sayfada açılıyor; noktalı altı çizili terime dokununca altta sözlük kartı. Resimli bir karşılaştırmaya dokun: iki eser üst üste, "Eserin sayfası" o esere gidiyor.
  - Aramada bir başyapıt adı yaz (ör. "elçiler"): sonuç yerli sayfayı açıyor. Sanatçı sayfasındaki "Yakın okuma" satırları da.
- [ ] (Z3j) Galeri → Akımlar: çarkın arkasında koyu/kesik bant olmamalı, desen çarkın altından kesintisiz geçmeli; en alta kaydırınca "Bütün akımlar" dişlinin üstünde, dokunulabilir. Akımlar, Başyapıtlar, Konular, Zaman arasında geç: hiçbiri yandan kaymamalı, içerik yerinde hafifçe yükselerek belirmeli. Arama hapına dokun: arama sayfası haptan büyüyerek açılmalı (iOS 18+).
- [ ] (Z3j) Sekmeler arasında geç: yeni sekmenin içeriği hafifçe yükselerek belirmeli (Bugün yalnız belirir).
- [ ] (Z3j) Çalış → Bugünün dersi kapağı: resim yavaşça bir ayrıntıya yakınlaşıp dönmeli, sonra öbür ayrıntıya (16 sn döngü).
- [ ] (Z3o) Kilit ekranına widget ekle (kilit ekranına uzun bas → Özelleştir → Kilit Ekranı → widget alanı → Nora Sanat): dikdörtgende günün tablosunun küçük resmi, adı ve sanatçısı; yuvarlakta tablo; saatin üstünde "Sanatçı · Eser". Telefonu şarja takıp yatay bırak (StandBy): küçük widget orada da görünmeli. Dokununca Bugün açılmalı.
- [ ] (Z3o) Uygulamayı bir kez açıp kapat, sonra ana ekranda aşağı kaydırıp "Caravaggio" (ya da "Barok") yaz: Nora Sanat sonucu çıkmalı, dokununca o sanatçının (akımın) Galeri sayfası açılmalı.
- [ ] (Z3o) "Hey Siri, Nora Sanat'ta günün tablosunu aç" / "Nora Sanat'ta pekiştirmeye başla". Kısayollar uygulamasında "Nora Sanat" altında dört eylem görünmeli (Günün tablosu, Pekiştir, Çalış, Yolculuk).
- [ ] (Z3j) Uygulamayı kapatıp aç: Bugün'de önce resim hareketini tamamlamalı (≈2 sn), yazılar ondan sonra bulanıktan netleşerek gelmeli.
- [ ] (Z3u) Çalış'ın yeni ana ekranı (Neon'un "Yön 4 · Bugünün oturumu"): resim üstte kenardan kenara ve yavaşça yakınlaşıyor; üstünde "Çalış", sağda "~N dk · Konu N'desin" hapı, altta eserin adı ve sanatçısı. Kaydırmadan "Bugünün dersi · ~N dk", adım düğümleri (Gör → Öğren → Ayırt et, soluk Harita), tek dolu düğme ve altında "Ardından günlük tekrar" kartı görünmeli. Düğümlere ve düğmeye dokun: doğru adım açılmalı. "Hafıza ritmin"de bir güne dokun: altta o günün satırı değişmeli; boş günler kesikli küçük çember. "Dönem yolun"da biten dersler yeşil mühürlü, bugünkü pirinç halkalı, kilitli ders kesikli; satıra dokununca ders açılmalı. En altta Hatalarım, Döneme göre, Bölüm turu, Konu turu, Karşılaştır eskisi gibi çalışmalı (kutular kısa). Aşağı kaydırınca üstte cam "Çalış" çubuğu çıkmalı. Gece ve Gündüz'de bak. Süreler (~N dk) sana gerçekçi geliyor mu? Değilse söyle, sabitler `CalisOturumu`'nda.
- [ ] (Z3j) Hızlı ayarlardan Gündüz'e geç: Galeri ve Çalış zemininde tablonun iki rengi açıkça görülmeli (sol üst, sağ alt).
- [ ] (Z3p) Bir başyapıtı görüntüleyicide aç → İncele: tablonun üstünde numara ya da halka olmamalı, çevresi kararmamalı. Altta buzlu kartta "6 AYRINTI" ve eserin adı; altta küçük geri düğmesi, parçalı çubuk ve halkalı ilerle düğmesi. İlerle: kart süzülerek yeniden belirmeli ("1 / 6"), kamera ayrıntıyı kartın ve düğmelerin üstündeki boşluğa yerleştirmeli. Tablonun altındaki bir ayrıntıda (ör. imza) kart üste geçmeli. Başlığa dokun: metin kapanmalı, ayrıntı biraz büyümeli. Çubukta bir parçaya dokun: o ayrıntıya gitmeli. Genel bakışta bir ayrıntının üstüne dokun: kamera oraya gitmeli. Sağ üstte kapatın solundaki küçült: inceleme bitmeli, tablo ortaya dönmeli. Hikâyesi → "Karakterleri resimde gör" aynı görünümde açılmalı. Ayarlar'da hareket azaltılmışken kamera kaymadan anında geçmeli.
- [ ] (Z3r) Bugün'ü bugün bir kez aç (yarının tablosu arka planda iner). Yarın uygulamayı açınca tablo baştan net gelmeli; önce bulanık görünüp birkaç saniye sonra netleşmemeli.
- [ ] (Z3k) Galeri → Akımlar (Gündüz ve Gece): çarkın ışığı yayın çevresinde yumuşak bir elips gibi sönmeli; "Salona gir"in altında ve "Bütün akımlar"ın hizasında düz bir kenar ya da dikdörtgen bant görünmemeli.
- [ ] (Z3m) Galeri'de bir sanatçıya gir: "Tümü" düğmesi, işaretler ve hale o sanatçının ilk eserinin renginde olmalı; geri çıkınca Galeri'nin ana ekranı günün rengine dönmeli. Başka bir sanatçıda başka renk görülmeli. Bir başyapıta, bir konuya girince de aynı. Çalış'ta ders sayfasının dolu düğmesi dersin kapağının renginde; turda her kartın rengi o kartın eserinden (ters soruda cevaptan önce gri). Ayarlar'da hareketi azaltınca renk geçişi anında olmalı.
- [ ] (Z3m) Galeri → Başyapıtlar: dik tablolu kartlarda yüz/baş kesilmemeli (ortadan değil, yüzün çevresinden kırpılmalı); öne çıkan büyük kartta, bir akımın açılış resminde ve yakın okumanın altındaki "Sıradaki" kartında da.
- [ ] (Z3n) Ben: "Tekrar bekliyor" ve kart destesi varken kart sitedeki gibi ~30 pt daha yukarıda başlamalı; "Ben" başlığı ve düğmeler biraz aşağıda (geri düğmesinin ortası durum çubuğundan 44 pt aşağıda). Yolculuk: üstteki hapın yanında madalyon olmamalı, "16 / 57 konu" tek satır ve "Sıradaki: Konu 17" tam görünmeli. Haritanın altında, sekme çubuğunun arkasında bej şerit kalmamalı: harita ekranın dibine kadar inmeli; en alta kaydırınca son durak çubuğun üstünde görünmeli.
- [ ] (Z3q) Galeri → Başyapıtlar → Emmaus'ta Akşam Yemeği → Daha derine in → Karşılaştırmalar: "Supper at Emmaus (Brera versiyonu)" kartı resimli olmalı; dokununca iki tablo yan yana açılmalı (altta "Eserin sayfası" yok, çünkü Brera'nın başyapıt sayfası yok). Başyapıt sayfası olan önerilerde (ör. Caravaggio'nun öbür başyapıtları) "Eserin sayfası" yine çıkmalı.
- [ ] (Z3l) Galeri → bir akıma gir: büyük resmin hemen altında ince bir renk şeridi (o akımın eserlerinin renkleri) olmalı; altındaki "Arkadaki eser: …" satırında eser adı eğik yazılmalı. Çalış'taki "Sıradaki özellik", Galeri "Yan yana koy"daki "ile" ve Yolculuk penceresindeki küçük not da eğik olmalı.
- [ ] (Z4b) Hikâyeler sekmesi (Neon'un Yön 2'si). Alttaki çubuk 5 sekme: Bugün · Hikâyeler · Çalış · Galeri · Yolculuk; "Ben" çubukta olmamalı.
  - Ana ekran: alt alta yazılar; her birinde sanatçı · yıllar, büyük kapak (ilk bölümün ilk eseri), başlık, alt başlık, "N dk okuma · N dk dinleme". Yarım bıraktığın yazı en üstte, "N dk kaldı" ve ince pirinç çizgiyle. Sağ üstte büyüteç (sanatçı adı ya da başlıkla ara: "goya", "velazquez" aksansız da bulmalı) ve kişi düğmesi → Ben, sekme değil sayfa olarak sağdan açılmalı (çubuk görünmez). Ben'in geri düğmesi ve sol kenardan kaydırma Hikâyeler'e dönmeli. Bugün'deki "BEN" de aynı: kapatınca Bugün.
  - Okuma: başlık, alt başlık, "Dinle" hapı; tek sütun serif metin; eserler kırpılmadan tam genişlikte, altında Türkçe ad, yıl, müze ve "Bu dönemle bağı". Aşağı kayınca üstte sanatçının adı belirmeli. Sonda "Bağlantılı yazılar" (yalnız hikâyesi olan sanatçılar; dokununca o yazı) ve "Kaynaklar" (alan adları; dokununca Safari). Yarıda çık, yeniden gir: kaldığın paragrafta açılmalı.
  - Dinleme: "Dinle" → altta ince çalar; ses Fola (doğal), okunan paragraf öne çıkmalı, öbürleri soluk; paragraf değişince ekran onu izlemeli. ±15 sn, hız (1× → 1,25× → 1,5× → 0,85×), kapat. Dinlerken bir paragrafa dokun: oradan okumalı. Uçak modunda (kayıt inmemişse) telefonun sesine düşmeli.
  - Başka sekmeye geç: çubuğun hemen üstünde küçük çalar (kapak, sanatçı · bölüm, okunan satır, −15, oynat); dokununca yazının okunan yerine dönmeli. Telefonu kilitle: ses sürmeli; kilit ekranında başlık, kapak, oynat/duraklat ve ±15.
- [ ] (Z4a) "Dinleyerek bak" yeniden (Neon'un Yön 3'ü, doğal ses). Görüntüleyicide bir tablo → "Dinleyerek bak": üstte tablo, altında "Sesli rehber · Dinleyerek bak", büyük ad, sanatçı · yıl, tek satır tanıtım, 3 / 5 / 10 dk, "Sesli"/"Altyazı" hapı ve tek dolu "Dinlemeye başla".
  - Ses: Sesli → başla. Açılışta künye ekranda yazılı, ses (Fola, doğal) yalnız notu okumalı; robotik ses yalnız kaydı olmayan parçalarda duyulmalı. Aynı adımda iki farklı ses karışmamalı. Uçak modunda (ya da ilk kez, kayıtlar inmeden) eski telefon sesine dönmeli, akış durmamalı. İkinci dinleyişte kayıtlar telefondan gelmeli (internetsiz de Fola).
  - Altyazı: kelimeler ses ilerledikçe aydınlanmalı (okunmamışlar soluk, söylenen pirinç alt çizgili), cümle cümle; üstünde ayrıntının adı, en altta ince parçalı ray. Ses ile kelime arasında gecikme var mı? (Zamanlama tahmini: betik süreyi harflere paylaştırıyor.)
  - Kamera: iki ayrıntı arasında önce hafifçe uzaklaşıp sonra yaklaşmalı, yumuşak oturmalı; konuşma sürerken belli belirsiz süzülmeli. Duraklatınca ani değil yumuşak durmalı. "Sonraki"ye yarı yolda basınca sıçramamalı. Ayrıntı keskin kalmalı (pikselleşmemeli). Kasma var mı?
  - Denetimler: ekrana dokun → üstte kapat, "Ayrıntı · ad" ve eser adı, ses düğmesi; altta 3 / 5 / 10, önceki / duraklat / sonraki, kalan süre, adım şeridi. 3,5 sn dokunmayınca kaybolmalı; duraklatınca açık kalmalı. Süreyi oynarken değiştir: aynı yerden sürmeli. Adım şeridinde "Sessiz"e dokun: oraya atlamalı.
  - Gündüz'de altyazının arkası: tablonun alt kısmı beyaza boğulmamalı (yalnız en alttaki ince şerit açık), yazı yine okunmalı. Gece'de de.
  - Bitiş: tablonun tamamı, "Tur tamamlandı", eser adı, "N ayrıntı · 5 dakikalık sesli bakış", "Bir daha" ve dolu "Kapat". "En çok neye baktın?" olmamalı.
  - Kilit ekranı ve kulaklık: duraklat / sonraki çalışmalı, Now Playing'de tablonun resmi. Hareketi azalt açıkken kayma yok, ayrıntılar arasında ~1 sn çapraz geçiş. VoiceOver açıkken altyazı bütün olarak okunmalı, tablo kaymamalı.
- [ ] (Y1) Görüntüleyicide bir tablo → "Dinleyerek bak" → 3 dk, Sesli → Başla: künye okunmalı, tablo ayrıntıdan ayrıntıya yavaşça yaklaşmalı, sonda tamamına dönmeli. Telefonu kilitle: ses sürmeli; kilit ekranında tablonun resmi, duraklat ve sonraki çalışmalı (kulaklıkla da). "Yalnız altyazı"da ses çıkmamalı. Mod sürerken ekran sönmemeli. Hareketi azalt açıkken yakınlaşma yerine yumuşak geçiş. Bugün'deki kulaklık düğmesi günün tablosunu açmalı.
- [ ] (Z3i) Bugün'de telefonu sağa sola, öne arkaya çevir: tablo eskisi (site) gibi yumuşak ve ağır kaymalı, ani sıçramamalı; tablonun üstünde eğimle gezen hafif bir ışık hüzmesi görünmeli.
- [ ] (Z3i) Bugün'de biraz aşağı in (ayrıntılara ya da Hayatı'na), sonra alttaki Bugün sekmesine yeniden dokun: en alttaki "Başa dön" ile aynı biçimde yazılar sönmeli, resim süzülerek başa dönmeli. Zaten en üstteyken dokununca bir şey olmamalı.
- [ ] (Z3s) Ben → Ayarlar → "En büyük kopyaları telefona indir": başlat, Ayarlar'da gezin, sonra Durdur. Ekran donmamalı, kaydırma akıcı kalmalı; Durdur'a basınca hemen durmalı.
- [ ] (Z3h) Galeri → Akımlar: parmağını çarkın üstüne koyup yukarı kaydır, sayfa kaymalı; en altta "Bütün akımlar" dişlinin ve sekme çubuğunun üstünde kalmalı ve dokununca dizin açılmalı. Çarkı yana çevirmek ve çarka dokunup komşu akıma geçmek eskisi gibi çalışmalı.
- [ ] (Z3g) **Telefon sessiz moddayken** Bugün'ün sonundaki ve sanatçı sayfasındaki "Dinle": ad okunmalı (önceden sessiz modda hiç ses çıkmıyordu). Çalarken ikinci dokunuş durdurur; bitince yeniden dokununca baştan okur.
- [ ] (Z3f) Dönemin harfi: Yolculuk'ta dönem adları (Orta Çağ kırık harf, Rönesans Roma büyük harfleri, Rokoko el yazısı…) ve Galeri'de bir akımın sayfasındaki büyük ad o dönemin yazı tipiyle. İlk görüşte internet gerekir (yalnız başlığın harfleri iner, saklanır); çevrimdışıysa düz serif kalır.
- [ ] (Z2c-3b) **Site artık uygulamada yok.** İlk açılışta (ilerleme taşınmadıysa ya da elle odaklar henüz alınmadıysa) bir kez arkada yüklenir; sonraki açılışlarda hiç yüklenmez. Uygulamayı iki kez kapatıp aç: her şey (Bugün, Galeri, Çalış, Yolculuk, Ben, renkler, rozet) internetsiz de aynı çalışmalı. Ben → Ayarlar → geliştirici modunu aç, Galeri'de bir eseri büyüt: "Odağı işaretle" → tabloya dokun → "Elle ortalandı ✓"; çerçeve Bugün'ün göstereceği alan. Ayarlar → "Sırayla ortala" yürüyüş eserlerini yerli görüntüleyicide açar.
- [ ] (Z2c-3a) Ben → Ayarlar siteye sormadan çalışır: "Başka bir sanatçı getir" Bugün'ün sanatçısını değiştirmeli; "Bildirdiğim görseller → JSON olarak kopyala", "Elle odaklar → Kopyala / Bu cihazdakileri sil", geliştirici modu aç/kapat, Gündüz rengi örnek daireleri ve "Yeni sürüm var mı?" (sitenin verisini yeniden indirir) denenmeli. Eğim anahtarı artık izin istemez. Hata günlüğü ve Yenilikler bölümleri kalktı (sitenin kendi günlüğüydü). Bugün'deki tablo eskisi gibi aynı noktadan açılmalı (odak).
- [ ] (Z3e) Galeri → Akımlar: çarkı ya da kartları kaydır; ortadaki kart parlak, adı ve "Salona gir" altında olmalı (önceden telefonda kartlar ilk akımda takılı kalıyordu). Yolculuk'ta iki dönemin arasına kaydır: üstteki ve alttaki resmin kenarı bulanıkça birbirine karışmalı, ortada sis ve dönemin adı; ters "hayalet" resim olmamalı.
- [ ] (Z2c-2) Renkler artık siteden okunmaz, Swift'te hesaplanır. Gece'de düğmelerin ve vurguların rengi günün tablosundan gelmeli (Bugün'deki tabloya uygun, yağlı boya tonunda). Hızlı ayarlardan Gündüz'e geç: zemin, kartlar ve sekme çubuğu günün tablosunun renklerinden (Ayarlar → Gündüz rengi "Günün resmi"); Lapis, Pompei, Bakır yeşili, Safran ve Nötr kâğıt'ı tek tek dene. Uygulamayı kapatıp aç: renk hemen gelmeli (saklanır).
- [ ] (Z2c-1) Çalış rozeti, simge rozeti ve tekrar hatırlatmaları artık siteye sorulmadan Swift'te hesaplanır. Çalış sekmesindeki rozet sayısı Çalış'taki "Günlük tekrar" kart sayısıyla aynı olmalı; bir tur bitirince azalmalı. Ben → Ayarlar → Simge rozeti açıksa uygulamayı kapatınca simgede yarın tekrarı gelecek sanatçı sayısı görünmeli. Hatırlatma saatinde bildirim gelmeli (iOS Ayarlar → Nora Sanat).
- [ ] (Z2b) **Yüklemeden önce** eski sürümde Ben → Ayarlar → Yedekle ile yedek al (JSON dosyası olarak da kaydet). Yeni sürümü yükleyip aç: ilerleme bir kez Swift'e taşınır. Ben'de işlenen konu sayısı, Çalış'taki tekrar sayısı ve yarım kalan tur aynı olmalı. Hızlı ayarlardan temayı değiştir, uygulamayı kapatıp aç: tema kalmalı. Yedekle → Geri yükle (aynı yedekle) sorunsuz olmalı.
- [ ] (Z3d) Galeri ve Çalış zeminindeki renk süzmesi artık açıkça görünmeli: sol üstte tablonun canlı bir rengi (ör. Elçiler'de kırmızı), sağ altta öbürü. Hâlâ silik ya da fazla ise söyle.
- [ ] (Z3c) Galeri ve Çalış'ın zemini o sayfanın tablosunun iki renginden süzülür (sol üstte biri, sağ altta öbürü): Akımlar'da çarkı çevir, renkler salonla değişir; bir sanatçı, konu ya da başyapıt aç; Çalış'ta bugünün dersinin renkleri. Arama ve koleksiyon son bakılan tablonun renklerinde kalır.
- [ ] (T7) Beş sekme de yerli: Bugün ve Yolculuk da Swift. Widget'tan Çalış'ı aç, birkaç saniye bekle: Bugün'e atlamamalı. Galeri'de bir akımın "Pekiştir"ine dokun: Çalış'ta o akımın turu açılmalı. Yolculuk'ta bir durağın "Derse git"i Çalış'ta dersi açmalı.
- [ ] (T6) Çalış artık yerli sekme: Çalış'a dokun, yerli ekran açılıyor (Bugünün dersi, Çalışma masan, Turlar). Widget'taki tekrar sayısına dokununca da yerli Çalış açılıyor. Bir tur başlat: sekme çubuğu gizleniyor, tur bitince geri geliyor.
- [ ] (C3) Çalış'a geç (T6'dan sonra yerli):
  - Bugünün dersi kartında bir adım halkasına (Gör / Öğren / Ayırt et) dokun: doğrudan o adım açılıyor; alttaki devam satırı da sıradaki adımı açıyor. Ders sayfasındaki adım satırları da.
  - **Gör**: koyu sahne, önce eserin tamamı; "Ayrıntılara bak" ile kamera ayrıntıya kayıp yaklaşıyor (uzak ayrıntıda önce biraz geri çekiliyor), alttaki yazı solup yenisi yükseliyor. "Sıradaki eser"de resim çapraz solarak değişiyor. Ayarlar'da Hareket kapalıyken her şey anında.
  - Gör'ü yarıda bırak, dersi yeniden aç: kaldığın ayrıntıdan açılıyor; site de aynı yeri gösteriyor (`#/pekistir/ders/<akım>/gor`).
  - **Öğren**: büyük eser, madde, "Bu eserde" kutusu, üç küçük eser (dokununca büyük eser değişiyor), Açıklama. Büyük esere dokun: görüntüleyici açılıyor. Altta "Anladım · II. özellik".
  - **Ayırt et**: "Hangisi …?" iki eser; birine dokun: doğru yeşil, yanlış kırmızı çerçeve, altında iki sütun ve dönem metinleri. Cevaptan sonra esere dokununca görüntüleyici.
  - Adım bitince yeşil onay, "Sıradaki adım: …" ve "Derse dön"; üç adım da bitince "Haritaya geç". Ben ve sitedeki ders sayfası aynı ilerlemeyi gösteriyor.
- [ ] (G4b) Bugün henüz yerli değil; Xcode'dan `-yerliSekme bugun -adres "#/"` argümanıyla aç:
  - Aşağı kaydır: kamera her ayrıntıya yaklaşıyor, sağda pirinç noktalar; yürürken sekme çubuğu ve hareket düğmesi kayboluyor, yukarı kaydırınca çubuk geri geliyor.
  - Hayatı'na in: resim bulanıklaşıp koyulaşıyor, üstte tarih ve Ben'in arkasında koyu şerit. Sonda pirinç künye, "Resmi gezdin.", desteli tur kartı, iki karo, Dinle, Başa dön halkası.
  - Telefonu eğ: resim hafifçe kayıyor (Ayarlar'da hareket açıkken, düğmeye basmadan).
- [ ] (Z4q) Simülatörde yeni kurulum: Xcode'da simülatörü seç, önce simülatördeki Nora Sanat'ı sil, sonra ▶. Sekmeler ilerlemesiz (boş) açılıyor, hiçbiri sonsuza kadar "hazırlanıyor…" demiyor. İnternet sorunu varsa hata ve "Yeniden dene" çıkıyor; Bugün'de hatanın altında neyin neden inmediği yazıyor, "Yeniden dene"ye basınca hata kalkıp gösterge dönüyor. Telefondaki uygulamayı silme: ilerlemen onunla gider.
- [ ] (Z4r) Önce Cloudflare'de `atlas.noracloud.ai` bağlanmış olmalı; telefonun Safari'sinde https://atlas.noracloud.ai/data/sanatcilar.json yazılarla açılmalı. Sonra simülatörde Nora Sanat'ı sil, ▶: Bugün günün tablosunu gösteriyor, hata yok.

## Geliştirme

```
NoraSanat.xcodeproj/    Xcode projesi (NoraSanat/ klasörü senkronize: yeni dosyalar kendiliğinden girer)
Config/                 Base.xcconfig, Info.plist (App-Bound Domains), Local.xcconfig (git'e girmez)
NoraSanat/              NoraSanatApp.swift (giriş), WebKabugu.swift (WKWebView çerçevesi),
                        Hatirlatici.swift (bildirim, rozet, sayfaya gitme),
                        Settings.bundle (iOS Ayarlar'daki hatırlatma ayarları)
NoraSanat/Kabuk/        IlerlemeKoprusu.swift (ilerleme dosyası), SayacDeposu.swift (Çalış rozeti, simge rozeti, hatırlatmalar),
                        DEBUG özet ekranı (-ekran ilerleme)
NoraSanatWidget/        "Günün tablosu" widget'ı
Paketler/NoraCekirdek/  Arayüzden bağımsız mantık + testler (Linux'ta: swift test --package-path Paketler/NoraCekirdek)
                        SiteVerisi/: sitenin verisi (indirme, önbellek, sanatçılar, eserler, görsel adresleri)
                        Ilerleme/: ilerleme modeli ve tekrar kuralları (Leitner, geçmiş, seviye, kilit)
Testler/                Kâhinler (Testler/kahin: sitenin kurallarından örnek cevaplar) ve CI betikleri (Testler/ci)
.github/workflows/      Her PR'da: derleme + simülatörde açılış ekran görüntüsü
```
- [ ] (G5) Galeri → **Zaman** (Galeri'nin dördüncü sekmesi): üstte yıl, "n sanatçı hayatta", altında renkli çubuklu cetvel ve pirinç ibre. Cetveli parmakla kaydır ya da bir yere dokun: yıl ve aşağıdaki akım akım liste değişiyor; açık sanatçıya dokununca sanatçı sayfası. Kilitli satırda "Konu n'de açılır".
- [ ] (G5) Yolculuk henüz sitenin. Xcode'da Arguments'a `-yerliSekme yolculuk` ekleyip çalıştır, Yolculuk'a dokun:
  - Harita "buradasın" durağında açılıyor (durak ekranın ortasının biraz altında, altında adı ve "Kolay · 8 soru seni bekliyor"). Sol üstte kurs rozeti, sağ üstte güneş/ay ve kaydırdıkça değişen dönem etiketi.
  - Durakların çevresinde halka ve altında üç yıldız; kilitlilerde kesik halka ve kilit.
  - Açık bir durağa dokun: öğrenci patikadan yürüyor, altta koyu kart açılıyor (kapak, "Dönem · n sanatçı", ad, beyaz düğme, tanışma grupları, Kolay / Orta / Zor, Akım sayfası). Aşağı çekince kapanıyor.
  - Kurs rozetine dokun: "n / 57 konu işlendi", sıradaki konunun Türkçe adı, "k sanatçı açılacak", **İşlendi yap**. Resimdeki saklı bir motife dokun: çerçeveli eser, hikâye, "… sayfası".
  - Kartta "1. grupla tanış" ya da "Kolay'a başla": tanışma ve sorular Çalış'taki turun aynısı. Grup bitince "Grup tamam" ve "2. grupla tanış"; seviye bitince sergi duvarı, madalyon, yıldızlar, skor, salonlar ve "Orta salonuna geç".
- [ ] (Z4c) Dinleyerek bak: süre seçimi yok, 1× / 1,5× / 2× var; sözler arası bekleme kısa mı? 2×'de ses doğal mı (perde değişmeden)? × durum çubuğunun altında mı?
- [ ] (Z3z3) Galeri → Akımlar: şeridi hızlıca kaydır; takılma kalktı mı? Zeminin rengi şerit durunca mı değişiyor?
- [ ] (Z3z2) Galeri → Akımlar: şeridi hızlıca sağa sola, sonra yavaşça kaydır; kartlar parmağı takılmadan izliyor mu? Eğilme, küçülme ve yazının sönmesi eskisi gibi mi?
- [ ] (Z3y) Yolculuk → bir durakta tura başla, soru ekranı (Neon'un "Yön 3 · Geniş Tuval" + "Şık 5 · El Yelpazesi"):
  - Üstte solda cam ×, ortada tek hapta noktalar ve "3 / 8", sağda pirinç "Kolay / Orta / Zor". Eser kırpılmadan ekranın en büyük öğesi; dikey, yatay ve kareye yakın bir eserde bak.
  - Esere dokun: tam ekran büyütme, adı gizli. Görsel açılmazsa eskisi gibi başka eser geliyor.
  - "Bu eser kimin?" solda, "Bilmiyorum" aynı satırın sağında. Altta dört dikey kart yelpaze gibi; kartta yalnız ad, elmas süs, ince pirinç çerçeve. **"Rogier van der Weyden" gibi uzun ad kırpılmadan en çok 2 satırda mı?**
  - Bir kartın üstüne parmağını bastır, kaldırmadan bekle: kart yukarı sıyrılıp düzleşiyor, büyüyor, çerçevesi parlıyor; ötekiler sönüyor; hafif tık titreşimi. Parmağını karttan kaydırıp çekersen seçilmiyor.
  - Bırak: elenen iki kart çekiliyor, doğru ve seçtiğin kart yan yana dönüyor (yeşil "Doğrusu", mercan "Seçtiğin"); doğruysa yalnız doğru kart kalıyor. Doğruda tek, yanlışta çift titreşim. Altta "Doğru" / "Yanlış" ve tek koyu düğme ("Hangi akım?" / "Sonraki"); "Tekrar" yok.
  - **Eser cevaptan önce ve sonra aynı boyda mı?** Kartlar döndükten sonra cevap yaprağı alttan geliyor ve ekran yaprağın başını gösterecek kadar kayıyor (doğru sanatçı, ipucu, "Yan yana bak", Ayrıntılar, Sanatçı). Kayma miktarı rahat mı, yoksa hiç kaymasın mı?
  - Karışık turda "Hangi akım?"a geç: eser yerinde, kartlar çift pirinç çizgili, başlığın yanında "Soru 2 / 2".
  - Ayarlar'da hareketi azalt: sallanma, sıyrılma ve dönüş yok; seçince doğrudan sonuç. Gece ve Gündüz'de (keten karton) bak; küçük telefonda (SE boyu) de sığıyor mu?
- [ ] (Z3z) Galeri → Akımlar akıcılık: şeridi hızlı hızlı sağa sola kaydır, kartlar takılmadan akıyor mu? Kilitli kapaklar hâlâ bulanık ve ortasında kilit mührü var mı? Gece ve Gündüz'de bak.
- [ ] (Z3w) Galeri → Akımlar (Neon'un "Yön 2 · Kemerlerin yayı"):
  - Üstte eskisi gibi "Galeri", arama, kalp ve bölüm sekmeleri; altında ortada büyük kemerli kart, iki yanda komşular küçük ve soluk. Kartın altında dönem sembolüyle yıllar (ör. "1582–1682"), akım adı ve "N / M sanatçı açık" ya da kilit + "Konu N'de açılır".
  - Şeridi parmakla yatay kaydır: kartlar geniş bir yay boyunca hafifçe eğilip alçalıyor, yazı kendi kemeriyle akıyor; bırakınca bir karta oturuyor. Zeminin halesi ve deseni yeni akımın tablosuna yumuşakça geçiyor.
  - "Salona gir" hep aynı yerde (başparmak kovalamıyor); kilitli akımda yerinde "N sanatçı · yakında" hapı. Yan karta dokununca o kart ortaya geliyor; ortadaki açık karta dokununca salon açılıyor.
  - Işık kılavuzu (ince pirinç yay, çentikler, ortada dönem): "‹ önceki" / "sonraki ›" bir akım geçiyor. Kılavuzun ve şeridin üstünden **yukarı-aşağı kaydırınca sayfa takılmadan kayıyor mu?**
  - En alttaki "Bütün akımlar · 28 salon": alttan buzlu cam çekmece açılıyor, dönem dönem gruplar ("a / n açık"), kilitliler soluk ve bulanık kapakla. Bir akıma dokun: çekmece kapanıp şerit o akıma gidiyor.
  - Ayarlar'da hareketi azalt (ya da iOS'ta Hareketi Azalt): kartlar düz ve kaymıyor; yalnız küçülme ve solma kalıyor. Gece ve Gündüz'de bak.
- [ ] (Z3v) Bugün → sağ üstte Ben'in solundaki **paylaş** dairesi (cam, dolu değil):
  - Kapakta dokun: "Günün tablosunu paylaş" yaprağı açılıyor, önce "Kart hazırlanıyor", sonra kartın önizlemesi. Üstte **Hikâye / Gönderi**; Hikâye uzun (9:16), Gönderi daha kısa (4:5).
  - Kartta: tablo kenardan kenara ve altta zemine eriyor, sol üstte "Günün tablosu" hapı, akım (pirinç), eserin Türkçe adı (Bodoni), "sanatçı · yıl", cam not kartında ayrıntının adı ve metni, solda o ayrıntının kare kırpımı (büyüteçli), altta "Sanat Atlası · sanat-atlasi.pages.dev".
  - **Çerçeve doğru yerde mi:** tablonun üstündeki ince çerçeve, not kartındaki kırpımla aynı ayrıntıyı sarmalı (tasarımın HTML'inde kayıyordu).
  - Aşağı kaydırıp 2. ya da 3. ayrıntıdayken paylaş: kartta o ayrıntı (adı, metni, çerçevesi, kırpımı). Kapakta, künyede ya da "Nasıl tanırım?"da ilk ayrıntı.
  - Ayarlar'da Gündüz'e geçip yeniden aç: kart Gündüz renkleriyle (açık zemin, koyu yazı).
  - **Paylaş** → iOS menüsü: Instagram (hikâye), Mesajlar ve "Görüntüyü Kaydet" çalışıyor; dosya adı `nora-sanat-<tarih>.png`, 1080 px genişlik. Uçak modunda da (tablo telefondaysa) kart çıkıyor.
- [ ] (Z3x) Ben → Ayarlar'ın yeni görünüşü (Neon'un "Yön 2 · Kompakt fihrist ve yapışkan bölüm şeridi"):
  - Üstte geri düğmesi, "Ayarlar", sağda sitenin sürümü; altında **Görünüş · Çalışma · Hatırlatma · Çevrimdışı · Yedek · Hakkında · Gelişmiş** şeridi. Aşağı kaydır: şerit tepeye yapışmalı (arkasından içerik geçmemeli), seçili bölümün altındaki pirinç çizgi kaydırdıkça değişmeli. Şeritte bir bölüme dokun: sayfa o gruba kaymalı, başlık şeridin hemen altına gelmeli. Hakkında ve Gelişmiş'e dokununca (sayfanın sonu) dokunduğun seçili kalmalı.
  - Görünüş: üstteki önizleme kartında Arnolfini Portresi. Tema Gece ↔ Gündüz, Gündüz rengi (dokununca açılır; bir renk seçince Gündüz'e geçer), Yazı boyutu Standart ↔ Büyük: kart ve sayfa **anında** değişmeli; sağ üstte "Gece · Standart" / "Lapis · Büyük". Hareket (dokununca açılır) Tam / Sade / Kapalı. Eğim açık ve Hareket Tam iken önizlemedeki tablo yavaşça sağa sola dönmeli.
  - Çalışma: kart sayısı − / + (5–100), Yeni sanatçıyla önce tanış, Titreşim (kapalıyken "Titreşimi dene" gizli), Günün sanatçısı → **Değiştir** (Bugün'de yeni sanatçı).
  - **Hatırlatma (yeni, uygulamanın içinde):** Tekrar hatırlatması aç/kapa ve Saat (dokununca 07:00–23:00 ızgarası; kapalıyken soluk). Saati değiştir, sonra iPhone Ayarlar → Nora Sanat'a bak: aynı saat görünmeli (tersini de dene: oradan değiştirip uygulamaya dön, satır değişmeli). Bildirim o saatte gelmeli (tekrarın varsa). Bildirim izni kapalıysa dipnot iPhone Ayarlar'ın yolunu söylemeli. Simge rozeti eskisi gibi.
  - Çevrimdışı: "En büyük kopyalar", "n / N görsel · x / y GB", yüzde, ince çizgi (süren pirinç, bitince yeşil); İndir / İndirmeyi sürdür, Durdur, Telefondan sil eskisi gibi; altta sitenin açıklaması.
  - Yedek: ekrandaki **tek dolu düğme** "İlerlemeni yedekle" (panoya kopyalar, "Son yedek: bugün" olmalı), "JSON dosyası olarak kaydet". "Yedeği geri yükle" kapalı satır: açınca metin kutusu, Dosyadan seç, Geri yükle (onay sorar).
  - Hakkında: **Yenilikler (yeni)** → alttan yaprak, sitenin sürüm notları (en yeni 1.90.3 başta). Sürüm → **Denetle** ("Güncel: …"). Kaynaklar.
  - Gelişmiş (kapalı): Geliştirici modu (onay sorar), Hata günlüğü (Kopyala / Temizle; bir hata olunca sayısı artmalı), Bildirdiğim görseller, Elle odaklar, Ana ekranın resimleri → Sırayla ortala.
  - Hepsini Gece ve Gündüz'de bak; Büyük yazıda satırlar taşmamalı.
