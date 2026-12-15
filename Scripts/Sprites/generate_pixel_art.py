from dataclasses import dataclass
from math import cos, hypot, radians, sin

from PIL import Image

import sprite_catalog as catalog

ART_PIXEL = 2
STYLE = "pixelArt"
LIGHT = (0.55, 0.83)


@dataclass(frozen=True)
class Material:
    base: tuple
    hi: tuple
    shade: tuple
    line: tuple
    deep: tuple = None


@dataclass(frozen=True)
class Shape:
    uv: object
    inside: object

    def contains(self, x, y):
        return self.inside(*self.uv(x, y))


def unrotate(x, y, angle, pivot):
    if not angle:
        return x, y
    px, py = pivot
    theta = radians(-angle)
    dx, dy = x - px, y - py
    return px + dx * cos(theta) - dy * sin(theta), py + dx * sin(theta) + dy * cos(theta)


def ellipse(cx, cy, w, h, angle=0, pivot=None):
    pivot = pivot or (cx, cy)

    def uv(x, y):
        lx, ly = unrotate(x, y, angle, pivot)
        return (lx - cx) / (w / 2), (ly - cy) / (h / 2)

    return Shape(uv, lambda u, v: u * u + v * v <= 1)


def circle(cx, cy, d):
    return ellipse(cx, cy, d, d)


def rounded_rect(cx, cy, w, h, radius, angle=0, pivot=None, top_radius=None):
    pivot = pivot or (cx, cy)
    top = radius if top_radius is None else top_radius

    def uv(x, y):
        lx, ly = unrotate(x, y, angle, pivot)
        return (lx - cx) / (w / 2), (ly - cy) / (h / 2)

    def inside(u, v):
        x, y = u * w / 2, v * h / 2
        if abs(x) > w / 2 or abs(y) > h / 2:
            return False
        r = top if y < 0 else radius
        if r <= 0:
            return True
        ex, ey = abs(x) - (w / 2 - r), abs(y) - (h / 2 - r)
        if ex > 0 and ey > 0:
            return ex * ex + ey * ey <= r * r
        return True

    return Shape(uv, inside)


def capsule(cx, cy, w, h, angle=0, pivot=None):
    return rounded_rect(cx, cy, w, h, min(w, h) / 2, angle, pivot)


def polygon(points):
    xs, ys = [p[0] for p in points], [p[1] for p in points]
    cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    a, b = (max(xs) - min(xs)) / 2 or 1, (max(ys) - min(ys)) / 2 or 1

    def inside_point(x, y):
        result = False
        j = len(points) - 1
        for i, (xi, yi) in enumerate(points):
            xj, yj = points[j]
            if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
                result = not result
            j = i
        return result

    return Shape(lambda x, y: ((x - cx) / a, (y - cy) / b, x, y), lambda u, v, x, y: inside_point(x, y))


def leaf(cx, cy, w, h, angle, pivot):
    def uv(x, y):
        lx, ly = unrotate(x, y, angle, pivot)
        return (lx - cx) / (w / 2), (ly - cy) / (h / 2)

    def inside(u, v):
        t = (u + 1) / 2
        if t < 0 or t > 1:
            return False
        half = 1.8 * h * t * (1 - t)
        return abs(v * h / 2) <= half

    return Shape(uv, inside)


def ring(cx, cy, outer, inner):
    return Shape(lambda x, y: ((x - cx) / outer, (y - cy) / outer), lambda u, v: inner / outer <= hypot(u, v) <= 1)


def stroke(points, width):
    half = width / 2

    def nearest(x, y):
        best = None
        for (ax, ay), (bx, by) in zip(points, points[1:]):
            dx, dy = bx - ax, by - ay
            length = dx * dx + dy * dy
            t = 0 if length == 0 else max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / length))
            ox, oy = x - (ax + t * dx), y - (ay + t * dy)
            distance = hypot(ox, oy)
            if best is None or distance < best[0]:
                best = (distance, ox, oy)
        return best

    def uv(x, y):
        distance, ox, oy = nearest(x, y)
        return ox / half, oy / half, distance

    return Shape(uv, lambda u, v, distance: distance <= half)


def union(shapes, bounds):
    cx, cy, w, h = bounds
    return Shape(lambda x, y: ((x - cx) / (w / 2), (y - cy) / (h / 2), x, y), lambda u, v, x, y: any(s.contains(x, y) for s in shapes))


def tone(material, u, v):
    t = u * LIGHT[0] + v * LIGHT[1]
    if hypot(u + 0.38, v + 0.48) < 0.26:
        return material.hi
    if material.deep and t > 0.78:
        return material.deep
    if t > 0.38:
        return material.shade
    return material.base


class Sprite:
    def __init__(self, size):
        self.width_pt, self.height_pt = size
        self.columns, self.rows = size[0] // ART_PIXEL, size[1] // ART_PIXEL
        self.pixels = [[None] * self.columns for _ in range(self.rows)]

    def center(self, i, j):
        return -self.width_pt / 2 + (i + 0.5) * ART_PIXEL, -self.height_pt / 2 + (j + 0.5) * ART_PIXEL

    def cell(self, x, y):
        return int((x + self.width_pt / 2) // ART_PIXEL), int((y + self.height_pt / 2) // ART_PIXEL)

    def set(self, i, j, color):
        if 0 <= i < self.columns and 0 <= j < self.rows:
            self.pixels[j][i] = color

    def get(self, i, j):
        if 0 <= i < self.columns and 0 <= j < self.rows:
            return self.pixels[j][i]
        return None

    def paint(self, shape, material, outline=True, flat=False, only_on=None):
        for j in range(self.rows):
            for i in range(self.columns):
                x, y = self.center(i, j)
                if not shape.contains(x, y):
                    continue
                if only_on is not None and self.pixels[j][i] not in only_on:
                    continue
                edge = outline and any(not shape.contains(x + dx, y + dy) for dx, dy in ((ART_PIXEL, 0), (-ART_PIXEL, 0), (0, ART_PIXEL), (0, -ART_PIXEL)))
                if edge:
                    self.pixels[j][i] = material.line
                elif flat:
                    self.pixels[j][i] = material.base
                else:
                    u, v = shape.uv(x, y)[:2]
                    self.pixels[j][i] = tone(material, u, v)

    def dot(self, x, y, color):
        self.set(*self.cell(x, y), color)

    def stamp(self, pattern, palette, cx, cy):
        rows = [row for row in pattern.strip("\n").split("\n")]
        height, width = len(rows), len(rows[0])
        i0 = round((cx + self.width_pt / 2) / ART_PIXEL - width / 2)
        j0 = round((cy + self.height_pt / 2) / ART_PIXEL - height / 2)
        for dj, row in enumerate(rows):
            for di, key in enumerate(row):
                if key in palette:
                    self.set(i0 + di, j0 + dj, palette[key])

    def image(self, size):
        image = Image.new("RGBA", (self.columns, self.rows), (0, 0, 0, 0))
        for j, row in enumerate(self.pixels):
            for i, color in enumerate(row):
                if color is not None:
                    image.putpixel((i, j), color + (255,) if len(color) == 3 else color)
        return image.resize(catalog.pixel_size(size), Image.NEAREST)


EYE = """
..oooo..
.oWWWWo.
oWWPPWWo
oWPhPPWo
oWPPPPWo
oWPPPPWo
oWWPPWWo
.ogWWgo.
..oooo..
"""
EYE_PALETTE = {"o": (44, 34, 48), "W": (255, 255, 255), "g": (210, 216, 230), "P": (30, 24, 34), "h": (255, 255, 255)}
EYE_SPREAD = 10
BLUSH = (246, 150, 162)


def eyes(sprite, cx, cy, spread=EYE_SPREAD):
    sprite.stamp(EYE, EYE_PALETTE, cx - spread, cy)
    sprite.stamp(EYE, EYE_PALETTE, cx + spread, cy)


def blush(sprite, cx, cy, spread):
    for mirror in (-1, 1):
        sprite.stamp("bb", {"b": BLUSH}, cx + mirror * spread, cy)


def mouth(sprite, cx, cy, color):
    sprite.stamp("m.m\n.m.", {"m": color}, cx, cy)


def turn(start, end, bulge, steps=14):
    radius = abs(end[0] - start[0]) / 2
    mid = (start[0] + end[0]) / 2
    direction = 1 if bulge == "down" else -1
    points = []
    for k in range(steps + 1):
        angle = radians(180 * k / steps)
        side = -1 if end[0] > start[0] else 1
        points.append((mid + side * radius * cos(angle), start[1] + direction * radius * sin(angle)))
    return points


def paperclip():
    size = catalog.CHARACTER_SIZES["paperclip"]
    sprite = Sprite(size)
    w, h = size
    x = lambda f: -w / 2 + w * f
    y = lambda f: -h / 2 + h * f
    outer_left, inner_left, inner_right, outer_right = x(0.1), x(0.32), x(0.64), x(0.9)
    top, start, inner_bottom, outer_bottom, end = y(0.17), y(0.3), y(0.7), y(0.8), y(0.4)
    points = [(inner_right, start), (inner_right, inner_bottom)]
    points += turn((inner_right, inner_bottom), (inner_left, inner_bottom), "down")[1:]
    points += [(inner_left, top)]
    points += turn((inner_left, top), (outer_right, top), "up")[1:]
    points += [(outer_right, outer_bottom)]
    points += turn((outer_right, outer_bottom), (outer_left, outer_bottom), "down")[1:]
    points += [(outer_left, end)]
    metal = Material(base=(196, 204, 220), hi=(250, 252, 255), shade=(140, 150, 170), deep=(108, 116, 138), line=(58, 64, 86))
    wire = stroke(points, 8)
    for j in range(sprite.rows):
        for i in range(sprite.columns):
            px, py = sprite.center(i, j)
            u, v, distance = wire.uv(px, py)
            if distance > 4:
                continue
            if distance > 2.5:
                sprite.set(i, j, metal.line)
            elif u * LIGHT[0] + v * LIGHT[1] < -0.2:
                sprite.set(i, j, metal.hi)
            elif u * LIGHT[0] + v * LIGHT[1] > 0.35:
                sprite.set(i, j, metal.shade)
            else:
                sprite.set(i, j, metal.base)
    eyes(sprite, 5, -30)
    return sprite.image(size)


def otter():
    size = catalog.CHARACTER_SIZES["otter"]
    sprite = Sprite(size)
    dark = Material(base=(104, 66, 39), hi=(134, 92, 58), shade=(80, 50, 29), line=(48, 28, 17))
    body = Material(base=(124, 82, 49), hi=(156, 108, 70), shade=(98, 63, 37), deep=(80, 50, 29), line=(52, 31, 18))
    head = Material(base=(148, 102, 63), hi=(182, 134, 90), shade=(122, 82, 49), deep=(102, 66, 39), line=(56, 34, 20))
    belly = Material(base=(214, 178, 136), hi=(236, 210, 172), shade=(192, 154, 113), line=(150, 108, 72))
    cream = Material(base=(244, 228, 198), hi=(255, 244, 222), shade=(222, 200, 166), line=(150, 108, 72))
    nose = Material(base=(56, 34, 22), hi=(130, 98, 86), shade=(40, 24, 16), line=(32, 18, 12))
    for mirror in (-1, 1):
        sprite.paint(circle(mirror * 21, -25, 12), dark)
        sprite.paint(circle(mirror * 21, -24, 5), Material(base=(190, 140, 102), hi=(190, 140, 102), shade=(170, 122, 86), line=(170, 122, 86)), outline=False, flat=True)
    sprite.paint(ellipse(0, 16, 44, 42), body)
    sprite.paint(ellipse(0, 21, 28, 26), belly, outline=False)
    sprite.paint(ellipse(0, -14, 52, 42), head)
    for mirror in (-1, 1):
        sprite.paint(ellipse(mirror * 9, 12, 10, 9), dark)
        sprite.dot(mirror * 9 - 1, 10, dark.hi)
    for mirror in (-1, 1):
        sprite.paint(circle(mirror * 6.5, -1, 16), cream, outline=False)
    sprite.paint(ellipse(0, -5, 10, 7), nose)
    sprite.dot(-2, -7, nose.hi)
    mouth(sprite, 0, 3, (72, 44, 28))
    whisker = (250, 246, 238)
    for mirror in (-1, 1):
        for k, slope in enumerate((-0.25, 0, 0.25)):
            for step in range(3):
                sprite.dot(mirror * (16 + step * 2), -2 + k * 3 + slope * step * 2 * mirror * mirror, whisker)
    blush(sprite, 0, -6, 17)
    eyes(sprite, 0, -19)
    return sprite.image(size)


def owl():
    size = catalog.CHARACTER_SIZES["owl"]
    sprite = Sprite(size)
    feather = Material(base=(130, 88, 56), hi=(160, 114, 76), shade=(106, 70, 44), line=(62, 38, 22))
    body = Material(base=(152, 108, 72), hi=(184, 136, 94), shade=(124, 86, 56), deep=(102, 68, 44), line=(64, 40, 24))
    wing = Material(base=(118, 80, 52), hi=(146, 104, 70), shade=(96, 64, 40), line=(62, 38, 22))
    belly = Material(base=(244, 226, 194), hi=(255, 242, 220), shade=(224, 200, 162), line=(184, 146, 104))
    beak = Material(base=(255, 164, 44), hi=(255, 206, 110), shade=(222, 122, 22), line=(150, 72, 14))
    for mirror in (-1, 1):
        cx = mirror * 15
        sprite.paint(polygon([(cx + mirror * 4, -32), (cx + mirror * 6, -17), (cx - mirror * 7, -19)]), feather)
    sprite.paint(circle(0, 0, 52), body)
    sprite.paint(circle(0, 11, 30), belly, outline=False)
    for row, (bx, by) in enumerate(((-6, 12), (6, 12), (0, 17), (-8, 20), (8, 20))):
        sprite.stamp("v.v\n.v.", {"v": (210, 180, 140)}, bx, by)
    for mirror in (-1, 1):
        sprite.paint(capsule(mirror * 23, 6, 11, 21, angle=-mirror * 10), wing)
    disc = Material(base=(196, 150, 106), hi=(214, 172, 128), shade=(180, 134, 92), line=(124, 86, 56))
    for mirror in (-1, 1):
        sprite.paint(circle(mirror * 10, -5, 22), disc, outline=False, flat=True)
    eyes(sprite, 0, -5)
    sprite.paint(polygon([(-4, 3), (4, 3), (0, 9)]), beak)
    blush(sprite, 0, 5, 17)
    return sprite.image(size)


def cup():
    size = catalog.CHARACTER_SIZES["cup"]
    sprite = Sprite(size)
    cx, cy = -5, 9
    ceramic = Material(base=(244, 242, 238), hi=(255, 255, 255), shade=(214, 208, 202), deep=(188, 180, 172), line=(104, 94, 90))
    rim = Material(base=(232, 228, 222), hi=(255, 255, 255), shade=(206, 200, 192), line=(104, 94, 90))
    coffee = Material(base=(112, 68, 40), hi=(156, 104, 66), shade=(84, 50, 28), line=(70, 40, 22))
    sprite.paint(ring(cx + 24, cy - 2, 10, 4.5), ceramic)
    sprite.paint(rounded_rect(cx, cy + 4, 44, 32, 10, top_radius=0), ceramic)
    sprite.paint(ellipse(cx, cy - 13, 44, 12), rim)
    sprite.paint(ellipse(cx, cy - 12.5, 36, 7), coffee, outline=False)
    sprite.dot(cx - 8, cy - 14, coffee.hi)
    sprite.dot(cx - 6, cy - 14, coffee.hi)
    for k in range(4):
        sprite.dot(cx - 19, cy - 2 + k * 2, ceramic.hi)
    eyes(sprite, cx, cy + 5.75)
    blush(sprite, cx, cy + 13, 15)
    mouth(sprite, cx, cy + 16, (96, 60, 44))
    return sprite.image(size)


def cloud():
    size = catalog.CHARACTER_SIZES["cloud"]
    sprite = Sprite(size)
    puff = Material(base=(242, 246, 252), hi=(255, 255, 255), shade=(210, 222, 240), deep=(186, 200, 226), line=(102, 118, 160))
    shapes = [circle(-12, 1, 27), circle(4, -6, 33), circle(17, 4, 23), capsule(0, 7, 58, 20)]
    sprite.paint(union(shapes, (2, 0, 58, 40)), puff)
    for x, y in ((-2, 0), (0, -2), (2, -4)):
        sprite.dot(-12 + x, -3 + y, puff.shade)
    eyes(sprite, 1, 3.75)
    blush(sprite, 1, 12, 16)
    mouth(sprite, 1, 14, (92, 92, 120))
    return sprite.image(size)


def plant():
    size = catalog.CHARACTER_SIZES["plant"]
    sprite = Sprite(size)
    left = Material(base=(108, 190, 98), hi=(162, 226, 132), shade=(80, 156, 78), deep=(60, 128, 62), line=(34, 86, 46))
    right = Material(base=(92, 174, 88), hi=(146, 214, 122), shade=(70, 142, 70), deep=(54, 116, 58), line=(34, 86, 46))
    stem = Material(base=(78, 150, 78), hi=(110, 182, 100), shade=(58, 120, 62), line=(34, 86, 46))
    pot = Material(base=(220, 124, 78), hi=(244, 166, 116), shade=(180, 90, 52), deep=(152, 72, 40), line=(98, 44, 26))
    sprite.paint(capsule(0, 20, 5, 26), stem)
    sprite.paint(polygon([(-13, 22), (13, 22), (9.1, 38), (-9.1, 38)]), pot)
    sprite.paint(rounded_rect(0, 23.5, 30, 7, 1.5), pot)
    sprite.paint(leaf(-16, 4, 34, 26, 6, (1, 4)), left)
    sprite.paint(leaf(16, 4, 34, 26, -6, (-1, 4)), right)
    for k in range(3):
        sprite.dot(-27 + k * 2, 2.5 + k * 0.6, left.shade)
        sprite.dot(27 - k * 2, 2.5 + k * 0.6, right.shade)
    eyes(sprite, 0, 5.5, spread=12)
    return sprite.image(size)


def tiger():
    size = catalog.CHARACTER_SIZES["tiger"]
    sprite = Sprite(size)
    fur = Material(base=(250, 158, 52), hi=(255, 198, 108), shade=(226, 124, 32), deep=(198, 98, 24), line=(120, 54, 18))
    ear = Material(base=(232, 124, 34), hi=(250, 160, 60), shade=(204, 100, 24), line=(120, 54, 18))
    cream = Material(base=(253, 244, 230), hi=(255, 255, 248), shade=(236, 218, 196), line=(184, 132, 90))
    stripe = Material(base=(60, 36, 24), hi=(60, 36, 24), shade=(60, 36, 24), line=(60, 36, 24))
    nose = Material(base=(232, 118, 118), hi=(255, 176, 176), shade=(200, 88, 92), line=(140, 56, 60))
    sprite.paint(capsule(14, 12, 7, 28, angle=28, pivot=(14, 26)), fur)
    sprite.paint(capsule(14, 1.5, 7, 7, angle=28, pivot=(14, 26)), stripe, outline=False, only_on=None)
    for mirror in (-1, 1):
        sprite.paint(circle(mirror * 19, -31, 14), ear)
        sprite.paint(circle(mirror * 19, -30, 6), cream, outline=False, flat=True)
    sprite.paint(ellipse(0, 17, 44, 38), fur)
    sprite.paint(ellipse(0, 22, 26, 24), cream, outline=False)
    body_colors = {fur.base, fur.shade, fur.deep, fur.hi}
    for mirror in (-1, 1):
        for sx, sy in ((17, 14), (18, 24)):
            sprite.paint(capsule(mirror * sx, sy, 3.5, 9, angle=mirror * 25), stripe, outline=False, only_on=body_colors)
        sprite.paint(ellipse(mirror * 10, 33, 14, 9), fur)
    sprite.paint(ellipse(0, -13, 54, 44), fur)
    head_colors = {fur.base, fur.shade, fur.deep, fur.hi}
    for angle, sx in ((0, 0), (-25, -6), (25, 6)):
        sprite.paint(capsule(sx, -31, 3.5, 9, angle=angle), stripe, outline=False, only_on=head_colors)
    for mirror in (-1, 1):
        for sy, angle in ((-18, -12), (-11, 0), (-4, 12)):
            sprite.paint(capsule(mirror * 24, sy, 9, 3.5, angle=mirror * angle), stripe, outline=False, only_on=head_colors)
    for mirror in (-1, 1):
        sprite.paint(circle(mirror * 6.5, 0, 16), cream, outline=False)
    sprite.paint(ellipse(0, -4, 10, 7), nose)
    mouth(sprite, 0, 4, (120, 54, 40))
    blush(sprite, 0, -6, 17)
    eyes(sprite, 0, -18.25)
    return sprite.image(size)


def accessory_sprite():
    return Sprite(catalog.ACCESSORY_SIZE)


def dome(cx, cy, w, h):
    return Shape(
        lambda x, y: ((x - cx) / (w / 2), (y - cy) / (h / 2)),
        lambda u, v: v <= 1 and u * u + ((v - 1) / 2) ** 2 <= 1,
    )


def cap():
    sprite = accessory_sprite()
    red = Material(base=(232, 52, 52), hi=(255, 120, 110), shade=(196, 32, 36), deep=(164, 22, 28), line=(104, 14, 20))
    brim = Material(base=(174, 22, 28), hi=(210, 54, 54), shade=(140, 16, 22), line=(96, 10, 16))
    badge = Material(base=(255, 255, 255), hi=(255, 255, 255), shade=(230, 226, 226), line=(150, 30, 34))
    sprite.paint(dome(0, -9, 36, 18), red)
    sprite.paint(capsule(0, 0, 42, 6), brim)
    sprite.paint(circle(0, -9, 12), badge, outline=False, flat=True)
    sprite.stamp("TTT\n.T.\n.T.", {"T": (200, 28, 34)}, 0, -9)
    return sprite.image(catalog.ACCESSORY_SIZE)


def glasses():
    sprite = accessory_sprite()
    frame = Material(base=(30, 30, 36), hi=(84, 84, 96), shade=(20, 20, 24), line=(20, 20, 24))
    lens = (214, 232, 255, 70)
    for mirror in (-1, 1):
        sprite.paint(capsule(mirror * 21, -3, 7, 2.5), frame, outline=False, flat=True)
        sprite.paint(circle(mirror * 10, 0, 19), Material(base=lens, hi=lens, shade=lens, line=frame.base))
        sprite.dot(mirror * 10 - 3, -4, (255, 255, 255, 190))
        sprite.dot(mirror * 10 - 5, -2, (255, 255, 255, 120))
    sprite.paint(capsule(0, -2, 5, 2.5), frame, outline=False, flat=True)
    return sprite.image(catalog.ACCESSORY_SIZE)


def bow_tie_shape(w, h):
    left = polygon([(0, 0), (-w / 2, -h / 2), (-w / 2 - 1.5, 0), (-w / 2, h / 2)])
    right = polygon([(0, 0), (w / 2, -h / 2), (w / 2 + 1.5, 0), (w / 2, h / 2)])
    return union([left, right], (0, 0, w, h))


def bow_tie():
    sprite = accessory_sprite()
    tie = Material(base=(226, 54, 96), hi=(255, 120, 150), shade=(186, 34, 72), line=(110, 16, 42))
    knot = Material(base=(178, 30, 66), hi=(212, 60, 96), shade=(150, 22, 54), line=(110, 16, 42))
    sprite.paint(bow_tie_shape(26, 15), tie)
    sprite.paint(rounded_rect(0, 0, 7, 9, 2), knot)
    return sprite.image(catalog.ACCESSORY_SIZE)


def headphones():
    sprite = accessory_sprite()
    band = Material(base=(52, 52, 60), hi=(110, 110, 124), shade=(36, 36, 42), line=(22, 22, 28))
    pad = Material(base=(90, 172, 242), hi=(150, 210, 255), shade=(60, 136, 210), line=(22, 22, 28))
    arc = [(27 * cos(radians(a)), -22 * sin(radians(a))) for a in range(0, 181, 10)]
    sprite.paint(stroke(arc, 5), band)
    for mirror in (-1, 1):
        sprite.paint(capsule(mirror * 27, 2, 11, 17), band)
        sprite.paint(capsule(mirror * 27, 2, 5, 10), pad, outline=False)
    return sprite.image(catalog.ACCESSORY_SIZE)


def beanie():
    sprite = accessory_sprite()
    wool = Material(base=(82, 143, 230), hi=(132, 182, 250), shade=(58, 114, 204), deep=(44, 92, 176), line=(26, 54, 116))
    cuff = Material(base=(52, 98, 184), hi=(80, 128, 210), shade=(40, 78, 156), line=(26, 54, 116))
    pompom = Material(base=(246, 246, 250), hi=(255, 255, 255), shade=(214, 218, 230), line=(120, 128, 156))
    sprite.paint(dome(0, -12, 38, 20), wool)
    sprite.paint(circle(0, -24, 11), pompom)
    sprite.paint(rounded_rect(0, 0, 42, 10, 4), cuff)
    for rib in (-14, -7, 0, 7, 14):
        sprite.paint(rounded_rect(rib, 0, 2, 5, 0), Material(base=cuff.line, hi=cuff.line, shade=cuff.line, line=cuff.line), outline=False, flat=True)
    return sprite.image(catalog.ACCESSORY_SIZE)


def scarf():
    sprite = accessory_sprite()
    red = Material(base=(222, 58, 62), hi=(250, 110, 104), shade=(186, 38, 44), line=(110, 20, 28))
    stripe_color = (252, 242, 224)
    pivot = (17, 1.25)
    for k in (-3, 0, 3):
        sprite.paint(rounded_rect(17 + k, 14.5, 2, 4, 0, angle=-8, pivot=pivot), red, outline=False, flat=True)
    sprite.paint(rounded_rect(17, 7.25, 11, 12, 2, angle=-8, pivot=pivot), red)
    sprite.paint(rounded_rect(17, 8, 11, 3, 0, angle=-8, pivot=pivot), Material(base=stripe_color, hi=stripe_color, shade=stripe_color, line=stripe_color), outline=False, flat=True, only_on={red.base, red.shade, red.hi})
    sprite.paint(capsule(0, 0, 46, 10), red)
    for k in range(-15, 16, 7):
        sprite.paint(rounded_rect(k, 0, 3, 10, 0), Material(base=stripe_color, hi=stripe_color, shade=stripe_color, line=stripe_color), outline=False, flat=True, only_on={red.base, red.shade, red.hi})
    return sprite.image(catalog.ACCESSORY_SIZE)


def mustache():
    sprite = accessory_sprite()
    brown = Material(base=(70, 42, 26), hi=(112, 74, 50), shade=(52, 30, 18), line=(36, 20, 12))
    points = []
    for mirror in (1, -1):
        side = [(0, -3.8), (mirror * 6, -5.5), (mirror * 11, -1), (mirror * 15.5, -5.5), (mirror * 15.8, 1.5), (mirror * 9, 6), (0, 2.2)]
        points.append(polygon(side))
    sprite.paint(union(points, (0, 0, 32, 11)), brown)
    return sprite.image(catalog.ACCESSORY_SIZE)


def flower():
    sprite = accessory_sprite()
    petal = Material(base=(255, 134, 174), hi=(255, 196, 216), shade=(232, 98, 144), line=(164, 50, 92))
    heart = Material(base=(255, 214, 64), hi=(255, 240, 150), shade=(230, 172, 30), line=(164, 104, 20))
    for angle in (0, 72, 144, 216, 288):
        sprite.paint(ellipse(0, -6, 8, 10, angle=angle, pivot=(0, 0)), petal)
    sprite.paint(circle(0, 0, 7), heart)
    return sprite.image(catalog.ACCESSORY_SIZE)


def spoon():
    sprite = accessory_sprite()
    silver = Material(base=(204, 210, 222), hi=(250, 252, 255), shade=(150, 158, 176), line=(70, 76, 96))
    sprite.paint(capsule(0, -10, 5, 22), silver)
    sprite.paint(ellipse(0, -23, 13, 15), silver)
    return sprite.image(catalog.ACCESSORY_SIZE)


CHARACTERS = {"paperclip": paperclip, "otter": otter, "owl": owl, "cup": cup, "cloud": cloud, "plant": plant, "tiger": tiger}
ACCESSORIES = {"cap": cap, "glasses": glasses, "bowTie": bow_tie, "headphones": headphones, "beanie": beanie, "scarf": scarf, "mustache": mustache, "flower": flower, "spoon": spoon}


def main():
    for kind, draw in CHARACTERS.items():
        catalog.save_character(draw(), kind, STYLE)
    for name, draw in ACCESSORIES.items():
        catalog.save_accessory(draw(), name, STYLE)


if __name__ == "__main__":
    main()
