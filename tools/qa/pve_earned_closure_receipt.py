"""Read-only evidence for one canonical earned continuation."""
import hashlib, json, struct, sys
from pathlib import Path

def decode(v):
    if isinstance(v, dict):
        if set(v) == {"__float64"}:
            return struct.unpack("<d", bytes.fromhex(v["__float64"]))[0]
        return {k:decode(x) for k,x in v.items()}
    if isinstance(v, list):
        return [decode(x) for x in v]
    return v

def main(before, after, save):
    b=json.loads(Path(before).read_bytes())
    a=json.loads(Path(after).read_bytes())
    raw=Path(save).read_bytes()
    assert b["run_id"]=="47676755338" and b["tick"]==5485
    assert b["save_sha256"]=="fa7c84a3b98217ae968ccbdc9163ee2542c85f69958c9294bd76cc2edf713ef2"
    assert a["root_run"]==b["root_run"] and a["source_run"]==b["run_id"]
    assert a["source_artifact"]==b["artifact_name"]
    assert a["save_sha256"]==hashlib.sha256(raw).hexdigest()
    assert a["tick"]>b["tick"] and a["cold_reloads"]>b["cold_reloads"]
    state=decode(json.loads(raw))
    assert state["tick"]==a["tick"]
    s=state["sect"]
    prior,final=b["snapshot"],a["snapshot"]
    keys=("tick","pve_auto_kills","pve_auto_settlements","pve_auto_region_claims","hunt_gross","hunt_personal","hunt_tax","all_quality_heal_stock","all_quality_tuvi_stock","cultivation_cumulative_earned","body_cumulative_earned","cultivation_floor","cultivation_realm","body_floor","body_realm","production_batches","treasury","paid_enhancement_completed","earned_material_contribution")
    metrics={k:{"before":prior[k],"after":final[k],"delta":final[k]-prior[k]} for k in keys if isinstance(prior.get(k),(int,float)) and isinstance(final.get(k),(int,float))}
    trips=[{"id":k,**v} for k,v in s.get("economy_a_receipts",{}).items() if v.get("kind")=="pve_autonomous_trip" and v.get("tick",-1)>=b["tick"]]
    settlements=[{"id":k,**{x:v.get(x) for x in ("settled_tick","outcome","kills","mode","items","members")}} for k,v in s.get("v2_pve_settlement_receipts",{}).items() if v.get("settled_tick",-1)>b["tick"]]
    loot=[{"id":k,**{x:v.get(x) for x in ("name","recipe_id","owner_id","location","r24_source_kind","r24_source_receipt","merchant_purchase_receipt","stats")}} for k,v in s.get("equipment_items",{}).items() if v.get("r24_source_kind")=="loot"]
    purchases=[{"id":k,**v} for k,v in s.get("economy_a_receipts",{}).items() if v.get("kind")=="merchant_equipment" and v.get("tick",-1)>=b["tick"]]
    report={"status":"BOUNDED_OBSERVATION_NOT_FULL_CLOSURE","root":a["root_run"],"source_run":b["run_id"],"run":a["run_id"],"source_sha":a["source_sha"],"sha256":a["save_sha256"],"cold_reloads":a["cold_reloads"],"metrics":metrics,"new_trip_receipts":trips,"new_settlements":settlements,"loot_gear_present":loot,"new_paid_equipment_receipts":purchases,"before_trip_summary":prior.get("pve_trip_evidence",{}),"after_trip_summary":final.get("pve_trip_evidence",{}),"wardrobe_note":"Equipped loot is persistence evidence; no automatic claim of combat power increase or next-tier admission."}
    print(json.dumps(report,ensure_ascii=False,indent=2))
if __name__=="__main__":
    main(*sys.argv[1:])
