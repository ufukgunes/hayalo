"""Synthetic "phone photo of a child's drawing" generator for pipeline tests.

Renders the strokes of a lesson as a wobbly, mis-proportioned child drawing on
paper, then simulates a phone photo: desk background, perspective, uneven
light, shadows, blur, sensor noise and JPEG compression.

These are NOT a substitute for real photos. They exist so the paper-to-
animation pipeline (SPEC §5) can be built and regression-tested with known
ground truth (paper corners, drawing traits). Re-measure with real children's
drawings before trusting any threshold.

Usage:
    python tools/photo_gen/gen_photos.py            # writes test_assets/photos
Requires: numpy, opencv-python-headless.
"""

from __future__ import annotations

import json
import math
import sys
from dataclasses import dataclass, field
from pathlib import Path

import cv2
import numpy as np

REPO = Path(__file__).resolve().parents[2]
LESSON = REPO / "content/lessons/sea/fish_01/lesson.json"
OUT = REPO / "test_assets/photos"

PHOTO_W, PHOTO_H = 1200, 1600
PAPER_LONG, PAPER_SHORT = 1485, 1050  # A4 at ~127 dpi

# BGR ink colors.
BLACK = (25, 25, 25)
PENCIL = (95, 95, 95)
BLUE_PEN = (150, 60, 30)
RED = (50, 50, 215)
ORANGE = (40, 140, 245)
YELLOW = (60, 215, 250)
GREEN = (80, 170, 60)
SKY = (235, 180, 90)
PURPLE = (170, 70, 140)


@dataclass
class Variant:
    name: str
    seed: int
    # --- drawing ---
    ink: tuple = BLACK
    ink_width: int = 6          # px on paper
    pencil: bool = False        # light, grainy line
    wobble: float = 6           # hand tremor amplitude (canvas units)
    part_jitter: float = 12     # each stroke misplaced by up to this much
    scale: tuple = (1.0, 1.0)   # x/y proportion distortion
    rotate: float = 0           # drawing rotation on paper (deg)
    size: float = 0.8           # drawing size relative to paper width
    offset: tuple = (0.0, 0.0)  # drawing center offset (fraction of paper)
    gaps: float = 0.0           # fraction of each stroke left undrawn at the end
    keep_guide: bool = False    # helper line was not erased
    fill: dict = field(default_factory=dict)  # {"body": color, "tail": color}
    fill_sloppy: float = 0      # px the coloring spills outside the lines
    extras: tuple = ()          # bubbles, sun, waves, name, fish2, stripes
    # --- paper ---
    landscape: bool = True
    ruling: str = "none"        # none | lined | squared
    # --- photo ---
    desk: str = "wood"          # wood | dark | cloth | white | carpet
    paper_rot: float = 4        # paper rotation in the frame (deg)
    perspective: float = 0.04   # corner displacement as fraction of frame
    coverage: float = 0.82      # paper size relative to frame
    light: float = 1.0          # overall exposure
    gradient: float = 0.2       # light falloff across the frame
    shadow: float = 0.0         # 0 = none, 0.5 = strong cast shadow
    blur: float = 0.6           # gaussian sigma
    noise: float = 4            # sensor noise sigma
    tint: tuple = (1.0, 1.0, 1.0)  # BGR white balance
    jpeg: int = 88


VARIANTS = [
    Variant("01_marker_clean", 1),
    Variant("02_pencil_light", 2, ink=PENCIL, pencil=True, ink_width=4, wobble=7),
    Variant("03_crayon_fill", 3, fill={"body": ORANGE, "tail": RED}, fill_sloppy=6,
            desk="wood", paper_rot=-6),
    Variant("04_fill_bubbles_cloth", 4, fill={"body": YELLOW, "tail": ORANGE},
            fill_sloppy=8, extras=("bubbles", "stripes"), desk="cloth", paper_rot=8),
    Variant("05_dim_pencil_blurry", 5, ink=PENCIL, pencil=True, ink_width=4, light=0.5,
            noise=9, blur=1.6, tint=(0.9, 0.97, 1.05), desk="dark"),
    Variant("06_strong_shadow", 6, shadow=0.5, gradient=0.35, desk="wood"),
    Variant("07_steep_perspective", 7, perspective=0.13, coverage=0.78, paper_rot=-3),
    Variant("08_rotated_paper_fill", 8, paper_rot=27, coverage=0.7,
            fill={"body": SKY}, fill_sloppy=5, desk="dark"),
    Variant("09_tiny_in_corner", 9, size=0.33, offset=(-0.26, -0.2), ink_width=4, wobble=3,
            part_jitter=5),
    Variant("10_huge_to_edges", 10, size=1.18, wobble=8, ink_width=8),
    Variant("11_toddler_wobbly", 11, wobble=16, part_jitter=38, scale=(0.9, 1.25),
            ink=RED, ink_width=8, gaps=0.06),
    Variant("12_long_thin_fish", 12, scale=(1.25, 0.55), wobble=7, ink=BLUE_PEN),
    Variant("13_fish_rotated_35", 13, rotate=35, size=0.7, wobble=7),
    Variant("14_lined_notebook_pen", 14, ruling="lined", landscape=False, ink=BLUE_PEN,
            ink_width=4, size=0.9, desk="wood", paper_rot=-5),
    Variant("15_squared_pencil", 15, ruling="squared", landscape=False, ink=PENCIL,
            pencil=True, ink_width=4, size=0.9, desk="dark"),
    Variant("16_white_desk_low_contrast", 16, desk="white", gradient=0.3, paper_rot=6),
    Variant("17_name_and_sun", 17, extras=("name", "sun", "bubbles"), size=0.62,
            offset=(0.03, 0.08), fill={"body": GREEN}, fill_sloppy=5),
    Variant("18_open_outline_guide_left", 18, gaps=0.14, keep_guide=True, wobble=9,
            ink=PENCIL, pencil=True, ink_width=5),
    Variant("19_sloppy_fill_dim", 19, fill={"body": PURPLE, "tail": SKY}, fill_sloppy=28,
            light=0.62, noise=7, tint=(0.85, 0.95, 1.08), desk="carpet", shadow=0.25),
    Variant("20_two_fish_waves", 20, extras=("fish2", "waves"), size=0.6,
            offset=(-0.08, -0.05), fill={"body": ORANGE}, fill_sloppy=7, desk="cloth"),
]


# ----------------------------------------------------------------- drawing ---

def load_lesson():
    lesson = json.loads(LESSON.read_text(encoding="utf-8"))
    parts = []  # (step_id, stroke_index, kind, points ndarray)
    for step in lesson["steps"]:
        for i, s in enumerate(step.get("strokes", [])):
            parts.append((step["id"], i, s.get("kind", "line"),
                          np.array(s["points"], dtype=np.float64)))
    return lesson, parts


def smooth_path(pts: np.ndarray, per_segment: int = 6) -> np.ndarray:
    """Same midpoint-quadratic smoothing the lesson renderer uses, densified."""
    if len(pts) < 3:
        if len(pts) == 2:
            t = np.linspace(0, 1, 24)[:, None]
            return pts[0] * (1 - t) + pts[1] * t
        return pts.copy()
    out = [pts[0]]
    cur = pts[0]
    for i in range(1, len(pts) - 1):
        c, n = pts[i], pts[i + 1]
        end = (c + n) / 2
        for t in np.linspace(0, 1, per_segment + 1)[1:]:
            out.append((1 - t) ** 2 * cur + 2 * (1 - t) * t * c + t ** 2 * end)
        cur = end
    out.append(pts[-1])
    return np.array(out)


def hand_wobble(pts: np.ndarray, amp: float, rng) -> np.ndarray:
    """Low-frequency tremor along the stroke plus tiny per-point jitter."""
    if len(pts) < 2 or amp <= 0:
        return pts
    seg = np.linalg.norm(np.diff(pts, axis=0), axis=1)
    s = np.concatenate([[0], np.cumsum(seg)])
    out = pts.copy()
    for axis in range(2):
        w = np.zeros(len(pts))
        for wavelength in (260, 110, 45):
            w += (wavelength / 260) * amp * np.sin(
                2 * math.pi * s / wavelength + rng.uniform(0, 2 * math.pi))
        out[:, axis] += w * 0.6 + rng.normal(0, amp * 0.06, len(pts))
    return out


def child_strokes(v: Variant, parts, rng):
    """Lesson strokes as a child would draw them, in 0-1000 canvas units."""
    cx = cy = 500.0
    a = math.radians(v.rotate)
    rot = np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])
    out = []
    for step_id, idx, kind, pts in parts:
        if kind == "guide" and not v.keep_guide:
            continue
        p = smooth_path(pts)
        p = (p - [cx, cy]) * v.scale
        p = p @ rot.T + [cx, cy]
        p = p + rng.uniform(-v.part_jitter, v.part_jitter, 2)
        p = hand_wobble(p, v.wobble, rng)
        if v.gaps > 0 and len(p) > 8:
            p = p[: max(4, int(len(p) * (1 - rng.uniform(v.gaps * 0.5, v.gaps))))]
        out.append((step_id, idx, kind, p))
    return out


def to_paper(p: np.ndarray, v: Variant, paper_w: int, paper_h: int) -> np.ndarray:
    side = paper_w if paper_w < paper_h else paper_h
    k = side * v.size / 1000.0
    center = np.array([paper_w * (0.5 + v.offset[0]), paper_h * (0.5 + v.offset[1])])
    return (p - 500.0) * k + center


def darken(paper: np.ndarray, layer_alpha: np.ndarray, color) -> None:
    """Multiply-blend `color` into paper where layer_alpha (0..1) is set."""
    c = np.array(color, dtype=np.float32) / 255.0
    a = layer_alpha[..., None]
    paper *= (1 - a) + a * c


def draw_polyline(alpha: np.ndarray, p: np.ndarray, width: int, value: float = 1.0):
    if len(p) == 1:
        cv2.circle(alpha, tuple(np.round(p[0]).astype(int)), max(1, width // 2), value, -1,
                   cv2.LINE_AA)
        return
    cv2.polylines(alpha, [np.round(p * 8).astype(np.int32)], False, value, width,
                  cv2.LINE_AA, shift=3)


def crayon_fill(paper, poly, color, sloppy, rng):
    """Back-and-forth scribble roughly inside `poly` (paper px)."""
    h, w = paper.shape[:2]
    mask = np.zeros((h, w), np.uint8)
    cv2.fillPoly(mask, [np.round(poly).astype(np.int32)], 255)
    if sloppy > 0:
        # Spill over the outline in blobs, and miss the inside in others.
        blob = cv2.GaussianBlur(rng.normal(0, 1, (h // 8, w // 8)).astype(np.float32), (0, 0), 3)
        blob = cv2.resize(blob / (np.abs(blob).max() + 1e-6), (w, h))
        dist_in = cv2.distanceTransform(mask, cv2.DIST_L2, 3)
        dist_out = cv2.distanceTransform(255 - mask, cv2.DIST_L2, 3)
        signed = dist_in - dist_out
        mask = ((signed + blob * sloppy * 1.6 + sloppy * 0.25) > 0).astype(np.uint8) * 255
    hatch = np.zeros((h, w), np.float32)
    angle = rng.uniform(-0.9, 0.9)
    d = np.array([math.cos(angle), math.sin(angle)])
    n = np.array([-d[1], d[0]])
    span = float(max(h, w))
    step = rng.uniform(9, 13)
    for t in np.arange(-span, span, step):
        base = np.array([w / 2, h / 2]) + n * (t + rng.normal(0, 2))
        line = np.array([base - d * span, base + d * span])
        line = hand_wobble(np.linspace(line[0], line[1], 60), 3, rng)
        draw_polyline(hatch, line, int(rng.integers(9, 14)), float(rng.uniform(0.45, 0.8)))
    grain = cv2.GaussianBlur(rng.uniform(0.55, 1.0, (h, w)).astype(np.float32), (0, 0), 1.2)
    darken(paper, hatch * grain * (mask / 255.0), color)


def draw_extras(alpha_layers, v: Variant, paper_w, paper_h, rng, fish_strokes):
    """Decorations children add: returns list of (alpha, color)."""
    def layer():
        return np.zeros((paper_h, paper_w), np.float32)

    def circle_pts(c, r, n=28):
        t = np.linspace(0, 2 * math.pi, n)
        return np.stack([c[0] + r * np.cos(t), c[1] + r * np.sin(t)], axis=1)

    for extra in v.extras:
        a = layer()
        color = v.ink
        if extra == "bubbles":
            color = SKY
            for _ in range(int(rng.integers(3, 6))):
                c = to_paper(np.array([[rng.uniform(80, 260), rng.uniform(140, 420)]]), v,
                             paper_w, paper_h)[0]
                draw_polyline(a, hand_wobble(circle_pts(c, rng.uniform(12, 30)), 2, rng), 4)
        elif extra == "stripes":
            for x in (430, 520, 610):
                p = np.array([[x, 380], [x + 15, 500], [x, 620]], dtype=np.float64)
                p = to_paper(hand_wobble(smooth_path(p), 5, rng), v, paper_w, paper_h)
                draw_polyline(a, p, v.ink_width)
        elif extra == "sun":
            color = YELLOW
            c = np.array([paper_w * 0.87, paper_h * 0.15])
            draw_polyline(a, hand_wobble(circle_pts(c, 55), 4, rng), 7)
            for t in np.linspace(0, 2 * math.pi, 9)[:-1]:
                d = np.array([math.cos(t), math.sin(t)])
                draw_polyline(a, np.array([c + d * 70, c + d * 105]), 6)
        elif extra == "name":
            # A scribbled name: tall zig-zag "letters" near the bottom edge.
            x = paper_w * 0.08
            y = paper_h * 0.9
            for _ in range(5):
                wdt, hgt = rng.uniform(26, 44), rng.uniform(40, 70)
                p = np.array([[x, y], [x + wdt * 0.2, y - hgt], [x + wdt * 0.5, y - hgt * 0.3],
                              [x + wdt * 0.8, y - hgt], [x + wdt, y]])
                draw_polyline(a, hand_wobble(smooth_path(p), 3, rng), 5)
                x += wdt + rng.uniform(10, 18)
        elif extra == "waves":
            color = SKY
            for row in (0.82, 0.9):
                xs = np.linspace(paper_w * 0.05, paper_w * 0.95, 80)
                ys = paper_h * row + 16 * np.sin(xs / 38.0)
                draw_polyline(a, hand_wobble(np.stack([xs, ys], 1), 3, rng), 6)
        elif extra == "fish2":
            # A second, smaller fish: the same strokes, shrunk and moved.
            for _, _, kind, p in fish_strokes:
                if kind == "guide":
                    continue
                q = (p - 500) * 0.38 + [860, 760]
                draw_polyline(a, to_paper(q, v, paper_w, paper_h), max(3, v.ink_width - 2))
        alpha_layers.append((a, color))


def render_paper(v: Variant, parts, rng):
    paper_w, paper_h = (PAPER_LONG, PAPER_SHORT) if v.landscape else (PAPER_SHORT, PAPER_LONG)
    paper = np.full((paper_h, paper_w, 3), (0.965, 0.972, 0.975), np.float32)
    # Paper fibre + slight unevenness.
    paper *= 1 + cv2.GaussianBlur(
        rng.normal(0, 0.012, (paper_h, paper_w, 1)).astype(np.float32), (0, 0), 1.0)[..., None]

    if v.ruling in ("lined", "squared"):
        rule = np.zeros((paper_h, paper_w), np.float32)
        gap = 46 if v.ruling == "lined" else 34
        for y in range(gap * 2, paper_h - gap, gap):
            cv2.line(rule, (0, y), (paper_w, y), 0.55, 2, cv2.LINE_AA)
        if v.ruling == "squared":
            for x in range(gap, paper_w, gap):
                cv2.line(rule, (x, 0), (x, paper_h), 0.55, 2, cv2.LINE_AA)
        darken(paper, rule, (215, 175, 150))
        if v.ruling == "lined":
            margin = np.zeros((paper_h, paper_w), np.float32)
            cv2.line(margin, (120, 0), (120, paper_h), 0.6, 2, cv2.LINE_AA)
            darken(paper, margin, (140, 130, 225))

    strokes = child_strokes(v, parts, rng)
    on_paper = [(sid, i, k, to_paper(p, v, paper_w, paper_h)) for sid, i, k, p in strokes]

    # Coloring goes under the outline, like a child filling in after drawing.
    body = next(p for sid, i, k, p in on_paper if sid == "s2")
    tail = next(p for sid, i, k, p in on_paper if sid == "s3")
    if "body" in v.fill:
        crayon_fill(paper, body, v.fill["body"], v.fill_sloppy, rng)
    if "tail" in v.fill:
        crayon_fill(paper, tail, v.fill["tail"], v.fill_sloppy, rng)

    layers = []
    draw_extras(layers, v, paper_w, paper_h, rng, strokes)
    for a, color in layers:
        darken(paper, a, color)

    ink = np.zeros((paper_h, paper_w), np.float32)
    for sid, i, kind, p in on_paper:
        width = v.ink_width if kind == "line" else max(2, v.ink_width - 2)
        value = 1.0 if kind == "line" else 0.45
        if sid == "s4" and i == 1:  # pupil is a filled dot
            cv2.fillPoly(ink, [np.round(p).astype(np.int32)], value, cv2.LINE_AA)
        draw_polyline(ink, p, width, value)
    if v.pencil:
        grain = cv2.GaussianBlur(rng.uniform(0.35, 1.0, ink.shape).astype(np.float32), (0, 0), 0.8)
        ink *= grain * 0.85
    darken(paper, np.clip(ink, 0, 1), v.ink)

    # Ground truth: bbox of the main drawing's line strokes on the paper.
    line_pts = np.concatenate([p for _, _, k, p in on_paper if k == "line"])
    bbox = [float(line_pts[:, 0].min()), float(line_pts[:, 1].min()),
            float(line_pts[:, 0].max()), float(line_pts[:, 1].max())]
    return np.clip(paper, 0, 1), bbox


# ------------------------------------------------------------------- photo ---

def desk_texture(kind: str, rng) -> np.ndarray:
    h, w = PHOTO_H, PHOTO_W
    if kind == "wood":
        base = np.array([0.33, 0.47, 0.62], np.float32)  # BGR
        grain = cv2.GaussianBlur(rng.normal(0, 1, (h, 1, 1)).astype(np.float32), (0, 0), 3)
        streak = cv2.GaussianBlur(rng.normal(0, 1, (h, w, 1)).astype(np.float32), (0, 0), 1.5)
        streak = cv2.blur(streak, (301, 3))[..., None] if streak.ndim == 2 else cv2.blur(streak, (301, 3))
        img = base * (1 + 0.10 * grain.reshape(h, 1, 1) + 0.9 * streak.reshape(h, w, 1))
    elif kind == "dark":
        img = np.full((h, w, 3), (0.17, 0.16, 0.16), np.float32)
        img *= 1 + cv2.GaussianBlur(rng.normal(0, 0.05, (h, w, 1)).astype(np.float32),
                                    (0, 0), 2).reshape(h, w, 1)
    elif kind == "cloth":
        img = np.full((h, w, 3), (0.72, 0.52, 0.34), np.float32)
        yy, xx = np.mgrid[0:h, 0:w]
        check = (((xx // 90) + (yy // 90)) % 2).astype(np.float32)
        img = img * (0.72 + 0.28 * check[..., None]) + check[..., None] * 0.12
    elif kind == "white":
        img = np.full((h, w, 3), (0.86, 0.87, 0.88), np.float32)
        img *= 1 + cv2.GaussianBlur(rng.normal(0, 0.02, (h, w, 1)).astype(np.float32),
                                    (0, 0), 4).reshape(h, w, 1)
    else:  # carpet
        img = np.full((h, w, 3), (0.40, 0.36, 0.45), np.float32)
        img *= 1 + rng.normal(0, 0.10, (h, w, 1)).astype(np.float32)
        img = cv2.GaussianBlur(img, (0, 0), 0.8)
    return np.clip(img, 0, 1)


def paper_quad(v: Variant, paper_w, paper_h, rng) -> np.ndarray:
    """Paper corners in the photo: TL, TR, BR, BL."""
    k = min(PHOTO_W * v.coverage / paper_w, PHOTO_H * v.coverage / paper_h)
    hw, hh = paper_w * k / 2, paper_h * k / 2
    quad = np.array([[-hw, -hh], [hw, -hh], [hw, hh], [-hw, hh]], np.float64)
    a = math.radians(v.paper_rot)
    rot = np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])
    quad = quad @ rot.T + [PHOTO_W / 2, PHOTO_H / 2]
    # Camera tilt: the far edge looks shorter.
    tilt = v.perspective * PHOTO_W
    quad[0] += [tilt, tilt * 0.6]
    quad[1] += [-tilt, tilt * 0.6]
    quad += rng.uniform(-tilt * 0.35, tilt * 0.35, quad.shape)
    return quad


def shoot(v: Variant, paper: np.ndarray, rng):
    paper_h, paper_w = paper.shape[:2]
    quad = paper_quad(v, paper_w, paper_h, rng)
    src = np.array([[0, 0], [paper_w, 0], [paper_w, paper_h], [0, paper_h]], np.float32)
    H = cv2.getPerspectiveTransform(src, quad.astype(np.float32))
    size = (PHOTO_W, PHOTO_H)
    warped = cv2.warpPerspective(paper, H, size, flags=cv2.INTER_AREA)
    cover = cv2.warpPerspective(np.ones((paper_h, paper_w), np.float32), H, size)
    cover = cv2.GaussianBlur(cover, (0, 0), 0.7)[..., None]

    desk = desk_texture(v.desk, rng)
    # Soft contact shadow of the sheet on the desk.
    drop = cv2.GaussianBlur(np.roll(cover[..., 0], (6, 5), (0, 1)), (0, 0), 7)[..., None]
    desk = desk * (1 - 0.35 * drop)
    photo = desk * (1 - cover) + warped * cover

    yy, xx = np.mgrid[0:PHOTO_H, 0:PHOTO_W].astype(np.float32)
    ang = rng.uniform(0, 2 * math.pi)
    ramp = ((xx / PHOTO_W - 0.5) * math.cos(ang) + (yy / PHOTO_H - 0.5) * math.sin(ang))
    light = v.light * (1 - v.gradient * (ramp + 0.5))
    vign = 1 - 0.18 * (((xx / PHOTO_W - 0.5) ** 2 + (yy / PHOTO_H - 0.5) ** 2) * 2)
    photo *= (light * vign)[..., None]

    if v.shadow > 0:
        # A phone/arm shadow: a blurred wedge entering from a random corner.
        sh = np.zeros((PHOTO_H, PHOTO_W), np.float32)
        corner = int(rng.integers(0, 4))
        cxs = [0, PHOTO_W, PHOTO_W, 0]
        cys = [0, 0, PHOTO_H, PHOTO_H]
        c = np.array([cxs[corner], cys[corner]], np.float64)
        center = np.array([PHOTO_W / 2, PHOTO_H / 2]) + rng.uniform(-120, 120, 2)
        d = center - c
        nrm = np.array([-d[1], d[0]]) / np.linalg.norm(d)
        poly = np.array([c - nrm * 520, c + nrm * 520, center + nrm * 260, center - nrm * 260])
        cv2.fillPoly(sh, [poly.astype(np.int32)], 1.0)
        sh = cv2.GaussianBlur(sh, (0, 0), 38)
        photo *= (1 - v.shadow * sh)[..., None]

    photo *= np.array(v.tint, np.float32)
    if v.blur > 0:
        photo = cv2.GaussianBlur(photo, (0, 0), v.blur)
    photo += rng.normal(0, v.noise / 255.0, photo.shape).astype(np.float32)
    return (np.clip(photo, 0, 1) * 255).astype(np.uint8), quad, H


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    lesson, parts = load_lesson()
    manifest = {
        "note": "Synthetic photos from tools/photo_gen/gen_photos.py. Not real children's drawings.",
        "lesson": lesson["id"],
        "photos": [],
    }
    for v in VARIANTS:
        rng = np.random.default_rng(1000 + v.seed)
        paper, bbox = render_paper(v, parts, rng)
        photo, quad, H = shoot(v, paper, rng)
        name = f"fish_{v.name}.jpg"
        cv2.imwrite(str(OUT / name), photo, [cv2.IMWRITE_JPEG_QUALITY, v.jpeg])
        corners = np.array([[bbox[0], bbox[1]], [bbox[2], bbox[1]], [bbox[2], bbox[3]],
                            [bbox[0], bbox[3]]], np.float32).reshape(-1, 1, 2)
        drawing_quad = cv2.perspectiveTransform(corners, H).reshape(-1, 2)
        manifest["photos"].append({
            "file": name,
            "paperCorners": [[round(float(x), 1), round(float(y), 1)] for x, y in quad],
            "drawingQuad": [[round(float(x), 1), round(float(y), 1)] for x, y in drawing_quad],
            "colored": bool(v.fill),
            "extras": list(v.extras),
            # Drawings a similarity transform cannot map onto the template well.
            "offTemplate": v.name.split("_", 1)[0] in {"11", "12", "13"},
            "traits": {
                "pencil": v.pencil, "ruling": v.ruling, "desk": v.desk, "light": v.light,
                "shadow": v.shadow, "perspective": v.perspective, "paperRot": v.paper_rot,
                "size": v.size, "rotate": v.rotate, "gaps": v.gaps, "keepGuide": v.keep_guide,
            },
        })
        print(name)
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
