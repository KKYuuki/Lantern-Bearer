# Enemy Animation Frame Audit (2.7H-40J-7)

Read-only audit of the eight extracted enemy strips. Frame boundaries detected via alpha column-projection (gap >= 4px); wide merged segments (>200px) subdivided at internal alpha valleys and flagged UNCERTAIN. Categories are *likely* assignments from ASCII silhouette/pose analysis — confirm visually before building SpriteFrames.

Legend: **H**=High, **M**=Medium, **L**=Low confidence. `effect` = standalone VFX/projectile candidate, not a character pose.

## CorruptedKnight — `assets/enemies/floor4/CorruptedKnight.png` (1535×121)

| # | X range | W×H | Likely category | Conf | Notes |
|---|---------|-----|-----------------|------|-------|
| 1 | 31–174 | 144×121 | Idle | M | upright knight, blade lowered |
| 2 | 184–306 | 123×121 | Walk | M | slight lean, follow-through |
| 3 | 314–417 | 104×121 | Walk | M | stride variant |
| 4 | 426–520 | 95×121 | Attack | H | huge horizontal blade arc |
| 5 | 531–636 | 106×121 | Attack | H | slash streak across body |
| 6 | 662–772 | 111×121 | Attack | M | lunge + extended weapon |
| 7 | 785–958 | 174×121 | Attack? | L | two figures — lunging pose + afterimage; possible merged pair |
| 8 | 967–1080 | 114×121 | Attack (effect) | M | pure horizontal streak, character dissolving into it |
| 9 | 1108–1194 | 87×121 | effect | H | wide slash arc / impact wave |
| 10 | 1200–1223 | 24×52 | effect | H | spark pair (hit flash) |
| 11 | 1249–1349 | 101×96 | Hurt or Death | L | upper-body collapse |
| 12 | 1359–1524 | 166×77 | Death | M | standing + fallen figure side-by-side |

Missing: clear dedicated Hurt flinch; Walk cycle may be only 2 frames.

## ShadowWraith — `assets/enemies/floor4/ShadowWraith.png` (1535×125)

| # | X range | W×H | Likely category | Conf | Notes |
|---|---------|-----|-----------------|------|-------|
| 1 | 39–150 | 112×125 | Idle | M | wispy upright wraith |
| 2 | 192–288 | 97×125 | Walk | M | draped pose shift |
| 3 | 315–404 | 90×125 | Walk | L | lean variant |
| 4 | 431–511 | 81×125 | Attack | H | large circular burst around wraith |
| 5 | 538–605 | 68×125 | Attack | H | arc slash |
| 6 | 664–793 | 130×122 | Attack | M | wraith + claw rake streak |
| 7 | 816–951 | 136×118 | Attack | M | wraith + projectile streak |
| 8 | 968–1080 | 113×125 | Attack | M | wraith + horizontal slash |
| 9 | 1114–1208 | 95×124 | Attack or Walk | L | forward hunch |
| 10 | 1264–1331 | 68×120 | effect | M | circular burst, minimal body |
| 11 | 1374–1436 | 63×118 | Hurt/Death | L | dissolve scatter |
| 12 | 1454–1518 | 65×111 | Death | M | chaotic dissolve particles |

Missing: clear Hurt; Walk may be 1–2 frames.

## ThornBeast — `assets/enemies/floor4/ThornBeast.png` (1524×113)

| # | X range | W×H | Likely category | Conf | Notes |
|---|---------|-----|-----------------|------|-------|
| 1 | 8–145 | 138×113 | Idle | M | bulky beast mass |
| 2 | 169–294 | 126×113 | Walk | M | bounding pose |
| 3 | 302–409 | 108×109 | Walk | L | stride variant |
| 4 | 419–519 | 101×113 | Walk/Attack | L | paw swipe begins |
| 5 | 526–626 | 101×113 | Walk | L | mid-stride |
| 6 | 642–784 | 143×113 | Attack | M | extended reach + impact |
| 7 | 790–977 | 188×113 | Attack? | L | UNCERTAIN — beast + small secondary masses; may be 2 merged frames |
| 8 | 978–1070 | 93×113 | effect | M | UNCERTAIN — curved thorn-volley streak |
| 9 | 1084–1214 | 131×113 | Attack | M | beast + extended thorns |
| 10 | 1245–1346 | 102×101 | Attack or Hurt | L | rearing/tall pose |
| 11 | 1358–1435 | 78×111 | effect | H | horizontal thorn wall only |
| 12 | 1441–1511 | 71×110 | Death (effect) | L | sparse top-corner particles |

Missing: clean Hurt; frame 7 boundary uncertain.

## CursedArcher — `assets/enemies/floor4/CursedArcher.png` (1496×123)

| # | X range | W×H | Likely category | Conf | Notes |
|---|---------|-----|-----------------|------|-------|
| 1 | 8–103 | 96×123 | Idle | M | archer upright |
| 2 | 163–241 | 79×123 | Walk | L | draw stance |
| 3 | 286–355 | 70×123 | Attack | H | bow fully drawn, aim arc |
| 4 | 387–465 | 79×123 | Attack | H | release + arrow streak |
| 5 | 504–576 | 73×123 | Attack | M | follow-through |
| 6 | 633–736 | 104×121 | Attack | H | horizontal bolt beam |
| 7 | 767–873 | 107×123 | Attack | M | archer + streak |
| 8 | 906–1017 | 112×123 | Attack | M | archer + streak variant |
| 9 | 1078–1181 | 104×123 | Hurt? | L | recoil lean |
| 10 | 1232–1315 | 84×121 | effect | M | large burst, weak body |
| 11 | 1325–1485 | 161×123 | Death | M | archer + dissolving second figure |

Missing: clear Hurt; Walk likely 1 frame.

## SpectralMage — `assets/enemies/floor5/SpectralMage.png` (1502×116)

| # | X range | W×H | Likely category | Conf | Notes |
|---|---------|-----|-----------------|------|-------|
| 1 | 14–102 | 89×116 | Idle | M | robed mage |
| 2 | 158–261 | 104×116 | Walk | M | staff-bearing stride |
| 3 | 284–368 | 85×116 | Attack | H | circular nova burst |
| 4 | 386–484 | 99×116 | Attack | M | mage + bolt streak |
| 5 | 510–594 | 85×116 | Attack | M | streak variant |
| 6 | 633–731 | 99×116 | Attack | M | streak variant |
| 7 | 761–917 | 157×106 | Attack | M | mage + detailed orb/projectile |
| 8 | 921–1026 | 106×116 | Attack | M | streak variant |
| 9 | 1069–1192 | 124×116 | Attack | M | streak variant |
| 10 | 1224–1331 | 108×116 | Attack | M | burst variant |
| 11 | 1347–1435 | 89×101 | Hurt/Death | L | collapse |
| 12 | 1440–1491 | 52×106 | effect | M | particle burst only |

Missing: clear Hurt; Walk likely 1 frame; many attack variants.

## MemoryDevourer — `assets/enemies/floor5/MemoryDevourer.png` (1522×98)

| # | X range | W×H | Likely category | Conf | Notes |
|---|---------|-----|-----------------|------|-------|
| 1 | 17–143 | 127×98 | Idle | M | amorphous mass |
| 2 | 179–287 | 109×98 | Walk | M | shifting blob |
| 3 | 306–403 | 98×98 | Walk | L | pose variant |
| 4 | 417–511 | 95×98 | Walk | L | pose variant |
| 5 | 526–621 | 96×98 | Attack | L | lunge shape |
| 6 | 654–760 | 107×98 | Attack | L | extended mass |
| 7 | 782–1073 | 292×98 | effect? | L | UNCERTAIN — row of ~4 small figure-like columns (devoured souls?) or merged frames |
| 8 | 1107–1210 | 104×98 | Attack | L | mass + streak |
| 9 | 1249–1343 | 95×98 | Attack | L | streak variant |
| 10 | 1379–1448 | 70×98 | effect | L | scribble burst |
| 11 | 1460–1508 | 49×98 | effect | L | sparse particles (death?) |

Missing: reliable Idle/Walk/Attack split — amorphous body makes poses ambiguous; frame 7 is the biggest uncertainty in the whole set.

## LanternWraith — `assets/enemies/floor5/LanternWraith.png` (1512×112)

| # | X range | W×H | Likely category | Conf | Notes |
|---|---------|-----|-----------------|------|-------|
| 1 | 12–121 | 110×112 | Idle | M | wraith + lantern glow |
| 2 | 161–259 | 99×112 | Walk | M | sway pose |
| 3 | 290–384 | 95×112 | Walk | L | sway variant |
| 4 | 414–506 | 93×112 | Walk | L | sway variant |
| 5 | 526–618 | 93×112 | Attack | L | lantern raise |
| 6 | 651–757 | 107×112 | Attack | M | wraith + orb streak |
| 7 | 793–952 | 160×112 | Attack | M | wraith + lantern projectile arc |
| 8 | 962–1050 | 89×109 | Attack | M | streak variant |
| 9 | 1101–1172 | 72×112 | effect | M | pure arc/streak |
| 10 | 1177–1192 | 16×98 | effect | H | tiny spark/orb |
| 11 | 1247–1337 | 91×112 | Hurt/Death | L | dissolve |
| 12 | 1356–1425 | 70×112 | effect | M | particle scatter |
| 13 | 1439–1504 | 66×85 | Death | L | final dissolve |

Missing: clear Hurt; Walk 3–4 sway frames.

## LichSentinel — `assets/enemies/floor5/LichSentinel.png` (1512×145) — LOWEST CONFIDENCE

| # | X range | W×H | Likely category | Conf | Notes |
|---|---------|-----|-----------------|------|-------|
| 1 | 8–144 | 137×145 | Idle | M | tall robed figure + staff |
| 2 | 155–275 | 121×145 | Idle/Walk | L | UNCERTAIN — robe variant |
| 3 | 276–499 | 224×145 | ? | L | UNCERTAIN — ~4 repeated columnar figures; possibly skeleton/mage adds or merged frames |
| 4 | 500–617 | 118×145 | Attack? | L | UNCERTAIN — robe + streak |
| 5 | 629–753 | 125×144 | Attack | L | robe + orb streak |
| 6 | 766–859 | 94×144 | Attack? | L | UNCERTAIN — mass + streak |
| 7 | 860–899 | 40×106 | effect | M | UNCERTAIN — pure horizontal streak |
| 8 | 900–1038 | 139×130 | ? | L | UNCERTAIN — complex multi-blob, likely merged frames/effects |
| 9 | 1067–1182 | 116×144 | Idle/Attack | L | tall figure + orb |
| 10 | 1223–1508 | 286×138 | ? | L | UNCERTAIN — row of ~4 small figures again (adds? death army?) |

Missing: reliable Walk/Hurt/Death; frames 3, 8, 10 probably contain multiple merged poses or summon effects — recommend manual re-slicing before use.

## Cross-enemy summary

- **Consistent pattern:** ~4–6 early upright/pose frames (Idle+Walk), ~4–7 mid frames with attack arcs/streaks/orbs (Attack), 1–2 late collapse/dissolve frames (Hurt/Death), plus standalone `effect` frames (sparks, bolts, particle bursts) that should likely be separate VFX, not character frames.
- **Missing everywhere:** dedicated Hurt flinch is not clearly identifiable in any sheet — may need reuse of a knockback pose or accept none.
- **Highest-risk sheets:** LichSentinel (frames 3/8/10 merged), MemoryDevourer (frame 7), ThornBeast (frame 7).
- **Recommended next step:** visually confirm contact sheets (`tools/enemy_contactsheets/*.png`), then approve per-enemy frame→animation maps before generating SpriteFrames.
