set -eu
outdir=${OUTDIR:-.}
mkdir -p "$outdir"
test ! -e "$outdir/JX3-R6-R7.mp4"
test "$(ls new/*.png|wc -l)" -eq 80
test "$(ls old/*.png|wc -l)" -eq 80
font=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf
bold=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
ffmpeg -loglevel error -y -i r6/TC-JX3-R6-60fps.mp4 -framerate 60 -i old/%03d.png -framerate 60 -i new/%03d.png -filter_complex "
[0:v]crop=310:288:0:32,scale=432:402,pad=432:432:0:12:color=0x514f4b,setsar=1[tc];
[1:v]hqdn3d=3:2:1:1,setsar=1[r6];
[2:v]hqdn3d=3:2:1:1,setsar=1[r7];
[tc][r6][r7]hstack=inputs=3,pad=1296:560:0:72:color=0x10191f,
drawbox=x=431:y=72:w=2:h=432:color=0x111b21:t=fill,
drawbox=x=863:y=72:w=2:h=432:color=0x111b21:t=fill,
drawtext=fontfile=$bold:text='TC SWORD    /    Nguồn':x=25:y=24:fontsize=22:fontcolor=0xe9e1d5,
drawtext=fontfile=$bold:text='R6    /    Trước sửa':x=457:y=24:fontsize=22:fontcolor=0xe9e1d5,
drawtext=fontfile=$bold:text='R7    /    Sau sửa':x=889:y=24:fontsize=22:fontcolor=0x76e0ca,
drawtext=fontfile=$font:text='JX3-R4-04     •     Kiếm Tu     /     Đòn kiếm thứ nhất':x=25:y=522:fontsize=18:fontcolor=0xb5c1cd,
drawtext=fontfile=$font:text='Khung  %{eif\\:n+1\\:d\\:2} / 80':x=1110:y=522:fontsize=18:fontcolor=white,
split=3[a][b][c];
[a]drawtext=fontfile=$bold:text='Tốc độ gốc':x=615:y=520:fontsize=19:fontcolor=0x76e0ca[a1];
[b]drawtext=fontfile=$bold:text='Xem chậm  0.25×':x=590:y=520:fontsize=19:fontcolor=0x76e0ca,setpts=4*PTS,fps=60,tpad=stop_mode=clone:stop=4,trim=end_frame=320[b1];
[c]drawtext=fontfile=$bold:text='Tốc độ gốc':x=615:y=520:fontsize=19:fontcolor=0x76e0ca[c1];
[a1][b1][c1]concat=n=3:v=1:a=0,fps=60,tpad=stop_mode=clone:stop=2,trim=end_frame=480,format=yuv420p[out]" -map '[out]' -an -preset veryfast -crf 15 -movflags +faststart "$outdir/JX3-R6-R7.mp4"
