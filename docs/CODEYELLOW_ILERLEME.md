# Code Yellow → The Last Guest — Entegrasyon İlerleme Dosyası

Son güncelleme: 2026-10-25 (oturum 5 — G28 bodrum servis katı, TAMAM)

> **G28 tamamlandı.** Dekoratör, gerçek bölme + iki geçiş, iz yerleşimi,
> `lang.csv` (207 anahtar, en/ar/tr derlendi), testler ve dokümanlar kapandı.
> Kayıt ve sapmalar: `docs/BODRUM_SERVIS_KATI_DEVIR.md` §0. Bu dosyanın
> aşağıdaki G28 bölümü tarihsel ilerleme notudur.

Bu dosya, Backrooms Code Yellow varlıklarının The Last Guest'e aktarılması işinin
devir dosyasıdır. Her adımda buraya "ne eklendi / ne değişti" yazılır.
Bir sonraki oturum bu dosyayı okuyup kaldığı yerden devam eder.

## 0. Kural / kapsam

- Hedef proje: **yalnızca `/root/TheLastGuest`** (telefon kopyası `/storage/emulated/0/After-the-threshold` senkronize EDİLMEZ).
- Kaynak oyun: `/storage/emulated/0/Download/windows-build/Backrooms Code Yellow`
- Kaynak çıkarım: `/root/backrooms/extracted` (1577 asset, legacy pak `legacy2.pak`)
- Medya kapsamı: **doku + ses + mesh**.
- Hikâye: "Tam entegrasyon" — Code Yellow görev sistemi TLG'ye tamamen gömülecek.
- Her adımda bu md + ilgili docs güncellenir.

## 1. Backrooms tarafında tamamlananlar (oturum 1)

- BP decompile: 1570 fonksiyon / 1114 asset / 0 parse hatası → `bp_source/`
- `EX_Let` hatası yamalandı (`ClampAxis` dalı); `bp_source_clean/` = 124 gerçek BP.
- Native `UWorldGenerator`: 9 exec + 5 spawn + yardımcılar → `native_source/worldgenerator_reconstructed.c`
- `0x1440430B0` = `TArray_IntXYZ_Append`, `0x144043120` = `TArray_IntXYZ_CopyConstruct` (isimlendirildi).
- Non-BP manifest: `/root/backrooms/manifest/asset_manifest.jsonl` (1114 kayıt, 163 Texture2D, ~140 SoundWave, 202 StaticMesh).
- Standalone pak içeriği: `/root/backrooms/extracted_pak/` (AssetRegistry, ini, locres).

## 2. Medya çıkarma — durum

### 2.1 Dokular: ÇALIŞIYOR (bu oturumda çözüldü)

Sorun: paketler `PKG_UnversionedProperties` ve mapping yok; CUE4Parse normal yoldan
`UTexture2D` deserialize edemiyor ("Missing prop mappings").

Çözüm: property bloğunu atlayıp **platform data'yı tarama ile bulma**:
- `.uexp` içinde `PF_` (PixelFormat) string'i aranır.
- Geriye doğru: `int32 len`, `SizeX`, `SizeY`, `PackedData` (12 B) ve 16 B derived-data placeholder.
  Platform data başlangıcı = `PF_` konumu − 32.
- Mip kayıtları UE5 "data resource" formatında: `[dataIndex][SizeX][SizeY][SizeZ]` (16 B).
  - Büyük mip verisi `.ubulk` içinde (`BULKDATA_PayloadInSeperateFile`).
  - Küçük mip verisi `.uexp` içinde inline (`ForceInlinePayload`).
- `Package.DataResourceMap` mip başına `{flags, serialOffset, serialSize, rawSize}` verir.
- Test: `T_Face_BaseColor` → 2048×2048 PF_DXT1, 12 mip, hepsi okundu (mip0 = 2.097.152 B).

Piksel format dağılımı (163 doku):
| format | adet |
|---|---|
| PF_DXT1 (BC1) | 80 |
| PF_BC5 | 37 |
| PF_DXT5 (BC3) | 28 |
| PF_B8G8R8A8 | 17 |
| PF_G8 | 1 |

Tümü saf Python + numpy ile decode edildi (BC7 yok → harici NuGet gerekmez).
`PF_FloatRGBA` 1 adet (`Materials/WhiteHDRI`) atlandı (HDR; oyunda gerekmiyor).

Araçlar (bu oturumda yazıldı, kalıcı):
- `/root/backrooms/mediadump/TexDump.cs` → derlenmiş `bpdump/bin/Release/net10.0/TexDump.dll`
  - Listeyi alır, her doku için `PF_` çapasından `FTexturePlatformData` parse eder,
    `mip0.bin` + `meta.json` yazar. **162/162 başarılı**.
- `/root/backrooms/mediadump/decode_textures.py` → BC1/BC3/BC5/BGRA/G8 → PNG (zlib, saf Python).
  - **161 PNG üretildi** (176 MB), 0 hata, 1 atlandı (HDR). Süre ~4.5 dk.
- Çıktı: `/root/backrooms/texdump2/<rel>.{mip0.bin,json}` + `png/<rel>.png`
- Görsel doğrulama: `T_Face_BaseColor` (yüz), BC5 normal haritası (mor/lavanta), hazmat base — doğru.

Ses durumu güncel:
- `/root/backrooms/mediadump/binkadec.c` — çok parçalı (chunk) UE BINKA decoder'ı, libavcodec `binkaudio_dct`
  (FFmpeg 8.0.1 kaynağı + master `binkaudio.c` UEBA yaması; `/root/build/ffmpeg-8.0.1`).
- `convert_sounds.sh` → `/root/backrooms/sounddump/**.ogg` — **116/116 başarılı**, 0 hata,
  96 kHz dosyalar 48 kHz'e indirildi. Toplam 35 MB. Süre ~2 dk.
- Doğrulama: ffprobe süreleri header'daki `duration/rate` ile birebir; astats ile ses seviyeleri makul.

### 2.2 Sesler: ÇÖZÜLDÜ (bu oturumda) — BINKA

Ses `SoundWave` export'u iki parçadan oluşuyor (ör. `CameraTakePicture`):

1. `.uexp` içinde `FStreamedAudioPlatformData`: `NumChunks=2`, `AudioFormat=NONE` (NameMap[0]→aslında BINKA),
   sonra `FStreamedAudioChunk`'lar: flags/dataIndex/DataSize/AudioDataSize (+SeekOffset).
2. Chunk0 **inline** (28 B) = BinkAudio `ABEU` dosya başlığı:
   - `'ABEU'` (4), sürüm `0x01`, kanal `0x02`, 2 B boş, sampleRate `u32 LE` (96.000),
     duration(sample) `u32 LE` (126.432), 8 B boş, seekEntry `u16 LE` (0), 2 B boş.
   - FFmpeg master'daki `binka` demuxer'ının UEBA dalı ile birebir aynı düzen.
3. Chunk1 **`.ubulk`** başında UE'nin `SEEK` tablosu var, ARDINDAN BinkAudio paketleri:
   - `'SEEK'` + 11 B başlık + `count` adet **u16 BE** tablo girdisi (count: `u16 BE @0x0a`).
   - Paketler tablo sonundan (payload başlangıcı = **15 + 2*count**) başlar.
   - Paket düzeni: `u16 0x9999` (skip) + `u16 LE size` + `size` B payload.
   - Son paket sentinel: `99 99 FF FF` + `u16 LE gerçekSize` + `u16 LE duration` + payload.

Doğrulanan üç örnek (Camera klasörü):

| ses | count | payload başlangıcı | gerçek paket | süre |
|---|---|---|---|---|
| CameraTakePicture | 66 | 147 | 65 + sentinel | 126.432 samples @96 kHz |
| CameraWhiteNoise | 114 | 243 | 113 + sentinel | — |
| ZoomLoop | 14 | 43 | 13 + sentinel | — |

**Engel (çözüldü):** sistemdeki FFmpeg 8.0.1 `binka` demuxer'ı UEBA/32-bit sample-rate desteğinden YOK
(sadece FFmpeg master'da var). Sample rate 96 kHz u16'ya sığmadığı için eski başlık taklidi çalışmaz.
**Çözüm:** FFmpeg 8.0.1 kaynağından yalnız `libavutil + libavcodec` (`binkaudio_dct`)
minimal derleme + kendi paket okuyucumuz (harness) — derleme tamamlandı, tüm sesler üretildi (yukarıdaki 116/116).

### 2.3 Mesh'ler: ÇÖZÜLDÜ (bu oturumda) — OBJ

**Sorun:** `UStaticMesh` içindeki `RenderData` unversioned property bloğunda; mapping olmadan
property boyu atlanamıyor.

**Çözüm:** Ham export parse + RenderData taraması:
- Export offset'i paket-mutlak; uexp içi konum = `Export.SerialOffset − uasset.Length`.
- Native header (34 B): strip(2) · bCooked(int32) · BodySetup(FPackageIndex int32) ·
  NavCollision(int32) · LightingGuid(16) · Sockets[TArray: int32 adet + int32×adet].
  Bu oyunda **tüm native bool'lar 4 bayt int32** (CUE4Parse 1 bayt varsayıyor — bu yüzden normal yol kayıyor).
- RenderData ≈ native header'dan hemen sonra: LOD sayısı(int32), her LOD için
  strip(2) · Section sayısı(int32) · 40 B/section (5 int32 bool dahil) · MaxDeviation(f32) ·
  bIsLODCookedOut(int32) · bInlined(int32) · bHasRayTracingGeometry(int32) · inline buffer'lar.
- Inline buffer düzeni (hepsi bulk: itemSize(int32)+count(int32)+veri):
  - Position: stride=12 int32, vertex sayısı int32, 12 B bulk (float3).
  - Vertex buffer: NumTexCoords, NumVertices, UseFullPrecisionUVs, UseHighPrecisionTangents (int32);
    tangent bulk 8 B/vertex; UV bulk itemSize = **4 (half) veya 8 (float) — tek UV bileşeni başına**,
    count = vertex × texcoord; kanallar vertex başına ardışık.
  - Color: stride int32 + adet int32 (+>0 ise bulk).
  - 4 index buffer (Main, Reversed, DepthOnly, ReversedDepthOnly): is32bit(int32) ·
    itemSize=1 bulk (bayt sayısı + veri) · bShouldExpandTo32Bit(int32).
  - Sonra (section+1) adet FWeightedRandomSampler ve FStaticMeshBuffersSize (3 int32).
- Doğrulama ölçütü: tüm bulk boyutları toplamı `SerializedBuffersSize` ile birebir eşleşiyor
  (Hair1: 55.224 B), index'lerin max'ı vertex sayısından küçük.

**Araçlar (kalıcı):**
- `/root/backrooms/mediadump/MeshDump.cs` → `bpdump/bin/Release/net10.0/MeshDump.dll`
  - Liste → TSV: `<uexp yolu>\t<uexp offset>\t<export boyu>\t<export adı>`. **202/202 başarılı.**
- `/root/backrooms/mediadump/decode_meshes.py` (manifest.tsv, outdir) → OBJ (v/vt/vn/f).
- Çıktı: `/root/backrooms/meshdump/<rel>.obj` — **202/202 OBJ, 0 hata**, toplam 385 MB.
- Doğrulama: 202 OBJ tarandı; boş/kötü sınır yok. En büyükler CamcorderHeld/Hold (~50 MB ASCII).

**Not (entegrasyon için):** ASCII OBJ toplamı 385 MB; Godot'a girerken yalnız sahnede
kullanılan prop'lar alındı (49 mesh, aşağıda). OBJ → `.res` dönüşümünde **pivot normalize
ediliyor**: XZ'de bbox merkezi origin'e, taban y=0'a çekiliyor (UE pivotları köşe/merkez
karışıktı; masa gibi meshler hucreden kayık duruyordu). UV0/normal dışı kanallar
yazılmıyor; yalnız LOD0.

## 3. The Last Guest tarafı — mevcut durum

- Godot 4.7, özel asset pipeline: `assets/backrooms/src/*.png|ogg|obj` → `*.res`
  (`tools/build_assets.gd`), çünkü editör/import PRoot'ta çöküyor.
- Seviye üretimi: `tools/gen_levels.py` → `assets/Backrooms/{level0,level1,level2,hub}.tscn`.
- Metinler: `lang.csv` (keys,en,ar,tr) × 3 dil → `build_translations.gd` → `*.translation`.
- Hikâye: `docs/HIKAYE.md` — aile evi → terk edilmiş otel + Code Yellow saha sözleşmesi;
  Backrooms arkı Level 0→1→2→Hub.
- Bilinen hikâye sorunları: otel katmanındaki "iki kardeş" ifadeleri bilinçli korundu (misafir
  okuması); `epi_*` / `garden_*` artık bağlı (main_menu EPILOGUE).

### 3.1 Medya entegrasyonu — BİTTİ (bu oturumda)

`/root/backrooms/mediadump/tlg_integrate.py` ile seçilmiş medya TLG'ye aktarıldı:

- **49 mesh** → `assets/backrooms/src/obj/CY_*.obj` (cm→m, Z-up→Y-up, XZ merkezli, taban y=0)
  → `assets/backrooms/meshes/CY_*.mesh.res`
- **29 doku** → `assets/backrooms/src/CY_*.png` → `assets/backrooms/textures/CY_*.res`
  (mobilya base color'ları + terminal/camcorder/UI: TerminalOrangeBorder,
  TerminalScreenBorder, CodeYellowLogo, CamcorderView, Crosshair, RecDot, CamLockTarget,
  TextStrike, BlackFadeDouble, kamera ekran durumları, NoiseTexture)
- **35 ses** → `assets/backrooms/src/CY_*.ogg` → `assets/backrooms/audio/CY_*.ogg.res`
  (terminal, kamera shutter/zoom, RDF, ambiyanslar, kapılar, monster, vending, konveyör, gaz,
  WoodBreak, Song1, ayak sesleri)
- `build_assets.gd` sonucu: **48 TEX / 70 AUD / 53 MESH OK**, hata yok.

Seviyelere prop yerleşimi (`gen_levels.py`, açık hucre kontrolünden geçti):
- Level0 ~25, Level1 ~21, Level2 ~20, Hub ~16 Code Yellow prop'u.
- Hub = saha ofisi: kontrol masası + terminal (masa üstünde), 2 koltuk, 2 kanepe, 2 lamba,
  corkboard, CRT, tablo, saat, karton cutout.
- Her seviyede terminal, kontrol masasının üstünde (y = masa yüksekliği) duruyor.
- `prop()` artık `y/scale/tint/emis` kabul ediyor; `item`'lara özel `mesh`/`mscale` eklendi
  (görev nesneleri için).

### 3.2 Bu oturumda bulunan ve düzeltilen hatalar

1. **Prop ve decal'ların tamamı dünya origin'inde duruyordu.** `gen_levels.py` içinde
   `tr()` çıktısı prop/decal düğümlerine `transform = ` öneki olmadan yazılıyordu; Godot bu
   satırı yok sayıyordu. Duvarlar/kapılar/oyuncu doğruydu. Düzeltildi:
   `tf = "transform = " + tr(...)` ve decal'da aynı. Bu, tüm seviyelerdeki eski prop
   yerleşimini de düzeltir.
2. **Prop collision kutuları zemine gömülüydü.** `BoxShape3D` merkeze göre simetrik olduğu
   için `y = col_y * scale / 2` kadar yukarı kaydırıldı. Artık kutu prop tabanından başlıyor.
3. **Mesh pivotları tutarsızdı.** OBJ dönüşümünde XZ merkezleme + taban hizalama eklendi
   (`tlg_integrate.py: convert_obj`). Kontrol masası artık hucre merkezinde.
4. `CY_DESK` collision boyutu y/z takası düzeltildi: `[3.71, 1.63, 1.13]`.
5. Terminal yüksekliği masa üstüne sabitlendi (Level0/1/2/Hub); Level2'ye masa eklendi,
   aynı hucredeki sandalye (13,9)'a taşındı.

### 3.3 Görsel doğrulama araçları

- `tools/shot.gd` iki yeni bayrak kabul ediyor: `nocrt` (CRT overlay + vinyet kapalı;
  teşhis görüntüleri aksi halde okunamıyor) ve mevcut `bright` + `cam=x:z[:y[:ry]]`.
- `tools/aabb_probe.gd` düzeltildi: sahne ağaca eklendikten sonra 3 kare bekliyor
  (önceden `_init`'te çalışıp global transform'ları çözemiyordu).
- Doğrulanan görüntüler: Hub lounge (iki kanepe + sandalye), Hub saha ofisi
  (masa + terminal + ofis sandalyeleri). Ölçek/yön doğru.

### 3.4 Hikâye/metin yeniden yazımı — BİTTİ (bu oturumda)

- `docs/HIKAYE.md` baştan yazıldı: iki katmanlı anlatı (otel trajedisi + Code Yellow saha
  sözleşmesi). Kanon düzeltmeleri: eşik amnezisi kuralı (ritüeller hatırlanır, isimler
  kaybolur), "otelin basamaklarındaki iki oğlan — ağabeyim ve ben", ağabeyin 10 yıl önce
  personel olarak kaydolması, terminalin sözleşme öncesi GUEST / sonrası OPERATOR demesi,
  B1-07 gece bekçisinin kayıp çalışan olması, funding/ekipman/EOD/"daha derin kapı" kuralları.
- Sözleşme tablosu (id → hedef → ödül) HIKAYE'ye işlendi:
  `camcorders`, `photo_entity`, `photo_objects`, `data`, `record`, `employee`.
- `lang.csv`: `forest_s2`, `room1_2`, `hub_1`, `hub_note_2` otel diline çekildi; **63 yeni
  `cy_*` anahtarı** eklendi (bildirim, giriş konuşması, sözleşme kabul/tamam, EOD, rozet,
  ekipman, foto/kayıt geri bildirimi, `cy_ui_*` terminal arayüz metinleri). Toplam **201
  anahtar**; `en/ar/tr` translation'ları yeniden üretildi (hepsi OK, 201 anahtar).
- `epi_*`/`garden_*` bağlantısı doğrulandı: `main_menu.gd` EPILOGUE sözlüğü zaten oynatıyor
  (HIKAYE'deki eski "bağlı değil" notu düzeltildi). G27 olarak planlanan `cy_epi`, EOD
  tamamlanınca aynı yola eklenecek (aşağıdaki görev sistemi adımında).

### 3.5 Code Yellow görev sistemi — BİTTİ (bu oturumda)

Durum makinesi: **locked → available → active → ready → filed**. "ready" = hedef doldu,
teslim bekliyor. Sözleşmeler (`globalTools/Objectives.gd`):

| id | hedef | ödül | bağımlılık |
|---|---|---|---|
| `cam` | 3 kamera | $500 | — |
| `photo_entity` | 1 varlık fotoğrafı | $750 | cam filed |
| `photo_objects` | 3 nesne fotoğrafı | $500 | cam filed |
| `data` | 100 birim (10 pickup × 10) | $500 | — |
| `record` | 1 kayıt | $1000 | photo_entity filed |
| `employee` | 1 çalışan (rozet) | $500 | photo_objects filed |

- **Autoload `Objectives`** (`globalTools/Objectives.gd` + `.tscn`), `project.godot`'a
  `GameState`'ten sonra eklendi. API: `accept/progress/file/end_of_day/buy/state/
  progress_value/target_value/short_name/title/is_operator/all_filed/record_seconds/
  task_active/is_filed`. Sinyaller: `changed`, `contract_filed(id)`, `eod_filed`.
- **Durum kalıcılığı** `GameState.cy_*`: `cy_intro_seen`, `cy_notice_seen`,
  `cy_notice_2_seen`, `cy_funding`, `cy_task_state`, `cy_task_progress`, `cy_equipment`,
  `cy_data`, `cy_photo_ids` (tekrar foto cezası), `cy_badge_found`, `cy_eod_done`,
  `cy_photos_taken`, `cy_cameras`.
- **Terminal** (`Scripts/cy_terminal.gd`, Hub'daki kontrol masasının üstünde): programatik
  CanvasLayer; W/S seçim, A/D sekme, E onay, Q/Esc kapat. Sekmeler CONTRACTS / EQUIPMENT /
  EOD / LOG OUT. Oyuncuyu dondurur (`interaction_locked`), imleci gösterir, ilk açılışta
  `cy_intro_1..3` tanıtım metnini gösterir; hum sesi + onay SFX.
- **Ekipman**: lens $600 (foto değeri ×1.25), battery $500 (kayıt 10 s → 6 s), rdf $800
  (veri kazancı ×1.5 → 15/pickup). `buy()` funding'den düşer, ikinci alım reddedilir.
- **Fotoğraf**: `V` (`cy_photo`) — oyuncunun bakış yönünde 35 m ışın (mask 1, Player RID
  hariç). Önce `photo_subject` grubundaki nesne, yoksa 9 m/35° içindeki en yakın varlık.
  Değer: nesne $40 / varlık $80 × netlik (1 − mesafe/14, min 0.3) × lens × tekrar 0.25;
  min $5, anında `cy_funding`'e eklenir ve sözleşme ilerlemesine yazılır.
- **Kayıt**: `R` (`cy_record`) — 9 m/35° içindeki varlığa basılı tut; 10 s (battery ile 6 s).
  REC göstergesi HUD'da.
- **HUD** (`Objectives` içinde programatik): sağ üstte funding + 6 sözleşme satırı, REC
  göstergesi, toast. Yalnız Backrooms sahnelerinde görünür; `changed` ile kirlilik bayrağı
  üzerinden güncellenir.
- **Dünya nesneleri** (`tools/gen_levels.py`):
  - `inspect_item.gd`: yeni `task_id/task_amount/task_unique`; sözleşme aktif değilse
    `cy_need_contract`, teslim edildiyse `cy_no_order` der ve nesneyi **tüketmez**.
  - Kamera: L0 (9,5) `cy_cam_1`, L1 (5,11) `cy_cam_2`, L2 (3,11) `cy_cam_3` → +1 kamera.
  - Veri: L0 (5,5),(11,11),(1,11) · L1 (11,11),(13,3),(1,7) · L2 (9,5),(1,7),(5,9) ·
    Hub (3,7) → +10 birim (RDF ile 15).
  - Rozet: L2 (11,9) `Cy_WalkieTalkie` + `Scripts/cy_badge.gd`; çalışan sözleşmesi yoksa
    `cy_need_contract` deyip yerinde kalır.
  - İki aşamalı uyarı: L0 (3,3) `cy_notice` → `cy_notice_2`.
  - Fotoğraf hedefleri (`Scripts/cy_photo_subject.gd`, grup `photo_subject`, meta
    `subject_id`/`subject_kind=prop`): L0 vending/cork/cutout, L1 locker/conveyor/rdd,
    L2 pipe/locker/vending, Hub cork/crt/cutout. Varlıklar `backrooms_entity.gd` içinde
    `_ready`'de aynı gruba `subject_kind=entity` ile katılır.
- **EOD**: altı sözleşme de filed olunca terminalde açılır; `cy_eod_done` yazılır,
  `cy_eod` konuşması oynar. `assets/main/main_menu.gd` epilogu `cy_eod_done` ise `cy_epi`
  repliğini de ekler.
- **Metin**: 6 yeni `cy_ui_*` anahtarı (`data`, `objects`, `recovery`, `locked`,
  `eod_locked`, `reward`) → toplam **207 anahtar × 3 dil**, translation'lar yeniden üretildi.
- **Test**: `tools/test_cy.tscn` uçtan uca 49 kontrol (zincir, ödüller, funding, ekipman,
  RDF 15, battery 6 s, gerçek ışınla `cy_conveyor` fotoğrafı, varlık grup/meta, 6 s kayıt,
  EOD, terminal aç/kapa + oyuncu dondurma). Sonuç: **49/49 PASS, çıkış 0**.

### 3.6 Doğrulama turu — BİTTİ (bu oturumda)

Zincir sırasıyla koşuldu; hepsi temiz:

| adım | komut | sonuç |
|---|---|---|
| smoke | `--headless --quit-after 3` | çıkış 0; yalnız bilinen 4 ObjectDB / 2 resource sızıntı uyarısı |
| audit_chain | `python3 tools/audit_chain.py` | 40 sahne / 15 kapı / 40 bayrak, **0 hata** |
| probe | `tools/probe.tscn -- spawns ...` | 12 spawn'ın hepsi `ok` (zemin 0.000, blok yok) |
| test_cy | `tools/test_cy.tscn` | **49/49 PASS** |
| lang audit | kullanılmayan anahtar taraması | 12 kullanılmayan anahtar; hepsi eski otel anahtarları, **hiç `cy_*` yok** |

- Probe'daki `Player -> zemin=3.100 (ceiling)` satırı bilinen ışın tuhaflığıdır (oyuncunun
  aşağı ışını tavana çarpıyor); spawn satırları belirleyicidir ve hepsi temiz.
- **Görsel doğrulama** (`shot.gd` yeni `open=terminal` bayrağıyla):
  - `/tmp/cy_terminal_a.png` — Hub terminali açık: logo, GUEST, FUNDS $0, CONTRACTS
    sekmesi, CAM/DATA "ACCEPT", diğerleri LOCKED, tanıtım metni. Yerleşim/okunurluk iyi.
  - `/tmp/cy_l0_notice2_a.png` — L0 iki aşamalı uyarı kâğıdı, standın üstünde.
  - `/tmp/cy_l0_cam_a.png` — L0 kamerası (camcorder) masanın üstünde.
  - `/tmp/cy_l2_badge3_a.png` — L2 rozeti (telsiz) koridor standında, net görünüyor.
  - `/tmp/cy_l1_conveyor_a.png` — L1 konveyör fotoğraf hedefi (kadraj yakın; hedef
    `photo_subject` olarak yerinde).
- Not: P2 (Level2) beyaz duvarlarında `bright` aşırı pozlama yapıyor; bu seviyelerde
  `nocrt` ile birlikte `bright` **kullanmadan** çekmek gerekiyor. Bu bulgu README'ye işlendi.

## 4. Görev sistemi (Code Yellow) — envanter özeti

6 görev tipi (BP_TaskSystem'den):

| görev | hedef | ödül |
|---|---|---|
| Kamera yerleştir (PlaceCamcorders) | N kamera | $500 |
| Varlık kaydet (RecordEntity) | Lifeform kaydı | $500 |
| Fotoğraf çek (TakePictureEntity) | POI/Lifeform etiketli foto | $500 |
| Araştırma verisi topla (CollectResearchData) | N veri | $1000 |
| Çalışanı kurtar (RecoverEmployee) | kayıp çalışan | $750 |
| Görev tamamla (genel) | — | $500 |

- Terminal: görev kabul/teslim, ekipman satın alma, funding/EOD akışı.
- Fotoğraf değerleme: POI/lifeform etiketi + netlik/mesafe kuralları.

## 5. Sıradaki adımlar (sırayla)

1. ~~Ses çıkarma testi → dönüştürücü.~~ **BİTTİ** (116/116 OGG).
2. ~~Mesh çıkarma testi.~~ **BİTTİ** (202/202 OBJ).
3. ~~Toplu dönüşüm → `texdump2/`, `sounddump/`, `meshdump/`.~~ **BİTTİ** (161 PNG, 116 OGG, 202 OBJ).
4. ~~Medyayı TLG `assets/backrooms/src/` + `build_assets.gd` hattına ekle.~~ **BİTTİ**
   (49 mesh / 29 doku / 35 ses; pivot+boyut normalizasyonu; prop transform ve collision
   hataları düzeltildi — bkz. 3.1–3.3).
5. ~~Hikâye yeniden yazımı (`docs/HIKAYE.md`, `lang.csv` TR/EN/AR) — tutarsızlıkları düzelt.~~ **BİTTİ**
   (bkz. 3.4: HIKAYE baştan yazıldı, 63 `cy_*` anahtarı eklendi, 201 anahtar × 3 dil).
6. ~~Görev sistemi entegrasyonu (flags, inspect_item sayaçları, terminal UI, ödüller).~~ **BİTTİ**
   (bkz. 3.5: Objectives autoload, terminal, foto/kayıt, ekipman, HUD, EOD, epilog;
   `test_cy` 49/49 PASS).
7. ~~Doğrulama: smoke → audit_chain → probe → shot; README/docs güncelle.~~ **BİTTİ**
   (bkz. 3.6: 0 hata, 12/12 spawn ok, 49/49 test, görseller alındı; README güncel).

Tüm planlı adımlar tamamlandı. Açık kalan tek iş isteğe bağlı: `tools/test_cy.tscn`
dışında gerçek oynanışta uçtan uca bir tur (kamera kur → foto → kayıt → rozet → EOD)
elle oynanıp denenebilir; mantık testi bunu headless kapsıyor.

## 6. Önemli dosyalar

- `docs/HIKAYE.md` — hikâye
- `docs/EKLEMELER.md` — eklemeler (G00–G28)
- `docs/BILINEN_SORUNLAR.md`, `docs/EDITORDEN_YAPILACAKLAR.md`
- `tools/gen_levels.py`, `tools/build_assets.gd`, `tools/audit_chain.py`
- `globalTools/Objectives.gd` — sözleşme durum makinesi + HUD + foto/kayıt
- `Scripts/cy_terminal.gd`, `Scripts/cy_badge.gd`, `Scripts/cy_photo_subject.gd`
- `tools/test_cy.tscn` — uçtan uca görev sistemi testi
- `Scripts/GameState.gd`, `Scripts/inspect_item.gd`, `Scripts/Speech.gd`
- Backrooms: `/root/backrooms/manifest/asset_manifest.jsonl`, `/root/backrooms/extracted/`

## 7. G28 — Bodrum servis katı (tamamlandı)

Alt bodrum yeniden döşendi (G28). Dekoratör `Scripts/basement_service_floor.gd`
`basement.gd` içinden `ServiceFloor` olarak ekleniyor. Temel sahnede görünür
bölme yoktu; z≈4.7 bariyeri görünmez `wall2` collider'ıydı. G28'de gerçek
bölme (mesh+collider), batı koridoru ve doğu şeritli servis geçidi kuruldu;
oyuncu gövdesi ~1 m geniş olduğu için ikinci geçiş zorunluydu. `wall1/2/3`
Reset2 sonrası da kapalı; GLB yer tutucuları gizlendi. `lang.csv` 207 anahtar
(üç dil), yürüyüş testi + `test_reset2` + `test_monster` + `test_cy` geçiyor.

Ayrıntılı kayıt: **`docs/BODRUM_SERVIS_KATI_DEVIR.md`** (§0 güncel özet).

## 8. 2026-10-25 akşamı — animasyon, ekipman ve korku sahneleri

- **Animasyon/ses:** Lifeform1 idle/yürüyüş/lunge + adım/nefes/atak sesleri;
  Lifeform2 crawler (zikzak + hız burst, Hub stalker); Hazmat viewmodel
  (Backrooms'a özel kollar, foto/kayıt pozları); kapı menteşesi + ses;
  terminal açılış scale/flicker; epilog otel karesi + CRT.
- **L1 korku:** uzun koridorda ışık karartma + uzak siluet; çıkış koridorunda
  arkadan nefes. Gerilim ağırlıklı, kovalamaca/jumpscare yok; tek seferlik
  `l1_blackout_seen` / `l1_breath_seen`.
- **Doğrulama:** `test_flagpush, test_monster, test_reset2, test_service_walk,
  test_entity, test_hubnote, test_cy, test_story, test_anim, test_scares` +
  menü yükleme + `audit_chain` → 0 hata. Kareler 11–16:
  `/storage/emulated/0/Download/tlg-shots/`.
- **Açık/risk:** UE AnimSequence mapping yok (74 dosya `/root/backrooms`);
  `L1Scares` `level1.tscn`'e elle eklendi, `gen_levels.py`'ye taşınmalı.
