import os
from collections import deque
import numpy as np
from PIL import Image
from scipy.ndimage import label

def remove_outer_white_bg(pil_img: Image.Image, thresh: int = 238, min_component_px: int = 45) -> Image.Image:
    rgba = pil_img.convert("RGBA")
    arr = np.array(rgba)
    h, w, _ = arr.shape
    is_white = (arr[:, :, 0] >= thresh) & (arr[:, :, 1] >= thresh) & (arr[:, :, 2] >= thresh)
    visited = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        if is_white[0, x]: visited[0, x] = True; q.append((0, x))
        if is_white[h - 1, x]: visited[h - 1, x] = True; q.append((h - 1, x))
    for y in range(h):
        if is_white[y, 0]: visited[y, 0] = True; q.append((y, 0))
        if is_white[y, w - 1]: visited[y, w - 1] = True; q.append((y, w - 1))
    while q:
        cy, cx = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and is_white[ny, nx]:
                visited[ny, nx] = True
                q.append((ny, nx))
    arr[visited, 3] = 0
    opaque = arr[:, :, 3] > 0
    labeled, num_features = label(opaque)
    for comp_id in range(1, num_features + 1):
        comp_mask = (labeled == comp_id)
        if comp_mask.sum() < min_component_px:
            arr[comp_mask, 3] = 0
    return Image.fromarray(arr)
