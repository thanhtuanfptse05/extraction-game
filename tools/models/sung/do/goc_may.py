"""Kiểm góc máy ảnh của ảnh mẫu TRƯỚC khi đọc số và dựng. Bóng dáng trùng 85 đến 90% vẫn có thể là sai góc máy:
hai góc khác nhau (ví dụ 38/17 và 31/22 độ) cho trục nòng dốc gần như nhau, chỉ khác ở bề ngang và ở các vòng tròn.

  python do/goc_may.py giai --doc 12.7 --elip 0.48
      doc:  trục nòng trong ảnh dốc xuống bao nhiêu độ về phía đầu nòng (đo trên hai tâm: miệng nòng và đuôi nòng hay tâm ống lùi)
      elip: tỉ số trục ngắn / trục dài của một vòng tròn vuông góc với nòng (miệng nòng, vành trước kính, miệng giảm thanh), đo trên ảnh
      In ra góc lệch và góc chúc. Ảnh mẫu không chiếu song song tuyệt đối, nên vòng tròn ở đầu nòng và ở đuôi súng cho kết quả lệch nhau chừng 2 độ:
      đo một vòng gần giữa súng, hoặc đo cả hai đầu rồi lấy trung bình. Hai lần đo lệch nhau quá 4 độ thì đo lại.

  python do/goc_may.py kiem <khẩu>
      Khẩu khai MOC = [((x, y, z), (px, py), 'tên'), ...]: ít nhất 5 mốc lấy từ SỐ ĐO CỦA SÚNG THẬT (không lấy từ model),
      trong đó ít nhất 2 mốc lệch khỏi mặt giữa (|y| > 5 mm: đầu chốt ngang, mép ray, mép băng đạn, tay khóa nòng) và 2 mốc lệch trục nòng (|z| > 30 mm).
      Dò mọi góc quanh góc đã khai trong ANH_MAU, in sai số từng mốc và góc khớp nhất. Thoát 1 khi góc khai lệch góc khớp nhất quá 2 độ
      hoặc sai số trung bình quá 1% bề rộng ảnh."""
import sys,os,math,argparse,importlib
import numpy as np
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,os.path.dirname(D),os.path.dirname(D)+'/khau']
from may_anh import May
def giai(doc,elip):
    t=math.tan(math.radians(doc));s=math.sqrt((elip*elip+t*t)/(1+t*t));return math.degrees(math.asin(s)),math.degrees(math.acos(min(1,elip/s)))
def do(yaw,pitch):
    """Ngược lại: độ dốc trục nòng và tỉ số elip mà một góc máy cho ra (để tự kiểm)."""
    ps,th=math.radians(yaw),math.radians(pitch);return math.degrees(math.atan(math.tan(ps)*math.sin(th))),math.sin(ps)*math.cos(th)
def sai_so(A,M,yaw,pitch):
    m=May(**dict(A,yaw=yaw,pitch=pitch));return np.array([np.linalg.norm(m.chieu(P)-np.array(p,float)) for P,p,_ in M])
if __name__=='__main__':
    ap=argparse.ArgumentParser();sp=ap.add_subparsers(dest='lenh',required=True)
    g=sp.add_parser('giai');g.add_argument('--doc',type=float,required=True);g.add_argument('--elip',type=float,required=True)
    k=sp.add_parser('kiem');k.add_argument('khau');a=ap.parse_args()
    if a.lenh=='giai':
        y,p=giai(a.doc,a.elip);print(f'góc lệch {y:.1f} độ, góc chúc {p:.1f} độ');d,e=do(y,p);print(f'(tự kiểm: góc này cho dốc {d:.1f} độ, elip {e:.3f})');sys.exit(0)
    G=importlib.import_module(a.khau);A=G.ANH_MAU;M=getattr(G,'MOC',[])
    lech=sum(1 for P,_,_ in M if abs(P[1])>.05);cao=sum(1 for P,_,_ in M if abs(P[2])>.3)
    if len(M)<5 or lech<2 or cao<2: print(f'SAI: MOC cần ít nhất 5 mốc, 2 mốc lệch mặt giữa và 2 mốc lệch trục nòng (đang có {len(M)}, {lech}, {cao})');sys.exit(1)
    e0=sai_so(A,M,A['yaw'],A['pitch']);W=A['co'][0]
    print(f"góc khai: lệch {A['yaw']}, chúc {A['pitch']}; sai số trung bình {e0.mean():.1f} px, lớn nhất {e0.max():.1f} px (ảnh rộng {W})")
    for (P,p,t),e in zip(M,e0): print(f'   {e:6.1f} px  {t}')
    tot=min(((sai_so(A,M,y,p).mean(),y,p) for y in np.arange(A['yaw']-14,A['yaw']+14.1,.5) for p in np.arange(max(2,A['pitch']-12),A['pitch']+12.1,.5)))
    print(f'góc khớp nhất: lệch {tot[1]:.1f}, chúc {tot[2]:.1f}; sai số trung bình {tot[0]:.1f} px')
    hong=(abs(tot[1]-A['yaw'])>2 or abs(tot[2]-A['pitch'])>2) and tot[0]<.7*e0.mean() or e0.mean()>.01*W
    print('SAI: sửa yaw, pitch trong ANH_MAU rồi đo lại lưới trước khi dựng' if hong else 'ĐẠT');sys.exit(1 if hong else 0)
