"""Sand high-cut shell and brow-mounted, wraparound amber goggles."""
import numpy as np
from desert import (OUT, Part, glb, json, angles, sin, cos, S, P, D, B, K, A,
                    G, L, O, T, build_vest, plate, coin, rect)


def crown(profile):
    """Two intermediate latitudes soften the outline, retaining every original rim point."""
    data = np.asarray(profile, dtype=float)
    for i, row in enumerate(data):
        yield row
        if i in (1, 2):
            yield (9 * (row + data[i+1]) - data[i-1] - data[i+2]) / 16


def helmet(heavy, field=False):
    p = Part('Than','Head','HatAttachment',(0,4.5,0))
    def shell(rx,rz,base,factor):
        return [(rx*sin(a),base+.139+min(1,rx*1.64)*.098*cos(a)+factor*(.126*cos(a)+.072*cos(2*a)),rz*cos(a)) for a in angles(32 if field else 26)]
    # A folded, closed rim, then an inner wall to provide a real cavity.
    profile = [(.149,.149,5.39,0),(.396,.415,5.335,0),
        (.622,.635,5.172,.15),(.753,.787,4.945,.29),(.795,.834,4.676,.73),
        (.813,.851,4.584,1),(.853,.902,4.554,1),(.853,.902,4.482,1),
        (.786,.844,4.464,1),(.732,.761,4.458,1),(.714,.727,4.798,.44),
        (.593,.611,5.081,0),(.361,.378,5.207,0)]
    p.loft([shell(*q) for q in (crown(profile) if field else profile)],
        [P,P,'EBC094','EBC094','E3AE79','E3AE79','E7B57D',S,P,S,D,B,K,K,K,K] if field else
        [P,P,'EBC094','E3AE79','E7B57D',S,P,S,D,B,K,K,K,K],1 if field else .94,.018)
    # Soft nape insert between the ear cups. Follows the helmet, not the collar.
    p.loft([[(x,4.298+v,-.736+.52*x*x+d) for d,v in rect(.122,h,.028)]
            for x,h in [(-.613,.292),(-.51,.379),(-.24,.391),(0,.391),
                        (.24,.391),(.51,.379),(.613,.292)]],A,.35,.014)
    # Goggle webbing fits all the way round the dome, with keepers at the rear.
    p.loft([shell(*q) for q in [(.759,.795,4.714,.34),(.825,.849,4.714,.34),
              (.795,.835,4.871,.31),(.738,.765,4.871,.31)]],K,.19,.011,True)
    for s in (-1,1):
        plate(p,rect(.198,.274,.044),(s*.466,4.825,.731),.122,.027,A,G,T,.011,-1)
        plate(p,rect(.096,.159,.012),(s*.466,4.819,.759),.04,0,K,T,T,0,-1)
        # Each ear cup is a beveled ellipsoid with a separate hard rail.
        def disc(x,ry,rz):
            return [(s*x,4.343+ry*cos(a),-.039+rz*sin(a)) for a in angles(12)]
        p.loft([disc(.525,.251,.223),disc(.632,.347,.298),disc(.789,.354,.297),
                disc(.879,.294,.257),disc(.91,.216,.186)], [T,T,K,'62583F','827655','756A50'],.66,.019)
        # Oblique side rail, chamfered rail sockets and webbing below cheeks.
        rail=[(.447,.154),(.292,.206),(-.313,.174),(-.427,.109),(-.514,-.279),
              (-.424,-.343),(-.308,-.319),(-.228,-.087),(.257,-.079),(.449,-.02)]
        def side_panel(poly,x,y,depth,color,edge,outline):
            p.loft([[(s*(x-d-.266*z*z),y+v,z) for z,v in poly] for d in (depth,0)],
                   [B,edge,color],.18,outline)
        side_panel(rail,.896,4.666,.142,S,D,.016)
        side_panel([(.139,.123),(-.297,.108),(-.345,-.013),(.134,-.003)],.908,4.666,.033,B,K,0)
        for zz in (.066,-.066,-.197):
            side_panel([(zz+u,v) for u,v in rect(.058,.094,.009)],.923,4.724,.035,T,D,0)
        p.loft([[(s*x,4.716+.05*sin(a),.271+.05*cos(a)) for a in angles(8)]
                for x in (.847,.92)],[K,G,L],.17,0)
        # Chin strap follows the cheek line up to the earcups.
        p.loft([[(s*(x+u),y+v,z) for u,v in rect(.114,.135,.024)] for x,y,z in
                [(.684,4.369,.176),(.557,4.111,.388),(.391,3.993,.546),(.252,3.973,.61)]],K,.21,.013)
        if heavy:
            poly=[(-.224,.089),(.188,.248),(.237,.211),(.237,-.041),(-.111,-.164),(-.211,-.148)]
            def cheek(d,scale):
                return [(s*(.505+u*scale+.6*d),4.211+v*scale,.535-.814*u*scale+d) for u,v in poly]
            p.loft([cheek(-.083,1),cheek(.031,1),cheek(.074,.841)],[B,D,P,S],.19,.017)
            coin(p,s*.544,4.215,.653,.057,face=L,edge=A,n=8)
    plate(p,rect(.645,.134,.041),(0,3.961,.654),.128,.021,K,A,T,.012,bend=.42)
    # Curved amber lens, rubber seal and an angular notch above the nose.
    g=[(-.704,-.092),(-.672,.078),(-.572,.201),(-.326,.251),(0,.265),(.326,.251),
       (.572,.201),(.672,.078),(.704,-.092),(.619,-.179),(.249,-.152),(.082,-.033),
       (-.082,-.033),(-.249,-.152),(-.619,-.179)]
    def shape(scale):
        return [(x*scale,y*scale) for x,y in g]
    plate(p,shape(1.055),(0,5.17,.932),.152,.047,A,G,T,.021,bend=.802,slant=-.207,smooth=.43)
    plate(p,shape(.942),(0,5.177,.961),.068,.021,T,K,K,0,bend=.802,slant=-.207,smooth=.34)
    poly = [(x*.872,y*.785+.019) for x,y in g]
    plate(p,poly,(0,5.177,.981),.039,.022,O,'FFBF39',B,0,bend=.802,slant=-.207,smooth=.83)
    for u,w in ((-.354,.065),(-.275,.021),(.41,.039)):
        poly=[(u-w,.16),(u,.176),(u-.059,-.05),(u-.059-w,-.055)]
        plate(p,poly,(0,5.177,.991),.032,0,'FFD779','FFC14A','FFAF2E',0,bend=.802,slant=-.207)
    return [p]


if __name__ == '__main__':
    lib = {}
    for i in (3,4):
        lib['GT'+str(i)] = glb('GT'+str(i),build_vest(i==4),1024)
        lib['MU'+str(i)] = glb('MU'+str(i),helmet(i==4),512)
    (OUT/'pieces.json').write_text(json.dumps(lib,indent=2),encoding='utf8')
