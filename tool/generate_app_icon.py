from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
RADIUS = 220
BG1 = (255, 138, 101, 255)  # AppColors.primaryOrange
BG2 = (255, 171, 145, 255)  # AppColors.lightOrange


def lerp(a: int, b: int, t: float) -> int:
    return int(a + (b - a) * t)


def gradient_diagonal(size: int, c1: tuple[int, int, int, int], c2: tuple[int, int, int, int]) -> Image.Image:
    img = Image.new("RGBA", (size, size))
    px = img.load()
    max_v = (size - 1) * 2
    for y in range(size):
        for x in range(size):
            t = (x + y) / max_v
            px[x, y] = (
                lerp(c1[0], c2[0], t),
                lerp(c1[1], c2[1], t),
                lerp(c1[2], c2[2], t),
                255,
            )
    return img


def draw_brush(draw: ImageDraw.ImageDraw, color: tuple[int, int, int, int], dx: int = 0, dy: int = 0) -> None:
    # Brush handle
    draw.line((360 + dx, 650 + dy, 650 + dx, 360 + dy), fill=color, width=78, joint="curve")

    # Ferrule
    draw.polygon(
        [(620 + dx, 335 + dy), (690 + dx, 265 + dy), (750 + dx, 325 + dy), (680 + dx, 395 + dy)],
        fill=color,
    )

    # Brush tip
    draw.polygon(
        [(745 + dx, 320 + dy), (820 + dx, 245 + dy), (840 + dx, 265 + dy), (765 + dx, 340 + dy)],
        fill=color,
    )

    # End cap
    draw.ellipse((300 + dx, 610 + dy, 390 + dx, 700 + dy), fill=color)

    # Cut corners slightly for cleaner silhouette.
    draw.polygon([(812 + dx, 252 + dy), (842 + dx, 222 + dy), (858 + dx, 238 + dy), (828 + dx, 268 + dy)], fill=color)


def main() -> None:
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))

    # Soft shadow behind rounded square.
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_draw.rounded_rectangle(
        (120, 140, SIZE - 120, SIZE - 100),
        radius=RADIUS,
        fill=(255, 138, 101, 90),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(24))
    canvas.alpha_composite(shadow)

    # Rounded-square gradient background.
    bg = gradient_diagonal(SIZE, BG1, BG2)
    mask = Image.new("L", (SIZE, SIZE), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle((120, 120, SIZE - 120, SIZE - 120), radius=RADIUS, fill=255)

    rounded = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    rounded.paste(bg, (0, 0), mask)
    canvas.alpha_composite(rounded)

    draw = ImageDraw.Draw(canvas)
    draw_brush(draw, (255, 255, 255, 255))

    out_path = "assets/icon/app_logo.png"
    canvas.save(out_path, format="PNG")
    print(f"Generated {out_path}")

    # Adaptive foreground icon (transparent background, centered brush with safe margins).
    fg = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(fg)
    draw_brush(fg_draw, (255, 255, 255, 255), dx=-40, dy=20)
    fg_path = "assets/icon/app_logo_fg.png"
    fg.save(fg_path, format="PNG")
    print(f"Generated {fg_path}")

    # Android 13 monochrome layer (single opaque shape on transparent background).
    mono = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    mono_draw = ImageDraw.Draw(mono)
    draw_brush(mono_draw, (255, 255, 255, 255), dx=-40, dy=20)
    mono_path = "assets/icon/app_logo_mono.png"
    mono.save(mono_path, format="PNG")
    print(f"Generated {mono_path}")


if __name__ == "__main__":
    main()
