import csv, json, re
sects=json.load(open('sections.json'))
notes={
 'clavicle':'Cần kiểm tra lại điểm đặt và phối hợp vai. Chỉ tác động một phần mẫu áo vai.',
 'upper_arm':'Không đạt. Nâng 45° làm tay rời áo. Chưa có tâm khớp gốc.',
 'forearm':'Kiểm tra khuỷu trái trước khi chuyển động. Cần kiểm tra thêm khi gập.',
 'hand':'Cần kiểm tra nếp cổ tay và trang sức. Tay trái thiếu xương ngón.',
 'thigh':'Mẫu chân không tới mặt cắt hông. Chưa xác định tâm hông.',
 'shin':'Có mặt cắt gối. Cần kiểm tra khi gập sâu.',
 'foot':'Mặt cắt qua giày. Ưu tiên kiểm tra cổ chân trái.',
 'toe':'Mặt cắt ngang đi qua bàn chân. Không dùng tâm lát cắt để suy ra khớp ngón.',
 'skirt':'Điều khiển cũ. Tác động rất ít hoặc không có trong bản thử.',
 'hem':'Không tác động lưới trong bản thử. Phân biệt với shape key Hem của bản đánh kiếm.',
 'panel':'Điều khiển tà áo tự tạo. Chưa có vật lý gốc.',
 'edge':'Điều khiển mép áo tự tạo. Chưa có vật lý gốc.',
 'hilt':'Điểm gắn. Bản thử không có kiếm cầm để xác nhận tiếp xúc.',
 'weapon_back':'Có tác động lên vật đeo lưng. Chưa xác nhận vị trí gốc.',
 'root':'Gốc điều khiển, không phải khớp cơ thể.',
 'neck':'Cần xác nhận điểm nối cổ khi cúi và xoay.',
 'pelvis':'Chưa xác định được tâm hông bên dưới áo.',
 'chest':'Phần lớn mẫu vai đi theo thân. Cần tách ảnh hưởng áo và cánh tay.',
}
with open('joints.csv',encoding='utf-8-sig') as src,open('JX3-R9-50Xuong.csv','w',encoding='utf-8-sig',newline='') as dst:
 w=csv.writer(dst)
 w.writerow(['Xương R8-Fit','Xương cha','Đánh giá','Tâm X mm','Tâm Y mm','Tâm Z mm','Đuôi X mm','Đuôi Y mm','Đuôi Z mm','Dài mm','Đỉnh có trọng số trực tiếp','Đỉnh dịch trên 0.1 mm kể cả xương con','Đỉnh vai phải dịch','Đỉnh vai trái dịch','Đỉnh tay phải dịch','Đỉnh tay trái dịch','Đỉnh chân phải dịch','Đỉnh chân trái dịch','Số giao điểm mặt cắt','Khoảng cách tới tâm hộp mặt cắt XY (mm), không phải sai số giải phẫu'])
 for row in csv.DictReader(src):
  n=row['bone'];tag=n.split('.')[0];sec=sects.get(n,{})
  note=notes.get(tag,'Có phản ứng khi xoay. Chưa có xương gốc để xác nhận vị trí.')
  if re.search(r'\d',tag):note='Ngón tay phải có phản ứng. Chưa xác nhận vị trí và tiếp xúc cán kiếm.'
  w.writerow([n,row['parent'],note]+[row[i] for i in ['head_x_mm','head_y_mm','head_z_mm','tail_x_mm','tail_y_mm','tail_z_mm','length_mm','direct_weight_vertices','moved_including_children','R_cap','L_cap','R_arm','L_arm','R_leg','L_leg']]+[sec.get('crossings',''),sec.get('offset_mm','') if tag!='toe' else ''])
