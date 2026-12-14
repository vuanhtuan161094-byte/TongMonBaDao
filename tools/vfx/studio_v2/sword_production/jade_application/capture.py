import sys, pathlib, subprocess
from playwright.sync_api import sync_playwright
out=pathlib.Path(sys.argv[1])
logs=[]
with sync_playwright() as p:
    b=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage'])
    page=b.new_page(viewport={'width':1280,'height':720},accept_downloads=True)
    page.on('console',lambda m: logs.append(m.type+' '+m.text))
    page.on('pageerror',lambda e: logs.append('PAGEERROR '+str(e)))
    page.goto('http://127.0.0.1:8765/index.html',wait_until='load',timeout=120000)
    for _ in range(120):
        if any('JADE F01 CANDIDATE READY' in l for l in logs): break
        page.wait_for_timeout(1000)
    else:
        (out/'browser.log').write_text('\n'.join(logs))
        raise RuntimeError('Godot scene did not announce ready')
    page.locator('canvas').click(position={'x':20,'y':20})
    for mode,key in [('1x','1'),('025x','3')]:
        page.keyboard.press(key)
        page.wait_for_timeout(400)
        with page.expect_download(timeout=35000) as d:
            page.evaluate("""() => {
              const c=document.querySelector('canvas');
              const r=new MediaRecorder(c.captureStream(60),{mimeType:'video/webm;codecs=vp8'});
              const chunks=[];r.ondataavailable=e=>chunks.push(e.data);
              r.onstop=()=>{const a=document.createElement('a');a.href=URL.createObjectURL(new Blob(chunks,{type:'video/webm'}));a.download='capture.webm';a.click()};
              r.start();setTimeout(()=>r.stop(),10000);
            }""")
        raw=out/(mode+'.webm')
        d.value.save_as(str(raw))
        subprocess.run(['ffmpeg','-y','-i',str(raw),'-c:v','libx264','-pix_fmt','yuv420p',str(out/(mode+'.mp4'))],check=True)
    page.keyboard.press('3')
    page.wait_for_timeout(1250)
    page.screenshot(path=str(out/'dark.png'))
    page.keyboard.press('B')
    page.keyboard.press('3')
    page.wait_for_timeout(1250)
    page.screenshot(path=str(out/'light.png'))
    (out/'browser.log').write_text('\n'.join(logs))
    b.close()
    if any('PAGEERROR ' in l or 'SCRIPT ERROR' in l or 'Parse Error' in l for l in logs): raise RuntimeError('Browser reported script error')
