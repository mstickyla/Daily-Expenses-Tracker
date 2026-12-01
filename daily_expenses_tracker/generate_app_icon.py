from pathlib import Path

from PIL import Image, ImageDraw


SIZE = 1024
SCALE = 3
INK = (61, 103, 126, 255)
PINK = (248, 177, 188, 255)
PINK_SHADE = (232, 137, 157, 255)
PALE_PINK = (255, 218, 223, 255)
GOLD = (255, 204, 91, 255)


def unit(value):
    return round(value * SCALE)


def bounds(values):
    return tuple(unit(value) for value in values)


def draw_mark(draw):
    width = unit(18)

    draw.polygon(bounds((318, 457, 322, 245, 475, 390)), fill=PINK_SHADE, outline=INK, width=width)
    draw.polygon(bounds((545, 390, 701, 245, 698, 458)), fill=PINK_SHADE, outline=INK, width=width)
    draw.polygon(bounds((346, 386, 350, 298, 417, 372)), fill=PALE_PINK)
    draw.polygon(bounds((592, 373, 669, 299, 667, 389)), fill=PALE_PINK)

    draw.rounded_rectangle(bounds((319, 701, 444, 844)), radius=unit(48), fill=PINK_SHADE, outline=INK, width=width)
    draw.rounded_rectangle(bounds((580, 701, 705, 844)), radius=unit(48), fill=PINK_SHADE, outline=INK, width=width)
    draw.ellipse(bounds((229, 365, 795, 803)), fill=PINK, outline=INK, width=width)

    draw.rounded_rectangle(bounds((429, 404, 595, 430)), radius=unit(13), fill=INK)

    draw.ellipse(bounds((405, 481, 451, 536)), fill=INK)
    draw.ellipse(bounds((573, 481, 619, 536)), fill=INK)
    draw.ellipse(bounds((416, 489, 430, 505)), fill=(255, 255, 255, 255))
    draw.ellipse(bounds((584, 489, 598, 505)), fill=(255, 255, 255, 255))

    draw.ellipse(bounds((437, 545, 587, 673)), fill=PALE_PINK, outline=INK, width=unit(12))
    draw.ellipse(bounds((474, 591, 496, 619)), fill=INK)
    draw.ellipse(bounds((528, 591, 550, 619)), fill=INK)
    draw.ellipse(bounds((357, 580, 406, 617)), fill=(239, 133, 157, 165))
    draw.ellipse(bounds((618, 580, 667, 617)), fill=(239, 133, 157, 165))

    draw.ellipse(bounds((664, 208, 832, 376)), fill=GOLD, outline=INK, width=width)
    draw.ellipse(bounds((680, 224, 816, 360)), outline=(255, 241, 184, 255), width=unit(10))
    draw.rounded_rectangle(bounds((734, 261, 760, 323)), radius=unit(10), fill=INK)

    draw.polygon(bounds((170, 422, 183, 389, 196, 422, 230, 435, 196, 448, 183, 481, 170, 448, 137, 435)),
                 fill=(255, 255, 255, 255))
    draw.polygon(bounds((803, 522, 813, 498, 823, 522, 847, 532, 823, 542, 813, 566, 803, 542, 779, 532)),
                 fill=(255, 255, 255, 255))


def make_icon(with_background):
    canvas_size = unit(SIZE)
    image = Image.new('RGBA', (canvas_size, canvas_size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    if with_background:
        top = (226, 246, 255)
        bottom = (170, 221, 247)
        for y in range(SIZE):
            ratio = y / (SIZE - 1)
            color = tuple(round(top[channel] + (bottom[channel] - top[channel]) * ratio) for channel in range(3))
            draw.rectangle((0, unit(y), canvas_size, unit(y + 1)), fill=(*color, 255))
        draw.ellipse(bounds((69, 84, 955, 970)), fill=(101, 167, 193, 75))
        draw.ellipse(bounds((69, 68, 955, 954)), fill=(249, 253, 255, 255))

    draw_mark(draw)
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def main():
    assets = Path(__file__).parent / 'assets'
    assets.mkdir(exist_ok=True)
    make_icon(with_background=True).save(assets / 'app_icon.png', optimize=True)
    make_icon(with_background=False).save(assets / 'app_icon_foreground.png', optimize=True)
    print(f'Generated launcher icon assets in {assets}')


if __name__ == '__main__':
    main()