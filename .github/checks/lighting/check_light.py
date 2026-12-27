"""Summarise the brightest areas of each view, including local highlights."""
import csv,os,sys
from pathlib import Path
import numpy as np
from PIL import Image
where=Path(os.environ['LIGHTING_OUT'])
category=os.environ['LIGHTING_KIND']
expected={'sky28':126,'city':72,'land':72,'dungeon':41,'depth':76,**{'rooms'+str(k):63 for k in range(4)}}[category]
files=sorted(where.glob('*_0.png'))
assert len(files)==expected,(len(files),expected)
if category=='sky28':
    views=[f"biome{i:02d}" for i in range(12)]+['pier','bank']
    labels={f'{view}_{hour}_s{shadow}' for view in views for hour in ('day','night','weather') for shadow in range(3)}
    assert labels=={f.stem[:-2] for f in files}
def values(path):
    with Image.open(path) as pic:
        pix=np.asarray(pic.convert('RGB'),dtype=np.float32)
    y=pix[:,:,0]*.2126+pix[:,:,1]*.7152+pix[:,:,2]*.0722
    h,w=y.shape
    if path.name.startswith("bank_"):
        # Watch the near lamp and the water to its right separately.
        for label,crop in (("torch",y[:h*2//3,:w//2]), ("side",y[:,w//2:])):
            hot=(crop>235).mean()
            print("BANK24",path.name,label,round(100*hot,4))
            assert hot<.025, "bright patch on near bank"
    tiles=y[:h//8*8,:w//12*12].reshape(8,h//8,12,w//12)
    # Pixel saturation, area of light above 90%, darkest decile, brightest cell.
    return np.array([y.mean(),(pix.min(2)>245).mean()*100,(y>230).mean()*100,np.percentile(y,10),tiles.mean((1,3)).max(),y.std()])
stats=[]
for f in files:
    name=f.stem[:-2]
    series=[values(where/(name+'_'+str(q)+'.png')) for q in (0,1,2,3)]
    stats.append(series)
    print('ZONE22',name,' '.join(','.join(f'{v:.3f}' for v in s) for s in series))
d=np.stack(stats)
if category=='sky28':
    indexed={path.stem[:-2]:row for path,row in zip(files,d)}
    for view in views:
        for shadow in range(3):
            day=indexed[f'{view}_day_s{shadow}']
            night=indexed[f'{view}_night_s{shadow}']
            assert (night[:,0]<day[:,0]).all(),f'{view} s{shadow}: check night brightness'
for j,metric in enumerate(['mean','white','bright','shadow','local','std']):
    for q in (1,2,3):
        a=d[:,q,j]; diff=a-d[:,0,j]
        print('EXPOSURE',category,metric,q,'max',round(a.max(),3),files[a.argmax()].stem,'increase',round(diff.max(),3),files[diff.argmax()].stem,'mean',round(a.mean(),3))
for q in (1,2,3):
    suspect=(d[:,q,0]-d[:,0,0]>7)|(d[:,q,1]>.6)|(d[:,q,2]-d[:,0,2]>1.5)|(d[:,q,4]>237)|(d[:,q,5]<7)
    for i in np.flatnonzero(suspect):print('REVIEW22',files[i].stem,q,d[i,q])
    assert d[:,q,5].min()>2, 'empty frame'
    # Compare to absolute limits as well. A bright baseline must not mask a regression.
    assert not (d[:,q,1]>.6).any(), 'extended near-white patches'
    assert not (d[:,q,4]>237).any(), 'local overexposure'
    assert not (d[:,q,2]>5).any(), 'overly bright frame'
assert d[:,0,5].min()>2, 'empty retro frame'
assert not (d[:,0,1]>2).any(), 'extended near-white patches in retro mode'
print('EXPOSURE_OK',len(files)*4,'frames')
