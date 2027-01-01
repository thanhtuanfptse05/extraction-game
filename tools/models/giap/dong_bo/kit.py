"""QS15 • D-206 front elevations on the fitted Q3 block rig. Coordinates are shared with cap3."""
import sys
import json
from math import sin,cos,pi
from pathlib import Path

import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'cap3'))
import surface
from desert import Part, rect, plate, coin, angles, band, build_vest
from helmet import crown, helmet

OUT=Path('build/giap-7-cap')
LIB=OUT/'DesertR15'
LIB.mkdir(parents=True,exist_ok=True)
surface.OUT=OUT
surface.LIB=LIB
MODELS=Path('assets/source/giap-mu/quan-su-v2')
ICONS=Path('assets/export/icons/giap-mu/quan-su-v2')
for folder in [MODELS,ICONS]:
    folder.mkdir(parents=True,exist_ok=True)
KEYS=['q1','q2','q3a','q3b','q4a','q4b','q5a','q5b','q6a','q6b','q7a','q7b']
K,T,A,G,L='24242D','11121C','41414F','747584','D0CDCF'
BRASS,RED,PALE='F6B62B','E72F31','FFDC6E'
# enamel, bevel, side wall, unit marking
PAINT={
    1:('978633','CEBB61','675D29','E1CD7D'),
    2:('476334','7A9050','2D402A','B8B057'),
    4:('516888','93ABD1','304260','C0CD74'),
    5:('226A54','65AD93','154736','FFCE19'),
    6:('C7C6D4','EFEEF5','68697F',RED),
    7:('32323E','61606D','17171F',BRASS),
}

def tile(p,x,y,z,w,h,col,cut=.038,depth=.075,bevel=.014,edge=None,rim=0,side=1,**kw):
    if min(w,h)<.14 or (w<.25 and h<.28):
        poly=[(-w/2,h/2),(w/2,h/2),(w/2,-h/2),(-w/2,-h/2)]
        bevel=0
    else:
        poly=rect(w,h,min(cut,.44*min(w,h)))
    plate(p,poly,(x,y,z),depth,bevel,col,edge or col,K,rim,side,**kw)


def slot(p,x,y,z,w,side=1,h=.068):
    tile(p,x,y,z,w,h,T,.019,.026,.008,K,side=side)


def lock(p,x,y,z,w,side=1,metal=G):
    # Follow the angle of the strap on the top two buckles.
    slope=.209*np.sign(x) if y>3.68 else 0
    for a,b,d,face,edge,z1,bev in ((w,w*.67,.084,metal,PALE if metal==BRASS else L,z,.013),(w*.670,w*.328,.036,T,K,z+.017,.009)):
        poly=[(u+v*slope,v-u*slope) for u,v in rect(a,b,.02 if a>.24 else .01)]
        plate(p,poly,(x,y,z1),d,bev,face,edge,K,0,side)


def line(p,a,b,width,depth,col,edge=None,side=1,rim=0):
    # Extruded flat band in the tangent plane through two endpoints.
    v=np.subtract(b,a)
    delta=np.array([-v[1],v[0],0.])
    delta*=.5*width/np.linalg.norm(delta)
    rings=[]
    for point in (a,b):
        rings.append([(x,y,z*side) for x,y,z in (point-delta,point+delta,
            point+delta-[0,0,depth],point-delta-[0,0,depth])])
    p.loft(rings,[K,col,edge or col],.08,rim)


def bolt(p,x,y,z,side=1,r=.056,metal=L):
    coin(p,x,y,z,r,side,metal,G,6)


def buckle(p,tier):
    if tier not in (6,7):
        tile(p,0,2.158,.719,.527,.318,G,.041,.141,.029,L,.015)
        slot(p,-.153,2.16,.729,.052,h=.162)
        return
    gold=tier==7
    tile(p,0,2.158,.728,.497,.299,BRASS if gold else G,.055,.154,.029,PALE if gold else L)
    tile(p,0,2.158,.739,.378,.193,T,.026,.047,.009,K)
    if gold:
        for s in (-1,1):
            tongue=[(.017,.032),(.066,.081),(.165,.081),(.165,-.081),(.066,-.081),(.017,-.032)]
            plate(p,[(s*x,y) for x,y in tongue],(0,2.158,.757),.048,.012,'454555',G,T,0)
    else:
        tile(p,0,2.158,.749,.304,.131,A,depth=.04)


def shoulder(p,s,tier):
    col,edge,dark,accent=PAINT[tier]
    for i in (1,0):
        dy=i*.337
        base=3.656-dy
        w=1.235-.019*i
        layers=[(w-.037,base),(w,base+.051),(w-.057,base+.114)]
        if i==0:
            layers += [(w-.068,3.921),(w-.088,4.063),(w-.433,4.153),(w-.718,4.203)]
        else:
            layers += [(w-.088,base+.389)]
        # Wider outer corners overlap the upper arm when tilted up.
        p.loft([[(s*(1.5-.373*max(0,y-4.033)+x),y-min(1,max(.31,(4.139-y)*3.3))*(.212*x+.17*x*x),z*(1-.064*x*x))
              for x,z in rect(a,a*.928+.104,.096 if y<4.1 else .148)] for a,y in layers],
              [T,K,col if i==0 else dark,col if i==0 or tier==6 else dark,col,edge,col,col],.84,.019)
        for q in (-1,1):
            if i:
                continue
            # Marks sit entirely on the cap, leaving the underplate plain.
            if tier==7:
                stripe=[(-.369,.106),(.031,.066),(.134,-.022),(.328,-.072),
                        (.336,-.161),(.09,-.095),(-.006,-.015),(-.37,.018)]
                plate(p,[(s*x,y) for x,y in stripe],(s*1.524,3.885,.668),
                      .073,0,BRASS,PALE,K,0,q,bend=.095,slant=-.1)
            elif tier==6:
                line(p,(s*1.334,3.947,.679),(s*1.795,3.851,.672),.076,.071,RED,side=q)
            elif tier==5:
                for x in (1.351,1.521):
                    line(p,(s*x,3.837,.676),(s*(x+.114),3.967,.671),.067,.073,accent,side=q)
            elif tier==4:
                plate(p,[(s*x,y) for x,y in [(-.35,.143),(.196,.044),(.35,-.079),(.33,-.148),(-.353,-.019)]],
                      (s*1.506,3.876,.69),.075,.019,accent,'D6E38E',dark,.01,q,slant=-.165)


def carrier(tier,heavy):
    col,edge,dark,accent=PAINT[tier]
    body=Part('Than','UpperTorso','BodyFrontAttachment',(0,3.2,0))
    back=Part('Lung','UpperTorso','BodyBackAttachment',(0,3.2,0))
    belt=Part('Dai','LowerTorso','WaistFrontAttachment',(0,2.2,0))
    result=[body,back,belt]
    # The waist follows the lower torso independently of the chest.
    band(belt,.24,2.095,1.237,2.15,K)
    buckle(belt,tier)
    for side in (-1,1):
        for s in (-1,1):
            tile(belt,s*.707,2.155,.659,.163,.268,A,.023,.105,.019,G,.011,side)
    body.loft([[(x,y,z) for x,z in rect(w,d,.128)] for y,w,d in
              [(2.29,2.025,1.13),(3.641,2.025,1.14),(3.975,1.743,1.11)]],[T,K,A,K],.12,.018)
    if tier==4:
        # Flat one-piece shoulder yoke closes the neckline without upright straps.
        body.loft([[(x,y,z) for x,z in rect(w,d,.137)] for y,w,d in
            [(3.65,2.011,1.147),(3.943,1.864,1.18),(4.064,1.61,1.128)]],[T,K,dark,col],.214,.015)
    for s in (-1,1):
        body.loft([[(s*(.598+u),y+v,z) for u,v in rect(.314,.156,.033)]
                   for z,y in [(-.56,3.831),(-.412,4.041),(.411,4.041),(.566,3.831)]],K,.32,.014)
        if heavy:
            side='Left' if s>0 else 'Right'
            arm=Part('VaiT' if s>0 else 'VaiP',side+'UpperArm',side+'ShoulderAttachment',(s*1.5,3.36867,0))
            shoulder(arm,s,tier)
            result.append(arm)
    if heavy:
        def ring(w,d,y):
            return [(w*cos(a),y-.058*sin(a),d*sin(a)) for a in angles(16)]
        body.loft([ring(.724,.704,3.823),ring(.805,.728,3.962),ring(.789,.714,4.131),
                   ring(.683,.658,4.131),ring(.637,.651,3.846)],[K,K,dark,col,K,K],.35,.016,True)
        for q in (-1,1):
            plate(body,[(-.725,.121),(-.398,.074),(.398,.074),(.725,.121),(.56,-.18),(-.56,-.18)],
                  (0,4.006 if q>0 else 4.066,.801),.145,.045,col,edge,dark,.019,q,.193)
    for p,q in ((body,1),(back,-1)):
        if tier not in (2,4):
            for s in (-1,1):
                line(p,(s*.572,3.992,.667),(s*.727,3.413,.656),.284,.141,A,K,q,.014)
                if tier>=5 and q<0:
                    tile(p,s*.777,3.068,.622,.217,1.096,K,.022,.086,.017,A,.012,q)
                    if tier!=5:
                        for i in range(3):
                            tile(p,s*.778,2.687+.31*i,.638,.219,.117,A,.011,.035,.01,side=q)
                lock(p,s*.643,3.865 if tier>=5 else 3.808,.787,.316,q,BRASS if tier==7 else G)
        if q<0 and tier!=2:
            handle=[(-.386,-.108),(-.332,.053),(-.226,.111),(.226,.111),(.332,.053),
                    (.386,-.108),(.226,-.108),(.193,-.029),(-.193,-.029),(-.226,-.108)]
            plate(p,handle,(0,3.764,.771),.136,.019,accent if tier<=4 else A,edge,K,.013,q)
        if tier==1:
            tile(p,0,3.124,.77,1.839,1.107,col,.147,.215,.052,edge,.021,q)
            for y in (2.823,3.092):
                tile(p,0,y,.806,1.26,.077,'A39456',.021,.064,.012,edge,.012,q)
            for s in (-1,1):
                for y in (2.726,3.55):
                    bolt(p,s*.722,y,.812,q,.063,accent)
            tile(p,0,2.558,.681,1.299,.465,col,.16,.145,.032,edge,.016,q)
            tile(p,0,3.756,.607,.952,.291,dark,.028,.082,.01,side=q)
        elif tier==2:
            if q<0:
                for j in range(5):
                    tile(p,0,2.477+.291*j,.631,1.859,.267,col,.047,.092,.022,dark,.011,q)
                tile(p,0,3.818,.702,1.267,.139,accent,depth=.128,side=q)
            else:
                plate(p,[(-.905,.551),(-.573,.635),(0,.363),(.573,.635),(.905,.551),
                         (.85,-.158),(.527,-.544),(-.527,-.544),(-.85,-.158)],(0,3.297,.682),.136,.047,col,edge,dark,.018)
                tile(p,0,2.524,.688,1.39,.404,accent,.17,.116,.031,PALE,.016)
                for s in (-1,1):
                    line(p,(0,3.699,.746),(s*.572,3.942,.75),.157,.121,accent,'E2D174',rim=.017)
                    for i in range(2):
                        y=2.649+i*.271
                        line(p,(s*.587,y,.699),(s*.907,y+.163,.699),.183,.11,col,dark,rim=.012)
        elif tier==4:
            # Distribute the load across the yoke. No vertical webbing.
            tile(p,0,3.567,.634,1.896,.644,dark,.211,.113,.037,col,.017,q)
            tile(p,0,3.352,.8,1.575,.967,edge,.224,.229,.061,'B8CAED',.02,q)
            tile(p,0,3.352,.819,1.418,.813,col,.194,.065,.024,'657C9C',.013,q)
            if q>0:
                for y in (3.473,3.593):
                    slot(p,-.345,y,.841,.423,h=.068)
                for x in (.214,.413):
                    line(p,(x,3.456,.851),(x+.139,3.647,.851),.086,.061,accent)
                for s in (-1,1):
                    bolt(p,s*.491,3.105,.849,r=.054)
                    line(p,(s*.601,2.351,.74),(s*.703,2.761,.74),.127,.131,accent,side=q,rim=.011)
            if not heavy:
                tile(p,0,2.555,.697,1.156,.502,dark,.104,.167,.029,col,.011,q)
            else:
                for j in range(3):
                    tile(p,0,2.811-j*.187,.746-.045*j,1.323-.167*j,.298,dark,.116,.142,.034,col,.016,q)
        elif tier==5:
            poly=[(-.835,.211),(-.771,.47),(-.16,.592),(0,.667),(.16,.592),(.771,.47),
                  (.835,.211),(.559,-.011),(.305,-.421),(-.305,-.421),(-.559,-.011)]
            plate(p,poly,(0,3.2,.853),.234,.073,col,edge,dark,.02,q,.152)
            plate(p,[(-.103,.468),(0,.54),(.103,.468),(.071,-.368),(-.071,-.368)],
                  (0,3.268,.896),.14,.039,'496D64',edge,dark,0,q)
            for s in (-1,1):
                for j in range(2):
                    y=2.577+.231*j
                    line(p,(s*.557,y,.701),(s*.917,y+.129,.701),.171,.134,dark,side=q,rim=.012)
            for i in range(3):
                plate(p,[(-.72,.179),(.72,.179),(.55,-.114),(.403,-.19),(-.403,-.19),(-.55,-.114)],
                      (0,2.901-.202*i,.79-.041*i),.162,.038,col if i<2 or heavy else dark,edge,dark,.015,q,.157)
            if q>0:
                for x in (.318,.486):
                    line(p,(x-.076,3.441,.923-.166*x*x),(x+.068,3.602,.921-.166*x*x),.083,.102,accent)
        elif tier==6:
            if q>0:
                # The cast silver frame also supports the two lower pivot bosses.
                frame=[(-.521,.585),(.521,.585),(.788,.29),(.788,.035),(.54,-.19),
                       (.659,-.33),(.451,-.543),(.32,-.447),(-.32,-.447),(-.451,-.543),
                       (-.659,-.33),(-.54,-.19),(-.788,.035),(-.788,.29)]
                plate(p,frame,(0,3.183,.828),.206,.057,col,edge,dark,.018)
                inset=[(-.408,.267),(.408,.267),(.624,.075),(.309,-.283),(-.309,-.283),(-.624,.075)]
                plate(p,inset,(0,3.367,.849),.097,.034,'364662','273049',K,.012)
                for y in (3.363,3.512):
                    slot(p,0,y,.868,.678,h=.078)
                for s in (-1,1):
                    bolt(p,s*.466,2.868,.875,r=.092,metal=K)
                    bolt(p,s*.466,2.868,.905,r=.049,metal=G)
                    tile(p,s*.839,2.884,.712,.199,.375,T,.041,.16,.027,G,.012)
                    tile(p,s*.839,2.884,.738,.105,.247,RED,depth=.068)
                    line(p,(s*.946,2.347,.628),(s*.871,3.599,.628),.082,.11,dark)
                for j in range(2):
                    tile(p,0,2.621-.177*j,.752-.061*j,1.241-.275*j,.294,dark if not heavy or j else col,
                         .12,.162,.048,G if j else edge,.012)
            else:
                tile(p,0,3.49,.71,.198,.429,RED,.012,.106,.015,'FF6F59',.01,q)
                for i in range(3):
                    y=3.412-i*.397
                    tile(p,0,y,.803,1.129,.396,col,.135,.206,.046,edge,.019,q)
                    slot(p,0,y,.819,.532,q)
                    for s in (-1,1): bolt(p,s*.425,y,.841,q,.052)
                if heavy:
                    tile(p,0,2.39,.692,.96,.206,col,.084,.11,.025,edge,.014,q)
        elif tier==7:
            # One continuous panel. The faint sheen is baked into the surface.
            if q>0:
                poly=[(-.716,.247),(-.421,.519),(.421,.519),(.716,.247),(.716,-.162),
                      (.558,-.292),(.145,-.492),(-.145,-.492),(-.558,-.292),(-.716,-.162)]
            else:
                poly=rect(1.205,1.111,.249)
            for scale,z,tone,edge_col,rim in [(1.115,.786,A,G,.019),(1,.827,BRASS,PALE,0),(.906,.845,'393946','333342',0)]:
                plate(p,[(x*scale,y*scale) for x,y in poly],(0,3.228,z),.229 if rim else .068,
                      .048 if rim else .017,tone,edge_col,BRASS if scale<1 else K,rim,q)
            for j in range(2):
                z=.76-.058*j
                w=.649-.112*j
                belly=[(-w,.08),(-w+.117,.2),(w-.117,.2),(w,.08),
                       (w-.174,-.115),(.243,-.169),(-.243,-.169),(-w+.174,-.115)]
                plate(p,belly,(0,2.774-.223*j,z),.171,.041,A if j==0 else '32323E',G,K,.017,q)
                for s in (-1,1):
                    if heavy:
                        bolt(p,s*(w-.145),2.771-.223*j,z+.027,q,.047,BRASS)
                    if j:
                        line(p,(s*.364,2.369,z+.016),(s*.53,2.61,z+.016),.056,.088,BRASS,side=q)
            for s in (-1,1):
                if q>0:
                    tile(p,s*.851,2.933,.712,.218,.484,K,.027,.158,.013,A,.011)
                    tile(p,s*.851,2.933,.746,.149,.398,BRASS,.026,.089,.017,PALE)
                    for y in (2.793,2.854):
                        slot(p,s*.851,y,.76,.091,h=.032)
                else:
                    lock(p,s*.727,2.659,.729,.269,q,BRASS)
    return result


def headgear(tier,heavy):
    col,edge,dark,accent=PAINT[tier]
    p=Part('Than','Head','HatAttachment',(0,4.5,0))
    result=[p]
    plain=tier<4
    carbon=tier>=6
    shell_tone,hi,low=('37363F','64636D','22212B') if carbon else (col,edge,dark)
    def hoop(rx,rz,y,sweep):
        return [(rx*sin(a),y+sweep*(.19*cos(a)+.09*cos(2*a)),rz*cos(a)) for a in angles(34)]
    # Closed dome, rolled lip and inner wall. Lower ranks have a rounder brim.
    lip=.889 if plain else .844
    r=4.626 if plain else 4.563
    f=1.027 if plain else 1
    p.loft([hoop(*v) for v in crown([(.143,.143,5.545,0),(.368,.398,5.502,0),
        (.616,.651,5.347,.087),(.754,.783,5.123,.284),(.797,.848,r+.158,.83*f),
        (lip,.91,r+.044,f),(lip,.91,r-.023,f),(.769,.786,r-.048,f),
        (.71,.733,4.957,.252),(.592,.574,5.146,0),(.31,.32,5.312,0)])],
        [shell_tone]*8+[hi,low,T,T,T,T],1.,.018)
    if tier==2:
        p.loft([hoop(*v) for v in [(.758,.798,4.812,.741),(.836,.891,4.78,.831),
                (.789,.856,4.937,.681),(.724,.785,4.948,.691)]],[dark,dark,accent,edge,K],.27,.013,True)
    for s in (-1,1):
        def disc(x,ry,rz):
            return [(s*x,4.371+ry*cos(a),-.04+rz*sin(a)) for a in angles(15)]
        cup=dark if plain else '54634F' if tier==4 else col if tier==5 else A
        p.loft([disc(.525,.231,.214),disc(.737,.337,.281),disc(.819,.319,.261),
                disc(.886,.267,.218),disc(.902,.195,.161)], [K,K,T,edge if tier==6 else cup,cup,cup],.83,.017)
        if tier==1:
            bolt(p,s*.519,4.944,.694,1,.05,accent)
        if tier in (2,6,7):
            # Continuous rails from nape to forehead, visible from both sides.
            width={2:.042,6:.139,7:.105}[tier]
            p.loft([[(s*(x+u),y+v*cos(a),z+v*sin(a)) for u,v in rect(width,.077,.015)]
                    for x,y,z,a in [(.481,4.793,-.687,-1.29),(.439,5.124,-.68,-1.19),
                       (.367,5.35,-.512,-.74),(.305,5.501,-.278,-.367),(.279,5.552,0,0),
                       (.305,5.517,.274,.36),(.361,5.416,.529,.785),(.421,5.106,.728,1.338),
                       (.44,4.951,.742,1.527)]],col if tier==6 else low,.27,.011)
        if not plain:
            def rail(poly,x,depth,tone,outline=.011):
                p.loft([[(s*(x-d-.317*z*z),4.794+v,z) for z,v in poly] for d in (depth,0)],
                       [K,low,tone],.147,outline)
            rail([(.458,.043),(.361,.189),(-.274,.123),(-.482,-.167),
                  (-.476,-.409),(-.284,-.398),(-.223,-.107),(.272,-.129)],.901,.144,low if carbon else col)
            rail([(z+.038,v+.018) for z,v in rect(.648,.114,.035)],.925,.056,T,0)
            for z in (-.195,.017,.224):
                rail([(z+u,v+.015) for u,v in rect(.066,.088,.014)],.938,.024,G,0)
        if tier<5:
            p.loft([[(s*(x+u),y+v,z) for u,v in rect(.125,.129,.021)] for x,y,z in
                  [(.685,4.36,.179),(.551,4.103,.39),(.392,3.991,.541),(.245,3.982,.623)]],K,.16,.012)
        if heavy:
            poly=[(-.222,.088),(.195,.249),(.246,.207),(.231,-.059),(-.141,-.191),(-.205,-.134)]
            p.loft([[(s*(.508+u*t+.59*d),4.244+v*t,.562-.837*u*t+d)
                      for u,v in poly] for t,d in ((1,-.134),(1,.038),(.839,.082))],
                   [T,dark,BRASS if tier==7 else edge,'32323E' if tier==7 else col],.2,.016)
            bolt(p,s*.519,4.246,.691,1,.053,BRASS if tier==7 else L)
    if tier<5:
        tile(p,0,3.971,.663,.592,.139,K,.042,.137,.019,A,.012)
    else:
        p.loft([[(rx*sin(a),y,rz*cos(a)) for a in angles(18)]
                for rx,rz,y in [(.492,.539,3.873),(.604,.613,4.02),(.652,.66,4.227),
                                 (.721,.723,4.447),(.728,.716,4.6)]],[T,K,K,K,T,K],.691,.012)
    if tier==2 or (not heavy and tier in (4,5)):
        p.loft([[(x,y+.036*cos(a),z+.036*sin(a)) for a in angles(8)]
                for x,y,z in [(.818,4.298,.089),(.665,4.25,.441),(.393,4.183,.679),(.198,4.176,.766)]],A,.55,.011)
        tile(p,.185,4.176,.821,.177,.101,A,.038,.106,.017,G,.008)
    if plain: return result
    # Integrated face shield follows the helmet. Clear lenses are separate pieces.
    glass=[(-.691,.125),(-.374,.236),(0,.241),(.374,.236),(.691,.125),(.673,-.085),
           (.457,-.163),(.164,-.145),(.061,-.047),(-.061,-.047),(-.164,-.145),
           (-.457,-.163),(-.673,-.085)]
    if not carbon:
        p.loft([[(x,4.804-.205*x*x+y,.893-.615*x*x+z) for y,z in rect(.099,.153,.023)]
                for x in (-.707,-.536,-.366,-.17,0,.17,.366,.536,.707)],low,.3,.01)
    target=p
    if not carbon:
        target=Part('Kinh','Head','HatAttachment',(0,4.5,0))
        result.append(target)
    if carbon:
        plate(p,[(u*1.062,v*1.113) for u,v in glass],(0,4.617,.83),.122,.025,K,A,T,.017,bend=.615)
    lens='FFAB27' if tier==7 else '777788' if tier==6 else '88B6E1'
    glare='FFE68C' if tier==7 else 'C5CADA' if tier==6 else 'BADCFC'
    plate(target,glass,(0,4.59,.856),.065,.023,lens,glare,A,0,bend=.615,smooth=.72)
    streaks=((-0.45,.076),(-.319,.024),(.389,.044)) if tier==7 else ((-.441,.052),(-.317,.019),(.451,.031))
    for x,w in streaks:
        plate(target,[(x-w,.158),(x,.165),(x-.051,-.098),(x-w-.051,-.079)],
              (0,4.59,.872),.029,0,glare,glare,lens,0,bend=.615)
    if tier in (4,7):
        mat=BRASS if tier==7 else A
        tile(p,0,5.136,.896,.47,.492,K,.076,.214,.036,A,.018,slant=-.41)
        tile(p,0,5.136,.931,.397,.423,mat,.053,.145,.034,PALE if tier==7 else G,.017,slant=-.41)
        tile(p,0,5.099,.965,.266,.201,T,.021,.095,.018,low,slant=-.41)
        slot(p,0,5.248,.919,.218,1,.041)
        for s in (-1,1):
            tile(p,s*.203,5.131,.947,.064,.144,mat,.013,.156,.011,slant=-.41)
        tile(p,0,4.756,.89,.649,.269,A,.045,.162,.044,mat,.011,-1)
        for s in (-1,1):
            p.loft([[(s*((.836+d-.382*v)*sin(a)),5.056+v,(.88+d-.382*v)*cos(a))
                       for d,v in rect(.067,.117,.014)] for a in (.585,.723,.881,1.022)],
                   [low,accent,accent,accent,accent],.32,0)
    if tier==5:
        plate(p,[(-.494,.082),(-.409,.114),(-.328,.036),(.328,.036),(.409,.114),(.494,.082),
                (.39,-.045),(.294,-.136),(-.294,-.136),(-.39,-.045)],
              (0,5.28,.782),.184,.024,'4A7166',edge,dark,.014,1,.733,-.746)
    if tier==6:
        for q in (-1,1):
            y=4.949 if q==1 else 4.788
            panel=[(-.754,-.018),(-.613,.118),(-.309,.182),(.309,.182),(.613,.118),
                   (.754,-.018),(.622,-.151),(.372,-.13),(-.372,-.13),(-.622,-.151)]
            plate(p,panel,(0,y,.979),.186,.037,col,edge,dark,.017,q,.66,-.272)
            for dy in (-.026,.075): slot(p,0,y+dy,1-.285*dy,.493,q,.049)
            for s in (-1,1): bolt(p,s*.478,y+.017,.858,q,.043)
    if tier==7 or (tier==6 and heavy):
        chin=[(-.422,.117),(-.23,.128),(0,.25),(.23,.128),(.422,.117),(.368,-.158),
              (.182,-.25),(0,-.297),(-.182,-.25),(-.368,-.158)]
        plate(p,chin,(0,4.262,.934),.171,.036,col,edge,dark,.017,1,.795,-.124)
        if tier==7:
            for s in (-1,1):
                for y in (4.186,4.291):
                    line(p,(s*.076,y-.031,.949),(s*.223,y+.035,.922),.044,.055,T)
        else:
            for y in (4.191,4.293): slot(p,0,y,.95,.305,1,.046)
    return result


def items():
    for i,key in enumerate(KEYS,1):
        tier=int(key[1])
        heavy=key.endswith('b')
        yield 'GT'+str(i),key+'g','giap-'+key,build_vest(heavy, field=True) if tier==3 else carrier(tier,heavy)
        yield 'MU'+str(i),key+'m','mu-'+key,helmet(heavy, field=True) if tier==3 else headgear(tier,heavy)


if __name__=='__main__':
    from finish import Finish
    data={}
    groups=list(items())
    finish=Finish(groups,LIB)
    for id_,name,icon,parts in groups:
        info=surface.glb(id_,parts,512 if id_.startswith('MU') else 1024,finish)
        (MODELS/(name+'.glb')).write_bytes((OUT/(id_+'.glb')).read_bytes())
        info.update(model=name+'.glb',icon=icon+'.png')
        data[id_]=info
    (OUT/'pieces.json').write_text(json.dumps(data,indent=2),encoding='utf8')
    (MODELS/'index.json').write_text(json.dumps(data,indent=2)+'\n',encoding='utf8')
