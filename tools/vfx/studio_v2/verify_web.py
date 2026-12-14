"""Targeted Studio smoke, optional real canvas recording and paired LOD measurement."""
import argparse
import base64
import json
import math
import shutil
import statistics
import subprocess
from pathlib import Path
from playwright.sync_api import sync_playwright

ap = argparse.ArgumentParser()
ap.add_argument('url', help='HTTP root of the local --studio export')
ap.add_argument('out',type=Path)
ap.add_argument('--samples',type=int,default=120)
ap.add_argument('--mode',choices=['measure','check','components'],required=True)
args = ap.parse_args()
out=args.out
out.mkdir(exist_ok=True,parents=True)
p=sync_playwright().start()
browser=p.chromium.launch(executable_path=shutil.which('chromium'),headless=True,
                          args=['--enable-unsafe-swiftshader','--enable-webgl'])
page=browser.new_page(viewport={'width':1440,'height':1050})
errors=[]
def log(m):
    print(m.type,m.text[:350],flush=True)
    if m.type=='error' or 'GL_INVALID' in m.text:
        errors.append(m.text)
page.on('console',log)
page.on('pageerror',lambda e:errors.append(str(e)))
page.goto(args.url.rstrip('/')+'/editor.html')
page.wait_for_function("document.querySelectorAll('#trace button').length>0")
page.click('[data-tab="1"]')
frame=page.locator('#web').element_handle().content_frame()
frame.wait_for_function('window.f01?.stamp>4')
result={'build':page.evaluate("fetch('build.json').then(r=>r.json())"),'chromium':browser.version}
def persist():
    result['errors']=errors
    (out/(args.mode+'.json')).write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
def state():
    return frame.evaluate("({...f01})")
def command(**kw):
    frame.evaluate("c=>f01.command=JSON.stringify(c)",kw)
    frame.wait_for_function('!f01.command')
    page.wait_for_timeout(170)
def settings(**kw):
    cfg=page.evaluate("""()=>({
      layers:Object.fromEntries([...document.querySelectorAll('#switches input')].map(i=>[i.id.slice(6),true])),
      scene:'mid',speed:1,count:1,zoom:1,factory:false,wire:false,bright:false,hit:true,lod:false,
      flow_speed:1.55,body_opacity:.94,edge_width:.045,taper:0,width:1,life:.182})""")
    cfg.update(kw)
    return cfg

def measure():
    result['device']=frame.evaluate("""()=>{
        const gl=document.querySelector('canvas').getContext('webgl2')
        const ext=gl.getExtension('WEBGL_debug_renderer_info')
        return [ext?gl.getParameter(ext.UNMASKED_RENDERER_WEBGL):null,gl.drawingBufferWidth,gl.drawingBufferHeight]
    }""")
    assert result['device'][1:]==[1280,720]
    rows=result['paired']=[]
    for n in [0,1,6,30,1]:
        for lod in [False,True]:
            command(settings=settings(count=n,lod=lod),time=0,play=True)
            page.wait_for_timeout(1200)
            data=frame.evaluate("""limit=>new Promise(resolve=>{
                let stamp=0,last=0,series=[]
                function collect(){
                    if(stamp!==f01.stamp){
                        const now=performance.now()
                        if(last)series.push([now-last,f01.draws,f01.objects,f01.nodes,
                            f01.memory||null,performance.memory?.usedJSHeapSize||null])
                        last=now
                        stamp=f01.stamp
                    }
                    if(series.length>=limit)resolve(series)
                    else requestAnimationFrame(collect)
                }
                requestAnimationFrame(collect)
            })""",args.samples)
            ms=sorted(r[0] for r in data)
            case=dict(count=n,lod=lod,samples=len(ms),fps=round(1000/statistics.mean(ms),2))
            for q in (50,95,99):
                case['p'+str(q)]=round(ms[math.ceil(len(ms)*q/100)-1],2)
            for i,name in enumerate(['draws','objects','nodes','static','jsHeap'],1):
                case[name]=max(r[i] for r in data if r[i] is not None) if any(r[i] for r in data) else None
            rows.append(case)
            print(case,flush=True)
            persist()

if args.mode=='measure':
    measure()

def check():
    def shot(name):
        page.wait_for_timeout(400)
        page.evaluate('scrollTo(0,0)')
        page.screenshot(path=str(out/(name+'.png')),full_page=True)
    def tab(index):
        page.click('[data-tab="'+str(index)+'"]')
    def download(selector):
        with page.expect_download() as info:
            page.click(selector)
        return json.loads(info.value.path().read_text())
    result['events']=json.loads(state()['trace'])
    assert len(json.loads(state()['sockets']))==4
    assert any(e['event_type']=='status_applied' for e in result['events'])
    tab(0)
    pilot=download('#round')
    assert pilot==json.loads(Path(__file__).with_name('pilot.json').read_text())
    page.click('#bind')
    page.click('#copy')
    page.select_option('#edit-blend','ADD')
    page.fill('#curve','[[0,1,0,0],[0.5,1,20,0.4],[1,1,0,1]]')
    page.locator('#curve').blur()
    project=download('#output')
    assert project['tracks'][-1]['keys'][1][2]==20
    shot('layers')
    page.click('#restore')
    page.click('#remove')
    page.set_input_files('#input',dict(name='tracks.json',mimeType='application/json',
                                        buffer=json.dumps(project).encode()))
    page.wait_for_function("document.querySelectorAll('#list .track').length===6")
    assert download('#output')==project
    result['roundtrip']=['pilot','tracks']
    page.click('#timeline details summary')
    page.fill('#origin','Existing Shader masks')
    page.select_option('#role','mask')
    for name in ['cols','rowsN','framesN']:
        page.fill('#'+name,'1')
    mask=page.evaluate('''async()=>Array.from(new Uint8Array(await (await fetch("shape.png")).arrayBuffer()))''')
    page.set_input_files('#asset',dict(name='shape.png',mimeType='image/png',buffer=bytes(mask)))
    page.wait_for_function("document.querySelectorAll('#edit-source option').length===2")
    assert download('#output')['sources'][1]['role']=='mask'
    result['mask']='Imported existing Sharp shape mask'
    page.set_input_files('#input',dict(name='tracks.json',mimeType='application/json',
                                        buffer=json.dumps(project).encode()))
    page.wait_for_function("document.querySelectorAll('#edit-source option').length===1")
    tab(2)
    page.click('#phases button:nth-child(3)')
    page.wait_for_function("document.getElementById('old').readyState>=2 && Math.abs(document.getElementById('old').currentTime-2.04)<0.02")
    assert page.locator('#refs details').count()==4
    page.click('#refs summary >> nth=2')
    shot('qa')
    tab(1)
    page.click('#default')
    command(play=False,time=.342)
    shot('web')
    page.check('#wire')
    page.check('#bright')
    page.evaluate("""()=>{for(const [k,v] of Object.entries({flow_speed:2,taper:.18,width:1.3,life:.15})){
        let input=document.getElementById(k);input.value=v;input.dispatchEvent(new Event('input'))
    }}""")
    page.uncheck('#layer-core')
    shot('mesh')
    assert not json.loads(state()['layers'])['core']
    page.click('#default')
    command(play=False,time=.342)
    assert json.loads(state()['layers'])['core']
    page.click('#one')
    page.wait_for_timeout(300)
    assert abs(state()['time']-.342-1/60)<.001
    result['targets']={}
    for scene in ['near','mid','far','outside','miss','moving','multi']:
        config=settings(factory=True,scene=scene,wire=True)
        command(settings=config,time=.52,play=False)
        before=state()
        assert before['contacts']==0
        command(time=.72,play=False)
        after=state()
        assert after['contacts']==(3 if scene=='multi' else 0 if scene in ['outside','miss'] else 1)
        if scene=='moving':
            assert before['foot']!=after['foot']
        result['targets'][scene]=[before['foot'],after['foot'],after['contacts']]
    page.select_option('#fixture',index=1)
    page.select_option('#scene','multi')
    page.check('#wire')
    command(play=False,time=.72)
    shot('factory')
    page.click('#default')
    result['replay']=[]
    for rate in [1,.25,1,.25]:
        command(settings=settings(speed=rate),time=0,play=True)
        page.wait_for_timeout(200)
        command(play=False,time=.73)
        snap=state()
        assert snap['history']==0
        result['replay'].append([snap['nodes'],snap['objects'],snap['history']])
    assert len(set(r[0] for r in result['replay']))==1
    start_video()
    for cfg,ms in [(settings(zoom=5),1800),(settings(zoom=5,wire=True,speed=.25),3300),
                   (settings(bright=True),1700),(settings(factory=True,scene='moving',wire=True),1800),
                   (settings(factory=True,scene='multi',speed=.25),3400),(settings(factory=True,scene='miss'),1700)]:
        command(settings=cfg,time=0,play=True)
        page.wait_for_timeout(ms)
    end_video()

def start_video():
    frame.evaluate("""()=>{
        window.parts=[]
        window.rec=new MediaRecorder(document.querySelector('canvas').captureStream(60),
          {mimeType:'video/webm;codecs=vp8',videoBitsPerSecond:12000000})
        rec.ondataavailable=e=>parts.push(e.data)
        rec.start()
    }""")

def end_video():
    data=frame.evaluate("""()=>new Promise(resolve=>{
        rec.onstop=()=>{const r=new FileReader();r.onload=()=>resolve(r.result.split(',')[1])
        r.readAsDataURL(new Blob(parts));rec.stream.getTracks().forEach(t=>t.stop())}
        rec.stop()
    })""")
    subprocess.run(['ffmpeg','-loglevel','error','-y','-i','pipe:0','-c:v','libx264','-crf','16',
                    '-pix_fmt','yuv420p','-fps_mode','vfr','-movflags','faststart',str(out/'review.mp4')],
                   input=base64.b64decode(data),check=True)

def components():
    page.select_option('#fixture',index=2)
    frame.wait_for_function('f01.live===37')
    start=state()
    result['device']=frame.evaluate("""()=>{
        const gl=document.querySelector('canvas').getContext('webgl2')
        return [gl.getParameter(gl.getExtension('WEBGL_debug_renderer_info').UNMASKED_RENDERER_WEBGL),
                gl.drawingBufferWidth,gl.drawingBufferHeight]
    }""")
    page.screenshot(path=str(out/'studio.png'),full_page=True)
    with page.expect_download() as info:
        page.click('#writeMix')
    info.value.save_as(out/'mix.json')
    page.click('#append')
    frame.wait_for_function('f01.tracks===9')
    page.set_input_files('#mixFile',out/'mix.json')
    frame.wait_for_function('f01.tracks===8')
    with page.expect_download() as info:
        page.click('#writeMix')
    assert json.loads(info.value.path().read_text())==json.loads((out/'mix.json').read_text())
    result['roundtrip']=True
    result['gates']=[]
    for scene,t,live in [('mid',.599,1),('mid',.78,37),('miss',.78,0),('outside',.78,0),('mid',2,0)]:
        page.select_option('#scene',scene)
        frame.wait_for_function('!f01.command')
        command(time=t,play=False)
        s=state()
        result['gates'].append([scene,t,s['live'],s['tracks'],s['nodes']])
        assert s['live']==live and s['trace']==start['trace'],result
    command(time=0,play=True)
    data=frame.evaluate("""limit=>new Promise(resolve=>{
        let values=[],prev=0,last=0
        function collect(){
            if(last!==f01.stamp){
                let now=performance.now()
                if(prev)values.push([now-prev,f01.nodes,f01.objects,f01.draws,f01.live])
                prev=now;last=f01.stamp
            }
            if(values.length===limit)resolve(values)
            else requestAnimationFrame(collect)
        }
        requestAnimationFrame(collect)
    })""",args.samples)
    ms=sorted(d[0] for d in data)
    result['playback']=dict(fps=round(1000/statistics.mean(ms),2),samples=len(ms),
        peak_draws=max(d[3] for d in data),nodes=sorted(set(d[1] for d in data)),
        peak_objects=max(d[2] for d in data),peak_active=max(d[4] for d in data),
        **{'p'+str(q):round(ms[math.ceil(len(ms)*q/100)-1],2) for q in (50,95,99)})
    persist()
    result['previews']=[]
    start_video()
    keys=page.locator('#part option').evaluate_all('os=>os.map(o=>o.value)')
    for key in keys:
        page.evaluate("""key=>{
          document.querySelector('#part').value=key
          document.querySelector('#solo').click()
          document.querySelector('#again').click()
        }""",key)
        frame.wait_for_function('!f01.command && f01.time>.26 && f01.live>0')
        result['previews'].append([key,state()['live']])
        frame.wait_for_function('f01.time>1.48')
    page.click('#demo')
    page.click('#again')
    page.wait_for_timeout(4200)
    page.check('#bright')
    page.select_option('#speed',index=2)
    page.click('#again')
    page.wait_for_timeout(5600)
    page.select_option('#zoom',index=1)
    command(time=.78,play=False)
    page.screenshot(path=str(out/'zoom.png'))
    page.wait_for_timeout(500)
    end_video()
    page.select_option('#fixture',index=0)
    frame.wait_for_function('!f01.command && f01.poolSize===0')
    page.wait_for_timeout(500)
    result['exit_nodes']=state()['nodes']
    assert result['exit_nodes']<=start['nodes']-start['poolSize']
    assert len(result['previews'])==len(keys)>=18
    assert state()['trace']==start['trace']

if args.mode=='components':
    components()
if args.mode=='check':
    check()
persist()
browser.close()
p.stop()
assert not errors,errors
