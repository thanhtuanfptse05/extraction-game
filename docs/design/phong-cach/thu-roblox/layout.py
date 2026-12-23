import json,math
import sys,os; RA=os.path.dirname(os.path.abspath(__file__))+'/tai-len'; I=json.load(open(RA+'/so-do.json')); P=[]; COL=[]
def put(m,x,y,rz=0,s=1,z=0): P.append(dict(m=m,p=[round(-x,3),round(z,3),round(y,3)],r=rz,s=s))
def rel(x,y,rz,ox,oy): a=math.radians(rz); return x+ox*math.cos(a)-oy*math.sin(a), y+ox*math.sin(a)+oy*math.cos(a)
def col(x,y,rz,w,d,h,z=None): COL.append(dict(p=[round(-x,3),round(h/2 if z is None else z,3),round(y,3)],r=rz,s=[w,h,d]))
def person(x,y,rz,e=False,b=False):
    t="_dich" if e else ""
    for m in("nguoi","giap","mu"): put(m+t,x,y,rz)
    if b: put("balo",x,y,rz)
    gx,gy=rel(x,y,rz,-1.25,-1.45); put("sung"+t,gx,gy,rz,1,3.45); col(x,y,rz,2,1.2,5)
def nha(m,x,y,rz,w): put(m,x,y,rz); col(x,y,rz,w+.3,12.3,8)
nha("nha_a",-17,-24,16,19); nha("nha_b",18,-44,-16,20); nha("nha_a",24,26,200,19); nha("nha_b",-26,24,140,20)
T=[(-31,-14,1.4,50),(11.5,-32,1.25,80),(17,-20,1.35,20),(25,-30,1.7,130),(-5.5,-54,1.5,0),(-30,-44,1.8,30),(6,-60,1.7,60),(34,-42,1.8,0),(-15,-54,1.7,0),(-14,12,1.3,40),(14,14,1.4,100),(3,34,1.6,10),(-10,40,1.5,70),(36,2,1.6,0),(-38,4,1.5,20),(40,-18,1.7,45),(-42,-28,1.8,90),(38,40,1.8,15),(-40,44,1.7,60),(12,46,1.5,33)]
for x,y,s,r in T: put("cay",x,y,r,s); col(x,y,0,1.2*s,1.2*s,8)
for x,y,s,r in((12.5,-10.5,1,20),(-12.5,-12.5,.9,150),(6,-39,1.1,0),(-20,2,1.2,60),(20,4,.9,200),(-4,24,1,90)): put("da",x,y,r,s); col(x,y,r,3.6*s,2.8*s,2*s)
for x,y,r in((-6.6,-18,20),(3.6,-26,-12),(8.2,-25,-6),(9,18,40)): put("rao",x,y,r); col(x,y,r,4.2,1.5,2.4)
for i in range(18):
    a=2*math.pi*(i+.5)/18; r=100+(i*37%11); h=.8+(i*53%10)/14; put("nui",math.cos(a)*r,math.sin(a)*r,i*47%360,round(h,2))
for i,(a,r,h,s) in enumerate(((100,150,62,1.5),(60,170,70,1.8),(140,165,74,1.7),(20,160,58,1.3),(250,170,72,1.8),(310,160,60,1.4),(190,165,66,1.6))): put('may',math.cos(math.radians(a+180))*r,math.sin(math.radians(a+180))*r,(a+90)%360,s,h)
person(6.6,-15,155,True); person(-2.6,-27,188,True)
for x,y,r in((-7.4,-8.4,200),(9.6,-21,160)): put("hom",x,y,r); col(x,y,r,3,2,2)
put("tui_y_te",-3.1,-10.8,165)
# kệ trưng bày bên trái chỗ xuất phát, quay mặt về người chơi
BE=[]
def be(m,x,y,rz,z,s=1,h=1.2): BE.append(dict(p=[round(-x,3),h/2,round(y,3)],s=[2.6,h,2.6])); c=I[m][0]["center"]; put(m,*(lambda q:q)(rel(x,y,rz,c[0]*s,-c[2]*s)),rz,s,z+h-(c[1]-I[m][0]["size"][1]/2)*s)
X=9.0
for i,(m,rz,s) in enumerate((("sung",30,1.0),("giap",-60,1.0),("mu",-60,1.0),("balo",120,1.0),("tui_y_te",-60,1.0))): be(m,X,-2+i*3.4,rz,.06,s)
person(6.2,17,-20,False,True); put("hom",9.2,-5.6,-70); col(9.2,-5.6,-70,3,2,2)
K=dict(models=I,place=P,col=COL,be=BE)
def lua(v):
    if isinstance(v,dict): return "{"+",".join(f"{k}={lua(x)}" for k,x in v.items())+"}"
    if isinstance(v,list): return "{"+",".join(map(lua,v))+"}"
    return json.dumps(v)
D=os.path.dirname(RA); json.dump(K,open(D+"/canh.json","w")); open(D+"/canh.luau","w",newline="\n").write("-- sinh bởi layout.py: vị trí theo trục Roblox (Y lên, mặt trước là -Z)\nreturn "+lua(K)+"\n")
print(len(P),"model; tam giác không viền",sum(I[p["m"]][0]["tris"] for p in P),"; có viền",sum(d["tris"] for p in P for d in I[p["m"]]))
