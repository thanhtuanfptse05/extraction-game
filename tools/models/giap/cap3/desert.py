"""Rebuild the light and heavy variants based on D-200. Run from repo root."""
import json
from math import sin, cos, tau
from surface import np, Part, OUT, glb

# Painted sand, cut edge, shaded return, black rubber, graphite, steel and lenses.
S, P, D, B = 'D7A16B', 'F1C492', 'A8754C', '77513B'
K, A, G, L, T = '24222A','39363D','716D74','C1BCC0','15141B'
O, Y = 'FF9619','FFCA4E'
angles = lambda n: np.arange(n)*tau/n


def rect(w,h,k):
    a,b = w/2,h/2
    return [(-a+k,b),(a-k,b),(a,b-k),(a,k-b),(a-k,-b),(k-a,-b),(-a,k-b),(-a,b-k)]


def plate(p, poly, center, depth, bevel, face=S, edge=P, side=D, rim=.019, sign=1,
          bend=0, slant=0, smooth=.12):
    x,y,z = center
    xy = np.array(poly)
    mid = (xy.max(axis=0)+xy.min(axis=0))/2
    def ring(d,b):
        points = mid+(xy-mid)*(1-2*b/np.ptp(xy,axis=0))
        return [(x+u,y+v,sign*(z+d-bend*u*u+slant*v)) for u,v in points]
    rings = [ring(-depth,0)]
    if bevel:
        rings.append(ring(-min(depth*.72,bevel*.81),0))
    rings.append(ring(0,bevel))
    if bevel and bevel >= .008:
        # The same face boundaries drive both the model and its filtered rim.
        # Keep indices of the outer and inner rings for the wearable UV pass.
        p.bevels[len(p.layers[0])] = ((side, edge, face), np.asarray(rings[-1]))
    p.loft(rings,[side,side,edge,face] if bevel else [side,side,face],smooth,rim)


def coin(p,x,y,z,r,sign=1,face=L,edge=G,n=10):
    poly = [(r*cos(a),r*sin(a)) for a in angles(n)]
    plate(p,poly,(x,y,z),.053,r*.27,face,edge,K,.012 if r>.09 else 0,sign,smooth=.43)


def band(p, h, w, d, y, tone, rim=.014):
    p.loft([[(x,y+dy,z) for x,z in rect(w,d,.15)] for dy in (-h/2,h/2)],tone,.04,rim)


def build_vest(heavy,field=False):
    body = Part('Than','UpperTorso','BodyFrontAttachment',(0,3.2,0))
    back = Part('Lung','UpperTorso','BodyBackAttachment',(0,3.2,0))
    belt = Part('Dai','LowerTorso','WaistFrontAttachment',(0,2.2,0))
    result = [body,back,belt]
    # Wrap around the carrier. The taper leaves space by both arm hinges.
    body.loft([[(x,y,z) for x,z in rect(w,d,.125)] for y,w,d in
               [(2.28,2.025,1.13),(3.64,2.025,1.14),(3.975,1.73,1.11)]],[T,K,A,K],.16,.014)
    band(belt,.235,2.095,1.238,2.157,K)
    for s in (-1,1):
        plate(belt,rect(.144,.272,.021),(s*.684,2.16,.683),.11,.022,A,G,T,.013,-1)
    plate(belt,rect(.54,.33,.041),(0,2.154,.721),.144,.033,G,L,A,.016)
    plate(belt,rect(.052,.176,.014),(-.158,2.154,.732),.026,0,T,G,T,0)
    for s in (-1,1):
        plate(belt,rect(.167,.292,.022),(s*.727,2.16,.666),.111,.021,A,G,T,.013)
        # Straps run all the way across the top rather than ending at the neck.
        body.loft([[(s*(.594+u),y+v,z) for u,v in rect(.32,.147,.032)]
                   for z,y in [(-.573,3.897),(-.432,4.033),(.412,4.033),(.57,3.897)]],K,.32,.014)
        for side in (-1,1):
            strap=[(-.16,.22),(.13,.22),(.175,-.24),(-.13,-.24)]
            plate(body,[(u*s,v) for u,v in strap],(s*.587,3.76,.651),.141,.024,A,G,K,.012,side)
            # The round strap retainers must stand proud of the chest flange.
            coin(body,s*.622,3.842,.846,.159,side,A,T,14)
            coin(body,s*.622,3.842,.877,.122,side,'97939A',G,14)
            for j in range(2):
                poly=[(-.195,.19),(.195,.01),(.195,-.12),(-.195,.042)]
                plate(body,[(u*s,v) for u,v in poly],(s*.78,2.68+j*.32,.592),.055,0,A,K,K,.011,side)
    for p,side in ((body,1),(back,-1)):
        if field and side==1:
            plate(p,[(-.721,.273),(.721,.273),(.636,-.079),(.485,-.268),(-.485,-.268),(-.636,-.079)],
                  (0,2.607,.742),.207,.052,'CA9159',P,D,.017,side,.061)
            continue
        # Abdominal lames tuck under the breastplate in decreasing steps.
        for line_y,line_w,line_z in ((2.627,1.005,.739),(2.921,1.191,.797 if side>0 else .791)):
            plate(p,rect(line_w,.046,.01),(0,line_y,line_z),.052,0,'533C33',K,T,0,side,.047)
        for i,(y,w,h) in enumerate(((2.512,.99,.42),(2.836,1.316,.46))):
            poly=[(-w/2,h/2),(w/2,h/2),(w/2,-h*.175),(w*.378,-h/2),(-w*.378,-h/2),(-w/2,-h*.175)]
            plate(p,poly,(0,y,.714+.052*i),.18,.054,'C38E5F' if i==0 else 'CF9866',
                  S,D,.021,side,.067)
            if heavy and side<0 and i==0:
                for s in (-1,1):
                    coin(p,s*.317,y,.754,.051,side)
    z = .866 if heavy else .848
    profile=[(-.92,.15),(-.49,.541),(-.387,.541),(-.302,.44),(.302,.44),
             (.387,.541),(.49,.541),(.92,.15),(.92,-.237),(.595,-.487),(-.595,-.487),(-.92,-.237)]
    if field:
        profile=[(-.911,.205),(-.627,.474),(-.458,.483),(-.371,.397),(.371,.397),(.458,.483),
                 (.627,.474),(.911,.205),(.911,-.264),(.692,-.466),(-.692,-.466),(-.911,-.264)]
    plate(body,profile,(0,3.33,z),.244,.063 if field else .073,S,'E8B87F',D,.023,bend=.111)
    for y in (3.484,3.353):
        plate(body,rect(.319,.065,.018),(-.448,y,z+.003),.043,.009,T,B,T,0,slant=0)
    for u in (() if field else (.318,.505)):
        poly=[(-.125,-.119),(-.006,-.119),(.125,.119),(.006,.119)]
        plate(body,poly,(u,3.422,z-.111*u*u+.023),.037,.009,O,Y,B,0,slant=0)
    for s in (-1,1):
        coin(body,s*.555,3.067,z+.012,.092,face=B,edge=T,n=12)
        coin(body,s*.555,3.067,z+.035,.071,face='EAC7A4' if s<0 else L)
    plate(back,rect(1.676,.866,.18),(0,3.339,.832),.224,.064,S,P,B,.021,-1,.076)
    for y in (3.432,3.26):
        plate(back,rect(.686,.084,.018),(0,y,.845),.039,.011,T,B,B,0,-1)
    for s in (-1,1):
        coin(back,s*.672,3.086 if heavy else 3.54,.83,.063,-1)
    handle=[(-.397,-.122),(-.345,.052),(-.266,.121),(.266,.121),(.345,.052),
            (.397,-.122),(.243,-.122),(.196,-.022),(-.196,-.022),(-.243,-.122)]
    plate(back,handle,(0,3.878,.707),.142,.024,S,P,D,.016,-1)
    if heavy:
        def oval(w,d,y):
            return [(w*cos(t),y-.043*sin(t),d*sin(t)) for t in angles(16)]
        body.loft([oval(.737,.711,3.803),oval(.787,.728,3.972),oval(.776,.709,4.091),
                   oval(.686,.651,4.091),oval(.674,.651,3.812)],[K,K,D,B,K,K],.23,.014,True)
        # Guard sits in front of the chin, then rises at the nape.
        for side in (1,-1):
            collar=[(-.707,.143),(-.429,.081),(.429,.081),(.707,.143),
                    (.633,-.12),(.433,-.178),(-.433,-.178),(-.633,-.12)]
            plate(body,collar,(0,4.066 if side<0 else 3.994,.791),.14,.047,
                  S,P,D,.019,side,.244)
        for s in (-1,1):
            left = s>0
            tag = 'Left' if left else 'Right'
            p = Part('VaiT' if left else 'VaiP',tag+'UpperArm',tag+'ShoulderAttachment',(1.5*s,3.36867,0))
            result.append(p)
            for j in (0,1):
                # The front, outer side and rear are a continuous bent shell.
                slices = ([(.008,3.291,1.135,1.166),(.021,3.341,1.168,1.184),(.014,3.592,1.146,1.161),(.002,3.751,1.131,1.141)]
                          if j==0 else [(.008,3.645,1.124,1.168),(.011,3.694,1.188,1.245),
                          (-.005,3.868,1.182,1.218),(-.011,4.055,1.164,1.187),
                          (-.109,4.117,.754,.975),(-.122,4.167,.479,.782)])
                rings = [[(s*(1.5+off+x),y-min(1,max(.27,(4.11-y)*3.2))*(.163*x+.18*x*x),z*(1-.082*x*x))
                          for x,z in rect(w,d,.083 if y<4.1 else .129)] for off,y,w,d in slices]
                p.loft(rings,[T,B,S,S,'E6B179',P,P] if j else [T,B,'C48D5A','644532',B],.66,.019)
            for side in (-1,1):
                coin(p,1.279*s,3.864,.623,.088,side,face=B,edge=T,n=12)
                coin(p,1.279*s,3.864,.654,.066,side,n=12)
                stripe=[(-.175,.061),(.096,.061),(.178,-.061),(-.079,-.061)]
                if field:
                    continue
                plate(p,[(s*u,v) for u,v in stripe],(s*1.706,3.934,.622),.072,0,O,Y,D,0,side,slant=-.064)
    return result
