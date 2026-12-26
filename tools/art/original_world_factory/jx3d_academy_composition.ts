// Review-only layout derivative of pinned JX3D, not a new renderer or gameplay map.
import * as T from 'three/webgpu'
import { gate } from './gate'
import { ROAD_MASK_SIZE } from './ground'
import { buildPlaza } from './village/plaza'
import { buildVillageBuildings } from './village/buildings'
import { createSharedFoliageMaterials, FoliageBatch, makeBotanyHelpers, PALETTES } from './village/foliage-kit'
import { rng } from './masonry'

export function buildAcademy(scene:T.Scene){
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
  for(const route of [{width:7,pts:[[0,16],[0,23],[1,32],[2,52]]},{width:2.8,pts:[[-22,18],[-20,6],[-22,-11],[-24,-25]]},{width:2.8,pts:[[22,18],[22,4],[21,-12],[24,-25]]}]){
    ctx.beginPath();for(const [x,z] of route.pts)ctx.lineTo(x,z)
    for(let i=16;i>0;i--){ctx.lineWidth=route.width*i/11;ctx.strokeStyle='rgb('+Math.min(255,(17-i)*22)+',0,0)';ctx.stroke()}
  }
  const mask=new T.CanvasTexture(cv);mask.flipY=false
  const earth=new T.Mesh(new T.PlaneGeometry(200,200).rotateX(-Math.PI/2),new T.MeshStandardMaterial({map:mask}))
  earth.name='Roads';earth.position.y=-.08;earth.receiveShadow=true;add(ground,earth)
  const plazaScene=new T.Scene();buildPlaza(plazaScene)
  const plaza=plazaScene.getObjectByName('Flagstones')!
  plaza.scale.setScalar(1.24);plaza.position.set(-.8,0,.25);add(ground,plaza)
  records.push({name:'Flagstones',source:'src/village/plaza.ts',scale:1.24,position:plaza.position.toArray()})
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
    if(bounds.min.x < -23.05||bounds.max.x > 23.05||bounds.min.z < -20.05||bounds.max.z > 20.05)throw Error('Architecture outside parcel '+label+' '+JSON.stringify([bounds.min.toArray(),bounds.max.toArray()]))
    let triangles=0,vertices=0
    o.traverse(n=>{if(n instanceof T.Mesh){vertices+=n.geometry.attributes.position.count;triangles+=(n.geometry.index?.count??n.geometry.attributes.position.count)/3}})
    records.push({name:label,source:source.name,scale:k,position:group.position.toArray(),yaw,bounds:[bounds.min.toArray(),bounds.max.toArray()],vertices,triangles})
    return group
  }
  place(find('Minh Duc Thu Vien · reading hall'),'Golden scripture hall',0,-12.3,25,0)
  for(const side of [-1,1]){
    place(find('Minh Duc Thu Vien · cloister',0),'Study wing '+side+' north',side*17,-4.9,9.0,side<0?Math.PI/2:-Math.PI/2)
    place(find('Minh Duc Thu Vien · cloister',1),'Study wing '+side+' south',side*17,5.0,9.0,side<0?Math.PI/2:-Math.PI/2)
  }
  const gateScene=new T.Scene();gate(gateScene)
  const originalGate=gateScene.getObjectByName('Paifang · limestone tracery') as T.Mesh
  if(originalGate.geometry.attributes.position.count!==173176||originalGate.geometry.index?.count!==248412)throw Error('Unexpected original Paifang topology')
  place(originalGate,'Paifang original gate',0,14.0,12.6,0)
  // Original botanical generators and alpha-tested atlas; preserve their
  // three-dimensional twig/canopy layering, use compact groves at edges.
  const rand=rng(620261), bot=makeBotanyHelpers(rand)
  const timber=new FoliageBatch(),canopy=new FoliageBatch(),verge=new FoliageBatch()
  const {oak,deep,olive,maple,willow,blossom}=PALETTES
  const trees:[number,number,number,number,number[]][]=[
    [-20,-15,6.8,3.2,oak],[-22,-11,4.3,2.0,olive],[-19,-18,5.4,2.5,deep],
    [19,-15,6.2,3.0,deep],[22,-18,4.4,2.1,maple],[21,-10,4.0,1.9,willow],
    [-21,12,4.5,2.1,maple],[-21,16,3.6,1.6,olive],[20,11,3.2,1.5,blossom],[21,17,4.0,1.8,maple],
    [-28,-19,8.1,3.9,oak],[-26,-14,5.7,2.7,deep],[-29,-5,6.4,3.2,willow],[-28,1,4.8,2.4,olive],
    [27,-23,7.2,3.4,oak],[25,-20,4.4,2.1,deep],[28,-13,6.0,2.8,willow],[27,-5,4.9,2.3,olive],
    [-11,-26,8.0,3.8,oak],[-6,-27,6.4,3.0,deep],[3,-27,7.2,3.3,oak],[10,-27,5.3,2.6,maple],
    [-29,18,6.2,3.0,willow],[-25,23,4.2,2.0,deep],[27,21,4.5,2.1,olive],[30,14,5.8,2.7,oak]]
  for(const [x,z,h,spread,palette] of trees){
    bot.addTree(timber,canopy,x,z,h,spread,palette,1,-.08,palette===blossom)
    for(let i=0;i<9;i++){
      const a=rand()*Math.PI*2,dist=1+rand()*2.1
      const bx=x+Math.cos(a)*dist,bz=z+Math.sin(a)*dist
      if(Math.abs(bx)<18&&Math.abs(bz)<19)continue
      bot.addBush(verge,new T.Vector3(bx,-.08,bz),.35+rand()*.8,rand()>.4?deep:olive,rand()<.16?11:0)
    }
  }
  for(const side of [-1,1])for(let i=0;i<23;i++){
    const z=-18+i*1.6+(rand()-.5)*.6
    bot.addBush(verge,new T.Vector3(side*(21.0+rand()*.9),-.08,z),.28+rand()*.55,rand()>.5?olive:deep,rand()<.25?11:0)
  }
  for(const [batch,mat,name] of [[timber,mats.bark,'Academy source timber'],[canopy,mats.canopy,'Academy source canopy'],[verge,mats.verge,'Academy source verge']] as const){
    if(!batch.empty())add(foliage,batch.mesh(mat,name))
  }
  scene.updateMatrixWorld(true)
  return {ground,architecture,foliage,records,treeCount:trees.length,setTime:mats.setTime,
    parcel:[-23,-20,23,20],scope:'46x40 architecture parcel; context trees outside parcel are art-only; no original village, NPCs, or canonical map'}
}
