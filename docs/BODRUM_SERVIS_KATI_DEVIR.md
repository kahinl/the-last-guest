# Bodrum Servis Katı (G28) — Devir Notu

**Tarih:** 2026-10-25
**Durum:** G28 TAMAM (oturum 5). 2026-10-25 akşamı animasyon, ekipman, epilog ve
L1 korku sahneleri de eklendi; G28 dışı işlerin devir özeti **§8**'dedir.
Aşağıdaki §1–§7 G28'in tarihsel devir notudur; güncel G28 durumu **§0**'dadır.

---

## 0. TAMAMLANMA ÖZETİ (2026-10-25 — oturum 5)

> §3'teki "görünür bölme" tespiti yanlıştı. Bu bölüm güncel geometriyi,
> yerleşimi ve test sonuçlarını üzerine yazar.

### 0.1 Düzeltilen kritik yanlışlar

- Temel sahnede z≈4.7'de **görünür bölme yoktur**. Fizik ışınlarının çarptığı
  şey `wall2`'nin görünmez CollisionShape'idir (x 0.165..4.761, z 4.704..4.824);
  `basement.gd` bunu (ve wall1/wall3'ü) başlangıçta kapatır.
- Eski karelerdeki dev gri kütleler duvar değil, **GLB yer tutucularıydı**:
  `Basement/Syrine/PlaceholderBox` (odaya giren dev kutu) ve
  `Basement/Boxes/PlaceholderBox` (şiltenin içinden çıkan kutu). İkisi de
  `basement.gd` içinde görünmez yapıldı; gerçek modeller/oynanış etkilenmedi.
- **Oyuncu çarpışma gövdesi ~1 m geniş** (ConvexPolygonShape3D x≈0.95, z≈1.02).
  Bu yüzden tek batı geçişi + çay masası + kilitli kutu ile servis kapısına
  yürümek mümkün değildi. Bölmeye **doğu servis geçidi** eklendi.

### 0.2 Yerleşim (uygulanan)

- **Gerçek bölme:** x 0.2..3.97, z 4.704..4.82, h 3.86; batı alt duvar
  x 0.2..2.65; üst başlık tam genişlik (alt kenar y=2.2); doğu geçidi
  x 2.65..3.97 (1.32 m) çelik çerçeve + şeffaf şerit perde + eşik şeridi.
  Batı geçidi x<0.2 açık. Bölme mesh + collider olarak `ServiceFloor`'da.
- **Kuzey yüz:** yeşil wainscot (batı segmenti), "ÇAMAŞIRHANE →",
  03:14 saat, başlıkta büyük "SERVİS ÇIKIŞI >>>", üstte boru hattı,
  doğu geçidi üstünde bulkhead lamba. Güney yüz: wainscot + kurutma rafı.
- **Güney oda:** şilte (-1.5, 0.16, 6.0), battaniye/yastık; aile fotoğrafı batı
  duvarında; çay masası (0.55, 5.9); kilitli kutu (1.25, 6.18); ÇAY yazısı
  (0.55, 1.38, 6.73); servis kapısı (2.0, 6.787) + alt ışık; noClipDoor izi
  (2.0, 1.3, 6.6). Kurutma rafı bölme güney yüzünde (0.95..2.15, z≈5.0).
- **Kaldırılan/taşınanlar:** eski keten rafı (doğu geçidini ve taban karton
  kutusunu kapatıyordu) kaldırıldı; katlanmış havlular karton kutunun üstünde.
  Çamaşır arabası kuzeydoğu servis köşesine (3.75, 2.78) taşındı; artık bölmeye
  veya geçide girmiyor.
- **Reset2:** `wall1/2/3` artık Reset2 sonrası da **kapalı** kalır. Gerekçe:
  yeni izler/noClipDoor (z=6.6) wall2 çizgisinin güneyinde; eski kod onları
  yeniden açınca kutu/kapı erişilemez kalıyordu. `box_seen`, `wall_thin`,
  tabanca akışı değişmedi.

### 0.3 Doğrulama

- ServiceFloor: **336 prop / 9 collider**; iz konumları yukarıdaki gibi.
- Yürüyüş testi (`tools/test_service_walk.tscn`, ~1 m çapında kapsül):
  batı koridoru → şilte kenarı **PASS**; doğu geçidi → kapı önü **PASS**.
- Duman/parse: temiz. `test_reset2`: A/B OK. `test_monster`: OK.
  `test_cy`: PASS (0 hata). `audit_chain.py`: 0 hata.
- `lang.csv`: 207 anahtar; en/ar/tr `.translation` üretildi. G28 replikleri:
  base_1/6/7/base_box/monster_word/wall_thin/noclip_locked. `noclip_locked`
  artık kutu öncesi "sarı ışık" vaat etmiyor (ışık `box_seen` sonrası yanar).
- Final kareler: `sf_check_kuzey.png`, `sf_check_gecis.png`,
  `sf_check_guney.png`, `sf_check_kazan.png`; mood:
  `sf_check_kuzey_mood.png`, `sf_check_guney_mood.png`.
  Konum: `/storage/emulated/0/Download/tlg-shots/`.

### 0.4 Eski plana göre sapmalar

- **Doğu servis geçidi eklendi** (tek geçiş yerine iki giriş). Oyuncu genişliği
  nedeniyle zorunlu; batı geçidi ve karşılaşma alanı korunuyor.
- **Keten rafı kaldırıldı**, **çamaşır arabası kuzeye** alındı (çakışma/geçiş).
- **wall1/2/3 Reset2'de açılmıyor** (yukarıdaki gerekçe).
- `noClipDoor` izi 6.6'da (eski plandaki 6.4 değil); görsel kapı yaprağının
  önünde; `baseBed` collider'ı yatağa 0.6–0.7 m yaklaşmayı engelliyor
  (etkileşim için yeterli).

---

## 1. Amaç (kullanıcı isteği)

> "alt bodrum kat abiyi gorme orayi degistirelim ne yapalim bilmiyorum ama orasi degissin"

Kullanıcı AskUserQuestion'da **"Bodrumu baştan döşe"** seçeneğini seçti:
karşılaşma (tabanca → canavar → 2 kurşun / şırınga → sonlar) ve hikâye kanonu
**aynen kalacak**; bodrum bir **otel servis katı / çamaşırhane / kazan dairesi**
olarak yeniden döşenecek ve abi izleri (zincir, şilte, aile fotoğrafı, özür notu,
kilitli kutu, duvar yazısı) yeni yerleşime dağıtılacak.

**Değişmez kısıtlar:**
- Yalnızca `/root/TheLastGuest` hedeflenir.
- `/storage/emulated/0/After-the-threshold` ile **asla senkronize edilmez**.
- `assets/House/Floor1/Basement.tscn` (53.6 MB, import edilmiş) **düzenlenmez**.
- Canavar karşılaşması, `monster.gd`, sonlar ve hikâye kanonu değişmez.
- Alınan ekran görüntüleri ayrıca `/storage/emulated/0/Download/tlg-shots/`
  klasörüne kopyalanır (kullanıcı isteği).

---

## 2. Tamamlananlar

1. **Yeni dosya:** `Scripts/basement_service_floor.gd` (~800 satır).
   - `basement.gd` içinden çalışma anında `ServiceFloor` düğümü olarak eklenir.
   - Prosedürel prop üretimi (BoxMesh/CylinderMesh/SphereMesh/TorusMesh/QuadMesh +
     StandardMaterial3D); ağır doku yüklenmez.
   - İçerik: sarı servis yürüyüş yolu, lastik paspaslar, dren, su birikintileri,
     yeşil duvar kaplaması (wainscot), kuzey/güney tabelaları, sigorta paneli,
     boru hatları, kazan (bantlar, gösterge, ateş kutusu, zincir/kanca), 3 dolap
     (B1-05/06/07), bank, ilan panosu + özür notu, duvar saati 03:14, palet + şilte,
     kurutma rafı + çarşaflar + aile fotoğrafı, çay masası (çaydanlık, kupalar,
     teneke, tahta kuş, lamba), tabureler, kilitli kutu (B1-07), "ÇAY" duvar yazısı,
     keten rafı, çamaşır arabası, servis kapısı (çerçeve + siyah boşluk + aralık
     kapı + alt ışığı + "SERVİS ÇIKIŞI"), 3 floresan + sıcak ampul + tehlike
     lambası, döngüsel floresan uğultusu.
   - Kapı `box_seen` bayrağıyla açılır; `Reset2` içinde doğrudan atama sinyal
     göndermediği için `_process` içinde **poll** edilir.
   - İz düğümleri `_reposition_traces()` ile taşınır ve alt `MeshInstance3D`'leri
     gizlenir (yer tutucu emissive küpler görünmesin).

2. **`assets/House/Floor1/Basement/basement.gd` değişti:**
   - `const SERVICE_FLOOR := preload("res://Scripts/basement_service_floor.gd")`
   - `_ready()` içinde, duvar çarpışmaları kapatıldıktan ve `Reset2` kontrolünden
     **önce**:
     ```gdscript
     if not has_node("ServiceFloor"):
         var service := SERVICE_FLOOR.new()
         service.name = "ServiceFloor"
         add_child(service)
     ```
   - Böylece Reset2 ara sahnesinde de dekor sahnede kalır.

3. **Doğrulananlar:**
   - Parse hatası (Variant çıkarımı, `_fluor` içindeki `for s` döngüleri) düzeltildi.
   - Headless yükleme: `ServiceFloor` var, **300 prop / 8 collider**.
   - İz konumları yeni değerlerine taşındı:
     `baseChains (3.5,0.82,-0.85)`, `baseApology (-2.49,2.32,3.12)`,
     `baseBed (-1.55,0.45,5.55)`, `baseBox (1.25,0.39,6.18)`,
     `wallWriting (0.55,1.38,6.52)`, `noClipDoor (2.0,1.3,6.4)`.
   - `tools/test_reset2.tscn`: A/B akışı OK, script hatası yok.
   - Ekran görüntüleri: `/storage/emulated/0/Download/tlg-shots/` (sf_*.png).

4. **Yeni geçici araçlar (iş bitince silinecek):**
   - `tools/_shot_fast.gd` + `.tscn` — tek kare, `look=x:y:z:tx:ty:tz`,
     `free=...`, `ortho=`, `bright`, `nosf`. Oyuncu ışınlanması bodrumda
     kaydığı için **serbest kamera** kullanın.
   - `tools/_check_service.gd` + `.tscn` — ServiceFloor/prop/iz kontrolü.
   - `tools/_map_room.gd`, `tools/_map_walls.gd` — fizik ışınıyla oda ölçümü
     (`--script` modunda autoload yok; `GameState`/`Wind` hataları normaldir,
     ışın sonuçları yine de gelir).
   - `tools/_aabb_all.gd` — eski AABB döküm aracı (silinecek).
   - `/tmp/check_props.gd` — eski geçici (silinecek).

---

## 3. KRİTİK KEŞİF: odanın gerçek geometrisi

> **DÜZELTME (oturum 5):** Aşağıdaki "görünür bölme" tespiti yanlıştı. Temel
> sahnede yalnızca görünmez `wall2` collider'ı vardı; görünür bölme sonradan
> `ServiceFloor`'da inşa edildi. Güncel geometri için **§0**.

Önceki oturumda oda, tüm mesh'lerin AABB'sinden (`x[-2.88,4.72]`,
`z[-2.89,6.79]`) tek dikdörtgen sanılmıştı. **Yanlış.** Bodrumun ortasında
görünür bir **bölme duvarı** var:

- Bölme duvarı: **z ≈ 4.70 (kuzey yüzü) – 4.82 (güney yüzü)**,
  **x ≈ 0.2 – 4.6** arasında uzanır.
- Tek geçiş: **batı tarafı, x < 0.2** (merdivenlerin güneyinden).
  Işın testi: `x=-2.8..0.0` → güney duvarına kadar açık; `x=0.2..4.6` → z=4.70'te çarpar.
- **Kuzey oda** (z < 4.7): koltuk (z≈2.9'a kadar), tabanca (1.832, 0.07, 3.876),
  canavar yolu sonu (0.53, 3.85), dolaplar/bank/ilan panosu (batı duvar,
  z 2.6–4.4), kazan (4.02, −0.85), çamaşır makinesi/raf (kuzey).
- **Güney oda** (z > 4.82): gerçek ve çatılı (`rouf_164`, z 2.29–6.75).
  İçinde tabut sandık/dresuar (4.27, 4.33), varil (4.41, 6.48),
  Fan_Box (3.73, 6.83) gibi **temel sahne propları** var.
- **Eski iz konumları** (boşluk/kanon referansı):
  `baseChains (1.6,0.5,1.2)`, `baseBed (0.2,0.5,2.4)`, `baseBox (1.4,0.4,2.4)`,
  `baseApology (0.83,0.9,1.0)`, `wallWriting (4.29,1.4,4.13)`,
  `noClipDoor (1.4,1.3,1.55)`.
  Yani izler başta **kuzey odada, koltuğun etrafında** toplanmıştı.
- `wall1/2/3`: içi boş, görünmez çarpışma bariyerleri (~z 4.2–4.8);
  `basement.gd` içinde çarpışmaları kapatılıyor.

### Bu keşfin sonucu

Mevcut dekorun çoğu **güney odada**, bölmenin arkasında kaldı ve kuzey odadan
(karşılaşma alanı) görünmüyor. Kuzeyden bakınca bölmenin **north face**'i dev,
boş gri bir duvar gibi görünüyor. Ayrıca:

- **Şilte** (x −2.3..−0.8, z 4.6..6.5) tam geçiş ağzında.
- **Kurutma rafı** (x=−0.55, z 4.55–5.65; collider 0.14×1.75×1.2) geçişi
  0.7 m'lik dar bir aralığa sıkıştırıyor.
- Wainscot panelleri gerçek iç yüzlerden 0.25–0.33 m önde olabilir
  (`-2.56 / 4.46 / 6.53 / -2.56`). Görsel olarak doğrulanmalı; gerekirse
  iç yüz ölçüsüne çekilmeli.
- Bölmenin kuzey yüzünde hiç dekor yok (asıl estetik sorun).

---

## 4. Sıradaki işler (öncelik sırasıyla)

### 4.1 Yerleşimi düzelt (`Scripts/basement_service_floor.gd`)

1. **Şilte/palet → güney duvarı boyunca** (geçişi kapatmayacak şekilde):
   - merkez ≈ `(-1.5, 0.16, 6.0)`, şilte boyutu `(1.9, 0.22, 1.0)`
     (uzun eksen **x**).
   - Palet çıtalarını buna göre çevir; battaniye ≈ `(-1.95, 0.33, 6.05)`,
     yastık ≈ `(-0.8, 0.33, 6.05)`.
   - `_build_alcove()` satırları ~566–592.
2. **Kurutma rafı → bölmenin güney yüzüne** taşı:
   - direkler `(0.95..2.15, z≈5.0)`, çarşaflar arada; collider
     `(1.2, 1.75, 0.14)` @ `(1.55, 0.88, 4.95)`.
   - Aile fotoğrafı/kağıtları **batı duvarına** al: `(-2.50, 1.30, 5.9)`,
     doğuya baksın (`rot_y = +PI/2`). `inspect_item` izi olan `baseBed`'in
     yanında/üstünde kalmasın; fotoğraf dekoratif kalabilir.
3. **Bölmenin kuzey yüzünü döşe** (z≈4.67, kuzeye bakan; Label/Quad `rot_y = PI`):
   - yeşil wainscot `(4.4, 1.22, 0.026)` @ `(2.4, 0.62, 4.67)` + siyah süpürgelik
     + üst koyu trim;
   - büyük stencil: **"SERVİS ÇIKIŞI  >>>"** (ok batıya, oyuncunun sağına);
     `>>>` glif güvenli; istersen çizilmiş chevron ekle;
   - aynı yüzde saat **03:14**, boru hattı (y≈3.4, x 0.3..4.5), dirsekler;
   - geçiş kenarına dikey trim (x=0.2) + zeminde sarı/siyah şerit.
4. **Geçiş reklamı:** kuzey odadan görünen yere "ÇAMAŞIRHANE" veya
   "SERVİS →" tabelası; `wall_thin` metniyle uyumlu.
5. **Çarpışma denetimi:** `x[-2.88,0.15]`, `z[4.2,6.8]` koridorunda
   `_solid_*` engeli kalmamalı. Şilte/raf/çay masası/kilit kutusu/keten rafı
   geçişi kapatmamalı. Canavar yolu (z<3.9) zaten korunmalı.
6. **Klipler:** silindir/torus'lar duvara gömülmesin; bölme yüzüne 0.02–0.04 m
   mesafe bırak. Güney tabelası ve wainscot duvar iç yüzüne otursun.

### 4.2 Görsel doğrulama (serbest kamera)

```bash
cd /root/TheLastGuest
D=/storage/emulated/0/Download/tlg-shots
timeout 200 xvfb-run -a /root/godot/Godot_v4.7.2-stable_linux.arm64 \
  --path . --rendering-method gl_compatibility res://tools/_shot_fast.tscn -- \
  "res://assets/House/Floor1/Basement.tscn" "$D/sf_check_kuzey.png" bright \
  "look=1.2:1.65:2.6:2.6:1.3:4.7"      # bölmenin kuzey yüzü
timeout 200 xvfb-run -a ... "$D/sf_check_gecis.png" bright \
  "look=-1.4:1.65:3.3:-0.6:1.2:6.4"    # batı geçişinden güney odaya
timeout 200 xvfb-run -a ... "$D/sf_check_guney.png" bright \
  "look=0.5:1.65:5.8:1.8:1.2:6.5"      # çay/kapı/şilte
timeout 200 xvfb-run -a ... "$D/sf_check_kazan.png" bright \
  "look=1.0:1.65:0.5:3.8:1.2:-1.0"     # kazan/kuzey
```
- Her kare ~40–60 s (yazılım render). `bright` yerleşim teşhisi içindir;
  son mood karelerini `bright`sız al.
> **Oturum 5 notu:** Bu geçici `_shot_fast` aracı ve yukarıdaki komutlar
> temizlikte silindi. Final kareler `/storage/emulated/0/Download/tlg-shots/`
> altında (`sf_check_*` + mood) duruyor.
- `GameState.crt_enabled = false` ve Vignette gizleme **çalışmıyor**; dikey
  CRT gürültüsü karelerde kalır. Bu bilinen bir kozmetik durum, yerleşim
  değerlendirmesini engellemiyor.
- Oyuncuyu `cam=` ile ışınlamak bodrumda ~1 m kaymaya yol açıyor (fizik).
  **`look=` serbest kamera kullan.**

### 4.3 Metinler (`lang.csv` + derleme)

**Düzenlenecek satırlar** (dosya satırları yaklaşık):
`base_1` (31), `base_6` (82), `base_7` (83), `base_box` (84),
`monster_word` (74), `wall_thin` (138), `noclip_locked` (137).
`base_2` (koltuk), `base_3`, `base_4`, `base_5` (özür) olduğu gibi kalabilir.

Önerilen EN / AR / TR (CSV'ye yazarken iç tırnaklar `""` olacak):

| key | EN |
|---|---|
| base_1 | YOU: The service floor... boiler, wet laundry, someone's whole life pushed under the hotel. Why are my hands shaking? |
| base_6 | The chains are bolted to the boiler now, not the old wall. New links, broken outward. He moved himself down here when the bedroom stopped being enough. |
| base_7 | A mattress on a pallet behind the drying sheets. The blanket folded the way he taught me. Our family photo on the wall, facing the bed. Even down here, he put us where he could see us. |
| base_box | A locked box beside the tea things, labeled in his handwriting: 'FOR WHEN YOUR HANDS START SHAKING.' ...Not yet. Please, not yet. |
| monster_word | Scratched into the tile above the tea table. Three letters, over and over. Ç. A. Y. He remembers the smallest thing. |
| wall_thin | The service door at the back of the floor... it breathes. After the dream I can see yellow light under it, seeping through the gap. I could step through. It would not be hard. |
| noclip_locked | YOU: The box is padlocked. And the service door is breathing — yellow light under it, like the corridor behind is waiting. I need what's inside the box first. |

| key | AR |
|---|---|
| base_1 | أنت: طابق الخدمة... مرجل وغسيل مبلل وحياة كاملة مدفوعة تحت الفندق. لماذا ترتجف يداي؟ |
| base_6 | السلاسل مثبتة الآن بالمرجل، لا بالجدار القديم. حلقات جديدة، مكسورة نحو الخارج. نقل نفسه إلى هنا عندما لم تعد غرفة النوم كافية. |
| base_7 | مرتبة على منصة خشبية خلف ملاءات التجفيف. البطانية مطوية كما علمني. صورتنا العائلية على الجدار، في مواجهة السرير. حتى هنا في الأسفل، وضعنا حيث يمكنه أن يرانا. |
| base_box | صندوق مقفل بجانب أدوات الشاي، موسوم بخط يده: ""عندما تبدأ يداك بالارتجاف."" ...ليس بعد. أرجوك، ليس بعد. |
| monster_word | محفور في البلاط فوق طاولة الشاي. ثلاثة أحرف، مرارًا وتكرارًا. ش. ا. ي. إنه يتذكر أصغر شيء. |
| wall_thin | باب الخدمة في آخر الطابق... يتنفس. بعد الحلم أرى ضوءًا أصفر تحته يتسرب من الفجوة. أستطيع العبور. لن يكون صعبًا. |
| noclip_locked | أنت: الصندوق مقفل بقفل. وباب الخدمة يتنفس — ضوء أصفر تحته، كأن الممر خلفه ينتظر. أحتاج ما داخل الصندوق أولًا. |

| key | TR |
|---|---|
| base_1 | SEN: Servis katı... kazan, ıslak çamaşır, birinin bütün hayatı otelin altına sıkıştırılmış. Ellerim neden titriyor? |
| base_6 | Zincirler artık eski duvara değil, kazana cıvatalı. Yeni halkalar, dışa doğru kırılmış. Yatak odası yetmez olunca kendini buraya taşımış. |
| base_7 | Kurutma çarşaflarının arkasında, palet üstünde bir şilte. Battaniye bana öğrettiği gibi katlanmış. Aile fotoğrafımız duvarda, yatağa dönük. Burada bile bizi görebileceği yere koymuş. |
| base_box | Çay takımının yanında, onun el yazısıyla etiketli kilitli bir kutu: ""ELLERİN TİTREMEYE BAŞLADIĞINDA."" ...Henüz değil. Lütfen, henüz değil. |
| monster_word | Çay masasının üstündeki seramiğe kazınmış. Üç harf, tekrar tekrar. Ç. A. Y. En küçük şeyi hatırlıyor. |
| wall_thin | Katın sonundaki servis kapısı... nefes alıyor. Rüyadan sonra altından sızan sarı ışığı görebiliyorum. İçinden geçebilirim. Zor olmaz. |
| noclip_locked | SEN: Kutu asma kilitli. Ve servis kapısı nefes alıyor — altında sarı bir ışık, sanki arkasındaki koridor bekliyor. Önce kutunun içindekine ihtiyacım var. |

Sonra:
```bash
cd /root/TheLastGuest
timeout 120 /root/godot/Godot_v4.7.2-stable_linux.arm64 --headless --path . \
  --script res://tools/build_translations.gd
```
> **Uygulandı (oturum 5):** 207 anahtar, üç dil derlendi. `noclip_locked`
> metni kutu öncesi sarı ışık sözü vermeyecek şekilde düzenlendi; diğer
> öneriler aynen yazıldı. Ayrıntı §0.3.

### 4.4 Testler

```bash
cd /root/TheLastGuest
G=/root/godot/Godot_v4.7.2-stable_linux.arm64
# duman + hata avı
timeout 120 $G --headless --path . --quit-after 3 2>&1 | grep -E "SCRIPT ERROR|Parse Error|Failed to load"
# Reset2 akışı
timeout 120 $G --headless --path . res://tools/test_reset2.tscn 2>&1 | grep -E "A:|B:|OK:|BUG:|SCRIPT ERROR"
# canavar
timeout 180 $G --headless --path . res://tools/test_monster.tscn 2>&1 | grep -E "PASS|FAIL|SCRIPT ERROR"
# Code Yellow sözleşmeleri (49/49 beklenir)
timeout 300 $G --headless --path . res://tools/test_cy.tscn 2>&1 | grep -E "PASS|FAIL|SCRIPT ERROR"
# zincir denetimi
python3 tools/audit_chain.py
```
Geçiş koridorunda yürüyüş testi eklendi: `tools/test_service_walk.tscn`
(0.5 m yarıçaplı kapsül; batı koridoru + doğu geçidi → kapı önü PASS).

### 4.5 Dokümanlar ve temizlik

- `docs/EKLEMELER.md`: **G28** bölümü ekle (bu dosyaya bağlantı + yerleşim).
- `docs/HIKAYE.md`: bodrum = bölmeli servis katı; kuzey oda karşılaşma,
  güney oda izler/çay/servis kapısı; geçiş batıdan.
- `docs/CODEYELLOW_ILERLEME.md`: G28 durum satırı.
- **Yapıldı (oturum 5):** `_shot_fast.*`, `_check_service.*`, `_mesh_ray.*`,
  `_map_room.gd`, `_map_walls.gd`, `_aabb_all.gd` ve `/tmp/check_props.gd`
  silindi. Kalıcı regresyon testi olarak `tools/test_service_walk.tscn` kaldı.
- Son ekran görüntülerini `/storage/emulated/0/Download/tlg-shots/` altında bırak.

---

## 5. Mevcut doğrulama durumu

> **NOT:** Bu tablo oturum 4'e aittir; güncel doğrulama sonuçları **§0.3**'tedir.

| Kontrol | Durum |
|---|---|
| Parse / derleme | ✅ temiz |
| `ServiceFloor` yükleniyor | ✅ 300 prop / 8 collider |
| İz taşıma | ✅ altı düğüm yeni konumda |
| `test_reset2` | ✅ A/B OK |
| Görsel yerleşim | ❌ bölme/geçiş düzeltmesi bekliyor |
| `lang.csv` + `lang.*.translation` | ❌ yapılmadı |
| `test_cy` 49/49 / `audit_chain` | ❌ bu oturumda koşulmadı |
| Dokümanlar (G28) | ❌ yalnızca bu devir notu var |

---

## 6. Dosya haritası (bu işe özel)

```
Scripts/basement_service_floor.gd              YENİ  (~800 satır, ana dekoratör)
assets/House/Floor1/Basement/basement.gd       DEĞİŞTİ (preload + ServiceFloor)
docs/BODRUM_SERVIS_KATI_DEVIR.md               YENİ  (bu dosya)
tools/_shot_fast.gd / .tscn                    GEÇİCİ (oturum 5'te silindi)
tools/_check_service.gd / .tscn                GEÇİCİ (silindi)
tools/_mesh_ray.gd / .tscn                     GEÇİCİ (silindi)
tools/_map_room.gd / _map_walls.gd             GEÇİCİ (silindi)
tools/_aabb_all.gd                             GEÇİCİ (silindi)
tools/test_service_walk.gd / .tscn              KALICI yürüyüş regresyon testi
/root/TheLastGuest/lang.csv                    TAMAM (207 anahtar, 3 dil)
```

**Dokunulmayacaklar:** `Basement.tscn`, `Scripts/monster.gd`, sonlar,
`/storage/.../After-the-threshold`. `Scripts/GameState.gd`'de G28 için yeni bayrak
gerekmiyordu; 2026-10-25'te animasyon/korku için `l1_blackout_seen` ve
`l1_breath_seen` eklendi — mevcut bayrakları bozmadan devam.

---

## 7. Notlar / tuzaklar

- **Düzeltme:** Temel sahnede görünür bölme yoktu; wall1/2/3 yalnızca görünmez
  collider. G28 bölmesi ServiceFloor'un kendi mesh+collider'ıdır. wall1/2/3
  Reset2 sonrası da kapalı kalır; açılırsa yeni noClipDoor (z=6.6) kapanır.
- `Syrine/PlaceholderBox` ve `Boxes/PlaceholderBox` `basement.gd` içinde
  gizlenir; bunlar gerçek prop değil, GLB yer tutucularıdır.
- Oyuncu gövdesi ~1 m geniş; doğu servis geçidi (şerit perde) bu yüzden var.
- `baseBed` collider'ı yatağa 0.6–0.7 m'den fazla yaklaşmayı engeller; iz
  etkileşimi bu mesafeden çalışır.
- `box_seen`, `Reset2` sırasında sinyalsiz atanır; kapı açılışı `_process`
  poll'u ile yakalanır — bu davranışı bozma.
- `_trace()` yalnızca doğrudan çocuk `MeshInstance3D`'leri gizler; iz
  düğümlerinin kendi collider'ları 0.3³'lük yer tutucudur, yerleşimde
  kullanılabilir ama görsel prop'ların içinde kalmasın.
- Kilitli kutu ile `noClipDoor` arasındaki mesafe oyuncuya "önce kutu" hissi
  vermeli; kutu çay masasının yanında (1.25, 6.18), kapı (2.0, 6.4) — iyi.
- Otel/servis katı atmosferi için floresan uğultusu (`volume_db=-22`) ve
  güney floresanının titremesi korunmalı.

---

## 8. Sonraki devir — animasyon, ekipman, epilog, L1 korku (2026-10-25 akşamı)

Bu bölüm G28'in parçası değildir; aynı oturumda eklenen üst katmanı devreder.

**Eklenenler:**
- Entity: `AnimPivot/LungePivot`, idle/yürüyüş/lunge; adım/nefes/atak sesleri.
- Lifeform2 crawler varyantı (`assets/Backrooms/lifeform2.tscn`, Hub stalker).
- Hazmat viewmodel (`Scripts/hazmat_view.gd`): yalnız Backrooms; yürüyüş/reach,
  foto poz/flaş, kayıt titremesi (`Objectives` kancaları).
- Kapı menteşe animasyonu + ses, terminal açılış flicker'ı.
- Epilog: `assets/main/epilogue_hotel.res` + CRT scanline (`main_menu.gd`).
- L1: `Scripts/l1_scares.gd` — koridor karartma + siluet ve arkadan nefes;
  `l1_blackout_seen`, `l1_breath_seen` tek seferlik bayrakları.

**Doğrulama:** 10 headless test + menü yükleme + `audit_chain` **0 hata**.
Kareler 11–16: `/storage/emulated/0/Download/tlg-shots/`.

**Açık riskler:**
- UE `AnimSequence` çözülemiyor (unversioned, `.usmap` yok); hareketler prosedürel.
- `L1Scares` düğümü `level1.tscn`'e elle eklendi; `gen_levels.py` yeniden üretirse
  kaybolur. Üreteçe taşımadan level'ları yeniden üretme.
- `Scripts/GameState.gd` artık `l1_*` bayrakları içeriyor; G28 bayraklarını bozma.
