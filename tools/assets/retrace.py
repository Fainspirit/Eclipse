"""The icon and effect of Retrace: a doorway with light in it and an arrow back into it."""
import numpy as np
from PIL import Image

O = (31, 26, 48)
S1, S2, S3 = (92, 88, 120), (140, 136, 168), (190, 188, 212)
L1, L2, L3 = (255, 214, 110), (255, 238, 176), (255, 252, 232)
B1, B2 = (64, 110, 220), (122, 178, 255)
ROWS = [
    "................................",
    "................................",
    "...........OOOOOOOOOO...........",
    ".........OOccccccccccOO.........",
    "........OcccbbbbbbbbcccO........",
    ".......OccbbOOOOOOOObbccO.......",
    "......OccbOOllllllllOObccO......",
    "......OcbOllmmmmmmmmllObcO......",
    ".....OccbOlmmmhhhhmmmlObccO.....",
    ".....OcbOllmmhhhhhhmmllObcO.....",
    ".....OcbOlmmhhhhhhhhmmlObcO.....",
    ".....ObaOlmmhhhhhhhhmmlOabO.....",
    ".....OOOOlmmhhhOOhhhmmlOOOO.....",
    ".....OcbOlmmhhOBBOhhmmlObcO.....",
    ".....OcbOlmmhOBbbBOhmmlObcO.....",
    ".....OcbOlmmOBbbbbBOmmlObcO.....",
    ".....ObaOlmOBbbbbbbBOmlOabO.....",
    ".....OOOOlOBBBbbbbBBBOlOOOO.....",
    ".....OcbOlOOOObbbbOOOOlObcO.....",
    ".....OcbOlmmmObbbbOmmmlObcO.....",
    ".....OcbOlmmmObbbbOmmmlObcO.....",
    ".....ObaOlmmmObbbbOmmmlOabO.....",
    ".....OOOOlmmmObbbbOmmmlOOOO.....",
    ".....OcbOlmmmObbbbOmmmlObcO.....",
    "....OccbOOOOOObbbbOOOOOObccO....",
    "....ObbaaaaaaObbbbOaaaaaabbO....",
    "....OOOOOOOOOObbbbOOOOOOOOOO....",
    ".............OBbbBO.............",
    ".............OOOOOO.............",
    "................................",
    "................................",
    "................................",
]


def icon() -> Image.Image:
    picture = np.zeros((32, 32, 4), np.uint8)
    for y, row in enumerate(ROWS):
        for x, letter in enumerate(row):
            if letter == ".":
                continue
            # b is stone in the frame and blue in the arrow
            is_arrow = letter == "B" or letter == "b" and 11 <= x <= 20 and y >= 13
            color = B1 if letter == "B" else B2 if is_arrow else {"O": O, "a": S1, "b": S2, "c": S3, "l": L1, "m": L2, "h": L3}[letter]
            picture[y, x] = (*color, 255)
    return Image.fromarray(picture)


def effect() -> Image.Image:
    """Recall's, in the light of the doorway"""
    picture = np.array(Image.open("assets/art/effects/recall/hit.png").convert("RGBA"))
    brightness = picture[..., :3].astype(float).mean(axis=2) / 255
    ramp = np.array([(120, 74, 60), L1, L2, L3], float)
    place = np.clip(brightness, 0, 1) * (len(ramp) - 1)
    low = np.minimum(place.astype(int), len(ramp) - 2)
    share = np.round((place - low) * 2)[..., None] / 2
    picture[..., :3] = ramp[low] * (1 - share) + ramp[low + 1] * share
    return Image.fromarray(picture)


if __name__ == "__main__":
    import os
    os.makedirs("assets/art/effects/retrace", exist_ok=True)
    icon().save("assets/art/spells/retrace.png")
    effect().save("assets/art/effects/retrace/hit.png")
