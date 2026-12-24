#!/bin/bash
set -euo pipefail
out=${1:-/mnt/data}
mkdir -p "$out"
ff=(ffmpeg -hide_banner -loglevel error -y)
font="drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:fontsize=18:fontcolor=white"
v=(-c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart -an)
"${ff[@]}" -framerate 8 -i frames/raw%d.png -vf "median=radius=1,pad=iw:ih+48:0:48:color=0x111b2b,$font:text='FBX   /   5 mesh tĩnh     •     Camera xoay 360°':x=(w-tw)/2:y=14,fps=24" "${v[@]}" "$out/JX3-R9-FBX.mp4"
"${ff[@]}" -framerate 5 -i frames/front%d.png -framerate 5 -i frames/quarter%d.png -filter_complex "[0][1]hstack,median=radius=1,pad=iw:ih+56:0:56:color=0x101b2b,$font:text='R8-Fit    /    Nâng tay 0 – 45°':x=22:y=18,$font:text='Góc chéo    /    Giữ yên xương đòn':x=562:y=18,split[a][b];[b]reverse[c];[a][c]concat=n=2:v=1:a=0,tpad=start_mode=clone:start_duration=0.6:stop_mode=clone:stop_duration=0.6,fps=30" "${v[@]}" "$out/JX3-R9-Vai.mp4"
"${ff[@]}" -i frames/frontRig.png -i frames/quarterRig.png -i frames/front12.png -i frames/quarter12.png -filter_complex "[0][1]hstack,median=radius=1,pad=iw:ih+54:0:54:color=0x101b2b,$font:text='01   /   R8-Fit     •     Chấm đỏ là tâm xoay cánh tay':x=20:y=17,$font:text='Góc chéo':x=560:y=17[a];[2][3]hstack,median=radius=1,pad=iw:ih+54:0:54:color=0x101b2b,$font:text='02   /   Nâng 45°     •     Cánh tay tách khỏi áo':x=20:y=17,$font:text='Cùng góc chéo':x=560:y=17[b];[a][b]vstack" -frames:v 1 "$out/JX3-R9-Vai.png"
"${ff[@]}" -i frames/frontRig.png -i frames/quarterRig.png -i frames/backRig.png -i frames/sideRig.png -filter_complex "[0][1]hstack,median=radius=1,pad=iw:ih+54:0:54:color=0x101b2b,$font:text='R8-Fit   /   Trước     •     Tâm xoay màu đỏ':x=20:y=17,$font:text='Chéo':x=560:y=17[a];[2][3]hstack,median=radius=1,pad=iw:ih+54:0:54:color=0x101b2b,$font:text='Sau':x=20:y=17,$font:text='Nghiêng':x=560:y=17[b];[a][b]vstack" -frames:v 1 "$out/JX3-R9-4Goc.png"
test -s frames/on39.png
"${ff[@]}" -framerate 7 -i frames/off%d.png -framerate 7 -i frames/on%d.png -filter_complex "[0][1]hstack,median=radius=1,pad=iw:ih+90:0:54:color=0x101b2b,$font:text='R8   /   Tắt hiệu chỉnh tà áo':x=20:y=17,$font:text='R8   /   Bật hiệu chỉnh tà áo':x=468:y=17,$font:fontsize=15:text='Cùng đòn kiếm    •    40 khung lẻ từ 1 đến 79    •    Phát chậm':x=(w-tw)/2:y=h-26,fps=28" "${v[@]}" "$out/JX3-R9-TaAo.mp4"
