#!/bin/bash
set -euo pipefail
out=${1:-output}
mkdir -p "$out"
ff=(ffmpeg -hide_banner -loglevel error -y)
font="drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:fontsize=21:fontcolor=white"
bar=0x0a1321
sea=0x71e3d7
enc=(-c:v libx264 -preset fast -crf 15 -pix_fmt yuv420p -movflags +faststart -an)
case "${2:-boards}" in
boards)
"${ff[@]}" -i frames/front.png -i frames/left.png -i frames/back.png -i frames/right.png -filter_complex "[0][1][2][3]hstack=inputs=4,pad=iw:ih+110:0:64:color=$bar,$font:fontsize=24:text='JX3    /    R11      •      Cơ thể thử nghiệm                                      Tư thế chuẩn      /      Khung 01':x=36:y=18,$font:fontcolor=$sea:text='01    Trước':x=180:y=h-32,$font:fontcolor=$sea:text='02    Bên trái':x=638:y=h-32,$font:fontcolor=$sea:text='03    Sau':x=1125:y=h-32,$font:fontcolor=$sea:text='04    Bên phải':x=1571:y=h-32" -frames:v 1 "$out/JX3-R11-4Goc.png"
"${ff[@]}" -i frames/align0.png -i frames/align1.png -filter_complex "[0][1]hstack,median=radius=1,pad=iw:ih+108:0:60:color=$bar,$font:text='JX3    /    Tâm xoay cánh tay trên hình học R4':x=25:y=17,$font:fontsize=19:fontcolor=0xff7970:text='Đỏ    R8-Fit':x=797:y=20,$font:fontsize=19:fontcolor=0xffc18d:text='Cam    R11':x=1007:y=20,$font:fontsize=17:text='Nhìn thẳng':x=24:y=h-32,$font:fontsize=17:text='Nhìn chéo    /    Trang phục giữ nguyên':x=629:y=h-32" -frames:v 1 "$out/JX3-R11-Vai.png"
"${ff[@]}" -i frames/r4.png -i frames/limbs190.png -i frames/joints.png -filter_complex "[0]median=radius=1[a];[1]scale=-2:860,crop=534:860[b];[a][b][2]hstack=inputs=3,pad=iw:ih+65:0:65:color=$bar,$font:text='01    R4    /    Chiếu xương':x=24:y=19,$font:text='02    Phần tay và chân tách từ R4':x=555:y=19,$font:text='03    R11    /    Tư thế mở':x=1087:y=19" -frames:v 1 "$out/JX3-R11-DoiChieu.png"
;;
film)
test -s frames/b173.png
"${ff[@]}" -framerate 24 -start_number 1 -i frames/a%d.png -framerate 24 -start_number 1 -i frames/b%d.png -filter_complex "[0][1]hstack,pad=iw:ih+92:0:50:color=$bar,$font:fontsize=19:text='JX3    /    R11       •       Chính diện':x=25:y=14,$font:fontsize=19:text='Góc chéo    /    24 fps':x=560:y=14,$font:fontsize=17:fontcolor=$sea:text='Vai và xương đòn':x=24:y=h-29:enable='lt(n,37)',$font:fontsize=17:fontcolor=$sea:text='Khuỷu tay  /  Xoay cẳng tay  /  Ngón tay':x=24:y=h-29:enable='between(n,37,71)',$font:fontsize=17:fontcolor=$sea:text='Hông  /  Gối  /  Cổ chân':x=24:y=h-29:enable='between(n,72,131)',$font:fontsize=17:fontcolor=$sea:text='Cột sống  /  Cổ  /  Đầu':x=24:y=h-29:enable='gte(n,132)',$font:fontsize=16:text='Khung  %{eif\\:n+1\\:d\\:3}  /  173':x=w-tw-24:y=h-28" "${enc[@]}" "$out/JX3-R11-ChuyenDong.mp4"
;;
detail)
test -s frames/joint133.png
"${ff[@]}" -framerate 12 -start_number 1 -i frames/joint%d.png -vf "pad=iw:ih+56:0:56:color=$bar,$font:fontsize=18:text='R11    /    Cận cảnh        ×0,5':x=20:y=15,$font:fontsize=18:fontcolor=$sea:text='Vai':x=w-tw-24:y=15:enable='lt(n,36)',$font:fontsize=18:fontcolor=$sea:text='Tay':x=w-tw-24:y=15:enable='between(n,36,72)',$font:fontsize=18:fontcolor=$sea:text='Hông và gối':x=w-tw-24:y=15:enable='gte(n,73)',fps=24" "${enc[@]}" "$out/JX3-R11-CanCanh.mp4"
;;
esac
