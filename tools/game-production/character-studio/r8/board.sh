set -eu
out=${OUTDIR:-.}
font=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
ffmpeg -v error -n -i joints/front.png -i joints/side.png -i joints/back.png -i joints/oblique.png -filter_complex "
[0:v][1:v][2:v][3:v]hstack=inputs=4,pad=1680:1020:0:74:color=0x10191f,
drawtext=fontfile=$font:text='01     Trước':x=28:y=22:fontsize=26:fontcolor=white,
drawtext=fontfile=$font:text='02     Bên':x=448:y=22:fontsize=26:fontcolor=white,
drawtext=fontfile=$font:text='03     Sau':x=868:y=22:fontsize=26:fontcolor=white,
drawtext=fontfile=$font:text='04     Góc chéo   /   R8 Fit':x=1288:y=22:fontsize=26:fontcolor=white,
drawtext=fontfile=$font:text='●   Khớp điều khiển R7 lệch trên 10 mm':x=25:y=960:fontsize=22:fontcolor=0xff8272,
drawtext=fontfile=$font:text='●   R8 Fit   /   Mốc theo bề mặt':x=623:y=960:fontsize=22:fontcolor=0x50efca,
drawtext=fontfile=$font:text='●   R8 Fit   /   Mốc cần xác minh':x=1150:y=960:fontsize=22:fontcolor=0xffc467" -frames:v 1 "$out/JX3-R8-Xuong.png"
ffmpeg -v error -n -framerate 1 -i joints/bend%d.png -framerate 1 -i joints/isolated%d.png -filter_complex "
[1:v]scale=352:560,setsar=1[i];[0:v]setsar=1[j];[j][i]hstack,pad=752:640:0:80:color=0x10191f,
drawtext=fontfile=$font:text='R8 FIT      /      Kiểm tra gập từng khớp':x=22:y=12:fontsize=20:fontcolor=0x8defca,
drawtext=fontfile=$font:text='Tư thế nghỉ':enable='eq(n,0)':x=22:y=44:fontsize=18:fontcolor=white,
drawtext=fontfile=$font:text='Khuỷu trái':enable='eq(n,1)':x=22:y=44:fontsize=18:fontcolor=white,
drawtext=fontfile=$font:text='Khuỷu phải':enable='eq(n,2)':x=22:y=44:fontsize=18:fontcolor=white,
drawtext=fontfile=$font:text='Gối trái':enable='eq(n,3)':x=22:y=44:fontsize=18:fontcolor=white,
drawtext=fontfile=$font:text='Gối phải':enable='eq(n,4)':x=22:y=44:fontsize=18:fontcolor=white,
drawtext=fontfile=$font:text='Cổ tay trái':enable='eq(n,5)':x=22:y=44:fontsize=18:fontcolor=white,
drawtext=fontfile=$font:text='Cổ tay phải':enable='eq(n,6)':x=22:y=44:fontsize=18:fontcolor=white,
drawtext=fontfile=$font:text='Cổ chân trái':enable='eq(n,7)':x=22:y=44:fontsize=18:fontcolor=white,
drawtext=fontfile=$font:text='Cổ chân phải':enable='eq(n,8)':x=22:y=44:fontsize=18:fontcolor=white,
drawtext=fontfile=$font:text='Vùng da theo mặt nạ UV':x=424:y=44:fontsize=17:fontcolor=white,fps=24,format=yuv420p" -crf 14 -preset veryfast -movflags +faststart "$out/JX3-R8-GapKhop.mp4"
