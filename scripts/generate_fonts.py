"""
Generate anti-aliased Garmin Connect IQ BMFont (.fnt + 8-bit grayscale .png)
and crisp launcher_icon.png for Venu 4 (45mm, 454x454 AMOLED).
"""

import math
import os
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ASSETS_FONTS = ROOT / "assets" / "fonts"
OUT_FONTS = ROOT / "watchface" / "resources" / "fonts"
OUT_DRAWABLES = ROOT / "watchface" / "resources" / "drawables"

OUTFIT_BOLD = ASSETS_FONTS / "Outfit-Bold.ttf"
OUTFIT_MED = ASSETS_FONTS / "Outfit-Medium.ttf"
JB_SEMI = ASSETS_FONTS / "JetBrainsMono-SemiBold.ttf"
CJK_BOLD = Path(r"C:\Windows\Fonts\msyhbd.ttc")
CJK_REG = Path(r"C:\Windows\Fonts\msyh.ttc")


def is_cjk(ch: str) -> bool:
    code = ord(ch)
    return (0x4E00 <= code <= 0x9FFF) or (0x3000 <= code <= 0x303F)


def generate_bmfont(
    name: str,
    chars: str,
    latin_font_path: Path,
    latin_size: int,
    cjk_font_path: Path | None = None,
    cjk_size: int | None = None,
    padding: int = 3,
    tabular_digits: bool = False,
):
    OUT_FONTS.mkdir(parents=True, exist_ok=True)
    latin_font = ImageFont.truetype(str(latin_font_path), latin_size)
    cjk_font = (
        ImageFont.truetype(str(cjk_font_path), cjk_size or latin_size)
        if cjk_font_path
        else None
    )

    ascent, descent = latin_font.getmetrics()
    line_height = ascent + descent
    base = ascent

    # Deduplicate preserving order
    unique_chars = list(dict.fromkeys(chars))

    glyphs = []
    for ch in unique_chars:
        font = cjk_font if (cjk_font and is_cjk(ch)) else latin_font
        if ch == " ":
            adv = max(4, int(round(latin_font.getlength(" "))))
            glyphs.append(
                {
                    "id": ord(ch),
                    "ch": ch,
                    "img": None,
                    "w": 0,
                    "h": 0,
                    "xoff": 0,
                    "yoff": 0,
                    "xadv": adv,
                }
            )
            continue

        adv = int(round(font.getlength(ch)))
        # Render onto generous temporary canvas using baseline anchor ("ls")
        tmp_w = max(latin_size * 3, adv * 3, 64)
        tmp_h = max(line_height * 3, 64)
        origin_x = tmp_w // 3
        origin_y = tmp_h // 2 + base // 2

        tmp = Image.new("L", (tmp_w, tmp_h), 0)
        draw = ImageDraw.Draw(tmp)
        draw.text((origin_x, origin_y), ch, fill=255, font=font, anchor="ls")

        bbox = tmp.getbbox()
        if bbox is None:
            glyphs.append(
                {
                    "id": ord(ch),
                    "ch": ch,
                    "img": None,
                    "w": 0,
                    "h": 0,
                    "xoff": 0,
                    "yoff": 0,
                    "xadv": max(adv, 4),
                }
            )
            continue

        x0, y0, x1, y1 = bbox
        # Add 1px safety border for anti-aliasing fringes
        x0 = max(0, x0 - 1)
        y0 = max(0, y0 - 1)
        x1 = min(tmp_w, x1 + 1)
        y1 = min(tmp_h, y1 + 1)

        crop = tmp.crop((x0, y0, x1, y1))
        w, h = crop.size
        xoff = x0 - origin_x
        xadv = max(adv, w + xoff)
        # yoffset relative to top of line (origin_y - base is line top)
        yoff = y0 - (origin_y - base)

        glyphs.append(
            {
                "id": ord(ch),
                "ch": ch,
                "img": crop,
                "w": w,
                "h": h,
                "xoff": xoff,
                "yoff": yoff,
                "xadv": xadv,
            }
        )

    if tabular_digits:
        digit_ws = [g["w"] for g in glyphs if "0" <= g["ch"] <= "9"]
        slot_w = max(digit_ws) + 3 if digit_ws else 0
        for g in glyphs:
            if "0" <= g["ch"] <= "9":
                g["xoff"] = (slot_w - g["w"]) // 2 + (2 if g["ch"] == "1" else 0)
                g["xadv"] = slot_w

    # Shelf-pack into a compact texture atlas (width <= 512 or 1024)
    rendered = [g for g in glyphs if g["img"] is not None]
    total_area = sum((g["w"] + padding) * (g["h"] + padding) for g in rendered)
    atlas_w = 512 if total_area < 200_000 else 1024

    # Sort tallest first for compact shelf packing
    pack_order = sorted(rendered, key=lambda g: g["h"], reverse=True)
    cx, cy, row_h = padding, padding, 0
    for g in pack_order:
        if cx + g["w"] + padding > atlas_w:
            cx = padding
            cy += row_h + padding
            row_h = 0
        g["ax"] = cx
        g["ay"] = cy
        cx += g["w"] + padding
        row_h = max(row_h, g["h"])

    atlas_h = max(32, cy + row_h + padding)
    # Round height up to multiple of 4 for clean PNG encoding
    atlas_h = ((atlas_h + 3) // 4) * 4

    atlas = Image.new("L", (atlas_w, atlas_h), 0)
    for g in pack_order:
        atlas.paste(g["img"], (g["ax"], g["ay"]))

    png_name = f"{name}.png"
    fnt_path = OUT_FONTS / f"{name}.fnt"
    png_path = OUT_FONTS / png_name
    atlas.save(png_path, format="PNG")

    lines = [
        f'info face="{name}" size={latin_size} bold=1 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=2,2 outline=0',
        f"common lineHeight={line_height} base={base} scaleW={atlas_w} scaleH={atlas_h} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4",
        f'page id=0 file="{png_name}"',
        f"chars count={len(glyphs)}",
    ]

    for g in glyphs:
        ax = g.get("ax", 0)
        ay = g.get("ay", 0)
        lines.append(
            f"char id={g['id']} x={ax} y={ay} width={g['w']} height={g['h']} "
            f"xoffset={g['xoff']} yoffset={g['yoff']} xadvance={g['xadv']} page=0 chnl=15"
        )

    fnt_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"GENERATED {name}: {len(glyphs)} chars, atlas {atlas_w}x{atlas_h}")


def generate_launcher_icon():
    OUT_DRAWABLES.mkdir(parents=True, exist_ok=True)
    # Render at 4x (240x240) then downsample to 60x60 for crisp anti-aliased launcher icon
    s = 240
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    pad = 12
    # Pure black circular face
    d.ellipse([pad, pad, s - pad, s - pad], fill=(0, 0, 0, 255))
    # Night ring
    r_pad = 22
    d.arc([r_pad, r_pad, s - r_pad, s - r_pad], start=0, end=360, fill=(72, 80, 96, 255), width=12)
    # Daytime bright arc (top half)
    d.arc([r_pad, r_pad, s - r_pad, s - r_pad], start=190, end=350, fill=(242, 245, 250, 255), width=16)
    # Signature orange-red cursor dot at ~10:30
    ang = math.radians(-115)
    rad = (s / 2) - r_pad - 7
    dx = s / 2 + math.cos(ang) * rad
    dy = s / 2 + math.sin(ang) * rad
    d.ellipse([dx - 16, dy - 16, dx + 16, dy + 16], fill=(255, 90, 38, 255))
    # Minimal "10" center mark
    font = ImageFont.truetype(str(OUTFIT_BOLD), 78)
    d.text((s / 2, s / 2 + 4), "10", fill=(247, 248, 250, 255), font=font, anchor="mm")

    icon = img.resize((65, 65), Image.Resampling.LANCZOS)
    icon_path = OUT_DRAWABLES / "launcher_icon.png"
    icon.save(icon_path, format="PNG")
    print(f"GENERATED launcher_icon.png: 65x65")


if __name__ == "__main__":
    ui_chars = (
        " 0123456789,./:-°%·hm"
        "月日周一二三四五六步电量晴多云阴小中大雨雷雪雾霾风夜无出落距剩已入明"
    )

    # 1. Hero digits (Outfit Bold, tight equal-width tabular slots)
    generate_bmfont("time_134", "0123456789", OUTFIT_BOLD, 134, tabular_digits=True)
    generate_bmfont("time_116", "0123456789", OUTFIT_BOLD, 116, tabular_digits=True)

    # 2. Digital seconds (JetBrains Mono SemiBold, strict equal-width tabular slots)
    generate_bmfont("sec_28", "0123456789", JB_SEMI, 28, tabular_digits=True)

    # 3. Clean UI typography (Outfit digits + Microsoft YaHei CJK)
    generate_bmfont("ui_28", ui_chars, OUTFIT_BOLD, 28, CJK_BOLD, 27)
    generate_bmfont("ui_24", ui_chars, OUTFIT_BOLD, 24, CJK_BOLD, 23)
    generate_bmfont("ui_20", ui_chars, OUTFIT_MED, 20, CJK_REG, 19)

    # 4. Launcher icon
    generate_launcher_icon()
