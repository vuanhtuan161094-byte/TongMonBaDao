// Review-only layout derivative of pinned JX3D, not a new renderer or gameplay map.
import * as T from 'three/webgpu'
import { gate } from './gate'
import { ROAD_MASK_SIZE } from './ground'
import { buildPlaza } from './village/plaza'
import { buildVillageBuildings } from './village/buildings'
import { createSharedFoliageMaterials, FoliageBatch, makeBotanyHelpers, PALETTES } from './village/foliage-kit'
import { Masonry, rng, shade } from './masonry'
import { jar, cart, woodpile, fence } from './village/fixtures'

const sizes={alchemy_hall:[60,52],forge:[64,54],cultivation:[60,52],spirit_field:[66,54],linh_forest:[66,60],mine:[68,58],warehouse:[62,50],formation_study:[46,40]} as const
export function buildFacility(scene:T.Scene,key:keyof typeof sizes){
  if(!sizes[key])throw Error('Unknown direct facility '+key)
  const [W,H]=sizes[key],hw=W/2,hh=H/2
  const viewWidth=Math.max((W+H)*.80,H*1.12*1280/720)
  const field=key==='spirit_field',forest=key==='linh_forest',mine=key==='mine'
  const openLand=field||forest||mine
  const recordsFeatures:string[]=[]
  const ground:T.Object3D[]=[],architecture:T.Object3D[]=[],foliage:T.Object3D[]=[]
  const records:any[]=[]
  const add=(list:T.Object3D[],o:T.Object3D)=>{scene.add(o);list.push(o)}
  // Same original world-space Roads shader and minerals; new site-only mask,
  // one continuous plane instead of the Blender repeated raster panels.
  const cv=document.createElement('canvas');cv.width=cv.height=4096
  const ctx=cv.getContext('2d')!
  ctx.fillStyle='#000';ctx.fillRect(0,0,4096,4096)
  ctx.scale(4096/ROAD_MASK_SIZE,4096/ROAD_MASK_SIZE)
  ctx.translate(ROAD_MASK_SIZE/2,ROAD_MASK_SIZE/2)
  ctx.lineJoin=ctx.lineCap='round';ctx.globalCompositeOperation='lighten'
  for(const route of [{width:7,pts:[[0,0],[0,hh],[1,hh+10],[2,hh+24]]},{width:2.8,pts:[[-hw+3,hh],[-hw+3,0],[-hw+3,-hh]]},{width:2.8,pts:[[hw-3,hh],[hw-3,0],[hw-3,-hh]]}]){
    ctx.beginPath();for(const [x,z] of route.pts)ctx.lineTo(x,z)
    for(let i=16;i>0;i--){ctx.lineWidth=route.width*i/11;ctx.strokeStyle='rgb('+Math.min(255,(17-i)*22)+',0,0)';ctx.stroke()}
  }
  if(field){ctx.fillStyle='rgb(0,0,235)';for(const side of [-1,1])for(const z of [-9,7])ctx.fillRect(side<0?-24:5,z-6,19,12)}
  const mask=new T.CanvasTexture(cv);mask.flipY=false
  const earth=new T.Mesh(new T.PlaneGeometry(200,200).rotateX(-Math.PI/2),new T.MeshStandardMaterial({map:mask}))
  earth.name='Roads';earth.position.y=-.08;earth.receiveShadow=true;add(ground,earth)
  if(!openLand){
  const plazaScene=new T.Scene();buildPlaza(plazaScene)
  const plaza=plazaScene.getObjectByName('Flagstones')!
  const scale=key==='formation_study'?1.24:1.48
  plaza.scale.setScalar(scale);plaza.position.set(-.8,0,.25);add(ground,plaza)
  records.push({name:'Flagstones',source:'src/village/plaza.ts',scale,position:plaza.position.toArray()})
  }
  // Use original authored meshes from the actual academy generator, not
  // the Blender conversions. Only the selected components enter this scene.
  const mats=createSharedFoliageMaterials()
  const library=buildVillageBuildings(mats)
  const find=(name:string,i=0)=>{
    const a=library.root.children.filter(o=>o.name===name)
    if(!a[i])throw Error('Missing source component '+name+' '+i)
    return a[i]
  }
  function place(source:T.Object3D,label:string,x:number,z:number,width:number,yaw:number,y=.01){
    const o=source.clone(true)
    o.position.set(0,0,0);o.rotation.set(0,0,0);o.scale.setScalar(1);o.updateMatrixWorld(true)
    const b=new T.Box3().setFromObject(o);const size=b.getSize(new T.Vector3())
    const center=b.getCenter(new T.Vector3());center.y=b.min.y
    const k=width/size.x
    const group=new T.Group();group.name=label;group.add(o)
    o.position.copy(center).negate()
    group.scale.setScalar(k);group.rotation.y=yaw;group.position.set(x,y,z)
    add(architecture,group);group.updateMatrixWorld(true)
    const bounds=new T.Box3().setFromObject(group)
    if(bounds.min.x < -hw-.05||bounds.max.x > hw+.05||bounds.min.z < -hh-.05||bounds.max.z > hh+.05)throw Error('Architecture outside parcel '+label+' '+JSON.stringify([bounds.min.toArray(),bounds.max.toArray()]))
    let triangles=0,vertices=0
    o.traverse(n=>{if(n instanceof T.Mesh){vertices+=n.geometry.attributes.position.count;triangles+=(n.geometry.index?.count??n.geometry.attributes.position.count)/3}})
    records.push({name:label,source:source.name,scale:k,position:group.position.toArray(),yaw,bounds:[bounds.min.toArray(),bounds.max.toArray()],vertices,triangles})
    return group
  }

  const hall='Minh Duc Thu Vien · reading hall',cloister='Minh Duc Thu Vien · cloister'
  const shop='Cartwright · workshop',barn='Cartwright · open barn',store='Storehouse behind market'
  const stoneHouse='Stone cottage · wheel and kiln chimney',timberHall='Western court · old timber hall'
  const P=(name:string,label:string,x:number,z:number,width:number,yaw=0,i=0)=>place(find(name,i),label,x,z,width,yaw)
  const rr=rng(20261226+key.split('').reduce((a,b)=>a+b.charCodeAt(0),0))
  // Site-specific masonry is a new arrangement of original source craft,
  // not a claim that JX3D contains canonical TMB profession assets.
  const props=new Masonry()
  const slate=0x948b7c,bronze=0x596a55,wood=0x795639
  function ring(x:number,z:number,r:number,radialWidth:number,y:number,color:number,n=48){
    for(let i=0;i<n;i++){
      const a=i*2*Math.PI/n,b=(i+1)*2*Math.PI/n
      const pt=(t:number,rr:number):[number,number,number]=>[x+Math.cos(t)*rr,y,z+Math.sin(t)*rr]
      props.quad(pt(a,r),pt(b,r),pt(b,r-radialWidth),pt(a,r-radialWidth),color)
    }
  }
  function dais(x:number,z:number,r:number){
    for(let i=0;i<16;i++){
      const a=i*Math.PI/8,b=(i+1)*Math.PI/8
      props.quad([x,.13,z],[x+Math.cos(a)*r,.13,z+Math.sin(a)*r],[x+Math.cos(b)*r,.13,z+Math.sin(b)*r],[x,.13,z],shade(slate,.85+rr()*.15))
    }
    ring(x,z,r,.24,.14,0xb5a789)
  }
  switch(key){
    case 'alchemy_hall':
      P(hall,'Alchemy scripture hall',0,-16,25)
      for(const side of [-1,1])P(cloister,'Covered elixir preparation '+side,side*18,-1,12,side<0?Math.PI/2:-Math.PI/2)
      dais(0,-1,5.4);jar(props,0,.13,-1,5.1,bronze)
      for(const side of [-1,1])for(const z of [-6,5]){dais(side*8,z,2);jar(props,side*8,.13,z,2.2,side<0?0x746049:bronze)}
      recordsFeatures.push('central bronze elixir vessel and four secondary vessels','wide alchemy court and covered preparation wings');break
    case 'forge':
      P(shop,'Long open smithy',0,-17,28)
      P(stoneHouse,'Kiln and chimney wing',-21,-2,12,Math.PI/2)
      P(barn,'Covered timber supply',20,-6,13,-Math.PI/2)
      for(const side of [-1,1]){woodpile(props,side*12,4,rr);cart(props,side*17,13)}
      // Open dark fire mouths with stepped refractory surrounds.
      for(const x of [-5,5]){
        props.slab(x,.18,-4,5,.36,4,0x77716a)
        props.slab(x,.9,-5.3,4.4,1.2,1.4,0x854e36)
        for(const sign of [-1,1])props.slab(x+sign*1.65,1.25,-3.9,.8,1.7,1.0,0x8c6045)
        props.slab(x,2.3,-4,4.2,.42,1.5,0x986749)
        props.slab(x,.43,-3.6,2.3,.18,1.7,0x30231d)
      }
      recordsFeatures.push('original kiln chimney and open workshop','paired hearths, carts and fuel stacks');break
    case 'cultivation':
      P(hall,'Quiet cultivation hall',0,-16,24)
      for(const side of [-1,1])P(timberHall,'Meditation pavilion '+side,side*20,-9,10,side<0?Math.PI/2:-Math.PI/2)
      dais(0,-1,5.1);ring(0,-1,4.3,.12,.15,0x7d977c)
      for(let i=0;i<6;i++){const a=i*Math.PI/3;dais(10*Math.cos(a),-1+10*Math.sin(a),2.6)}
      recordsFeatures.push('six meditation platforms around broad central dais','quiet shaded hall and pavilions');break
    case 'warehouse':
      P(store,'Rear receiving store',0,-16,24)
      for(const side of [-1,1]){
        P(barn,'Covered loading shed '+side,side*19,-4,13,side<0?Math.PI/2:-Math.PI/2)
        P(store,'Side store '+side,side*18,10,11,side<0?Math.PI/2:-Math.PI/2)
        cart(props,side*9,4);woodpile(props,side*11,-8,rr)
        for(let i=0;i<3;i++)jar(props,side*12,.03,-4+i*1.6,1.1,0x94734c)
      }
      recordsFeatures.push('four side storage/receiving structures and rear store','loading court, carts and stacked goods');break
    case 'formation_study':
      P(hall,'Formation research hall',0,-13.5,20)
      dais(0,0,8.7)
      for(const r of [8.1,6.2,3.9])ring(0,0,r,.18,.15,0x9aa783)
      for(let i=0;i<8;i++){
        const a=i*Math.PI/4,b=a+Math.PI/2,x=Math.cos(a)*6.9,z=Math.sin(a)*6.9
        props.quad([x+Math.cos(b)*.65,.16,z+Math.sin(b)*.65],[Math.cos(a)*2,.16,Math.sin(a)*2],[x-Math.cos(b)*.65,.16,z-Math.sin(b)*.65],[Math.cos(a)*7.7,.16,Math.sin(a)*7.7],0x667d6b)
        props.stone(Math.cos(a)*10,0.2,Math.sin(a)*10,1.2,1.2,1.2,0x948c74,true,a)
      }
      recordsFeatures.push('large grounded eight-direction stone inlay','eight perimeter marker stones and study hall; no live spell');break
    case 'spirit_field':
      P('Well keeper’s cottage','Herbalist field shelter',-17,-20,10)
      P('Lined well and windlass','Irrigation well',15,-20,5)
      for(const side of [-1,1]){
        fence(props,[[side*26,-16],[side*26,15],[side*5,15]],rr)
        cart(props,side*15,21)
      }
      recordsFeatures.push('four cultivated planting beds and central access','original well, cottage, carts and fence');break
    case 'linh_forest':
      P(barn,'Forest covered timber depot',-18,18,12,Math.PI/2)
      P('Well keeper’s cottage','Forester shelter',18,18,11,-Math.PI/2)
      for(const side of [-1,1]){cart(props,side*10,19);for(let i=0;i<3;i++)woodpile(props,side*(14+i*3),12,rr)}
      recordsFeatures.push('dense managed grove, clear central logging aisle','original depot, timber piles and haul carts');break
    case 'mine':
      P(stoneHouse,'Miner stone works',-22,13,12,Math.PI/2)
      P(shop,'Ore sorting workshop',22,12,12,-Math.PI/2)
      for(const side of [-1,1]){cart(props,side*9,13);for(let i=0;i<5;i++)props.stone(side*(10+i*1.4),.1,5+i*.65,1.6,.8,1.3,shade(0x6d7371,.7+rr()*.5),true,rr()*3)}
      recordsFeatures.push('open quarry and sorting court, rocky extraction face','stone works and transport carts; no new mine entrance or terrain authority');break
  }
  if(!openLand){
    const gs=new T.Scene();gate(gs);const g=gs.getObjectByName('Paifang · limestone tracery') as T.Mesh
    if(g.geometry.attributes.position.count!==173176||g.geometry.index?.count!==248412)throw Error('Original gate topology mismatch')
    place(g,'Paifang original gate',0,hh-6.3, key==='formation_study'?11:13,0)
  }
  const propMesh=props.build(scene,'Facility source-crafted functional details',true,.86)
  architecture.push(propMesh)
  records.push({name:propMesh.name,source:'original Masonry/fixtures; new functional arrangement',vertices:propMesh.geometry.attributes.position.count,triangles:propMesh.geometry.index!.count/3})
  const rand=rng(620261+key.length*41),bot=makeBotanyHelpers(rand)
  const timber=new FoliageBatch(),canopy=new FoliageBatch(),verge=new FoliageBatch()
  const {oak,deep,olive,maple,willow,blossom}=PALETTES
  let count=0
  function tree(x:number,z:number,h:number,spread:number,palette:number[]){
    bot.addTree(timber,canopy,x,z,h,spread,palette,1,-.08,palette===blossom);count++
    for(let i=0;i<7;i++){
      const a=rand()*Math.PI*2,dist=1+rand()*2
      const bx=x+Math.cos(a)*dist,bz=z+Math.sin(a)*dist
      if(!openLand&&Math.abs(bx)<hw-6&&Math.abs(bz)<hh-3)continue
      bot.addBush(verge,new T.Vector3(bx,-.08,bz),.3+rand()*.7,deep,rand()<.13?11:0)
    }
  }
  const palettes=[oak,deep,olive,maple,willow,oak,deep,blossom]
  for(const side of [-1,1]){
    for(let i=0;i<8;i++)tree(side*(hw+2+rand()*4),-hh+i*hh*2/7,3.6+rand()*3.7,1.7+rand()*1.8,palettes[(i+(side+1)*2)%palettes.length])
    for(let i=0;i<4;i++)tree(side*(6+i*(hw-7)/4),-hh-4-rand()*3,5+rand()*3,2.4+rand()*1.2,palettes[i])
  }
  if(field){
    for(const side of [-1,1])for(const zc of [-9,7])for(let row=0;row<6;row++)for(let col=0;col<8;col++)
      bot.addBush(verge,new T.Vector3(side*(6+col*2.25),-.08,zc-5+row*1.8),.45+rand()*.28,row%2?olive:oak,row%3===0?11:0)
  }else if(forest){
    for(const side of [-1,1])for(let i=0;i<12;i++){const x=side*(9+(i%3)*7+rand()*1.8),z=-22+Math.floor(i/3)*9+rand()*2;tree(x,z,5+rand()*3.3,2.6+rand()*1.3,palettes[i%5])}
  }else if(mine){
    for(let i=0;i<15;i++){
      const x=-26+i*3.6,z=-18+Math.sin(i*.8)*2
      bot.addRock(timber,new T.Vector3(x,-.08,z),3.5+rand()*2.6,5+rand()*3.5,3.2+rand()*2.1)
      bot.addRock(timber,new T.Vector3(x,-.08,z+4),2.1+rand()*1.7,1.4+rand()*1.7,2.0+rand()*1.2)
    }
  }
  for(const [batch,mat,name] of [[timber,mats.bark,'Facility source timber and rocks'],[canopy,mats.canopy,'Facility source canopy'],[verge,mats.verge,'Facility source verge']] as const){
    if(!batch.empty())add(foliage,batch.mesh(mat,name))
  }
  scene.updateMatrixWorld(true)
  return {key,ground,architecture,foliage,records,features:recordsFeatures,treeCount:count,setTime:mats.setTime,viewWidth,
    parcel:[-hw,-hh,hw,hh],scope:'Review-only independent parcel; source architecture and botanical craft; outer context art only; no new capacity, route, placement or gameplay'}
}
