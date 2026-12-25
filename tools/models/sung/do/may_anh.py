"""Máy ảnh của một ảnh mẫu: chiếu điểm của súng lên ảnh và đưa điểm ảnh về tọa độ súng.
Mỗi khẩu khai ANH_MAU trong tệp của nó: góc lệch, góc chúc, khoảng cách, điểm nhìn, và hai mốc (điểm trên súng cùng điểm ảnh tương ứng).
Súng: 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải = -Y."""
import numpy as np,math
class May:
    def __init__(s,yaw,pitch,xa,nhin,a,b,pa,pb,**_):
        ps,th=math.radians(yaw),math.radians(pitch);s.D=xa
        h=np.array([math.sin(ps)*math.cos(th),-math.cos(ps)*math.cos(th),math.sin(th)]);s.C=np.array(nhin,float)+h*xa
        s.f=-h;r=np.cross(s.f,[0,0,1.]);s.r=r/np.linalg.norm(r);s.u=np.cross(s.r,s.f)
        A,B=s.ly(a),s.ly(b);pA=np.array(pa,float);pB=np.array(pb,float);da=B-A;dp=pB-pA
        s.s=np.linalg.norm(dp)/np.linalg.norm(da);s.g=g=math.atan2(dp[1],dp[0])-math.atan2(da[1],da[0])   # g: góc xoay thừa, gần 0 nếu góc lệch và chúc đúng
        s.R=np.array([[math.cos(g),-math.sin(g)],[math.sin(g),math.cos(g)]]);s.t=pA-s.s*s.R@A
    def ly(s,P):
        v=np.array(P,float)-s.C;z=v@s.f;return np.array([v@s.r/z,-(v@s.u)/z])
    def chieu(s,P):
        """Điểm súng -> điểm ảnh."""
        return s.s*s.R@s.ly(P)+s.t
    def _tia(s,p):
        q=s.R.T@((np.array(p,float)-s.t)/s.s);return s.f+q[0]*s.r-q[1]*s.u
    def nguoc(s,p,y0=0.):
        """Điểm ảnh -> điểm súng nằm trên mặt phẳng y = y0."""
        d=s._tia(p);return s.C+(y0-s.C[1])/d[1]*d
    def sau(s,p):
        """Điểm ảnh -> điểm ở đúng khoảng cách nhìn (đặt vật rời giữ cùng tỉ lệ như trong ảnh)."""
        return s.C+s._tia(p)*s.D
def cua(khau): return May(**khau.ANH_MAU)
