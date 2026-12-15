// Kaynak: Emre'nin yüklediği Basyapitlar-Claude.zip (Eserler.json; Kaynak.html `chapters`, `lead`, `featured`, `labs`).
// Prototipteki sıfır tabanlı numaralar burada yalnız düzenin yazımı için; uygulama kalıcı katalog anahtarlarıyla çalışır.
// Sitede yok (Z14a).
import Foundation

extension BasyapitSergisi {
    /// Eserler.json: prototipin sıfır tabanlı numarası → kalıcı katalog anahtarı (264)
    static let anahtarlar: [String] = [
        "Q3947103",  // 0 Assisi'li Aziz Franciscus ve Yaşamından Sahneler
        "Q3698260",  // 1 Santa Croce Çarmıhı
        "duccio-di-buoninsegna|Christ's Entry into Jerusalem (Maestà arka yüzü)",  // 2 İsa'nın Kudüs'e Girişi
        "Q3873247",  // 3 Meryem'in Doğumu
        "Q979440",  // 4 Aziz Maxima ve Aziz Ansanus ile Müjde (Triptik)
        "Q2067212",  // 5 Ağıt
        "Q2016193",  // 6 Ognissanti Madonnası (Tahtta Meryem)
        "Q5856992",  // 7 Şubat
        "Q211062",  // 8 Berry Dükü'nün Çok Zengin Saatleri: Zodyak İnsanı
        "Q1055117",  // 9 Müneccimlerin Tapınması
        "Q1759631",  // 10 Vergi Parası
        "domenico-di-michelino|Dante'yi Divine Comedy ile gösteren resim",  // 11 Dante'yi İlahi Komedya ile Gösteren Resim
        "Q546297",  // 12 Ölü İsa (Cristo morto)
        "Q2378534",  // 13 Meryem'e Müjde
        "Q2620028",  // 14 İsa'nın Anahtarları Petrus'a Vermesi
        "Q151047",  // 15 Venüs'ün Doğuşu
        "Q1212920",  // 16 İsa'nın Kırbaçlanması
        "Q1755464",  // 17 Şövalye, Ölüm ve Şeytan
        "Q748518",  // 18 Gergedan
        "Q285392",  // 19 Mérode Triptiği
        "Q220859",  // 20 Arnolfini Portresi (Arnolfini Portrait)
        "Q2409245",  // 21 Genç Bir Kızın Portresi
        "Q2892964",  // 22 Tefeci ve Karısı
        "Q27978197",  // 23 Üç Çağ ve Ölüm
        "Q3605055",  // 24 Âdem ile Havva
        "Q1212937",  // 25 Elçiler (The Ambassadors)
        "hieronymus-bosch|Garden of Earthly Delights",  // 26 Dünyevi Zevkler Bahçesi (The Garden of Earthly Delights)
        "Q500985",  // 27 Karda Avcılar
        "Q128910",  // 28 Son Akşam Yemeği
        "Q12418",  // 29 Mona Lisa
        "Q500242",  // 30 Âdem'in Yaratılışı
        "Q3697588",  // 31 Sütundaki İsa
        "Q186953",  // 32 Atina Okulu (La scuola di Atene)
        "Q700834",  // 33 Jüpiter ve Io
        "Q18579333",  // 34 Paris'in Hükmü
        "Q727875",  // 35 Urbino Venüsü (Venus of Urbino)
        "Q2472983",  // 36 Son Akşam Yemeği
        "Q185255",  // 37 Kana'da Düğün
        "Q500812",  // 38 Uyuyan Venüs
        "Q15008032",  // 39 Tanrıların Şöleni
        "Q18572249",  // 40 Aziz Thomas'ın Şüphesi
        "Q3705703",  // 41 Çarmıhtan İndiriliş
        "Q23008305",  // 42 Satranç Oynayan Sanatçının Kız Kardeşlerinin Portresi
        "Q140161127",  // 43 Çarmıhtan İndiriliş
        "Q1430990",  // 44 Bir Alegori (Venüs, Aşk Tanrısı, Zaman ve Akılsızlık)
        "Q867403",  // 45 Uzun Boyunlu Meryem
        "Q94802",  // 46 Orgaz Kontu'nun Gömülmesi (El entierro del conde de Orgaz)
        "Q1863885",  // 47 Musa, Yitro'nun Kızlarını Savunurken
        "Q19966572",  // 48 Aşk Sahnesi
        "Q2467082",  // 49 Meryem'in Elizabet'i Ziyareti
        "Q3998957",  // 50 Farnese Tavanı – Tanrıların Aşkları: Bakkhus ve Ariadne'nin Zaferi
        "Q318947",  // 51 Emmaus'ta Akşam Yemeği
        "Q969377",  // 52 Aziz Matta'nın Çağrılışı
        "Q63341",  // 53 Pezevenk Kadın
        "Q3769169",  // 54 Holofernes'in Kafasını Kesen Judith
        "Q2247406",  // 55 Holofernes'i Öldüren Judith (Napoli)
        "Q20176925",  // 56 Lavta Çalan
        "Q2052008",  // 57 Yakup'un Rüyası
        "Q1897389",  // 58 Aracı Kadın
        "Q1240092",  // 59 Papa X. Innocentius'un Portresi
        "Q208758",  // 60 Nedimeler (Las Meninas)
        "Q4693305",  // 61 Tanrı'nın Kuzusu (Agnus Dei)
        "Q2653851",  // 62 Çarmıhın Dikilişi
        "Q3998985",  // 63 I. Charles'ın Üç Pozisyonda Portresi
        "Q3614563",  // 64 Eros ve Psykhe
        "Q512755",  // 65 Müsrif Oğulun Dönüşü
        "Q219831",  // 66 Gece Devriyesi
        "Q167605",  // 67 Süt Boşaltan Kadın
        "Q185372",  // 68 İnci Küpeli Kız
        "Q764831",  // 69 Aziz Nicholas Yortusu
        "Q650635",  // 70 Neşeli İçici
        "Q2881603",  // 71 Wijk bij Duurstede'deki Yel Değirmeni
        "Q3399440",  // 72 XIV. Louis'nin Portresi
        "Q27097122",  // 73 İskender'in Babil'e Girişi
        "Q1140358",  // 74 Arkadya'da Ben de Varım (Et in Arcadia ego)
        "Q970808",  // 75 Mısır'a Kaçış
        "Q7731855",  // 76 Saba Melikesi'nin Gemiye Binişi
        "Q3909309",  // 77 Aziz Ursula'nın Gemiye Binişi ile Liman Manzarası
        "Q19863024",  // 78 Banyosunda Batşeba
        "Q20087469",  // 79 Talih Alegorisi
        "Q3947947",  // 80 Aziz Sebastian
        "Q3967207",  // 81 Meryem'in Evliliği
        "Q20087509",  // 82 Diana ve Endymion
        "Q531329",  // 83 Kythera Adası'na Yolculuk (Pèlerinage à l'île de Cythère)
        "Q1131176",  // 84 Sarışın Odalık (Louise O'Murphy)
        "Q3556817",  // 85 Banyodan Çıkan Diana
        "Q2629559",  // 86 Salıncak (L'Escarpolette)
        "Q18167078",  // 87 Kleopatra'nın Ziyafeti
        "Q3212142",  // 88 Vatoz
        "Q4388208",  // 89 Kırık Testi
        "william-hogarth|Gin Lane",  // 90 Cin Sokağı
        "Q604761",  // 91 Mavi Çocuk
        "Q956541",  // 92 General Wolfe'un Ölümü
        "angelica-kauffman|Cornelia, Mother of the Gracchi (slaytta: Cornelia Pointing to Her Children as Her Treasures)",  // 93 Gracchusların Annesi Kornelia
        "Q5703908",  // 94 Theseus Tarafından Terk Edilen Ariadne
        "Q28797801",  // 95 Horas Kardeşlerin Yemini (Le Serment des Horaces)
        "Q1752990",  // 96 Sokrates'in Ölümü
        "Q3937621",  // 97 Marie Antoinette ve Çocukları
        "Q2324840",  // 98 Günlerin Atası
        "Q311243",  // 99 Sis Denizi Üzerinde Gezgin (Der Wanderer über dem Nebelmeer)
        "Q2317837",  // 100 Kabus (The Nightmare)
        "Q2366825",  // 101 Saman Arabası
        "Q29530",  // 102 Halka Yol Gösteren Özgürlük
        "Q1091086",  // 103 3 Mayıs 1808 (El tres de mayo de 1808)
        "Q212616",  // 104 Medusa'nın Salı (Le Radeau de la Méduse)
        "Q219344",  // 105 Köle Gemisi (The Slave Ship)
        "Q1065493",  // 106 Ophelia
        "Q1757920",  // 107 Dünyanın Işığı
        "Q977777",  // 108 Proserpina
        "Q1978815",  // 109 Büyük Odalık (La Grande Odalisque)
        "Q3224275",  // 110 Köle Pazarı
        "Q1283024",  // 111 Venüs'ün Doğuşu
        "Q1212861",  // 112 Venüs'ün Doğuşu (Cabanel)
        "Q3228340",  // 113 Üçüncü Mevki Vagon
        "Q540488",  // 114 Ornans'ta Cenaze
        "Q334138",  // 115 Dünyanın Kökeni (L'Origine du monde)
        "Q1368055",  // 116 Başak Toplayanlar (Des glaneuses)
        "Q24283",  // 117 Narni Köprüsü
        "Q1452762",  // 118 Paris Sokağı, Yağmurlu Hava (Rue de Paris, temps de pluie)
        "Q1245354",  // 119 Folies-Bergère'de Bir Bar (Un Bar aux Folies-Bergère)
        "Q152509",  // 120 Çimenler Üzerinde Öğle Yemeği (Le Déjeuner sur l'herbe)
        "Q3821820",  // 121 Bale Dersi
        "Q1239950",  // 122 Absent İçenler (L'Absinthe)
        "Q3640080",  // 123 Mavi Koltukta Küçük Kız
        "Q5966403",  // 124 Beşik
        "Q328523",  // 125 İzlenim, Gün Doğumu (Impression, soleil levant)
        "Q683274",  // 126 Moulin de la Galette'de Balo (Bal du moulin de la Galette)
        "Q5826309",  // 127 Shin-Ōhashi Köprüsü ve Atake'de Ani Sağanak
        "Q243248",  // 128 Tōkaidō'nun Elli Üç Durağı: Hara, Sabah Fuji'si
        "Q227494",  // 129 Fuji Dağı'nın 36 Manzarası
        "Q252485",  // 130 Kanagawa Açıklarında Büyük Dalga (Kanagawa oki nami ura)
        "Q17277950",  // 131 Kâğıt Oynayanlar (Les Joueurs de cartes)
        "Q1090837",  // 132 Asnières'de Yıkananlar
        "Q1044742",  // 133 Grande Jatte Adası'nda Bir Pazar Öğleden Sonrası
        "Q45585",  // 134 Yıldızlı Gece
        "Q17026577",  // 135 Moulin Rouge: La Goulue
        "Q890678",  // 136 Nereden Geliyoruz? Neyiz? Nereye Gidiyoruz?
        "Q3793426",  // 137 Kiklop
        "Q669994",  // 138 Ölüler Adası
        "Q293990",  // 139 Oidipus ile Sfenks
        "Q56377683",  // 140 Tatlı Manzara (Doux pays)
        "Q19820268",  // 141 Çölde Mecdelli Meryem
        "Q698487",  // 142 Öpücük (Der Kuss)
        "Q471379",  // 143 Çığlık (The Scream)
        "Q3476580",  // 144 Berlin Sokak Sahnesi
        "Q2990634",  // 145 Kompozisyon VII
        "Q1197647",  // 146 Mavi Atlar Kulesi (Der Turm der blauen Pferde)
        "Q175036",  // 147 Guernica
        "hannah-hoch|Cut with the Kitchen Knife Through the Beer-Belly of the Weimar Republic",  // 148 Weimar Cumhuriyeti'nin Bira Göbeğini Mutfak Bıçağıyla Kesmek
        "Q114143498",  // 149 Boyun Eğiş
        "Q20527532",  // 150 Manzara (Fovist Manzara)
        "salvador-dali|The Persistence of Memory",  // 151 Belleğin Azmi (The Persistence of Memory)
        "Q1061035",  // 152 İmgelerin İhaneti (La trahison des images)
        "francis-bacon|Three Studies for Figures at the Base of a Crucifixion",  // 153 Çarmıha Geriliş'in Dibindeki Figürler İçin Üç Çalışma (Three Studies for Figures at the Base of a Crucifixion)
        "Q567861",  // 154 Son Yargı
        "Q1892745",  // 155 Dünyanın Kurtarıcısı (Salvator Mundi)
        "Q269342",  // 156 Kayalıklar Meryemi
        "Q636537",  // 157 Marat'nın Ölümü
        "Q563727",  // 158 Meryem, Bebek İsa ve Azize Anna
        "Q533619",  // 159 Felemenk Atasözleri
        "Q328079",  // 160 Sistina Madonnası
        "Q1231009",  // 161 Napolyon'un Taç Giyme Töreni
        "Q59201",  // 162 Napolyon Alpleri Geçerken
        "Q2470123",  // 163 Yudit Holofernes'in Başını Keserken
        "Q500951",  // 164 Sarı İsa
        "Q1362177",  // 165 Melencolia I
        "Q275349",  // 166 Aynadaki Venüs (Rokeby Venüs'ü)
        "Q568847",  // 167 Çarmıhtan İndiriliş
        "Q2344505",  // 168 Saka Kuşlu Meryem
        "Q2293905",  // 169 Medusa
        "Q2246489",  // 170 Celile Denizi'ndeki Fırtına
        "Q2293953",  // 171 Venüs ve Mars
        "Q2273517",  // 172 Aziz Pavlus'un Din Değiştirmesi
        "Q1167932",  // 173 Belşazzar'ın Ziyafeti
        "Q1217288",  // 174 Aziz Antonius'un Sınanması
        "Q2354251",  // 175 Dante'nin Kayığı
        "Q2324643",  // 176 Judith I
        "Q776175",  // 177 Hasat Zamanı
        "Q254923",  // 178 Alba Meryemi
        "Q2294441",  // 179 Danae
        "Q2480921",  // 180 Kanon Joris van der Paele'li Meryem
        "Q2046100",  // 181 Flora
        "Q1206860",  // 182 Bacchus ve Ariadne
        "Q351300",  // 183 Âdem ile Havva
        "Q2528177",  // 184 Diana ve Aktaion
        "Q2265370",  // 185 San Romano Muharebesi
        "Q488825",  // 186 Müneccimlerin Tapınması
        "Q829270",  // 187 Dört Havari
        "Q1220013",  // 188 Beşinci Mührün Açılışı
        "Q2632688",  // 189 İsa'nın Vaftiz Edilişi
        "Q2268524",  // 190 Üç Güzeller
        "Q2665048",  // 191 Dante ve Vergilius Cehennemde
        "Q680128",  // 192 İsa'nın Çarmıhı Taşıması
        "Q1764395",  // 193 Vaaz Sonrası Görüntü
        "Q1169199",  // 194 Son Yargı (Beaune Altar Arkalığı)
        "Q2712679",  // 195 Beata Beatrix
        "Q1282840",  // 196 I. Napolyon İmparatorluk Tahtında
        "Q1527541",  // 197 İsa'nın Doğuşu
        "Q2667782",  // 198 Çarmıhtan İndiriliş
        "Q2528477",  // 199 Cadı Ayini
        "Q5962062",  // 200 Şafak
        "Q3829156",  // 201 Kadının Üç Çağı
        "Q3978277",  // 202 Susanna ve Yaşlılar
        "Q960157",  // 203 Ana Babasının Evinde İsa
        "Q698254",  // 204 Sürünün Geri Dönüşü
        "Q2273890",  // 205 Kölenin Mucizesi
        "Q927449",  // 206 Marta ile Meryem'in Evindeki İsa
        "Q2594673",  // 207 Şimşon ve Dalila
        "Q4310527",  // 208 Mezardaki Ölü İsa
        "Q2537695",  // 209 Yudit
        "Q3978274",  // 210 Susanna ve İhtiyarlar
        "Q1213160",  // 211 Defin Töreni
        "Q939962",  // 212 Kartal Tarafından Kaçırılan Ganymedes
        "Q3039856",  // 213 Okuyan Mecdelli Meryem
        "Q743643",  // 214 Marangoz Yusuf
        "Q2327759",  // 215 Aziz Antonius'un Azabı
        "Q377810",  // 216 Altın Buzağıya Tapınma
        "Q2274267",  // 217 Samanyolu'nun Kökeni
        "Q3202169",  // 218 Homeros'un Apoteozu
        "Q369810",  // 219 İlk Yas
        "Q3884945",  // 220 Bahçede Acı Çekme
        "Q974674",  // 221 Mistik Doğum
        "Q32234",  // 222 Diana ve Nimfleri
        "Q2504917",  // 223 Yeşil İsa
        "Q3224308",  // 224 Meryem'in Evliliği
        "Q3947115",  // 225 Çölde Aziz Franciscus
        "Q6119366",  // 226 Aziz Martin ve Dilenci
        "Q2528741",  // 227 Çarmıha Gerilmiş İsa
        "Q3387944",  // 228 Pierrot
        "Q5916308",  // 229 Lekesiz Gebelik
        "Q3027255",  // 230 Dido Kartaca'yı İnşa Ederken
        "Q822535",  // 231 Isabella
        "Q1114913",  // 232 Çobanların Tapınması
        "Q2980775",  // 233 Ölüm Mahkûmları Üzerinde Zehirleri Deneyen Kleopatra
        "Q959537",  // 234 Meryem'in Ölümü
        "Q3605563",  // 235 Çobanların Tapınması
        "Q1988152",  // 236 Venüs ve Adonis
        "Q3221342",  // 237 İsa'nın Çarmıha Gerilişi
        "Q2734881",  // 238 Meryem'e Müjde
        "Q3211055",  // 239 İsa'nın Doğuşu
        "Q771210",  // 240 Meryem'in Göğe Alınışı (Parma Katedrali Kubbesi)
        "Q3705718",  // 241 Çarmıhtan İndiriliş
        "Q3531531",  // 242 Müneccimlerin Tapınması
        "Q3797771",  // 243 Meryem'in Taç Giymesi
        "Q1131110",  // 244 Zeytin Bahçesi'nde Acı Çekme
        "Q7733345",  // 245 Darius'un Ailesi İskender'in Huzurunda
        "Q3210251",  // 246 Tövbekâr Mecdelli Meryem
        "Q2273943",  // 247 Müneccimlerin Tapınması
        "Q27096409",  // 248 Sabin Kadınlarının Kaçırılması
        "Q68496636",  // 249 İsa'nın Alaya Alınışı
        "Q9372005",  // 250 Venüs ve Mars
        "Q4198276",  // 251 Isabella ve Fesleğen Saksısı
        "Q3818663",  // 252 Beliriş
        "Q379906",  // 253 Falcı
        "Q3224378",  // 254 Masumların Katliamı
        "Q5818528",  // 255 Oidipus ve Sfenks
        "Q3088614",  // 256 Şaşıran Perikızı
        "Q2376881",  // 257 Cortona Müjdesi
        "Q368788",  // 258 Pietà
        "Q3910903",  // 259 Tapınakta Sunuluş
        "Q3275305",  // 260 Aziz Hieronymus'un Görümü
        "Q1996932",  // 261 Milvius Köprüsü Savaşı
        "Q3701418",  // 262 Danae
        "Q22329907",  // 263 Danae
    ]

    /// Prototip numarası → anahtar
    static func k(_ n: Int...) -> [String] { n.map { anahtarlar[$0] } }

    /// `chapters`: 42 tematik bölüm (Karşılaşmalar 07–48): başlık, motif, eserler, ipucu
    public static let bolumler: [SergiBolumu] = [
        .init(baslik: "Dalgadan doğan", motif: .deniz, eserler: k(15, 111, 112), not: "Üç Venüs’ün kıyıya yaklaşırken aldığı duruşları karşılaştır."),
        .init(baslik: "Saklı işaretler", motif: .yildiz, eserler: k(25, 165, 17, 18, 8), not: "Küre, cetvel ve yıldızlar. Ressamlar yaşadıkları dünyayı nasıl ölçüyordu?"),
        .init(baslik: "Yılın renkleri", motif: .yaprak, eserler: k(27, 7, 177, 116, 204, 101), not: "Karın gölgesinden sarı buğdaya, mevsimin değişimini izle."),
        .init(baslik: "Fuji’ye doğru", motif: .dalga, eserler: k(129, 128, 117), not: "Yolların kıvrımı bakışını manzaranın neresine götürüyor?"),
        .init(baslik: "Bir pazar günü", motif: .gunes, eserler: k(133, 132, 120, 123, 124), not: "Kalabalık bir kıyıdan evin sessizliğine geç."),
        .init(baslik: "Masanın iki yanı", motif: .elmas, eserler: k(42, 131, 22, 253, 122, 119), not: "Ellerin konumu oyunun ya da konuşmanın gidişini nasıl ele veriyor?"),
        .init(baslik: "Gündelik sesler", motif: .kemer, eserler: k(67, 56, 69, 70, 53, 58, 113, 88), not: "Süt dökülürken çıkan ince sesi ve lavtanın tellerini hayal et."),
        .init(baslik: "Bahçe kapısı", motif: .yaprak, eserler: k(86, 83, 89, 84, 85, 228), not: "Ağaçların arasındaki ışık sahneyi nasıl değiştiriyor?"),
        .init(baslik: "Şehrin yüzleri", motif: .elmas, eserler: k(135, 144, 90, 159, 114), not: "Kalabalığı bir uçtan ötekine tara. Yolunu ilk kim kesiyor?"),
        .init(baslik: "Resmin kuralları", motif: .yildiz, eserler: k(145, 146, 148, 149, 150, 152), not: "Bir at, bir pipo, bir gazete parçası. Tanıdık biçimler nerede dağılıyor?"),
        .init(baslik: "Rüyadan uyanırken", motif: .ay, eserler: k(151, 100, 137, 138, 199, 252), not: "Gerçek bir manzarayı rüyaya dönüştüren ilk ayrıntıyı bul."),
        .init(baslik: "Denizin gücü", motif: .dalga, eserler: k(104, 105, 170, 71, 77), not: "Ufuk çizgisini bul. Dalga yükseldikçe ne kadarı görünür kalıyor?"),
        .init(baslik: "İsyan ve tanıklık", motif: .elmas, eserler: k(147, 103, 102, 157, 233, 92), not: "Işık, çatışmanın hangi tarafına düşüyor?"),
        .init(baslik: "İktidarın sahnesi", motif: .kemer, eserler: k(66, 161, 162, 196, 72, 97, 63, 59, 91), not: "Kumaşların, tahtların ve bakışların kurduğu hiyerarşiyi izle."),
        .init(baslik: "Tarihe geçen an", motif: .gunes, eserler: k(185, 261, 245, 73, 248, 95, 96, 93, 87), not: "Bir tarih resminde anlatının düğümlendiği eli ara."),
        .init(baslik: "Düşünce ve şiir", motif: .kemer, eserler: k(218, 11, 175, 191, 74), not: "Şairleri ve düşünürleri, çevrelerindeki simgelerden tanıyabilir misin?"),
        .init(baslik: "Işığın şehri", motif: .dalga, eserler: k(76, 230, 75, 140), not: "Mimari, güneşi ve gölgeyi nasıl çerçeveliyor?"),
        .init(baslik: "Geçen zaman", motif: .ay, eserler: k(136, 21, 23, 201, 79, 195, 108, 231, 251), not: "Bir portrede geçen zamanı anlatan ayrıntı bazen tek bir çiçektir."),
        .init(baslik: "Bir bakışın bedeli", motif: .yaprak, eserler: k(202, 210, 184, 222, 256, 78), not: "Resmin içindeki bakışları izle. Kim görüyor, kim görülüyor?"),
        .init(baslik: "Venüs’ün odası", motif: .deniz, eserler: k(35, 38, 166, 109, 110, 115), not: "Yatağın, perdenin ve pencerenin yerini karşılaştır."),
        .init(baslik: "Aşk ve savaş", motif: .elmas, eserler: k(171, 250, 236, 48, 44, 64, 207), not: "Yan yana duran figürlerin elleri aynı hikâyeyi mi anlatıyor?"),
        .init(baslik: "Altın yağmuru", motif: .gunes, eserler: k(179, 262, 263, 33, 212, 217), not: "Danae’nin üç yorumunda ışığın geldiği yere bak."),
        .init(baslik: "Tanrıların şöleni", motif: .yaprak, eserler: k(39, 50, 182, 94, 82, 34, 190, 181, 200), not: "Mitolojik kişileri giysilerinden, eşlikçilerinden ve çiçeklerden tanı."),
        .init(baslik: "Canavarın gözleri", motif: .ay, eserler: k(169, 139, 255), not: "Bir yüzün ifadesi ne zaman tehditkâr olur?"),
        .init(baslik: "Yudit’in kararı", motif: .elmas, eserler: k(54, 55, 163, 176, 209), not: "Aynı öykünün hangi anı seçilmiş? Yudit’in yüzüne bak."),
        .init(baslik: "Başlangıç", motif: .yildiz, eserler: k(30, 24, 183, 26, 98, 219), not: "Yaratılış sahnelerinde iki beden arasındaki mesafeyi incele."),
        .init(baslik: "Eski anlatılar", motif: .kemer, eserler: k(47, 57, 173, 216, 65), not: "Rüya, uyarı ve bağışlanma bir resme nasıl sığar?"),
        .init(baslik: "Haberci", motif: .yaprak, eserler: k(4, 13, 19, 238, 257, 49), not: "Meleğin yaklaşmasıyla odadaki boşluk nasıl değişiyor?"),
        .init(baslik: "Meryem’in yaşamı", motif: .kemer, eserler: k(3, 81, 224, 229, 234, 240, 243), not: "Basamakları, açık kapıları ve yukarı çevrilen yüzleri izle."),
        .init(baslik: "Anne ve çocuk", motif: .deniz, eserler: k(6, 45, 156, 158, 160, 168, 178, 180), not: "Anneyle çocuğun bakışlarının buluştuğu noktayı ara."),
        .init(baslik: "Kutsal gece", motif: .yildiz, eserler: k(197, 221, 239, 232, 235, 259), not: "Bu sahnelerde ışığın kaynağı gökyüzü mü, bebek mi?"),
        .init(baslik: "Uzaklardan gelenler", motif: .gunes, eserler: k(9, 186, 242, 247), not: "Hediyelerin etrafında biriken kalabalığın nasıl sıralandığını gör."),
        .init(baslik: "Atölyenin sessizliği", motif: .yaprak, eserler: k(203, 214, 213, 246, 260, 206), not: "Kitaplar, aletler ve ışık figürlerin uğraşını nasıl anlatıyor?"),
        .init(baslik: "Çağrı", motif: .dalga, eserler: k(189, 52, 10, 14, 2, 187, 172), not: "Hareketi başlatan eli ve ona karşılık veren bakışları bul."),
        .init(baslik: "Sofrada", motif: .kemer, eserler: k(37, 36, 51), not: "Masanın yönü seni sahneye yaklaştırıyor mu?"),
        .init(baslik: "Bahçeden mahkemeye", motif: .ay, eserler: k(220, 244, 31, 16, 249), not: "Karanlık ve mimari, yalnız kalan figürü nasıl ayırıyor?"),
        .init(baslik: "Çarmıh", motif: .elmas, eserler: k(1, 62, 192, 227, 237, 164, 223), not: "Çapraz ve dik çizgilerin sahneye kattığı gerilimi karşılaştır."),
        .init(baslik: "İndiriliş", motif: .deniz, eserler: k(41, 43, 167, 198, 241), not: "Ağırlığı omuzlayan figürlerin kollarını takip et."),
        .init(baslik: "Yasın renkleri", motif: .ay, eserler: k(5, 12, 208, 211, 258, 61, 153), not: "Aynı kayıp, farklı yüzyıllarda nasıl resmedildi?"),
        .init(baslik: "İnanç ve kuşku", motif: .yildiz, eserler: k(40, 107, 155, 193, 205, 226, 46), not: "Bir dokunuşun ya da ışık huzmesinin taşıdığı anlamı ara."),
        .init(baslik: "Çölde ve kentte", motif: .yaprak, eserler: k(0, 225, 141, 174, 215, 80), not: "Kalabalıkla yalnızlık arasında, azizlerin çevresindeki dünyaya bak."),
        .init(baslik: "Son sahne", motif: .gunes, eserler: k(154, 194, 188, 254), not: "Bakışını aşağıdan yukarı taşı. Sahnenin ağırlık merkezi nerede?"),
    ]
    /// `render()` içindeki ilk on bir blok (Karşılaşmalar 01–06 ve aradaki tekil eserler)
    public static let kurulu: [SergiSatiri] = [
        .init(stil: .intro, eserler: k(29, 68), baslik: "İki bakış", numara: "Karşılaşmalar 01"),
        .init(stil: .wide, eserler: k(28), not: "Masanın kenarlarını ve tavan çizgilerini takip et. Bu çizgiler nerede buluşuyor?"),
        .init(stil: .night, eserler: k(143, 134), baslik: "Geceye doğru", numara: "Karşılaşmalar 02"),
        .init(stil: .print, eserler: k(130)),
        .init(stil: .wood, eserler: k(99, 106), baslik: "Doğanın içinde", numara: "Karşılaşmalar 03",
              not: "Gezgin sisin üzerinde duruyor. Ophelia ise suyun içinde, çiçeklerin arasında kayboluyor."),
        .init(stil: .sun, eserler: k(125)),
        .init(stil: .mirror, eserler: k(20, 60), baslik: "Yansımalar", numara: "Karşılaşmalar 04",
              not: "İki odanın da arka duvarında bir ayna var. İçeride kimlerin olduğunu fark ettin mi?"),
        .init(stil: .bridge, eserler: k(127, 118), baslik: "Yağmur altında", numara: "Karşılaşmalar 05",
              not: "Edo’da yağmuru ince çizgilerde, Paris’te ıslak kaldırımın yansımasında görebilirsin."),
        .init(stil: .dance, eserler: k(121, 126), baslik: "Dansın iki hâli", numara: "Karşılaşmalar 06"),
        .init(stil: .gold, eserler: k(142), not: "Klimt’in altın desenlerine yaklaş. Bir giyside köşeli parçalar, diğerinde renkli halkalar var."),
        .init(stil: .arch, eserler: k(32), not: "Kemerlerin iç içe geçtiği yerde, ortadaki iki filozofun ellerine bak."),
    ]

    /// `featured`: öne çıkan beş eser (Elçiler, Büyük Dalga, Yıldızlı Gece, Ophelia, Atina Okulu)
    public static let oneCikanAnahtarlari: [String] = k(25, 130, 134, 106, 32)

    /// `#jump` seçenekleri (kurulu bölümler): ad ve hedef blok
    public static let kuruluAtlamalar: [(ad: String, hedef: String)] = [
        ("İki bakış", "intro"), ("Geceye doğru", "night"), ("Büyük Dalga", "print"), ("Doğanın içinde", "wood"),
        ("İzlenim, Gün Doğumu", "sun"), ("Yansımalar", "mirror"), ("Yağmur altında", "bridge"),
        ("Dansın iki hâli", "dance"), ("Öpücük", "gold"), ("Atina Okulu", "arch"),
    ]
}
