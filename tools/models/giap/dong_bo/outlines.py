"""Compare the frontal outline of each isolated inventory model to approved QS13."""
from pathlib import Path
import json

import cv2
import numpy as np

import render
from kit import OUT, items

ART = Path("docs/design/model/quan-su-2d-qs13")
SIZE = 384


def silhouette(mask):
    # Measure the outside contour. Holes inside the empty helmet are not exposed skin.
    curves, _ = cv2.findContours(mask.astype('uint8'), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    full = cv2.drawContours(np.zeros_like(mask, dtype='uint8'), curves, -1, 255, cv2.FILLED)
    x,y,w,h = cv2.boundingRect(full)
    width = round(SIZE*w/h)
    return cv2.resize(full[y:y+h,x:x+w], (width, SIZE), interpolation=cv2.INTER_AREA) > 127


def compare(left, right):
    a, b = silhouette(left), silhouette(right)
    width = max(a.shape[1], b.shape[1])

    def center(mask):
        d = width-mask.shape[1]
        return np.pad(mask, ((0,0),(d//2, d-d//2)))

    a,b = center(a),center(b)
    return np.count_nonzero(a & b) / np.count_nonzero(a | b)


def boxes():
    # These are the cell boundaries from the approved 1024 x 1536 sheet.
    page=(ART/'index.html').read_text(encoding='utf8')
    return json.JSONDecoder().raw_decode(page.split("file:'giap-hai-lop.png'",1)[1].split("box:",1)[1])[0]


def measure():
    source=cv2.imdecode(np.frombuffer((ART/'giap-hai-lop.png').read_bytes(),np.uint8),cv2.IMREAD_COLOR)
    assert source.shape==(1536,1024,3)
    result={}
    for (x,y,w,h),(key,_,icon,parts) in zip(boxes(), items(), strict=True):
        target = np.min(source[y:y+h, x:x+w],axis=2)<184
        mask=render.draw(parts,(0,0,1),512, inventory=icon)[3]
        score=compare(target, mask)
        result[key]=round(score,5)
        print(key, '%.4f'%score, flush=True)
    assert len(result)==24
    (OUT/'outlines.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
    if min(result.values()) < .93:
        raise SystemExit('Review outlines below 0.93')


if __name__=='__main__':
    measure()
