# HIKAYE — "The Last Guest" (Son Misafir)

Son güncelleme: 2026-10-25 (Code Yellow tam entegrasyonu)

## Kısa cevap

Oyun iki katmanlı bir trajedi:

1. **Otel katmanı** — Ağabey, kalıtsal titreme hastalığına çare ararken kendini
   çocukluklarının otelinin servis katına kilitler. Küçük kardeş (oyuncu) fırtınada
   otele sığınır; kapı kendi kendine kilitlenir. Üç son: bırakmak, tutunmak, kaçmak.
2. **Code Yellow katmanı** — Otelin altındaki "uzantı" (Backrooms) bir mülk olarak
   kayıtlıdır. Otel zincirinin **Misafir İlişkileri** birimi, bina içeriden büyümeye
   başlayınca mülkü **CODE YELLOW** ilan eder: personel tahliye edilir, mülk mühürlenir
   ve içeride kalan son kişiye iş teklif eden bir **saha terminali** bırakılır.
   Oyuncu — "son misafir" — bu terminalde altı iş emri alır, ücret kazanır, ekipman
   yükseltir ve nihayetinde **son çalışan** olur.

İki katman aynı soruyu sorar: *Bir şeyi yaşatmak için ne kadar beklersin?*
Ağabey kardeşini bekler, gece portörü ağabeyi bekler, terminal de sırası geleni.

## Kanon (bu sürümde sabitlenen isimler/ilişkiler)

- **İki kardeş**: otelci ailenin iki oğlu. Ağabey = araştırmacı; küçük kardeş = oyuncu.
  Anne (onların annesi) çay ritüelinin kaynağıdır; iki oğluna "uzun boylum" ve
  "küçük olan" diye seslenir.
- **Süre**: ağabey kaybolalı **on yıl**. ("ten years" — attic_3, terminal metni.)
- **Tarih**: 14 Mart (bodrum kodu **0314**); anne ve ağabeyin kayıtlarında dönüm noktası.
- **Tahta kuşlar**: üç kuş — 1) çocukken küçük kardeşe oyulmuş, 2) yarım kalmış,
  3) canavar hâlindeyken oyulmuş. Kapanış: *Same hands. Always the same hands.*
- **Çay**: "Bal en son. Öfkeyle karıştırma. Sevdiğin biriyle iç." Ağabey bunu
  canavarlaşırken bile hatırlar (`monster_word`: T.E.A./Ç.A.Y.).
- **Eşik unutkanlığı** (yeni kural): Backrooms'a maruz kalanlar *ritüelleri* hatırlar,
  *isimleri* unutur. Oyuncunun başlangıçtaki "adım neydi?" hâli budur; ismi misafir
  defterinde geri gelir. Bu kural, eski metindeki "hiçbir şey hatırlamıyorum ama bu
  yeri tanıyorum" çelişkisini kapatır.
- **"İki kardeş" fotoğrafı**: yatak başındaki fotoğraf iki kardeşi birlikte gösterir;
  ikisi de otelci ailenin oğludur. Metin artık bunu açıkça söyler.

## Zorunlu otel akışı (değişmedi)

```
orman → otele giriş (lobi) → fener (resepsiyon arkası)
  → floor2Key → üst katlar → B1 anahtarı (room2_4) → kaset
  → TV flashback → bodrum kodu (0314 = 14 Mart) → servis katı/bodrum açılır
  → koltuk → T1-T4 → rüya → Happy Kitchen → bodrum final modu
  → tabanca → canavar kalkar → 2 vuruş → karartma → menü
```

## Code Yellow katmanı — nasıl çalışır

### Kurgu

- **İlan**: Level 0'da, girişe yakın bir yerde sarı bir iş ilanı (`cy_notice`):
  "MÜLK DUYURUSU — CODE YELLOW. Otel olduğundan uzun. Bunu okuyabiliyorsan
  uzantının içindesin. Merkez odadaki saha terminaline rapor ver. Misafir defterini
  imzalama. — Misafir İlişkileri"
- **Terminal**: Hub'daki kontrol masasının üstünde. Ses tonu düz, prosedür diliyle
  konuşur; oyuncuya sözleşme imzalanana kadar **GUEST (MİSAFİR)**, sonra **OPERATOR
  (OPERATÖR)** der. Mülkün 2015'ten beri tek çalışanı yoktur.
- **Gece portörü (Çalışan B1-07)**: Ağabeyin peşinden servis katına inen, onu bulan
  ve "seviye sessiz kalsın diye" orada kalan kişi. Kayıt cihazı Level 2'de bulunur.
  Kurtarma görevi onun kaydını teslim etmektir; ödülü değil, vedası önemlidir.
- **Ödeme**: Mülk hesabında tutulur; mülkün içindeki tek banka mülkün kendisidir
  (terminal esprisi). Para yalnızca ekipman yükseltmesinde kullanılır.
- **EOD (gün sonu raporu)**: Altı iş emri de teslim edilince terminal mülkü "kapatır".
  Bu son değildir; kapanış epilogu tetikler (`cy_epi`), otel sonları değişmez.
- **Derin kapı**: Her zaman kilitli kalır. "Başka iş emri yok."

### İş emirleri (BP_TaskSystem'den alınan altı tip)

| # | id | Metin | Hedef | Ödül |
|---|---|---|---|---|
| 1 | `camcorders` | Set up three camcorders | 3 kamera yerleştir (L0/L1/L2) | $500 |
| 2 | `photo_entity` | Capture an image of an entity | 1 varlık fotoğrafı | $750 |
| 3 | `photo_objects` | Take three images of strange objects | 3 farklı nesne fotoğrafı | $500 |
| 4 | `data` | Collect 100 Research Data | 10 veri noktası ×10 | $500 |
| 5 | `record` | Record entity for 10 seconds | 10 sn kayıt (pil ile 6 sn) | $1000 |
| 6 | `employee` | Recover Lost Employee | B1-07 kayıt cihazı | $500 |

- Sözleşme kabul edilince gereken araç **geçici olarak zimmetlenir** (fotoğraf makinesi /
  kameralar / RDF tarayıcı), böylece para kazanmadan ekipman kilidi oluşmaz.
- Ekipman mağazası üç yükseltme satar: **Lens** (+%25 fotoğraf değeri),
  **Battery** (kayıt 10→6 sn), **RDF Boost** (+%50 veri).
- Fotoğraf değerleme: mesafe + özne tipi + lens. Varlık fotoğrafları 2× değerdedir;
  aynı nesne tekrar fotoğraflanınca tam ücret ödenmez.
- Görev ilerlemesi HUD'da sağ üstte görünür (yalnız Backrooms sahnelerinde).

### Görevlerin anlatı işlevi

- **Kameralar**: "Uzantı gözlenmediğinde hareket eder." Oyuncu mülkü izlemeye başlar;
  aynı zamanda ağabeyin yıllarca yaptığı şeyi yapar (gözlemek, kayıt tutmak).
- **Fotoğraf/kayıt**: Varlık öldürülmez, *belgelenir*. Otel arc'ındaki "canavarı
  vur / tutun / bırak" üçlemesine dördüncü bir tavır ekler: **tanık olmak**.
- **Veri**: Duvar taramaları. Bilim insanı ağabeyin yöntemi, bürokratik bir iş emrine
  dönüşmüştür.
- **Çalışan kurtarma**: Ağabeyi kurtaramayan (ya da bırakan) oyuncuya, ağabeyin
  yanında kalmayı seçmiş birini geri getirme şansı verir. "Çayı sıcak tut" repliği
  doğrudan `epi_ledger`/`epi_3` ile yankılanır.
- **EOD**: Mülkü kapatmak, kardeşi kapatmak değildir. Defter açık kalır
  (`epi_ledger`), terminal susar (`cy_epi`).

## Sahne eşlemesi (ev → otel)

| Sahne (dosya adı değişmedi) | Ev temalı eski anlam | Otel temalı yeni anlam |
|---|---|---|
| `main.tscn` dış dünya | ormandaki ev | fırtınada ışıkları yanan terk edilmiş otel |
| `floor1hallWay` | giriş holü | **lobi / resepsiyon**; fener resepsiyonun arkasında |
| `kitchen` | mutfak | **personel mutfağı** |
| `storageRoom` | depo | **eşya odası** (hiç geri alınmamış bavullar) |
| `Library` | kütüphane | **okuma salonu** |
| `Bathroom` | banyo | **misafirhane banyosu** |
| `room1/room2/room3` | yatak odaları | **1/2/3 numaralı odalar** |
| `attic` | çatı katı | çatı katı (aynı — personel katı üzeri) |
| `Basement` | bodrum | **servis katı**; `accessCard` = "B1" bodrum anahtarı |
| `level0/1/2/hub` | — | Backrooms uzantısı: sarı → beton → metal → mülk ofisi |

## Sonlar ve epiloglar

| Son | Tetik | Epilog (main_menu) |
|---|---|---|
| `leave` (SON C) | ön kapı + `frontKey` | `epi_1`, `epi_3` — döngü; aynı orman, aynı otel |
| `holdon` (SON B) | şırınga bulundu + canavarla etkileşim | `epi_1`, `garden_1`, `garden_2`, `epi_b` — isimle ölüm |
| `letgo` (SON A) | iki vuruş | `epi_1`, `garden_1`, `garden_2`, `epi_a` — bırakmak |

- `backrooms_survived` yanıyorsa her epiloga `epi_ledger` eklenir.
- **Yeni**: `cy_eod_done` yanıyorsa `epi_ledger`'dan sonra `cy_epi` oynar
  (terminal sustu, mülk uzamayı bıraktı, aşağıda bir çaydanlık hâlâ sıcak).
- `epi_*/garden_*` anahtarları artık `assets/main/main_menu.gd` içindeki `EPILOGUE`
  tablosundan oynatılıyor (eski "kullanılmıyor" notu geçersiz).

## Bu turda metinlerde düzeltilenler (2026-10-25)

1. `forest_s2`: "hiçbir şey hatırlamıyorum / adım neydi" → eşik unutkanlığı kuralına
   uygun: fırtınayı/koşmayı hatırlar, adını unutur.
2. `room1_2`: "İki kardeş" belirsizliği giderildi — fotoğraftaki iki oğlan
   (oyuncu ve ağabeyi) açıkça söylenir. `mom_letter1/2` zaten bu iki oğla sesleniyor.
3. `hub_1`: Hub artık terminalden ve "işletme hâlâ açık sanan" sistemden söz eder.
4. `hub_note_2`: ikinci isim (ağabey) **personel olarak giriş yapmış** olarak bağlandı;
   Code Yellow çalışan kaydı ile misafir defteri aynı sayfada buluşur.
5. Code Yellow için 40+ yeni anahtar (DUYURU, terminal, 6 iş emri, teslim, ekipman,
   B1-07 kaydı, EOD, `cy_epi`) eklendi — bkz. `lang.csv` `cy_*`.
6. `hint_*/obj_*` anahtarları: `obj_*` otel içi opsiyonel hedefler olarak
   Objectives paneline bağlanacak; `hint_*` görev ipuçları bölümünde kullanılacak
   (görev sistemi adımı — bkz. CODEYELLOW_ILERLEME.md).

## Bilinen kozmetik kusurlar (bırakılanlar)

- `Happy_1`'de lobide görülen tahta kuş, `storage_bird`'dan önce rüyada anlatılır;
  sıra uyumsuzluğu orijinalden geliyor.
- Otel sahnelerinde bazı eski node adları hâlâ "house" dilinde (dosya yolları korundu).

## Genişleme akışı (güncel)

```
orman → otel (ana bulmaca) → bodrum → duvar incelir (wall_thin)
  → Level 0 (sarı; duyuru + fotoğraf/veri) → Level 1 (sigortalar) → Level 2 (valf + B1-07)
  → Hub (terminal: 6 iş emri, ekipman, EOD) → EXIT kapısı → otel finali (3 son)
  → epilog (+ backrooms_survived → epi_ledger; + cy_eod_done → cy_epi)
```

Backrooms arc'ı ana bulmaca zincirine dokunmaz; görevler geri dönüş kapılarıyla
(L0↔L1↔L2↔Hub) tamamlanabilir. Tamamı ~25–35 dk ekler.

## Bodrum yerleşimi (G28 — servis katı)

Bodrum artık otelin **servis katı**: kuzeyde karşılaşma alanı (koltuk, kazan,
çamaşırhane), güneyde ise abinin izleri (palet üstünde şilte, kurutma
çarşafları, aile fotoğrafı, çay masası, kilitli kutu, "ÇAY" duvar yazısı,
servis kapısı). İki alanı z≈4.7'deki gerçek bölme duvarı ayırır; batıda geniş
bir koridor, doğuda ise plastik şerit perdeli bir servis geçidi vardır. Doğu
geçidi, ~1 m genişliğindeki oyuncu gövdesinin çay köşesini dolaşıp servis
kapısına ulaşabilmesi için gereklidir. Karşılaşma ve sonlar değişmez; yalnızca
mekân ve izlerin yeri değişir. G28 tamamlandı; ayrıntı ve devir kaydı:
`docs/BODRUM_SERVIS_KATI_DEVIR.md`.
