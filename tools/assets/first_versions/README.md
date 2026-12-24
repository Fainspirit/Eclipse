# First versions of the art

The scripts that first drew what no other script in `tools/assets/` draws: the tile sheets, trees, the player, slimes, bats, objects and mechanisms. Kept as a source for new art in the same style, such as another land.

**Never run them over `assets/`.** The pictures there were changed since then, partly by hand, and count. The scripts were written for a temporary folder (`<scratch>`), read files that are gone, and don't follow the conventions. Copy what is needed into a new script in `tools/assets/`.

- `lands/`: `kit.py` and `sheet.py` hold the layout and the shading of a sheet; `volcano.py`, `winter.py`, `desert.py` the first lands made with them; `trees.py`, `trees3.py` trees; `newlands.py` swamp and mountain made from other sheets; `newtiles.py` paths, paving, castle walls and houses (rows 29 to 48); `indoor.py` the sheets for inside; `litter.py` the ground under trees.
- `player/`: `girl32.py` and `parts32.py` draw her in parts, `player32.py` her animations, `walk2.py` the walk, `push_art.py` pushing, `sea_art.py` and `sea2.py` the sea form.
- `creatures/`, `objects/`, `mechanisms/`: `lib.py` is what the others there draw with.
