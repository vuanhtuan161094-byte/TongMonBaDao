import sys,pathlib,subprocess
from playwright.sync_api import sync_playwright
out=pathlib.Path(sys.argv[1])
logs=[]
with sync_playwright() as p:
    b=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage'])
    page=b.new_page(viewport={'width':1280,'height':720},accept_downloads=True)
    page.on('console',lambda m: logs.append(m.type+' '+m.text))
    page.on('pageerror',lambda e: logs.append('PAGEERROR '+str(e)))
    try:
        page.goto('http://127.0.0.1:8765/index.html',wait_until='load',timeout=120000)
        page.wait_for_function('window.jadeF01 !== undefined',timeout=120000)
        page.locator('canvas').click(position={'x':20,'y':20})
        # True live browser video, including actual Effekseer charge.
        with page.expect_download(timeout=35000) as d:
            page.evaluate("""() => {
              const r=new MediaRecorder(document.querySelector('canvas').captureStream(60),{mimeType:'video/webm;codecs=vp8'});
              const chunks=[];r.ondataavailable=e=>chunks.push(e.data);
              r.onstop=()=>{const a=document.createElement('a');a.href=URL.createObjectURL(new Blob(chunks,{type:'video/webm'}));a.download='capture.webm';a.click()};
              r.start();setTimeout(()=>r.stop(),8000);
            }""")
        raw=out/'live.webm'; d.value.save_as(str(raw))
        subprocess.run(['ffmpeg','-y','-i',str(raw),'-c:v','libx264','-pix_fmt','yuv420p',str(out/'live.mp4')],check=True)
        # Exact frame seeks for deterministic shader-only art review;
        # Effekseer is stopped during this pass and never faked.
        frames=out/'frames'; frames.mkdir(exist_ok=True)
        def seek(t,light=False):
            previous=page.evaluate('window.jadeF01.stamp')
            page.evaluate('([t,l])=>{window.jadeF01.light=l;window.jadeF01.seek=t}',[t,light])
            page.wait_for_function('(s)=>window.jadeF01.stamp>s',arg=previous,timeout=15000)
            page.evaluate('()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)))')
        for i in range(51):
            seek(i/60)
            page.locator('canvas').screenshot(path=str(frames/f'{i:03d}.png'))
        for fps,name in [(60,'1x'),(15,'025x')]:
            subprocess.run(['ffmpeg','-y','-framerate',str(fps),'-i',str(frames/'%03d.png'),'-c:v','libx264','-pix_fmt','yuv420p',str(out/(name+'.mp4'))],check=True)
        for light,name in [(False,'dark'),(True,'light')]:
            seek(0.39,light)
            page.locator('canvas').screenshot(path=str(out/(name+'.png')))
        if any('PAGEERROR ' in l or 'SCRIPT ERROR' in l or 'Parse Error' in l for l in logs): raise RuntimeError('Browser reported script error')
    finally:
        (out/'browser.log').write_text('\n'.join(logs))
        b.close()
