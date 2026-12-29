# Cuts ChatGPT's two symbol sheets (art/ui/chatgpt/symbols1.png, symbols2.png) into
# the game's sheets art/ui/symbols1.png and symbols2.png: 4 x 6 cells of 128, white on nothing.
# The third (29 Dec 2026) came with six symbols in even cells of 512, 3 x 2. It becomes 4 x 2 cells, the last two are free.
# Needs Pillow, numpy and scipy. Run it from the root of the repo.
import numpy as np
from PIL import Image
from scipy import ndimage

CELL, INSIDE = 128, 112
YETI = 9  # its cell on the first sheet: the snow around the head is left out, it is only noise at 50 pixels


def rows_of(mask):
    """Where each row of symbols starts and ends. ChatGPT's rows are not evenly spaced."""
    rows, start = [], None
    for y, filled in enumerate(list(mask.any(axis=1)) + [False]):
        if filled and start is None:
            start = y
        if not filled and start is not None:
            if rows and start - rows[-1][1] < 14:
                rows[-1][1] = y
            else:
                rows.append([start, y])
            start = None
    assert len(rows) == 6, rows
    return rows


def cut(source, target, yeti=None):
    grey = np.asarray(Image.open(source).convert("L")).astype(float)
    alpha = np.clip((grey - 40) / 175 * 255, 0, 255).astype(np.uint8)
    rows = rows_of(alpha > 60)
    blobs, _ = ndimage.label(ndimage.binary_dilation(alpha > 60, iterations=2))
    cells = [[] for _ in range(24)]
    for i, (ys, xs) in enumerate(ndimage.find_objects(blobs), 1):
        y, x = (ys.start + ys.stop) / 2, (xs.start + xs.stop) / 2
        row = min(range(6), key=lambda r: max(rows[r][0] - y, y - rows[r][1], 0))
        cells[row * 4 + int(x // 256)].append(i)
    sheet = Image.new("L", (4 * CELL, 6 * CELL))
    for i, parts in enumerate(cells):
        if i == yeti:
            parts = [p for p in parts if (blobs == p).sum() > 900]
        one = Image.fromarray(np.where(np.isin(blobs, parts), alpha, 0).astype(np.uint8))
        one = one.crop(one.getbbox())
        scale = INSIDE / max(one.size)
        one = one.resize([round(s * scale) for s in one.size], Image.LANCZOS)
        sheet.paste(one, (i % 4 * CELL + (CELL - one.width) // 2, i // 4 * CELL + (CELL - one.height) // 2))
    out = Image.new("RGBA", sheet.size, (255, 255, 255, 0))
    out.putalpha(sheet)
    out.save(target)


cut("art/ui/chatgpt/symbols1.png", "art/ui/symbols1.png", YETI)
cut("art/ui/chatgpt/symbols2.png", "art/ui/symbols2.png")


def cut_even(source, target, across, down, size):
    """A sheet whose symbols stand in even cells and touch no border."""
    grey = np.asarray(Image.open(source).convert("L")).astype(float)
    alpha = np.clip((grey - 40) / 175 * 255, 0, 255).astype(np.uint8)
    alpha[alpha < 12] = 0
    sheet = Image.new("L", (4 * CELL, 2 * CELL))
    for i in range(across * down):
        x, y = i % across * size, i // across * size
        cell = alpha[y : y + size, x : x + size]
        blobs, count = ndimage.label(ndimage.binary_dilation(cell > 60, iterations=2))
        sizes = ndimage.sum_labels(cell > 60, blobs, range(1, count + 1))
        cell = np.where(np.isin(blobs, 1 + np.flatnonzero(sizes > 60)), cell, 0).astype(np.uint8)
        assert not (cell[0].any() or cell[-1].any() or cell[:, 0].any() or cell[:, -1].any()), i
        one = Image.fromarray(cell)
        one = one.crop(one.getbbox())
        scale = INSIDE / max(one.size)
        one = one.resize([round(s * scale) for s in one.size], Image.LANCZOS)
        sheet.paste(one, (i % 4 * CELL + (CELL - one.width) // 2, i // 4 * CELL + (CELL - one.height) // 2))
    out = Image.new("RGBA", sheet.size, (255, 255, 255, 0))
    out.putalpha(sheet)
    out.save(target)


cut_even("art/ui/chatgpt/symbols3.png", "art/ui/symbols3.png", 3, 2, 512)
