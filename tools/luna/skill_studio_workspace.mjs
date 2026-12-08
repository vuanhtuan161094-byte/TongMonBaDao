// Derived design navigation and read-only context packet. No game/Save/CI writes.
export function enrichWorkspace(out,data,pins,ref,cats){
 const D="docs/design/skill_studio/",I=out.index,R=JSON.parse(data[I.register]),H=JSON.parse(data[I.handoff]),F=R.pending_systems_review.final_shared_contract,T=F.total_signature_skill_character_build_depth,Q=F.quality_identity_reforge,M=F.total_skill_mechanic_authoring,C=M.core_combat_loop_character_build_reconstruction,W=M.w04_divine_evolution_combat_loop_reconstruction;
 const base="/pending_systems_review/final_shared_contract",tpath=base+"/total_signature_skill_character_build_depth",qpath=base+"/quality_identity_reforge",cpath=base+"/total_skill_mechanic_authoring/core_combat_loop_character_build_reconstruction",wpath=base+"/total_skill_mechanic_authoring/w04_divine_evolution_combat_loop_reconstruction",identity=C.combat_mechanic_character_identity_authority_closure,prior=W.signature_skill_total_spear_combat_identity,final=W.signature_combat_character_build_final_reforge,cross=C.final_character_combat_decision_cross_school_identity;
 const assert=(x,m)=>{if(!x)throw Error(m)},at=(o,p)=>p.slice(1).split("/").reduce((x,k)=>x[k.replace(/~1/g,"/").replace(/~0/g,"~")],o),verifyPointer=p=>assert(at(R,p)!==undefined,"bad pointer "+p);
 const sf=["effect","element","shape","damage_ratio","target_limit","range","cast_time","cooldown","hit_count","power","duration","health_cost_ratio","source_codex_id","parent_skill_id","replaces_skill_id","candidate_status"];
 const catalog=cats.map(p=>JSON.parse(data[p]));
 const counts={branches:0,shared:0,detailed_branches:0,reference_branches:0,directions:0,builds:0,source_rows:0,exact_normal_stage_slots:0,label_conflicts:0,signature_selections:0};
 const refCounts={};
 for(const [key,b] of Object.entries(I.branches)){
  const path=D+b.shard,s=JSON.parse(out.files[path]),qualityIndex=Q.branches.findIndex(x=>x.key===key),qi=qualityIndex>=0?Q.branches[qualityIndex]:null,bi=T.branches.findIndex(x=>x.school+"/"+x.branch===key),lb=bi>=0?T.branches[bi]:null;
  const isShared=key.endsWith("/shared");if(isShared)counts.shared++;else {counts.branches++;if(lb)counts.detailed_branches++;else counts.reference_branches++}
  assert(isShared||qi,"missing branch profile "+key);
  if(qi?.source.labelConflict)counts.label_conflicts++;
  const sourceRows=s.rows.map(row=>{const n=catalog[row[7]].skills[row[8]];assert(n.id===row[0]&&n.family_id===row[2],"source shifted "+row[0]);counts.source_rows++;return sf.map(k=>Object.hasOwn(n,k)?n[k]:null)});
  const familyIds=[...new Set(s.rows.map(x=>x[2]))],sourceById=new Map(s.rows.map((r,i)=>[r[0],{r,n:catalog[r[7]].skills[r[8]],i}]));
  const familyNotes=qi?[...qi.actions,...qi.passives,qi.innate].map((v,i)=>({id:v.family,proposal:v.proposal,status:"EARLIER_BRANCH_DIRECTION_REFERENCE_NOT_LATEST_OVERRIDE",pointer:qpath+"/branches/"+qualityIndex+(i<qi.actions.length?"/actions/"+i:i<qi.actions.length+qi.passives.length?"/passives/"+(i-qi.actions.length):"/innate")})):[];
  familyNotes.forEach(v=>{assert(familyIds.includes(v.id),"family missing "+v.id);verifyPointer(v.pointer)});
  const dir=[];
  for(const [idx,d] of T.directions.entries()){
    if(!d.key.startsWith(key+"/"))continue;
    const dp=tpath+"/directions/"+idx,letter=d.key.split("/").pop(),stage={immortal:[],divine:[]};
    for(const tier of Object.keys(stage)){
      const rows=s.rows.filter(r=>r[3]===tier&&r[4]===letter&&!r[6]);
      stage[tier]=rows.map(r=>r[0]);
      assert(stage[tier].length===11,"expected 11 stage slots "+d.key+"/"+tier);
      const bound=d.stageBinding[tier];if(Array.isArray(bound))assert(bound.length===11&&bound.every(x=>stage[tier].includes(x)),"exact stage drift "+d.key);
      assert(stage[tier].includes(d.ultimate[tier]),"ultimate not bound "+d.key);
      counts.exact_normal_stage_slots+=stage[tier].length;
    }
    assert(sourceById.has(d.ultimate.human),"human ultimate missing");
    const builds=d.builds.map((v,j)=>{
      const lp=dp+"/builds/"+j;verifyPointer(lp);
      let inherited=null,selection=null;
      if(v.ref.startsWith("W02W03-")){
        const k=identity.builds.findIndex(x=>x.id===v.ref);assert(k>=0,"missing build "+v.ref);const x=identity.builds[k];
        assert(x.branch===key.split("/")[1]&&x.line===letter,"wrong build scope "+v.ref);
        inherited={pointer:cpath+"/combat_mechanic_character_identity_authority_closure/builds/"+k,record:x};
      }else if(v.ref.startsWith("signature_skill_total_spear_combat_identity.builds[")){
        const k=Number(v.ref.match(/\[(\d+)\]/)[1]),old=prior.builds[k],x=final.builds[k];
        assert(old&&x&&x.key===key.split("/")[1]+"."+letter+"."+(j+1)&&old.build===x.build,"W04 build mismatch "+v.ref);
        inherited={pointer:wpath+"/signature_combat_character_build_final_reforge/builds/"+k,record:x,earlier_pointer:wpath+"/signature_skill_total_spear_combat_identity/builds/"+k};
        const si=H.buildSelection.findIndex(b=>b.key===x.key);assert(si>=0,"missing frozen build selection "+x.key);selection={pointer:"/buildSelection/"+si,record:H.buildSelection[si]};
      }else if(v.ref.startsWith("W01-SIGNATURE-")){
        const k=v.set&&identity.setConsumerAuthority[v.set];if(k)inherited={pointer:cpath+"/combat_mechanic_character_identity_authority_closure/setConsumerAuthority/"+v.set,record:{source:k[0],condition:k[1],scope:"shared set consumer reference only; not W01 build activation"}};
      }else throw Error("Unknown build "+v.ref);
      if(inherited){verifyPointer(inherited.pointer);if(inherited.earlier_pointer)verifyPointer(inherited.earlier_pointer)}
      const record={ref:v.ref,pointer:lp,summary:v,inherited,selection,status:"DESIGN_TEMPLATE_ONLY_NOT_GRANTED"};counts.builds++;refCounts[v.ref]=(refCounts[v.ref]||0)+1;return record;
    });
    const sigIndex=final.signatures.findIndex(x=>x.id===d.ultimate.divine),hIndex=H.signatureSelection.findIndex(x=>x.id===d.ultimate.divine);
    let signature=null;if(sigIndex>=0||hIndex>=0){assert(sigIndex>=0&&hIndex>=0,"signature selection mismatch");signature={pointer:wpath+"/signature_combat_character_build_final_reforge/signatures/"+sigIndex,contract:final.signatures[sigIndex],selection_pointer:"/signatureSelection/"+hIndex,selection:H.signatureSelection[hIndex]};verifyPointer(signature.pointer);counts.signature_selections++}
    let priorDirection=null;
    if(key.startsWith("spear/")){const k=idx-18,x=final.directions[k];assert(x&&x.direction.toLowerCase().endsWith(" "+letter),"W04 direction order");priorDirection={pointer:wpath+"/signature_combat_character_build_final_reforge/directions/"+k,record:x};verifyPointer(priorDirection.pointer)}
    dir.push({key:d.key,role:d.role,status:d.status,pointer:dp,decision:d.decision,tradeoff:d.tradeoff,ultimate:d.ultimate,stage,stage_authority:d.stageBinding,prior_direction:priorDirection,signature,builds});counts.directions++;
  }
  assert(dir.length===(lb?2:0),"direction coverage mismatch "+key);
  const profile=qi?{pointer:qpath+"/branches/"+qualityIndex,status:qi.status,loop:qi.loop,riskAI:qi.riskAI,root:qi.root,labels:qi.source.labels,master_labels:qi.source.master,atlas_labels:qi.source.atlasLabels,label_conflict:qi.source.labelConflict,source_elements:qi.source.elements,source_tag_transition:qi.source.tagTransition,lineages:{a:{label:qi.lineages.a.label,proposal:qi.lineages.a.proposal},b:{label:qi.lineages.b.label,proposal:qi.lineages.b.proposal}},family_notes:familyNotes}:null;
  const design={coverage:isShared?"COMMON_SOURCE_REFERENCE":lb?"W01_W04_FROZEN_DETAIL":"EARLIER_BRANCH_PROPOSAL_ONLY",latest:lb?{pointer:tpath+"/branches/"+bi,identity:lb.identity,signature:lb.signature}:null,profile,directions:dir};
  s.workspace_schema="tmb-skill-studio-workspace-v2";s.source_fields=sf;s.source_rows=sourceRows;s.design=design;
  const rows=s.rows;s.rows=[];s.source_rows=[];
  out.files[path]=JSON.stringify(s,null,2).replace('"rows": []','"rows": [\n'+rows.map(x=>"    "+JSON.stringify(x)).join(",\n")+"\n  ]").replace('"source_rows": []','"source_rows": [\n'+sourceRows.map(x=>"    "+JSON.stringify(x)).join(",\n")+"\n  ]")+"\n";
  b.coverage=design.coverage;b.label_conflict=!!profile?.label_conflict;
 }
 assert(counts.branches===36&&counts.shared===12&&counts.detailed_branches===12&&counts.reference_branches===24&&counts.directions===24&&counts.builds===48&&counts.source_rows===2196&&counts.exact_normal_stage_slots===528&&counts.signature_selections===3,"workspace totals "+JSON.stringify(counts));
 assert(Object.keys(refCounts).length===48&&Object.values(refCounts).every(n=>n===1),"build ref uniqueness");
 const shared={schema:"tmb-skill-studio-shared-v2",source_ref:ref,status:"DERIVED_REFERENCE_NOT_NEW_AUTHORITY",locks:I.locks,held:I.held,authority:[{file:I.register,pointer:tpath+"/shared",title:"Latest shared constraints"},{file:I.register,pointer:qpath+"/sharedRules",title:"Earlier branch-review rules (no override)"},{file:I.register,pointer:cpath+"/final_character_combat_decision_cross_school_identity/schools",title:"Four-school identity"},{file:I.register,pointer:cpath+"/final_character_combat_decision_cross_school_identity/cooperation",title:"Five cooperation examples"},{file:I.register,pointer:cpath+"/combat_mechanic_character_identity_authority_closure/identityAuthority",title:"Character/source authority"},{file:I.register,pointer:base+"/blockers",title:"B1–B7 HOLD"},{file:I.handoff,pointer:"/signatureSelection",title:"Frozen W04 owner selection"}],rules:T.shared,prior_rules:Q.sharedRules,schools:cross.schools,cooperation:cross.cooperation,attributes:identity.identityAuthority,sets:identity.setConsumerAuthority,elements:Q.baseElements,blockers:F.blockers,decisions:R.decisions.concat(R.pending_systems_review.decisions).map(x=>({id:x.id,status:x.status,rule:x.rule||x.title})),coverage_note:"Only four schools have later detailed cross-school identity; missing pair-specific evidence is UNKNOWN, never zero or approved. Earlier branch proposals and element concept are not current node/Root activation."};
 for(const x of shared.authority){if(x.file===I.register)verifyPointer(x.pointer);else assert(at(H,x.pointer),"bad handoff pointer")}
 I.workspace={schema:"tmb-skill-studio-workspace-v2",shared:"SHARED.json",contract:"DESIGN_CONTRACT.json",counts,budget:{default_chars:12000,hard_chars:16000,primary_branches:1,explicit_comparison_branches:1,history:"exact reference only"},notes:"Derived raw source and frozen design views; no runtime writes. Label conflicts and older proposals remain visible."};
 I.source_blobs[I.handoff]=pins[I.handoff];
 out.files[D+"SHARED.json"]=JSON.stringify(shared,null,2)+"\n";
 out.files[D+"INDEX.json"]=JSON.stringify(I,null,2)+"\n";out.files[D+"BRANCHES.jsonl"]=Object.entries(I.branches).map(([key,v])=>JSON.stringify({key,...v})).join("\n")+"\n";
 return out;
}
export function makeDesignPacket(I,B,selection={}){
 const {id=null,family=null,direction=null,build=null,compare=null,reason=null}=selection;
 const check=(v,m)=>{if(!v)throw Error(m)},r=id?B.rows.find(x=>x[0]===id):null;
 if(id)check(r,"Unknown exact ID");if(family)check(B.rows.some(x=>x[2]===family),"Unknown exact family");if(r&&family)check(r[2]===family,"ID/family mismatch");
 const d=direction?B.design.directions.find(x=>x.key===direction):null;
 if(direction)check(d,"Unknown detailed direction");if(r&&d&&r[4]!=="base")check(r[4]===d.key.split("/").pop(),"ID/direction mismatch");
 const b=build?d?.builds.find(x=>x.ref===build):null;if(build)check(b,"Build must match exact direction");
 if(compare)check(compare!==B.key&&I.branches[compare]&&reason?.trim(),"Explicit comparison branch and reason required");
 const pointers=[B.pointers.latest_branch,B.pointers.prior,B.pointers.quality,d?.pointer,b?.pointer,b?.inherited?.pointer].filter(Boolean).map(pointer=>({file:I.register,pointer,blob:I.source_blobs[I.register]}));
 const source=r?{file:I.catalogs[r[7]],pointer:"/skills/"+r[8],blob:I.source_blobs[I.catalogs[r[7]]],alias_conflict:r[9]}:null;
 return {schema:"tmb-skill-design-packet-v2",mode:"FROZEN_READ_ONLY",approval:"NOT_REQUESTED_NOT_GRANTED",live_head:null,index_pin:I.source_ref,scope:{branch:B.key,family:family||r?.[2]||null,id,direction,build,compare,reason},authority:{locks:I.locks,held:I.held,references:pointers,source},record:{identity:B.design.latest?.identity||B.design.profile?.loop||null,identity_state:B.design.coverage,loop:d?.decision||null,tradeoff:d?.tradeoff||null,design_reference:d?.pointer||null,build_reference:b?.pointer||null},future_delta:{trigger:null,producer:null,owned_state:null,admission:null,target_geometry:null,commit:null,payoff:null,cost:null,cap_stack_expiry:null,consumer:null,fallback:null,counterplay:null,attributes:null,passive_innate:null,realm_lineage:null,build_tradeoff:null,party_interactions:null,source_evidence:null,blockers:null,owner_decision:null},handoff:{scope_only:true,canonical_write:"PROHIBITED_DURING_FREEZE",next:"Read exact relevant pointers, source/consumer and conflicts only; no design or runtime edits."}};
}
