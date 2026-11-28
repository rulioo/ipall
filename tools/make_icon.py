"""Generate assets/ipall.ico (multi-size) and assets/ipall-256.png.

Design: rounded-square blue/violet gradient tile with a white network
topology (hub + nodes + links). Each size is rendered independently at 8x
supersampling so 16 px stays legible.
"""
import os
import struct

from PIL import Image, ImageDraw, ImageFilter

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
SIZES = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256]
SS = 8  # supersampling per size

WHITE = (255, 255, 255, 255)
LINK = (255, 255, 255, 165)
ACCENT = (125, 235, 255, 255)


def gradient(size):
    """Diagonal 4-corner gradient."""
    sq = Image.new("RGB", (2, 2))
    sq.putpixel((0, 0), (47, 107, 255))    # top-left  blue
    sq.putpixel((1, 0), (79, 70, 229))     # top-right indigo
    sq.putpixel((0, 1), (58, 56, 214))     # bottom-left
    sq.putpixel((1, 1), (139, 61, 240))    # bottom-right violet
    return sq.resize((size, size), Image.BICUBIC)


def rounded_mask(size, radius_ratio=0.225, margin_ratio=0.012):
    m = size * margin_ratio
    r = size * radius_ratio
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [m, m, size - 1 - m, size - 1 - m], radius=r, fill=255
    )
    return mask


def draw_network(size):
    k = SS
    s = size * k
    bg = gradient(s).convert("RGBA")
    mask = rounded_mask(s)
    tile = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    tile.paste(bg, (0, 0), mask)

    # Subtle top-left sheen.
    sheen = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(sheen)
    d.ellipse([-0.35 * s, -0.55 * s, 0.75 * s, 0.55 * s], fill=(255, 255, 255, 34))
    sheen = sheen.filter(ImageFilter.GaussianBlur(s * 0.05))
    sheen.putalpha(Image.composite(sheen.getchannel("A"), Image.new("L", (s, s), 0), mask))
    tile = Image.alpha_composite(tile, sheen)

    if size <= 24:
        # Simplified motif: hub + four spokes, thick enough to survive 16 px.
        hub = (0.5, 0.48)
        nodes = [(0.5, 0.16), (0.83, 0.47), (0.5, 0.80), (0.17, 0.47)]
        lw = max(1, round(0.055 * s))
        r_node = 0.105 * s
        r_hub = 0.135 * s
    else:
        hub = (0.50, 0.53)
        node_a = (0.22, 0.24)
        node_b = (0.62, 0.17)
        node_c = (0.18, 0.67)
        node_d = (0.82, 0.40)
        node_e = (0.72, 0.82)
        nodes = [node_a, node_b, node_c, node_d, node_e]
        edges = [(hub, node_a), (hub, node_b), (hub, node_c),
                 (hub, node_d), (hub, node_e), (node_a, node_b), (node_c, node_e)]
        lw = max(1, round(0.038 * s))
        r_node = 0.078 * s
        r_hub = 0.092 * s

    # Soft glow behind the hub (under the links and nodes).
    glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gr = (r_hub * 2.6)
    gd.ellipse([hub[0] * s - gr, hub[1] * s - gr, hub[0] * s + gr, hub[1] * s + gr],
               fill=(125, 235, 255, 85))
    glow = glow.filter(ImageFilter.GaussianBlur(s * 0.035))
    tile = Image.alpha_composite(tile, glow)

    overlay = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    if size <= 24:
        for n in nodes:
            od.line([(hub[0] * s, hub[1] * s), (n[0] * s, n[1] * s)],
                    fill=LINK, width=lw)
    else:
        for p, q in edges:
            od.line([(p[0] * s, p[1] * s), (q[0] * s, q[1] * s)],
                    fill=LINK, width=lw)

    for n in nodes:
        od.ellipse([n[0] * s - r_node, n[1] * s - r_node,
                    n[0] * s + r_node, n[1] * s + r_node], fill=WHITE)

    # Hub: accent core with white ring.
    od.ellipse([hub[0] * s - r_hub, hub[1] * s - r_hub,
                hub[0] * s + r_hub, hub[1] * s + r_hub], fill=WHITE)
    inner = r_hub * 0.60
    od.ellipse([hub[0] * s - inner, hub[1] * s - inner,
                hub[0] * s + inner, hub[1] * s + inner], fill=ACCENT)

    tile = Image.alpha_composite(tile, overlay)

    # Hairline inner border for definition on light backgrounds.
    border = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    ImageDraw.Draw(border).rounded_rectangle(
        [0.5, 0.5, s - 1.5, s - 1.5], radius=s * 0.225,
        outline=(255, 255, 255, 60), width=max(1, round(0.004 * s)))
    tile = Image.alpha_composite(tile, border)

    return tile.resize((size, size), Image.LANCZOS)


def write_ico(frames, path):
    """Write PNG-compressed ICO (Vista+ supports PNG frames)."""
    blobs = []
    for img in frames:
        tmp = os.path.join(OUT_DIR, "_tmp_%d.png" % img.size[0])
        img.save(tmp, "PNG")
        with open(tmp, "rb") as fh:
            blobs.append(fh.read())
        os.remove(tmp)

    header = struct.pack("<HHH", 0, 1, len(frames))
    offset = 6 + 16 * len(frames)
    entries, data = [], b""
    for img, blob in zip(frames, blobs):
        w, h = img.size
        entries.append(struct.pack(
            "<BBBBHHII", w % 256, h % 256, 0, 0, 1, 32, len(blob), offset))
        offset += len(blob)
        data += blob
    with open(path, "wb") as fh:
        fh.write(header + b"".join(entries) + data)


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    frames = [draw_network(s) for s in SIZES]
    ico_path = os.path.join(OUT_DIR, "ipall.ico")
    write_ico(frames, ico_path)
    frames[-1].save(os.path.join(OUT_DIR, "ipall-256.png"))
    # Contact sheet for review.
    sheet = Image.new("RGBA", (sum(SIZES) + 10 * len(SIZES) + 10, 276), (245, 246, 250, 255))
    x = 10
    for img in frames:
        sheet.alpha_composite(img, (x, 10))
        x += img.size[0] + 10
    sheet.save(os.path.join(OUT_DIR, "preview.png"))
    print("wrote", ico_path)


if __name__ == "__main__":
    main()
