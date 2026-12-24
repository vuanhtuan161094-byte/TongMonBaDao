set -eu
out=${OUTDIR:-.}
font=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
f(){ ffmpeg -hide_banner -loglevel error -nostdin -n -filter_complex_threads 3 "$@"; }
mkdir -p seq
for type in front back left right head leg;do
 folder=angles;step=2
 if [ "$type" = head ] || [ "$type" = leg ]; then folder=close;step=4;fi
 i=1;for n in $(seq 1 $step 80);do ln -sf "../$folder/$type$(printf '%03d' $n).png" "seq/$type$i.png";i=$((i+1));done
done
f -framerate 30 -i seq/front%d.png -framerate 30 -i seq/back%d.png -framerate 30 -i seq/left%d.png -framerate 30 -i seq/right%d.png -filter_complex "
[0:v][1:v][2:v][3:v]xstack=inputs=4:layout=0_0|384_0|0_384|384_384,hqdn3d=5:4:1:1,pad=768:832:0:64:color=0x0e1820,
drawbox=x=383:w=2:h=768:y=64:color=0x16202a:t=fill,drawbox=x=0:y=447:w=768:h=2:color=0x16202a:t=fill,
drawtext=fontfile=$font:text='JX3   /   R8      •      Bốn góc máy':x=18:y=20:fontsize=21:fontcolor=0x8fe8db,
drawtext=fontfile=$font:text='Trước':x=14:y=78:fontsize=16:fontcolor=white,
drawtext=fontfile=$font:text='Sau':x=398:y=78:fontsize=16:fontcolor=white,
drawtext=fontfile=$font:text='Từ −X':x=14:y=462:fontsize=16:fontcolor=white,
drawtext=fontfile=$font:text='Từ +X':x=398:y=462:fontsize=16:fontcolor=white,split[a][b];
[a]drawtext=fontfile=$font:text='1×':x=690:y=20:fontsize=22:fontcolor=white[v1];
[b]drawtext=fontfile=$font:text='0.25×':x=668:y=20:fontsize=22:fontcolor=white,setpts=4*PTS,fps=30,tpad=stop_mode=clone:stop=4,trim=end_frame=160[v2];
[v1][v2]concat=n=2:v=1:a=0,fps=30,tpad=stop_mode=clone:stop=2,trim=end_frame=200,format=yuv420p[v]" -map '[v]' -crf 15 -preset veryfast -movflags +faststart "$out/JX3-R8-4Goc.mp4"
f -framerate 15 -i seq/head%d.png -framerate 15 -i seq/leg%d.png -i close/palm025.png -i close/palm2045.png -i close/fist052.png -filter_complex "
[0:v][1:v]hstack,hqdn3d=5:4:1:1,pad=768:448:0:64:color=0x0e1820,
drawtext=fontfile=$font:text='Tóc và khuyên tai':x=18:y=22:fontsize=19:fontcolor=0x85e3cf,
drawtext=fontfile=$font:text='Tà áo và chân      /      0.25×':x=402:y=22:fontsize=19:fontcolor=white,setpts=4*PTS,fps=30,tpad=stop_mode=clone:stop=8,trim=end_frame=160,setsar=1[vid];
[2:v][3:v]hstack,pad=768:448:0:64:color=0x0e1820,drawtext=fontfile=$font:text='Bàn tay phải    /    Khung 25':x=18:y=22:fontsize=18:fontcolor=0x85e3cf,drawtext=fontfile=$font:text='Khung 45':x=402:y=22:fontsize=18:fontcolor=white,loop=loop=89:size=1:start=0,setpts=N/(30*TB),fps=30,setsar=1[hand];
[4:v]scale=448:448,pad=768:448:320:0:color=0x0e1820,drawtext=fontfile=$font:text='Cổ tay và vòng tay':x=20:y=183:fontsize=22:fontcolor=0x85e3cf,drawtext=fontfile=$font:text='Khung 52':x=20:y=222:fontsize=18:fontcolor=white,loop=loop=59:size=1:start=0,setpts=N/(30*TB),fps=30,setsar=1[end];
[hand][vid][end]concat=n=3:v=1:a=0,format=yuv420p[v]" -map '[v]' -r 30 -crf 15 -preset veryfast -movflags +faststart "$out/JX3-R8-CanCanh.mp4"
