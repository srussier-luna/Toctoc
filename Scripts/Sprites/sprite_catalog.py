import json
from pathlib import Path

from PIL import Image

SCALE = 4
CATALOG = Path(__file__).resolve().parents[2] / "Clippy" / "Assets.xcassets"
CHARACTER_SIZES = {
    "paperclip": (48, 110),
    "otter": (60, 74),
    "owl": (60, 54),
    "cup": (60, 58),
    "cloud": (60, 64),
    "plant": (60, 76),
    "tiger": (60, 72),
}
ACCESSORIES = ["cap", "glasses", "bowTie", "headphones", "beanie", "scarf", "mustache", "flower"]
CUSTOM_ACCESSORIES = {
    "paperclip": "post-it",
    "otter": "starfish",
    "owl": "book",
    "cup": "spoon",
    "cloud": "rainbow",
    "plant": "wateringCan",
    "tiger": "yarnBall",
}
MOODS = ["idle", "working", "finished", "waiting", "failed"]
BLINK = "blink"
ACCESSORY_SIZE = (64, 64)
STYLE_FOLDERS = {"pixelArt": "PixelArt", "doodle": "Doodle"}
FOLDER_INFO = {"info": {"author": "xcode", "version": 1}}


def pixel_size(points):
    return (points[0] * SCALE, points[1] * SCALE)


def character_name(kind, style, mood="idle"):
    return f"{kind}-{style}-{mood}"


def accessory_name(accessory, style):
    return f"{accessory}-{style}"


def save_character(image, kind, style, mood="idle"):
    folder = CATALOG / "Characters" / capitalized(kind) / STYLE_FOLDERS[style]
    save_imageset(image, folder, character_name(kind, style, mood), pixel_size(CHARACTER_SIZES[kind]))


def save_accessory(image, accessory, style):
    folder = CATALOG / "Accessories" / capitalized(accessory) / STYLE_FOLDERS[style]
    save_imageset(image, folder, accessory_name(accessory, style), pixel_size(ACCESSORY_SIZE))


def custom_accessory_name(kind, style):
    return f"custom-{kind}-{style}"


def save_custom_accessory(image, kind, style):
    folder = CATALOG / "Accessories" / "Custom" / STYLE_FOLDERS[style]
    save_imageset(image, folder, custom_accessory_name(kind, style), pixel_size(ACCESSORY_SIZE))


def capitalized(name):
    return name[0].upper() + name[1:]


def save_imageset(image, folder, name, expected_size):
    if image.size != expected_size:
        raise ValueError(f"{name}: {image.size} instead of {expected_size}")
    write_folder_info(folder)
    imageset = folder / f"{name}.imageset"
    imageset.mkdir(parents=True, exist_ok=True)
    image.convert("RGBA").save(imageset / f"{name}.png", optimize=True)
    contents = {"images": [{"filename": f"{name}.png", "idiom": "universal"}], **FOLDER_INFO}
    (imageset / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def write_folder_info(folder):
    current = folder
    while True:
        current.mkdir(parents=True, exist_ok=True)
        (current / "Contents.json").write_text(json.dumps(FOLDER_INFO, indent=2) + "\n")
        if current == CATALOG:
            break
        current = current.parent


def contact_sheet(style, output, zoom=2):
    cells = [character_path(kind, style, mood) for kind in CHARACTER_SIZES for mood in MOODS + [BLINK]]
    cells += [accessory_path(name, style) for name in ACCESSORIES]
    cells += [custom_accessory_path(kind, style) for kind in CUSTOM_ACCESSORIES]
    images = [Image.open(path) for path in cells if path.exists()]
    cell = max(max(image.size) for image in images) * zoom // SCALE * 2
    columns = len(MOODS) + 1
    rows = (len(images) + columns - 1) // columns
    sheet = Image.new("RGBA", (columns * cell, rows * cell), (232, 236, 244, 255))
    for index, image in enumerate(images):
        scaled = image.resize((image.width * zoom // SCALE * 2, image.height * zoom // SCALE * 2), Image.NEAREST if style == "pixelArt" else Image.LANCZOS)
        x = (index % columns) * cell + (cell - scaled.width) // 2
        y = (index // columns) * cell + (cell - scaled.height) // 2
        sheet.alpha_composite(scaled, (x, y))
    sheet.save(output)


def character_path(kind, style, mood="idle"):
    name = character_name(kind, style, mood)
    return CATALOG / "Characters" / capitalized(kind) / STYLE_FOLDERS[style] / f"{name}.imageset" / f"{name}.png"


def accessory_path(accessory, style):
    name = accessory_name(accessory, style)
    return CATALOG / "Accessories" / capitalized(accessory) / STYLE_FOLDERS[style] / f"{name}.imageset" / f"{name}.png"


def custom_accessory_path(kind, style):
    name = custom_accessory_name(kind, style)
    return CATALOG / "Accessories" / "Custom" / STYLE_FOLDERS[style] / f"{name}.imageset" / f"{name}.png"
