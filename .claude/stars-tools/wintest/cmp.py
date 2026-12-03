# per frame: how many pixels of the star pile differ from the settled (last) frame
import sys,glob,collections
from PIL import Image, ImageChops
fs=sorted(glob.glob(sys.argv[1]+'/f*.png')); ref=Image.open(fs[-1]).convert('RGB')
def diff(f): return sum(ImageChops.difference(Image.open(f).convert('RGB'),ref).convert('L').point(lambda v:255 if v>60 else 0).histogram()[255:])
d=[diff(f) for f in fs]; dark=[sum(Image.open(f).convert('L').histogram()[60:]) for f in fs]
first=next(i for i,v in enumerate(dark) if v>3000)
# the grid lines change colour on purpose: a pile in the wrong palette differs by far more than that
bad=[i for i in range(first,len(d)) if d[i]>6000]
print('frames',len(fs),'first shown',first,'bad',len(bad),bad[:8],bad[-5:])
print('diff sample',[d[i] for i in range(first,first+30)], 'late', d[-200:-190])
