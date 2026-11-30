extends SceneTree

const BOSS_ID := "tmb.boss.thiet_giap_son_vien"
const PREVIEW := {"sect_codex":true,"human_skill_combat":true,"boss_encounters":true}
const ENCOUNTER_ID := "pve_single_claim_receipt"
const SAVE_PREFIX := "user://pve_single_claim_receipt_"

func _init() -> void:
	call_deferred("_run")

func _check(ok: bool, reason: String) -> bool:
	if not ok:
		push_error("PVE_SINGLE_CLAIM_RECEIPT_FAIL " + reason)
		quit(1)
		return false
	return true

func _run() -> void:
	var save_path := SAVE_PREFIX + str(OS.get_process_id()) + ".json"
	_cleanup(save_path)
	var state := SimulationState.new()
	state.sect.v2_pve_enabled = true
	state.sect.p3_7_resources_enabled = true
	state.sect.v63_skill_combat_opt_in = true
	state.sect.disciple_capacity = 1
	state.sect.v2_pve_selected_levels["thanh_truc_lam"] = 1
	state.regions[&"thanh_truc_lam"] = RegionState.new({"id":"thanh_truc_lam","name":"Thanh Trúc Lâm","danger":1})
	var disciple_id := "single_claim_disciple"
	state.disciples[StringName(disciple_id)] = DiscipleState.new({"id":disciple_id,"name":"Đệ tử thử nghiệm"})
	var party := [{"disciple_id":disciple_id,"party_id":"single_claim_fixture","role":"frontline",
		"position":Vector2(8.0,8.0),"realm":1,"floor":1,"body_realm":1,"body_floor":1}]
	var session := HuntingPveRunV2.new()
	var begun := session.begin(state,"thanh_truc_lam",ENCOUNTER_ID,902106,party,BOSS_ID,PREVIEW)
	if not _check(bool(begun.get("ok",false)),"could not create the existing Boss session: " + str(begun)):
		_cleanup(save_path)
		return
	var boss_found := false
	for raw_id in session.battle.actors.keys():
		var actor: Dictionary = session.battle.actors[raw_id]
		if str(actor.get("v63_boss_id","")) == BOSS_ID:
			actor["hp"] = 0.0
			boss_found = true
		elif str(actor.get("side","")) == "monster":
			actor["hp"] = 0.0
	# This fixture targets the durable payout contract after an already-resolved
	# win; combat balance and the live boss outcome remain covered elsewhere.
	session.battle.active = false
	session.battle.outcome = "win"
	if not _check(boss_found,"authored Boss actor missing from the real Combat V2 snapshot"):
		_cleanup(save_path)
		return
	var checkpoint := session._persist_live_state()
	if not _check(bool(checkpoint.get("ok",false)),"terminal Boss snapshot did not checkpoint: " + str(checkpoint)):
		_cleanup(save_path)
		return
	var claimed := session.claim()
	if not _check(bool(claimed.get("ok",false)) and not (claimed.get("items",{}) as Dictionary).is_empty(),
			"victorious Boss could not claim registered region loot: " + str(claimed)):
		_cleanup(save_path)
		return
	var receipt: Dictionary = state.sect.v2_pve_settlement_receipts[ENCOUNTER_ID]
	if not _check(state.sect.v2_pve_reward_claims.has(ENCOUNTER_ID)
			and bool(receipt.get("reward_claimed",false))
			and receipt.get("items",{}) == claimed["items"]
			and not state.sect.v2_pve_active_runs.has(ENCOUNTER_ID),
			"claim receipt, canonical reward marker and active run did not settle together"):
		_cleanup(save_path)
		return
	var duplicate := session.claim()
	if not _check(not bool(duplicate.get("ok",true))
			and state.sect.v2_pve_settlement_receipts[ENCOUNTER_ID]["items"] == claimed["items"],
			"replayed claim changed the durable reward receipt"):
		_cleanup(save_path)
		return
	var save_error := SaveService.new().save_to_path(state,save_path)
	if not _check(save_error == OK,"SaveService rejected the Boss claim receipt: " + str(save_error)):
		_cleanup(save_path)
		return
	var loaded := SaveService.new().load_from_path(save_path)
	var loaded_receipt: Dictionary = loaded.sect.v2_pve_settlement_receipts.get(ENCOUNTER_ID,{}) if loaded != null else {}
	if not _check(loaded != null and loaded.sect.v2_pve_reward_claims.has(ENCOUNTER_ID)
			and bool(loaded_receipt.get("reward_claimed",false))
			and str(loaded_receipt.get("v63_boss_id","")) == BOSS_ID
			and _same_items(loaded_receipt.get("items",{}),claimed["items"]),
			"cold reload lost the exact Boss reward receipt; loaded=" + JSON.stringify(loaded_receipt)
			+ " claimed=" + JSON.stringify(claimed.get("items",{}))
			+ " claims=" + (JSON.stringify(loaded.sect.v2_pve_reward_claims) if loaded != null else "<null state>")):
		_cleanup(save_path)
		return
	print("PVE_SINGLE_CLAIM_RECEIPT_PASS items=" + JSON.stringify(claimed["items"]))
	_cleanup(save_path)
	quit(0)

func _same_items(left: Variant, right: Variant) -> bool:
	if not (left is Dictionary) or not (right is Dictionary):
		return false
	var left_items: Dictionary = left
	var right_items: Dictionary = right
	if left_items.size() != right_items.size():
		return false
	for key in left_items:
		if not right_items.has(key):
			return false
		var left_value: Variant = left_items[key]
		var right_value: Variant = right_items[key]
		if (left_value is int or left_value is float) and (right_value is int or right_value is float):
			if float(left_value) != float(right_value):
				return false
		elif left_value != right_value:
			return false
	return true

func _cleanup(path: String) -> void:
	for suffix in ["", ".tmp", ".bak"]:
		var file_path: String = path + str(suffix)
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
