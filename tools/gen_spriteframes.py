import os

OUT = {
    "CorruptedKnight": dict(
        path="res://assets/enemies/floor4/CorruptedKnight.png",
        uid="uid://b7af0at2ib1hy", w=1535, h=121,
        anims={
            "idle":   ([(31,144)], 5.0, True),
            "walk":   ([(184,123),(314,104)], 8.0, True),
            "attack": ([(426,95),(531,106),(662,111)], 10.0, False),
            "death":  ([(1359,166)], 6.0, False),
        }),
    "ShadowWraith": dict(
        path="res://assets/enemies/floor4/ShadowWraith.png",
        uid="uid://c32yawi7jcf2u", w=1535, h=125,
        anims={
            "idle":   ([(39,112)], 5.0, True),
            "walk":   ([(192,97)], 8.0, True),
            "attack": ([(431,81),(538,68),(664,130),(816,136),(968,113)], 10.0, False),
            "death":  ([(1454,65)], 6.0, False),
        }),
    "CursedArcher": dict(
        path="res://assets/enemies/floor4/CursedArcher.png",
        uid="uid://hrwy3fp8p8to", w=1496, h=123,
        anims={
            "idle":   ([(8,96)], 5.0, True),
            "attack": ([(286,70),(387,79),(504,73),(633,104),(767,107),(906,112)], 10.0, False),
            "death":  ([(1325,161)], 6.0, False),
        }),
    "SpectralMage": dict(
        path="res://assets/enemies/floor5/SpectralMage.png",
        uid="uid://mmjc0b5b5ett", w=1502, h=116,
        anims={
            "idle":   ([(14,89)], 5.0, True),
            "walk":   ([(158,104)], 8.0, True),
            "attack": ([(284,85),(386,99),(510,85),(633,99),(761,157),(921,106),(1069,124),(1224,108)], 10.0, False),
        }),
    "LanternWraith": dict(
        path="res://assets/enemies/floor5/LanternWraith.png",
        uid="uid://dauuwwrmxo171", w=1512, h=112,
        anims={
            "idle":   ([(12,110)], 5.0, True),
            "walk":   ([(161,99)], 8.0, True),
            "attack": ([(651,107),(793,160),(962,89)], 10.0, False),
        }),
    "ThornBeast": dict(
        path="res://assets/enemies/floor4/ThornBeast.png",
        uid="uid://b7fvb84kw14yp", w=1524, h=113,
        anims={
            "idle":   ([(8,138)], 5.0, True),
            "walk":   ([(169,126),(302,108),(419,101),(526,101)], 8.0, True),
            "attack": ([(642,143),(1084,131),(1245,102)], 10.0, False),
        }),
    "MemoryDevourer": dict(
        path="res://assets/enemies/floor5/MemoryDevourer.png",
        uid="uid://dmvt2281fdn10", w=1522, h=98,
        anims={
            "idle":   ([(17,127)], 5.0, True),
            "walk":   ([(179,109),(306,98),(417,95)], 8.0, True),
            "attack": ([(526,96),(654,107),(1107,104),(1249,95)], 10.0, False),
        }),
    "LichSentinel": dict(
        path="res://assets/enemies/floor5/LichSentinel.png",
        uid="uid://b2ra4w1fqqtu6", w=1512, h=145,
        anims={
            "idle":   ([(8,137)], 5.0, True),
            "attack": ([(500,118),(629,125),(766,94)], 10.0, False),
        }),
}

for name, cfg in OUT.items():
    lines = []
    lines.append('[gd_resource type="SpriteFrames" format=3]')
    lines.append("")
    lines.append(f'[ext_resource type="Texture2D" uid="{cfg["uid"]}" path="{cfg["path"]}" id="1_tex"]')
    lines.append("")

    subs = []
    anims = []
    for anim_name, (frames, speed, loop) in cfg["anims"].items():
        frame_entries = []
        for i, (x, w) in enumerate(frames):
            sid = f"AtlasTexture_{anim_name}_{i}"
            assert x + w <= cfg["w"], f"{name} {anim_name} frame {i} out of bounds"
            subs.append(f'[sub_resource type="AtlasTexture" id="{sid}"]')
            subs.append('atlas = ExtResource("1_tex")')
            subs.append(f"region = Rect2({x}, 0, {w}, {cfg['h']})")
            subs.append("")
            frame_entries.append('{\n"duration": 1.0,\n"texture": SubResource("%s")\n}' % sid)
        anims.append('{\n"frames": [%s],\n"loop": %d,\n"name": &"%s",\n"speed": %.1f\n}' % (
            ", ".join(frame_entries), 1 if loop else 0, anim_name, speed))

    lines.extend(subs)
    lines.append("[resource]")
    lines.append("animations = [%s]" % ", ".join(anims))
    lines.append("")

    outdir = os.path.dirname(cfg["path"].replace("res://", ""))
    outpath = os.path.join(outdir, name + "Frames.tres")
    with open(outpath, "w", newline="\n") as f:
        f.write("\n".join(lines))
    print("wrote", outpath)
