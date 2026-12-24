"""Writes godot/surface_means.gd: the average colour of every surface. python3 means.py FOLDER"""
import sys, glob, os
import numpy as np
from PIL import Image
out = ["class_name SurfaceMeans", "## Written by tools/means.py: the average colour of each surface.", "const ALL := {"]
for f in sorted(glob.glob(sys.argv[1] + "/*_orm.png")):
    n = os.path.basename(f)[:-8]; m = np.asarray(Image.open(f"{sys.argv[1]}/{n}.png").convert("RGB"), float).mean((0, 1)) / 255
    out.append(f'\t"{n}": Color({m[0]:.3f}, {m[1]:.3f}, {m[2]:.3f}),')
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../godot/surface_means.gd"), "w").write("\n".join(out + ["}", ""]))
