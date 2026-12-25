"""Painted pictures on models are kept pressed for the graphics card (about an eighth of the memory). Run after new models are imported; prints how many changed.
  python3 tools/press.py && godot --headless --import"""
import glob,os
n=0
for f in glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)),"../art/models/*.jpg.import")):
    s=open(f).read();t=s.replace("compress/mode=0","compress/mode=2").replace("mipmaps/generate=false","mipmaps/generate=true").replace("detect_3d/compress_to=1","detect_3d/compress_to=0")
    if "_relief" in f:t=t.replace("compress/normal_map=0","compress/normal_map=1")
    if os.path.basename(f).startswith("shot_"):t=t.replace("process/size_limit=0","process/size_limit=%d"%(256 if "_relief" in f else 512))   # what flies is a hand wide: finer than this is never seen
    if t!=s:open(f,"w").write(t);n+=1
print(n)
