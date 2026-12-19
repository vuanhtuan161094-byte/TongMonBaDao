# TSS11 · Thử sự kiện và kiểm tra độ phủ

[13 thẻ mỗi phái](README.md) · [Đầu vào](cases.csv) · [Số đo](out.csv)

Đối chiếu chính xác mã, tên, bậc với [348.csv](../review/348.csv) của 907ef57f. Lỗi cũ chia lấy phần nguyên R/10 đã loại R30 khỏi lần chạy đầu. Đã tính lại bằng (R−1)//10 và kiểm độc lập bằng giới hạn trên 10, 20, 30. Dùng bằng chứng ở phiên bản này thay bản từng phái trước sửa.

|Mẫu|Kết quả|
|---|---|
|Định danh|156 cặp phái và mã, 13 mỗi phái, 1.872 mục|
|Cuối bậc|299 tổ hợp có kết quả dương, đủ 12 P30. Độc P09 bắt đầu R11 nên không có bản Nhân|
|Kiểm tra sự kiện|1.629 điều kiện gồm mẫu hợp lệ, đầu vào bằng 0, thiếu bước cuối, lặp bản ghi, mất đích và quá hạn với chuỗi nhiều bước|
|Số lượt đo|271 mẫu tất định và 28 cấu hình ngẫu nhiên × 1.000 hạt rút từ bộ sinh theo từng cấu hình|
|Kiểm thêm|12 cặp sát ngưỡng và 12 phép đối chứng tương tác hoặc giới hạn|

**Đây là bài thử nội tại riêng.** Một dòng cases là một kịch bản với biến x do phòng thử đặt sẵn, tương ứng §04 và §11. Lịch phát các sự kiện đến biên thời gian, đo một đầu ra chính. Không suy diễn khoảng thời gian thử là thay đổi LOCK. Hồi nội bộ được coi là sẵn ở đầu ca. Không tự dựng chuyển động, kiểm toàn bộ hồi chiêu, sinh từng dấu hay kiểm mọi nhánh. Chưa có tần suất kích hoạt tự nhiên trong 1v1, đội hoặc Boss. Không chuyển kết quả này thành tỷ lệ thắng.

age 0/1/2 tương ứng Nhân/Tiên/Thần. reference là giá trị khi u bằng 0. trials là số lần đo, positive là số lần dương, mean là trung bình gồm cả lần không kích. Số 0 ở age chưa học không cấp quyền. Tỷ lệ né hay crit tăng được thử trên nền 0. Không so lực giữa các hàng khác đơn vị. Ví dụ Thần, Kiếm P09 né 299/1.000 lượt đủ điều kiện, Phù P02 in 497/1.000 bóng với lực trung bình 74,55 khi lực gốc 250. Chú P02 hụt 210/1.000 cơ hội. Các con số đó không phải số lần xuất hiện điều kiện.

## Tái lập

Trong thư mục tạm dùng Python 3.12, đặt 12 trang phái, cases.csv, bản 348.csv liên kết trên và hai đoạn mã dưới. Chạy python lab.py rồi python check.py, không tắt assert. Chỉ dùng bộ đầu vào đi kèm. Không tải vào Godot.

### lab.py

~~~python
import ast
import csv,sys,random,math
def play(row,events,x,rank,u):
    seq=row['events'].split('>')
    idx=0; start=None; seen=set(); total=0
    for token,t,e,live in events:
        if token in seen:continue
        seen.add(token)
        if not live:break
        if idx==len(seq):continue
        if idx and t-start>float(row['window']):break
        if e!=seq[idx]:continue
        if idx==0:start=t
        idx+=1
        if idx==len(seq):
            v=float(row['age'+str(rank)])
            # Only the fixed arithmetic expressions bundled with this design exercise.
            assert all(isinstance(a,(ast.Expression,ast.BinOp,ast.Add,ast.Sub,ast.Mult,ast.Div,ast.FloorDiv,ast.Pow,ast.Mod,ast.Name,ast.Load,ast.Constant,ast.Compare,ast.Lt,ast.LtE,ast.Gt,ast.GtE,ast.Eq,ast.Call,ast.IfExp,ast.BoolOp,ast.And,ast.Or)) for a in ast.walk(ast.parse(row["value"],mode="eval")))
            total=eval(row['value'],{'__builtins__':{},'min':min,'max':max,'int':int},dict(x=x,v=v,u=u))
    return total
def run(rows):
    for r in rows:
        path=r['events'].split('>')
        x=float(r['sample']); w=float(r['window'])
        hits=[(i,w*i/max(1,len(path)-1),e,True) for i,e in enumerate(path)]
        for h in range(int(r['first']),3):
            val=lambda ev,j=x,u=0:play(r,ev,j,h,u)
            ref=val(hits)
            assert ref>0 and val(hits,0)==0 and val(hits[:-1])==0
            assert val(hits+hits)==ref and val(hits[:-1]+[(99,w,path[-1],False)])==0
            if len(path)>1:assert val(hits[:-1]+[(99,w+.01,path[-1],True)])==0
            samples=1000 if 'u<' in r['value'] else 1
            rng=random.Random(110000+int(r['index'])*10+h)
            out=[val(hits,x,rng.random()) for _ in range(samples)]
            yield [r['school'],r['id'],h,round(ref,5),samples,sum(y>0 for y in out),round(sum(out)/samples,5),5+int(len(path)>1)]
if __name__=='__main__':
    with open('out.csv','w',encoding='utf8',newline='') as f:
        w=csv.writer(f,lineterminator='\n');w.writerow('school id age reference trials positive mean checks'.split())
        w.writerows(run(csv.DictReader(open('cases.csv',encoding='utf8'))))

~~~

### check.py

~~~python
from lab import *
from pathlib import Path
import re,collections
rows=list(csv.DictReader(open('cases.csv',encoding='utf8')))
base=[r for r in list(csv.reader(open('348.csv',encoding='utf8')))[1:] if r[1].startswith('P')]
out=list(csv.DictReader(open('out.csv',encoding='utf8')))
assert len(base)==len(rows)==156
codes={(r['school'],r['id']) for r in rows}
assert len(codes)==156 and set(collections.Counter(s for s,k in codes).values())=={13}
expected=set()
for b,r in zip(base,rows):
    name=r['school'];code=r['id']
    assert code==b[1]
    page=Path(name+'.md').read_text(encoding='utf8')
    assert page.startswith('# '+b[0]+' ·')
    card=page.split('<a id="'+code.lower()+'"></a>')[1].split('<a id=')[0]
    assert b[2] in card and re.findall(r'^\|(\d\d) ',card,re.M)==['%02d'%i for i in range(1,13)]
    assert '→  ' not in card and '→ N ' in card or ('→ T ' in card or '→ S ' in card)
    for rank in re.findall(r'R(\d+)',b[5]):
        h=next(j for j,bound in enumerate((10,20,30)) if int(rank)<=bound)
        expected.add((name,code,str(h)))
actual={(r['school'],r['id'],r['age']) for r in out if float(r['reference'])>0 and int(r['positive'])>0}
assert expected==actual and len(actual)==len(out)==299
assert len([k for k in actual if k[1]=='P30'])==12
print('cards, sections, ages, assertions, draws',len(codes),len(codes)*12,len(out),sum(int(r['checks']) for r in out),sum(int(r['trials']) for r in out))
# Test the same scenario with different operating inputs at final age.
case={(r['school'],r['id']):r for r in rows}
def f(n,k,x,u=0):
    r=case[n,'P'+k]
    return play(r,[(i,0,e,True) for i,e in enumerate(r['events'].split('>'))],x,2,u)
pairs=[
 ('kiem','30',2,3,0,330),('dao','26',9,100,0,32),('song-dao','30',100,500,35,80),
 ('thuong','26',1,2,0,140),('cung','30',3,8,0,40),('quyen','26',15,15.01,0,1),
 ('chuong','28',90,180,90,150),('doc','30',130,131,0,130),('phu','30',2,3,0,150),
 ('chu','26',2,5,90,135),('tran','26',2,3,0,150),('trieu-hoan','04',119,120,0,95)]
for n,k,x1,x2,y1,y2 in pairs:
    assert (f(n,k,x1),f(n,k,x2))==(y1,y2)
    print(n,k,x1,x2,y1,y2)
# Specific interaction tests, no runtime or actual time scheduling.
assert f('kiem','09',1,.299)==1 and f('kiem','09',1,.30)==0
assert f('dao','30',400)+f('dao','09',800)==310
assert 300-f('song-dao','30',300)==220
assert (200-f('thuong','02',200))-f('thuong','14',150)==127.5
assert f('cung','02',9)==24 and f('cung','09',1.99)==0
assert 8000+f('quyen','02',8000)==10560
assert 480-max(f('chuong','04',480),f('chuong','30',480))==288
assert f('doc','02',12000)==65 and f('doc','26',7200)==160
assert f('phu','02',250,.5)==0 and f('phu','30',3)==150
assert f('chu','02',1,.219)==1 and f('chu','02',1,.22)==0
assert max(f('tran','02',250),f('tran','02',250))==35
assert 200+f('trieu-hoan','02',200)+f('trieu-hoan','24',200)==306
print('12 boundaries and 12 interaction/threshold checks passed')

~~~
