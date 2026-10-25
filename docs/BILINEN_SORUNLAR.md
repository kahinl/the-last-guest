# BİLİNEN SORUNLAR

Durum: **TAM-PAKET** (`/storage/emulated/0/Ringtones/TAM-PAKET/`) alındıktan sonra güncellendi.
Paketteki `11_AGENT_CEVAPLAR_A-E.md` birkaç eski varsayımı **çürüttü**; aşağıda doğrusu yazılı.

---

## 1. Model dosyaları — 9 eksik model, 1.6 KB stub'larla kapatıldı

`.gitignore` içinde `*.glb` var, bu yüzden GitHub deposu **hiç** `.glb` içermiyor
(100 adet `.glb.import` yan dosyası var ama kaynak yok). Kullanıcının elinde orijinal
arşiv de **yok** — aramak/istemek gereksiz.

**2026-10-25 durumu:** Eksik 9 referansın dosyası artık yerinde, ama içleri gerçek model
değil: tek `PlaceholderBox` düğümlü **1616 baytlık GLB stub'ları**. Amaç sahnenin
yüklenmesini sağlamak; gerçek sanat hâlâ repoda yok.

- 13 ana sahnenin **10'unda `.glb` referansı SIFIR**. Modeller sahne dosyalarına
  `ArrayMesh` **sub-resource olarak gömülü** (`floor1hallWay`: 63 gömülü mesh,
  `.glb` geçişi 0; `kitchen` ve `room3` de aynı). Sahne dosyalarının 20–80 MB
  olmasının sebebi bu. Yani oyun "çoğu sahnede modelsiz" **açılmıyor**.
- Hikâye kritik üç stub çalışma anında gizlenip prosedürel karşılık alıyor:
  `Dream/copper_tea_pot.glb` → `StoryProps` bakır çaydanlık; `Syrine` ve `Boxes`
  (bodrum) → G28 ServiceFloor izleri.
- Kalan altı dekor stub'u (kasetçalar, VHS kasetler, halı, rewinder, room2 lambası)
  sahnede yer tutucu kutu olarak görünebilir; gerçek model bulununca değiştirilecek.

| Stub (9 dosya) | Sahne | Güncel durum |
|---|---|---|
| `devils_roulette_-_syringe.glb` | Basement | `Syrine` gizli; G28 prosedürel izleri |
| `old_paper__cardboard_boxes.glb` | Basement | `Boxes` gizli (G28) |
| `Dream/copper_tea_pot.glb` | dream_HappyKitchen | `teaPUT` gizli; StoryProps çaydanlık |
| `cassette_player.glb` | Basement | Yer tutucu görünür |
| `vhs_tape.glb`, `vhs_tape_rip.glb` | Basement | Yer tutucu görünür (çoklu instance) |
| `carpet (5).glb`, `rewinders_3dst19.glb` | Basement | Yer tutucu görünür |
| `room2/old_glass_ceilling_lamp.glb` | room2 | Yer tutucu görünür |

Gerçek sanat için sıra: (1) itch build'indeki `.pck`'den çıkarmak (GDRE Tools PRoot
Ubuntu'da çalışır), (2) Sketchfab'da birebir isimle aramak (dokular repoda, eşleşmeyi
onlarla doğrula), (3) primitif ikame.

> **91 yetim `.import` dosyasının peşine DÜŞME.** `birthday_love_letter.glb`,
> `psx_style_cassette_tape.glb`, `pistol.glb`, `abandoned_kitchen.glb` vb. hiçbir sahnede
> referanslı değil. G28 için gerekmezler — o mesh'ler `letter1`/kaset düğümlerinin içinde
> gömülü, editörde düğümü kopyalamak mesh'i de taşır.

---

## 2. Objectives sistemi **yok** — G23 atlanıyor

Doğrulandı: orijinal repoda da `Objectives`'in kaynak dosyası yok; autoload UID'si
boşluğa işaret ediyordu. `globalTools/Objectives.tscn` benim yarattığım **84 baytlık stub**:
```
[gd_scene format=3 uid="uid://blncchl6c3ldv"]
[node name="Objectives" type="Node"]
```
Kullanıcıda da gerçek bir hedef HUD tasarımı yok.

**Karar (paket madde E):** G23'teki fallback geçerli — **sadece monolog ipuçlarıyla
(G24/G25) ilerle.** `obj_journal`, `obj_birds`, `obj_tapes`, `obj_room3` anahtarları
`lang.csv`'de zararsızca dursun, **UI'a bağlama**.

> **Stub'ı SİLME** — autoload kırılır. Olduğu gibi bırak.

Sonuç: oyuncuya "3 kuş var, 5 günlük var, 2 kaset var" diyen hiçbir arayüz olmayacak.
Keşif tamamen monolog ipuçlarına kalıyor. Bu bilinçli bir tercih.

---

## 3. Font — Arapça ve Türkçe glif riski

Proje fontları (**Horror Brush**, **Glacial Indifference**) Arapça glif **içermez**.
Arapça seçildiğinde kutular (□) görülebilir.

- Godot 4 `TextServer` RTL şekillendirmeyi **yapar**; sorun yalnızca glif eksikliğidir.
- Çözüm tek hamlede: **Noto Sans** (Türkçe dâhil Latin) + **Noto Sans Arabic** `.ttf`
  dosyalarını projeye ekleyip temada **fallback font** olarak tanımla. Ana korku fontu
  kalır, eksik harfler fallback'ten gelir.
- Test: dil menüsünden Türkçe → `forest_s2` satırındaki **ş / ı / ğ** harfleri;
  Arapça → aynı satırın sağdan sola düzgün bağlanması.

Bu fontlar şu an projede **yok**. Eklenmeleri gerekiyor.

---

## 4. Çeviri tablosu durumu

| Kaynak | Satır | İçerik |
|---|---|---|
| `04_lang.csv` | 93 | 92 temel anahtar, sadece `en` |
| `13_lang_TAM_en_ar.csv` | 109 | 108 anahtar, `keys,en,ar` — **gerçek Arapça** |
| `12_arapca_ceviri.csv` | 109 | 108 anahtar, `anahtar;ar` |
| `15_turkce_ceviri.csv` | 109 | 108 anahtar, `anahtar;tr` — **gerçek Türkçe** |
| `10_lang_EK.csv` | 17 | 16 cila anahtarı, sadece `en` |
| **projedeki `lang.csv`** | 98 | 97 anahtar, `keys,en,ar` — `ar` sütunu `en`'in kopyası |

**Eksik dosya:** `17_ISIM_VE_TURKCE.md` "proje köküne `16_lang_TAM_en_ar_tr.csv` koy"
diyor ama **zip'te `16_*` yok**. `13` + `15`'ten birleştirilerek üretilmesi gerekiyor.

**Hedef tablo:** `keys,en,ar,tr` — **113 anahtar** (108 paket + 5 bende olan).

### Pakette olmayan 5 anahtar (çevirisi istenecek)
```
LOADING   → "LOADING"
P_1       → "PAUSED"
P_2       → "CONTINUE"
P_3       → "MAIN MENU"
P_4       → "QUIT"
```
> Bu beşi ayrıca **kodda hiçbir yerde kullanılmıyor** (grep doğrulandı). Pause menüsü
> ve yükleme ekranı için spekülatif eklenmişlerdi. Zararsızlar; talimat gereği
> `ar`/`tr` sütunlarına şimdilik `en` metni kopyalanacak, **boş bırakılmayacak**.

### Bende olmayan 16 anahtar (paketten eklenecek)
`hint_room3`, `journal_hint_2..5`, `journal_hint_tapes`, `bath_syringe_hint`,
`hint_syringe_missing`, `obj_journal`, `obj_birds`, `obj_tapes`, `obj_room3`,
`epi_1`, `epi_a`, `epi_b`, `epi_3`

### Çeviride bilinçli uyarlama
`monster_word`: duvara kazınmış üç harf İngilizce **T. E. A.**, Arapça **ش. ا. ي.**
(şay = çay), Türkçe **Ç. A. Y.** Üç dilde de çay motifine bağlanıyor — çeviri hatası değil.

Ayrıca `YOU` hitabı Türkçe'de **SEN** olarak uyarlanmış (`SEN: Zihnim bomboş...`).

---

## 5. Seslendirme — tasarım gereği sessiz

**Karar (paket madde D):**
- Yeni 16 anahtarın hepsi + `phone2_1` + `phone_last` **tasarım gereği sessiz**.
  Oyunda YOU iç monologları zaten hiç seslendirilmedi, sadece altyazı. Bunlara ses **arama**.
- Ses olmayınca gerçekten eksik kalan tek grup: **`tape1_1, tape1_2, tape2_1, tape2_2, tape2_3`**
  (ağabeyin araştırma kasetleri — diegetik kayıt).
- Plan: kaset çalar sesi + düşük statik + altyazı (satır başına 4–5 sn).
- ElevenLabs yolu kullanıcıda var ama **bu turda kullanılmayacak**. Akış
  *"ses dosyası varsa çal, yoksa statik+altyazı"* şeklinde kurulacak ki sonra dosya
  bırakmak yeterli olsun.

Onaylanan mevcut dosyalar:
```
assets/House/Floor2/Bedrooms/room2/freesound_community-tape-player-sounds-90780.mp3   kaset çalar
assets/House/Floor2/Bedrooms/room2/fe_da_silva-white-noise-179828.mp3                  white noise
assets/House/Floor2/hallWay/a55b9e2e-...(mp3cut.net).wav                               cry → pitch_scale 0.85
assets/Dream/freesound_community-garden-sunny-day-54490.mp3                            epilog ✅
```

`Sounds/` altındaki 8 mp3 **ikame kopya** — repoda bulunamayan ortam sesleri için
geçici olarak konuldu. Orijinalleri bulunursa değiştirilecek.

---

## 6. Hikâye propları — 30 yer tutucu kutu artık giydiriliyor

G01–G18'de eklenen 30 etkileşimli düğümün görseli başlangıçta 10 cm emissive
`BoxMesh` idi. Artık `StoryProps` autoload'u (`Scripts/story_props.gd`) sahne
değişiminde devreye giriyor:

- `PROPS` tablosundaki düğümün **doğrudan çocuk** `MeshInstance3D`'si gizlenir, yerine
  `StoryProp` altında prosedürel görsel eklenir: günlük, kaset, üç kuş varyantı,
  şırınga kutusu, gazete/tarif/mektup, doz çizelgesi, boy ölçüleri, oyma aletleri.
- Banyoda `syringeBox`/`journal04` için ayrı `StoryPropBathShelf` rafı kurulur.
- Dream'de `teaPUT` gizlenir, bakır çaydanlık eklenir.
- Bodrumdaki `Syrine`/`Boxes` yer tutucuları `basement.gd` (G28) tarafından gizlenir.

Taban `.tscn` dosyaları değişmez; editörde hâlâ kutular görünür, oyun içinde görünmez.
`tools/test_story.tscn` her sahne için "placeholder gizli + StoryProp var" assert eder.
Kalan altı dekor stub'u §1'de listeli.

---

## 7. Koordinatlar — ölçülüp düzeltildi (2026-10-25)

30 düğümün transform'u başta oyun oynanmadan yazılmıştı. Fizik ışınları
(`PhysicsRayQueryParameters3D.intersect_ray`) ve oyun içi ekran görüntüleriyle
doğrulandı; düzeltmeler `StoryProps.POS_FIX` içinde:

| Sahne / düğüm | Yeni konum | Ölçülen yüzey |
|---|---|---|
| bathroom `syringeBox` / `journal04` | (-51.28, 102.86, -47.72) / (-50.95, 102.86, -47.72) | servis rafı |
| kitchen `newspaper` / `recipe` / `journal03` | y=4.095; x=-3.0 / -2.55 / -2.2 | tezgah y=4.085 |
| room2 `tape01` / `tape02` | (-2.3, 0.972, 2.3) / (-1.95, 0.951, 2.3) | yatak 0.945–0.979 |
| Library `journal02` | (-0.83, 4.461, 1.59) | masa y=4.457 |
| room3 `journal05` / `letter3` / `doseChart` | y=1.037 | masa 1.034–1.035 |
| attic `bird2` / `carvingTools` | y=0.015 | zemin 0.0 |
| hallWay `giftBird` | (-15.65, 0.02, 2.25) | koridor zemini |

`storageRoom → woodenBird` / `journal01` (y=5.2) **bilerek dokunulmadı**: ışın zemini
4.09 gösteriyor ama görselde ikisi de çarpışmasız raf/çıkıntı üstünde duruyor.
Dream çaydanlığı da masanın üstünde; dream mutfağında çarpışma yok, görsel doğrulandı.

---

## 8. Altyazı Label yolu doğrulanmadı

`Speech.say(label, key)` Label'ın `text`'ine **anahtarı** yazar; çevirinin görünmesi
Label'ın `auto_translate` ayarına bağlı. Anahtar bulunamazsa **ham anahtar ekranda görünür**
— bu bir hata belirtisidir ve test A'daki ilk madde tam olarak bunu kontrol eder
("forest_s1..s4 cümle olarak görünüyor, anahtar değil").

İki göreli yol oynanarak test edilmedi:
- `Scripts/Phone.gd` → `$"../extraSpeech/line"`
- `Scripts/monster.gd → _line()` → `$"../../../extraSpeech/line"`

**Mantık doğrulaması (paket madde 1):** `cry` kökte (`parent="."`) ve script `$"../cry"`
diyorsa, Phone düğümünün kendisi de kökün **direk çocuğu** olmak zorunda (`../` = kök).
`extraSpeech` köke eklendiği için `$"../extraSpeech/line"` **doğru**.
`monster.gd`'de orijinal kod `$"../../../Player"` kullanıyor ve `Player` kökte — üç `../`
köke çıkıyor demek; `extraSpeech` kökteyse o da doğru.
> Yine de iki sahnede de `grep 'name="extraSpeech"'` ile `parent="."` olduğu doğrulanacak
> ve gerçek oyunda bir kez (telefon 2. olay + `lucid_1`) görünürlük test edilecek.

---

## 9. `.godot/` cache iç içe geçmiş

`cp -r` hedefteki stub klasörün **içine** kopyaladı:
```
.godot/.gdignore          ← benim başarısız import denemelerimden
.godot/editor/            ← stub
.godot/imported/          ← stub, 0 dosya
.godot/.godot/imported/   ← GERÇEK cache, 1.4G, 24 glb-kaynaklı dosya
.godot/.godot/uid_cache.bin  ← 68552 bayt
```
Sonuç: `Main scene's path could not be resolved from UID`, `Error loading custom project
theme 'uid://b531pkflj2f7d'`, `local_path.is_empty()`.

**Çözüm:** `.godot/.godot/*` içeriğini bir üst seviyeye taşı, boş iç klasörü sil.

> ⚠️ **`.godot`'u SİLME** — telefonda uzun reimport demek. Yedek almadan silme.

---

## 10. Godot editörü bu ortamda çöküyor

Godot **4.7.2-stable linux.arm64** indirildi ve çalışıyor, ama **editör / `--import` yolu
çöküyor**: `double free or corruption (out)`, exit 134. **Boş bir projede de** üremiyor,
yani proje hatası değil. `LD_PRELOAD=libjemalloc` ile gerçek hata ortaya çıktı:
`FATAL: Index p_index = 1 is out of bounds (size() = 0)` @ `core/templates/cowdata.h:197`,
"Regenerating editor help cache" sırasında.

Denenen ve **işe yaramayan** yollar: `--headless`, Xvfb + gerçek display + `--editor`,
`--rendering-driver dummy`, `taskset -c 0`, `ulimit -s unlimited`, `MALLOC_CHECK_=0`.

**Çalışan yol:** runtime. Xvfb `:99` + llvmpipe (OpenGL 4.5 Compatibility, Mesa 26.0.8)
projenin `gl_compatibility` renderer'ı için yeterli. Yani oyun **oynanabilir/kaydedilebilir**,
sadece editör açılamıyor.

---

## 11. İki proje kopyası ayrışmış

| Yol | Durum |
|---|---|
| `/root/After-the-threshold` | Git takipli, tüm düzenlemeler burada. `.godot` iç içe (madde 9) |
| `/storage/emulated/0/After-the-threshold` | Android Godot editörünün açtığı kopya; `.godot` + `lang.*.translation` **burada üretildi**. `.git` yok (depodaki 3 pack symlink'i kırıktı) |

`project.godot`'daki `locale/translations` satırı **her iki kopyada da aktif**
(`git diff --stat -- project.godot` boş). `09_AGENT_TALIMAT_CILA.md`'deki "satır yorumda"
tespiti **artık geçerli değil** — doğrulandı.

G21 yine de bitirilmeli: esas kopya ilan edilecek, diğeri `arsiv_YYYY-AA-GG` diye
yeniden adlandırılacak, tarihli zip yedeği alınacak.

---

## 12. Henüz yapılmamış işler

| Konu | Durum |
|---|---|
| `garden_1`, `garden_2`, `epi_1`, `epi_a`, `epi_b`, `epi_3` | `lang.csv`'de yazılı, **hiçbir yere bağlı değil** → G27 |
| `obj_journal`, `obj_birds`, `obj_tapes`, `obj_room3` | Yazılı, **bağlanmayacak** (madde 2 kararı) |
| Günlük zinciri ipuçları (`journal_hint_2..5`, `journal_hint_tapes`) | **Bağlandı** — `StoryHints` 8'li tablo; `tools/test_story.tscn` |
| `hint_room3` (Kat2 koridor yönlendirmesi) | **Bağlandı** — `gift_bird_found` sonrası |
| `bath_syringe_hint`, `hint_syringe_missing` (SON B bulunabilirliği) | **Bağlandı** — `bath_mirror_seen` / `symptom3_done` |
| 30 hikâye prop'unun görseli | **Giydirildi** — `StoryProps` prosedürel görseller (§6) |
| Oyun adı `A Beyhan's story` | **Değiştirilmedi** → `17_ISIM_VE_TURKCE.md` |
| Türkçe 3. dil | **Eklenmedi** → `17_ISIM_VE_TURKCE.md` |
| `16_lang_TAM_en_ar_tr.csv` | Zip'te yok, `13`+`15`'ten üretilecek |
| Windows export / itch build | Export template yok, bu ortamda üretilemez → G32 |
| UE karakter animasyonları | **Beklemede** — asset'ler unversioned, `.usmap` yok; şimdilik prosedürel animasyon (EKLEMELER "Animasyonlar") |
| `L1Scares` düğümü | **Teknik borç** — `level1.tscn`'e elle eklendi; `gen_levels.py` yeniden üretirse kaybolur, üreteçe taşınmalı |

---

## 13. Bilinçli yetim dosyalar

| Dosya | Neden |
|---|---|
| `Scripts/frontkeyPlacing.gd` | G16'da yanlış bayraklar düzeltildi ama hiçbir `.tscn` bunu bir düğüme atamıyor. SON C doğrudan `frontDoor.gd` üzerinden çalışır, anahtar takma adımına ihtiyacı yok |
| `Scripts/doorHandel.gd` | Orijinal depo içeriği; zaten bağlı değildi |
| `globalTools/Objectives.tscn` | Boş stub, **silinmeyecek** (madde 2) |

---

## 14. Sayı tutarsızlığı — ÇÖZÜLDÜ

G00 sırasında "97 anahtar", doğrulamada "98 satır" denmişti. Doğrusu:
**98 satır = 1 başlık + 97 anahtar** (50 orijinal + 47 yeni). Kaynak veri seti 92 anahtardı.
`GameState.gd` = **74 var** (27 orijinal + 47 yeni); docs/README.md'deki "87" yanlış sayıydı, **74 olarak düzeltildi**.

---

## 15. 2026-10-20 seansında bulunan, DÜZELTİLMEYEN kusurlar

Tam liste (performans maddeleri dahil) **`README.md` → "Kalan işler — 2026-10-20 devir
notu"** bölümünde; çünkü bu `docs/` klasörü `.gitignore`'da, yani burada yazanlar
commit'lenmez ve cihaz değişirse kaybolur. Oyunu ilgilendiren kritik dördü burada da duruyor:

1. **`hallWay` → `from_room3` spawn'ının altında 2 m içinde zemin yok** (x=-4.12, z=-2.40).
   Room 3'ten hol'e dönen oyuncu dünyanın dışına düşer. Hol'ün çarpışma zemini o eşikte
   bitiyor; yanındaki `from_room1` (z=-0.94) sağlam. **Bilinen en ciddi açık.**
2. **Paletler çift tonlama yapıyor.** `.res` dosyaları ham `Image` olduğu için
   `albedo_texture` onları reddediyordu ve yüzeyler düz boya gibi render oluyordu;
   tint rengi tek başına taşıyordu. Doku düzeltmesinden (`43e323a`) sonra tint gerçek
   dokunun üstüne çarpılıyor: `P0` zeytin yeşiline kaydı, `P1` çok karanlık.
   `level2` ve `hub` kareleri bu değişimden sonra **hiç değerlendirilemedi**.
3. **Otel spawn'ları kapı gövdelerinin içinde**: `hallWay` `from_room2/from_room1/
   from_library/from_bath/from_attic`, `floor1hallWay` `default1/from_kitchen/from_floor2`.
   Varışta küçük itme üretiyor; her biri için ayrı karar gerekiyor.
4. **`level0` → `from_level1` (x=24, z=24) `l0key` kaidesinin üstünde**; zemin y=0.75,
   marker 1.13 m altında, snap oyuncuyu piramidin üstüne koyuyor.

Yeniden üretmek için:
```
godot --headless --path . tools/probe.tscn -- spawns \
  res://assets/House/Floor2/hallWay/hallWay.tscn res://assets/House/Floor1/floor1hallWay.tscn
```
`<< DURULMAZ` satırları = durulamayan spawn. Bu araç `audit_chain.py`'nin göremediği
**fiziksel** sorunları yakalar; ikisi farklı şeyleri bulur.
