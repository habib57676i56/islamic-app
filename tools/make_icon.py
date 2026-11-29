import os, sys, math
from PIL import Image, ImageDraw, ImageFilter

S = 1024
def make():
    img = Image.new("RGB", (S, S))
    px = img.load()
    c1, c2 = (4, 28, 30), (16, 110, 84)
    for y in range(S):
        for x in range(S):
            t = (x * 0.4 + y * 0.6) / S
            px[x, y] = tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))
    img = img.convert("RGBA")

    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((200, 180, 824, 804), fill=(233, 196, 106, 70))
    glow = glow.filter(ImageFilter.GaussianBlur(90))
    img = Image.alpha_composite(img, glow)

    mask = Image.new("L", (S, S), 0)
    md = ImageDraw.Draw(mask)
    md.ellipse((230, 230, 794, 794), fill=255)
    md.ellipse((330, 190, 874, 734), fill=0)
    gold = Image.new("RGBA", (S, S), (233, 196, 106, 255))
    gp = gold.load()
    for y in range(S):
        k = 0.82 + 0.18 * (1 - y / S)
        for x in range(S):
            gp[x, y] = (int(255 * k * 0.92), int(215 * k), int(120 * k), 255)
    img.paste(gold, (0, 0), mask)

    d = ImageDraw.Draw(img)
    cx, cy, R, r = 690, 400, 78, 34
    pts = []
    for i in range(16):
        a = math.pi / 8 * i - math.pi / 2
        rad = R if i % 2 == 0 else r
        pts.append((cx + rad * math.cos(a), cy + rad * math.sin(a)))
    d.polygon(pts, fill=(255, 244, 214, 255))

    sheen = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sheen)
    sd.ellipse((-300, -520, 760, 360), fill=(255, 255, 255, 34))
    sheen = sheen.filter(ImageFilter.GaussianBlur(110))
    img = Image.alpha_composite(img, sheen)
    return img.convert("RGB")

if __name__ == "__main__":
    icon = make()
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    sizes = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    res = os.path.join(out, "android", "app", "src", "main", "res")
    if os.path.isdir(res):
        for k, s in sizes.items():
            folder = os.path.join(res, "mipmap-" + k)
            os.makedirs(folder, exist_ok=True)
            icon.resize((s, s), Image.LANCZOS).save(
                os.path.join(folder, "ic_launcher.png"))
        print("icons written")
