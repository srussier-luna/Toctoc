import math
import random

import cairo
from PIL import Image

import sprite_catalog as catalog

STYLE = "doodle"
OUTLINE = 1.3
EYE_SPACING = 8
INK = (0.16, 0.12, 0.11)
STEP = 1.4
WAVELENGTH = 7.0
SEEDS = random.Random(7)
FILL_OFFSET = (0.35, 0.3)
BADGE_SIZE = 12
LEAF_ANGLES = {"idle": 6, "working": 18, "failed": -22}
TIPPED_CUP_ANGLE = -28
TIPPED_CUP_SCALE = 0.8
TIPPED_CUP_SHIFT = (9, -5)
BADGE_INSET = 7.6
EYE_LOOKS = {
    "idle": ("open", (0.3, 1.5)),
    "blink": ("closed", (0, 0)),
    "working": ("open", (2.2, 1.2)),
    "finished": ("happy", (0, 0)),
    "waiting": ("open", (0.3, -0.4)),
    "failed": ("open", (0.3, 3.1)),
}


class Brow:
    def __init__(self, color, length=8, thickness=2.2, arch=0.6, shift=0, gap=0):
        self.color, self.length, self.thickness, self.arch, self.shift, self.gap = color, length, thickness, arch, shift, gap


def rgb(value):
    return tuple(component / 255 for component in value)


def mix(first, second, amount):
    return tuple(a + (b - a) * amount for a, b in zip(first, second))


def lighter(color, amount):
    return mix(color, (1, 1, 1), amount)


def darker(color, amount):
    return mix(color, (0, 0, 0), amount)


def luminance(color):
    return 0.299 * color[0] + 0.587 * color[1] + 0.114 * color[2]


class FlatPattern:
    def __init__(self, *_):
        self.stops = []

    def add_color_stop_rgb(self, offset, red, green, blue):
        self.stops.append((offset, (red, green, blue, 1)))

    def add_color_stop_rgba(self, offset, red, green, blue, alpha):
        self.stops.append((offset, (red, green, blue, alpha)))

    def color(self):
        target = 0.45
        return min(self.stops, key=lambda stop: abs(stop[0] - target))[1]


class Noise:
    def __init__(self, seed):
        generator = random.Random(seed)
        self.values = [generator.uniform(-1, 1) for _ in range(256)]

    def at(self, position):
        index = math.floor(position)
        fraction = position - index
        blend = fraction * fraction * (3 - 2 * fraction)
        first = self.values[index % 256]
        second = self.values[(index + 1) % 256]
        return first + (second - first) * blend


def subpaths(flat):
    result, current, closed = [], [], False
    for kind, points in flat:
        if kind == cairo.PATH_MOVE_TO:
            if len(current) > 1:
                result.append((current, closed))
            current, closed = [points], False
        elif kind == cairo.PATH_LINE_TO:
            current.append(points)
        elif kind == cairo.PATH_CLOSE_PATH:
            closed = True
    if len(current) > 1:
        result.append((current, closed))
    return result


def resample(points, closed):
    if closed:
        points = points + [points[0]]
    output = [points[0]]
    carry = 0.0
    for start, end in zip(points, points[1:]):
        length = math.dist(start, end)
        position = STEP - carry
        while position <= length:
            ratio = position / length
            output.append((start[0] + (end[0] - start[0]) * ratio, start[1] + (end[1] - start[1]) * ratio))
            position += STEP
        carry = (carry + length) % STEP
    if not closed:
        output.append(points[-1])
    return output


def extent(points):
    xs = [point[0] for point in points]
    ys = [point[1] for point in points]
    return max(xs) - min(xs), max(ys) - min(ys)


def wobble(flat, amplitude, offset=(0, 0)):
    seed = SEEDS.randrange(1 << 30)
    horizontal, vertical = Noise(seed), Noise(seed + 1)
    shapes = []
    for points, closed in subpaths(flat):
        size = max(extent(points))
        local = amplitude * min(1, size / 12)
        samples = resample(points, closed)
        moved = []
        for index, (x, y) in enumerate(samples):
            position = index * STEP / WAVELENGTH
            moved.append((x + offset[0] + horizontal.at(position) * local, y + offset[1] + vertical.at(position) * local))
        shapes.append((moved, closed))
    return shapes


def trace(ctx, shapes):
    for points, closed in shapes:
        ctx.move_to(*points[0])
        for point in points[1:]:
            ctx.line_to(*point)
        if closed:
            ctx.close_path()


def hatch(ctx, box, color, alpha, spacing, angle, width, start_ratio=0.0):
    x1, y1, x2, y2 = box
    top = y1 + (y2 - y1) * start_ratio
    span = (x2 - x1) + (y2 - y1)
    slope = math.tan(math.radians(angle))
    jitter = random.Random(SEEDS.randrange(1 << 30))
    position = x1 - (y2 - top) * slope
    while position < x1 + span:
        shift = jitter.uniform(-0.25, 0.25)
        ctx.move_to(position + shift, y2)
        ctx.line_to(position + shift + (y2 - top) * slope, top)
        position += spacing * jitter.uniform(0.75, 1.25)
    ctx.set_source_rgba(*color, alpha)
    ctx.set_line_width(width)
    ctx.stroke()


class DoodleContext:
    def __init__(self, ctx):
        self.raw = ctx
        self.source = (0, 0, 0, 1)
        self.flat_source = False
        self.fill_offset = FILL_OFFSET

    def __getattr__(self, name):
        return getattr(self.raw, name)

    def __setattr__(self, name, value):
        object.__setattr__(self, name, value)

    def set_source(self, pattern):
        if isinstance(pattern, FlatPattern):
            self.source, self.flat_source = pattern.color(), True
            self.raw.set_source_rgba(*self.source)
            return
        self.flat_source = False
        if isinstance(pattern, cairo.SolidPattern):
            self.source = pattern.get_rgba()
        self.raw.set_source(pattern)

    def set_source_rgb(self, red, green, blue):
        self.set_source_rgba(red, green, blue, 1)

    def set_source_rgba(self, red, green, blue, alpha):
        self.source, self.flat_source = (red, green, blue, alpha), False
        self.raw.set_source_rgba(red, green, blue, alpha)

    def paint(self):
        if not self.flat_source:
            self.raw.paint()

    def paint_with_alpha(self, alpha):
        if not self.flat_source:
            self.raw.paint_with_alpha(alpha)

    def fill(self):
        flat = self.raw.copy_path_flat()
        self.raw.new_path()
        self.doodle_fill(flat)

    def fill_preserve(self):
        path = self.raw.copy_path()
        flat = self.raw.copy_path_flat()
        self.raw.new_path()
        self.doodle_fill(flat)
        self.raw.new_path()
        self.raw.append_path(path)

    def stroke(self):
        flat = self.raw.copy_path_flat()
        self.raw.new_path()
        self.doodle_stroke(flat)

    def doodle_fill(self, flat):
        red, green, blue, alpha = self.source
        color = (red, green, blue)
        shapes = wobble(flat, 0.45, self.fill_offset)
        if not shapes:
            return
        raw = self.raw
        raw.save()
        trace(raw, shapes)
        raw.set_source_rgba(red, green, blue, alpha)
        raw.fill_preserve()
        box = raw.fill_extents()
        width, height = box[2] - box[0], box[3] - box[1]
        if max(width, height) >= 5 and alpha > 0.3:
            raw.clip()
            if luminance(color) > 0.88:
                hatch(raw, box, (0.62, 0.7, 0.84), 0.28 * alpha, 1.3, 35, 0.35, 0.58)
            else:
                hatch(raw, box, lighter(color, 0.4), 0.3 * alpha, 1.2, 30, 0.4)
                hatch(raw, box, darker(color, 0.3), 0.22 * alpha, 1.0, 30, 0.35)
                hatch(raw, box, darker(color, 0.4), 0.3 * alpha, 1.1, -35, 0.35, 0.6)
        raw.new_path()
        raw.restore()
        raw.set_source_rgba(*self.source)

    def doodle_stroke(self, flat):
        raw = self.raw
        width = raw.get_line_width()
        red, green, blue, alpha = self.source
        color = (red, green, blue)
        outline = luminance(color) < 0.5 and alpha > 0.5 and width >= 0.75 and width <= 3
        if outline:
            color = INK
            width = max(width, 1.15)
        shapes = wobble(flat, 0.4 if width < 3 else 0.6)
        raw.save()
        trace(raw, shapes)
        raw.set_source_rgba(*color, alpha)
        raw.set_line_width(width)
        raw.stroke()
        if outline:
            trace(raw, wobble(flat, 0.55))
            raw.set_source_rgba(*color, 0.5 * alpha)
            raw.set_line_width(width * 0.45)
            raw.stroke()
        raw.restore()
        raw.set_source_rgba(*self.source)


def canvas(size):
    width, height = size
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, width * catalog.SCALE, height * catalog.SCALE)
    ctx = cairo.Context(surface)
    ctx.scale(catalog.SCALE, catalog.SCALE)
    ctx.translate(width / 2, height / 2)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_tolerance(0.05)
    return surface, DoodleContext(ctx)


def to_image(surface):
    surface.flush()
    size = (surface.get_width(), surface.get_height())
    return Image.frombuffer("RGBA", size, bytes(surface.get_data()), "raw", "BGRa", surface.get_stride(), 1).copy()


def ellipse(cx, cy, width, height, angle=0):
    def path(ctx):
        ctx.save()
        ctx.translate(cx, cy)
        ctx.rotate(math.radians(angle))
        ctx.scale(width / 2, height / 2)
        ctx.new_sub_path()
        ctx.arc(0, 0, 1, 0, 2 * math.pi)
        ctx.restore()
    return path


def circle(cx, cy, diameter):
    return ellipse(cx, cy, diameter, diameter)


def rounded_rect(cx, cy, width, height, radius, angle=0, anchor=None):
    def path(ctx):
        ctx.save()
        if anchor is not None:
            ctx.translate(*anchor)
            ctx.rotate(math.radians(angle))
            ctx.translate(-anchor[0], -anchor[1])
        else:
            ctx.translate(cx, cy)
            ctx.rotate(math.radians(angle))
            ctx.translate(-cx, -cy)
        x, y = cx - width / 2, cy - height / 2
        r = min(radius, width / 2, height / 2)
        ctx.new_sub_path()
        ctx.arc(x + width - r, y + r, r, -math.pi / 2, 0)
        ctx.arc(x + width - r, y + height - r, r, 0, math.pi / 2)
        ctx.arc(x + r, y + height - r, r, math.pi / 2, math.pi)
        ctx.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
        ctx.close_path()
        ctx.restore()
    return path


def capsule(cx, cy, width, height, angle=0, anchor=None):
    return rounded_rect(cx, cy, width, height, min(width, height) / 2, angle, anchor)


def polygon(points):
    def path(ctx):
        ctx.move_to(*points[0])
        for point in points[1:]:
            ctx.line_to(*point)
        ctx.close_path()
    return path


def quad_to(ctx, control, end):
    start = ctx.get_current_point()
    c1 = (start[0] + 2 / 3 * (control[0] - start[0]), start[1] + 2 / 3 * (control[1] - start[1]))
    c2 = (end[0] + 2 / 3 * (control[0] - end[0]), end[1] + 2 / 3 * (control[1] - end[1]))
    ctx.curve_to(*c1, *c2, *end)


def lens(cx, cy, width, height, angle=0, bulge=0.4):
    def path(ctx):
        ctx.save()
        ctx.translate(cx, cy)
        ctx.rotate(math.radians(angle))
        ctx.move_to(-width / 2, 0)
        quad_to(ctx, (0, -height / 2 - height * bulge), (width / 2, 0))
        quad_to(ctx, (0, height / 2 + height * bulge), (-width / 2, 0))
        ctx.close_path()
        ctx.restore()
    return path


def combined(*paths):
    def path(ctx):
        for item in paths:
            item(ctx)
    return path


def volume(cx, cy, width, height, base, light=0.35, shade=0.28):
    pattern = FlatPattern()
    pattern.add_color_stop_rgb(0, *base)
    return pattern


def vertical(top_y, bottom_y, top, bottom):
    pattern = FlatPattern()
    pattern.add_color_stop_rgb(0, *mix(top, bottom, 0.4))
    return pattern


def solid(color, alpha=1):
    return cairo.SolidPattern(*color, alpha)


def paint(ctx, path, fill, outline=None, width=OUTLINE):
    ctx.new_path()
    path(ctx)
    ctx.set_source(fill)
    if outline is None:
        ctx.fill()
        return
    ctx.fill_preserve()
    ctx.set_source_rgb(*mix(outline, INK, 0.7))
    ctx.set_line_width(width)
    ctx.stroke()


def silhouette(ctx, paths, fill, outline, width=OUTLINE):
    ctx.new_path()
    for path in paths:
        path(ctx)
    ctx.set_source_rgb(*mix(outline, INK, 0.8))
    ctx.set_line_width(width * 2)
    ctx.stroke()
    for path in paths:
        path(ctx)
    ctx.set_source(fill)
    ctx.fill_offset = (0, 0)
    ctx.fill()
    ctx.fill_offset = FILL_OFFSET


class BottomShade:
    def __init__(self, top_y, bottom_y, color, alpha):
        self.top_y, self.bottom_y, self.color, self.alpha = top_y, bottom_y, color, alpha


def bottom_shade(top_y, bottom_y, color, alpha):
    return BottomShade(top_y, bottom_y, color, alpha)


def shade_inside(ctx, path, shade):
    raw = ctx.raw
    raw.save()
    raw.new_path()
    path(raw)
    box = raw.fill_extents()
    raw.clip()
    low, high = sorted((shade.top_y, shade.bottom_y))
    start = low + (high - low) * 0.35
    hatch(raw, (box[0], start, box[2], box[3]), shade.color, min(0.5, shade.alpha + 0.1), 1.0, -35, 0.4)
    raw.restore()


def gloss(ctx, cx, cy, width, height, alpha=0.75, angle=-25):
    if width * height < 20:
        paint(ctx, ellipse(cx, cy, width * 0.6, height * 0.6, angle), solid((1, 1, 1), 0.85))


def blush(ctx, cx, cy, width=7, height=4.2, alpha=0.6):
    paint(ctx, ellipse(cx, cy, width * 0.85, height * 0.8), solid((1, 0.52, 0.58), alpha * 0.8))


def stroke_line(ctx, points, color, width, alpha=1):
    ctx.new_path()
    ctx.move_to(*points[0])
    for point in points[1:]:
        ctx.line_to(*point)
    ctx.set_source_rgba(*color, alpha)
    ctx.set_line_width(width)
    ctx.stroke()


def arc_line(ctx, cx, cy, radius, start, end, color, width, alpha=1):
    ctx.new_path()
    ctx.arc(cx, cy, radius, math.radians(start), math.radians(end))
    ctx.set_source_rgba(*color, alpha)
    ctx.set_line_width(width)
    ctx.stroke()


def eye(ctx, cx, cy, mood="idle"):
    look, (px, py) = EYE_LOOKS[mood]
    if look == "closed":
        ctx.new_path()
        ctx.move_to(cx - 5.2, cy + 1.2)
        quad_to(ctx, (cx, cy + 4.6), (cx + 5.2, cy + 1.2))
        ctx.set_source_rgb(*INK)
        ctx.set_line_width(1.5)
        ctx.stroke()
        return
    if look == "happy":
        ctx.new_path()
        ctx.move_to(cx - 5.4, cy + 2.6)
        quad_to(ctx, (cx, cy - 5.4), (cx + 5.4, cy + 2.6))
        ctx.set_source_rgb(*INK)
        ctx.set_line_width(1.7)
        ctx.stroke()
        return
    paint(ctx, ellipse(cx, cy, 12.6, 14.6), solid((1, 1, 1)), INK, 1.1)
    paint(ctx, ellipse(cx + px, cy + py, 7.2, 7.8), solid(INK))
    paint(ctx, circle(cx + px - 1.6, cy + py - 1.8, 2.6), solid((1, 1, 1)))


def brow_shape(cx, cy, length, thickness, angle, arch):
    def path(ctx):
        ctx.save()
        ctx.translate(cx, cy)
        ctx.rotate(math.radians(angle))
        ctx.move_to(-length / 2, 0)
        quad_to(ctx, (0, -arch * 2 - thickness), (length / 2, 0))
        quad_to(ctx, (0, -arch * 2 + thickness), (-length / 2, 0))
        ctx.close_path()
        ctx.restore()
    return path


def brow(ctx, cx, cy, side, mood, style):
    if mood == "waiting":
        angle, y = side * -4, cy - 12.6
    elif mood == "failed":
        angle, y = side * 20, cy - 10.4
    else:
        return
    paint(ctx, brow_shape(cx + side * style.shift, y + style.gap, style.length, style.thickness, angle, style.arch), solid(style.color))


def eyes(ctx, cx, cy, mood="idle", style=None):
    for side in (-1, 1):
        eye(ctx, cx + side * EYE_SPACING, cy, mood)
        if style is not None:
            brow(ctx, cx + side * EYE_SPACING, cy, side, mood, style)


def teardrop(cx, cy, width, height, angle=0):
    def path(ctx):
        radius = width / 2
        center = height / 2 - radius
        ctx.save()
        ctx.translate(cx, cy)
        ctx.rotate(math.radians(angle))
        ctx.move_to(0, -height / 2)
        ctx.curve_to(radius * 0.35, -height / 2 + (height - radius) * 0.4, radius, center - radius * 0.5, radius, center)
        ctx.arc(0, center, radius, 0, math.pi)
        ctx.curve_to(-radius, center - radius * 0.5, -radius * 0.35, -height / 2 + (height - radius) * 0.4, 0, -height / 2)
        ctx.close_path()
        ctx.restore()
    return path


def motion_arc(ctx, cx, cy, radius, start, end, alpha=0.8):
    arc_line(ctx, cx, cy, radius, start, end, INK, 0.7, alpha)


def badge(ctx, size, mood):
    if mood not in BADGES:
        return
    cx, cy = size[0] / 2 - BADGE_INSET, -size[1] / 2 + BADGE_INSET
    BADGES[mood](ctx, cx, cy)


def laptop_badge(ctx, cx, cy):
    paint(ctx, circle(cx, cy, BADGE_SIZE), solid(rgb((255, 250, 238))), INK, 0.9)
    paint(ctx, rounded_rect(cx, cy - 1, 7, 4.8, 0.8), solid(rgb((150, 200, 245))), rgb((60, 70, 90)), 0.7)
    paint(ctx, polygon([(cx - 4.8, cy + 1.9), (cx + 4.8, cy + 1.9), (cx + 5.6, cy + 3.3), (cx - 5.6, cy + 3.3)]), solid(rgb((196, 202, 214))), rgb((60, 70, 90)), 0.7)


def check_badge(ctx, cx, cy):
    paint(ctx, circle(cx, cy, BADGE_SIZE), solid(rgb((222, 246, 214))), INK, 0.9)
    stroke_line(ctx, [(cx - 3.1, cy + 0.1), (cx - 0.9, cy + 2.6), (cx + 3.3, cy - 2.6)], rgb((70, 186, 80)), 1.9)


def clock_badge(ctx, cx, cy):
    paint(ctx, circle(cx, cy, BADGE_SIZE), solid(rgb((255, 250, 238))), INK, 0.9)
    for angle in (0, 90, 180, 270):
        radians = math.radians(angle)
        stroke_line(ctx, [(cx + 3.6 * math.cos(radians), cy + 3.6 * math.sin(radians)), (cx + 4.4 * math.cos(radians), cy + 4.4 * math.sin(radians))], INK, 0.6, 0.8)
    stroke_line(ctx, [(cx, cy), (cx, cy - 3.2)], INK, 0.9)
    stroke_line(ctx, [(cx, cy), (cx + 2.4, cy + 0.6)], INK, 0.9)
    paint(ctx, circle(cx, cy, 1.1), solid(INK))


def drop_badge(ctx, cx, cy):
    paint(ctx, circle(cx, cy, BADGE_SIZE), solid(rgb((226, 240, 255))), INK, 0.9)
    paint(ctx, teardrop(cx, cy + 0.2, 5.6, 8), solid(rgb((96, 170, 245))), rgb((40, 90, 160)), 0.8)
    paint(ctx, ellipse(cx - 1, cy + 1.2, 1.2, 2), solid((1, 1, 1), 0.85))


def smile(ctx, cx, cy, width, color, line=1.1):
    ctx.new_path()
    ctx.move_to(cx - width / 2, cy)
    quad_to(ctx, (cx, cy + width * 0.55), (cx + width / 2, cy))
    ctx.set_source_rgb(*color)
    ctx.set_line_width(line)
    ctx.stroke()


def turn(ctx, start_x, end_x, y, downward):
    center = (start_x + end_x) / 2
    radius = abs(end_x - start_x) / 2
    if downward:
        ctx.arc(center, y, radius, 0, math.pi)
    else:
        ctx.arc(center, y, radius, math.pi, 2 * math.pi)


def paperclip(ctx, mood):
    width, height = catalog.CHARACTER_SIZES["paperclip"]
    left, top = -width / 2, -height / 2
    outer_left, inner_left = left + width * 0.1, left + width * 0.32
    inner_right, outer_right = left + width * 0.64, left + width * 0.9
    clip_top, inner_bottom, outer_bottom = top + height * 0.17, top + height * 0.7, top + height * 0.8
    start, end = top + height * 0.3, top + height * 0.4

    def wire(ctx):
        ctx.new_path()
        ctx.move_to(inner_right, start)
        ctx.line_to(inner_right, inner_bottom)
        turn(ctx, inner_right, inner_left, inner_bottom, True)
        ctx.line_to(inner_left, clip_top)
        turn(ctx, inner_left, outer_right, clip_top, False)
        ctx.line_to(outer_right, outer_bottom)
        turn(ctx, outer_right, outer_left, outer_bottom, True)
        ctx.line_to(outer_left, end)

    wire(ctx)
    ctx.set_source_rgb(*mix(rgb((92, 104, 118)), INK, 0.6))
    ctx.set_line_width(5 + OUTLINE * 2)
    ctx.stroke()
    metal = FlatPattern(-width / 2, -height / 2, width / 2, height / 2)
    metal.add_color_stop_rgb(0, *rgb((244, 247, 250)))
    metal.add_color_stop_rgb(0.35, *rgb((196, 204, 214)))
    metal.add_color_stop_rgb(0.6, *rgb((232, 236, 241)))
    metal.add_color_stop_rgb(1, *rgb((140, 150, 163)))
    wire(ctx)
    ctx.set_source(metal)
    ctx.set_line_width(5)
    ctx.stroke()
    ctx.save()
    ctx.translate(-0.9, -0.9)
    wire(ctx)
    ctx.set_source_rgba(1, 1, 1, 0.85)
    ctx.set_line_width(1.1)
    ctx.stroke()
    ctx.restore()
    ctx.save()
    ctx.translate(0.9, 0.9)
    wire(ctx)
    ctx.set_source_rgba(*rgb((90, 100, 115)), 0.35)
    ctx.set_line_width(1)
    ctx.stroke()
    ctx.restore()
    eyes(ctx, 5, -30, mood, Brow(INK, 9, 2.5, 0.6))


def otter(ctx, mood):
    fur = rgb((128, 84, 51))
    dark_fur = rgb((97, 61, 36))
    head_fur = rgb((148, 102, 64))
    cream = rgb((242, 225, 194))
    belly = rgb((214, 178, 136))
    outline = rgb((70, 42, 24))
    for mirror in (-1, 1):
        ear = circle(mirror * 21, -25, 11)
        paint(ctx, ear, volume(mirror * 21, -25, 11, 11, dark_fur), outline)
        paint(ctx, circle(mirror * 21, -24.5, 5), solid(rgb((196, 140, 110))))
    body = ellipse(0, 16, 44, 42)
    paint(ctx, body, volume(0, 16, 44, 42, fur), outline)
    belly_shape = ellipse(0, 21, 28, 26)
    paint(ctx, belly_shape, volume(0, 21, 28, 26, belly, 0.4, 0.12))
    head = ellipse(0, -14, 52, 42)
    paint(ctx, head, volume(0, -14, 52, 42, head_fur), outline)
    shade_inside(ctx, head, bottom_shade(-14, 7, dark_fur, 0.35))
    for offset in (-3, 0, 3):
        stroke_line(ctx, [(offset - 0.8, -35.5), (offset + 0.6, -33.2)], outline, 0.9, 0.7)
    muzzle = combined(circle(-6.5, -1, 16), circle(6.5, -1, 16))
    silhouette(ctx, [circle(-6.5, -1, 16), circle(6.5, -1, 16)], volume(0, -2, 26, 16, cream, 0.5, 0.1), mix(outline, cream, 0.45), 0.9)
    shade_inside(ctx, muzzle, bottom_shade(-6, 7, rgb((200, 170, 135)), 0.45))
    for mirror in (-1, 1):
        for angle, y in ((-10, -1.5), (2, 1), (12, 3.5)):
            radians = math.radians(angle * mirror)
            x = mirror * 18
            dx, dy = 6 * math.cos(radians), 6 * math.sin(radians)
            stroke_line(ctx, [(x - dx, y - dy * mirror), (x + dx, y + dy * mirror)], (1, 1, 1), 0.7, 0.85)
    paint(ctx, ellipse(0, -6, 10, 7), volume(0, -6, 10, 7, rgb((52, 31, 20)), 0.3, 0.2))
    gloss(ctx, -1.8, -7.6, 3.4, 1.8, 0.8, -10)
    for mirror in (-1, 1):
        blush(ctx, mirror * 19, -9, 7, 4.2, 0.6)
    eyes(ctx, 0, -19.25, mood, Brow(rgb((62, 36, 20)), 8, 2.5, 0.7))
    if mood == "finished":
        shell(ctx, 0, 21)
    for mirror in (-1, 1):
        x, y = mirror * 10.5, 12
        if mood == "working":
            y += mirror * 3
        elif mood == "finished":
            x, y = mirror * 10, 17
        paint(ctx, capsule(x, y, 9, 12), volume(x, y, 9, 12, dark_fur), outline)
        for toe in (-2, 0, 2):
            stroke_line(ctx, [(x + toe, y + 4), (x + toe, y + 5.3)], outline, 0.6, 0.6)
    if mood == "working":
        water(ctx)
        for mirror in (-1, 1):
            center = 90 - mirror * 90
            motion_arc(ctx, mirror * 10.5, 12 + mirror * 3, 8.5, center - 30, center + 30)
    if mood == "failed":
        for x, y, angle in ((-24, -31, -35), (-26, -15, -65), (25.5, -10, 65), (24.5, 4, 80)):
            paint(ctx, teardrop(x, y, 3.4, 5.4, angle), solid(rgb((96, 162, 240))), rgb((40, 90, 160)), 0.7)


def shell(ctx, cx, cy):
    pink = rgb((250, 196, 178))
    outline = rgb((200, 110, 96))

    def path(ctx):
        ctx.move_to(cx, cy + 8)
        ctx.line_to(cx - 10, cy - 0.8)
        quad_to(ctx, (cx, cy - 15.2), (cx + 10, cy - 0.8))
        ctx.close_path()

    paint(ctx, path, solid(pink), outline, 1)
    for angle in (-38, -19, 0, 19, 38):
        radians = math.radians(angle)
        stroke_line(ctx, [(cx, cy + 7), (cx + 11 * math.sin(radians), cy + 7 - 11 * math.cos(radians))], rgb((214, 120, 104)), 0.7, 0.9)
    paint(ctx, ellipse(cx, cy + 8, 5, 2.6), solid(lighter(pink, 0.2)), outline, 0.8)


def water(ctx):
    blue = rgb((98, 166, 235))

    def path(ctx):
        ctx.move_to(-28, 27)
        for index in range(8):
            x = -28 + index * 7
            quad_to(ctx, (x + 3.5, 25 if index % 2 == 0 else 29), (x + 7, 27))
        ctx.line_to(28, 33)
        quad_to(ctx, (28, 37), (24, 37))
        ctx.line_to(-24, 37)
        quad_to(ctx, (-28, 37), (-28, 33))
        ctx.close_path()

    paint(ctx, path, solid(blue, 0.72))
    for x, y, width in ((-22, 31, 8), (4, 33.5, 10), (16, 30.5, 6)):
        stroke_line(ctx, [(x, y), (x + width, y)], (0.86, 0.94, 1), 0.9, 0.9)
    for x, y in ((-20, 22.5), (-15, 21), (19, 22), (15, 20.5)):
        paint(ctx, teardrop(x, y, 1.8, 2.8, 0), solid(blue))


def owl(ctx, mood):
    feather = rgb((150, 104, 68))
    wing = rgb((122, 81, 53))
    face = rgb((196, 150, 108))
    cream = rgb((244, 226, 192))
    outline = rgb((74, 47, 29))
    beak = rgb((247, 150, 40))
    for mirror in (-1, 1):
        x, y = mirror * 15, -21.5
        angle = math.radians(mirror * 18)
        points = []
        for px, py in ((0, -4.6), (5.5, 4.6), (-5.5, 4.6)):
            points.append((x + px * math.cos(angle) - py * math.sin(angle), y + px * math.sin(angle) + py * math.cos(angle)))
        paint(ctx, polygon(points), volume(x, y, 11, 10, wing), outline)
    for mirror in (-1, 1):
        paint(ctx, ellipse(mirror * 7, 24.8, 7, 3), volume(mirror * 7, 24.8, 7, 3, beak, 0.3, 0.2), darker(beak, 0.4), 0.9)
    body = circle(0, 0, 52)
    paint(ctx, body, volume(0, 0, 52, 52, feather), outline)
    shade_inside(ctx, body, bottom_shade(5, 26, darker(feather, 0.3), 0.35))
    for row, y in enumerate((-18.5, -16)):
        for x in (-4, 0, 4):
            stroke_line(ctx, [(x - 1.2 + row, y), (x + row, y + 1.2), (x + 1.2 + row, y)], darker(feather, 0.25), 0.7, 0.5)
    belly = circle(0, 11, 30)
    paint(ctx, belly, volume(0, 11, 30, 30, cream, 0.4, 0.1))
    for y, xs in ((8, (-6, 0, 6)), (13, (-9, -3, 3, 9)), (18, (-6, 0, 6))):
        for x in xs:
            stroke_line(ctx, [(x - 1.6, y), (x, y + 1.4), (x + 1.6, y)], rgb((206, 168, 120)), 0.8, 0.9)
    silhouette(ctx, [circle(-8.5, -5.5, 21), circle(8.5, -5.5, 21)], volume(0, -6, 38, 21, face, 0.4, 0.1), mix(outline, face, 0.35), 0.8)
    raised = mood == "finished"
    for mirror in (-1, 1):
        x, y, angle, size = (mirror * 21, -5, mirror * 30, (8.5, 17)) if raised else (mirror * 23, 6, -mirror * 10, (10, 20))
        ctx.save()
        ctx.translate(x, y)
        ctx.rotate(math.radians(angle))
        paint(ctx, ellipse(0, 0, *size), volume(0, 0, *size, wing), outline)
        for step in (-1, 4):
            arc_line(ctx, 0, step, 3, 20, 160, darker(wing, 0.35), 0.7, 0.6)
        ctx.restore()
    eyes(ctx, 0, -5.25, mood, Brow(rgb((92, 58, 34)), 8, 2.6, 0.9))
    for mirror in (-1, 1):
        blush(ctx, mirror * 16, 3, 6.5, 3.8, 0.55)
    paint(ctx, polygon([(-3.6, 2.4), (3.6, 2.4), (0, 7.8)]), volume(0, 4, 7, 5.4, beak, 0.4, 0.2), darker(beak, 0.45), 0.9)


def cup(ctx, mood):
    ax, ay = -5, 9
    if mood != "failed":
        mug(ctx, ax, ay, mood)
        if mood == "working":
            for index, x in enumerate((ax - 8, ax, ax + 8)):
                lift = 2 if index == 1 else 0
                ctx.new_path()
                ctx.move_to(x, ay - 22 - lift)
                ctx.curve_to(x - 3.5, ay - 25 - lift, x + 3.5, ay - 28 - lift, x, ay - 31 - lift)
                ctx.curve_to(x - 3, ay - 33 - lift, x + 2, ay - 35 - lift, x + 0.5, ay - 37 - lift)
                ctx.set_source_rgba(*rgb((170, 178, 192)), 0.95)
                ctx.set_line_width(2.2)
                ctx.stroke()
        return
    pivot = (ax + 2, ay + 4)
    ctx.save()
    ctx.translate(*TIPPED_CUP_SHIFT)
    ctx.translate(*pivot)
    ctx.rotate(math.radians(TIPPED_CUP_ANGLE))
    ctx.scale(TIPPED_CUP_SCALE, TIPPED_CUP_SCALE)
    ctx.translate(-pivot[0], -pivot[1])
    mug(ctx, ax, ay, mood)
    lip = ctx.raw.user_to_device(ax - 21, ay - 14.5)
    ctx.restore()
    lip = ctx.raw.device_to_user(*lip)
    coffee = rgb((112, 66, 38))
    outline = rgb((70, 40, 22))
    floor = 25

    def stream(ctx):
        ctx.move_to(lip[0] + 1.5, lip[1] - 1)
        ctx.curve_to(lip[0] - 1, lip[1] + 4, lip[0] - 1.5, floor - 6, lip[0] - 1, floor - 1)
        ctx.line_to(lip[0] - 6.5, floor - 1)
        ctx.curve_to(lip[0] - 5, floor - 6, lip[0] - 4.5, lip[1] + 3, lip[0] - 2, lip[1] - 1.5)
        ctx.close_path()

    paint(ctx, ellipse(lip[0] + 2, floor, 24, 5.6), solid(coffee), outline, 1)
    paint(ctx, stream, solid(coffee))
    paint(ctx, ellipse(lip[0] + 2, floor - 0.6, 8, 1.6), solid(rgb((196, 140, 92)), 0.6))
    for x, y, d in ((lip[0] - 9, floor - 4.5, 1.8), (lip[0] + 13, floor - 3.5, 1.4)):
        paint(ctx, circle(x, y, d), solid(coffee))


def mug(ctx, ax, ay, mood):
    ceramic = rgb((252, 250, 246))
    outline = mix(rgb((176, 164, 150)), INK, 0.6)
    coffee = rgb((112, 66, 38))
    ctx.new_path()
    ctx.arc(ax + 24, ay - 2, 7.5, 0, 2 * math.pi)
    ctx.set_source_rgb(*outline)
    ctx.set_line_width(4 + OUTLINE * 2)
    ctx.stroke()
    ctx.arc(ax + 24, ay - 2, 7.5, 0, 2 * math.pi)
    handle = FlatPattern(ax + 18, ay - 9, ax + 31, ay + 6)
    handle.add_color_stop_rgb(0, 1, 1, 1)
    handle.add_color_stop_rgb(1, *rgb((214, 206, 196)))
    ctx.set_source(handle)
    ctx.set_line_width(4)
    ctx.stroke()
    arc_line(ctx, ax + 24, ay - 2, 8.6, -80, 10, (1, 1, 1), 0.9, 0.9)
    top = ay - 15.5

    def body(ctx):
        ctx.move_to(ax - 22, top)
        ctx.line_to(ax - 22, ay + 10)
        ctx.curve_to(ax - 22, ay + 17, ax - 17, ay + 20, ax - 10, ay + 20)
        ctx.line_to(ax + 10, ay + 20)
        ctx.curve_to(ax + 17, ay + 20, ax + 22, ay + 17, ax + 22, ay + 10)
        ctx.line_to(ax + 22, top)
        ctx.close_path()

    gradient = FlatPattern(ax - 22, 0, ax + 22, 0)
    gradient.add_color_stop_rgb(0, *rgb((232, 226, 216)))
    gradient.add_color_stop_rgb(0.25, 1, 1, 1)
    gradient.add_color_stop_rgb(0.7, *ceramic)
    gradient.add_color_stop_rgb(1, *rgb((214, 205, 192)))
    paint(ctx, body, gradient, outline)
    shade_inside(ctx, body, bottom_shade(ay + 4, ay + 20, rgb((190, 176, 160)), 0.4))
    gloss(ctx, ax - 15.5, ay, 4, 22, 0.9, 0)
    rim = ellipse(ax, top, 44, 9)
    paint(ctx, rim, vertical(top - 4.5, top + 4.5, rgb((238, 232, 224)), (1, 1, 1)), outline)
    inside = ellipse(ax, top + 0.6, 38, 6.4)
    if mood == "waiting":
        paint(ctx, inside, solid(rgb((228, 221, 210))))
        shade_inside(ctx, inside, bottom_shade(top - 3, top + 4, rgb((176, 164, 150)), 0.5))
        paint(ctx, ellipse(ax + 5, top + 1.8, 7, 1.6), solid(coffee, 0.45))
    else:
        paint(ctx, inside, volume(ax, top + 0.6, 38, 6.4, coffee, 0.25, 0.3))
        shade_inside(ctx, inside, bottom_shade(top + 4, top - 3, rgb((60, 32, 16)), 0.55))
        paint(ctx, ellipse(ax + 6, top + 0.8, 11, 2.6), solid(rgb((196, 140, 92)), 0.55))
        gloss(ctx, ax - 7, top - 0.2, 8, 1.6, 0.55, 0)
    eyes(ctx, ax, ay + 5.75, mood, Brow(rgb((110, 66, 40)), 7.5, 2.2, 0.6))
    for mirror in (-1, 1):
        blush(ctx, ax + mirror * 14.5, ay + 13, 7, 4, 0.6)
    if mood == "finished":
        smile(ctx, ax, ay + 14.6, 5.4, rgb((88, 58, 42)), 1.1)
    for x, y, d in ((ax + 15, ay + 4, 1.4), (ax + 17, ay + 7.5, 0.9), (ax - 12, ay + 17, 1.1)):
        paint(ctx, circle(x, y, d), solid(rgb((205, 190, 172)), 0.6))


def cloud(ctx, mood):
    rainy = mood == "failed"
    if mood == "finished":
        sun(ctx, -17, -19)
    outline = rgb((128, 134, 146)) if rainy else rgb((150, 170, 200))
    puffs = [circle(-12, 1, 27), circle(4, -6, 33), circle(17, 4, 23), capsule(0, 7, 58, 20)]
    fill = FlatPattern(0, -23, 0, 17)
    if rainy:
        fill.add_color_stop_rgb(0, *rgb((200, 204, 212)))
    else:
        fill.add_color_stop_rgb(0, 1, 1, 1)
        fill.add_color_stop_rgb(0.6, *rgb((246, 249, 255)))
        fill.add_color_stop_rgb(1, *rgb((214, 226, 245)))
    silhouette(ctx, puffs, fill, outline)
    union = combined(*puffs)
    shade_inside(ctx, union, bottom_shade(4, 17, rgb((140, 146, 160)) if rainy else rgb((170, 190, 225)), 0.45))
    for cx, cy, w, h in ((4, -16, 14, 6), (-15, -6, 9, 4.5), (18, -2, 7, 3.5)):
        gloss(ctx, cx, cy, w, h, 0.95, -15)
    eyes(ctx, 1, 3.75, mood, Brow(rgb((96, 112, 146)), 7.5, 2.1, 0.8))
    for mirror in (-1, 1):
        blush(ctx, 1 + mirror * 15, 10, 7.5, 4.4, 0.7)
    if mood == "finished":
        smile(ctx, 1, 12.2, 5.4, rgb((90, 104, 135)), 1.1)
    if rainy:
        for x, y in ((-12, 23), (0.5, 26.5), (13, 23)):
            paint(ctx, teardrop(x, y, 3, 6.4, 12), solid(rgb((96, 162, 240))), rgb((40, 90, 160)), 0.7)
        for x, y in ((-6, 21), (7, 21), (-18, 27), (19, 28)):
            stroke_line(ctx, [(x, y), (x - 1, y + 3)], rgb((120, 176, 240)), 0.9, 0.9)


def sun(ctx, cx, cy):
    yellow = rgb((255, 206, 64))
    for index in range(10):
        radians = math.radians(index * 36 + 8)
        stroke_line(ctx, [(cx + 8.5 * math.cos(radians), cy + 8.5 * math.sin(radians)), (cx + 11 * math.cos(radians), cy + 11 * math.sin(radians))], rgb((250, 176, 40)), 1.4)
    paint(ctx, circle(cx, cy, 14), solid(yellow), rgb((210, 140, 20)), 1.1)
    gloss(ctx, cx - 2.5, cy - 2.5, 3, 2, 0.8, -30)


def leaf(ctx, pivot, angle, local_center, color, eye_x, side, mood):
    ctx.save()
    ctx.translate(*pivot)
    ctx.rotate(math.radians(angle))
    ctx.translate(*local_center)
    outline = darker(color, 0.45)
    shape = lens(0, 0, 30, 22)
    gradient = FlatPattern(0, -10, 0, 10)
    gradient.add_color_stop_rgb(0, *lighter(color, 0.3))
    gradient.add_color_stop_rgb(1, *darker(color, 0.15))
    paint(ctx, shape, gradient, outline)
    ctx.new_path()
    ctx.move_to(-local_center[0] * 0.95, 0.5)
    quad_to(ctx, (0, 3.5), (local_center[0] * 0.9, 0))
    ctx.set_source_rgba(*lighter(color, 0.45), 0.8)
    ctx.set_line_width(0.8)
    ctx.stroke()
    gloss(ctx, -local_center[0] * 0.25, -6.5, 12, 3, 0.55, 0)
    eye(ctx, eye_x, 1.75, mood)
    brow(ctx, eye_x, 1.75, side, mood, Brow(rgb((30, 74, 34)), 7.5, 2.4, 0.5))
    blush(ctx, eye_x, 8.2, 6, 3, 0.5)
    ctx.restore()


def plant(ctx, mood):
    stem = rgb((77, 148, 77))
    if mood == "finished":
        paint(ctx, capsule(0, -3, 2.6, 20), solid(stem), darker(stem, 0.45), 0.9)
        paint(ctx, lens(4, -6, 7, 3.6, -30, 0.3), solid(lighter(stem, 0.15)), darker(stem, 0.45), 0.8)
    paint(ctx, capsule(0, 20, 4, 24), vertical(8, 32, lighter(stem, 0.2), darker(stem, 0.2)), darker(stem, 0.45), 1)
    lift = LEAF_ANGLES.get(mood, LEAF_ANGLES["idle"])
    leaf(ctx, (1, 4), lift, (-15, 0), rgb((107, 189, 97)), 2, -1, mood)
    leaf(ctx, (-1, 4), -lift, (15, 0), rgb((92, 173, 87)), -2, 1, mood)
    if mood == "finished":
        blossom(ctx, 0, -15)
    terracotta = rgb((219, 122, 77))
    outline = rgb((140, 70, 40))

    def pot(ctx):
        ctx.move_to(-11.5, 22)
        ctx.line_to(11.5, 22)
        ctx.line_to(9.1, 37.4)
        ctx.curve_to(9, 38, 8.6, 38, 8, 38)
        ctx.line_to(-8, 38)
        ctx.curve_to(-8.6, 38, -9, 38, -9.1, 37.4)
        ctx.close_path()

    gradient = FlatPattern(-12, 0, 12, 0)
    gradient.add_color_stop_rgb(0, *darker(terracotta, 0.12))
    gradient.add_color_stop_rgb(0.3, *lighter(terracotta, 0.15))
    gradient.add_color_stop_rgb(1, *darker(terracotta, 0.25))
    paint(ctx, pot, gradient, outline)
    rim = rounded_rect(0, 22.5, 28, 5.6, 1.8)
    paint(ctx, rim, vertical(19.7, 25.3, lighter(terracotta, 0.2), darker(terracotta, 0.1)), outline)
    paint(ctx, ellipse(0, 20.4, 22, 2.2), solid(rgb((92, 58, 38))))
    gloss(ctx, -6.5, 30, 2.4, 9, 0.5, 0)
    for x, y in ((4, 30), (6, 34), (-2, 35)):
        paint(ctx, circle(x, y, 0.9), solid(darker(terracotta, 0.3), 0.5))


def blossom(ctx, cx, cy):
    pink = rgb((255, 128, 168))
    outline = rgb((200, 70, 112))
    for angle in (0, 72, 144, 216, 288):
        ctx.save()
        ctx.translate(cx, cy)
        ctx.rotate(math.radians(angle))
        paint(ctx, ellipse(0, -4, 5.6, 7), solid(pink), outline, 0.9)
        ctx.restore()
    paint(ctx, circle(cx, cy, 5), solid(rgb((255, 214, 64))), rgb((200, 140, 20)), 0.8)


def tiger(ctx, mood):
    fur = rgb((250, 150, 50))
    dark_fur = rgb((226, 118, 32))
    cream = rgb((253, 246, 232))
    stripe = rgb((56, 33, 20))
    outline = rgb((150, 74, 20))
    nose = rgb((236, 120, 125))
    side = -1 if mood == "working" else 1
    tiger_tail(ctx, side, fur, stripe, outline)
    if mood == "working":
        for radius, start, end in ((30, -112, -99), (27, -108, -98)):
            motion_arc(ctx, -14, 26, radius, start, end)
    for mirror in (-1, 1):
        if mood == "failed":
            paint(ctx, ellipse(mirror * 22.5, -20, 12, 8.4, mirror * 25), volume(mirror * 22.5, -20, 12, 8.4, dark_fur), outline)
            paint(ctx, ellipse(mirror * 22.5, -19.7, 6, 4.2, mirror * 25), solid(rgb((255, 214, 200))))
        else:
            paint(ctx, circle(mirror * 19.5, -29.6, 12), volume(mirror * 19.5, -29.6, 12, 12, dark_fur), outline)
            paint(ctx, circle(mirror * 19.5, -29.1, 6), solid(rgb((255, 214, 200))))
    body = ellipse(0, 17, 44, 38)
    paint(ctx, body, volume(0, 17, 44, 38, fur), outline)
    paint(ctx, ellipse(0, 22, 26, 24), volume(0, 22, 26, 24, cream, 0.3, 0.08))
    ctx.save()
    ctx.new_path()
    body(ctx)
    ctx.clip()
    for mirror in (-1, 1):
        for y in (14, 24):
            paint(ctx, lens(mirror * 19, y, 10, 3, -mirror * 25, 0.15), solid(stripe))
    ctx.restore()
    for mirror in (-1, 1):
        paint(ctx, ellipse(mirror * 10, 32.2, 13, 7.4), volume(mirror * 10, 32.2, 13, 7.4, fur, 0.4, 0.15), outline)
        for toe in (-2.2, 0, 2.2):
            stroke_line(ctx, [(mirror * 10 + toe, 33.6), (mirror * 10 + toe, 35.2)], outline, 0.6, 0.7)
    head = ellipse(0, -13, 54, 44)
    paint(ctx, head, volume(0, -13, 54, 44, fur), outline)
    ctx.save()
    ctx.new_path()
    head(ctx)
    ctx.clip()
    paint(ctx, lens(0, -31, 3.4, 8, 90, 0.15), solid(stripe))
    for mirror in (-1, 1):
        paint(ctx, lens(mirror * 4.3, -31.2, 2.4, 5.6, 90 - mirror * 16, 0.15), solid(stripe))
    for mirror in (-1, 1):
        for y, angle in ((-18, -12), (-11, 0), (-4, 12)):
            paint(ctx, lens(mirror * 25, y, 11, 3, mirror * angle, 0.15), solid(stripe))
    ctx.restore()
    muzzle = combined(circle(-6.5, 0, 16), circle(6.5, 0, 16))
    silhouette(ctx, [circle(-6.5, 0, 16), circle(6.5, 0, 16)], volume(0, -1, 26, 16, cream, 0.3, 0.06), mix(outline, cream, 0.5), 0.9)
    shade_inside(ctx, muzzle, bottom_shade(-4, 8, rgb((230, 200, 170)), 0.45))
    for mirror in (-1, 1):
        for x, y in ((5, 1.5), (7.5, -0.5), (8, 3)):
            paint(ctx, circle(mirror * x, y, 0.8), solid(rgb((210, 160, 120))))
    paint(ctx, ellipse(0, -5, 9.5, 6.5), volume(0, -5, 9.5, 6.5, nose, 0.35, 0.15), darker(nose, 0.35), 0.8)
    gloss(ctx, -1.6, -6.4, 3, 1.5, 0.8, -10)
    if mood == "finished":
        smile(ctx, 0, 0.4, 8, rgb((110, 60, 40)), 1.2)
    for mirror in (-1, 1):
        blush(ctx, mirror * 15.5, -6.5, 6.5, 3.6, 0.6)
    eyes(ctx, 0, -18.25, mood, Brow(stripe, 6, 2.3, 0.5, 2, 1.8))


def tiger_tail(ctx, side, fur, stripe, outline):
    x, pivot = side * 14, (side * 14, 26)
    paint(ctx, capsule(x, 12, 6, 28, side * 28, pivot), volume(x, 12, 6, 28, fur), outline)
    ctx.save()
    ctx.translate(*pivot)
    ctx.rotate(math.radians(side * 28))
    ctx.translate(-pivot[0], -pivot[1])
    ctx.new_path()
    capsule(x, 12, 6, 28)(ctx)
    ctx.clip()
    paint(ctx, rounded_rect(x, 0, 8, 9, 3), solid(stripe))
    paint(ctx, lens(x, 8.5, 8, 2.2, 0, 0.1), solid(stripe))
    ctx.restore()


def accessory_canvas():
    return canvas(catalog.ACCESSORY_SIZE)


def dome(cx, top, width, height):
    def path(ctx):
        kappa = 0.5523
        left, right, bottom = cx - width / 2, cx + width / 2, top + height
        ctx.move_to(left, bottom)
        ctx.curve_to(left, bottom - height * kappa, cx - width / 2 * kappa, top, cx, top)
        ctx.curve_to(cx + width / 2 * kappa, top, right, bottom - height * kappa, right, bottom)
        ctx.close_path()
    return path


def cap():
    surface, ctx = accessory_canvas()
    red = rgb((232, 52, 52))
    outline = rgb((128, 20, 22))
    shape = dome(0, -18, 36, 18)
    paint(ctx, shape, volume(0, -9, 36, 18, red, 0.35, 0.25), outline)
    for x in (-9, 9):
        ctx.new_path()
        ctx.move_to(0, -18)
        quad_to(ctx, (x * 1.2, -12), (x * 1.5, 0))
        ctx.set_source_rgba(*darker(red, 0.35), 0.7)
        ctx.set_line_width(0.7)
        ctx.stroke()
    paint(ctx, circle(0, -18, 3), volume(0, -18, 3, 3, red), outline, 0.8)
    paint(ctx, capsule(0, 0, 42, 6), vertical(-3, 3, rgb((196, 30, 34)), rgb((150, 16, 22))), outline)
    gloss(ctx, -9, -13, 9, 4, 0.55, -25)
    paint(ctx, circle(0, -9, 12), volume(0, -9, 12, 12, (1, 1, 1), 0, 0.08), outline, 0.8)
    paint(ctx, rounded_rect(0, -12.2, 7, 2, 0.8), solid(rgb((219, 38, 41))))
    paint(ctx, rounded_rect(0, -8.6, 2.2, 7, 0.8), solid(rgb((219, 38, 41))))
    return to_image(surface)


def glasses():
    surface, ctx = accessory_canvas()
    frame = rgb((34, 30, 38))
    for mirror in (-1, 1):
        paint(ctx, capsule(mirror * 21, -3, 6, 2), solid(frame))
    for mirror in (-1, 1):
        lens_shape = circle(mirror * 10, 0, 17)
        tint = FlatPattern(mirror * 10 - 8, -8, mirror * 10 + 8, 8)
        tint.add_color_stop_rgba(0, 0.85, 0.93, 1, 0.35)
        tint.add_color_stop_rgba(1, 0.6, 0.75, 0.95, 0.18)
        paint(ctx, lens_shape, tint)
        ctx.save()
        ctx.new_path()
        lens_shape(ctx)
        ctx.clip()
        stroke_line(ctx, [(mirror * 10 - 6, 2), (mirror * 10 + 1, -6)], (1, 1, 1), 2, 0.6)
        stroke_line(ctx, [(mirror * 10 - 2, 5), (mirror * 10 + 4, -2)], (1, 1, 1), 0.9, 0.45)
        ctx.restore()
        ctx.new_path()
        ctx.arc(mirror * 10, 0, 8.5, 0, 2 * math.pi)
        ctx.set_source_rgb(*frame)
        ctx.set_line_width(2.4)
        ctx.stroke()
        arc_line(ctx, mirror * 10, 0, 8.5, 200, 260, rgb((120, 112, 130)), 0.8, 0.9)
    paint(ctx, capsule(0, -2, 5, 2), solid(frame))
    return to_image(surface)


def bow_tie_shape(ctx):
    width, height, bulge = 24, 13, 0.08
    left, right, top, bottom = -width / 2, width / 2, -height / 2, height / 2
    ctx.move_to(0, 0)
    ctx.line_to(left, top)
    quad_to(ctx, (left - width * bulge, 0), (left, bottom))
    ctx.close_path()
    ctx.move_to(0, 0)
    ctx.line_to(right, top)
    quad_to(ctx, (right + width * bulge, 0), (right, bottom))
    ctx.close_path()


def bow_tie():
    surface, ctx = accessory_canvas()
    pink = rgb((226, 54, 96))
    outline = rgb((126, 22, 52))
    paint(ctx, bow_tie_shape, volume(0, 0, 26, 14, pink, 0.3, 0.25), outline)
    for x, y in ((-7, -2), (-8, 3), (7, -2), (8, 3), (-4, 0.5), (4, 0.5)):
        paint(ctx, circle(x, y, 1.6), solid((1, 1, 1), 0.85))
    for mirror in (-1, 1):
        stroke_line(ctx, [(mirror * 3.5, -1.5), (mirror * 7, -0.5)], darker(pink, 0.35), 0.6, 0.7)
        stroke_line(ctx, [(mirror * 3.5, 1.5), (mirror * 7, 0.5)], darker(pink, 0.35), 0.6, 0.7)
    paint(ctx, rounded_rect(0, 0, 6, 8, 2), volume(0, 0, 6, 8, darker(pink, 0.15), 0.3, 0.2), outline, 1)
    gloss(ctx, -7, -3.5, 6, 2.2, 0.5, -20)
    return to_image(surface)


def headphones():
    surface, ctx = accessory_canvas()
    band = rgb((48, 50, 60))
    ctx.new_path()
    ctx.save()
    ctx.scale(27, 22)
    ctx.arc(0, 0, 1, math.pi, 2 * math.pi)
    ctx.restore()
    ctx.set_source_rgb(*rgb((22, 22, 28)))
    ctx.set_line_width(3.5 + 2)
    ctx.stroke()
    ctx.save()
    ctx.scale(27, 22)
    ctx.arc(0, 0, 1, math.pi, 2 * math.pi)
    ctx.restore()
    ctx.set_source_rgb(*band)
    ctx.set_line_width(3.5)
    ctx.stroke()
    ctx.save()
    ctx.scale(27, 22)
    ctx.arc(0, 0, 0.97, math.radians(200), math.radians(300))
    ctx.restore()
    ctx.set_source_rgba(1, 1, 1, 0.45)
    ctx.set_line_width(0.9)
    ctx.stroke()
    blue = rgb((80, 172, 242))
    for mirror in (-1, 1):
        paint(ctx, capsule(mirror * 27, 2, 8.6, 16), volume(mirror * 27, 2, 8.6, 16, rgb((60, 62, 74)), 0.3, 0.3), rgb((20, 20, 26)))
        paint(ctx, capsule(mirror * 27, 2, 5, 10), volume(mirror * 27, 2, 5, 10, blue, 0.4, 0.2))
        gloss(ctx, mirror * 27 - 2, -3, 2.4, 4, 0.6, 0)
    return to_image(surface)


def beanie():
    surface, ctx = accessory_canvas()
    blue = rgb((76, 140, 228))
    outline = rgb((26, 62, 130))
    shape = dome(0, -22, 38, 20)
    paint(ctx, shape, volume(0, -12, 38, 20, blue, 0.3, 0.25), outline)
    ctx.save()
    ctx.new_path()
    shape(ctx)
    ctx.clip()
    for x in range(-16, 17, 4):
        for y in range(-20, -2, 4):
            stroke_line(ctx, [(x - 1.2, y), (x, y + 1.6), (x + 1.2, y)], darker(blue, 0.25), 0.55, 0.6)
    ctx.restore()
    cuff = rounded_rect(0, 0, 42, 9, 4)
    paint(ctx, cuff, vertical(-4.5, 4.5, rgb((62, 112, 200)), rgb((42, 88, 170))), outline)
    for x in (-14, -7, 0, 7, 14):
        paint(ctx, capsule(x, 0, 1.5, 5), solid(rgb((36, 74, 150))))
    gloss(ctx, -9, -15, 10, 4, 0.5, -25)
    for dx, dy, d in ((0, -24, 10), (-2.5, -25.5, 5), (2.5, -25, 5), (0, -22.5, 6)):
        paint(ctx, circle(dx, dy, d), volume(dx, dy, d, d, rgb((250, 250, 252)), 0.1, 0.12))
    ctx.new_path()
    ctx.arc(0, -24, 5, 0, 2 * math.pi)
    ctx.set_source_rgba(*rgb((170, 180, 200)), 0.8)
    ctx.set_line_width(0.8)
    ctx.stroke()
    for dx, dy in ((-2, -26), (2, -25), (0, -22.5)):
        paint(ctx, circle(dx, dy, 1.4), solid(rgb((215, 222, 235))))
    return to_image(surface)


def scarf():
    surface, ctx = accessory_canvas()
    red = rgb((220, 56, 62))
    cream = rgb((252, 242, 224))
    outline = rgb((128, 26, 34))
    pivot = (17, 1.25)
    ctx.save()
    ctx.translate(*pivot)
    ctx.rotate(math.radians(-8))
    ctx.translate(-pivot[0], -pivot[1])
    tail = rounded_rect(17, 6.25, 9, 10, 2.5)
    paint(ctx, tail, vertical(1.25, 11.25, red, darker(red, 0.15)), outline, 1)
    paint(ctx, rounded_rect(17, 6.25, 9, 3, 0.5), solid(cream))
    for x in (14, 17, 20):
        paint(ctx, capsule(x, 13.25, 1.5, 3.2), solid(red), outline, 0.5)
    ctx.restore()
    band = capsule(0, 0, 46, 9)
    paint(ctx, band, solid(red), outline)
    ctx.save()
    ctx.new_path()
    band(ctx)
    ctx.clip()
    for index in range(6):
        x = -17.5 + index * 7
        paint(ctx, rounded_rect(x, 0, 3, 9, 0.3), solid(cream))
    ctx.set_source(vertical(-4.5, 4.5, (1, 1, 1), (0.3, 0.05, 0.08)))
    ctx.paint_with_alpha(0.22)
    ctx.restore()
    ctx.new_path()
    band(ctx)
    ctx.set_source_rgb(*outline)
    ctx.set_line_width(OUTLINE)
    ctx.stroke()
    return to_image(surface)


def mustache():
    surface, ctx = accessory_canvas()
    brown = rgb((70, 42, 26))
    width, height = 32, 11

    def side(mirror):
        def point(unit):
            return (mirror * unit[0] * width / 2, -height / 2 + unit[1] * height)

        def path(ctx):
            ctx.move_to(*point((0, 0.15)))
            ctx.curve_to(*point((0.35, -0.05)), *point((0.65, 0.6)), *point((0.96, 0.02)))
            ctx.curve_to(*point((0.98, 0.7)), *point((0.4, 1.05)), *point((0, 0.7)))
            ctx.close_path()
        return path

    shapes = [side(-1), side(1)]
    silhouette(ctx, shapes, volume(0, -1, 32, 11, brown, 0.3, 0.2), rgb((34, 20, 12)), 0.7)
    for mirror in (-1, 1):
        ctx.new_path()
        ctx.move_to(mirror * 2, -2)
        quad_to(ctx, (mirror * 8, -3.5), (mirror * 12, -1.5))
        ctx.set_source_rgba(1, 1, 1, 0.3)
        ctx.set_line_width(0.8)
        ctx.stroke()
    return to_image(surface)


def flower():
    surface, ctx = accessory_canvas()
    pink = rgb((255, 128, 168))
    outline = rgb((200, 70, 112))
    for angle in (0, 72, 144, 216, 288):
        ctx.save()
        ctx.rotate(math.radians(angle))
        paint(ctx, ellipse(0, -4, 6, 8), volume(0, -4.5, 6, 8, pink, 0.4, 0.15), outline, 0.8)
        stroke_line(ctx, [(0, -2), (0, -5.5)], darker(pink, 0.2), 0.5, 0.6)
        ctx.restore()
    paint(ctx, circle(0, 0, 5), volume(0, 0, 5, 5, rgb((255, 214, 64)), 0.4, 0.2), rgb((200, 140, 20)), 0.7)
    for x, y in ((-0.8, -0.6), (0.9, 0.2), (-0.2, 1)):
        paint(ctx, circle(x, y, 0.6), solid(rgb((210, 140, 30))))
    return to_image(surface)


def spoon():
    surface, ctx = accessory_canvas()
    silver = FlatPattern(-3, 0, 3, 0)
    silver.add_color_stop_rgb(0, *rgb((248, 250, 252)))
    silver.add_color_stop_rgb(0.5, *rgb((210, 216, 224)))
    silver.add_color_stop_rgb(1, *rgb((150, 158, 170)))
    outline = rgb((110, 118, 132))
    paint(ctx, capsule(0, -12, 3.5, 24), silver, outline, 0.8)
    paint(ctx, ellipse(0, -22, 6, 9), silver, outline, 0.8)
    gloss(ctx, -1, -23, 1.6, 4.5, 0.9, 0)
    stroke_line(ctx, [(-0.6, -16), (-0.6, -2)], (1, 1, 1), 0.6, 0.8)
    return to_image(surface)


def post_it():
    surface, ctx = accessory_canvas()
    yellow = rgb((255, 228, 92))
    outline = rgb((196, 156, 30))
    ctx.save()
    ctx.rotate(math.radians(-6))

    def note(ctx):
        ctx.move_to(-17, -17)
        ctx.line_to(17, -17)
        ctx.line_to(17, 9)
        ctx.line_to(9, 17)
        ctx.line_to(-17, 17)
        ctx.close_path()

    paint(ctx, note, solid(yellow), outline)
    paint(ctx, rounded_rect(0, -14.2, 33, 5, 0.5), solid(darker(yellow, 0.08), 0.7))
    paint(ctx, polygon([(17, 9), (9, 17), (10.2, 10.2)]), solid(darker(yellow, 0.18)), outline, 1)
    for y, end in ((-6, 10), (0, 11), (6, 4)):
        points = [(-11 + step * 3, y + (0.6 if step % 2 else -0.6)) for step in range(int((end + 11) / 3) + 1)]
        stroke_line(ctx, points, INK, 0.9, 0.85)
    ctx.restore()
    return to_image(surface)


def starfish():
    surface, ctx = accessory_canvas()
    coral = rgb((255, 146, 96))
    outline = rgb((190, 80, 40))
    outer, inner, tip, cy = 20, 8.5, 3.4, 2

    def point(radius, angle):
        radians = math.radians(angle)
        return (radius * math.cos(radians), cy + radius * math.sin(radians))

    def path(ctx):
        angles = [-90 + 72 * index for index in range(5)]
        for index, angle in enumerate(angles):
            center = point(outer - tip, angle)
            normal = math.radians(angle - 90)
            start = (center[0] + tip * math.cos(normal), center[1] + tip * math.sin(normal))
            if index == 0:
                ctx.move_to(*start)
            else:
                quad_to(ctx, point(inner, angle - 36), start)
            ctx.arc(center[0], center[1], tip, math.radians(angle - 90), math.radians(angle + 90))
        first = point(outer - tip, angles[0])
        normal = math.radians(angles[0] - 90)
        quad_to(ctx, point(inner, angles[0] - 36), (first[0] + tip * math.cos(normal), first[1] + tip * math.sin(normal)))
        ctx.close_path()

    paint(ctx, path, solid(coral), outline)
    for index in range(5):
        angle = -90 + 72 * index
        for radius, diameter in ((6.5, 2.2), (11, 1.8), (14.8, 1.4)):
            paint(ctx, circle(*point(radius, angle), diameter), solid(rgb((255, 214, 184))))
    paint(ctx, circle(0, cy, 2.6), solid(rgb((255, 214, 184))))
    return to_image(surface)


def book():
    surface, ctx = accessory_canvas()
    cover = rgb((70, 118, 196))
    paper = rgb((253, 248, 236))
    outline = rgb((40, 60, 110))
    ctx.translate(0, -2.8)
    ctx.scale(0.9, 0.9)
    paint(ctx, rounded_rect(0, 1.5, 42, 27, 2.5), solid(cover), outline)

    def page(mirror):
        def path(ctx):
            ctx.move_to(0, -9.5)
            quad_to(ctx, (mirror * 9, -13.5), (mirror * 18.5, -11))
            ctx.line_to(mirror * 18.5, 11)
            quad_to(ctx, (mirror * 9, 8.5), (0, 12.5))
            ctx.close_path()
        return path

    for mirror in (-1, 1):
        paint(ctx, page(mirror), solid(paper), rgb((150, 136, 110)), 1)
        for row in range(5):
            y = -6.5 + row * 3.6
            stroke_line(ctx, [(mirror * 3.5, y), (mirror * (15 if row < 4 else 10), y - 0.8)], rgb((150, 160, 180)), 0.7, 0.9)
    stroke_line(ctx, [(0, -9.5), (0, 12.5)], rgb((150, 136, 110)), 0.8, 0.9)
    paint(ctx, polygon([(4, 11.5), (7, 11), (7, 19), (5.5, 17.2), (4, 19)]), solid(rgb((232, 70, 80))), rgb((140, 30, 40)), 0.8)
    return to_image(surface)


def rainbow():
    surface, ctx = accessory_canvas()
    colors = [(236, 82, 82), (255, 160, 64), (255, 214, 72), (110, 196, 110), (90, 160, 236), (156, 120, 220)]
    cx, cy, outer, band = 0, 8, 23, 2.8
    ctx.scale(0.88, 0.88)
    for index, color in enumerate(colors):
        radius = outer - index * band

        def path(ctx, radius=radius):
            ctx.arc(cx, cy, radius, math.pi, 2 * math.pi)
            ctx.arc_negative(cx, cy, radius - band, 2 * math.pi, math.pi)
            ctx.close_path()

        paint(ctx, path, solid(rgb(color)))
    arc_line(ctx, cx, cy, outer, 180, 360, INK, 1.2)
    arc_line(ctx, cx, cy, outer - band * len(colors), 180, 360, INK, 1.2)
    for mirror in (-1, 1):
        puffs = [circle(mirror * 15, cy + 2, 9), circle(mirror * 20, cy + 1, 8), circle(mirror * 18, cy - 3, 8), capsule(mirror * 17.5, cy + 3.2, 16, 6)]
        fill = FlatPattern()
        fill.add_color_stop_rgb(0, 1, 1, 1)
        silhouette(ctx, puffs, fill, rgb((150, 170, 200)), 1)
    return to_image(surface)


def watering_can():
    surface, ctx = accessory_canvas()
    green = rgb((96, 182, 124))
    outline = rgb((40, 96, 60))
    dx = -2
    ctx.translate(-3.1, 1.2)
    ctx.scale(0.88, 0.88)

    def handle(ctx):
        ctx.new_path()
        ctx.move_to(dx - 12, -4)
        ctx.curve_to(dx - 12, -20, dx + 6, -20, dx + 6, -6)

    def spout(ctx):
        ctx.new_path()
        ctx.move_to(dx + 8, 10)
        ctx.line_to(dx + 19, -6)

    for path, width in ((handle, 3), (spout, 3.6)):
        path(ctx)
        ctx.set_source_rgb(*mix(outline, INK, 0.6))
        ctx.set_line_width(width + OUTLINE * 2)
        ctx.stroke()
        path(ctx)
        ctx.set_source_rgb(*green)
        ctx.set_line_width(width)
        ctx.stroke()
    body = polygon([(dx - 14, -6), (dx + 9, -6), (dx + 11, 16), (dx - 16, 16)])
    paint(ctx, body, solid(green), outline)
    paint(ctx, ellipse(dx - 2.5, -6, 23, 4.4), solid(darker(green, 0.25)), outline, 1)
    paint(ctx, capsule(dx - 2.5, 4, 25, 3.2), solid(lighter(green, 0.3)))
    paint(ctx, rounded_rect(dx + 20.5, -8, 6, 4, 1.4, -35), solid(darker(green, 0.1)), outline, 1)
    for x, y in ((dx + 24, -3), (dx + 26.5, 0.5), (dx + 23, 2)):
        paint(ctx, teardrop(x, y, 1.8, 3, 0), solid(rgb((96, 170, 245))))
    return to_image(surface)


def yarn_ball():
    surface, ctx = accessory_canvas()
    purple = rgb((156, 100, 214))
    outline = rgb((80, 40, 120))
    cx, cy = -3, -3
    ctx.new_path()
    ctx.move_to(cx + 9, cy + 12)
    ctx.curve_to(cx + 14, cy + 22, cx + 22, cy + 16, cx + 18, cy + 12)
    ctx.curve_to(cx + 15, cy + 8, cx + 14, cy + 20, cx + 23, cy + 20)
    ctx.set_source_rgb(*rgb((176, 124, 228)))
    ctx.set_line_width(1.4)
    ctx.stroke()
    ball = circle(cx, cy, 31)
    paint(ctx, ball, solid(purple), outline)
    ctx.save()
    ctx.new_path()
    ball(ctx)
    ctx.clip()
    for angle, shade in ((-35, rgb((206, 168, 240))), (40, rgb((188, 140, 232))), (95, rgb((206, 168, 240)))):
        for radius in (7, 11.5, 16):
            ctx.save()
            ctx.translate(cx, cy)
            ctx.rotate(math.radians(angle))
            ctx.scale(1, 0.45)
            ctx.new_path()
            ctx.arc(0, 0, radius, math.radians(200), math.radians(340))
            ctx.restore()
            ctx.set_source_rgba(*shade, 0.95)
            ctx.set_line_width(0.9)
            ctx.stroke()
    ctx.restore()
    return to_image(surface)


CHARACTERS = {
    "paperclip": paperclip,
    "otter": otter,
    "owl": owl,
    "cup": cup,
    "cloud": cloud,
    "plant": plant,
    "tiger": tiger,
}
ACCESSORIES = {
    "cap": cap,
    "glasses": glasses,
    "bowTie": bow_tie,
    "headphones": headphones,
    "beanie": beanie,
    "scarf": scarf,
    "mustache": mustache,
    "flower": flower,
}
CUSTOM_ACCESSORIES = {
    "post-it": post_it,
    "starfish": starfish,
    "book": book,
    "spoon": spoon,
    "rainbow": rainbow,
    "wateringCan": watering_can,
    "yarnBall": yarn_ball,
}
BADGES = {
    "working": laptop_badge,
    "finished": check_badge,
    "waiting": clock_badge,
    "failed": drop_badge,
}


def character(kind, mood):
    size = catalog.CHARACTER_SIZES[kind]
    surface, ctx = canvas(size)
    CHARACTERS[kind](ctx, mood)
    badge(ctx, size, mood)
    return to_image(surface)


def main():
    for kind in CHARACTERS:
        for mood in catalog.MOODS + [catalog.BLINK]:
            catalog.save_character(character(kind, mood), kind, STYLE, mood)
    for accessory, draw in ACCESSORIES.items():
        catalog.save_accessory(draw(), accessory, STYLE)
    for kind, accessory in catalog.CUSTOM_ACCESSORIES.items():
        catalog.save_custom_accessory(CUSTOM_ACCESSORIES[accessory](), kind, STYLE)


if __name__ == "__main__":
    main()
