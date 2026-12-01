#!/usr/bin/env python3
"""Prepares the photos of the app: crop (never a child's face, never a brand
that is not ours), warm grade towards the brand colours, WebP.

    python3 tools/prepare-photos.py <folder with the original photos>

The originals are NOT kept in the repository, only the results in
packages/lia_core/assets/photos. Each entry gives the crop box that was used.
Replace the files (same names) when the real photos arrive, then run it again.
"""
import os
import sys

from PIL import Image, ImageChops, ImageEnhance

BLACK = (31, 27, 22)      # brun nuit: blacks are lifted to it
WHITE = (255, 250, 240)   # crème: whites are softened to it
WARM = (255, 241, 214)

# name: (original file, crop box (left, top, right, bottom) or None)
PHOTOS = {
    "ecole": ("ecole.jpg", None),
    "sandales": ("sandales.jpg", (0, 500, 1024, 1365)),
    "vetements": ("vetements.jpg", None),
    "tissus": ("tissus.jpg", (0, 430, 1290, 860)),            # below the face
    "collecte": ("collecte.jpg", (0, 290, 1080, 810)),         # below the faces
    "ganvie": ("ganvie.jpg", None),
    "poteries": ("poteries.jpg", None),
    "tableau": ("tableau.jpg", (470, 0, 1170, 780)),           # without the child
}
MAX_WIDTH = 960


def grade(im: Image.Image) -> Image.Image:
    im = ImageEnhance.Color(im).enhance(0.90)
    im = ImageEnhance.Contrast(im).enhance(1.04)
    im = Image.blend(im, ImageChops.multiply(im, Image.new("RGB", im.size, WARM)), 0.30)
    lut = []
    for c in range(3):
        lut += [int(BLACK[c] + (WHITE[c] - BLACK[c]) * i / 255) for i in range(256)]
    return im.point(lut)


def main(folder: str) -> None:
    out = os.path.join(os.path.dirname(__file__), "..", "packages", "lia_core", "assets", "photos")
    os.makedirs(out, exist_ok=True)
    for name, (file, crop) in PHOTOS.items():
        im = Image.open(os.path.join(folder, file)).convert("RGB")
        if crop:
            im = im.crop(crop)
        im = grade(im)
        if im.width > MAX_WIDTH:
            im = im.resize((MAX_WIDTH, round(im.height * MAX_WIDTH / im.width)), Image.LANCZOS)
        path = os.path.join(out, f"{name}.webp")
        im.save(path, "WEBP", quality=80, method=6)
        print(f"{name}: {im.size} {os.path.getsize(path) // 1024} KB")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
