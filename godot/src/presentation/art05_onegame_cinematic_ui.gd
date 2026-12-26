extends "res://src/presentation/art02_onegame_visual_layer.gd"
## ART-05: screenshot-led responsive OneGame polish, Godot 4.7.2.
## Pure presentation. Real BuildingSystem/Warehouse/Save/UI buttons are inherited unchanged.
## The 7 virtual GUI captures at d48d8d21 are the BEFORE visual baseline.
const IMPERIAL_UI02 = preload("res://src/presentation/uiux/imperial_ui02_skin.gd")
const FG10_GOLDEN = preload("res://src/presentation/uiux/fg10_golden_profile_skin.gd")
const PREMIUM_MINE_PILOT = preload("res://src/presentation/uiux/premium_mine_pilot_v2.gd")
const FORGE_ROOM = preload("res://src/presentation/uiux/forge_living_room_v1.gd")
const MINING_ROOM = preload("res://src/presentation/uiux/mining_living_room_v1.gd")
const FIELD_LIVING_PLOT_ART = preload("res://src/presentation/uiux/field_living_plot_art_v1.gd")
const FIELD_V9_PAINT = preload("res://src/presentation/uiux/field_v9_painterly.gd")
const IMPERIAL_UI02_LIVE = preload("res://src/presentation/uiux/imperial_ui02_live_bindings.gd")
const IMPERIAL_UI02_ENV = preload("res://src/presentation/uiux/imperial_ui02_environment.gd")
var _imperial_ui02_live := IMPERIAL_UI02_LIVE.new()
var _imperial_ui02_env: Node2D
var _imperial_ui02_env_clip: Control
var _imperial_ui02_env_elapsed := 0.0
const ART05_GOLD := Color("c9a96a")
const MAP01_HUD_TOP = preload("res://art/onegame_world_r2/map01_hud_top.svg")
const MAP01_HUD_BOTTOM = preload("res://art/onegame_world_r2/map01_hud_bottom.svg")
const ART05_WHITE := Color("f7f1e3")
const ART05_MUTE := Color("b7ad95")
const ART05_DEEP := Color("0c2827")
const ART05_JADE := Color("153b34")
const ART05_FRAME = preload("res://src/presentation/uiux/sect_premium_panel_v1.gd")
const ART06_WORLD = preload("res://src/presentation/uiux/sect_world_atmosphere_v1.gd")
const SECT_RUNTIME_PERF_HUD = preload("res://src/presentation/p3/sect_runtime_perf_hud.gd")
const SCHOOL_SKILLS_SCREEN = preload("res://src/presentation/p3/sect_school_skills_screen_v1.gd")
const ART05_BUILDING_VARIANT = preload("res://src/presentation/uiux/sect_building_art_variant_v3.gd")
const VIS07_APPROVED = preload("res://src/presentation/p3/tmb_approved_building_art_v4.gd")
const VIS08_ORIGINAL_BUILDINGS = preload("res://src/presentation/p3/tmb_original_building_art_v5.gd")
const VIS09_HANDPAINT = preload("res://src/presentation/p3/tmb_handpaint_building_art_v6.gd")
const VIS11_AB = preload("res://src/presentation/p3/tmb_building_art_ab_v7.gd")
const FACILITY_SCENERY = preload("res://art/onegame_world_r2/map01_meadow.svg")
const FACILITY_MAP_ART = {
    SectMapPresentation.DEST_CULTIVATION:preload("res://art/onegame_world_r2/map01_final_cultivation.svg"),
    SectMapPresentation.DEST_BODY_TRAINING:preload("res://art/onegame_world_r2/map01_final_training.svg"),
    SectMapPresentation.DEST_MEDICINE:preload("res://art/onegame_world_r2/map01_final_medicine.svg"),
    SectMapPresentation.DEST_GATE:preload("res://art/onegame_world_r2/map01_final_gate.svg")
}
var _facility_tab_index := 0
var _facility_action_section := "crew"
var _facility_action_worker := ""
var _facility_action_page := 0
var _facility_action_query := ""
var _facility_action_all := false
var _facility_action_signature := ""
var _facility04_gold_styles: Dictionary = {}
const FACILITY_PORTRAIT_PAGE := 6
var _warehouse_inventory_query := ""
var _warehouse_inventory_category := "all"
var _warehouse_inventory_sort := "name"

func _ready() -> void:
    super._ready()
    if not runtime_ready:
        return
    _art05_style_global_hud()
    _art05_install_mockup_shell()
    if state != null and int(state.sect.world_layout_version) >= SectResidenceSiteV1.APPROVED_LAYOUT:
        # Default to the unobstructed compound. District tabs still open
        # the real contextual management card; Help remains in the top bar.
        _art05_dock_collapsed = true
    _r2_skin_party_picker()
    _art05_build_sect_master_dock()
    IMPERIAL_UI02.skin_hud(self,resource_label,time_label)
    _refresh_top_bar()
    _art05_refresh_sect_master_dock()
    _art05_sync_map_chrome()
    var aura := ART06_WORLD.new()
    aura.name = "Art06WorldAtmosphere"
    aura.position = Vector2(0,72)
    aura.size = Vector2(415,565)
    aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
    aura.z_index = 4
    add_child(aura)
    # Opt-in performance telemetry works in the same Web Godot build. F8
    # toggles it; when hidden it has no per-frame sampling or UI updates.
    var perf_hud := SECT_RUNTIME_PERF_HUD.new()
    perf_hud.name = "SectRuntimePerfHud"
    add_child(perf_hud)

func _refresh_building_operation_art() -> void:
    super._refresh_building_operation_art()
    if building_operation_panel == null:
        return
    var master_host := building_operation_panel.get_node_or_null("BuildingOperationArtFrame/BuildingOperationArt") as Control
    if master_host != null and master_host.has_node("MasterFacilityArt"):
        # Owner UI02: the management room uses approved painted illustration.
        # Keep the exact actual building texture as a separate, labelled
        # inset; neither illustration nor the inset is map geometry authority.
        _facility_painted_hero(master_host)
        return
    var premium := SECT_UI_THEME.facility_texture(str(selected_building))
    if premium != null:
        var stage := building_operation_panel.get_node_or_null("BuildingOperationArtFrame/BuildingOperationArt") as Control
        if stage != null:
            var scene := stage.get_node_or_null("PremiumScenePicture") as TextureRect
            for old_layer in stage.get_children():
                if old_layer is CanvasItem and old_layer != scene:
                    old_layer.visible = false
            if scene == null:
                scene = SECT_UI_THEME.scene_picture(str(selected_building),Vector2.ZERO)
                stage.add_child(scene)
                scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
            scene.texture = premium
            scene.show()
            return
    var current_site := _selected_operation_building()
    var op_direction: StringName = &"B" if current_site != null and current_site.instance_index % 2 == 0 and selected_building != SectMapPresentation.DEST_MAIN_HALL else &"A"
    var override_texture: Texture2D = VIS11_AB.texture_for(selected_building,op_direction)
    if override_texture == null:
        override_texture = VIS08_ORIGINAL_BUILDINGS.texture_for(selected_building)
    if override_texture == null and selected_building == SectMapPresentation.DEST_MINE:
        override_texture = VIS09_HANDPAINT.texture_for(&"mine")
    if override_texture == null:
        override_texture = FACILITY_MAP_ART.get(selected_building) as Texture2D
    if override_texture != null:
        var override_host := building_operation_panel.get_node_or_null("BuildingOperationArtFrame/BuildingOperationArt") as Control
        if override_host != null:
            var picture := override_host.get_node_or_null("VIS08OriginalBuildingSprite") as TextureRect
            # Re-evaluate visible siblings on every refresh, including a
            # previously active V3/ambient layer.
            for old_picture in override_host.get_children():
                if old_picture is CanvasItem and old_picture != picture:
                    old_picture.visible = false
            if picture == null:
                picture = TextureRect.new()
                picture.name = "VIS08OriginalBuildingSprite"
                picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
                picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
                picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
                picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
                override_host.add_child(picture)
            picture.texture = override_texture
            picture.visible = true
        return
    if not ART05_BUILDING_VARIANT.supported(selected_building):
        return
    var host := building_operation_panel.get_node_or_null("BuildingOperationArtFrame/BuildingOperationArt") as Control
    if host == null:
        return
    var site := _selected_operation_building()
    var direction := &"B" if site != null and site.instance_index % 2 == 0 else &"A"
    var active: bool = site != null and state != null and ART05_BUILDING_VARIANT.is_canonical_working(site,state.tick)
    var tex := ART05_BUILDING_VARIANT.texture_for(selected_building,direction,active)
    if tex == null and active:
        tex = ART05_BUILDING_VARIANT.texture_for(selected_building,direction,false)
    if tex == null:
        return
    # The base sketch remains only when a real asset import fails.
    for child in host.get_children():
        if child is CanvasItem:
            child.visible = false
    # A production tick may refresh this view many times. Reuse a single
    # imported sprite instead of retaining hidden copies indefinitely.
    var picture := host.get_node_or_null("ASBuildV3FacilitySprite") as TextureRect
    if picture == null:
        picture = TextureRect.new()
        picture.name = "ASBuildV3FacilitySprite"
        picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
        host.add_child(picture)
        picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    picture.texture = tex
    picture.visible = true
    var room := host.get_node_or_null("Art02FacilityAmbient") as Control
    if room != null and active and selected_building != SectMapPresentation.DEST_ALCHEMY_HALL:
        room.visible = true
        host.move_child(room,host.get_child_count()-1)

# Presentation-only composition. Existing live job/receipt FX remain in this
# stage and keep their established anchors. Never draw a new building on MAP01.
func _facility_painted_hero(stage: Control) -> void:
    var native := stage.get_node_or_null("MasterFacilityArt") as TextureRect
    var asset_key := str(IMPERIAL_UI02.FACILITY.get(str(selected_building),""))
    if native == null or asset_key.is_empty():
        return
    var painted := IMPERIAL_UI02.texture("facilities/"+asset_key)
    var profession_scene := ""
    if selected_building == SectMapPresentation.DEST_SPIRIT_FIELD:
        profession_scene = "field_scene"
    elif selected_building == SectMapPresentation.DEST_ALCHEMY_HALL:
        profession_scene = "alchemy_scene"
    elif selected_building == SectMapPresentation.DEST_FORGE:
        profession_scene = "forge_scene"
    var scene_path := "res://art/uiux/premium/"+profession_scene+".webp"
    var using_scene := false
    if not profession_scene.is_empty() and ResourceLoader.exists(scene_path):
        var scene := load(scene_path) as Texture2D
        if scene != null:
            painted = scene
            using_scene = true
    if painted == null:
        return
    var picture := stage.get_node_or_null("ImperialFacilityPaintedHero") as TextureRect
    if picture == null:
        picture = TextureRect.new()
        picture.name = "ImperialFacilityPaintedHero"
        picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
        picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        stage.add_child(picture)
    picture.texture = painted
    picture.show()
    picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    picture.offset_left = 16
    picture.offset_top = 12
    picture.offset_right = -186
    picture.offset_bottom = -12
    var inset := stage.get_node_or_null("ImperialNativeModelInset") as Panel
    if inset == null:
        inset = Panel.new()
        inset.name = "ImperialNativeModelInset"
        inset.mouse_filter = Control.MOUSE_FILTER_IGNORE
        var inset_style := _art05_style(Color("eee7d5"),Color("b49a62"),1,8)
        inset_style.shadow_size = 0
        inset.add_theme_stylebox_override("panel",inset_style)
        stage.add_child(inset)
        var caption := Label.new()
        caption.name = "NativeModelCaption"
        caption.text = "Công trình thực"
        caption.position = Vector2(4,111)
        caption.size = Vector2(156,22)
        caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
        caption.add_theme_font_size_override("font_size",13)
        caption.add_theme_color_override("font_color",Color("30453a"))
        inset.add_child(caption)
    inset.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    inset.offset_left = -178
    inset.offset_top = -154
    inset.offset_right = -14
    inset.offset_bottom = -14
    native.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    native.offset_left = -170
    native.offset_top = -146
    native.offset_right = -22
    native.offset_bottom = -39
    if _facility_dashboard_enabled():
        picture.offset_right = -12
        picture.offset_bottom = -12
        inset.offset_left = -128
        inset.offset_top = -112
        inset.offset_right = -10
        inset.offset_bottom = -10
        var inset_caption := inset.get_node_or_null("NativeModelCaption") as Label
        if inset_caption != null:
            inset_caption.position = Vector2(2,78)
            inset_caption.size = Vector2(114,21)
            inset_caption.add_theme_font_size_override("font_size",11)
        native.offset_left = -122
        native.offset_top = -106
        native.offset_right = -16
        native.offset_bottom = -33
    else:
        var inset_caption := inset.get_node_or_null("NativeModelCaption") as Label
        if inset_caption != null:
            inset_caption.position = Vector2(4,111)
            inset_caption.size = Vector2(156,22)
            inset_caption.add_theme_font_size_override("font_size",13)
    inset.show()
    native.show()
    # The V9 primary Field uses the exact native architecture artwork,
    # not the retired facility painting. Crop cards are live state, this
    # large portrait intentionally shows architecture only.
    var v9_hero:=stage.get_node_or_null("V9ArchitectureCaption") as Label
    var selected_site:=_selected_operation_building()
    var v9_texture:=FIELD_V9_PAINT.hero() if selected_building==SectMapPresentation.DEST_SPIRIT_FIELD and selected_site!=null and iso_world!=null and iso_world.field_v9.active and str(selected_site.id)==iso_world.field_v9.field_id else null
    if v9_texture!=null:
        picture.texture=v9_texture
        picture.offset_left=12
        picture.offset_right=-12
        picture.offset_top=6
        picture.offset_bottom=-26
        inset.hide()
        native.hide()
        if v9_hero==null:
            v9_hero=Label.new()
            v9_hero.name="V9ArchitectureCaption"
            v9_hero.mouse_filter=Control.MOUSE_FILTER_IGNORE
            v9_hero.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
            v9_hero.add_theme_font_size_override("font_size",12)
            v9_hero.add_theme_color_override("font_color",ART05_WHITE)
            stage.add_child(v9_hero)
        v9_hero.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
        v9_hero.offset_top=-26
        v9_hero.offset_bottom=-4
        v9_hero.offset_left=8
        v9_hero.offset_right=-8
        v9_hero.text="Kiến trúc V9 · cây trồng thực tế bên phải"
        v9_hero.show()
    elif v9_hero!=null:
        v9_hero.hide()
    var illustration := stage.get_node_or_null("ProfessionSceneCaption") as Label
    if using_scene and v9_texture==null:
        # Scene masters are illustrations, not native workers/floor sockets.
        picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
        picture.offset_left = 8
        picture.offset_right = -8
        picture.offset_top = 8
        picture.offset_bottom = -29
        if illustration == null:
            illustration = Label.new()
            illustration.name = "ProfessionSceneCaption"
            illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
            illustration.add_theme_font_size_override("font_size",12)
            illustration.add_theme_color_override("font_color",ART05_WHITE)
            stage.add_child(illustration)
        illustration.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
        illustration.offset_left = 12
        illustration.offset_right = -12
        illustration.offset_top = -27
        illustration.offset_bottom = -4
        illustration.text = "Cảnh minh họa · hoạt động thật xem bên phải"
        illustration.show()
    else:
        picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        if illustration != null:
            illustration.hide()
    # Reuse node instances; do not obscure or disable live FX.
    stage.move_child(picture,0)
    stage.move_child(inset,1)
    stage.move_child(native,2)

func _art05_style_global_hud() -> void:
    # The native shell owns the five existing buttons. Do not build a second
    # signature, duplicate glyphs or a preliminary competing navigation skin.
    # Replace the incompatible beige onboarding card's palette, never hide its instructions.
    if gp1_guide_panel != null:
        gp1_guide_panel.add_theme_stylebox_override("panel",_art05_style(
            Color(0.035,0.13,0.15,0.985),ART05_GOLD,2,12))
        _art05_tint_onboarding(gp1_guide_panel)
        if gp1_guide_title != null:
            gp1_guide_title.add_theme_color_override("font_color",ART05_GOLD)
            gp1_guide_title.add_theme_font_size_override("font_size",17)
        if gp1_guide_description != null:
            gp1_guide_description.add_theme_color_override("font_color",ART05_WHITE)
            gp1_guide_description.add_theme_font_size_override("font_size",13)
        if gp1_guide_button != null:
            gp1_guide_button.add_theme_color_override("font_color",ART05_DEEP)
            gp1_guide_button.add_theme_color_override("font_hover_color",ART05_DEEP)
            gp1_guide_button.add_theme_stylebox_override("normal",_art05_style(
                ART05_GOLD,Color(0.98,0.87,0.59),1,8))
            gp1_guide_button.add_theme_stylebox_override("hover",_art05_style(
                Color(1.0,0.87,0.57),ART05_WHITE,2,8))
        var dismiss := gp1_guide_panel.get_node_or_null("Gp1GuideDismiss") as Button
        if dismiss != null:
            dismiss.add_theme_color_override("font_color",ART05_MUTE)
            dismiss.add_theme_color_override("font_hover_color",ART05_WHITE)
            dismiss.add_theme_stylebox_override("normal",_art05_style(
                Color(0.08,0.18,0.20,0.9),ART05_MUTE,1,8))
            dismiss.add_theme_stylebox_override("hover",_art05_style(
                ART05_JADE,ART05_GOLD,1,8))

func _art05_tint_onboarding(root: Node) -> void:
    for child in root.get_children():
        if child is Label:
            child.add_theme_color_override("font_color",ART05_WHITE)
            child.add_theme_font_size_override("font_size",maxi(12,child.get_theme_font_size("font_size")))
        _art05_tint_onboarding(child)

func _build_building_operation_panel() -> void:
    super._build_building_operation_panel()
    if building_operation_panel == null:
        return
    var frame := ART05_FRAME.new()
    frame.name = "Art05PremiumJadeFrame"
    frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
    building_operation_panel.add_child(frame)
    building_operation_panel.move_child(frame,0)
    var previous := building_operation_panel.get_node_or_null("Art04CultivationFrame")
    if previous != null:
        previous.visible = false
    _facility_make_shell()
    _art05_reflow()

func _refresh_building_operation_content(rebuild_management_controls: bool = true) -> void:
    super._refresh_building_operation_content(rebuild_management_controls)
    if _building_operation_is_open():
        if selected_building == SectMapPresentation.DEST_MAIN_HALL:
            # Keep canonical details in the live column, not twice in the header.
            building_operation_body.text = "TRUNG TÂM QUẢN TRỊ TÔNG MÔN\nNâng cấp, điều hành và đặt chính sách phát triển." + ("\n" + building_management_feedback if not building_management_feedback.is_empty() else "")
        _art05_reflow()
        _art05_tint()
        _facility_apply_light_controls(building_operation_panel)
        _facility_update()
        _facility_dashboard_refresh()
        IMPERIAL_UI02.sync_facility(building_operation_panel,str(selected_building),_art02_working_now())
        var live_site := _imperial_ui02_live.site_for(state,selected_building,_selected_operation_building())
        _imperial_ui02_live.sync_panel(building_operation_panel,state,live_site)
        if _facility_dashboard_enabled():
            _facility04_sync_fx()
        _premium_mine_sync()
        _forge_room_sync()

func _refresh_building_operation_metrics() -> void:
    if _facility_dashboard_enabled() and state != null:
        _facility_dashboard_metrics()
        return
    if _fg_facility_metrics():
        return
    if state == null or selected_building not in [SectMapPresentation.DEST_MAIN_HALL,SectMapPresentation.DEST_WAREHOUSE]:
        super._refresh_building_operation_metrics()
        return
    for child in building_operation_metrics.get_children():
        building_operation_metrics.remove_child(child)
        child.queue_free()
    var hall := SectHallSystemV1.hall(state)
    var rows: Array = [
        ["ĐẠI ĐIỆN", "Lv%d" % hall.level if hall != null else "—", "upgrade"],
        ["ĐỆ TỬ / SỨC CHỨA", "%d / %d" % [state.disciples.size(),state.sect.disciple_capacity], "worker"],
        ["NGÂN KHỐ", str(state.sect.treasury), "resource"],
        ["LINH THẠCH", str(state.sect.spirit_stones), "resource"]
    ]
    if selected_building == SectMapPresentation.DEST_WAREHOUSE:
        var warehouse := WarehouseSystem.new()
        var stock_types := 0
        var available_types := 0
        for resource_id in ResourceRegistry.new().all_resource_ids():
            if warehouse.quantity(state,resource_id) > 0:
                stock_types += 1
            if warehouse.available_quantity(state,resource_id) > 0:
                available_types += 1
        rows = [
            ["LOẠI VẬT TƯ",str(stock_types),"resource"],
            ["LOẠI KHẢ DỤNG",str(available_types),"resource"],
            ["NGÂN KHỐ",str(state.sect.treasury),"resource"],
            ["LINH THẠCH",str(state.sect.spirit_stones),"resource"]
        ]
    for entry in rows:
        var card := SECT_UI_THEME.metric_card(str(entry[0]),str(entry[1]),str(entry[2]),ART05_GOLD)
        card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        card.custom_minimum_size = Vector2(0,66)
        building_operation_metrics.add_child(card)

func _art05_accent() -> Color:
    match selected_building:
        SectMapPresentation.DEST_MINE: return Color(1.0,0.72,0.35)
        SectMapPresentation.DEST_LINH_FOREST: return Color(0.43,0.93,0.65)
        SectMapPresentation.DEST_SPIRIT_FIELD: return Color(0.43,0.86,0.96)
        SectMapPresentation.DEST_ALCHEMY_HALL: return Color(0.81,0.60,1.0)
        SectMapPresentation.DEST_WAREHOUSE: return Color(0.98,0.81,0.46)
        SectMapPresentation.DEST_MAIN_HALL: return Color(0.99,0.77,0.41)
        _: return Color(0.64,0.91,0.81)

func _art05_style(bg: Color,border: Color,thickness: int = 2,corner: int = 13) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = border
    s.set_border_width_all(thickness)
    s.set_corner_radius_all(corner)
    s.shadow_color = Color(0,0.02,0.03,0.45)
    s.shadow_size = 6
    s.shadow_offset = Vector2(0,3)
    return s

func _art05_reflow() -> void:
    if building_operation_panel == null:
        return
    # The original 1184px modal hid virtually the entire playable map.
    # Keep the world visible, and make both existing live/management columns scroll.
    building_operation_panel.position = Vector2(418,75)
    building_operation_panel.size = Vector2(832,554)
    building_operation_panel.add_theme_stylebox_override("panel",_art05_style(
        Color(0.023,0.095,0.110,0.965),_art05_accent(),2,15))
    IMPERIAL_UI02.skin_panel(building_operation_panel)
    var old_painted_frame := building_operation_panel.get_node_or_null("Art05PremiumJadeFrame") as Control
    if old_painted_frame != null:
        old_painted_frame.hide()
    building_operation_title.position = Vector2(19,10)
    building_operation_title.size = Vector2(650,35)
    building_operation_title.add_theme_font_size_override("font_size",26)
    building_operation_title.add_theme_color_override("font_color",ART05_GOLD)
    building_operation_body.position = Vector2(284,146)
    building_operation_body.size = Vector2(532,65 if selected_building in [
        SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST
    ] else 140)
    building_operation_body.add_theme_color_override("font_color",ART05_WHITE)
    building_operation_body.add_theme_font_size_override("font_size",14)
    var subtitle := building_operation_panel.get_node_or_null("Label")
    # Preserve the original management caption's node identity.
    for child in building_operation_panel.get_children():
        if child is Label and child != building_operation_title and child != building_operation_body and not str(child.name).begins_with("R2"):
            var label := child as Label
            label.position = Vector2(21,47)
            label.size = Vector2(650,18)
            label.add_theme_font_size_override("font_size",11)
            label.add_theme_color_override("font_color",ART05_MUTE)
    var close := building_operation_panel.get_node_or_null("CloseBuildingOperation") as Button
    if close != null:
        close.position = Vector2(769,9)
        close.size = Vector2(44,44)
        close.custom_minimum_size = Vector2(44,44)
        close.add_theme_stylebox_override("normal",_art05_style(ART05_JADE,ART05_GOLD,1,13))
        close.add_theme_color_override("font_color",ART05_WHITE)
    if building_operation_metrics != null:
        building_operation_metrics.position = Vector2(15,68)
        building_operation_metrics.size = Vector2(802,70)
        building_operation_metrics.add_theme_constant_override("separation",6)
        var count := maxi(1,building_operation_metrics.get_child_count())
        var target := floorf((802.0-float(count-1)*6.0)/float(count))
        for metric in building_operation_metrics.get_children():
            if metric is Control:
                metric.custom_minimum_size.x = target
                var value := metric.find_child("MetricValue",true,false) as Label
                if value != null:
                    value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
                    value.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
                    value.max_lines_visible = 2
                    value.add_theme_font_size_override("font_size",14)
    var frame := building_operation_panel.get_node_or_null("BuildingOperationArtFrame") as Panel
    if frame != null:
        frame.position = Vector2(16,145)
        frame.size = Vector2(251,149)
        frame.add_theme_stylebox_override("panel",_art05_style(
            Color(0.025,0.095,0.12,0.98),_art05_accent(),1,10))
    var picker := building_operation_panel.get_node_or_null("MineOreHero") as HBoxContainer
    if picker != null:
        picker.position = Vector2(280,217)
        picker.size = Vector2(535,78)
        picker.add_theme_constant_override("separation",5)
        for control in picker.get_children():
            if control is Button:
                control.custom_minimum_size = Vector2(0,72)
                control.add_theme_font_size_override("font_size",11)
                var art := control.get_child(control.get_child_count()-1) as TextureRect if control.get_child_count() > 0 else null
                if art != null:
                    art.position = Vector2(4,3)
                    art.size = Vector2(31,31)
    for child in building_operation_panel.get_children():
        if child is HSeparator:
            child.position = Vector2(16,300)
            child.size = Vector2(799,2)
    if building_operation_scroll != null:
        building_operation_scroll.position = Vector2(16,328)
        building_operation_scroll.size = Vector2(371,209)
        building_operation_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    if building_operation_content != null:
        building_operation_content.custom_minimum_size.x = 348
    if building_management_container != null:
        building_management_container.custom_minimum_size.x = 348
    if building_operation_live_panel != null:
        building_operation_live_panel.position = Vector2(400,328)
        building_operation_live_panel.size = Vector2(414,210)
        building_operation_live_panel.add_theme_stylebox_override("panel",_art05_style(
            Color(0.032,0.126,0.148,0.99),Color(0.42,0.58,0.53,0.55),1,10))
    if building_operation_live_scroll != null:
        building_operation_live_scroll.position = Vector2(9,8)
        building_operation_live_scroll.size = Vector2(395,193)
        building_operation_live_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    if building_operation_live_content != null:
        building_operation_live_content.custom_minimum_size.x = 370
    _art05_repack_galleries()
    var action_caption := "PHÂN CÔNG & NÂNG CẤP"
    var live_caption := "NHÂN SỰ & TIẾN ĐỘ"
    match selected_building:
        SectMapPresentation.DEST_MAIN_HALL:
            action_caption = "QUẢN TRỊ & CHÍNH SÁCH"
            live_caption = "TÌNH HÌNH TÔNG MÔN"
        SectMapPresentation.DEST_WAREHOUSE:
            action_caption = "PHƯỜNG THỊ & TRANG BỊ"
            live_caption = "TỒN KHO THEO NHÓM"
        SectMapPresentation.DEST_ALCHEMY_HALL:
            action_caption = "ĐAN PHƯƠNG & NHÂN SỰ"
            live_caption = "NGUYÊN LIỆU & MẺ LUYỆN"
        SectMapPresentation.DEST_FORGE:
            action_caption = "CHẾ TẠO & NHÂN SỰ"
            live_caption = "VẬT LIỆU & TRANG BỊ"
        SectMapPresentation.DEST_RESIDENCE:
            action_caption = "QUẢN LÝ CƯ TRÚ"
            live_caption = "SỨC CHỨA & PHÒNG Ở"
    _r2_operation_caption("R2ActionCaption",action_caption,Vector2(18,304),Vector2(355,20))
    _r2_operation_caption("R2LiveCaption",live_caption,Vector2(405,304),Vector2(397,20))
    if building_operation_scroll != null:
        building_operation_scroll.clip_contents = true
    if building_operation_live_panel != null:
        building_operation_live_panel.clip_contents = true
    _facility_fullscreen_reflow()


# Common full-viewport facility shell for all ordinary worksite destinations.
# Preserves the actual live actor, action buttons, resources and Save writers:
# the surface switches views but never duplicates or reimplements mutations.

# Only the full-screen facility subtree is restyled. The accepted map HUD
# and combat renderer keep their separate art direction.
func _facility_apply_light_controls(node: Node) -> void:
    for child in node.get_children():
        if child is Label:
            var label := child as Label
            # The scoped profile has already assigned its display face and
            # matching header metrics during dashboard layout.
            if label == building_operation_title and _cj01_active():
                continue
            if bool(label.get_meta("ui03_owned_label",false)):
                continue
            label.add_theme_color_override("font_color",SECT_UI_THEME.GOLD if label == building_operation_title else SECT_UI_THEME.TEXT)
            if label.clip_text:
                label.autowrap_mode = TextServer.AUTOWRAP_OFF
            label.add_theme_constant_override("outline_size",0)
            label.add_theme_font_override("font",SECT_UI_THEME.font_face("title" if label == building_operation_title else ("strong" if label.get_theme_font_size("font_size") >= 19 else "body")))
        elif child is Button:
            var button := child as Button
            if bool(button.get_meta("ui04_portrait",false)):
                _facility04_portrait_style(button,bool(button.get_meta("ui04_selected",false)))
                _facility_apply_light_controls(button)
                continue
            button.add_theme_color_override("font_color",SECT_UI_THEME.TEXT)
            button.add_theme_color_override("font_hover_color",SECT_UI_THEME.TEXT)
            button.add_theme_color_override("font_pressed_color",SECT_UI_THEME.TEXT)
            button.add_theme_color_override("font_disabled_color",SECT_UI_THEME.MUTED)
            for style in ["normal","hover","pressed","disabled"]:
                button.add_theme_stylebox_override(style,SECT_UI_THEME._button_style(false,SECT_UI_THEME.BORDER,1.0 if style == "hover" else 0.8))
            button.add_theme_font_size_override("font_size",maxi(14,button.get_theme_font_size("font_size")))
            button.add_theme_font_override("font",SECT_UI_THEME.font_face("body"))
        elif child is PanelContainer:
            var card := child as PanelContainer
            if bool(card.get_meta("ui03_owned_card",false)):
                _facility_apply_light_controls(card)
                continue
            var style := card.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
            if style != null:
                style.bg_color = SECT_UI_THEME.SURFACE
                style.border_color = SECT_UI_THEME.BORDER
                style.set_border_width_all(1)
                style.shadow_size = 0
                card.add_theme_stylebox_override("panel",style)
        if child != null:
            _facility_apply_light_controls(child)

func _facility_make_shell() -> void:
    if building_operation_panel == null or building_operation_panel.has_node("FacilityStandardNav"):
        return
    var scenery := TextureRect.new()
    scenery.name = "FacilityStandardScenery"
    scenery.texture = iso_world.master_art.material_texture("meadow") if iso_world != null and iso_world._master_active() else FACILITY_SCENERY
    scenery.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    scenery.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    scenery.modulate = Color(0.9,0.85,0.73,0.20)
    scenery.mouse_filter = Control.MOUSE_FILTER_IGNORE
    scenery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    building_operation_panel.add_child(scenery)
    building_operation_panel.move_child(scenery,0)
    var reading_surface := Panel.new()
    reading_surface.name = "FacilityReadingSurface"
    reading_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
    building_operation_panel.add_child(reading_surface)
    building_operation_panel.move_child(reading_surface,1)
    var line := ColorRect.new()
    line.name = "FacilityHeaderRule"
    line.color = Color(0.92,0.75,0.43,0.35)
    line.mouse_filter = Control.MOUSE_FILTER_IGNORE
    building_operation_panel.add_child(line)
    var nav := HBoxContainer.new()
    nav.name = "FacilityStandardNav"
    nav.add_theme_constant_override("separation",10)
    building_operation_panel.add_child(nav)
    for index in range(3):
        var button := Button.new()
        button.name = "FacilityTab_%d" % index
        button.text = ["Tổng quan","Điều hành","Tình trạng"][index]
        button.custom_minimum_size = Vector2(150,44)
        button.alignment = HORIZONTAL_ALIGNMENT_CENTER
        button.add_theme_font_size_override("font_size",14)
        button.add_theme_color_override("font_color",SECT_UI_THEME.TEXT)
        button.add_theme_stylebox_override("normal",_art05_style(SECT_UI_THEME.SURFACE,SECT_UI_THEME.BORDER,1,7))
        button.add_theme_stylebox_override("hover",_art05_style(SECT_UI_THEME.SURFACE_LIGHT,SECT_UI_THEME.GOLD,1,7))
        button.pressed.connect(_facility_set_tab.bind(index))
        nav.add_child(button)
    var title := Label.new()
    title.name = "FacilitySectionTitle"
    title.add_theme_font_size_override("font_size",19)
    title.add_theme_color_override("font_color",SECT_UI_THEME.GOLD)
    title.mouse_filter = Control.MOUSE_FILTER_IGNORE
    building_operation_panel.add_child(title)
    var caption := Label.new()
    caption.name = "FacilityArtworkCaption"
    caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    caption.add_theme_font_size_override("font_size",15)
    caption.add_theme_color_override("font_color",SECT_UI_THEME.GOLD)
    caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
    building_operation_panel.add_child(caption)
    var note := Label.new()
    note.name = "FacilitySectionHint"
    note.text = "Chọn phân hệ ở thanh điều hướng phía trên"
    note.add_theme_font_size_override("font_size",12)
    note.add_theme_color_override("font_color",SECT_UI_THEME.MUTED)
    note.mouse_filter = Control.MOUSE_FILTER_IGNORE
    building_operation_panel.add_child(note)
    var quick_action := Button.new()
    quick_action.name = "FacilityOverviewAction"
    quick_action.text = "Mở điều hành  ›"
    quick_action.custom_minimum_size = Vector2(208,36)
    quick_action.add_theme_font_size_override("font_size",14)
    quick_action.add_theme_stylebox_override("normal",SECT_UI_THEME.primary_button_skin(Color.WHITE,"jade"))
    quick_action.add_theme_color_override("font_color",SECT_UI_THEME.INK)
    quick_action.pressed.connect(_facility_set_tab.bind(1))
    building_operation_panel.add_child(quick_action)

func _facility_set_tab(index: int) -> void:
    _facility_tab_index = clampi(index,0,2)
    _facility_apply_tab()

func _facility_apply_tab() -> void:
    if building_operation_panel == null:
        return
    var nav := building_operation_panel.get_node_or_null("FacilityStandardNav") as HBoxContainer
    if nav == null:
        return
    for index in range(nav.get_child_count()):
        var button := nav.get_child(index) as Button
        var active := index == _facility_tab_index
        # Shared navigation must not keep the isolated review Theme on another facility.
        CJ02_LIVING.restore_button_skin(button)
        if _cj01_active():
            CJ02_LIVING.remember_button_skin(button)
        button.text = ["Tổng quan","Giao dịch","Kho vật phẩm"][index] if selected_building == SectMapPresentation.DEST_WAREHOUSE else ["Tổng quan","Điều hành","Tình trạng"][index]
        IMPERIAL_UI02.skin_navigation(button,active)
        button.alignment = HORIZONTAL_ALIGNMENT_CENTER
        button.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
        if _facility_dashboard_enabled() and index < 3:
            var nav_icon: String=["facilities/forge","resources/manual","facilities/disciple"][index]
            if index==0:
                nav_icon="facilities/"+str(IMPERIAL_UI02.FACILITY.get(str(selected_building),"warehouse"))
            button.icon=IMPERIAL_UI02.texture(nav_icon)
            button.expand_icon=true
            button.add_theme_constant_override("icon_max_width",22)
            button.tooltip_text=["Tổng quan công trình","Lệnh sản xuất và điều động","Mẻ đang làm và nhân sự"][index]
            button.set_meta("pu_nav_icon",true)
        elif _fg_facility_enabled() and index < 3:
            var nav_icon: String = ["facilities/warehouse","resources/manual","facilities/disciple"][index]
            if index == 0:
                nav_icon = "facilities/" + str(IMPERIAL_UI02.FACILITY.get(str(selected_building),"warehouse"))
            button.icon = IMPERIAL_UI02.texture(nav_icon)
            button.expand_icon = true
            button.add_theme_constant_override("icon_max_width",22)
            button.tooltip_text = ["Tổng quan","Điều hành","Tình trạng thực tế"][index]
            button.set_meta("pu_nav_icon",true)
        elif button.has_meta("pu_nav_icon"):
            button.icon=null
            button.tooltip_text=""
            button.remove_meta("pu_nav_icon")
        if _neo_alchemy_active():
            _neo_review_button(button,false,active,true)
            if _cj01_active() and index < 3:
                var glyph := _cj01_texture(["icon_alchemy","icon_recipe","icon_worker"][index])
                if glyph != null:
                    button.icon = glyph
    var overview := _facility_tab_index == 0
    var actions := _facility_tab_index == 1
    var dashboard := _facility_dashboard_enabled()
    var ir02_burst := building_operation_panel.get_node_or_null("IR02ReceiptBurst") as Control
    if ir02_burst != null:
        var ir02_site := _facility_dashboard_site() if selected_building in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST,SectMapPresentation.DEST_FORGE,SectMapPresentation.DEST_SPIRIT_FIELD,SectMapPresentation.DEST_ALCHEMY_HALL] else null
        ir02_burst.visible = overview and ir02_site != null and str(ir02_burst.get_meta("site_id","")) == str(ir02_site.id) and not _production_receipt_for_site(str(ir02_site.id)).is_empty()
    building_operation_body.visible = overview and not dashboard
    var overview_dashboard := building_operation_panel.get_node_or_null("FacilityDashboard") as Control
    if overview_dashboard != null:
        overview_dashboard.visible = overview and dashboard
    var crew_dashboard := building_operation_panel.get_node_or_null("FacilityDashboardCrew") as Control
    if crew_dashboard != null:
        crew_dashboard.visible = dashboard
    var feedback_dashboard := building_operation_panel.get_node_or_null("FacilityDashboardFeedback") as Control
    if feedback_dashboard != null:
        feedback_dashboard.visible = dashboard and not building_management_feedback.is_empty()
    building_operation_scroll.visible = actions
    building_operation_live_panel.visible = _facility_tab_index == 2
    # The fullscreen layout has its own header rule; this legacy divider spans
    # the old two-column panel and would cut across the hero artwork.
    for child in building_operation_panel.get_children():
        if child is HSeparator:
            child.visible = false
    var picker := building_operation_panel.get_node_or_null("MineOreHero") as Control
    if picker != null:
        picker.visible = (overview and dashboard or actions and (not dashboard or _facility_action_section == "production")) and selected_building in [
            SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST
        ] and picker.get_child_count() > 0
    for caption_name in ["R2ActionCaption","R2LiveCaption"]:
        var old_caption := building_operation_panel.get_node_or_null(caption_name)
        if old_caption != null:
            old_caption.visible = false
    var title := building_operation_panel.get_node_or_null("FacilitySectionTitle") as Label
    if title != null:
        match _facility_tab_index:
            0: title.text = _facility04_heading() if dashboard else "Tổng quan"
            1: title.text = "ĐIỀU HÀNH" if dashboard else "Điều hành"
            2: title.text = "MẺ & NHÂN SỰ" if dashboard else "Tình trạng"
        if dashboard:
            title.add_theme_color_override("font_color",Color("24443a"))
        if dashboard:
            title.tooltip_text = building_operation_body.tooltip_text
    var overview_action := building_operation_panel.get_node_or_null("FacilityOverviewAction") as Button
    if overview_action != null:
        overview_action.visible = overview and selected_building != SectMapPresentation.DEST_ALCHEMY_HALL
        overview_action.text = "Điều hành  ›" if dashboard else "Mở điều hành  ›"
        IMPERIAL_UI02.skin_navigation(overview_action,true)
        overview_action.alignment = HORIZONTAL_ALIGNMENT_CENTER
        if dashboard:
            _facility04_action_skin(overview_action,true)
            overview_action.text = "Xem điều kiện xây  ›" if _facility_dashboard_site()==null else _facility04_primary_label()+"  ›"
    if _fg_facility_enabled():
        _fg_facility_layout()
        _fg_polish_metrics()
        if selected_building == SectMapPresentation.DEST_WAREHOUSE:
            if title != null and _facility_tab_index == 2:
                title.text = "KHO VẬT PHẨM"
            if overview_action != null and overview:
                overview_action.text = "Giao dịch  ›"
    else:
        _fg_restore_artwork()
    _cj18_composition_geometry(overview)
    _fg06_utility_summary(overview)
    _facility_actions_sync()
    _ir02_sync_receipt_notice(overview and dashboard)

func _ir02_sync_receipt_notice(overview: bool) -> void:
    var notice := building_operation_panel.get_node_or_null("IR02ReceiptNotice") as Label
    var site := _facility_dashboard_site() if overview and selected_building in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST,SectMapPresentation.DEST_FORGE,SectMapPresentation.DEST_SPIRIT_FIELD,SectMapPresentation.DEST_ALCHEMY_HALL] else null
    var event := _production_receipt_for_site(str(site.id)) if site != null else {}
    if event.is_empty():
        if notice != null:
            notice.hide()
        return
    if notice == null:
        notice = Label.new()
        notice.name = "IR02ReceiptNotice"
        notice.position = Vector2(655,19)
        notice.size = Vector2(389,39)
        notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
        notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        notice.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        notice.clip_text = true
        notice.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
        notice.z_index = 2
        building_operation_panel.add_child(notice)
    notice.add_theme_font_size_override("font_size",16)
    notice.add_theme_color_override("font_color",Color("e9cd8c"))
    notice.text = str(event.get("detail",event.get("text",""))) if selected_building in [SectMapPresentation.DEST_FORGE,SectMapPresentation.DEST_SPIRIT_FIELD,SectMapPresentation.DEST_ALCHEMY_HALL] else ("+%d đv V3 đã nhập kho" % int(event["exact_amount"]) if int(event.get("unit_schema",0)) == 3 else "+%d lô đã nhập kho" % int(event.get("amount",0)))
    notice.tooltip_text = notice.text
    if selected_building == SectMapPresentation.DEST_FORGE:
        notice.text = notice.text.replace(" · đã nhập kho (đơn vị V3)"," · vào Kho")
        notice.add_theme_font_size_override("font_size",14)
    notice.position = Vector2(655,19)
    notice.size = Vector2(389,39)
    var key := "%s|%s|%s" % [state.get_instance_id(),site.id,event.get("seen_msec",0)]
    if str(notice.get_meta("receipt_key","")) != key:
        notice.set_meta("receipt_key",key)
        notice.modulate.a = 1.0
        var lifetime := maxf(0.05,float(2600-Time.get_ticks_msec()+int(event.get("seen_msec",0)))/1000.0)
        var tween := notice.create_tween()
        tween.tween_interval(lifetime)
        tween.tween_callback(func(): 
            if is_instance_valid(notice) and str(notice.get_meta("receipt_key","")) == key:
                notice.hide()
        )
    notice.show()

func _facility_update() -> void:
    if building_operation_panel == null or selected_building == &"":
        return
    var scenery := building_operation_panel.get_node_or_null("FacilityStandardScenery") as TextureRect
    if scenery != null:
        scenery.hide()
    var ornament := building_operation_panel.get_node_or_null("Facility04Lotus") as TextureRect
    if ornament != null:
        ornament.hide()
    # The generic light-control pass remains shared with other legacy views.
    # Restore contrast only on the direct labels of this dark jade shell.
    for child in building_operation_panel.get_children():
        if child is Label and child != building_operation_body and child.name not in [
            &"FacilitySectionTitle",&"FacilitySectionHint",&"R2ActionCaption",&"R2LiveCaption"
        ]:
            child.add_theme_color_override("font_color",Color("e7dec6"))
    building_operation_title.add_theme_color_override("font_color",_review_art_profile().tint("title_ink") if _cj01_active() else Color("f1d18b"))
    var close := building_operation_panel.get_node_or_null("CloseBuildingOperation") as Button
    if close != null:
        CJ02_LIVING.restore_button_skin(close)
        if _cj01_active():
            CJ02_LIVING.remember_button_skin(close)
        IMPERIAL_UI02.skin_navigation(close,false)
        if _cj01_active():
            _cj01_button(close,false,false)
        close.alignment = HORIZONTAL_ALIGNMENT_CENTER
    var caption := building_operation_panel.get_node_or_null("FacilityArtworkCaption") as Label
    if caption != null:
        var building := _selected_operation_building()
        caption.text = "%s  ·  Lv%d" % [_building_name(selected_building),building.level] if building != null else _building_name(selected_building)
    _facility_apply_tab()

func _facility_fullscreen_reflow() -> void:
    if building_operation_panel == null:
        return
    # Common 1280x720 foundation: no floating 832px modal, no map bleed
    # through the worksite. Hero artwork and commands remain separate.
    CJ02_LIVING.clear_native_scroll(building_operation_scroll)
    CJ02_LIVING.clear_native_scroll(building_operation_live_scroll)
    CJ02_LIVING.set_frame_motion(building_operation_panel,false,false)
    CJ02_LIVING.clear_native_frame(building_operation_panel)
    if building_operation_title != null:
        CJ02_LIVING.clear_legacy_title_art(building_operation_title)
    var cj02_ornament := building_operation_panel.get_node_or_null("CJ02TitleOrnament") as TextureRect
    if cj02_ornament != null:
        cj02_ornament.hide()
    building_operation_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
    building_operation_panel.position = Vector2(48,28) if _cj18_composition_active() else Vector2.ZERO
    building_operation_panel.size = Vector2(1184,664) if _cj18_composition_active() else Vector2(1280,720)
    building_operation_panel.z_index = 90
    for key in ["BuildingOperationArtFrame","FacilityArtworkCaption","FacilitySectionTitle"]:
        var restored := building_operation_panel.get_node_or_null(key) as Control
        if restored != null and restored.has_meta("cj18_overview_hidden"):
            restored.show()
            restored.remove_meta("cj18_overview_hidden")
    var shell_style := IMPERIAL_UI02.surface_style("shell")
    shell_style.set_corner_radius_all(0)
    shell_style.set_border_width_all(0)
    shell_style.border_width_bottom = 1
    building_operation_panel.add_theme_stylebox_override("panel",shell_style)
    var stray_corner := building_operation_panel.get_node_or_null("ImperialFrameGoldCorner") as Control
    if stray_corner != null:
        stray_corner.hide()
    var ornament := building_operation_panel.get_node_or_null("Art05PremiumJadeFrame")
    if ornament != null:
        ornament.visible = false
    var old_frame := building_operation_panel.get_node_or_null("Art04CultivationFrame") as Control
    if old_frame != null:
        old_frame.visible = false
    building_operation_title.position = Vector2(30,13)
    building_operation_title.size = Vector2(980,42)
    building_operation_title.add_theme_font_size_override("font_size",32)
    building_operation_title.add_theme_font_override("font",SECT_UI_THEME.font_face("title"))
    building_operation_title.add_theme_color_override("font_color",SECT_UI_THEME.GOLD)
    for child in building_operation_panel.get_children():
        if child is Label and child not in [
            building_operation_title,building_operation_body,
            building_operation_panel.get_node_or_null("FacilitySectionTitle"),
            building_operation_panel.get_node_or_null("FacilityArtworkCaption"),
            building_operation_panel.get_node_or_null("FacilitySectionHint"),
            building_operation_panel.get_node_or_null("R2ActionCaption"),
            building_operation_panel.get_node_or_null("R2LiveCaption")
        ]:
            child.position = Vector2(30,57)
            child.size = Vector2(920,18)
            child.add_theme_color_override("font_color",SECT_UI_THEME.MUTED)
    var rule := building_operation_panel.get_node_or_null("FacilityHeaderRule") as ColorRect
    if rule != null:
        rule.position = Vector2(24,82)
        rule.size = Vector2(1230,1)
    # Some worksite routes enter the fullscreen shell before the tab refresh.
    # Hide the old two-column divider here as well so it can never cross the
    # facility artwork during that first frame.
    for child in building_operation_panel.get_children():
        if child is HSeparator:
            child.visible = false
    var close := building_operation_panel.get_node_or_null("CloseBuildingOperation") as Button
    if close != null:
        close.text = "‹  Về bản đồ"
        close.position = Vector2(1060,18)
        close.size = Vector2(190,44)
        close.add_theme_font_size_override("font_size",15)
        close.add_theme_color_override("font_color",SECT_UI_THEME.TEXT)
        close.add_theme_stylebox_override("normal",SECT_UI_THEME._button_style(false,SECT_UI_THEME.BORDER,1.0))
    var nav := building_operation_panel.get_node_or_null("FacilityStandardNav") as HBoxContainer
    if nav != null:
        nav.position = Vector2(24,91)
        nav.size = Vector2(490,44)
    if building_operation_metrics != null:
        building_operation_metrics.position = Vector2(24,145)
        building_operation_metrics.size = Vector2(1224,76)
        building_operation_metrics.add_theme_constant_override("separation",10)
        var count := maxi(1,building_operation_metrics.get_child_count())
        var width := floorf((1224.0-float(count-1)*10.0)/float(count))
        for metric in building_operation_metrics.get_children():
            if metric is Control:
                metric.custom_minimum_size.x = width
    var reading_surface := building_operation_panel.get_node_or_null("FacilityReadingSurface") as Panel
    if reading_surface != null:
        reading_surface.position = Vector2(646,234)
        reading_surface.size = Vector2(602,434)
        var reading_style := IMPERIAL_UI02.surface_style("paper")
        reading_style.bg_color = Color("eee6d3")
        reading_style.border_color = Color("c7b991")
        reading_style.shadow_size = 0
        reading_surface.add_theme_stylebox_override("panel",reading_style)
    var art := building_operation_panel.get_node_or_null("BuildingOperationArtFrame") as Panel
    if art != null:
        art.position = Vector2(24,234)
        art.size = Vector2(610,343)
        var painted_frame := IMPERIAL_UI02._style("ui/jade_panel",Vector4(34,60,34,35),Vector4(10,10,10,10))
        if painted_frame != null:
            art.add_theme_stylebox_override("panel",painted_frame)
        else:
            art.add_theme_stylebox_override("panel",_art05_style(Color("143d38"),Color("bda36a"),1,10))
    var caption := building_operation_panel.get_node_or_null("FacilityArtworkCaption") as Label
    if caption != null:
        caption.position = Vector2(24,588)
        caption.size = Vector2(610,42)
        caption.add_theme_font_size_override("font_size",19)
        caption.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
    var section := building_operation_panel.get_node_or_null("FacilitySectionTitle") as Label
    if section != null:
        section.position = Vector2(665,244)
        section.size = Vector2(565,35)
        section.add_theme_font_size_override("font_size",23)
        section.add_theme_font_override("font",SECT_UI_THEME.font_face("title"))
    var hint := building_operation_panel.get_node_or_null("FacilitySectionHint") as Label
    if hint != null:
        hint.hide() # Existing tabs and visible action already explain the route.
    var overview_action := building_operation_panel.get_node_or_null("FacilityOverviewAction") as Button
    if overview_action != null:
        overview_action.position = Vector2(1020,608)
        overview_action.size = Vector2(208,36)
    building_operation_body.position = Vector2(660,291)
    building_operation_body.size = Vector2(558,305)
    building_operation_body.add_theme_font_size_override("font_size",17)
    building_operation_body.add_theme_constant_override("line_spacing",5)
    building_operation_body.add_theme_color_override("font_color",SECT_UI_THEME.TEXT)
    building_operation_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var picker := building_operation_panel.get_node_or_null("MineOreHero") as HBoxContainer
    var has_picker := selected_building in [
        SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST
    ] and picker != null and picker.get_child_count() > 0
    if picker != null:
        picker.position = Vector2(660,282)
        picker.size = Vector2(561,83)
    if building_operation_scroll != null:
        building_operation_scroll.position = Vector2(658,372 if has_picker else 285)
        building_operation_scroll.size = Vector2(570,245 if has_picker else 333)
        building_operation_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    if building_operation_content != null:
        building_operation_content.custom_minimum_size.x = 542
    if building_management_container != null:
        building_management_container.custom_minimum_size.x = 542
    if building_operation_live_panel != null:
        building_operation_live_panel.position = Vector2(655,282)
        building_operation_live_panel.size = Vector2(579,341)
        building_operation_live_panel.add_theme_stylebox_override("panel",IMPERIAL_UI02.surface_style("quiet"))
    if building_operation_live_scroll != null:
        building_operation_live_scroll.position = Vector2(12,12)
        building_operation_live_scroll.size = Vector2(551,316)
    if building_operation_live_content != null:
        building_operation_live_content.custom_minimum_size.x = 521
    if _facility_dashboard_enabled():
        _facility_dashboard_layout(has_picker)
    _facility_apply_tab()


# UI03: structured read-only dashboards for the five production facilities.
# Existing state, selection signals, upgrade/production controls and receipt
# ownership are deliberately untouched. No values are baked into the artwork.
# Review-only geometry, using the existing dashboard and native controls.
func _cj18_composition_geometry(overview: bool) -> void:
    var rail := building_operation_panel.get_node_or_null("AlchemyMetricRail") as Panel
    var cards := building_operation_panel.get_node_or_null("AlchemyPilotBottomCards") as Control
    if not _cj18_composition_active():
        if rail != null:
            rail.hide()
        if cards != null:
            cards.hide()
        return
    var close := building_operation_panel.get_node_or_null("CloseBuildingOperation") as Button
    if close != null:
        close.position = Vector2(982,18)
        close.size = Vector2(174,44)
    var rule := building_operation_panel.get_node_or_null("FacilityHeaderRule") as ColorRect
    if rule != null:
        rule.size.x = 1136
    var surface := building_operation_panel.get_node_or_null("FacilityReadingSurface") as Panel
    if surface != null:
        surface.position = Vector2(24,198) if overview else Vector2(392,198)
        surface.size = Vector2(1136,440) if overview else Vector2(768,440)
    for key in ["BuildingOperationArtFrame","FacilityArtworkCaption","FacilitySectionTitle"]:
        var control := building_operation_panel.get_node_or_null(key) as Control
        if control == null:
            continue
        if overview:
            if control.visible:
                control.set_meta("cj18_overview_hidden",true)
            control.hide()
        else:
            control.show()
            if control.has_meta("cj18_overview_hidden"):
                control.remove_meta("cj18_overview_hidden")
            match key:
                "BuildingOperationArtFrame":
                    control.position = Vector2(24,214)
                    control.size = Vector2(352,166)
                "FacilityArtworkCaption":
                    control.position = Vector2(24,384)
                    control.size = Vector2(352,28)
                "FacilitySectionTitle":
                    control.position = Vector2(406,203)
                    control.size = Vector2(730,31)
    if building_operation_metrics != null:
        if rail == null:
            rail = Panel.new()
            rail.name = "AlchemyMetricRail"
            rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
            building_operation_panel.add_child(rail)
            building_operation_panel.move_child(rail,building_operation_metrics.get_index())
        rail.position = Vector2(24,128)
        rail.size = Vector2(1136,64)
        rail.add_theme_stylebox_override("panel",CJ02_LIVING.native_metric_style(_review_art_profile()))
        rail.show()
        var count := maxi(1,building_operation_metrics.get_child_count())
        var width := floorf((1104.0-float(count-1)*6.0)/float(count))
        building_operation_metrics.position = Vector2(40,128)
        building_operation_metrics.add_theme_constant_override("separation",6)
        for child in building_operation_metrics.get_children():
            var metric := child as PanelContainer
            if metric == null:
                continue
            metric.custom_minimum_size = Vector2(width,64)
            var inset := StyleBoxFlat.new()
            inset.bg_color = Color.TRANSPARENT
            inset.border_color = Color("9ab7b6")
            inset.border_width_right = 1 if metric.get_index() < count-1 else 0
            inset.content_margin_left = 9
            inset.content_margin_right = 9
            inset.content_margin_top = 9
            inset.content_margin_bottom = 6
            metric.add_theme_stylebox_override("panel",inset)
        building_operation_metrics.size = Vector2(1104,64)
    var scroll := building_operation_panel.get_node_or_null("FacilityDashboard") as ScrollContainer
    if scroll != null:
        scroll.position = Vector2(36,204)
        scroll.size = Vector2(1112,230 if not building_management_feedback.is_empty() else 250)
        if scroll.get_child_count() > 0 and scroll.get_child(0) is Control:
            (scroll.get_child(0) as Control).custom_minimum_size.x = 1082
    var feedback := building_operation_panel.get_node_or_null("FacilityDashboardFeedback") as Label
    if feedback != null:
        feedback.position = Vector2(36,438) if overview else Vector2(406,604)
        feedback.size = Vector2(1112,24) if overview else Vector2(730,28)
    var crew := building_operation_panel.get_node_or_null("FacilityDashboardCrew") as Panel
    if crew != null:
        crew.position = Vector2(412,464) if overview else Vector2(24,420)
        crew.size = Vector2(352,166)
        if crew.get_child_count() > 0 and crew.get_child(0) is Control:
            (crew.get_child(0) as Control).size = Vector2(332,154)
    if cards != null:
        cards.visible = overview and cards.get_child_count() > 0
    building_operation_scroll.position = Vector2(406,242)
    building_operation_scroll.size = Vector2(740,386)
    building_operation_content.custom_minimum_size.x = 710
    building_management_container.custom_minimum_size.x = 710
    building_operation_live_panel.position = Vector2(404,242)
    building_operation_live_panel.size = Vector2(744,386)
    building_operation_live_scroll.size = Vector2(740,378)
    building_operation_live_content.custom_minimum_size.x = 700

func _cj18_build_status_cards(site: BuildingState) -> void:
    var rail := building_operation_panel.get_node_or_null("AlchemyPilotBottomCards") as Control
    if rail == null:
        rail = Control.new()
        rail.name = "AlchemyPilotBottomCards"
        rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
        building_operation_panel.add_child(rail)
    _facility_dash_clear(rail)
    rail.position = Vector2(36,464)
    rail.size = Vector2(1112,166)
    if site == null:
        rail.hide()
        return
    var system := BuildingSystem.new()
    var jobs := system.alchemy_jobs(state,site)
    var assigned := system.assigned_worker_ids(state,site)
    var furnace := _facility_dash_card(rail)
    var furnace_frame := furnace.get_parent() as PanelContainer
    furnace_frame.name = "AlchemyPilotWorkStatus"
    furnace_frame.position = Vector2.ZERO
    furnace_frame.size = Vector2(360,166)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",12)
    furnace.add_child(row)
    _facility04_picture(row,_cj01_texture("icon_alchemy"),Vector2(72,72))
    var detail := VBoxContainer.new()
    detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(detail)
    _facility_dash_label(detail,"Lò đan",19)
    var active := site.status == BuildingSystem.STATUS_ACTIVE
    var status := _facility_dash_label(detail,"Hoạt động" if active else "Tạm dừng",17,Color("235b4d") if active else Color("a33d32"))
    status.tooltip_text = "Trạng thái công trình; không đồng nghĩa đang có mẻ sản xuất."
    _facility_dash_label(detail,"%d / %d suất" % [assigned.size(),system.worker_slots(site)],14)
    var manage := Button.new()
    manage.text = "Điều hành"
    manage.custom_minimum_size.y = 48
    _facility04_action_skin(manage,false)
    manage.pressed.connect(_facility_set_tab.bind(1))
    furnace.add_child(manage)
    var batches := _facility_dash_card(rail)
    var batch_frame := batches.get_parent() as PanelContainer
    batch_frame.name = "AlchemyPilotBatchStatus"
    batch_frame.position = Vector2(744,0)
    batch_frame.size = Vector2(368,166)
    var batch_row := HBoxContainer.new()
    batch_row.add_theme_constant_override("separation",12)
    batches.add_child(batch_row)
    _facility04_picture(batch_row,IMPERIAL_UI02.texture("resources/jade_pills"),Vector2(68,68))
    var batch_detail := VBoxContainer.new()
    batch_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    batch_row.add_child(batch_detail)
    _facility_dash_label(batch_detail,"Mẻ luyện đan",18)
    _facility_dash_label(batch_detail,str(jobs.size()),30)
    var open := Button.new()
    open.text = "Xem tình trạng"
    open.custom_minimum_size.y = 48
    _facility04_action_skin(open,false)
    open.pressed.connect(_facility_set_tab.bind(2))
    batches.add_child(open)
    rail.visible = _facility_tab_index == 0

func _facility_dashboard_enabled() -> bool:
    return selected_building in [
        SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST,
        SectMapPresentation.DEST_SPIRIT_FIELD,SectMapPresentation.DEST_ALCHEMY_HALL,
        SectMapPresentation.DEST_FORGE
    ]

func _facility_dashboard_site() -> BuildingState:
    return _imperial_ui02_live.site_for(state,selected_building,_selected_operation_building())

func _facility_dashboard_metrics() -> void:
    for child in building_operation_metrics.get_children():
        building_operation_metrics.remove_child(child)
        child.queue_free()
    var site := _facility_dashboard_site()
    var rows: Array = []
    if site == null:
        rows = [["CÔNG TRÌNH","Chưa xây","upgrade"]]
    elif selected_building == SectMapPresentation.DEST_FORGE:
        var forge_rows: Array[Dictionary] = FORGE_ROOM.rows_for(state,site)
        var active_orders: int = 0
        for order in forge_rows:
            if bool(order.get("active",false)):
                active_orders += 1
        rows = [
            ["CẤP","Lv%d / %d" % [site.level,site.max_level],"upgrade"],
            ["LÀM / ĐƠN","%d / %d" % [active_orders,forge_rows.size()],"timer"],
            ["ĐÃ XONG",str(_production_forge_terminals(site).size()),"resource"],
            ["BẢN VẼ HIẾM",str(Dictionary(site.production_state.get("rare_blueprints",{})).size()),"resource"],
            ["HỖ TRỢ RÈN",str(state.sect.forge_support_points),"resource"]
        ]
    else:
        var system := BuildingSystem.new()
        var assigned := system.assigned_worker_ids(state,site)
        var active := system.active_worker_ids(state,site)
        var occupied := 0
        var occupied_label := "MẺ / CHỖ"
        var capacity := system.worker_slots(site)
        if site.building_type in [BuildingSystem.TYPE_MINE,BuildingSystem.TYPE_LINH_FOREST]:
            occupied = system.resource_timer_jobs(site).size()
            if occupied == 0:
                occupied = _legacy_carry_cycle_rows(site).size()
        elif site.building_type == BuildingSystem.TYPE_SPIRIT_FIELD:
            occupied_label = "Ô TRỒNG / TỔNG"
            capacity = system.spirit_plot_slots(site)
            for plot in system.spirit_field_plots(state,site):
                if plot is Dictionary and StringName(plot.get("status","")) == BuildingSystem.PLOT_GROWING:
                    occupied += 1
        elif site.building_type == BuildingSystem.TYPE_ALCHEMY_HALL:
            occupied = system.alchemy_jobs(state,site).size()
        rows = [
            ["CẤP CÔNG TRÌNH","Lv%d / %d" % [site.level,site.max_level],"upgrade"],
            [occupied_label,"%d / %d" % [occupied,capacity],"timer"],
            ["GÁN / CHỜ","%d / %d" % [assigned.size(),maxi(0,assigned.size()-active.size())],"worker"],
            ["MẺ ĐÃ XONG",str(int(site.metrics.get("production_batches",0))),"timer"],
            ["NHẬP KHO",str(_field_v3_delivered_units(site)) if site.building_type == BuildingSystem.TYPE_SPIRIT_FIELD and system._v3_active(state) else str(int(site.metrics.get("units_produced",0))),"resource"]
        ]
        if site.building_type in [BuildingSystem.TYPE_MINE,BuildingSystem.TYPE_LINH_FOREST]:
            # Lifetime legacy-equivalent metric is not exact V3 output;
            # display the native V3 counter independently when present.
            if site.metrics.has("v3_units_produced") or system._v3_active(state):
                rows[4] = ["NHẬP KHO V3 (ĐV)",str(int(site.metrics.get("v3_units_produced",0))),"resource"]
            else:
                rows[4][0] = "NHẬP KHO (LÔ)"
    for entry in rows:
        _facility04_metric(str(entry[0]),str(entry[1]),str(entry[2]))

func _facility_dashboard_layout(has_picker: bool) -> void:
    var surface := building_operation_panel.get_node_or_null("FacilityReadingSurface") as Panel
    surface.position = Vector2(452,212)
    surface.size = Vector2(796,484)
    var mine := selected_building == SectMapPresentation.DEST_MINE
    var surface_style := _art05_style(Color("e9e2cf"),Color("b1aa91"),1,8)
    surface_style.shadow_size = 0
    # Explicit debug review only; other facilities keep the existing material.
    var review_direction := _alchemy_review_direction() if selected_building == SectMapPresentation.DEST_ALCHEMY_HALL else ""
    if review_direction in ["cinematic","ethereal","neo"]:
        surface_style.bg_color = Color("e3e9e8") if review_direction == "ethereal" else Color("dbe3e2")
        surface_style.set_border_width_all(0)
        surface_style.set_corner_radius_all(6)
        var review_shell := _art05_style(Color("222b31") if review_direction == "cinematic" else Color("263a43"),Color.TRANSPARENT,0,0)
        review_shell.shadow_size = 0
        building_operation_panel.add_theme_stylebox_override("panel",review_shell)
        building_operation_title.add_theme_color_override("font_color",Color("edf3f1"))
        building_operation_title.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
    surface.add_theme_stylebox_override("panel",surface_style)
    if _cj01_active():
        _cj01_panel(building_operation_panel,"panel_jade",Color.WHITE)
        _cj01_panel(surface,"panel_ivory")
        var profile := _review_art_profile()
        var layout := profile.section("layout")
        var clearance: Array = profile.section("ui_vfx").get("clearance",[8,8])
        building_operation_title.add_theme_color_override("font_color",profile.tint("title_ink"))
        CJ02_LIVING.native_title(building_operation_title,SECT_UI_THEME.profile_font(profile,"display"),int(profile.section("typography").get("window_px",32)))
        CJ02_LIVING.set_frame_motion(building_operation_panel,VIS_QUALITY.effects_enabled,not VIS_QUALITY.reduced_motion,Vector2(float(clearance[0]),float(clearance[1])),profile)
        var floral := building_operation_panel.get_node_or_null("CJ02TitleOrnament") as TextureRect
        var flower_art := _cj01_texture("title_ornament")
        if flower_art == null:
            flower_art = _cj01_texture("ornament_magnolia")
        if floral == null:
            floral = _facility04_picture(building_operation_panel,flower_art,Vector2.ZERO)
            floral.name = "CJ02TitleOrnament"
        floral.texture = flower_art
        var art_position: Array = layout.get("fallback_ornament_position",[21,8])
        var art_size: Array = layout.get("fallback_ornament_size",[64,50])
        floral.position = Vector2(float(art_position[0]),float(art_position[1]))
        floral.size = Vector2(float(art_size[0]),float(art_size[1]))
        var painted_header: bool = CJ02_LIVING.native_header(building_operation_panel,building_operation_title,profile)
        floral.visible = not painted_header and flower_art != null
        if not painted_header:
            building_operation_title.position.x = float(layout.get("fallback_title_x",92))
            building_operation_title.size.x = float(layout.get("fallback_title_width",930))
    else:
        CJ02_LIVING.set_frame_motion(building_operation_panel,false,false)
        CJ02_LIVING.clear_native_frame(building_operation_panel)
        CJ02_LIVING.clear_legacy_title_art(building_operation_title)
        var floral := building_operation_panel.get_node_or_null("CJ02TitleOrnament") as TextureRect
        if floral != null:
            floral.hide()
    var corner := surface.get_node_or_null("Facility04Cloud") as TextureRect
    if corner == null:
        corner = _facility04_picture(surface,IMPERIAL_UI02.texture("ui/cloud_corner"),Vector2(126,126))
        corner.name = "Facility04Cloud"
        corner.modulate.a = 0.16
    corner.position = Vector2(650,346)
    corner.size = Vector2(126,126)
    corner.hide() # No decorative watermark behind production controls.
    var art := building_operation_panel.get_node_or_null("BuildingOperationArtFrame") as Panel
    art.position = Vector2(24,212)
    art.size = Vector2(416,278 if mine else 300)
    var caption := building_operation_panel.get_node_or_null("FacilityArtworkCaption") as Label
    caption.position = Vector2(24,492 if mine else 514)
    caption.size = Vector2(416,28)
    if selected_building in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST,SectMapPresentation.DEST_FORGE]:
        caption.add_theme_color_override("font_color",Color("d9cba5"))
    var section := building_operation_panel.get_node_or_null("FacilitySectionTitle") as Label
    section.position = Vector2(466,217)
    section.size = Vector2(526,31)
    section.add_theme_font_size_override("font_size",19)
    section.clip_text = true
    section.tooltip_text = section.text
    var action := building_operation_panel.get_node_or_null("FacilityOverviewAction") as Button
    action.position = Vector2(1000,217)
    action.size = Vector2(232,31)
    var nav := building_operation_panel.get_node_or_null("FacilityStandardNav") as HBoxContainer
    if nav != null:
        nav.position = Vector2(24,84)
        nav.size = Vector2(528,40)
        for child in nav.get_children():
            if child is Button:
                child.custom_minimum_size = Vector2(168,40)
    var ornament := building_operation_panel.get_node_or_null("Facility04Lotus") as TextureRect
    if ornament == null:
        ornament = _facility04_picture(building_operation_panel,IMPERIAL_UI02.texture("ui/lotus_divider"),Vector2(220,42))
        ornament.name = "Facility04Lotus"
        ornament.modulate.a = 0.65
    ornament.position = Vector2(796,81)
    ornament.size = Vector2(220,42)
    ornament.hide() # Reserve the navigation line for the actual controls.
    var picker := building_operation_panel.get_node_or_null("MineOreHero") as HBoxContainer
    if picker != null:
        picker.position = Vector2(466,254)
        picker.size = Vector2(764,60)
        for raw_button in picker.get_children():
            var button := raw_button as Button
            if button == null:
                continue
            button.custom_minimum_size = Vector2(0,60)
            button.alignment = HORIZONTAL_ALIGNMENT_CENTER
            button.add_theme_font_size_override("font_size",14)
    var top := 334 if has_picker else 254
    building_operation_scroll.position = Vector2(466,top)
    building_operation_scroll.size = Vector2(764,684-top)
    building_operation_content.custom_minimum_size.x = 734
    building_management_container.custom_minimum_size.x = 734
    building_operation_live_panel.position = Vector2(464,254)
    building_operation_live_panel.size = Vector2(770,430)
    # The outer reading surface is already the panel. Remove the second large ivory box.
    var live_surface := StyleBoxFlat.new()
    live_surface.bg_color = Color(0,0,0,0)
    building_operation_live_panel.add_theme_stylebox_override("panel",live_surface)
    building_operation_live_scroll.position = Vector2(2,4)
    building_operation_live_scroll.size = Vector2(764,422)
    building_operation_live_content.custom_minimum_size.x = 724
    if _cj01_active():
        var profile := _review_art_profile()
        var body: Font = SECT_UI_THEME.profile_font(profile,"body")
        CJ02_LIVING.native_scroll(building_operation_scroll,body,profile)
        CJ02_LIVING.native_scroll(building_operation_live_scroll,body,profile)
    if building_operation_metrics != null:
        building_operation_metrics.position = Vector2(24,132)
        var hud: Dictionary = _review_art_profile().section("hud") if _cj01_active() else {}
        var metric_height: float = float(hud.get("metric_height",68))
        building_operation_metrics.size = Vector2(1224,metric_height)
        for metric in building_operation_metrics.get_children():
            if metric is Control:
                metric.custom_minimum_size.y = metric_height
            var value := metric.find_child("MetricValue",true,false) as Label
            if value != null:
                value.autowrap_mode = TextServer.AUTOWRAP_OFF
                value.add_theme_font_size_override("font_size",int(hud.get("value_px",23)))

# UI04 PREMIUM FACILITY. Read-only projection from the one selected BuildingState.
# All selection/commands use the inherited scene controls; no new job or recipe authority.
func _facility04_accent() -> Color:
    match selected_building:
        SectMapPresentation.DEST_MINE: return Color("bc9855")
        SectMapPresentation.DEST_LINH_FOREST: return Color("75985f")
        SectMapPresentation.DEST_SPIRIT_FIELD: return Color("6b9f84")
        SectMapPresentation.DEST_ALCHEMY_HALL: return Color("c39a57")
        SectMapPresentation.DEST_FORGE: return Color("ba8053")
    return Color("c9ab67")

func _facility04_heading() -> String:
    match selected_building:
        SectMapPresentation.DEST_MINE: return "MẠCH QUẶNG & KHAI THÁC"
        SectMapPresentation.DEST_LINH_FOREST: return "LINH MỘC & THU HOẠCH"
        SectMapPresentation.DEST_SPIRIT_FIELD: return "LINH DƯỢC & Ô TRỒNG"
        SectMapPresentation.DEST_ALCHEMY_HALL: return "ĐAN PHƯƠNG & LÒ ĐAN"
        SectMapPresentation.DEST_FORGE: return "BẢN VẼ & LÒ RÈN"
    return "VẬN HÀNH"

func _facility04_primary_label() -> String:
    match selected_building:
        SectMapPresentation.DEST_MINE: return "Điều đội khai khoáng"
        SectMapPresentation.DEST_LINH_FOREST: return "Điều đội thu hoạch"
        SectMapPresentation.DEST_SPIRIT_FIELD: return "Quản lý linh điền"
        SectMapPresentation.DEST_ALCHEMY_HALL: return "Chọn đan phương"
        SectMapPresentation.DEST_FORGE: return "Chế tạo trang bị"
    return "Điều hành"

func _facility04_picture(parent: Node, texture: Texture2D, extent: Vector2) -> TextureRect:
    var picture := TextureRect.new()
    picture.texture = texture
    picture.custom_minimum_size = extent
    picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(picture)
    return picture

func _production_raster_texture(id: StringName) -> Texture2D:
    if _cj01_active():
        var native: Texture2D = CJ02_LIVING.native_item(id,_review_art_profile())
        if native != null:
            return native
    var painted: Texture2D = IMPERIAL_UI02.item(id)
    if painted == null:
        var medicine := MedicineCatalogueV2.definition(id)
        var family := StringName(medicine.get("pill_family",""))
        if family == MedicineCatalogueV2.FAMILY_HEAL:
            painted = IMPERIAL_UI02.texture("resources/jade_pills")
        elif family == MedicineCatalogueV2.FAMILY_BODY:
            painted = IMPERIAL_UI02.texture("resources/fire_core")
        elif family == MedicineCatalogueV2.FAMILY_BREAK:
            painted = IMPERIAL_UI02.texture("resources/spirit_flask")
        elif not medicine.is_empty():
            painted = IMPERIAL_UI02.texture("resources/blue_orb")
    if painted == null:
        # Refined items keep the real parent material artwork until their
        # own approved masters exist; the full name identifies the product.
        var base := ResourceRegistry.v3_refined_base(id)
        if not base.is_empty():
            painted = IMPERIAL_UI02.item(StringName(base))
        elif ResourceRegistry.v3_crop_grade(id)>0:
            painted = FIELD_V9_PAINT.icon_for(str(ResourceRegistry.v3_crop_base(id)))
        elif ResourceRegistry.V3_SPECIAL_HERBS.has(str(id)) or selected_building==SectMapPresentation.DEST_SPIRIT_FIELD:
            painted = FIELD_V9_PAINT.icon_for(str(id))
    return painted if painted!=null else IMPERIAL_UI02.texture("resources/cargo")

func _production_input_row(parent: Node, job: Dictionary, output_icon: Texture2D) -> void:
    var exact: Dictionary = job.get("inputs_v3",{})
    var inputs: Dictionary = exact if not exact.is_empty() else job.get("inputs",{})
    if inputs.is_empty():
        return
    var line := HBoxContainer.new()
    line.name = "ProductionInputOutput"
    line.add_theme_constant_override("separation",3)
    parent.add_child(line)
    var keys: Array = inputs.keys()
    keys.sort()
    for i in range(mini(2,keys.size())):
        var key: StringName = StringName(keys[i])
        _facility04_picture(line,_production_raster_texture(key),Vector2(20,20))
        var amount := _facility_dash_label(line,str(inputs[keys[i]]),11)
        amount.tooltip_text = ResourceRegistry.new().display_name(key)+" ×"+str(inputs[keys[i]])
    if keys.size()>2:
        _facility_dash_label(line,"+%d" % (keys.size()-2),11)
    _facility_dash_label(line,"→",13)
    _facility04_picture(line,output_icon if output_icon!=null else IMPERIAL_UI02.texture("resources/cargo"),Vector2(22,22))
    line.tooltip_text = FORGE_ROOM.input_text(job)
    line.mouse_filter = Control.MOUSE_FILTER_PASS

func _facility04_metric(title: String, amount: String, kind: String) -> void:
    var panel := PanelContainer.new()
    panel.name = "MetricCard"
    panel.set_meta("ui03_owned_card",true)
    panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    panel.custom_minimum_size = Vector2(0,68)
    var style := IMPERIAL_UI02.surface_style("metric")
    style.set_corner_radius_all(7)
    style.shadow_size = 0
    style.content_margin_left = 10
    style.content_margin_right = 8
    style.content_margin_top = 5
    style.content_margin_bottom = 5
    panel.add_theme_stylebox_override("panel",style)
    building_operation_metrics.add_child(panel)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",8)
    panel.add_child(row)
    var key := str({"worker":"facilities/disciple","upgrade":"resources/gold_orb","timer":"resources/manual","resource":"resources/cargo"}.get(kind,"resources/cargo"))
    if title.begins_with("Ô TRỒNG"):
        key="resources/herb"
    elif title=="BẢN VẼ HIẾM":
        key="resources/manual"
    elif title=="HỖ TRỢ RÈN":
        key="resources/sword"
    elif title in ["MẺ ĐÃ XONG","ĐÃ XONG"]:
        key="facilities/warehouse"
    elif title=="LÀM / ĐƠN":
        key="facilities/forge"
    var metric_texture := IMPERIAL_UI02.texture(key)
    if _cj01_active():
        var icon_keys: Dictionary = _review_art_profile().section("hud").get("metric_icon_keys",{})
        var art_key := str(icon_keys.get(kind,""))
        if not art_key.is_empty() and _cj01_texture(art_key) != null:
            metric_texture = _cj01_texture(art_key)
    var metric_icon := _facility04_picture(row,metric_texture,Vector2(32,32))
    metric_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    panel.tooltip_text = title+" · "+amount
    if _neo_alchemy_active():
        style.bg_color = Color("30434b")
        style.set_border_width_all(0)
        style.border_width_right = 1
        style.border_color = Color("607781")
        style.set_corner_radius_all(0)
        if _cj01_active():
            style.bg_color = Color("3e666b")
            style.border_color = Color("a8c2be")
    var col := VBoxContainer.new()
    col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    col.add_theme_constant_override("separation",0)
    row.add_child(col)
    var caption := _facility_dash_label(col,title,12,Color("d9d0b6"))
    caption.clip_text = true
    caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    caption.tooltip_text = title
    var value := _facility_dash_label(col,amount,23,Color("ead09a"))
    value.name = "MetricValue"
    value.clip_text = true
    value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    value.tooltip_text = amount
    if _neo_alchemy_active():
        caption.add_theme_color_override("font_color",Color("bdd0d1"))
        value.add_theme_color_override("font_color",Color("edf4f2"))
    if _cj01_active():
        var profile := _review_art_profile()
        var hud: Dictionary = profile.section("hud")
        panel.add_theme_stylebox_override("panel",CJ02_LIVING.native_metric_style(profile))
        panel.custom_minimum_size.y = float(hud.get("metric_height",68))
        row.add_theme_constant_override("separation",int(hud.get("gap",8)))
        metric_icon.custom_minimum_size = Vector2.ONE*float(hud.get("icon_px",32))
        caption.add_theme_color_override("font_color",profile.tint("metric_caption"))
        caption.add_theme_font_size_override("font_size",int(hud.get("caption_px",12)))
        value.add_theme_color_override("font_color",profile.tint("metric_value"))
        value.add_theme_font_size_override("font_size",int(hud.get("value_px",23)))
        _cj01_tooltip(panel)

func _facility04_jobs(site: BuildingState) -> Array:
    if site == null:
        return []
    var system := BuildingSystem.new()
    match site.building_type:
        BuildingSystem.TYPE_MINE, BuildingSystem.TYPE_LINH_FOREST:
            return system.resource_timer_jobs(site)
        BuildingSystem.TYPE_ALCHEMY_HALL:
            return system.alchemy_jobs(state,site)
        BuildingSystem.TYPE_R24_FORGE:
            return Array(site.production_state.get("jobs",[]))
    return []

func _facility04_job_status(job: Dictionary) -> String:
    if not str(job.get("blocked_reason","")).is_empty():
        return "Tạm dừng"
    if not job.has("finish_tick"):
        return "Chưa có ETA"
    var finish := int(job["finish_tick"])
    if finish <= state.tick:
        return "Chờ ghi nhận"
    if int(job.get("started_tick",state.tick)) > state.tick:
        return "Chờ bắt đầu"
    return "Còn %d phút" % (finish-state.tick)

func _facility04_job_fraction(job: Dictionary) -> float:
    # R24 orders already persist actual active-work ticks, including pauses.
    if int(job.get("work_total_ticks",0))>0:
        return clampf(float(job.get("work_done_ticks",0))/float(job["work_total_ticks"]),0.0,1.0)
    if not job.has("finish_tick") or not job.has("started_tick"):
        return 0.0
    var start := int(job["started_tick"])
    var finish := int(job["finish_tick"])
    return clampf(float(state.tick-start)/float(maxi(1,finish-start)),0.0,1.0)

func _review_progress_skin(bar: ProgressBar) -> void:
    if _cj01_active():
        var profile := _review_art_profile()
        CJ02_LIVING.native_progress(bar,SECT_UI_THEME.profile_font(profile,"body"),profile)
    else:
        IMPERIAL_UI02.skin_progress(bar)

func _facility04_bar(parent: Node, fraction: float) -> ProgressBar:
    var bar := ProgressBar.new()
    bar.min_value = 0.0
    bar.max_value = 100.0
    bar.value = clampf(fraction,0.0,1.0)*100.0
    bar.custom_minimum_size.y = 9
    bar.show_percentage = false
    _review_progress_skin(bar)
    parent.add_child(bar)
    return bar

func _facility04_job_grid(parent: Node, site: BuildingState, jobs: Array, heading: String, overview: bool) -> void:
    var row := HBoxContainer.new()
    parent.add_child(row)
    var title := _facility_dash_label(row,"%s  ·  %d" % [heading,jobs.size()],17)
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    if overview:
        var more := Button.new()
        more.text = "Tất cả ›"
        more.custom_minimum_size = Vector2(105,28)
        IMPERIAL_UI02.skin_navigation(more,false)
        more.pressed.connect(_facility_set_tab.bind(2))
        row.add_child(more)
    if jobs.is_empty():
        _facility_dash_empty_state(parent,
            "resources/jade_pills" if site.building_type == BuildingSystem.TYPE_ALCHEMY_HALL else "resources/manual",
            "Chưa có mẻ đang thực hiện",
            "Khi có đệ tử nhận việc, tiến độ và thành phẩm thực tế sẽ xuất hiện tại đây.",
            "Mở Điều hành",Callable(self,"_facility_set_tab").bind(1))
        return
    var mine := site.building_type == BuildingSystem.TYPE_MINE
    var columns := 1 if site.building_type == BuildingSystem.TYPE_ALCHEMY_HALL else (2 if site.building_type == BuildingSystem.TYPE_R24_FORGE else 3)
    var grid := _facility_dash_grid(parent,columns)
    grid.name = "Facility04Jobs"
    var kinds := {"build":"Xây dựng","craft":"Rèn","specialized":"Rèn chuyên sâu","chase":"Rèn cao phẩm","enhance":"Cường hóa","enhance_crystal":"Huyền Tinh","enhance_ward":"Hộ Luyện Phù","research":"Nghiên cứu","learn":"Học bản vẽ","rare_learn":"Bản vẽ hiếm","upgrade":"Nâng cấp","inscribe":"Khắc phù","v3_refine_material":"Tinh luyện","v3_field_tool":"Chế công cụ","promote":"Tấn phẩm","ascend":"Thăng cấp","transfer":"Chuyển cường hóa","reroll":"Tẩy luyện","refine":"Tinh chỉnh"}
    var shown := 0
    for raw in jobs:
        if not raw is Dictionary:
            continue
        if overview and shown >= 6:
            break
        var job: Dictionary = raw
        var worker: DiscipleState = state.disciples.get(StringName(job.get("worker_id","")))
        var name := worker.display_name if worker != null else "Chưa rõ thợ"
        var output := StringName(job.get("output_resource_id",job.get("resource_id","")))
        var kind := str(job.get("kind",""))
        var headline := ResourceRegistry.new().display_name(output) if output != &"" else str(kinds.get(kind,kind if not kind.is_empty() else "Công việc"))
        var secondary := "×%d" % int(job.get("output_quantity",0)) if output != &"" else ""
        if site.building_type in [BuildingSystem.TYPE_MINE,BuildingSystem.TYPE_LINH_FOREST]:
            secondary = "×%d đv" % int(job["v3_output_units"]) if job.has("v3_output_units") else ("×%d lô" % int(job.get("output_quantity",0)))
        var icon: Texture2D
        if site.building_type == BuildingSystem.TYPE_R24_FORGE:
            var template := R24EarnedGear.definition(str(job.get("template_id","")))
            secondary = str(template.get("name",""))
            if int(job.get("v3_grade",0))>0:
                secondary += " · Q%d"%int(job["v3_grade"])
            if kind in ["v3_refine_material","v3_field_tool"]:
                output=StringName(job.get("template_id",""))
                secondary=ResourceRegistry.new().display_name(output)+" · ×%d"%int(job.get("v3_output_units",0))
            icon = IMPERIAL_UI02.texture("resources/manual" if kind in ["research","learn","rare_learn"] else "resources/sword")
        var card := _facility_dash_card(grid)
        var frame := card.get_parent() as PanelContainer
        frame.name = "Facility04Job_%d" % shown
        frame.custom_minimum_size = Vector2(0,108 if mine else 89)
        if mine:
            PREMIUM_MINE_PILOT.apply_card(frame)
        var header := HBoxContainer.new()
        header.add_theme_constant_override("separation",5)
        card.add_child(header)
        if output != &"" and (site.building_type != BuildingSystem.TYPE_R24_FORGE or kind in ["v3_refine_material","v3_field_tool"]):
            if mine:
                header.add_child(PREMIUM_MINE_PILOT.item_slot(output,42))
            elif site.building_type==BuildingSystem.TYPE_R24_FORGE:
                _facility04_picture(header,_production_raster_texture(output),Vector2(39,39))
            elif site.building_type==BuildingSystem.TYPE_ALCHEMY_HALL:
                _facility04_picture(header,_production_raster_texture(output),Vector2(44,44))
            else:
                header.add_child(ITEM_ART.icon(output,39))
        else:
            _facility04_picture(header,icon if icon != null else IMPERIAL_UI02.texture("resources/cargo"),Vector2(39,39))
        var text := VBoxContainer.new()
        text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        text.custom_minimum_size.x = 76 if mine else 90
        text.add_theme_constant_override("separation",0)
        header.add_child(text)
        var label := _facility_dash_label(text,headline,13)
        label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        label.max_lines_visible = 2
        label.tooltip_text = headline
        var extra := _facility_dash_label(text,secondary,14,Color("855f30"))
        extra.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        extra.max_lines_visible = 2
        extra.tooltip_text = secondary
        var status := _facility04_job_status(job)
        if site.building_type==BuildingSystem.TYPE_R24_FORGE and not AT13_BINDING.live_job(state,site,job) and status.begins_with("Còn"):
            status = "Chờ thợ"
        if mine:
            var worker_label := _facility_dash_label(card,name,13,Color("24443a"))
            worker_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            worker_label.tooltip_text = name
            var detail_row := HBoxContainer.new()
            card.add_child(detail_row)
            var timing := _facility_dash_label(detail_row,status,12,Color("a33d32") if status == "Tạm dừng" else Color("3e6857"))
            timing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            timing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            _facility_dash_label(detail_row,"%d%%" % int(_facility04_job_fraction(job)*100.0),12,Color("855f30"))
        else:
            var foot := _facility_dash_label(card,name+" · "+status,12,Color("a33d32") if status == "Tạm dừng" else Color("3e6857"))
            foot.clip_text = true
            foot.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
            foot.tooltip_text = foot.text
        _facility04_bar(card,_facility04_job_fraction(job))
        if site.building_type==BuildingSystem.TYPE_R24_FORGE:
            _production_input_row(card,job,_production_raster_texture(output) if output!=&"" else icon)
        frame.tooltip_text = headline+" "+secondary+"\n"+name+"\n"+status+"\n"+str(job.get("blocked_reason",""))
        if site.building_type==BuildingSystem.TYPE_R24_FORGE:
            frame.set_meta("forge_job_id",str(job.get("job_id","")))
            frame.tooltip_text+="\n"+FORGE_ROOM.input_text(job)
        shown += 1
    if overview and jobs.size() > shown:
        _facility_dash_label(parent,"+%d công việc trong Tình trạng" % (jobs.size()-shown),13,Color("5c6850"))

func _facility04_plot_grid(parent: Node, site: BuildingState) -> void:
    var plots := BuildingSystem.new().spirit_field_plots(state,site)
    var growing := 0
    var ready := 0
    for raw in plots:
        if raw is Dictionary and StringName(raw.get("status","")) == BuildingSystem.PLOT_GROWING:
            if bool(_field_plot_read(raw)["ready"]):
                ready += 1
            else:
                growing += 1
    var system := BuildingSystem.new()
    var v3:=system._v3_active(state)
    var overview:=parent.get_parent()!=null and str(parent.get_parent().name)=="FacilityDashboard"
    var summary:=_facility_dash_label(parent,"%d đang trồng   ·   %d chờ thu   ·   %d ô trống" % [growing,ready,maxi(0,plots.size()-growing-ready)],15 if v3 else 17)
    summary.name="FieldPlotSummary"
    if v3:
        parent.add_theme_constant_override("separation",4)
    if system._v3_active(state):
        var qi := system.v3_field_qi(state)
        var qi_card := _facility_dash_card(parent)
        var qi_row := HBoxContainer.new()
        qi_card.add_child(qi_row)
        _facility04_picture(qi_row,IMPERIAL_UI02.texture("resources/ling_stone"),Vector2(26,26))
        var source_label := _facility_dash_label(qi_row,"LINH KHÍ · Chưa xác định nguồn" if qi.is_empty() else "LINH KHÍ  %.1f / %.1f  ·  +%.1f/phút" % [float(qi["stored"])/1000.0,float(qi["capacity"])/1000.0,float(qi["flow"])/1000.0],14)
        source_label.name = "V3FieldQiReadout"
        source_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        _facility_dash_label(qi_row,"Khả dụng %d LT" % EconomySystem.new().r24_available_cash(state),12)
        if not qi.is_empty():
            _facility04_bar(qi_card,float(qi["stored"])/maxf(1.0,float(qi["capacity"])))
    var policy := _facility_dash_label(parent,_spirit_field_policy_label(site),12 if v3 else 13)
    policy.clip_text = true
    policy.tooltip_text = policy.text
    var grid := _facility_dash_grid(parent,4 if v3 else 6)
    grid.name = "Facility04Plots"
    grid.add_theme_constant_override("h_separation",5)
    grid.add_theme_constant_override("v_separation",5)
    for index in range(plots.size()):
        if not plots[index] is Dictionary:
            continue
        var plot: Dictionary = plots[index]
        var growing_now := StringName(plot.get("status","")) == BuildingSystem.PLOT_GROWING
        var crop := StringName(plot.get("crop_id",""))
        var crop_name := ResourceRegistry.new().display_name(crop) if crop != &"" else "Ô trống"
        var card := _facility_dash_card(grid)
        var frame := card.get_parent() as PanelContainer
        frame.name = "Facility04Plot_%02d" % (index+1)
        var read:=_field_plot_read(plot)
        var harvest_ready:=bool(read["ready"])
        var spent:=str(plot.get("r9_phase",""))=="v3_special_spent"
        var paper:=Color("f5e6bd") if harvest_ready else (Color("e7deca") if spent else (Color("e9f0d5") if growing_now else Color("eee5cb")))
        var edge:=Color("ba8c3d") if harvest_ready else (Color("a39878") if spent else (Color("81a475") if growing_now else Color("b5a87e")))
        frame.custom_minimum_size = Vector2(0,114 if v3 else 68)
        if v3:
            card.add_theme_constant_override("separation",1)
        var style := _art05_style(paper,edge,1,6)
        style.shadow_size = 0
        style.content_margin_left = 5
        style.content_margin_right = 5
        style.content_margin_top = 3
        style.content_margin_bottom = 3
        frame.add_theme_stylebox_override("panel",style)
        var top := HBoxContainer.new()
        top.add_theme_constant_override("separation",3)
        card.add_child(top)
        var icon_size:=22 if v3 else 27
        if crop != &"":
            var plant_icon:=FIELD_V9_PAINT.icon_for(str(crop))
            if plant_icon!=null:
                _facility04_picture(top,plant_icon,Vector2(icon_size,icon_size))
            else:
                _facility04_picture(top,_production_raster_texture(crop),Vector2(icon_size,icon_size))
        else:
            _facility04_picture(top,IMPERIAL_UI02.texture("resources/herb"),Vector2(icon_size,icon_size)).modulate.a = 0.38
        var preference:=StringName(site.production_state.get("plot_crop_preferences",{}).get(str(plot.get("plot_id","")),""))
        var name_text:=crop_name if growing_now else (ResourceRegistry.new().display_name(preference) if preference!=&"" else "Theo nhu cầu")
        var heading:="%02d · %s"%[index+1,name_text] if v3 else "%02d"%(index+1)
        if v3 and overview:
            var open:=Button.new()
            open.name="FieldPlotOpen_%02d"%(index+1)
            open.text=heading+"  ›"
            open.tooltip_text="Mở điều hành đúng ô "+str(plot.get("plot_id",""))
            open.clip_text=true
            open.size_flags_horizontal=Control.SIZE_EXPAND_FILL
            open.custom_minimum_size=Vector2(0,24)
            _facility04_action_skin(open,false)
            open.add_theme_font_size_override("font_size",12)
            open.alignment=HORIZONTAL_ALIGNMENT_LEFT
            open.pressed.connect(_field_overview_open_plot.bind(site.id,str(plot.get("plot_id",""))))
            top.add_child(open)
        else:
            var number:=_facility_dash_label(top,heading,12 if v3 else 16,Color("3d6751"))
            number.size_flags_horizontal=Control.SIZE_EXPAND_FILL
            number.clip_text=v3
            number.tooltip_text=heading
        if v3:
            var illustration := FIELD_LIVING_PLOT_ART.new() as Control
            illustration.name = "FieldLivingPlotArt"
            illustration.custom_minimum_size = Vector2(0,52)
            illustration.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
            card.add_child(illustration)
            illustration.call("bind_plot",state,site,plot)
        var status := str(read["text"])
        var caption := _facility_dash_label(card,status,12)
        caption.clip_text = true
        caption.tooltip_text = status
        if harvest_ready:
            caption.add_theme_color_override("font_color",Color("865b20"))
        if v3:
            var env: Dictionary = site.production_state.get("v3_plot_environment",{}).get(str(plot.get("plot_id","")),{})
            var frozen: Dictionary = plot.get("v3_environment",{})
            var showing_frozen := growing_now and not frozen.is_empty()
            var current: Dictionary = frozen if showing_frozen else env
            var caption_text := "Đất %d · %s" % [int(current.get("soil",0)),_field_technique_display(str(current.get("technique","normal")))]
            var soil_caption := _facility_dash_label(card,caption_text,11)
            soil_caption.clip_text = true
            soil_caption.tooltip_text = ("Mẻ hiện tại: " if showing_frozen else "Vụ sau: ")+caption_text
            if growing_now and not showing_frozen:
                soil_caption.tooltip_text += "\nChưa có thông tin môi trường đã chốt của mẻ này."
            if showing_frozen:
                soil_caption.tooltip_text += "\nVụ sau: Đất %d · %s" % [int(env.get("soil",0)),_field_technique_display(str(env.get("technique","normal")))]
                soil_caption.tooltip_text += "\nKhí cụ đã chốt của mẻ: bậc %d" % int(frozen.get("tool_grade",0))
        var progress := _facility04_job_fraction(plot) if growing_now and str(plot.get("r9_phase","")) != "v3_special_spent" else 0.0
        if system._v3_active(state):
            progress = FIELD_LIVING_PLOT_ART.progress_fraction(plot,state.tick)
        _facility04_bar(card,progress)
        var actor: DiscipleState = state.disciples.get(StringName(plot.get("assigned_worker_id","")))
        frame.tooltip_text = "%s · %s\n%s" % [crop_name,status,actor.display_name if actor != null else "Không giữ đệ tử"]
        frame.mouse_filter = Control.MOUSE_FILTER_PASS

# A plot card only selects the existing canonical advanced control.
# No new order signal or direct simulation write is introduced here.
func _field_overview_open_plot(site_id: StringName,plot_id: String) -> void:
    var site:=_facility_dashboard_site()
    if site==null or site.id!=site_id or selected_building!=SectMapPresentation.DEST_SPIRIT_FIELD:
        return
    var picker:=building_management_container.find_child("V3FieldPlot",true,false) as OptionButton
    if picker==null:
        return
    for i in range(picker.item_count):
        if str(picker.get_item_metadata(i))==plot_id:
            picker.select(i)
            picker.item_selected.emit(i)
            _facility_set_tab(1)
            _facility_actions_set("advanced")
            building_operation_scroll.call_deferred("ensure_control_visible",picker)
            return

# IR03 — retained seed counts and owned tools, with existing native routes.
# Do not initialize plots, buy seeds, or equip a tool from this read surface.
func _ir03_seed_and_tool_summary(parent: Node, site: BuildingState) -> void:
    var card := _facility_dash_card(parent)
    var head := HBoxContainer.new()
    card.add_child(head)
    _facility04_picture(head,IMPERIAL_UI02.texture("resources/herb"),Vector2(30,30))
    var label := _facility_dash_label(head,"HẠT GIỐNG & KHÍ CỤ",15)
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var open := Button.new()
    open.text = "Đất & giống ›"
    open.custom_minimum_size = Vector2(140,32)
    _facility04_action_skin(open,false)
    open.pressed.connect(_ir03_open_environment)
    head.add_child(open)
    var seeds: Dictionary = site.production_state.get("r9_seeds",{})
    var grid := _facility_dash_grid(card,3)
    for crop in spirit_crop_registry.eligible_crop_ids(site.level):
        if BuildingSystem.new()._v3_material(state,crop).is_empty():
            continue
        var entry := _facility_dash_card(grid)
        var row := HBoxContainer.new()
        entry.add_child(row)
        var art: Texture2D = FIELD_V9_PAINT.icon_for(str(crop))
        _facility04_picture(row,art if art != null else IMPERIAL_UI02.texture("resources/herb"),Vector2(30,30))
        var name := _facility_dash_label(row,spirit_crop_registry.display_name(crop),12)
        name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        _facility_dash_label(entry,"%d hạt trong kho giống" % int(seeds.get(str(crop),0)),13,Color("235b4d"))
    var tools := _facility_dash_grid(card,3)
    var wh := WarehouseSystem.new()
    for raw in ResourceRegistry.V3_FIELD_TOOL_IDS:
        var id := StringName(raw)
        _facility_dash_resource(tools,id,str(wh.v3_available_quantity(state,id)),"Khí cụ khả dụng",true)
    var note := _facility_dash_label(card,"Nhân giống, cải tạo đất và trang bị khí cụ dùng các lệnh hiện hữu; không thay mẻ đã nhận.",12)
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _ir03_open_environment() -> void:
    _facility_set_tab(1)
    _facility_actions_set("advanced")

func _facility04_forge_header(parent: Node, site: BuildingState) -> void:
    var grid := _facility_dash_grid(parent,2)
    var jobs := _facility04_jobs(site)
    var research := 0
    var crafting := 0
    var refining := 0
    for raw in jobs:
        if not raw is Dictionary:
            continue
        match AT13_BINDING.forge_activity(str(raw.get("kind",""))):
            "study": research+=1
            "material": refining+=1
            "craft","enhance": crafting+=1
    for entry in [["resources/manual","NGHIÊN CỨU / HỌC",str(research)],["resources/ore","TINH LUYỆN",str(refining)],["resources/sword","CHẾ TẠO / CƯỜNG HÓA",str(crafting)],["resources/gold_orb","BẢN VẼ HIẾM",str(Dictionary(site.production_state.get("rare_blueprints",{})).size())]]:
        var card := _facility_dash_card(grid)
        var row := HBoxContainer.new()
        card.add_child(row)
        _facility04_picture(row,IMPERIAL_UI02.texture(str(entry[0])),Vector2(44,44))
        var labels := VBoxContainer.new()
        labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(labels)
        var label := _facility_dash_label(labels,str(entry[1]),12)
        label.clip_text = true
        label.tooltip_text = str(entry[1])
        _facility_dash_label(labels,str(entry[2]),22,Color("855f30"))

func _facility04_worker_jobs(site: BuildingState) -> Dictionary:
    var result: Dictionary = {}
    if site == null:
        return result
    for raw in _facility04_jobs(site):
        if raw is Dictionary:
            var id := str(raw.get("worker_id",""))
            if not id.is_empty():
                var status: String = _facility04_job_status(raw)
                if site.building_type==BuildingSystem.TYPE_R24_FORGE and not AT13_BINDING.live_job(state,site,raw) and status.begins_with("Còn"):
                    status = "Chờ thợ"
                result[id] = status
            var mentor := str(raw.get("mentor_id",""))
            if not mentor.is_empty():
                result[mentor] = "Truyền nghề"
    if site.building_type == BuildingSystem.TYPE_SPIRIT_FIELD:
        for plot in BuildingSystem.new().spirit_field_plots(state,site):
            if plot is Dictionary and StringName(plot.get("status","")) == BuildingSystem.PLOT_GROWING:
                var id := str(plot.get("assigned_worker_id",""))
                if not id.is_empty():
                    result[id] = str(_field_plot_read(plot)["text"])
    return result

func _facility04_worker_status(actor: DiscipleState, site: BuildingState, work: Dictionary) -> String:
    if work.has(str(actor.id)):
        return str(work[str(actor.id)])
    if actor.injury_level != 0 or actor.hp <= 0.0:
        return "Bị thương"
    if actor.region_id != &"sect":
        return "Ngoại môn"
    if site != null and StringName(actor.work_cycle_state.get("building_id","")) == site.id:
        return "Đang vận chuyển"
    if site != null and _facility_dash_worker_ids(site).has(actor.id):
        return "Chờ việc"
    return "Chưa phân công"

func _facility04_prof_level(actor: DiscipleState, site: BuildingState) -> int:
    if site == null:
        return 0
    var profession := StringName(BuildingSystem.new().definition_for(site).get("profession_id",""))
    if site.building_type == BuildingSystem.TYPE_R24_FORGE:
        profession = WorkforceSystem.PROF_FORGING
    return WorkforceSystem.new().profession_level_for_state(state,actor,profession) if profession != &"" else 0

# CI355: the painted gold button is an ornamental silhouette, not a
# readable filled control at 36px. Keep the approved painted icons/frames,
# and use a solid antique-gold interaction surface with a visible focus ring.
func _facility04_action_skin(button: Button, primary: bool) -> void:
    CJ02_LIVING.restore_button_skin(button)
    if _cj01_active():
        CJ02_LIVING.remember_button_skin(button)
        # Avoid the legacy ornate button whose minimum slice exceeds the row.
        _cj01_button(button,primary,false)
        button.custom_minimum_size.y = maxf(48.0,button.custom_minimum_size.y)
        button.clip_text = true
        if button.tooltip_text.is_empty():
            button.tooltip_text = button.text
        return
    if primary:
        IMPERIAL_UI02.skin_button(button,true)
    else:
        IMPERIAL_UI02.skin_navigation(button,false)
    button.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
    button.add_theme_font_size_override("font_size",maxi(14,button.get_theme_font_size("font_size")))
    button.custom_minimum_size.y = maxi(36,int(button.custom_minimum_size.y))

func _facility04_portrait_style(button: Button, selected: bool) -> void:
    if _cj01_active():
        CJ02_LIVING.native_portrait(button,selected,_review_art_profile())
        return
    for mode in ["normal","hover","pressed","focus"]:
        var style := _art05_style(Color("294b40") if selected else Color("12322e"),Color("e3c078") if selected or mode == "hover" else Color("668c74"),2 if selected else 1,7)
        if mode == "focus":
            style.draw_center = false
        style.shadow_size = 0
        button.add_theme_stylebox_override(mode,style)

func _facility04_portrait(parent: Node, actor: DiscipleState, site: BuildingState, work: Dictionary, selected: bool, extent: Vector2) -> Button:
    var button := Button.new()
    button.set_meta("ui04_portrait",true)
    button.set_meta("ui04_selected",selected)
    button.custom_minimum_size = extent
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _facility04_portrait_style(button,selected)
    parent.add_child(button)
    var col := VBoxContainer.new()
    col.mouse_filter = Control.MOUSE_FILTER_IGNORE
    col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    col.offset_left = 4
    col.offset_top = 3
    col.offset_right = -4
    col.offset_bottom = -3
    col.add_theme_constant_override("separation",0)
    button.add_child(col)
    var stage := Control.new()
    stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var mine := site != null and site.building_type == BuildingSystem.TYPE_MINE
    stage.custom_minimum_size.y = (82 if extent.y >= 145 else 68) if mine else (56 if extent.y <= 100 else 71)
    col.add_child(stage)
    var ring := _facility04_picture(stage,IMPERIAL_UI02.texture("ui/portrait_ring"),Vector2.ZERO)
    ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ring.modulate.a = 0.78 if selected else 0.45
    var texture := _disciple_visual_portrait_texture(actor)
    var avatar := _facility04_picture(stage,texture if texture != null else IMPERIAL_UI02.glyph("worker"),Vector2.ZERO)
    avatar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    avatar.offset_top = 1
    avatar.offset_bottom = -1
    if _cj01_active() and _cj01_texture("portrait_frame") != null:
        var portrait: Dictionary = _review_art_profile().section("item_presentation").get("portrait",{})
        ring.texture = _cj01_texture("portrait_frame")
        ring.modulate.a = float(portrait.get("selected_alpha" if selected else "normal_alpha",0.9))
        var margins: Array = portrait.get("avatar_inset",[5,6,5,6])
        avatar.offset_left = float(margins[0])
        avatar.offset_top = float(margins[1])
        avatar.offset_right = -float(margins[2])
        avatar.offset_bottom = -float(margins[3])
        if bool(portrait.get("ring_above_avatar",false)):
            stage.move_child(ring,stage.get_child_count()-1)
    var name := _facility_dash_label(col,actor.display_name,13,Color("f4e6c6"))
    if _cj01_active():
        name.add_theme_color_override("font_color",_review_art_profile().tint("portrait_name"))
    name.clip_text = not mine
    name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    if mine:
        name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        name.custom_minimum_size.y = 32
        name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        name.tooltip_text = actor.display_name
    var status := _facility04_worker_status(actor,site,work)
    var note := _facility_dash_label(col,status,11,Color("a7e0b5") if work.has(str(actor.id)) else Color("e3be7d"))
    if _cj01_active():
        note.add_theme_color_override("font_color",_review_art_profile().tint("portrait_work" if work.has(str(actor.id)) else "portrait_idle"))
    note.clip_text = not mine
    note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    if mine:
        note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    if extent.y > 100 and (not mine or extent.y >= 145):
        var level := _facility_dash_label(col,"Nghề Lv%d" % _facility04_prof_level(actor,site),11,Color("b8caba"))
        if _cj01_active():
            level.add_theme_color_override("font_color",_review_art_profile().tint("portrait_level"))
        level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    button.tooltip_text = "%s · Nghề Lv%d · Thể lực %.0f\n%s" % [actor.display_name,_facility04_prof_level(actor,site),actor.stamina,status]
    return button

func _facility_portrait_page_size() -> int:
    return 4 if selected_building == SectMapPresentation.DEST_MINE else FACILITY_PORTRAIT_PAGE

func _facility04_open_crew(id: String) -> void:
    _facility_action_section = "crew"
    _facility_action_query = ""
    _facility_action_all = false
    _facility_action_page = 0
    _facility_action_worker = id
    var assigned := _facility_dash_worker_ids(_facility_dashboard_site())
    var sorted_ids: Array[String] = []
    for raw_id in assigned:
        if building_management_container.has_node("Person_"+str(raw_id)):
            sorted_ids.append(str(raw_id))
    sorted_ids.sort()
    var index := sorted_ids.find(id)
    if index >= 0:
        _facility_action_page = int(index/_facility_portrait_page_size())
    _facility_action_signature = ""
    _facility_set_tab(1)
    if not id.is_empty():
        _facility_actions_pick(id)

func _facility04_pack_actions() -> void:
    # Reparent actual Buttons only, never reconstruct signals or change IDs.
    if selected_building not in [SectMapPresentation.DEST_ALCHEMY_HALL,SectMapPresentation.DEST_FORGE]:
        return
    var recipes: Array[Button] = []
    var quality: Array[Button] = []
    var forge: Array[Button] = []
    var forge_names := ["Nghiên cứu bản vẽ","Học bản vẽ","Rèn phẩm 1–3","Rèn phẩm 3–5","Học bản vẽ hiếm","Rèn phẩm 4–6","Luyện Huyền Tinh theo cảnh giới bản vẽ","Chế Hộ Luyện Phù theo cảnh giới bản vẽ"]
    for child in building_management_container.get_children():
        if child is Button and not child is OptionButton and not child is CheckButton:
            var button := child as Button
            var key := str(button.name)
            if key.begins_with("SX02Recipe_") or key in ["SX01Recipe_HXD","SX01Recipe_TQD"]:
                recipes.append(button)
            elif key.begins_with("V57AlchemyQuality_Q"):
                quality.append(button)
            elif selected_building == SectMapPresentation.DEST_FORGE and button.text in forge_names:
                forge.append(button)
        elif selected_building == SectMapPresentation.DEST_FORGE and child is Label:
            # The real queue is already visible in the Mẻ tab. Avoid repeating
            # one unlocalized line per job above the existing order controls.
            var caption := child as Label
            if caption.text.contains(" · còn ") and caption.text.ends_with(" phút"):
                caption.set_meta("ui03_legacy_toolbar",true)
    _facility04_pack_button_grid(recipes,2,"resources/jade_pills","Facility04RecipeGrid")
    _facility04_pack_button_grid(quality,4,"resources/gold_orb","Facility04QualityGrid")
    _facility04_pack_button_grid(forge,2,"resources/manual","Facility04ForgeActions")

# Keep command controls before the repeated read-only overview. Reorder the
# actual original nodes; no new button handlers, recipe IDs or command path.
func _facility04_prioritize_production() -> void:
    if selected_building not in [SectMapPresentation.DEST_SPIRIT_FIELD,SectMapPresentation.DEST_ALCHEMY_HALL,SectMapPresentation.DEST_FORGE]:
        return
    var priority: Array[Node] = []
    var names: Array[String] = []
    if selected_building == SectMapPresentation.DEST_SPIRIT_FIELD:
        names = ["FacilityFieldPolicyGrid","FieldPolicySummary","FacilityPlotChoices","V3FieldWorker","V3FieldOrdinary","V3FieldNursery"]
    elif selected_building == SectMapPresentation.DEST_ALCHEMY_HALL:
        names = ["AlchemyRecipeToggle","SX01Enable","SX01RecipeMode","Facility04QualityGrid","Facility04RecipeGrid","R24AdvancedRecipePicker"]
    else:
        var found_worker := false
        for child in building_management_container.get_children():
            if child is OptionButton:
                if bool(child.get_meta("ui03_shared_worker",false)):
                    priority.append(child)
                    found_worker = true
                elif found_worker and child.item_count > 0:
                    var first := str(child.get_item_metadata(0))
                    if not R24EarnedGear.definition(first).is_empty():
                        priority.append(child)
                        break
        names = ["Facility04ForgeActions"]
    names.append("FacilityProductionControlsIntro")
    for key in names:
        var node := building_management_container.get_node_or_null(key)
        if node != null:
            priority.append(node)
    var index := 0
    for node in priority:
        node.set_meta("ui03_category","production")
        building_management_container.move_child(node,index)
        index += 1

func _facility04_pack_button_grid(buttons: Array[Button], columns: int, icon_key: String, node_name: String) -> void:
    if buttons.is_empty():
        return
    var grid := GridContainer.new()
    grid.name = node_name
    grid.columns = columns
    grid.add_theme_constant_override("h_separation",6)
    grid.add_theme_constant_override("v_separation",6)
    grid.set_meta("ui03_category",buttons[0].get_meta("ui03_category","production"))
    var index := buttons[0].get_index()
    building_management_container.add_child(grid)
    building_management_container.move_child(grid,index)
    for button in buttons:
        building_management_container.remove_child(button)
        button.custom_minimum_size = Vector2(0,48)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.icon = IMPERIAL_UI02.texture("resources/sword" if button.text.begins_with("Rèn") else icon_key)
        button.expand_icon = true
        button.add_theme_constant_override("icon_max_width",30)
        button.tooltip_text = button.text+"\n"+button.tooltip_text
        grid.add_child(button)

# Owner-selected PA01 pilot. Never replace the approved art until its real
# file imports. Scope is the existing Mine room, not MAP01 or another scene.
func _premium_mine_sync() -> void:
    var stage := building_operation_panel.get_node_or_null("BuildingOperationArtFrame/BuildingOperationArt") as Control
    if stage == null:
        return
    var pilot := stage.get_node_or_null("PremiumMinePilot") as Control
    var active := selected_building == SectMapPresentation.DEST_MINE and PREMIUM_MINE_PILOT.room_texture() != null
    var open_room:=building_operation_panel.get_node_or_null("MiningLivingRoom") as Control
    var entry:=building_operation_panel.get_node_or_null("MiningRoomEntry") as Button
    if not active:
        if pilot != null:
            pilot.hide()
        if entry!=null:
            entry.hide()
        if open_room!=null:
            _mining_close_room()
        return
    if entry==null:
        entry=Button.new()
        entry.name="MiningRoomEntry"
        entry.text="Vào mỏ  ·  Xem thợ"
        entry.add_theme_font_size_override("font_size",16)
        entry.pressed.connect(_mining_open_room)
        building_operation_panel.add_child(entry)
    entry.position=Vector2(24,492)
    entry.size=Vector2(416,29)
    IMPERIAL_UI02.skin_navigation(entry,true)
    entry.show()
    var caption:=building_operation_panel.get_node_or_null("FacilityArtworkCaption") as Label
    if caption!=null:
        caption.hide()
    if open_room!=null:
        open_room.call("sync_site",state,_facility_dashboard_site(),iso_world.imperial_living_bindings if _native_map_active() else {})
    if pilot == null:
        pilot = PREMIUM_MINE_PILOT.new()
        pilot.name = "PremiumMinePilot"
        stage.add_child(pilot)
        stage.move_child(pilot,0)
        pilot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        pilot.offset_left = 7
        pilot.offset_top = 7
        pilot.offset_right = -7
        pilot.offset_bottom = -7
    for key in ["MasterFacilityArt","ImperialFacilityPaintedHero","ImperialNativeModelInset","WorksiteIllustration","WorksiteIllustrationCaption","Art02FacilityAmbient","PremiumScenePicture","VIS08OriginalBuildingSprite","ASBuildV3FacilitySprite"]:
        var old := stage.get_node_or_null(key) as CanvasItem
        if old != null:
            old.hide()
    pilot.show()
    pilot.call("sync_jobs",state,_facility_dashboard_site())
    # Existing approved 9-slice artwork and existing real activity FX.
    # Avoid a second FX authority; the overlay remains an illustration only.
    var frame := stage.get_parent() as Panel
    if frame != null:
        var trim := IMPERIAL_UI02._style("ui/jade_panel",Vector4(34,60,34,35),Vector4(7,7,7,7))
        if trim != null:
            frame.add_theme_stylebox_override("panel",trim)

# Same existing management scene: no new Save, scheduler, building or map.

# Same canonical facility panel and actual admitted jobs; no second scene
# authority. The room art is explicitly illustrative until a native physical
# forge interior has a registered route/visibility receipt.
func _forge_room_sync() -> void:
    if building_operation_panel==null:
        return
    var site: BuildingState=_facility_dashboard_site() if selected_building==SectMapPresentation.DEST_FORGE else null
    var entry: Button=building_operation_panel.get_node_or_null("ForgeRoomEntry") as Button
    var active: bool=site!=null and site.building_type==BuildingSystem.TYPE_R24_FORGE and site.status==BuildingSystem.STATUS_ACTIVE
    if not active:
        if entry!=null:
            entry.hide()
        _forge_close_room()
        return
    if entry==null:
        entry=Button.new()
        entry.name="ForgeRoomEntry"
        entry.text="Xem xưởng & đệ tử  ›"
        entry.icon=IMPERIAL_UI02.glyph("map")
        entry.expand_icon=true
        entry.add_theme_constant_override("icon_max_width",24)
        entry.tooltip_text="Mở nội thất; chọn đơn thật để theo dõi đệ tử tại trạm."
        entry.add_theme_font_size_override("font_size",16)
        entry.pressed.connect(_forge_open_room)
        building_operation_panel.add_child(entry)
    entry.position=Vector2(24,509)
    entry.size=Vector2(416,34)
    IMPERIAL_UI02.skin_navigation(entry,true)
    entry.show()
    var caption: Label=building_operation_panel.get_node_or_null("FacilityArtworkCaption") as Label
    if caption!=null:
        caption.hide()
    var room: Control=building_operation_panel.get_node_or_null("ForgeLivingRoom") as Control
    if room!=null:
        room.call("sync_site",state,site,iso_world.imperial_living_bindings if _native_map_active() else {},iso_world.imperial_space.forge_b2.room_art() if _native_map_active() else {})

func _forge_open_room() -> void:
    if selected_building!=SectMapPresentation.DEST_FORGE or not _building_operation_is_open():
        return
    var site: BuildingState=_facility_dashboard_site()
    if site==null or site.status!=BuildingSystem.STATUS_ACTIVE or building_operation_panel.has_node("ForgeLivingRoom"):
        return
    var room:=FORGE_ROOM.new()
    building_operation_panel.add_child(room)
    room.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    room.back_requested.connect(_forge_close_room)
    room.map_requested.connect(_forge_focus_worker)
    room.sync_site(state,site,iso_world.imperial_living_bindings if _native_map_active() else {},iso_world.imperial_space.forge_b2.room_art() if _native_map_active() else {})

func _forge_close_room() -> void:
    if building_operation_panel==null:
        return
    var room: Node=building_operation_panel.get_node_or_null("ForgeLivingRoom")
    if room!=null:
        building_operation_panel.remove_child(room)
        room.queue_free()

func _forge_focus_worker(worker_id: String) -> void:
    if not _native_map_active() or state==null:
        return
    var job: Dictionary=AT13_BINDING.build_index(state).get(worker_id,{})
    var target: Dictionary=iso_world.imperial_living_bindings.get(worker_id,{})
    var worker: DiscipleState=state.disciples.get(StringName(worker_id))
    if worker==null or not bool(job.get("forge_live_job",false)) or str(target.get("job_id",""))!=str(job.get("job_id","")) or str(target.get("building_id",""))!=str(job.get("building_id","")) or not target.has("world"):
        return
    var foot: Vector2=target["world"]
    _close_building_operation_panel(true)
    if bool(target.get("forge_b2",false)):
        iso_world.imperial_space.forge_b2.roof_open=true
        iso_world.queue_redraw()
        if iso_viewport != null:
            iso_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
    _set_focus_target(foot,&"disciple",StringName(worker_id),worker.display_name,false)
    native_close_ids.assign([worker_id])
    native_close_kind="forge_work"
    var zoom_value: float=SectIsometricWorldV1.IMPERIAL_NATIVE_MAX_ZOOM
    _apply_camera(zoom_value,SectMapCamera.VIEW_RECT.get_center()-(foot-Vector2(0,38))*zoom_value,true)

func _mining_open_room() -> void:
    if selected_building!=SectMapPresentation.DEST_MINE or not _building_operation_is_open() or _facility_dashboard_site()==null:
        return
    var existing:=building_operation_panel.get_node_or_null("MiningLivingRoom") as Control
    if existing!=null:
        return
    var room:=MINING_ROOM.new()
    building_operation_panel.add_child(room)
    room.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    room.back_requested.connect(_mining_close_room)
    room.map_requested.connect(_mining_focus_worker)
    room.sync_site(state,_facility_dashboard_site(),iso_world.imperial_living_bindings if _native_map_active() else {})

func _mining_close_room() -> void:
    if building_operation_panel==null:
        return
    var room:=building_operation_panel.get_node_or_null("MiningLivingRoom")
    if room!=null:
        building_operation_panel.remove_child(room)
        room.queue_free()

func _hide_building_operation_panel() -> void:
    _mining_close_room()
    _forge_close_room()
    super._hide_building_operation_panel()

func _mining_focus_worker(worker_id: String) -> void:
    if not _native_map_active() or state==null:
        return
    var job: Dictionary=AT13_BINDING.build_index(state).get(worker_id,{})
    var target: Dictionary=iso_world.imperial_living_bindings.get(worker_id,{})
    var worker: DiscipleState=state.disciples.get(StringName(worker_id))
    if worker==null or not bool(job.get("mine_paid_job",false)) or str(target.get("job_id",""))!=str(job.get("job_id","")) or str(target.get("building_id",""))!=str(job.get("building_id","")) or not target.has("world"):
        return
    var foot: Vector2=target["world"]
    _close_building_operation_panel(true)
    _set_focus_target(foot,&"disciple",StringName(worker_id),worker.display_name,false)
    native_close_ids.assign([worker_id])
    native_close_kind="mining_work"
    var zoom_value:=SectIsometricWorldV1.IMPERIAL_NATIVE_MAX_ZOOM
    _apply_camera(zoom_value,SectMapCamera.VIEW_RECT.get_center()-(foot-Vector2(0,38))*zoom_value,true)

func _facility04_sync_fx() -> void:
    var stage := building_operation_panel.get_node_or_null("BuildingOperationArtFrame/BuildingOperationArt") as Control
    if stage == null:
        return
    # Existing real-activity bindings own visibility and mode. Reposition and
    # enlarge their source-derived FX away from the native inset; no fake spark
    # for research, no combat FX and no artificial completion receipt.
    for key in ["ImperialUI02FacilityFlow","ImperialUI02ForgeJob"]:
        var fx := stage.get_node_or_null(key) as Control
        if fx != null:
            fx.position = Vector2(maxf(10.0,stage.size.x*0.29-56.0),maxf(10.0,stage.size.y*0.58-54.0))
            fx.size = Vector2(128,128)

func _facility_dash_label(parent: Node, content: String, font_size: int, color: Color = Color("24443a")) -> Label:
    var label := Label.new()
    label.text = content
    label.set_meta("ui03_owned_label",true)
    label.custom_minimum_size.y = font_size+5
    label.autowrap_mode = TextServer.AUTOWRAP_OFF
    label.add_theme_font_size_override("font_size",font_size)
    var role: String = "strong" if font_size >= 18 else "body"
    label.add_theme_font_override("font",SECT_UI_THEME.profile_font(_review_art_profile(),role) if _cj01_active() else SECT_UI_THEME.font_face(role))
    label.add_theme_color_override("font_color",color)
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(label)
    return label

func _facility_dash_card(parent: Node) -> VBoxContainer:
    var card := PanelContainer.new()
    card.set_meta("ui03_owned_card",true)
    card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var style := IMPERIAL_UI02.surface_style("quiet")
    style.bg_color = Color("f7f1e3")
    style.border_color = Color("d1c6aa")
    style.set_border_width_all(1)
    style.shadow_size = 0
    style.content_margin_left = 10
    style.content_margin_right = 10
    style.content_margin_top = 6
    style.content_margin_bottom = 6
    card.add_theme_stylebox_override("panel",style)
    if selected_building == SectMapPresentation.DEST_MINE:
        PREMIUM_MINE_PILOT.apply_card(card)
        card.add_theme_stylebox_override("panel",style)
    if _cj01_active():
        card.add_theme_stylebox_override("panel",CJ02_LIVING.native_card_style(_review_art_profile()))
        _cj01_tooltip(card)
    parent.add_child(card)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation",4 if selected_building == SectMapPresentation.DEST_MINE else 3)
    if _cj01_active():
        box.add_theme_constant_override("separation",int(_review_art_profile().section("controls").get("card_gap",3)))
    card.add_child(box)
    return box

func _facility_dash_empty_state(parent: Node, icon_key: String, heading: String, detail: String, action_label: String = "", callback: Callable = Callable()) -> void:
    var box := _facility_dash_card(parent)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",10)
    box.add_child(row)
    var picture := TextureRect.new()
    picture.texture = IMPERIAL_UI02.texture(icon_key)
    picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    picture.custom_minimum_size = Vector2(52,52)
    picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
    row.add_child(picture)
    var text_stack := VBoxContainer.new()
    text_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    text_stack.add_theme_constant_override("separation",3)
    row.add_child(text_stack)
    _facility_dash_label(text_stack,heading,16,Color("263a32"))
    var note := _facility_dash_label(text_stack,detail,13,Color("77715f"))
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.custom_minimum_size.y = 32
    if callback.is_valid():
        var action := Button.new()
        action.text = action_label
        action.custom_minimum_size = Vector2(0,36)
        _facility04_action_skin(action,true)
        action.pressed.connect(callback)
        box.add_child(action)

func _facility_dash_grid(parent: Node, columns: int) -> GridContainer:
    var grid := GridContainer.new()
    grid.columns = columns
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation",8)
    grid.add_theme_constant_override("v_separation",6)
    parent.add_child(grid)
    return grid

func _facility_dash_resource(parent: Node, id: StringName, value: String, detail: String, good: bool = true) -> void:
    var card := _facility_dash_card(parent)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",8)
    card.add_child(row)
    if selected_building==SectMapPresentation.DEST_MINE:
        row.add_child(PREMIUM_MINE_PILOT.item_slot(id,52))
    elif _cj01_active():
        row.add_child(CJ02_LIVING.native_item_slot(_production_raster_texture(id),_review_art_profile()))
    elif selected_building in [SectMapPresentation.DEST_SPIRIT_FIELD,SectMapPresentation.DEST_FORGE] or not ResourceRegistry.v3_refined_base(id).is_empty() or ResourceRegistry.v3_crop_grade(id)>0 or ResourceRegistry.V3_SPECIAL_HERBS.has(str(id)):
        _facility04_picture(row,_production_raster_texture(id),Vector2(42,42))
    else:
        row.add_child(ITEM_ART.icon(id,48))
    var labels := VBoxContainer.new()
    labels.custom_minimum_size.x = 72
    labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(labels)
    var resource_name := "Linh Thạch" if id == &"spirit_stone" else ResourceRegistry.new().display_name(id)
    var mine := selected_building == SectMapPresentation.DEST_MINE
    var title := _facility_dash_label(labels,resource_name,14)
    title.clip_text = not mine
    title.tooltip_text = resource_name
    var display_value: String = _compact_number(int(value)) if value.is_valid_int() and value.length() > 6 else value
    var number := _facility_dash_label(labels,display_value,19,Color("24443a") if good else Color("a33d32"))
    number.clip_text = not mine
    number.tooltip_text = value
    var note := _facility_dash_label(card,detail,12,Color("5d6651"))
    note.clip_text = not mine
    note.tooltip_text = detail
    for label in [title,number,note]:
        label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        label.clip_text = false
        label.mouse_filter = Control.MOUSE_FILTER_PASS
    var resource_card := card.get_parent() as Control
    if resource_card != null:
        resource_card.tooltip_text = resource_name+"\n"+value+"\n"+detail

func _facility_dash_stock(parent: Node, id: StringName) -> void:
    var warehouse := WarehouseSystem.new()
    var total := warehouse.quantity(state,id)
    var available := warehouse.available_quantity(state,id)
    if selected_building == SectMapPresentation.DEST_SPIRIT_FIELD and BuildingSystem.new()._v3_active(state) and ResourceRegistry.v3_crop_grade(id) == 1:
        var parts: Array[String] = []
        for grade in range(1,5):
            parts.append("Q%d %d"%[grade,warehouse.v3_quantity(state,ResourceRegistry.v3_crop_grade_id(id,grade))])
        _facility_dash_resource(parent,id,str(warehouse.v3_available_quantity(state,id))+" Q1"," / ".join(parts),true)
    elif selected_building == SectMapPresentation.DEST_SPIRIT_FIELD and BuildingSystem.new()._v3_active(state) and ResourceRegistry.V3_SPECIAL_HERBS.has(str(id)):
        _facility_dash_resource(parent,id,str(warehouse.v3_available_quantity(state,id))+" đv","Tồn %d đv · khả dụng"%warehouse.v3_quantity(state,id),true)
    elif selected_building in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST]:
        var site := _facility_dashboard_site()
        var source: Dictionary = _facility_finite_source(site,id) if site != null else {}
        if bool(source.get("exact",false)):
            _facility_dash_resource(parent,id,str(warehouse.v3_available_quantity(state,id))+" đv","Kho khả dụng / tổng %d đv"%warehouse.v3_quantity(state,id),true)
        else:
            _facility_dash_resource(parent,id,str(available),"Kho khả dụng / tổng %d lô"%total,true)
    elif selected_building == SectMapPresentation.DEST_FORGE and R24EarnedGear.v3_production_active(state):
        _facility_dash_resource(parent,id,str(warehouse.v3_available_quantity(state,id))+" đv V3","Tồn %d đv · khả dụng"%warehouse.v3_quantity(state,id),true)
    else:
        _facility_dash_resource(parent,id,_compact_number(available),"Tồn "+_compact_number(total)+" · khả dụng",true)

# Visual decision surface, read-only. Existing native refine selector and
# admission remain the only order entry. Reuse material art and an explicit
# product-name label; cargo is a generic fallback, never a fabricated icon.
func _golden_refinement_overview(parent: Node, site: BuildingState) -> void:
    var adapter = load(BuildingSystem.V3_DATA_SCRIPT)
    if adapter == null:
        return
    var wh := WarehouseSystem.new()
    var card := _facility_dash_card(parent)
    _facility_dash_label(card,"TINH LUYỆN · NGUYÊN LIỆU → THÀNH PHẨM",16)
    for base in [&"thanh_thiet",&"linh_moc"]:
        var refined := StringName("refined:"+str(base))
        var plan: Dictionary = adapter.refinement_plan(refined)
        if plan.is_empty():
            continue
        var required := int(Dictionary(plan.get("inputs_v3",{})).get(str(base),0))
        var available := wh.v3_available_quantity(state,base)
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation",8)
        card.add_child(row)
        _facility04_picture(row,_production_raster_texture(base),Vector2(38,38))
        var raw_label := _facility_dash_label(row,"%s\n%d/%d đv cần" % [ResourceRegistry.new().display_name(base),available,required],13,Color("235b4d") if available >= required else Color("a33d32"))
        raw_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        _facility_dash_label(row,"→",20,Color("855f30"))
        _facility04_picture(row,_production_raster_texture(refined),Vector2(38,38))
        var result := _facility_dash_label(row,"%s\n+%d đv/mẻ · Kho %d" % [ResourceRegistry.new().display_name(refined),int(plan.get("output_v3",0)),wh.v3_quantity(state,refined)],13)
        result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        result.tooltip_text = "Công thức tham chiếu · %d phút danh định · công trình Lv%d · nghề Lv%d; nhận việc kiểm tra thợ và công trả." % [int(plan.get("cycle_minutes",0)),int(plan.get("facility_level",0)),int(plan.get("profession_min",0))]
    var action := Button.new()
    action.text = "Chọn thợ và công thức"
    action.icon = IMPERIAL_UI02.texture("facilities/forge")
    action.expand_icon = true
    action.add_theme_constant_override("icon_max_width",22)
    action.custom_minimum_size.y = 36
    _facility04_action_skin(action,true)
    action.pressed.connect(_ir02_open_refinement)
    card.add_child(action)

func _facility_dash_progress(parent: Node, title: String, detail: String, progress: float, active: bool) -> void:
    var card := _facility_dash_card(parent)
    var row := HBoxContainer.new()
    card.add_child(row)
    var name_label := _facility_dash_label(row,title,15)
    name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    name_label.clip_text = true
    name_label.tooltip_text = title
    var status := _facility_dash_label(row,"%d%%" % int(clampf(progress,0.0,100.0)) if active else "CHỜ",16,Color("235b4d") if active else Color("8c643c"))
    status.custom_minimum_size.x = 58
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    if active:
        var bar := ProgressBar.new()
        bar.max_value = 100.0
        bar.value = clampf(progress,0.0,100.0)
        bar.show_percentage = false
        bar.custom_minimum_size.y = 13
        _review_progress_skin(bar)
        card.add_child(bar)
    var info := _facility_dash_label(card,detail,13)
    info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info.tooltip_text = detail

func _facility_dash_jobs(parent: Node, site: BuildingState, overview: bool) -> void:
    var jobs := _facility04_jobs(site)
    var heading := "MẺ LUYỆN ĐAN" if site.building_type == BuildingSystem.TYPE_ALCHEMY_HALL else "HÀNG ĐỢI LUYỆN KHÍ"
    if site.building_type == BuildingSystem.TYPE_MINE:
        heading = "MẺ KHAI KHOÁNG"
    elif site.building_type == BuildingSystem.TYPE_LINH_FOREST:
        heading = "MẺ THU HOẠCH"
    _facility04_job_grid(parent,site,jobs,heading,overview)

# Decision-first shared presentation. Only navigate existing native controls.
func _profession_next_action(parent: Node, title: String, hint: String, icon: String, action: String, callback: Callable) -> void:
    var card := _facility_dash_card(parent)
    var frame := card.get_parent() as PanelContainer
    var skin := _art05_style(Color("203b33"),Color("b79a60"),1,7)
    skin.content_margin_left = 12
    skin.content_margin_right = 12
    skin.content_margin_top = 7
    skin.content_margin_bottom = 7
    frame.add_theme_stylebox_override("panel",skin)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",10)
    card.add_child(row)
    _facility04_picture(row,IMPERIAL_UI02.texture(icon),Vector2(42,42))
    var labels := VBoxContainer.new()
    labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    labels.add_theme_constant_override("separation",0)
    row.add_child(labels)
    _facility_dash_label(labels,title,17,Color("efd69d"))
    var detail := _facility_dash_label(labels,hint,12,Color("e0e8d9"))
    detail.clip_text = true
    detail.tooltip_text = hint
    var button := Button.new()
    button.text = action
    button.custom_minimum_size = Vector2(172,40)
    _facility04_action_skin(button,true)
    button.pressed.connect(callback)
    row.add_child(button)

# IR04 Golden Pilot: the choice remains accessible even when the current
# recipe is invalid or no production has started. Native action owns all checks.
func _alchemy_pilot_recipe_action(parent: Node) -> void:
    var controls := Button.new()
    controls.name = "AlchemyPilotChooseRecipe"
    controls.text = "Chọn đan phương"
    controls.custom_minimum_size.y = 42
    controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    controls.icon = IMPERIAL_UI02.texture("resources/jade_pills")
    controls.expand_icon = true
    controls.add_theme_constant_override("icon_max_width",26)
    controls.tooltip_text = "Chọn công thức, phẩm chất và thiết lập luyện đan"
    _facility04_action_skin(controls,true)
    if _neo_alchemy_active():
        controls.custom_minimum_size = Vector2(166,44)
        controls.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        _neo_review_button(controls,true,false,false)
        if _cj01_active() and _cj01_texture("icon_recipe") != null:
            controls.icon = _cj01_texture("icon_recipe")
    if _cj18_composition_active():
        controls.custom_minimum_size = Vector2(224,48)
        controls.clip_text = false
    controls.pressed.connect(_ir04_open_recipe_controls)
    parent.add_child(controls)

# G1 creative review: explicit debug-only choice; default/release keeps IR04.
# No save field, command, asset variant, second scene or gameplay authority.
func _alchemy_review_direction() -> String:
    if not OS.is_debug_build():
        return ""
    var direction := OS.get_environment("TMB_ALCHEMY_UI_DIRECTION").strip_edges().to_lower()
    if direction in ["celestial","imperial_profile"]:
        return "neo" # Retain the existing compact review layout.
    return direction if direction in ["imperial","ink","modern","cinematic","ethereal","neo"] else ""

# Isolated art review, never a replacement of the approved Imperial master.
func _neo_alchemy_active() -> bool:
    return selected_building == SectMapPresentation.DEST_ALCHEMY_HALL and _alchemy_review_direction() == "neo"

# CJ01 isolated owner-selected skin; no baked gameplay text or values.
const CJ02_LIVING = preload("res://src/presentation/uiux/celestial_jade_living_v2.gd")
const UI_ART_PROFILE = preload("res://src/presentation/uiux/ui_art_profile.gd")

func _cj01_active() -> bool:
    return OS.is_debug_build() and selected_building == SectMapPresentation.DEST_ALCHEMY_HALL and OS.get_environment("TMB_ALCHEMY_UI_DIRECTION").strip_edges().to_lower() in ["celestial","imperial_profile"]

func _cj18_composition_active() -> bool:
    return _cj01_active() and OS.get_environment("TMB_ALCHEMY_UI_DIRECTION").strip_edges().to_lower() == "celestial"

func _review_art_profile() -> UI_ART_PROFILE:
    return CJ02_LIVING.review_profile(OS.get_environment("TMB_ALCHEMY_UI_DIRECTION").strip_edges().to_lower())

func _cj01_texture(key: String) -> Texture2D:
    return CJ02_LIVING.native_texture(key,_review_art_profile())

func _cj01_panel(control: Control, key: String, tint: Color = Color.WHITE) -> void:
    CJ02_LIVING.native_frame(control,key == "panel_jade" and control == building_operation_panel,tint,_review_art_profile())

func _cj01_button(button: Button, primary: bool, active: bool) -> void:
    var profile := _review_art_profile()
    CJ02_LIVING.native_button(button,primary,active,SECT_UI_THEME.profile_font(profile,"body"),SECT_UI_THEME.profile_font(profile,"strong"),profile)
    CJ02_LIVING.bind_native_audio(button,profile)

func _cj01_tooltip(control: Control) -> void:
    var profile := _review_art_profile()
    CJ02_LIVING.native_tooltip(control,SECT_UI_THEME.profile_font(profile,"body"),SECT_UI_THEME.profile_font(profile,"strong"),profile)

func _neo_review_button(button: Button, primary: bool, active: bool, dark_surface: bool) -> void:
    var normal := Color("d2e7e3") if primary else (Color("48616a") if active else (Color("293a42") if dark_surface else Color("e0eae7")))
    var foreground := Color("19343b") if primary or not dark_surface else Color("e6f0ed")
    for mode in ["normal","hover","pressed","disabled","focus"]:
        var background := normal
        if mode == "hover":
            background = normal.lightened(0.09)
        elif mode == "pressed":
            background = normal.darkened(0.12)
        elif mode == "disabled":
            background = Color("526066") if dark_surface else Color("c4d0ce")
        var frame := _art05_style(background,Color("8bbab9"),0,5)
        frame.shadow_size = 0
        frame.content_margin_left = 10
        frame.content_margin_right = 10
        frame.content_margin_top = 5
        frame.content_margin_bottom = 5
        if mode == "focus":
            frame.draw_center = false
            frame.set_border_width_all(2)
        elif active:
            frame.border_width_bottom = 2
        button.add_theme_stylebox_override(mode,frame)
    for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
        button.add_theme_color_override(key,foreground)
    button.add_theme_color_override("font_disabled_color",Color("c5d2d2") if dark_surface else Color("43575b"))
    button.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
    button.add_theme_font_size_override("font_size",maxi(14,button.get_theme_font_size("font_size")))
    if _cj01_active():
        _cj01_button(button,primary,active)

# Unboxed item line. Retain existing art, exact amounts and classification.
func _neo_alchemy_material(parent: Node, id: StringName, available: int, needed: int, detail: String) -> void:
    var row := HBoxContainer.new()
    row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.custom_minimum_size.y = 48
    row.add_theme_constant_override("separation",10)
    row.mouse_filter = Control.MOUSE_FILTER_PASS
    parent.add_child(row)
    var name_text := ResourceRegistry.new().display_name(id)
    var full_detail := name_text+"\n%d / %d\n" % [available,needed]+detail
    row.tooltip_text = full_detail
    if _cj01_active():
        _cj01_tooltip(row)
    # Golden Pilot: consume the same item-slot art and sizing as the inventory rows.
    # The row and its labels retain the full native tooltip.
    if _cj01_active():
        var slot := CJ02_LIVING.native_item_slot(_production_raster_texture(id),_review_art_profile())
        row.add_child(slot)
    else:
        var picture := _facility04_picture(row,_production_raster_texture(id),Vector2(44,44))
        picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    var names := VBoxContainer.new()
    names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    names.add_theme_constant_override("separation",1)
    row.add_child(names)
    var name_label := _facility_dash_label(names,name_text,15,Color("253e43"))
    name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    # Column header and the right-hand counts already explain "Có / cần".
    # Keep the unit and herb/catalyst breakdown; never truncate quantity data.
    var visible_detail: String = detail.trim_prefix("Có / cần · ") if _cj01_active() else detail
    var subtitle := _facility_dash_label(names,visible_detail,12,Color("50676a"))
    subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var amount_text := "%s / %s" % [_compact_number(available),_compact_number(needed)]
    var amount := _facility_dash_label(row,amount_text,18,Color("254c4a") if available >= needed else Color("9a403d"))
    amount.custom_minimum_size.x = 106
    amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    amount.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    for label in [name_label,subtitle,amount]:
        label.tooltip_text = full_detail
        label.mouse_filter = Control.MOUSE_FILTER_PASS
    var rule := HSeparator.new()
    var divider_style := StyleBoxLine.new()
    divider_style.color = Color("b8ccca")
    divider_style.thickness = 1
    rule.add_theme_stylebox_override("separator",divider_style)
    parent.add_child(rule)

func _facility_dash_recipe(parent: Node, site: BuildingState, hero_parent: Node = null, direction: String = "") -> void:
    var system := BuildingSystem.new()
    var registry := AlchemyRecipeRegistry.new()
    var recipe := StringName(site.production_state.get("recipe_id","hoi_xuan_dan"))
    var demand := SX01PillPolicy.active(state) and str(state.sect.sx01_pill_policy.get("recipe_mode","")) == "demand"
    if demand:
        recipe = SX01PillPolicy.planned_recipe(state,site)
    if recipe == &"" or not registry.has(recipe):
        if direction == "neo" and hero_parent != null:
            _alchemy_pilot_recipe_action(hero_parent)
            _facility_dash_empty_state(hero_parent,"resources/manual","Chưa chọn đan phương","Chọn công thức phù hợp trong Điều hành.")
        else:
            _facility_dash_empty_state(parent,"resources/manual","Chưa chọn đan phương","Chọn công thức phù hợp trong Điều hành.")
        return
    var level := 0
    var sample := "Chưa có đệ tử"
    for raw_id in system.assigned_worker_ids(state,site):
        var actor: DiscipleState = state.disciples.get(raw_id)
        if actor != null:
            level = WorkforceSystem.new().profession_level_for_state(state,actor,WorkforceSystem.PROF_ALCHEMY)
            sample = actor.display_name+" · nghề Lv%d" % level
            break
    var plan := system._v57_alchemy_plan(state,site,recipe,level)
    if not bool(plan.get("ok",false)):
        if direction == "neo" and hero_parent != null:
            _alchemy_pilot_recipe_action(hero_parent)
            _facility_dash_empty_state(hero_parent,"resources/manual","Chưa đủ điều kiện",str(plan.get("reason",""))+" · "+sample)
        else:
            _facility_dash_empty_state(parent,"resources/manual","Chưa đủ điều kiện",str(plan.get("reason",""))+" · "+sample)
        return
    var output := StringName(plan.get("output_resource_id",""))
    var output_name := ResourceRegistry.new().display_name(output)
    var exact := int(plan.get("unit_schema",0)) == 3
    var product := _facility_dash_card(hero_parent if hero_parent != null else parent)
    var product_frame := product.get_parent() as PanelContainer
    product_frame.name = "AlchemyPilotProductHero"
    var hero_style := IMPERIAL_UI02.surface_style("shell")
    hero_style.content_margin_left = 14
    hero_style.content_margin_right = 14
    hero_style.content_margin_top = 12
    hero_style.content_margin_bottom = 12
    hero_style.shadow_size = 0
    if direction == "modern":
        # Quiet full material plane: reserve gold for the actual primary action.
        hero_style.bg_color = Color("153b34")
        hero_style.set_border_width_all(0)
    var contemporary := direction in ["cinematic","ethereal","neo"]
    if contemporary:
        hero_style.bg_color = Color("263139") if direction == "cinematic" else (Color("e3eeeb") if direction == "ethereal" else Color("293e48"))
        hero_style.set_border_width_all(0)
        hero_style.set_corner_radius_all(6)
    product_frame.add_theme_stylebox_override("panel",hero_style)
    if _cj01_active():
        _cj01_panel(product_frame,"panel_jade")
        _cj01_tooltip(product_frame)
    if direction == "ink":
        # Existing painted parchment only, no new art or fabricated values.
        IMPERIAL_UI02.skin_panel(product_frame,true)
    var reveal := HBoxContainer.new()
    reveal.add_theme_constant_override("separation",18 if direction == "modern" else 14)
    product.add_child(reveal)
    var premium_composition := _cj18_composition_active()
    var icon_extent := Vector2(200,200) if premium_composition else (Vector2(112,112) if direction == "modern" or contemporary else (Vector2(84,84) if direction == "ink" else Vector2(96,96)))
    var image := _facility04_picture(reveal,_production_raster_texture(output),icon_extent)
    image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    if _cj01_active():
        var actual_pill: Dictionary = MedicineCatalogueV2.parse_item(output)
        if not actual_pill.is_empty():
            CJ02_LIVING.native_quality_frame(image,int(actual_pill.get("quality",0)),_review_art_profile())
    var description := VBoxContainer.new()
    description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    description.add_theme_constant_override("separation",3)
    reveal.add_child(description)
    var ink := direction == "ink"
    var accent := Color("655132") if ink else Color("c9a96a")
    var title_ink := Color("263a32") if ink else Color("f7f1e3")
    var data_ink := Color("35534b") if ink else Color("ead09a")
    var secondary_ink := Color("615b4d") if ink else Color("d8c9a5")
    if contemporary:
        var pale := direction == "ethereal"
        accent = Color("3b6265") if pale else Color("accac8")
        title_ink = Color("253c42") if pale else Color("edf3f1")
        data_ink = Color("345f60") if pale else Color("d4e4dd")
        secondary_ink = Color("4e6264") if pale else Color("bfd2cf")
    if _cj01_active():
        accent = Color("294d50")
        title_ink = Color("173a36")
        data_ink = Color("244c4d")
        secondary_ink = Color("345657")
    var heading_parent: VBoxContainer = description
    if premium_composition:
        var heading_row := HBoxContainer.new()
        heading_row.add_theme_constant_override("separation",12)
        description.add_child(heading_row)
        heading_parent = VBoxContainer.new()
        heading_parent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        heading_row.add_child(heading_parent)
        var action_rail := VBoxContainer.new()
        action_rail.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        heading_row.add_child(action_rail)
        _alchemy_pilot_recipe_action(action_rail)
    else:
        _facility_dash_label(description,"ĐAN PHƯƠNG ĐANG CHỌN",12,accent)
    var title := _facility_dash_label(heading_parent,output_name,32 if premium_composition else (26 if direction == "modern" or contemporary else 22),title_ink)
    if _cj01_active():
        CJ02_LIVING.native_title(title,SECT_UI_THEME.profile_font(_review_art_profile(),"display" if premium_composition else "title"),32 if premium_composition else 26)
    elif ink:
        title.add_theme_font_override("font",SECT_UI_THEME.font_face("title"))
    title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var forecast := _facility_dash_label(heading_parent,"Dự kiến %d viên / mẻ · %d phút" % [int(plan.get("output_quantity",0)),int(plan.get("cycle_ticks",0))],14,data_ink)
    forecast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var note := _facility_dash_label(heading_parent,sample+(" · Theo nhu cầu" if demand else ""),13,secondary_ink)
    note.clip_text = true
    note.tooltip_text = note.text
    if premium_composition:
        note.hide()
    var materials_parent: Node = description if premium_composition else parent
    _facility_dash_label(materials_parent,"Nguyên liệu   ·   Có / cần",16)
    var inputs: Dictionary = plan.get("requirements_v3",{}) if exact else plan.get("requirements",{})
    var ids: Array = inputs.keys()
    ids.sort()
    var materials: Node = materials_parent if direction == "neo" else _facility_dash_grid(materials_parent,2)
    var warehouse := WarehouseSystem.new()
    var base_herbs: Dictionary = plan.get("v3_base_herbs",{})
    var missing := 0
    for raw_id in ids:
        var id := StringName(raw_id)
        var needed := int(inputs[raw_id])
        var available := warehouse.v3_available_quantity(state,id) if exact else warehouse.available_quantity(state,id)
        if available < needed:
            missing += 1
        var detail := "Có / cần · "+("đv V3" if exact else "đv cũ")
        if exact:
            var herb := int(base_herbs.get(raw_id,0))
            var catalyst := needed-herb
            detail += " · Dược %d / Phụ %d" % [herb,catalyst] if herb>0 and catalyst>0 else (" · Dược liệu" if herb>0 else " · Phụ liệu")
        if direction == "neo":
            _neo_alchemy_material(materials,id,available,needed,detail)
        else:
            _facility_dash_resource(materials,id,"%d / %d" % [available,needed],detail,available >= needed)
    if output != &"":
        var stock := warehouse.v3_available_quantity(state,output) if exact else warehouse.available_quantity(state,output)
        _facility_dash_label(heading_parent,"Trong kho: %d viên" % stock,13,title_ink)
        product_frame.tooltip_text = output_name+" · "+_alchemy_product_effect_text(recipe,output)
        if direction == "neo":
            product_frame.mouse_filter = Control.MOUSE_FILTER_PASS
            title.tooltip_text = product_frame.tooltip_text
            title.mouse_filter = Control.MOUSE_FILTER_PASS
    if direction == "neo" and hero_parent != null and not premium_composition:
        var action_rail := VBoxContainer.new()
        action_rail.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        reveal.add_child(action_rail)
        _alchemy_pilot_recipe_action(action_rail)
    var summary := _facility_dash_card(materials_parent)
    var summary_frame := summary.get_parent() as PanelContainer
    summary_frame.name = "AlchemyPilotMaterialStatus"
    var summary_style := IMPERIAL_UI02.surface_style("quiet" if missing==0 else "warning")
    summary_style.shadow_size = 0
    summary_frame.add_theme_stylebox_override("panel",summary_style)
    _facility_dash_label(summary,"Đủ vật liệu tham chiếu" if missing==0 else "Thiếu %d loại vật liệu"%missing,15,Color("235b4d") if missing==0 else Color("a33d32"))
    var quality := int(plan.get("selected_quality",0))
    if direction == "neo":
        var quality_label := _facility_dash_label(summary,("Phẩm Q%d · "%quality if quality>0 else "")+"Dự kiến · chưa nhận mẻ",13,Color("38565b"))
        quality_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        if _cj01_active():
            CJ02_LIVING.native_quality_label(quality_label,quality,SECT_UI_THEME.profile_font(_review_art_profile(),"strong"),_review_art_profile())
    else:
        _facility_dash_label(summary,("Q%d · "%quality if quality>0 else "")+"%d phút danh định · chưa nhận mẻ" % int(plan.get("cycle_ticks",0)),13)
    if exact:
        var premium := bool(site.production_state.get("v3_use_graded_herbs",false))
        _facility_dash_label(summary,"Ưu tiên dược phẩm cao" if premium else "Tiết kiệm dược liệu",13)
        var special := StringName(plan.get("v3_special_ingredient",""))
        if special != &"":
            _facility_dash_label(summary,"Thay thế: "+ResourceRegistry.new().display_name(special),13)
            var adapter = load(BuildingSystem.V3_DATA_SCRIPT)
            if adapter != null:
                var standard: Dictionary = adapter.recipe_plan(recipe,quality)
                if not standard.is_empty():
                    var normal: Dictionary = standard.get("catalysts",{})
                    var alternative: Dictionary = adapter.special_medicine_row(standard,special)
                    if not alternative.is_empty():
                        var changed: Dictionary = alternative.get("catalysts",{})
                        for key in normal:
                            var saved := int(normal[key])-int(changed.get(key,0))
                            if saved > 0:
                                _facility_dash_label(summary,"Giảm %d đv %s so với công thức chuẩn" % [saved,ResourceRegistry.new().display_name(StringName(key))],12,Color("235b4d")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    summary_frame.tooltip_text = "Vật liệu chỉ là tham chiếu; điều kiện thợ, tiền công và chỗ làm được kiểm tra khi nhận mẻ."

func _ir04_open_recipe_controls() -> void:
    _facility_set_tab(1)
    _facility_actions_set("production")


func _facility_dash_worker_ids(site: BuildingState) -> Array:
    if site == null:
        return []
    if selected_building == SectMapPresentation.DEST_FORGE:
        var ids: Array = []
        for actor in _disciples_in_work_group(&"forge_hall"):
            ids.append(actor.id)
        return ids
    return BuildingSystem.new().assigned_worker_ids(state,site)

func _facility_dash_clear(parent: Node) -> void:
    for child in parent.get_children():
        parent.remove_child(child)
        child.queue_free()

func _facility_dash_crew(site: BuildingState) -> void:
    var panel := building_operation_panel.get_node_or_null("FacilityDashboardCrew") as Panel
    if panel == null:
        panel = Panel.new()
        panel.name = "FacilityDashboardCrew"
        panel.mouse_filter = Control.MOUSE_FILTER_PASS
        building_operation_panel.add_child(panel)
    var mine := site != null and site.building_type == BuildingSystem.TYPE_MINE
    panel.position = Vector2(24,526 if mine else 546)
    panel.size = Vector2(416,170 if mine else 150)
    panel.add_theme_stylebox_override("panel",IMPERIAL_UI02.surface_style("jade"))
    _facility_dash_clear(panel)
    var box := VBoxContainer.new()
    box.position = Vector2(10,6)
    box.size = Vector2(396,158 if mine else 138)
    box.add_theme_constant_override("separation",4)
    panel.add_child(box)
    var ids := _facility_dash_worker_ids(site)
    var header := HBoxContainer.new()
    box.add_child(header)
    var capacity := BuildingSystem.new().worker_slots(site) if site != null else 0
    var title := _facility_dash_label(header,("Đệ tử · %d / %d" if _cj18_composition_active() else "%d thành viên · %d suất làm") % [ids.size(),capacity],14,Color("f4e6c6"))
    title.tooltip_text="Số thành viên đội và sức chứa làm việc; không đồng nghĩa tất cả đang nhận việc."
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var manage := Button.new()
    manage.text = "Phân công ›"
    manage.custom_minimum_size = Vector2(106,28)
    IMPERIAL_UI02.skin_navigation(manage,false)
    if _neo_alchemy_active():
        _neo_review_button(manage,false,false,true)
        manage.custom_minimum_size.y = 36
    if _cj18_composition_active():
        manage.custom_minimum_size = Vector2(134,44)
        manage.clip_text = false
    manage.pressed.connect(_facility04_open_crew.bind(""))
    header.add_child(manage)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",5)
    row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    box.add_child(row)
    var work := _facility04_worker_jobs(site)
    var shown := 0
    for raw_id in ids:
        if shown >= (3 if mine or _cj18_composition_active() else 4):
            break
        var actor: DiscipleState = state.disciples.get(StringName(raw_id))
        if actor == null:
            continue
        var portrait := _facility04_portrait(row,actor,site,work,false,Vector2(126,126) if mine else Vector2(94,100))
        portrait.pressed.connect(_facility04_open_crew.bind(str(actor.id)))
        shown += 1
    if shown == 0:
        var empty := HBoxContainer.new()
        empty.add_theme_constant_override("separation",8)
        empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(empty)
        var empty_icon := TextureRect.new()
        empty_icon.texture = IMPERIAL_UI02.texture("facilities/disciple")
        empty_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        empty_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        empty_icon.custom_minimum_size = Vector2(38,38)
        empty_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
        empty.add_child(empty_icon)
        var empty_label := _facility_dash_label(empty,"Chưa phân công đệ tử\nChọn Phân công để bố trí nhân lực.",13,Color("e7dec6"))
        empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        if _cj01_active():
            empty_label.custom_minimum_size.x = 260.0
            empty_label.text = "Chưa phân công đệ tử."
            empty_label.tooltip_text = "Chọn Phân công để bố trí nhân lực."
    if ids.size() > shown:
        var remaining := _facility_dash_label(header,"+%d" % (ids.size()-shown),15,Color("f1d18b"))
        remaining.tooltip_text = "Số đệ tử còn lại trong đội"
    if _neo_alchemy_active():
        var crew_surface := _art05_style(Color("3e666b") if _cj01_active() else Color("30434b"),Color.TRANSPARENT,0,6)
        crew_surface.shadow_size = 0
        panel.add_theme_stylebox_override("panel",crew_surface)
        panel.size.y = 110.0 if shown == 0 and _cj01_active() else (96.0 if shown == 0 else 150.0)
        box.size.y = panel.size.y-12.0
    if _cj18_composition_active():
        panel.size = Vector2(352,166)
        box.size = Vector2(332,154)
    panel.show()

func _facility_dashboard_refresh() -> void:
    if not _facility_dashboard_enabled() or state == null:
        return
    var site := _facility_dashboard_site()
    var scroll := building_operation_panel.get_node_or_null("FacilityDashboard") as ScrollContainer
    if scroll == null:
        scroll = ScrollContainer.new()
        scroll.name = "FacilityDashboard"
        scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
        building_operation_panel.add_child(scroll)
    var has_picker := selected_building in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST] and site != null
    var top := 334 if has_picker else 254
    scroll.position = Vector2(466,top)
    scroll.size = Vector2(764,(646 if not building_management_feedback.is_empty() else 684)-top)
    var previous_scroll := scroll.scroll_vertical
    _facility_dash_clear(scroll)
    var column := VBoxContainer.new()
    column.custom_minimum_size.x = 734
    column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    column.add_theme_constant_override("separation",8)
    scroll.add_child(column)
    _facility_dash_crew(site)
    if _cj18_composition_active():
        _cj18_build_status_cards(site)
    var feedback := building_operation_panel.get_node_or_null("FacilityDashboardFeedback") as Label
    if feedback == null:
        feedback = _facility_dash_label(building_operation_panel,"",13)
        feedback.name = "FacilityDashboardFeedback"
    feedback.position = Vector2(466,652)
    feedback.size = Vector2(530,32)
    feedback.clip_text = true
    feedback.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    feedback.text = building_management_feedback
    feedback.tooltip_text = building_management_feedback
    feedback.add_theme_color_override("font_color",Color("24443a"))
    if site != null and selected_building in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST,SectMapPresentation.DEST_SPIRIT_FIELD,SectMapPresentation.DEST_ALCHEMY_HALL,SectMapPresentation.DEST_FORGE]:
        var event: Dictionary = _production_receipt_for_site(str(site.id))
        if not event.is_empty():
            _ir02_receipt_motion(site,event)
    if site == null:
        var facility_icon := "facilities/"+str(IMPERIAL_UI02.FACILITY.get(str(selected_building),"warehouse"))
        var build_detail := building_operation_body.text if building_operation_body != null and not building_operation_body.text.is_empty() else "Mở Điều hành để xem điều kiện xây dựng."
        _facility_dash_empty_state(column,facility_icon,"Công trình chưa được xây dựng",build_detail)
    else:
        var system := BuildingSystem.new()
        if selected_building in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST]:
            var mine := selected_building == SectMapPresentation.DEST_MINE
            var resource := system.mine_selected_ore(site) if mine else system.forest_selected_material(site)
            var batch := system.mine_ore_batch_units(site,resource) if mine else system.forest_material_batch_units(site,resource)
            var bulk := system.sx_v55_plan(state,site,resource)
            var source := _facility_finite_source(site,resource)
            if source.has("batch"):
                batch = int(source["batch"])
            if not bulk.is_empty():
                batch = maxi(1,int(round(float(bulk.get("yield",0))*(1.0+0.005*float(maxi(site.level-1,0))))))
            var grid := _facility_dash_grid(column,3)
            var quote_missing := _facility04_source_quote_missing(site,resource)
            var batch_text := "×%d %s" % [batch,"đv" if bool(source.get("exact",false)) else "lô"]
            _facility_dash_resource(grid,resource,"Chưa mở mẻ" if quote_missing else batch_text,"Thiếu báo giá công V2" if quote_missing else "Mẻ kế tiếp · dự kiến",not quote_missing)
            _facility_finite_source_card(column,site,resource)
            _facility04_source_warning(column,site,resource)
            _facility_dash_stock(grid,resource)
            var rate_card := _facility_dash_card(grid)
            _facility_dash_label(rate_card,"MẺ ĐANG CHẠY / PHÚT",12)
            var rate_text := _ir02_rate_text(site)
            var rate := _facility_dash_label(rate_card,rate_text,17)
            rate.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            rate.tooltip_text = rate_text
            # Keep the downstream decision in view before the detailed job list.
            _ir02_consumer_card(column,site,resource)
            var jobs := _facility04_jobs(site)
            if not jobs.is_empty():
                _facility_dash_jobs(column,site,true)
            else:
                var snapshot := _map_worksite_snapshot(site)
                _facility_dash_progress(column,"TIẾN ĐỘ MẺ",str(snapshot.get("detail","Chưa có mẻ")),float(snapshot.get("progress",0.0)),bool(snapshot.get("active",false)))
            _ir02_source_motion(column,site,resource)
        elif selected_building == SectMapPresentation.DEST_SPIRIT_FIELD:
            _profession_next_action(column,"Chăm sóc Linh Điền","Chọn ô trồng hoặc xem đất và giống.","facilities/field","Đất & giống",_ir03_open_environment)
            _facility04_plot_grid(column,site)
            if system._v3_active(state):
                _ir03_seed_and_tool_summary(column,site)
            var grid := _facility_dash_grid(column,3)
            for id in [&"linh_coc",&"thanh_linh_thao",&"tu_van_thao"]:
                _facility_dash_stock(grid,id)
            if system._v3_active(state):
                _facility_dash_label(column,"LINH THỰC ĐẶC BIỆT · tồn thực",15)
                var special_grid := _facility_dash_grid(column,3)
                for id in ResourceRegistry.V3_SPECIAL_HERBS:
                    _facility_dash_stock(special_grid,StringName(id))
        elif selected_building == SectMapPresentation.DEST_ALCHEMY_HALL:
            if _cj18_composition_active():
                _facility_dash_recipe(column,site,column,"neo")
            else:
                # Decision first: actual recipe/material/job controls, three review compositions.
                # Only the explicit debug flag changes layout; production remains IR04.
                var direction := _alchemy_review_direction()
                var hero_parent: VBoxContainer
                if direction in ["ink","neo"]:
                    hero_parent = VBoxContainer.new()
                    hero_parent.name = "AlchemyPilotScrollHero"
                    hero_parent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
                    column.add_child(hero_parent)
                    if direction == "ink":
                        _alchemy_pilot_recipe_action(hero_parent)
                var split := HBoxContainer.new()
                split.name = "AlchemyGoldenPilotLayout"
                split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
                split.add_theme_constant_override("separation",16 if direction in ["modern","neo"] else 12)
                column.add_child(split)
                var recipe_column := VBoxContainer.new()
                recipe_column.name = "AlchemyPilotRecipeColumn"
                recipe_column.custom_minimum_size.x = 422
                recipe_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
                recipe_column.size_flags_stretch_ratio = 1.70 if direction == "modern" else (1.25 if direction == "ink" else 1.55)
                recipe_column.add_theme_constant_override("separation",8)
                var activity_column := VBoxContainer.new()
                activity_column.name = "AlchemyPilotActivityColumn"
                activity_column.custom_minimum_size.x = 280
                activity_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
                activity_column.add_theme_constant_override("separation",8)
                split.add_child(recipe_column)
                split.add_child(activity_column)
                if hero_parent == null:
                    _alchemy_pilot_recipe_action(recipe_column)
                _facility_dash_recipe(recipe_column,site,hero_parent,direction)
                var state_card := _facility_dash_card(activity_column)
                var state_frame := state_card.get_parent() as PanelContainer
                state_frame.name = "AlchemyPilotWorkStatus"
                # _facility_dash_card already binds the selected native profile.
                # Avoid replacing that surface with the old review palette.
                if direction in ["modern","neo"] and not _cj01_active():
                    var quiet_style := IMPERIAL_UI02.surface_style("quiet")
                    quiet_style.set_border_width_all(0)
                    quiet_style.shadow_size = 0
                    if direction == "neo":
                        quiet_style.bg_color = Color("cbdcda")
                    state_frame.add_theme_stylebox_override("panel",quiet_style)
                var alchemy_jobs := system.alchemy_jobs(state,site)
                var assigned_alchemists := system.assigned_worker_ids(state,site)
                _facility_dash_label(state_card,"Lò đan",17,Color("263a32"))
                var status := _facility_dash_label(state_card,"Hoạt động" if site.status == BuildingSystem.STATUS_ACTIVE else "Tạm dừng",16,Color("235b4d") if site.status == BuildingSystem.STATUS_ACTIVE else Color("a33d32"))
                status.tooltip_text = "Trạng thái công trình; không đồng nghĩa đang có mẻ sản xuất."
                _facility_dash_label(state_card,"%d mẻ · %d / %d suất" % [alchemy_jobs.size(),assigned_alchemists.size(),system.worker_slots(site)],13,Color("77715f"))
                if alchemy_jobs.is_empty():
                    _facility_dash_empty_state(activity_column,"resources/jade_pills","Chưa có mẻ","Mẻ đã nhận sẽ xuất hiện tại đây.")
                else:
                    _facility_dash_jobs(activity_column,site,true)
        elif selected_building == SectMapPresentation.DEST_FORGE:
            var split := HBoxContainer.new()
            split.name = "ForgeGoldenPilotLayout"
            split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            split.add_theme_constant_override("separation",14)
            column.add_child(split)
            var work_column := VBoxContainer.new()
            work_column.custom_minimum_size.x = 440
            work_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            var stock_column := VBoxContainer.new()
            stock_column.custom_minimum_size.x = 270
            stock_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            split.add_child(work_column)
            split.add_child(stock_column)
            if site.status == BuildingSystem.STATUS_CONSTRUCTING:
                var construction: Array = site.production_state.get("jobs",[])
                for raw in construction:
                    if raw is Dictionary and str(raw.get("kind","")) == "build":
                        var total := maxi(1,int(raw.get("finish_tick",state.tick))-int(raw.get("started_tick",state.tick)))
                        var remaining := maxi(0,int(raw.get("finish_tick",state.tick))-state.tick)
                        _facility_dash_progress(work_column,"ĐANG XÂY LUYỆN KHÍ ĐƯỜNG","Còn %d phút mô phỏng · vật tư đã thanh toán" % remaining,100.0*(1.0-float(remaining)/float(total)),true)
            elif R24EarnedGear.v3_production_active(state):
                _profession_next_action(work_column,"CHẾ TẠO & TINH LUYỆN","Chọn thợ, khí phổ và công thức.","facilities/forge","Mở lò luyện",_ir02_open_refinement)
                _golden_refinement_overview(work_column,site)
            _facility_dash_jobs(work_column,site,true)
            _facility_dash_label(stock_column,"KHO VẬT TƯ",16)
            var grid := _facility_dash_grid(stock_column,2)
            for id in [&"thanh_thiet",&"linh_moc",&"tinh_lang_bi",&"yeu_dan"]:
                _facility_dash_stock(grid,id)
            _facility04_forge_header(stock_column,site)
        if site.is_upgrading():
            var progress := 100.0*site.upgrade_progress/maxf(1.0,site.upgrade_required_work)
            _facility_dash_progress(column,"NÂNG CẤP  Lv%d › %d" % [site.level,site.upgrade_target_level],_upgrade_eta_text(site),progress,true)
    scroll.set_deferred("scroll_vertical",previous_scroll)
    var picker := building_operation_panel.get_node_or_null("MineOreHero") as HBoxContainer
    if has_picker and picker != null:
        for raw_button in picker.get_children():
            var button := raw_button as Button
            if button == null:
                continue
            var id := StringName(str(button.name).trim_prefix("MineOre_").trim_prefix("ForestMaterial_"))
            var chosen := system_selected_dashboard_resource(site) == id
            var options: Dictionary = BuildingSystem.MINE_ORE_OPTIONS if selected_building == SectMapPresentation.DEST_MINE else BuildingSystem.FOREST_MATERIAL_OPTIONS
            var level := int(Dictionary(options.get(str(id),{})).get("required_level",1))
            var missing := _facility04_source_quote_missing(site,id)
            button.text = ResourceRegistry.new().display_name(id)+"\n"+("Thiếu công V2" if missing else ("Đã chọn" if chosen else ("Lv%d" % level if button.disabled else "Chọn")))
            if missing:
                button.tooltip_text = ResourceRegistry.new().display_name(id)+" · Chưa có báo giá công thợ V2 hợp lệ trong chế độ hiện tại."
            _facility04_action_skin(button,chosen)
            button.alignment = HORIZONTAL_ALIGNMENT_CENTER
            for node in button.get_children():
                if node is TextureRect:
                    button.icon = node.texture
                    button.expand_icon = true
                    button.add_theme_constant_override("icon_max_width",32)
                    node.hide()
    _facility_apply_tab()

# Read the finite-node contract; do not alter stock, regrowth, jobs or receipts.
func _facility_finite_source(site: BuildingState, resource: StringName) -> Dictionary:
    var system := BuildingSystem.new()
    if not EconomySystem.new().r24_funded_jobs_enabled(state) or system.sx_v55_bulk_enabled(state):
        return {}
    # Match the native resource admission branch, never reset a depleted
    # source or read V3 exact stock as whole legacy lots.
    var plan := system._v3_material(state,resource)
    if not plan.is_empty() or system._v3_node_converted(site,str(resource)):
        var exact := system._v3_extraction_node(site,str(resource),state.tick)
        if exact.is_empty():
            return {}
        return {"stock":int(exact["stock_v3"]),"capacity":int(exact["capacity_v3"]),"batch":int(exact["batch_v3"]),"interval":int(exact["regrow_ticks"]),"last":int(exact["last_regrow_tick"]),"exact":true,"active_mode":not plan.is_empty(),"plan":plan}
    if resource == BuildingSystem.R24_DEEP_ORE:
        var deep := system.r24_deep_node_snapshot(site,state.tick)
        return {"stock":int(deep.get("stock",0)),"capacity":BuildingSystem.R24_DEEP_CAPACITY,"batch":BuildingSystem.R24_DEEP_BATCH,"interval":BuildingSystem.R24_DEEP_REGROW_TICKS,"last":int(deep.get("last_regrow_tick",state.tick)),"exact":false,"active_mode":true}
    var spec: Dictionary = BuildingSystem.R8_FINITE_SOURCES.get(str(resource),{})
    if spec.is_empty():
        return {}
    var node := system.r8_source_node_snapshot(site,str(resource),state.tick)
    if node.is_empty():
        return {}
    return {"stock":int(node.get("stock",0)),"capacity":int(spec["capacity"]),"batch":int(spec["batch"]),"interval":int(spec["interval"]),"last":int(node.get("last_regrow_tick",state.tick)),"exact":false,"active_mode":true}

# Actual admission uses this same canonical wage quote. Report missing
# quotes for assigned V2 workers, without modifying source unlock or policy.
func _facility04_source_quote_missing(site: BuildingState, resource: StringName) -> bool:
    if site == null:
        return false
    var economy := EconomySystem.new()
    var system := BuildingSystem.new()
    # V3 uses labor_snapshot, not the legacy per-item wage quote.
    # A missing legacy quote does not prove a V3 worker is blocked.
    if not system._v3_material(state,resource).is_empty():
        return false
    var profession := StringName(system.definition_for(site).get("profession_id",""))
    for id in system.assigned_worker_ids(state,site):
        var actor: DiscipleState = state.disciples.get(id)
        if actor != null and economy.r24_production_quote_required(state,actor):
            return economy.r24_quote_cents(state,actor,profession,str(resource)) < 0
    return false

func _facility04_source_warning(parent: Node, site: BuildingState, resource: StringName) -> void:
    if not _facility04_source_quote_missing(site,resource):
        return
    var note := _facility_dash_card(parent)
    _facility_dash_label(note,"CHƯA CÓ BÁO GIÁ CÔNG THỢ V2",15,Color("a33d32"))
    _facility_dash_label(note,"Không thể bắt đầu mẻ V2 cho nguồn đang chọn; mẻ cũ vẫn giữ nguyên.",13).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _facility_finite_source_card(parent: Node, site: BuildingState, resource: StringName) -> void:
    var node := _facility_finite_source(site,resource)
    var card := _facility_dash_card(parent)
    (card.get_parent() as Control).name = "IR02SourceCard"
    if node.is_empty():
        _facility_dash_label(card,"TRỮ LƯỢNG TẠI NGUỒN",15)
        _facility_dash_label(card,"Chưa có số liệu nguồn hữu hạn theo tuyến hiện hành.",12).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        return
    var stock := int(node["stock"])
    var capacity := int(node["capacity"])
    var batch := maxi(1,int(node["batch"]))
    var interval := int(node["interval"])
    var available := stock >= batch
    var unit := "đv" if bool(node.get("exact",false)) else "lô"
    var heading := HBoxContainer.new()
    heading.add_theme_constant_override("separation",8)
    card.add_child(heading)
    _facility04_picture(heading,_production_raster_texture(resource),Vector2(30,30))
    var title := _facility_dash_label(heading,"TRỮ LƯỢNG  ·  %d/%d %s" % [stock,capacity,unit],17,Color("235b4d") if available else Color("a33d32"))
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.tooltip_text = "Trữ lượng tại nguồn, không phải tồn kho. "+("Đơn vị V3." if bool(node.get("exact",false)) else "Lô theo cơ chế cũ.")
    var state_label := _facility_dash_label(heading,"ĐẦY" if stock >= capacity else ("ĐỦ MẺ" if available else "THIẾU MẺ"),13,Color("235b4d") if available else Color("a33d32"))
    state_label.size_flags_horizontal = Control.SIZE_SHRINK_END
    var bar := ProgressBar.new()
    bar.name = "IR02ReserveBar"
    bar.max_value = maxf(1.0,float(capacity))
    bar.value = float(stock)
    bar.show_percentage = false
    bar.custom_minimum_size.y = 12
    IMPERIAL_UI02.skin_progress(bar)
    card.add_child(bar)
    var refill := "Đã đầy nguồn" if stock >= capacity else "Hồi tiếp sau %d phút mô phỏng" % maxi(0,int(node["last"])+interval-state.tick)
    var count := floori(float(stock)/float(batch))
    var line := "%d mẻ còn đủ  ·  %s  ·  Chu kỳ %d phút" % [count,refill,interval]
    _facility_dash_label(card,line,12).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var plan: Dictionary = node.get("plan",{})
    if not bool(node.get("active_mode",true)):
        _facility_dash_label(card,"Nguồn V3 đã lưu; tuyến trả công V3 chưa hoạt động.",12,Color("a33d32")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    elif not plan.is_empty():
        var conditions := _facility_dash_label(card,"Công trình Lv%d · Nghề Lv%d · Cảnh giới %d" % [int(plan["facility_level"]),int(plan["profession_min"]),int(plan["prep_realm"])],12)
        conditions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        conditions.tooltip_text = "Điều kiện nguồn; thợ, tiền công và chỗ làm được kiểm tra khi nhận việc."
    elif not available:
        _facility_dash_label(card,"Gợi ý: chờ nguồn hồi hoặc tự chọn nguồn hợp lệ khác.",12,Color("8c643c")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

# Existing frozen work rows only. Separate exact V3 and legacy lot rates;
# do not interpret old output_quantity as exact V3 or mix the two sums.
func _ir02_rate_text(site: BuildingState) -> String:
    var exact_rate := 0.0
    var old_rate := 0.0
    var exact_seen := false
    for raw in BuildingSystem.new().resource_timer_jobs(site):
        if not raw is Dictionary:
            continue
        var job: Dictionary = raw
        var duration := int(job.get("finish_tick",state.tick))-int(job.get("started_tick",state.tick))
        if duration <= 0 or int(job.get("started_tick",state.tick)) > state.tick or int(job.get("finish_tick",state.tick)) <= state.tick or not str(job.get("blocked_reason","")).is_empty():
            continue
        if job.has("v3_output_units"):
            exact_seen = true
            exact_rate += float(job["v3_output_units"])/float(duration)
        else:
            old_rate += float(job.get("output_quantity",0))/float(duration)
    if exact_seen:
        return "≈ %.2f đv V3/phút" % exact_rate + (" + %.2f lô cũ/phút" % old_rate if old_rate > 0 else "")
    if old_rate > 0.0:
        return "≈ %.2f lô/phút" % old_rate
    if not _legacy_carry_cycle_rows(site).is_empty():
        return _worksite_rate_text(site).replace(" đv/phút"," lô/phút")+" (cũ)"
    return "Chưa có mẻ chạy"

# Read one real downstream quote. No job, reserve, debit or new service.
# Upgrade quote remains in legacy/native units; refinement is exact V3.
func _ir02_consumer_card(parent: Node, site: BuildingState, resource: StringName) -> void:
    var system := BuildingSystem.new()
    var warehouse := WarehouseSystem.new()
    var card := _facility_dash_card(parent)
    (card.get_parent() as Control).name = "IR02SupplyCard"
    var heading := HBoxContainer.new()
    card.add_child(heading)
    _facility04_picture(heading,IMPERIAL_UI02.texture("facilities/forge"),Vector2(26,26))
    var title := _facility_dash_label(heading,"CUNG ỨNG & TINH LUYỆN",15)
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var plan := system._v3_material(state,resource)
    if not plan.is_empty():
        var adapter = load(BuildingSystem.V3_DATA_SCRIPT)
        var refined := StringName("refined:"+str(resource))
        var refine: Dictionary = adapter.refinement_plan(refined) if adapter != null else {}
        if not refine.is_empty():
            var required := int(Dictionary(refine["inputs_v3"]).get(str(resource),0))
            var have := warehouse.v3_available_quantity(state,resource)
            var need := maxi(0,required-have)
            var flow := HBoxContainer.new()
            flow.add_theme_constant_override("separation",10)
            card.add_child(flow)
            _facility04_picture(flow,_production_raster_texture(resource),Vector2(34,34))
            var input := _facility_dash_label(flow,"%d đv thô" % required,17)
            input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            _facility_dash_label(flow,"→",19,Color("855f30"))
            _facility04_picture(flow,_production_raster_texture(refined),Vector2(34,34))
            var output := _facility_dash_label(flow,"%d đv tinh luyện" % int(refine["output_v3"]),17)
            output.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            _facility_dash_label(card,"Kho dùng được %d · thiếu %d đv · %d phút danh định" % [have,need,int(refine["cycle_minutes"])],13,Color("a33d32") if need > 0 else Color("235b4d")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            _ir02_supply_navigation(card,resource,true)
            return
    var cost := system.sx_v55_upgrade_cost(state,site)
    if not site.is_upgrading() and cost.has(str(resource)):
        var required := int(cost[str(resource)])
        var have := warehouse.available_quantity(state,resource)
        _facility_dash_label(card,"Nâng cấp công trình: cần %d · có %d · thiếu %d lô" % [required,have,maxi(0,required-have)],14,Color("a33d32") if required > have else Color("235b4d")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    else:
        _facility_dash_label(card,"Chưa có nhu cầu nâng cấp bằng loại đang chọn.",12).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _facility_dash_label(card,"Chưa có báo giá tinh luyện V3 trong tuyến hiện hành.",12,Color("5d6651")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _ir02_supply_navigation(card,resource,false)

# Existing screens only. No order is created by these navigation actions.
func _ir02_supply_navigation(card: Control, resource: StringName, has_refinement: bool) -> void:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",8)
    card.add_child(row)
    var stock := Button.new()
    stock.name = "IR02OpenWarehouse"
    stock.text = "Xem trong Kho"
    stock.icon = IMPERIAL_UI02.texture("facilities/warehouse")
    stock.expand_icon = true
    stock.add_theme_constant_override("icon_max_width",20)
    stock.custom_minimum_size.y = 36
    stock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    stock.tooltip_text = "Xem vật liệu trong Kho; không chuyển hay giữ hàng."
    _facility04_action_skin(stock,false)
    stock.pressed.connect(_ir02_open_stock.bind(resource))
    row.add_child(stock)
    var forge := Button.new()
    forge.name = "IR02OpenForge"
    forge.text = "Đến Luyện Khí"
    forge.icon = IMPERIAL_UI02.texture("facilities/forge")
    forge.expand_icon = true
    forge.add_theme_constant_override("icon_max_width",20)
    forge.custom_minimum_size.y = 36
    forge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    forge.tooltip_text = "Xem công thức và điều kiện tại Luyện Khí Đường; không tự đặt đơn."
    forge.disabled = not has_refinement
    _facility04_action_skin(forge,has_refinement)
    forge.pressed.connect(_ir02_open_refinement)
    row.add_child(forge)

func _ir02_open_stock(resource: StringName) -> void:
    _warehouse_inventory_query = ResourceRegistry.new().display_name(resource)
    _warehouse_inventory_category = "all"
    _open_player_building(SectMapPresentation.DEST_WAREHOUSE)
    _facility_set_tab(2)

func _ir02_open_refinement() -> void:
    _open_player_building(SectMapPresentation.DEST_FORGE)
    _facility_set_tab(1)
    _facility_actions_set("production")

# Motion is a local presentation event: only change of the real selected
# site/resource, never every refresh and never a fabricated stock increment.
func _ir02_source_motion(column: Control, site: BuildingState, resource: StringName) -> void:
    var key := "%s|%s|%s" % [state.get_instance_id(),site.id,resource]
    var old := str(building_operation_panel.get_meta("ir02_selection_key",""))
    building_operation_panel.set_meta("ir02_selection_key",key)
    if not VIS_QUALITY.effects_enabled:
        return
    var now := Time.get_ticks_msec()
    if old != key:
        building_operation_panel.set_meta("ir02_selection_msec",now)
    var duration := 0.10 if VIS_QUALITY.reduced_motion else 0.24
    var elapsed := maxf(0.0,float(now-int(building_operation_panel.get_meta("ir02_selection_msec",now)))/1000.0)
    if elapsed >= duration:
        return
    var card := column.get_node_or_null("IR02SourceCard") as Control
    if card == null:
        return
    # A same-key rebuild resumes the transient fade, never replays it.
    var phase := clampf(elapsed/duration,0.0,1.0)
    card.modulate = Color(0.92,0.95,0.90,0.82).lerp(Color.WHITE,1.0-pow(1.0-phase,2.0))
    var tween := card.create_tween()
    tween.set_trans(Tween.TRANS_QUAD)
    tween.set_ease(Tween.EASE_OUT)
    tween.tween_property(card,"modulate",Color.WHITE,duration-elapsed)

# Existing aggregate settlement event is the only authority. Generic cargo
# art is deliberate: the receipt does not establish the selected material.
func _ir02_receipt_motion(site: BuildingState,event: Dictionary) -> void:
    var key := "%s|%s|%s" % [state.get_instance_id(),site.id,event.get("seen_msec",0)]
    if str(building_operation_panel.get_meta("ir02_receipt_key","")) == key:
        return
    building_operation_panel.set_meta("ir02_receipt_key",key)
    if not VIS_QUALITY.effects_enabled or int(event.get("amount",0)) <= 0:
        return
    # Reuse the authored cargo/wisp/spark burst at the right edge of the
    # settlement KPI, not over the central resource selector or its text.
    var at := Vector2(1178,137)
    var extent := Vector2(54,54)
    var mode := "harvest"
    if selected_building in [SectMapPresentation.DEST_SPIRIT_FIELD,SectMapPresentation.DEST_ALCHEMY_HALL,SectMapPresentation.DEST_FORGE]:
        mode = "profession_harvest" if selected_building==SectMapPresentation.DEST_SPIRIT_FIELD else ("profession_pill" if selected_building==SectMapPresentation.DEST_ALCHEMY_HALL else "profession_forge")
        # Keep the receipt effect in the existing artwork stage, away from
        # decision controls and labels; the fixed header shows the quantity.
        var stage := building_operation_panel.get_node_or_null("BuildingOperationArtFrame/BuildingOperationArt") as Control
        if stage != null:
            extent = Vector2(154,154)
            at = stage.get_global_rect().position-building_operation_panel.get_global_rect().position+Vector2(maxf(0.0,(stage.size.x-extent.x)*0.5),maxf(0.0,(stage.size.y-extent.y)*0.38))
    var fx := IMPERIAL_UI02.fx_node(building_operation_panel,"IR02ReceiptBurst",at,extent)
    fx.z_index = 3
    fx.set_meta("site_id",str(site.id))
    fx.visible = _facility_tab_index == 0
    fx.call("play",mode)

func system_selected_dashboard_resource(site: BuildingState) -> StringName:
    var system := BuildingSystem.new()
    return system.mine_selected_ore(site) if selected_building == SectMapPresentation.DEST_MINE else system.forest_selected_material(site)

func _refresh_building_operation_live(operation_text: String) -> void:
    if not _facility_dashboard_enabled() or selected_building not in [SectMapPresentation.DEST_ALCHEMY_HALL,SectMapPresentation.DEST_FORGE]:
        super._refresh_building_operation_live(operation_text)
        if _facility_dashboard_enabled():
            var site := _facility_dashboard_site()
            if site != null:
                var jobs := _facility04_jobs(site)
                if site.building_type == BuildingSystem.TYPE_SPIRIT_FIELD or not jobs.is_empty():
                    var summary_grid := VBoxContainer.new()
                    summary_grid.name = "Facility04StatusSummary"
                    summary_grid.add_theme_constant_override("separation",6)
                    building_operation_live_content.add_child(summary_grid)
                    building_operation_live_content.move_child(summary_grid,0)
                    if site.building_type == BuildingSystem.TYPE_SPIRIT_FIELD:
                        _facility04_plot_grid(summary_grid,site)
                    else:
                        _facility_dash_jobs(summary_grid,site,false)
                    _facility_dash_label(summary_grid,"CHI TIẾT MẺ & NHÂN CÔNG",16)
            var summary := building_operation_live_content.get_node_or_null("ECO06WorksiteSummary") as Label
            if summary != null:
                summary.tooltip_text = summary.text
                summary.text = "NHÂN CÔNG & MẺ ĐANG CHẠY · CHƯA NHẬP KHO"
                summary.custom_minimum_size = Vector2(0,20)
        return
    _facility_dash_clear(building_operation_live_content)
    var site := _facility_dashboard_site()
    if site == null:
        _facility_dash_label(building_operation_live_content,"Chưa xây công trình",17)
        return
    _facility_dash_jobs(building_operation_live_content,site,false)
    var ids := _facility_dash_worker_ids(site)
    _facility_dash_label(building_operation_live_content,"ĐỘI NGŨ  ·  %d" % ids.size(),16)
    var crew := _facility_dash_grid(building_operation_live_content,6)
    var work := _facility04_worker_jobs(site)
    for id in ids:
        var actor: DiscipleState = state.disciples.get(StringName(id))
        if actor != null:
            var portrait := _facility04_portrait(crew,actor,site,work,false,Vector2(113,112))
            portrait.pressed.connect(_facility04_open_crew.bind(str(actor.id)))



# UI03 TOTAL UX: visual categories and paged portraits only. The original
# management nodes and their actual transaction signals remain authoritative.
func _add_management_section_label(text: String) -> void:
    super._add_management_section_label(text)
    if _facility_dashboard_enabled() and building_management_container.get_child_count() > 0:
        building_management_container.get_child(building_management_container.get_child_count()-1).set_meta("ui03_heading",text)

func _rebuild_building_management_controls() -> void:
    super._rebuild_building_management_controls()
    if not _facility_dashboard_enabled() or building_management_container == null:
        return
    _facility_action_signature = ""
    var category := "production"
    var forge_worker_pending := false
    for child in building_management_container.get_children():
        if not child is Control:
            continue
        var heading := str(child.get_meta("ui03_heading",""))
        if not heading.is_empty():
            if heading.begins_with("NÂNG CẤP"):
                category = "upgrade"
            elif heading.begins_with("PHÂN CÔNG"):
                category = "crew"
            elif selected_building == SectMapPresentation.DEST_SPIRIT_FIELD and (heading.begins_with("ĐẤT & LINH KHÍ") or heading.begins_with("CÔNG CỤ LINH THỰC") or heading.begins_with("LINH THỰC ĐẶC BIỆT") or heading.begins_with("ĐIỀU PHỐI HẠT GIỐNG")):
                category = "advanced"
            elif heading.begins_with("TRUYỀN NGHỀ") or heading.begins_with("Ô RUỘNG") or heading.begins_with("TRẬN PHÁP") or heading.begins_with("CHẾ PHÙ") or heading.begins_with("PHÁP BẢO"):
                category = "advanced"
            else:
                category = "production"
            if heading.begins_with("LUYỆN KHÍ ĐIỆN · RÈN TRANG BỊ"):
                forge_worker_pending = true
        var key := str(child.name)
        var section := category
        if selected_building == SectMapPresentation.DEST_SPIRIT_FIELD and key in ["V3FieldWorker","V3FieldOrdinary"]:
            child.set_meta("ui03_shared_worker",true)
        if key.begins_with("Person_") or key.begins_with("Workforce"):
            section = "crew"
        elif key.begins_with("V57BuildProducer_"):
            section = "upgrade"
        if forge_worker_pending and child is OptionButton:
            child.set_meta("ui03_shared_worker",true)
            forge_worker_pending = false
        if selected_building == SectMapPresentation.DEST_FORGE and child is Button and not child is OptionButton and (child as Button).text == "Nâng cấp Luyện Khí Điện":
            section = "upgrade"
            var site := _facility_dashboard_site()
            if site != null and site.level >= site.max_level:
                var upgrade_button := child as Button
                upgrade_button.text = "Đã tối đa"
                upgrade_button.disabled = true
        child.set_meta("ui03_category",section)
        if key.begins_with("Person_"):
            child.set_meta("ui03_worker_row",true)
        if key.begins_with("WorkforceSearch_") or key == "WorkforceCandidateToggle" or key == "WorkforceCapacitySummary":
            child.set_meta("ui03_legacy_toolbar",true)
    _facility_actions_pack_field()
    _facility04_pack_actions()
    var advanced_present := false
    for child in building_management_container.get_children():
        if str(child.get_meta("ui03_category","")) == "advanced":
            advanced_present = true
            break
    if not advanced_present:
        var notice := _facility_dash_label(building_management_container,"Không có thao tác chuyên sâu riêng cho công trình này.",16)
        notice.set_meta("ui03_category","advanced")
        notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _facility_actions_quotes()
    _facility_actions_roster()
    _facility04_prioritize_production()

func _refresh_building_management_controls_only() -> void:
    super._refresh_building_management_controls_only()
    if _facility_dashboard_enabled() and _building_operation_is_open():
        _facility_actions_sync()

func _facility_actions_pack_field() -> void:
    if selected_building != SectMapPresentation.DEST_SPIRIT_FIELD:
        return
    var plot_rows: Array[Control] = []
    for child in building_management_container.get_children():
        if child is HBoxContainer and str(child.name).begins_with("PlotCropChoice_"):
            plot_rows.append(child)
        elif child is HBoxContainer and child.get_child_count() > 0 and str(child.get_child(0).name).begins_with("FieldPolicy_"):
            var row := child as HBoxContainer
            var grid := GridContainer.new()
            grid.name = "FacilityFieldPolicyGrid"
            grid.columns = 3
            grid.set_meta("ui03_category","production")
            grid.add_theme_constant_override("h_separation",6)
            grid.add_theme_constant_override("v_separation",6)
            var index := row.get_index()
            for raw in row.get_children():
                row.remove_child(raw)
                var button := raw as Button
                button.custom_minimum_size = Vector2(230,38)
                button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
                button.clip_text = true
                if button.tooltip_text.is_empty():
                    button.tooltip_text = button.text
                grid.add_child(button)
            building_management_container.remove_child(row)
            row.queue_free()
            building_management_container.add_child(grid)
            building_management_container.move_child(grid,index)
    if not plot_rows.is_empty():
        var grid := GridContainer.new()
        grid.name = "FacilityPlotChoices"
        grid.columns = 4
        grid.set_meta("ui03_category","production")
        grid.add_theme_constant_override("h_separation",6)
        grid.add_theme_constant_override("v_separation",6)
        var index := plot_rows[0].get_index()
        building_management_container.add_child(grid)
        building_management_container.move_child(grid,index)
        for row in plot_rows:
            building_management_container.remove_child(row)
            row.custom_minimum_size = Vector2(172,48)
            row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            grid.add_child(row)
            var button := row.get_child(0) as Button
            if button != null:
                var original_text: String = button.text
                var parts: PackedStringArray = original_text.split(" · ")
                if parts.size()>=3:
                    button.text = parts[0]+"\n"+parts[1]
                button.custom_minimum_size = Vector2(0,48)
                button.clip_text = true
                button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
                button.expand_icon = true
                button.add_theme_constant_override("icon_max_width",26)
                button.tooltip_text = original_text+"\n"+button.tooltip_text

func _facility_actions_cost_grid(parent: Node, costs: Dictionary) -> void:
    var mine := selected_building == SectMapPresentation.DEST_MINE
    var grid := _facility_dash_grid(parent,2 if mine else 3)
    var keys: Array = costs.keys()
    keys.sort()
    for raw_id in keys:
        var id := StringName(raw_id)
        var need := int(costs[raw_id])
        if need <= 0:
            continue
        var available := EconomySystem.new().r24_available_cash(state) if id == &"spirit_stones" else _warehouse_available(id)
        var amount := "Có: %d\nCần: %d" % [available,need] if mine else "%s / %s" % [_compact_number(available),_compact_number(need)]
        _facility_dash_resource(grid,&"spirit_stone" if id == &"spirit_stones" else id,amount,"Đủ vật tư" if mine and available >= need else ("Thiếu vật tư" if mine else "Khả dụng / cần"),available >= need)
        var card := grid.get_child(grid.get_child_count()-1) as Control
        if card != null:
            card.tooltip_text = "%d / %d" % [available,need]

func _facility_actions_quotes() -> void:
    var site := _facility_dashboard_site()
    var box := VBoxContainer.new()
    box.name = "FacilityUpgradeCards"
    box.set_meta("ui03_category","upgrade")
    building_management_container.add_child(box)
    building_management_container.move_child(box,0)
    var system := BuildingSystem.new()
    if site == null:
        _facility_dash_label(box,"CHƯA XÂY CÔNG TRÌNH",18)
        if selected_building == SectMapPresentation.DEST_FORGE and R24EarnedGear.enabled(state):
            _facility_actions_cost_grid(box,{"linh_moc":8,"thanh_thiet":10,"spirit_stones":30})
            _facility_dash_label(box,"Xây điện · 38 phút mô phỏng",14)
    elif site.is_upgrading():
        _facility_dash_progress(box,"NÂNG CẤP  Lv%d › %d" % [site.level,site.upgrade_target_level],_upgrade_eta_text(site),100.0*site.upgrade_progress/maxf(1.0,site.upgrade_required_work),true)
    elif site.level >= site.max_level:
        _facility_dash_label(box,"Lv%d / %d   ·   ĐÃ TỐI ĐA" % [site.level,site.max_level],22)
    elif selected_building == SectMapPresentation.DEST_FORGE:
        var plan: Dictionary = R24EarnedGear.catalogue().get("forge_upgrades",{}).get(str(site.level),{})
        if not plan.is_empty():
            _facility_dash_label(box,"Lv%d › Lv%d" % [site.level,site.level+1],22)
            var costs: Dictionary = Dictionary(plan.get("bom",{})).duplicate(true)
            costs["spirit_stones"] = int(plan.get("fee",0))
            _facility_actions_cost_grid(box,costs)
            _facility_dash_label(box,"Đại Điện ≥ Lv%d · %d phút mô phỏng" % [int(plan.get("hall_min",0)),int(plan.get("minutes",0))],14)
        else:
            _facility_dash_label(box,"Chưa có chi phí nâng cấp hợp lệ",15)
    else:
        _facility_dash_label(box,"Lv%d › Lv%d" % [site.level,site.level+1],22)
        var costs := system.sx_v55_upgrade_cost(state,site)
        var check := system.can_start_upgrade(state,site.id)
        if not costs.is_empty():
            _facility_actions_cost_grid(box,costs)
            _facility_dash_label(box,_upgrade_eta_text(site,true),14)
        else:
            _facility_dash_label(box,"Chưa có chi phí hợp lệ",15)
        if not bool(check.get("ok",false)):
            _facility_dash_label(box,_building_upgrade_reason(check),13,Color("a33d32")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    if site != null and selected_building != SectMapPresentation.DEST_FORGE:
        var annex := system.preview_production_annex(state,site.building_type)
        _facility_dash_label(box,"XÂY THÊM",16)
        var cost: Dictionary = annex.get("cost",{})
        if not cost.is_empty():
            _facility_actions_cost_grid(box,cost)
        if not bool(annex.get("ok",false)):
            _facility_dash_label(box,"Chưa khả dụng: "+str(annex.get("reason","")),12,Color("a33d32"))
    if site == null:
        return
    var production := VBoxContainer.new()
    production.name = "FacilityProductionControlsIntro"
    production.set_meta("ui03_category","production")
    building_management_container.add_child(production)
    building_management_container.move_child(production,0)
    if selected_building in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST]:
        var grid := _facility_dash_grid(production,2)
        _facility_dash_stock(grid,system_selected_dashboard_resource(site))
        _facility_finite_source_card(production,site,system_selected_dashboard_resource(site))
        _facility04_source_warning(production,site,system_selected_dashboard_resource(site))
        _ir02_consumer_card(production,site,system_selected_dashboard_resource(site))
        var rate := _facility_dash_card(grid)
        _facility_dash_label(rate,"MẺ ĐANG CHẠY / PHÚT",12)
        _facility_dash_label(rate,_ir02_rate_text(site),17).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        if selected_building == SectMapPresentation.DEST_MINE and not _facility04_jobs(site).is_empty():
            _facility_dash_jobs(production,site,true)
        else:
            var snapshot := _map_worksite_snapshot(site)
            _facility_dash_progress(production,"TIẾN ĐỘ",str(snapshot.get("detail","Chưa có mẻ")),float(snapshot.get("progress",0.0)),bool(snapshot.get("active",false)))
    elif selected_building == SectMapPresentation.DEST_ALCHEMY_HALL:
        _facility_dash_recipe(production,site)
    elif selected_building == SectMapPresentation.DEST_SPIRIT_FIELD:
        _facility04_plot_grid(production,site)
        var grid := _facility_dash_grid(production,3)
        for id in [&"linh_coc",&"thanh_linh_thao",&"tu_van_thao"]:
            _facility_dash_stock(grid,id)
    else:
        _facility04_forge_header(production,site)
        var grid := _facility_dash_grid(production,4)
        for id in [&"thanh_thiet",&"linh_moc",&"tinh_lang_bi",&"yeu_dan"]:
            _facility_dash_stock(grid,id)

func _facility_actions_roster() -> void:
    var box := VBoxContainer.new()
    box.name = "FacilityPortraitRoster"
    box.set_meta("ui03_category","crew")
    box.add_theme_constant_override("separation",5)
    building_management_container.add_child(box)
    building_management_container.move_child(box,0)
    var toolbar := HBoxContainer.new()
    box.add_child(toolbar)
    var search := LineEdit.new()
    search.name = "FacilityPortraitSearch"
    search.placeholder_text = "Tìm tên đệ tử"
    search.text = _facility_action_query
    search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    search.custom_minimum_size.y = 34
    search.text_changed.connect(_facility_actions_search)
    toolbar.add_child(search)
    var all := CheckButton.new()
    all.name = "FacilityPortraitAll"
    all.text = "Tất cả đệ tử"
    all.custom_minimum_size.x = 168
    all.button_pressed = _facility_action_all
    all.toggled.connect(_facility_actions_all)
    toolbar.add_child(all)
    if _cj01_active():
        var profile := _review_art_profile()
        var theme: Theme = CJ02_LIVING.component_theme(SECT_UI_THEME.profile_font(profile,"body"),profile)
        search.theme = theme
        all.theme = theme
    var grid := GridContainer.new()
    grid.name = "FacilityPortraitGrid"
    grid.columns = _facility_portrait_page_size()
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation",5)
    box.add_child(grid)
    var detail := _facility_dash_label(box,"",15)
    detail.name = "Facility04WorkerDetail"
    detail.clip_text = selected_building != SectMapPresentation.DEST_MINE
    if selected_building == SectMapPresentation.DEST_MINE:
        detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var pages := HBoxContainer.new()
    box.add_child(pages)
    for pair in [["FacilityPortraitPrev","‹",-1],["FacilityPortraitPage","",0],["FacilityPortraitNext","›",1]]:
        if int(pair[2]) == 0:
            var label := _facility_dash_label(pages,"",14)
            label.name = str(pair[0])
            label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        else:
            var button := Button.new()
            button.name = str(pair[0])
            button.text = str(pair[1])
            button.custom_minimum_size = Vector2(40,30)
            button.pressed.connect(_facility_actions_page_by.bind(int(pair[2])))
            pages.add_child(button)

func _facility_actions_search(value: String) -> void:
    _facility_action_query = value
    _facility_action_page = 0
    _facility_action_signature = ""
    _facility_actions_sync()

func _facility_actions_all(value: bool) -> void:
    _facility_action_all = value
    _facility_action_page = 0
    _facility_action_signature = ""
    _facility_actions_sync()

func _facility_actions_page_by(delta: int) -> void:
    _facility_action_page = maxi(0,_facility_action_page+delta)
    _facility_action_worker = ""
    _facility_action_signature = ""
    _facility_actions_sync()

func _facility_actions_pick(id: String) -> void:
    _facility_action_worker = id
    _facility_action_signature = ""
    for child in building_management_container.get_children():
        if child is OptionButton and bool(child.get_meta("ui03_shared_worker",false)):
            var picker := child as OptionButton
            for index in range(picker.item_count):
                if str(picker.get_item_metadata(index)) == id:
                    if picker.selected != index:
                        picker.select(index)
                        picker.item_selected.emit(index)
                    break
    _facility_actions_sync()

func _facility_actions_set(section: String) -> void:
    _facility_action_section = section
    building_operation_scroll.scroll_vertical = 0
    _facility_apply_tab()

func _facility_actions_render_roster() -> void:
    var box := building_management_container.get_node_or_null("FacilityPortraitRoster") as VBoxContainer
    if box == null:
        return
    var grid := box.get_node_or_null("FacilityPortraitGrid") as GridContainer
    var assigned: Array = _facility_dash_worker_ids(_facility_dashboard_site())
    var query := _facility_action_query.strip_edges().to_lower()
    var ids: Array[String] = []
    for child in building_management_container.get_children():
        if not bool(child.get_meta("ui03_worker_row",false)):
            continue
        var id := str(child.name).trim_prefix("Person_")
        var actor: DiscipleState = state.disciples.get(StringName(id))
        if actor == null or (not _facility_action_all and not assigned.is_empty() and not assigned.has(actor.id)):
            continue
        if query.is_empty() or actor.display_name.to_lower().contains(query):
            ids.append(id)
    var page_size := _facility_portrait_page_size()
    var pages := maxi(1,ceili(float(ids.size())/float(page_size)))
    _facility_action_page = clampi(_facility_action_page,0,pages-1)
    var start := _facility_action_page*page_size
    var finish := mini(start+page_size,ids.size())
    var selected_index := ids.find(_facility_action_worker)
    if selected_index < start or selected_index >= finish:
        _facility_action_worker = ids[start] if start < ids.size() else ""
    var site := _facility_dashboard_site()
    var work := _facility04_worker_jobs(site)
    var signature := "%s|%s|%d|%s" % [",".join(ids),_facility_action_worker,_facility_action_page,JSON.stringify(work)]
    if signature != _facility_action_signature:
        _facility_action_signature = signature
        _facility_dash_clear(grid)
        for index in range(start,finish):
            var id := ids[index]
            var actor: DiscipleState = state.disciples.get(StringName(id))
            var button := _facility04_portrait(grid,actor,site,work,id == _facility_action_worker,Vector2(166,158) if selected_building == SectMapPresentation.DEST_MINE else Vector2(115,122))
            button.name = "FacilityPortrait_"+id
            button.pressed.connect(_facility_actions_pick.bind(id))
        if ids.is_empty():
            _facility_dash_label(grid,"Không có đệ tử phù hợp",14)
        var page := box.find_child("FacilityPortraitPage",true,false) as Label
        page.text = "%d đệ tử · Trang %d/%d" % [ids.size(),_facility_action_page+1,pages]
        var prev := box.find_child("FacilityPortraitPrev",true,false) as Button
        var next := box.find_child("FacilityPortraitNext",true,false) as Button
        prev.disabled = _facility_action_page == 0
        next.disabled = _facility_action_page+1 >= pages
    var detail := box.get_node_or_null("Facility04WorkerDetail") as Label
    var selected_actor: DiscipleState = state.disciples.get(StringName(_facility_action_worker))
    if detail != null:
        detail.text = "%s · Nghề Lv%d · Thể lực %.0f · %s" % [selected_actor.display_name,_facility04_prof_level(selected_actor,site),selected_actor.stamina,_facility04_worker_status(selected_actor,site,work)] if selected_actor != null else "Chọn một đệ tử"
        detail.tooltip_text = detail.text
    for child in building_management_container.get_children():
        if bool(child.get_meta("ui03_worker_row",false)):
            child.visible = str(child.name) == "Person_"+_facility_action_worker and ids.has(_facility_action_worker)

func _facility_actions_sync() -> void:
    if building_operation_panel == null or building_management_container == null:
        return
    var nav := building_operation_panel.get_node_or_null("FacilityActionNav") as HBoxContainer
    if not _facility_dashboard_enabled() or _facility_tab_index != 1:
        if nav != null:
            nav.hide()
        return
    if nav == null:
        nav = HBoxContainer.new()
        nav.name = "FacilityActionNav"
        nav.add_theme_constant_override("separation",6)
        building_operation_panel.add_child(nav)
        for entry in [["production","Sản xuất"],["crew","Nhân lực"],["upgrade","Nâng cấp"],["advanced","Chuyên sâu"]]:
            var button := Button.new()
            button.name = "FacilityAction_"+str(entry[0])
            button.text = str(entry[1])
            button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            button.custom_minimum_size = Vector2(140,34)
            button.pressed.connect(_facility_actions_set.bind(str(entry[0])))
            nav.add_child(button)
    var picker := building_operation_panel.get_node_or_null("MineOreHero") as Control
    var top := 334 if picker != null and picker.visible else 254
    nav.position = Vector2(466,top)
    var nav_height: float = 48.0 if _cj01_active() else 38.0
    var nav_gap: float = nav_height+6.0
    nav.size = Vector2(764,nav_height)
    nav.show()
    building_operation_scroll.position = Vector2(466,top+nav_gap)
    var bottom := 646 if not building_management_feedback.is_empty() else 684
    building_operation_scroll.size = Vector2(764,bottom-top-nav_gap)
    if _cj18_composition_active():
        nav.position = Vector2(406,242)
        nav.size = Vector2(740,48)
        building_operation_scroll.position = Vector2(406,296)
        building_operation_scroll.size = Vector2(740,(600 if not building_management_feedback.is_empty() else 628)-296)
    for child in nav.get_children():
        var button := child as Button
        var active := str(button.name) == "FacilityAction_"+_facility_action_section
        _facility04_action_skin(button,active)
        button.alignment = HORIZONTAL_ALIGNMENT_CENTER
        if selected_building == SectMapPresentation.DEST_SPIRIT_FIELD:
            button.text = str({"FacilityAction_production":"Canh tác","FacilityAction_crew":"Nhân lực","FacilityAction_upgrade":"Nâng cấp","FacilityAction_advanced":"Đất & giống"}.get(str(button.name),button.text))
        else:
            button.text = str({"FacilityAction_production":"Sản xuất","FacilityAction_crew":"Nhân lực","FacilityAction_upgrade":"Nâng cấp","FacilityAction_advanced":"Chuyên sâu"}.get(str(button.name),button.text))
            if selected_building == SectMapPresentation.DEST_MINE:
                button.add_theme_font_size_override("font_size",16)
    for child in building_management_container.get_children():
        if not child is Control:
            continue
        var section := str(child.get_meta("ui03_category","production"))
        var shared := bool(child.get_meta("ui03_shared_worker",false))
        child.visible = (section == _facility_action_section or (shared and _facility_action_section != "crew")) and not bool(child.get_meta("ui03_legacy_toolbar",false)) and not bool(child.get_meta("ui03_worker_row",false))
        if child.visible and child is Label and child.has_meta("ui03_heading"):
            child.add_theme_font_size_override("font_size",16)
    if _facility_action_section == "crew":
        _facility_actions_render_roster()
    for child in building_management_container.get_children():
        if child is Control and child.visible:
            _facility_actions_style(child)

func _facility_actions_style(node: Node) -> void:
    if node is Button and not node is OptionButton and not node is CheckButton:
        var button := node as Button
        if bool(button.get_meta("ui04_portrait",false)):
            _facility04_portrait_style(button,bool(button.get_meta("ui04_selected",false)))
        elif not str(button.name).begins_with("FacilityPortrait_"):
            var primary := button.text.begins_with("Nâng cấp") or button.text.begins_with("Gieo") or button.text.begins_with("Luyện") or button.text.begins_with("Khai khoáng") or button.text.begins_with("✓ ")
            _facility04_action_skin(button,primary)
            button.alignment = HORIZONTAL_ALIGNMENT_CENTER
            if button.tooltip_text.is_empty():
                button.tooltip_text = button.text
            if _cj18_composition_active() and button.text.length() > 32 and button.text.count(" · ") >= 2 and not button.text.contains("\n"):
                var full_text := button.text
                var parts := full_text.split(" · ",true,1)
                button.text = parts[0]+"\n"+parts[1]
                if not button.tooltip_text.contains(full_text):
                    button.tooltip_text = full_text+"\n"+button.tooltip_text
                button.add_theme_font_size_override("font_size",14)
                button.custom_minimum_size.y = 64
    elif node is OptionButton and selected_building == SectMapPresentation.DEST_MINE:
        var option := node as OptionButton
        option.custom_minimum_size.y = maxi(40,int(option.custom_minimum_size.y))
        option.add_theme_font_size_override("font_size",15)
    elif node is CheckButton:
        var check := node as CheckButton
        check.clip_text = false
        check.add_theme_color_override("font_color",Color("24443a"))
        check.add_theme_color_override("font_hover_color",Color("24443a"))
        check.add_theme_color_override("font_pressed_color",Color("24443a"))
    elif node is Label:
        var label := node as Label
        if str(label.name).begins_with("MineUpgradeStatus") or str(label.name).begins_with("UpgradeStatus_"):
            if label.tooltip_text.is_empty():
                label.tooltip_text = label.text
            label.hide()
    for child in node.get_children():
        _facility_actions_style(child)


func _art05_repack_galleries() -> void:
    if building_operation_live_content == null:
        return
    var gallery := building_operation_live_content.get_node_or_null("Art02WarehouseStockGallery") as GridContainer
    if gallery != null:
        gallery.columns = 5 if selected_building == SectMapPresentation.DEST_WAREHOUSE else 2
        for child in gallery.get_children():
            if child is Control:
                child.custom_minimum_size.x = 220 if selected_building == SectMapPresentation.DEST_WAREHOUSE else 174
    var alchemy := building_operation_live_content.get_node_or_null("Art02AlchemyIngredientGallery") as HBoxContainer
    if alchemy != null:
        # Turn an overflowing horizontal recipe strip into a two-column real inventory view.
        var grid := GridContainer.new()
        grid.name = "Art02AlchemyIngredientGallery"
        grid.columns = 2
        grid.add_theme_constant_override("h_separation",6)
        grid.add_theme_constant_override("v_separation",6)
        var parent := alchemy.get_parent()
        var idx := alchemy.get_index()
        for item in alchemy.get_children():
            alchemy.remove_child(item)
            item.custom_minimum_size.x = 170
            grid.add_child(item)
        parent.remove_child(alchemy)
        alchemy.queue_free()
        parent.add_child(grid)
        parent.move_child(grid,idx)

func _art05_tint() -> void:
    var accent := _art05_accent()
    var frame := building_operation_panel.get_node_or_null("Art05PremiumJadeFrame")
    if frame != null:
        frame.set("accent",accent)
        frame.queue_redraw()
    var aura := get_node_or_null("Art06WorldAtmosphere") as Control
    if aura != null:
        aura.set("accent",accent)
        aura.call("set_activity",_art02_working_now())
    if building_operation_scroll != null:
        _art05_style_content_tree(building_operation_scroll)
    if building_operation_live_content != null:
        _art05_style_content_tree(building_operation_live_content)

func _art05_style_content_tree(node: Node) -> void:
    for child in node.get_children():
        if child is Label:
            var label := child as Label
            if bool(label.get_meta("ui03_owned_label",false)):
                continue
            label.add_theme_color_override("font_color",ART05_WHITE)
            label.custom_minimum_size.x = minf(label.custom_minimum_size.x,357.0)
            label.autowrap_mode = TextServer.AUTOWRAP_OFF if label.clip_text else TextServer.AUTOWRAP_WORD_SMART
            # VIS-07 screenshot review: operation details were too fine at
            # 1280x720. Enforce a restrained 13px floor inside scrolling panels.
            label.add_theme_font_size_override("font_size",maxi(13,label.get_theme_font_size("font_size")))
            if label.text.length() > 90 and not label.clip_text:
                label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        elif child is PanelContainer:
            var card := child as PanelContainer
            if card.name.begins_with("Art02Item_") or card.name.begins_with("ResourceBatchCard") or card.name.begins_with("SpiritPlotCard") or card.name.begins_with("LegacyResourceCycleCard"):
                # VIS-06: consistent material for genuine warehouse/alchemy
                # cards; do not invent a grade for an ungraded stack.
                var accent := _art05_accent()
                var finish := _art05_style(Color(0.054,0.142,0.166,0.98),
                    Color(accent.r,accent.g,accent.b,0.74),1,8)
                finish.shadow_color = Color(accent.r,accent.g,accent.b,0.13)
                finish.shadow_size = 3
                card.add_theme_stylebox_override("panel",finish)
        elif child is Button:
            var button := child as Button
            button.custom_minimum_size.x = minf(button.custom_minimum_size.x,338.0)
            button.clip_text = true
            if button.text.contains("Xây thêm") and button.text.length() > 22:
                button.tooltip_text = button.text
                button.text = "+ Xây thêm công trình"
            button.add_theme_font_size_override("font_size",maxi(12,button.get_theme_font_size("font_size")))
        elif child is ProgressBar:
            var bar := child as ProgressBar
            bar.custom_minimum_size.y = 7
            _review_progress_skin(bar)
        _art05_style_content_tree(child)


# VIS-01/02: additive quality presentation on the one real playable scene.
const VIS_QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
const VIS_EQUIPMENT = preload("res://src/presentation/uiux/sect_equipment_material_v1.gd")

func _art05_reveal_popup(control: Control) -> void:
    if not is_instance_valid(control) or not VIS_QUALITY.effects_enabled:
        return
    if _cj01_active():
        CJ02_LIVING.native_popup_motion(control,VIS_QUALITY.reduced_motion,_review_art_profile())
        return
    control.pivot_offset = control.size * 0.5
    control.modulate.a = 0.0
    var tween := control.create_tween()
    tween.set_trans(Tween.TRANS_QUAD)
    tween.set_ease(Tween.EASE_OUT)
    if VIS_QUALITY.reduced_motion:
        tween.tween_property(control, "modulate:a", 1.0, 0.10)
        return
    control.scale = Vector2(0.985, 0.985)
    tween.set_parallel(true)
    tween.tween_property(control, "modulate:a", 1.0, 0.18)
    tween.tween_property(control, "scale", Vector2.ONE, 0.18)

func _art05_skin_quick_assignment(panel: Panel) -> void:
    panel.add_theme_stylebox_override("panel",_art05_style(FG_DEEP,FG_GOLD,2,16))
    for node in panel.find_children("*","Label",true,false):
        var label := node as Label
        var color := FG_WHITE
        if label.text.begins_with("PHÂN CÔNG ·"):
            color = FG_GOLD
            label.add_theme_font_size_override("font_size",22)
        elif label.get_parent() == panel and label.position.y >= 90.0:
            color = FG_GOLD
        elif label.get_parent() == panel:
            color = FG_MUTE
        elif label.name.begins_with("QuickAssignStatus"):
            color = FG_MUTE
        elif label.text.begins_with("MỎ KHOÁNG") or label.text.begins_with("LINH LÂM") or label.text.begins_with("LINH ĐIỀN"):
            color = FG_GOLD
        label.add_theme_color_override("font_color",color)
        if str(label.name).begins_with("QuickAssignStatus_"):
            label.tooltip_text = label.text
            label.mouse_filter = Control.MOUSE_FILTER_PASS
            label.custom_minimum_size.x = 0
            label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            var entry := label.get_parent() as HBoxContainer
            var site_id := str(label.name).trim_prefix("QuickAssignStatus_")
            var site: BuildingState = state.buildings.get(site_id) if state != null else null
            if entry != null and site != null:
                var art_key: String = str({
                    "mine":"mine","linh_forest":"forest","spirit_field":"field",
                    "alchemy_hall":"alchemy","r24_forge":"forge"
                }.get(str(site.building_type),"disciple"))
                var icon := _facility04_picture(entry,IMPERIAL_UI02.texture("facilities/"+art_key),Vector2(40,40))
                icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
                entry.move_child(icon,0)
    for node in panel.find_children("*","Button",true,false):
        var button := node as Button
        var background := Color(0.045,0.145,0.15,0.98)
        if button.name == "QuickAssignmentCancelPendingCommand":
            background = Color(0.30,0.105,0.12,0.98)
        button.add_theme_color_override("font_color",FG_WHITE)
        button.add_theme_color_override("font_hover_color",FG_GOLD)
        button.add_theme_color_override("font_disabled_color",FG_MUTE)
        button.add_theme_stylebox_override("normal",_art05_style(background,FG_MUTE,1,8))
        button.add_theme_stylebox_override("hover",_art05_style(background.lightened(0.10),FG_GOLD,2,8))
        button.add_theme_stylebox_override("pressed",_art05_style(background.darkened(0.10),FG_GOLD,2,8))
        button.add_theme_stylebox_override("disabled",_art05_style(Color(0.085,0.12,0.12,0.92),FG_MUTE.darkened(0.18),1,8))

func _refresh_disciple_summary_content() -> void:
    super._refresh_disciple_summary_content()
    if disciple_summary_panel == null or state == null or not state.disciples.has(selected_id):
        return
    var actor: DiscipleState = state.disciples[selected_id]
    var quality := str(actor.disciple_quality)
    VIS_QUALITY.apply_name(disciple_summary_name, quality)
    VIS_QUALITY.apply_edge(disciple_summary_panel, quality)
    if _alchemy_review_direction() == "neo" and _disciple_summary_is_open():
        _neo_fit_disciple_summary()

# Measure real wrapped text at its existing readable width, not scaled text.
func _neo_label_height(label: Label, floor_height: float = 18.0) -> float:
    return maxf(floor_height,maxf(label.get_combined_minimum_size().y,float(label.get_line_count()*label.get_line_height())+4.0))

func _neo_fit_disciple_summary() -> void:
    var scroll := disciple_summary_panel.get_node_or_null("DiscipleSummaryBodyScroll") as ScrollContainer
    if scroll == null:
        return
    var buttons: Array[Button] = []
    for node in disciple_summary_panel.get_children():
        if node is Button and node.name != "CloseSummary":
            var button := node as Button
            if not button.has_meta("neo_original_y"):
                button.set_meta("neo_original_y",button.position.y)
            if button.visible:
                buttons.append(button)
    # Group buttons by their original row, preserving all enabled/disabled actions.
    var groups: Dictionary = {}
    var row_keys: Array[float] = []
    for button in buttons:
        var key := float(button.get_meta("neo_original_y"))
        if not groups.has(key):
            groups[key] = []
            row_keys.append(key)
        groups[key].append(button)
    row_keys.sort()
    var footer_height := 8.0
    for key in row_keys:
        var height := 0.0
        for button in groups[key]:
            height = maxf(height,button.size.y)
        footer_height += height+4.0
    var available := maxf(80.0,570.0-scroll.position.y-footer_height-8.0)
    scroll.size.y = clampf(_neo_label_height(disciple_summary_body,56.0)+4.0,56.0,available)
    var cursor := scroll.position.y+scroll.size.y+8.0
    for key in row_keys:
        var height := 0.0
        for button in groups[key]:
            button.position.y = cursor
            height = maxf(height,button.size.y)
        cursor += height+4.0
    disciple_summary_panel.size.y = cursor+8.0

func _open_disciple_deep_screen(disciple_id: StringName, tab_name: String = "Tổng Quan", preserve_feedback: bool = false) -> void:
    super._open_disciple_deep_screen(disciple_id, tab_name, preserve_feedback)
    if state == null or not state.disciples.has(disciple_id) or popup_layer == null:
        return
    var panel := popup_layer.find_child("DiscipleDeepScreen", true, false) as Panel
    if panel == null:
        return
    var quality := str((state.disciples[disciple_id] as DiscipleState).disciple_quality)
    var portrait := panel.find_child("ASCharProfilePortrait", true, false) as Control
    if portrait == null:
        portrait = panel.find_child("SourceAProfilePortrait", true, false) as Control
    if portrait == null:
        portrait = panel.find_child("VisualCatalogPortraitFallback", true, false) as Control
    if portrait != null:
        var showcase := portrait.get_parent() as Control
        # The original TextureRect size was assigned before its expand mode,
        # so large imported portraits could keep a texture-sized minimum rect.
        # Assign the display bounds after disabling that minimum and reserve
        # an independent text region below the portrait.
        showcase.clip_contents = true
        if portrait is TextureRect:
            var art := portrait as TextureRect
            art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
            art.position = Vector2(8,4)
            art.size = Vector2(284,242)
        else:
            portrait.position = Vector2(54,25)
        # FG10 visual closure: the original crystal/edge art belongs to the
        # portrait stage, never the identity and occupation text below it.
        VIS_QUALITY.apply_edge(showcase, quality)
        VIS_QUALITY.apply_frame_material(showcase, quality)
        VIS_QUALITY.apply_backlight(showcase, Rect2(Vector2(8, 8), Vector2(284, 238)), quality)
        for layer_name in ["VIS02QualityEdge","VIS02CrystalArtwork","VIS02AstralMotes"]:
            var layer := showcase.get_node_or_null(layer_name) as Control
            if layer != null:
                layer.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
                layer.position = Vector2(7,6)
                layer.size = Vector2(286,240)
        # FG10 ART: actual painted Imperial UI02 material, not a full UI
        # screenshot or a repeated ornate frame. Keep quality art above it.
        var painted_stage := _fg10_painted_layer(showcase,"FG10PaintedPortraitStage","ui/jade_panel",Rect2(0.14,0.29,0.72,0.57),Rect2(8,8,284,236),Color(0.77,0.86,0.80,0.93),true)
        var stage_cloud := _fg10_painted_layer(showcase,"FG10StageCloud","ui/cloud_corner",Rect2(0,0,1,1),Rect2(10,10,88,88),Color(1,1,1,0.43),false)
        if stage_cloud != null and painted_stage != null:
            showcase.move_child(stage_cloud,painted_stage.get_index()+1)
        var actor_name := (state.disciples[disciple_id] as DiscipleState).display_name
        for child in showcase.get_children():
            if child is Label:
                var label := child as Label
                if label.text == actor_name or label.text.begins_with(str(DiscipleGeneratorV2.QUALITY_NAMES.get(quality, "---")) + " · "):
                    VIS_QUALITY.apply_name(label, quality)
                label.z_index = 2
                label.tooltip_text = label.text
                label.clip_text = true
                label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
                label.autowrap_mode = TextServer.AUTOWRAP_OFF
                label.custom_minimum_size = Vector2.ZERO
                label.mouse_filter = Control.MOUSE_FILTER_PASS
                label.position.x = 18.0
                label.size.x = showcase.size.x-36.0
                label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
                if label.text == actor_name:
                    label.position.y = 253.0
                    label.size.y = 29.0
                    label.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
                    label.add_theme_font_size_override("font_size",24)
                elif label.name == "DiscipleDeepCurrentStatus":
                    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
                    label.add_theme_color_override("font_color",FG_WHITE)
                    label.add_theme_font_size_override("font_size",12)
                    label.add_theme_constant_override("line_spacing",1)
                    label.position = Vector2(18,303)
                    label.size = Vector2(showcase.size.x-36.0,74)
                    var actor := state.disciples[disciple_id] as DiscipleState
                    var life: Dictionary = _disciple_snapshot(actor).get("life",{})
                    var status_lines: PackedStringArray = label.text.split("\n")
                    if status_lines.size() >= 3:
                        status_lines[2] = "HP %s/%s · Thể lực %s/100" % [
                            _fg09_number(float(life.get("hp",actor.hp))),
                            _fg09_number(float(life.get("max_hp",actor.max_hp))),
                            _fg09_number(float(life.get("expedition_stamina",actor.stamina)))]
                        label.text = "\n".join(status_lines)
                else:
                    label.position.y = 282.0
                    label.size.y = 19.0
                    if label.text.begins_with(str(DiscipleGeneratorV2.QUALITY_NAMES.get(quality, "---")) + " · "):
                        label.text = label.text.split(" · ",false,1)[0]
                    label.add_theme_font_size_override("font_size",12)
        var caption_panel := Panel.new()
        caption_panel.name = "ProfileIdentityBackdrop"
        caption_panel.position = Vector2(8,250)
        caption_panel.size = Vector2(284,136)
        caption_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
        var caption_skin := _art05_style(Color("102b29"),Color("a38b57"),1,8)
        caption_skin.shadow_size = 0
        caption_panel.add_theme_stylebox_override("panel",caption_skin)
        showcase.add_child(caption_panel)
        showcase.move_child(caption_panel,portrait.get_index()+1)
        # Approved Imperial UI02 painted corner source, independent of labels.
        var corner_texture: Texture2D = IMPERIAL_UI02.texture("ui/gold_corner")
        if corner_texture != null:
            for side in range(2):
                var corner := TextureRect.new()
                corner.name = "FG10IdentityCorner%d" % side
                corner.texture = corner_texture
                corner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
                corner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
                corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
                corner.position = Vector2(3 if side == 0 else 263,3)
                corner.size = Vector2(18,18)
                corner.flip_h = side == 0
                caption_panel.add_child(corner)
    var roster := panel.find_child("DeepDiscipleRoster", true, false) as VBoxContainer
    if roster != null:
        for raw_entry in roster.get_children():
            if not (raw_entry is Button):
                continue
            var entry := raw_entry as Button
            var pieces := entry.tooltip_text.split(" · ")
            if pieces.size() < 2:
                continue
            var entry_quality := VIS_QUALITY.id_from_name(pieces[1])
            if entry_quality.is_empty():
                continue
            var old_style := entry.get_theme_stylebox("normal") as StyleBoxFlat
            if old_style != null:
                var new_style := old_style.duplicate() as StyleBoxFlat
                new_style.border_color = VIS_QUALITY.color_for(entry_quality)
                entry.add_theme_stylebox_override("normal", new_style)
            var portrait_row := entry.get_node_or_null("VerifiedSourceARosterCard")
            if portrait_row == null:
                portrait_row = entry.get_node_or_null("ASCharRosterCard")
            if portrait_row != null:
                for inner in portrait_row.find_children("*", "Label", true, false):
                    if inner is Label and (inner as Label).text == pieces[0]:
                        VIS_QUALITY.apply_name(inner as Label, entry_quality)
            else:
                VIS_QUALITY.apply_button(entry, entry_quality)
    # Reuse the canonical school action. Two overlapping school buttons previously
    # competed with the effects control for actual mouse input.
    var school_button := panel.get_node_or_null("DeepSchoolSkillsButton") as Button
    if school_button != null:
        school_button.text = "Môn phái · Kỹ năng"
        _fg05_raster_button(school_button,"resources/manual",23)
        # The ART05 screen has a single canonical close/back flow.
        var old_action := Callable(self,"_open_aschar_school_screen").bind(disciple_id)
        if school_button.pressed.is_connected(old_action):
            school_button.pressed.disconnect(old_action)
        school_button.pressed.connect(Callable(self,"_aschar_open_school_skills").bind(disciple_id))
        school_button.position = Vector2(414,12)
        school_button.size = Vector2(323,44)
        school_button.add_theme_font_size_override("font_size",14)
        school_button.add_theme_stylebox_override("normal",_art05_style(FG_JADE,FG_GOLD,1,9))
    var toggle := Button.new()
    toggle.name = "VISReducedMotionToggle"
    toggle.text = "Hiệu ứng: %s" % VIS_QUALITY.mode_label()
    toggle.tooltip_text = "Điều chỉnh hiệu ứng phẩm chất và chuyển cảnh hồ sơ; không thay đổi kỹ năng, thông số hoặc Save."
    toggle.position = Vector2(244,12)
    toggle.size = Vector2(158,44)
    toggle.add_theme_font_size_override("font_size",12)
    toggle.add_theme_color_override("font_color",FG_WHITE)
    toggle.add_theme_stylebox_override("normal",_art05_style(FG_JADE,FG_GOLD,1,9))
    toggle.pressed.connect(Callable(self,"_vis_toggle_profile_reduced").bind(disciple_id,tab_name),CONNECT_DEFERRED)
    panel.add_child(toggle)
    if tab_name == "Trang bị":
        VIS_EQUIPMENT.apply_profile(panel, state.disciples[disciple_id] as DiscipleState, state)
    if tab_name == "Bách Nghệ" and portrait != null:
        _ir01_fit_profession_showcase(panel,portrait)
    _r2_profile_skin(panel,tab_name)
    _fg09_profile_finish(panel,tab_name,state.disciples[disciple_id] as DiscipleState)
    if tab_name == "Trang bị":
        FG10_GOLDEN.apply_profile(panel,portrait,_disciple_profile_tab_label(tab_name))
    # IR01 native CI 50475211069: ART05's school/effects controls covered
    # the inherited profession entry. Allocate its own real click target.
    var profession_entry := panel.get_node_or_null("IR01ProfessionOpen") as Button
    if profession_entry != null and school_button != null:
        profession_entry.position = Vector2(414,12)
        profession_entry.size = Vector2(132,44)
        profession_entry.clip_text = true
        school_button.position = Vector2(554,12)
        school_button.size = Vector2(183,44)
        school_button.clip_text = true
        school_button.add_theme_font_size_override("font_size",12)
        _fg05_raster_button(profession_entry,"resources/manual",18)
        profession_entry.add_theme_font_size_override("font_size",13)
        var profession_active := tab_name == "Bách Nghệ"
        profession_entry.add_theme_stylebox_override("normal",_art05_style(FG_GOLD if profession_active else FG_JADE,FG_GOLD,1,8))
        profession_entry.add_theme_stylebox_override("hover",_art05_style(Color("416757"),FG_GOLD,1,8))
        profession_entry.add_theme_stylebox_override("pressed",_art05_style(Color("294a3d"),FG_GOLD,1,8))
        profession_entry.add_theme_color_override("font_color",FG_DEEP if profession_active else FG_WHITE)
        profession_entry.add_theme_color_override("font_hover_color",FG_WHITE)
        profession_entry.add_theme_color_override("font_pressed_color",FG_WHITE)
    _art05_reveal_popup(panel)

# CI50515579642: give Bách Nghệ more reading width without scaling the
# character or shrinking the identity text. Keep other profile tabs intact.
func _ir01_fit_profession_showcase(panel: Panel, portrait: Control) -> void:
    var showcase := portrait.get_parent() as Control
    var scroll := panel.find_child("DiscipleTabContentScroll",true,false) as ScrollContainer
    if showcase == null or scroll == null:
        return
    var details := scroll.get_parent() as Panel
    if details == null:
        return
    var target_width := 232.0
    var reclaimed := maxf(0.0,showcase.size.x-target_width)
    if reclaimed <= 0.0:
        return
    showcase.size.x = target_width
    details.position.x -= reclaimed
    details.size.x += reclaimed
    if portrait is TextureRect:
        portrait.position.x = 8.0
        portrait.size.x = target_width-16.0
    else:
        portrait.position.x = (target_width-portrait.size.x)*0.5
    for layer_name in ["FG10PaintedPortraitStage","VIS02QualityEdge","VIS02CrystalArtwork","VIS02AstralMotes"]:
        var layer := showcase.get_node_or_null(layer_name) as Control
        if layer != null:
            layer.size.x = target_width-2.0*layer.position.x
    var identity := showcase.get_node_or_null("ProfileIdentityBackdrop") as Control
    if identity != null:
        identity.size.x = target_width-16.0
        var corner := identity.get_node_or_null("FG10IdentityCorner1") as Control
        if corner != null:
            corner.position.x = identity.size.x-21.0
    for child in showcase.get_children():
        if child is Label:
            var label := child as Label
            label.position.x = 12.0
            label.size.x = target_width-24.0
            if label.position.y == 253.0:
                label.add_theme_font_size_override("font_size",21)

func _open_disciple_quick_assignment(disciple_id: StringName, preserve_summary_origin: bool = false, feedback_message: String = "") -> void:
    super._open_disciple_quick_assignment(disciple_id,preserve_summary_origin,feedback_message)
    if popup_layer == null:
        return
    var panel := popup_layer.get_node_or_null("DiscipleQuickAssignment") as Control
    if panel != null:
        _art05_skin_quick_assignment(panel as Panel)
        if _alchemy_review_direction() == "neo":
            _neo_fit_quick_assignment(panel)
        _art05_reveal_popup(panel)

# Reflow the actual rows after ART05 adds portrait icons. No hidden commands.
func _neo_fit_quick_assignment(panel: Control) -> void:
    var scroll := panel.get_node_or_null("DiscipleQuickAssignmentScroll") as ScrollContainer
    if scroll == null:
        return
    var rows := scroll.get_node_or_null("DiscipleQuickAssignmentRows") as VBoxContainer
    if rows == null:
        return
    # Preserve the header and any withdrawal warning at the original width.
    # Only the list/height changes; long content remains scrollable.
    rows.custom_minimum_size.x = 588.0
    rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var total := 0.0
    for node in rows.get_children():
        if not node is Control:
            continue
        var row := node as Control
        if row is HBoxContainer:
            for child in row.get_children():
                if child is Label:
                    var info := child as Label
                    info.custom_minimum_size.x = 0.0
                    info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            row.custom_minimum_size.x = 0.0
        total += row.get_combined_minimum_size().y
    total += maxf(0.0,float(rows.get_child_count()-1))*float(rows.get_theme_constant("separation"))
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    panel.size.y = clampf(scroll.position.y+total+24.0,220.0,546.0)
    scroll.size.y = panel.size.y-scroll.position.y-18.0
    panel.position.y = (720.0-panel.size.y)*0.5
    # Container layout settles next frame; remeasure without creating a second window.
    _neo_refit_assignment_height.call_deferred(panel,scroll,rows)

func _neo_refit_assignment_height(panel: Control, scroll: ScrollContainer, rows: VBoxContainer) -> void:
    if not is_instance_valid(panel) or not is_instance_valid(scroll) or not is_instance_valid(rows) or panel.is_queued_for_deletion():
        return
    if _cj01_active():
        var profile := _review_art_profile()
        var policy: Dictionary = profile.section("layout").get("assignment",{})
        var extent: Vector2 = CJ02_LIVING.window_size(profile,"assignment")
        # Existing assignment is content-fit, never forcibly expand to a preset.
        var maximum: float = minf(float(policy.get("max_height",546)),maxf(extent.y,float(policy.get("min_height",220))))
        panel.size.y = clampf(scroll.position.y+rows.get_combined_minimum_size().y+float(policy.get("bottom_padding",24)),float(policy.get("min_height",220)),maximum)
        scroll.size.y = panel.size.y-scroll.position.y-float(policy.get("scroll_bottom",18))
        panel.position.y = (float(policy.get("viewport_height",720))-panel.size.y)*0.5
    else:
        panel.size.y = clampf(scroll.position.y+rows.get_combined_minimum_size().y+24.0,220.0,546.0)
        scroll.size.y = panel.size.y-scroll.position.y-18.0
        panel.position.y = (720.0-panel.size.y)*0.5
    panel.pivot_offset = panel.size*0.5

# FG01: non-production presentation. Keep existing production palette and commands.
const FG_DEEP := Color("0d2829")
const FG_JADE := Color("1e403a")
const FG_GOLD := Color("e2c686")
const FG_WHITE := Color("f2ecda")
const FG_MUTE := Color("acc4b8")

func _fg_facility_enabled() -> bool:
    return selected_building in [SectMapPresentation.DEST_WAREHOUSE,SectMapPresentation.DEST_CULTIVATION,SectMapPresentation.DEST_BODY_TRAINING,SectMapPresentation.DEST_MEDICINE,SectMapPresentation.DEST_GATE]

func _fg_facility_metrics() -> bool:
    if state == null or not _fg_facility_enabled() or selected_building == SectMapPresentation.DEST_WAREHOUSE:
        return false
    var rows: Array = []
    match selected_building:
        SectMapPresentation.DEST_CULTIVATION:
            rows = [
                ["ĐANG TU LUYỆN",str(_count_action(&"CULTIVATE")),"worker"],
                ["ĐANG PHÁ CẢNH",str(_count_action(&"BREAKTHROUGH")),"upgrade"],
                ["ĐANG RÈN THÂN",str(_count_action(&"TRAIN_BODY")),"worker"],
                ["TỔNG ĐỆ TỬ",str(state.disciples.size()),"worker"]
            ]
        SectMapPresentation.DEST_BODY_TRAINING:
            var buildings := BuildingSystem.new()
            var hall := buildings.primary_building(state,BuildingSystem.TYPE_BODY_TRAINING)
            if hall != null:
                var holders := buildings.active_worker_ids(state,hall)
                var running := 0
                for holder in holders:
                    var disciple: DiscipleState = state.disciples.get(holder)
                    if disciple != null and disciple.current_action == &"TRAIN_BODY":
                        running += 1
                rows = [
                    ["CẤP RÈN THÂN","Lv%d" % hall.level,"upgrade"],
                    ["VỊ TRÍ / CHỖ","%d / %d" % [holders.size(),buildings.worker_slots(hall)],"worker"],
                    ["ĐANG RÈN THÂN",str(running),"worker"],
                    ["PHÚT ĐÃ THANH TOÁN",str(hall.production_state.get("paid_training_minutes",0)),"resource"]
                ]
            else:
                rows = [["RÈN THÂN ĐƯỜNG","Chưa mở","upgrade"],["TỔNG ĐỆ TỬ",str(state.disciples.size()),"worker"]]
        SectMapPresentation.DEST_MEDICINE:
            var low_hp := 0
            for raw in state.disciples.values():
                var disciple := raw as DiscipleState
                if disciple != null and disciple.hp/maxf(disciple.max_hp,1.0) < 0.72:
                    low_hp += 1
            rows = [
                ["THUỐC", "%d / %d" % [state.sect.medicine_stock,NeedsSystem.MEDICINE_CAP],"resource"],
                ["VẬT TƯ", "%d / %d" % [state.sect.supply_stock,NeedsSystem.SUPPLY_CAP],"resource"],
                ["ĐANG CHỮA TRỊ",str(_count_action(&"HEAL")),"worker"],
                ["HP DƯỚI 72%",str(low_hp),"worker"]
            ]
        SectMapPresentation.DEST_GATE:
            rows = [
                ["NGOÀI TÔNG MÔN",str(_count_outside()),"worker"],
                ["ĐANG HOẠT ĐỘNG",str(_count_actions([&"HUNT",&"TRAVEL",&"COMBAT",&"LOOT",&"RETURN_SECT"])),"worker"],
                ["ĐANG TRỞ VỀ",str(_count_action(&"RETURN_SECT")),"worker"],
                ["VẬT TƯ",str(state.sect.supply_stock),"resource"]
            ]
    if rows.is_empty():
        return false
    for child in building_operation_metrics.get_children():
        building_operation_metrics.remove_child(child)
        child.queue_free()
    for row in rows:
        var card := SECT_UI_THEME.metric_card(str(row[0]),str(row[1]),str(row[2]),FG_GOLD)
        card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        card.custom_minimum_size = Vector2(0,66)
        card.tooltip_text = "%s: %s" % [row[0],row[1]]
        building_operation_metrics.add_child(card)
    return true

func _fg_facility_layout() -> void:
    var full_inventory := selected_building == SectMapPresentation.DEST_WAREHOUSE and _facility_tab_index == 2
    if not full_inventory:
        _fg_restore_artwork()
    var reading := building_operation_panel.get_node_or_null("FacilityReadingSurface") as Panel
    if reading != null:
        reading.position = Vector2(24 if full_inventory else 508,234)
        reading.size = Vector2(1224 if full_inventory else 740,462)
    var art := building_operation_panel.get_node_or_null("BuildingOperationArtFrame") as Panel
    if art != null:
        art.size = Vector2(470,322)
    var caption := building_operation_panel.get_node_or_null("FacilityArtworkCaption") as Label
    if caption != null:
        caption.position = Vector2(24,568)
        caption.size = Vector2(470,42)
    if full_inventory:
        for target in [art,caption]:
            if target != null and target.visible:
                target.set_meta("fg_inventory_hidden",true)
                target.hide()
    var section := building_operation_panel.get_node_or_null("FacilitySectionTitle") as Label
    if section != null:
        section.position = Vector2(42 if full_inventory else 525,244)
        section.size = Vector2(1150 if full_inventory else 462,35)
        section.add_theme_color_override("font_color",FG_JADE)
    var action := building_operation_panel.get_node_or_null("FacilityOverviewAction") as Button
    if action != null:
        action.position = Vector2(1004,243)
        action.size = Vector2(224,36)
    building_operation_body.position = Vector2(525,288)
    building_operation_body.size = Vector2(702,391)
    if building_operation_scroll != null:
        building_operation_scroll.position = Vector2(524,288)
        building_operation_scroll.size = Vector2(704,394)
    if building_operation_content != null:
        building_operation_content.custom_minimum_size.x = 674
    if building_management_container != null:
        building_management_container.custom_minimum_size.x = 674
    if building_operation_live_panel != null:
        building_operation_live_panel.position = Vector2(39 if full_inventory else 522,286)
        building_operation_live_panel.size = Vector2(1193 if full_inventory else 710,400)
        building_operation_live_panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
    if building_operation_live_scroll != null:
        building_operation_live_scroll.position = Vector2(2,2)
        building_operation_live_scroll.size = Vector2(1187 if full_inventory else 704,394)
    if building_operation_live_content != null:
        building_operation_live_content.custom_minimum_size.x = 1156 if full_inventory else 674

# FG06: render the canonical utility overview as structured read-only rows.
# No invented counts, no new simulation consumer and no change to commands.
func _fg06_utility_summary(overview: bool) -> void:
    if building_operation_panel == null:
        return
    var summary := building_operation_panel.get_node_or_null("FG06UtilitySummary") as ScrollContainer
    var enabled: bool = overview and selected_building in [
        SectMapPresentation.DEST_CULTIVATION,SectMapPresentation.DEST_BODY_TRAINING,
        SectMapPresentation.DEST_MEDICINE,SectMapPresentation.DEST_GATE]
    if not enabled:
        if summary != null:
            summary.hide()
        return
    if summary == null:
        summary = ScrollContainer.new()
        summary.name = "FG06UtilitySummary"
        summary.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
        building_operation_panel.add_child(summary)
    summary.position = building_operation_body.position
    summary.size = building_operation_body.size
    summary.show()
    building_operation_body.hide()
    var signature: String = str(selected_building)+"|"+building_operation_body.text
    if str(summary.get_meta("fg06_signature","")) == signature:
        return
    summary.set_meta("fg06_signature",signature)
    for child in summary.get_children():
        summary.remove_child(child)
        child.queue_free()
    var rows := VBoxContainer.new()
    rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    rows.add_theme_constant_override("separation",6)
    summary.add_child(rows)
    for raw_line in building_operation_body.text.split("\n",false):
        var line: String = str(raw_line).strip_edges()
        if line.is_empty():
            continue
        var row := SECT_UI_THEME.panel("FG06UtilityRow",Color("c8c0ac"),Color("f6f0e2"))
        row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.tooltip_text = line
        rows.add_child(row)
        var delimiter: int = line.find(":")
        if delimiter > 0 and delimiter < 40 and delimiter < line.length()-1:
            var pair := HBoxContainer.new()
            pair.add_theme_constant_override("separation",12)
            row.add_child(pair)
            var key := SECT_UI_THEME.label(line.substr(0,delimiter),13,Color("506759"),true)
            key.custom_minimum_size.x = 210
            pair.add_child(key)
            var value := SECT_UI_THEME.label(line.substr(delimiter+1).strip_edges(),16,Color("24443a"),true)
            value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            value.tooltip_text = line
            value.mouse_filter = Control.MOUSE_FILTER_PASS
            pair.add_child(value)
        else:
            var note := SECT_UI_THEME.label(line,14,Color("24443a"),false)
            note.tooltip_text = line
            note.mouse_filter = Control.MOUSE_FILTER_PASS
            row.add_child(note)

# FG02: scope the artwork toggle to the warehouse inventory view.
func _fg_restore_artwork() -> void:
    for path in ["BuildingOperationArtFrame","FacilityArtworkCaption"]:
        var target := building_operation_panel.get_node_or_null(path) as Control
        if target != null and target.has_meta("fg_inventory_hidden"):
            target.show()
            target.remove_meta("fg_inventory_hidden")

func _fg_polish_metrics() -> void:
    if building_operation_metrics == null:
        return
    var icon_keys: Array = []
    match selected_building:
        SectMapPresentation.DEST_WAREHOUSE:
            icon_keys = ["resources/cargo","facilities/warehouse","resources/gold_orb","resources/ling_stone"]
        SectMapPresentation.DEST_CULTIVATION:
            icon_keys = ["facilities/cultivation_altar","resources/blue_orb","facilities/body_training","facilities/disciple"]
        SectMapPresentation.DEST_BODY_TRAINING:
            icon_keys = ["facilities/body_training","facilities/disciple","resources/body_orb","resources/ling_stone"]
        SectMapPresentation.DEST_MEDICINE:
            icon_keys = ["resources/jade_pills","resources/cargo","facilities/medicine_hall","facilities/disciple"]
        SectMapPresentation.DEST_GATE:
            icon_keys = ["facilities/sect_gate","facilities/pve","facilities/world_map","resources/cargo"]
    for index in range(building_operation_metrics.get_child_count()):
        var card := building_operation_metrics.get_child(index) as PanelContainer
        if card == null:
            continue
        var style := _art05_style(Color("183d36"),Color("72917c"),1,9)
        style.shadow_size = 0
        style.content_margin_left = 12
        style.content_margin_right = 10
        style.content_margin_top = 7
        style.content_margin_bottom = 7
        card.add_theme_stylebox_override("panel",style)
        for node in card.find_children("*","Label",true,false):
            var label := node as Label
            var is_value := label.name == "MetricValue"
            label.add_theme_color_override("font_color",FG_GOLD if is_value else FG_WHITE)
            label.add_theme_font_override("font",SECT_UI_THEME.font_face("strong" if is_value else "body"))
            label.add_theme_font_size_override("font_size",24 if is_value else 13)
            label.autowrap_mode = TextServer.AUTOWRAP_OFF
            label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
            label.tooltip_text = label.text
        if index >= icon_keys.size() or card.get_child_count() == 0:
            continue
        var row := card.get_child(0) as HBoxContainer
        if row == null or row.get_child_count() == 0:
            continue
        var texture := IMPERIAL_UI02.texture(str(icon_keys[index]))
        if texture == null:
            continue
        var picture := row.get_node_or_null("FGMetricGlyph") as TextureRect
        if picture == null:
            var previous := row.get_child(0) as Control
            if previous != null:
                previous.hide()
            picture = TextureRect.new()
            picture.name = "FGMetricGlyph"
            picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
            picture.custom_minimum_size = Vector2(42,42)
            picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
            row.add_child(picture)
            row.move_child(picture,0)
        picture.texture = texture

func _fg_profile_action_row(details: Panel) -> void:
    # Existing command signals and eligibility remain unchanged.
    var actions: Array[Button] = []
    for child in details.get_children():
        if child is Button and child.position.y >= 340.0 and child.position.y < 390.0:
            actions.append(child as Button)
    if actions.is_empty():
        return
    actions.sort_custom(func(a: Button,b: Button) -> bool: return a.position.x < b.position.x)
    var width := floorf((details.size.x-36.0-8.0*float(actions.size()-1))/float(actions.size()))
    for index in range(actions.size()):
        var button := actions[index]
        if button.tooltip_text.is_empty():
            button.tooltip_text = button.text
        if button.name == "LocateDiscipleOnMap":
            button.text = "Định vị"
        elif button.name == "V57TuViGateAction":
            button.text = "Phá cảnh Tu Vi"
        elif button.name == "BodyGateRealCommit" and button.text == "Đột phá Luyện Thể":
            button.text = "Phá cảnh Thể"
        button.position = Vector2(18.0+float(index)*(width+8.0),344.0)
        button.custom_minimum_size = Vector2.ZERO
        button.clip_text = true
        button.add_theme_font_size_override("font_size",12)
        button.size = Vector2(width,40)
        if button.name == "LocateDiscipleOnMap":
            _fg05_raster_button(button,"facilities/world_map",20)
        elif button.text == "Chuyên tu" or button.name == "V57TuViGateAction":
            _fg05_raster_button(button,"facilities/cultivation_altar",20)
        elif button.text == "Rèn thân" or button.name == "BodyGateRealCommit":
            _fg05_raster_button(button,"facilities/body_training",20)
        var primary := str(button.name) in ["V57TuViGateAction","BodyGateRealCommit","SectInjuryTreatmentAction"]
        button.add_theme_stylebox_override("normal",_art05_style(FG_GOLD if primary else FG_JADE,FG_GOLD,1,8))
        button.add_theme_stylebox_override("hover",_art05_style(Color("416757"),FG_GOLD,1,8))
        button.add_theme_stylebox_override("pressed",_art05_style(Color("294a3d"),FG_GOLD,1,8))
        button.add_theme_stylebox_override("disabled",_art05_style(Color("d7d3c0"),Color("a59c82"),1,8))
        button.add_theme_color_override("font_color",FG_DEEP if primary else FG_WHITE)
        button.add_theme_color_override("font_hover_color",FG_WHITE)
        button.add_theme_color_override("font_pressed_color",FG_WHITE)
        button.add_theme_color_override("font_disabled_color",Color("505448"))

# FG05: existing painted raster vocabulary and actual controls only.
func _fg05_raster_button(button: Button,key: String,extent: int = 22) -> void:
    var texture: Texture2D = IMPERIAL_UI02.texture(key)
    if texture == null:
        return
    button.icon = texture
    button.expand_icon = true
    button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
    button.add_theme_constant_override("icon_max_width",extent)
    button.add_theme_constant_override("h_separation",5)
    if button.tooltip_text.is_empty():
        button.tooltip_text = button.text

func _update_disciple_equipment_preview(index: int,picker: OptionButton,comparison: Label,disciple: DiscipleState,currently_equipped: Dictionary) -> void:
    # Compute with the canonical comparison. Keep every original stat in
    # the tooltip; the visible row contains the actual combat contribution.
    super._update_disciple_equipment_preview(index,picker,comparison,disciple,currently_equipped)
    var full_text: String = comparison.text
    var lines: PackedStringArray = full_text.split("\n")
    if lines.size() >= 2:
        var before := str(lines[0]).trim_prefix("Đang mặc: ").split(" · ",false,1)[0]
        var after := str(lines[1]).trim_prefix("Sẽ mặc: ").split(" · ",false,1)[0]
        comparison.text = "So sánh  %s → %s" % [_fg10_compact_line(before),_fg10_compact_line(after)]
    comparison.tooltip_text = full_text
    comparison.mouse_filter = Control.MOUSE_FILTER_PASS
    comparison.custom_minimum_size = Vector2(0,20)
    comparison.add_theme_font_size_override("font_size",12)
    comparison.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _r2_profile_skin(panel: Panel,tab_name: String) -> void:
    # Actual 1280x720 profile capture showed the old parchment shell breaking
    # the common jade/gold UI. Preserve specialized radar/equipment surfaces.
    panel.add_theme_stylebox_override("panel",_art05_style(FG_DEEP,FG_GOLD,2,16))
    for child in panel.get_children():
        if child is Label:
            child.add_theme_color_override("font_color",FG_GOLD)
        elif child is Button:
            var button := child as Button
            var node_name := str(button.name)
            if node_name.begins_with("DeepDiscipleTab_"):
                var active := button.text == _disciple_profile_tab_label(tab_name)
                var tab_key: String = str({
                    "Tổng Quan":"facilities/disciple","Thuộc Tính":"resources/gold_orb",
                    "Công Pháp":"resources/manual","Trang Bị":"resources/sword",
                    "Hành Trang":"resources/cargo","Huyết Mạch":"resources/spirit_flask",
                    "Thể Chất":"resources/body_orb","Quan Hệ":"resources/disciple_token"
                }.get(button.text,"facilities/disciple"))
                _fg05_raster_button(button,tab_key,18)
                button.add_theme_font_size_override("font_size",13)
                button.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
                var tab_skin := _art05_style(FG_GOLD if active else Color("173733"),FG_GOLD if active else Color("425f54"),1,6)
                tab_skin.content_margin_left = 6.0
                tab_skin.content_margin_right = 6.0
                tab_skin.shadow_size = 0
                button.add_theme_stylebox_override("normal",tab_skin)
                button.add_theme_color_override("font_color",FG_DEEP if active else FG_WHITE)
                button.add_theme_color_override("font_hover_color",FG_WHITE)
                button.add_theme_stylebox_override("hover",_art05_style(Color(0.16,0.31,0.29),FG_GOLD,1,8))
            elif node_name in ["BackToMapContext","DeepQuickAssignment"] or button.text == "×":
                if node_name == "BackToMapContext":
                    button.size.x = 176.0
                button.add_theme_stylebox_override("normal",_art05_style(FG_JADE,FG_MUTE,1,8))
                button.add_theme_color_override("font_color",FG_WHITE)
    var scroll := panel.find_child("DiscipleTabContentScroll",true,false) as ScrollContainer
    if scroll == null:
        return
    var details := scroll.get_parent() as Panel
    if details == null:
        return
    _fg_profile_action_row(details)
    # FG04: actual CI525 profile shows clipped identity/equipment and
    # wasted space. Keep all canonical controls and the existing radar.
    details.add_theme_stylebox_override("panel",_art05_style(Color("102c2b"),Color("627e6b"),1,10))
    details.clip_contents = true
    # Separate painted material plane, cropped from the approved jade panel.
    # Low contrast keeps the live report readable; no baked values.
    _fg10_painted_layer(details,"FG10PaintedContentMaterial","ui/jade_panel",Rect2(0.20,0.31,0.60,0.52),Rect2(3,3,details.size.x-6.0,details.size.y-6.0),Color(0.67,0.75,0.71,0.33),true)
    _fg10_painted_layer(details,"FG10HeadingLotus","ui/lotus_divider",Rect2(0,0,1,1),Rect2(details.size.x-154.0,10,136,28),Color(1,1,1,0.85),false)
    for child in details.get_children():
        if child is Label and (child as Label).text == _disciple_profile_tab_label(tab_name):
            var heading := child as Label
            heading.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
            heading.add_theme_font_size_override("font_size",22)
    var text_x: float = 18.0
    for radar_name in ["HS09OverviewRadar","HS09AttributeRadar","DiscipleFoundationRadar","LegacyFoundationRadarFallback"]:
        var radar := details.get_node_or_null(radar_name) as Control
        if radar == null or not radar.is_visible_in_tree():
            continue
        var inset := Panel.new()
        inset.name = "FG04RadarInset"
        inset.position = radar.position-Vector2(4,4)
        inset.size = radar.size+Vector2(8,8)
        inset.mouse_filter = Control.MOUSE_FILTER_IGNORE
        inset.add_theme_stylebox_override("panel",_art05_style(Color("d6c9a6"),Color("a28a5b"),1,8))
        details.add_child(inset)
        details.move_child(inset,radar.get_index())
        # Ink on paper rather than a plain pale-green dashboard rectangle.
        _fg10_painted_layer(inset,"FG10RadarPaper","ui/parchment_panel",Rect2(0.23,0.26,0.54,0.51),Rect2(3,3,inset.size.x-6.0,inset.size.y-6.0),Color(0.88,0.91,0.81,0.88),true)
        text_x = radar.position.x+radar.size.x+16.0
        break
    var text_width := maxf(100.0,details.size.x-text_x-18.0)
    var show_progress: bool = tab_name in ["Tổng Quan","Thuộc tính","Công pháp"]
    var content_top: float = 110.0 if show_progress else 48.0
    scroll.position = Vector2(text_x,content_top)
    scroll.size = Vector2(text_width,338.0-content_top)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    var manager := scroll.get_node_or_null("DiscipleEquipmentManager") as VBoxContainer
    if manager != null:
        manager.custom_minimum_size.x = 0
        manager.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        manager.add_theme_constant_override("separation",4)
        for child in manager.get_children():
            if child is Label:
                var gear_label := child as Label
                gear_label.custom_minimum_size.x = 0
                gear_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
                gear_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
                if gear_label.name == "EquipmentCombatV2Note":
                    gear_label.tooltip_text = gear_label.text
                    gear_label.text = "Kho miễn phí · Phường Thị dùng ví"
                    gear_label.custom_minimum_size.y = 18.0
                    gear_label.mouse_filter = Control.MOUSE_FILTER_PASS
                elif str(gear_label.name).begins_with("EquipmentCurrent_"):
                    gear_label.tooltip_text = gear_label.text
                    gear_label.add_theme_font_size_override("font_size",14)
                    gear_label.custom_minimum_size.y = 22.0
                elif str(gear_label.name).begins_with("EquipmentPreview_"):
                    gear_label.custom_minimum_size.y = 20.0
                    gear_label.mouse_filter = Control.MOUSE_FILTER_PASS
            elif child is HBoxContainer:
                var controls := child as HBoxContainer
                controls.custom_minimum_size.x = 0
                controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
                for raw_button in controls.get_children():
                    if raw_button is OptionButton:
                        var picker := raw_button as OptionButton
                        picker.fit_to_longest_item = false
                        picker.clip_text = true
                        picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
                        picker.custom_minimum_size.x = 160
                        if picker.selected >= 0:
                            picker.tooltip_text = picker.get_item_text(picker.selected)
                        picker.item_selected.connect(func(index: int) -> void: picker.tooltip_text = picker.get_item_text(index))
                    elif raw_button is Button:
                        var command := raw_button as Button
                        if command.tooltip_text.is_empty():
                            command.tooltip_text = command.text
                        command.clip_text = true
                        command.add_theme_font_size_override("font_size",11)
                        command.custom_minimum_size.x = 72.0 if not str(command.name).begins_with("EquipmentUnequip_") else 54.0
                        var equip: bool = str(command.name).begins_with("EquipmentEquip_")
                        command.add_theme_stylebox_override("normal",_art05_style(FG_GOLD if equip else FG_JADE,Color("7d927b"),1,6))
                        command.add_theme_color_override("font_color",FG_DEEP if equip else FG_WHITE)
                        if equip:
                            _fg05_raster_button(command,"resources/sword",15)
    var content_text := scroll.get_node_or_null("DiscipleTabContentText") as Label
    if content_text != null:
        content_text.custom_minimum_size.x = 0
        content_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        content_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        content_text.tooltip_text = content_text.text
        content_text.mouse_filter = Control.MOUSE_FILTER_PASS
        # FG09 retains the complete canonical report; its compact projection
        # avoids duplicate realm headings without discarding history/metrics.
    var profession := scroll.get_node_or_null("IR01ProfessionProfile") as Control
    if profession != null:
        # Keep the reference-state colors authored by the IR01 renderer.
        # A compact map action leaves room for a persistent status key.
        var locate := details.get_node_or_null("LocateDiscipleOnMap") as Button
        if locate != null:
            locate.position = Vector2(details.size.x-146,344)
            locate.size = Vector2(128,40)
        var legend := Label.new()
        legend.name = "IR01ReferenceLegend"
        legend.position = Vector2(18,344)
        legend.size = Vector2(details.size.x-176,40)
        legend.text = "Có: tuyến hiện hữu  ·  Xem: tham chiếu\nChờ: chưa mở  ·  Hạn: giới hạn  |  Chưa xác minh cá nhân"
        legend.add_theme_font_size_override("font_size",11)
        legend.add_theme_color_override("font_color",FG_MUTE)
        legend.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
        details.add_child(legend)
    for node in details.find_children("*","Label",true,false):
        var label := node as Label
        if profession != null and (profession.is_ancestor_of(label) or label.name == &"IR01ReferenceLegend"):
            continue
        label.add_theme_color_override("font_color",FG_GOLD if label.get_parent() == details or str(label.name).begins_with("EquipmentCurrent_") else FG_WHITE)
        if label.text.begins_with("TU VI  ") or label.text.begins_with("LUYỆN THỂ  "):
            label.tooltip_text = label.text
            label.visible = show_progress
            label.clip_text = true
            label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
            label.position.x = text_x
            label.size.x = text_width
            label.add_theme_font_size_override("font_size",13)
    for node in details.find_children("*","ProgressBar",true,false):
        var bar := node as ProgressBar
        if not str(bar.name).begins_with("DiscipleProgress_"):
            continue
        bar.visible = show_progress
        bar.position.x = text_x
        bar.size.x = text_width
        var bg := _art05_style(Color(0.12,0.20,0.20),FG_MUTE,1,4)
        var fill := _art05_style(FG_GOLD if str(bar.name).contains("TU_VI") else Color(0.30,0.73,0.61),Color.TRANSPARENT,0,4)
        for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
            bg.set_content_margin(side,0)
            fill.set_content_margin(side,0)
        bg.shadow_size = 0
        fill.shadow_size = 0
        bar.add_theme_stylebox_override("background",bg)
        bar.add_theme_stylebox_override("fill",fill)
        bar.show_percentage = false
        bar.size.y = 9
        bar.set_deferred("size",Vector2(bar.size.x,9))

# FG10 authored-material composition. Read only approved source art.
# Layer placement is deterministic and never consumes pointer input.
func _fg10_painted_layer(host: Control,node_name: String,key: String,uv: Rect2,bounds: Rect2,tint: Color,stretch: bool) -> TextureRect:
    var tex: Texture2D = IMPERIAL_UI02.texture(key)
    if tex == null:
        return null
    var layer := TextureRect.new()
    layer.name = node_name
    if uv == Rect2(0,0,1,1):
        layer.texture = tex
    else:
        var atlas := AtlasTexture.new()
        atlas.atlas = tex
        var extent := Vector2(tex.get_width(),tex.get_height())
        atlas.region = Rect2(uv.position*extent,uv.size*extent)
        atlas.filter_clip = true
        layer.texture = atlas
    layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    layer.stretch_mode = TextureRect.STRETCH_SCALE if stretch else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    layer.position = bounds.position
    layer.size = bounds.size
    layer.self_modulate = tint
    host.add_child(layer)
    host.move_child(layer,0)
    return layer

func _fg10_selected_slot_art() -> StyleBoxTexture:
    var tex: Texture2D = IMPERIAL_UI02.texture("ui/square_slot")
    if tex == null:
        return null
    var style := StyleBoxTexture.new()
    style.texture = tex
    # Original square-slot source, not a horizontal stretch of button art.
    # Nine-slice keeps the corner motif; only selected slot uses this trim.
    style.region_rect = Rect2(Vector2(tex.get_width(),tex.get_height())*Vector2(0.04,0.08),Vector2(tex.get_width(),tex.get_height())*Vector2(0.92,0.88))
    for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
        style.set_texture_margin(side,23.0)
        style.set_content_margin(side,3.0)
    return style

# FG09: projection only. Do not introduce a second equipment authority,
# save fields, grants, fabricated portraits, or new combat statistics.
var _fg09_equipment_slot: String = "weapon"

func _fg09_number(value: float) -> String:
    var magnitude := absf(value)
    if magnitude >= 1000000000000.0:
        return "%.1fT" % (value/1000000000000.0)
    if magnitude >= 1000000000.0:
        return "%.1fB" % (value/1000000000.0)
    if magnitude >= 1000000.0:
        return "%.1fM" % (value/1000000.0)
    if magnitude >= 10000.0:
        return "%.1fK" % (value/1000.0)
    return "%.0f" % value

func _fg09_surface(bg: Color,edge: Color) -> StyleBoxFlat:
    var style := _art05_style(bg,edge,1,6)
    style.shadow_size = 0
    style.content_margin_left = 8
    style.content_margin_right = 8
    style.content_margin_top = 5
    style.content_margin_bottom = 5
    return style

func _fg09_label(value: String,extent: int,ink: Color,strong: bool = false) -> Label:
    var label := Label.new()
    label.text = value
    label.tooltip_text = value
    label.mouse_filter = Control.MOUSE_FILTER_PASS
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    label.add_theme_font_size_override("font_size",extent)
    label.add_theme_font_override("font",SECT_UI_THEME.font_face("strong" if strong else "body"))
    label.add_theme_color_override("font_color",ink)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return label

func _fg09_profile_finish(panel: Panel,tab_name: String,actor: DiscipleState) -> void:
    var roster_toggle := panel.find_child("DeepRosterToggle",true,false) as Button
    if roster_toggle != null:
        IMPERIAL_UI02.skin_navigation(roster_toggle,false)
    for name in ["DeepQuickAssignment","BackToMapContext"]:
        var action := panel.get_node_or_null(name) as Button
        if action != null:
            _fg05_raster_button(action,"facilities/disciple" if name == "DeepQuickAssignment" else "facilities/world_map",20)
            action.clip_text = true
    var scroll := panel.find_child("DiscipleTabContentScroll",true,false) as ScrollContainer
    if scroll == null:
        return
    var details := scroll.get_parent() as Panel
    if details == null:
        return
    # Keep canonical exact XP in tooltips. Only shorten the numeric display.
    for child in details.get_children():
        if not child is Label:
            continue
        var label := child as Label
        if not (label.text.begins_with("TU VI  ") or label.text.begins_with("LUYỆN THỂ  ")):
            continue
        var exact := label.text
        var parts := exact.split("  ",false,1)
        if parts.size() != 2:
            continue
        var amounts := parts[1].split(" / ",false,1)
        if amounts.size() == 2 and amounts[0].is_valid_float() and amounts[1].is_valid_float():
            label.text = "%s  %s / %s" % [parts[0],_fg09_number(float(amounts[0])),_fg09_number(float(amounts[1]))]
        label.tooltip_text = exact
        label.mouse_filter = Control.MOUSE_FILTER_PASS
    var manager := scroll.get_node_or_null("DiscipleEquipmentManager") as VBoxContainer
    if manager != null:
        _fg09_equipment_grid(manager,scroll,actor)
        return
    var original := scroll.get_node_or_null("DiscipleTabContentText") as Label
    if original != null:
        _fg09_profile_cards(scroll,original,tab_name,actor)

# FG10: each tab has its own reading hierarchy. All values are projections
# of the existing snapshot/report; the original exact report remains accessible.
func _fg10_compact_line(raw: String) -> String:
    var pattern := RegEx.new()
    pattern.compile("[0-9]{5,}(?:[.][0-9]+)?")
    var result := raw
    var matches := pattern.search_all(raw)
    for i in range(matches.size()-1,-1,-1):
        var match_row: RegExMatch = matches[i]
        result = result.substr(0,match_row.get_start())+_fg09_number(match_row.get_string().to_float())+result.substr(match_row.get_end())
    return result

func _fg10_card(host: Control,key: String,value: String,glyph: String,exact: String,hero: bool = false) -> PanelContainer:
    var tile := PanelContainer.new()
    tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    tile.tooltip_text = exact
    tile.mouse_filter = Control.MOUSE_FILTER_PASS
    tile.add_theme_stylebox_override("panel",_fg09_surface(Color("24453b") if hero else Color("193a34"),Color("998354") if hero else Color("385a4d")))
    host.add_child(tile)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",8)
    tile.add_child(row)
    var tex: Texture2D = IMPERIAL_UI02.texture(glyph)
    if tex != null:
        _facility04_picture(row,tex,Vector2(40,40) if hero else Vector2(26,26))
    var words := VBoxContainer.new()
    words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    words.add_theme_constant_override("separation",1)
    row.add_child(words)
    if not key.is_empty():
        var title := _fg09_label(key,12,FG_MUTE,false)
        title.tooltip_text = exact
        words.add_child(title)
    var main := _fg09_label(_fg10_compact_line(value),19 if hero else 15,FG_GOLD if hero else FG_WHITE,true)
    main.tooltip_text = exact
    main.max_lines_visible = 3
    words.add_child(main)
    return tile

func _fg10_row(host: Control) -> HBoxContainer:
    var row := HBoxContainer.new()
    row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_theme_constant_override("separation",6)
    host.add_child(row)
    return row

func _fg10_line_tile(host: Control,line: String,glyph: String = "",hero: bool = false) -> void:
    var clean := line.trim_prefix("• ").strip_edges()
    var colon := clean.find(":")
    if colon > 0 and colon < 38 and colon < clean.length()-1:
        _fg10_card(host,clean.substr(0,colon),clean.substr(colon+1).strip_edges(),glyph,line,hero)
    else:
        _fg10_card(host,"",clean,glyph,line,hero)

func _fg09_profile_cards(scroll: ScrollContainer,original: Label,tab_name: String,actor: DiscipleState) -> void:
    var exact := original.text
    scroll.remove_child(original)
    var stack := VBoxContainer.new()
    stack.name = "FG09ProfileReading"
    stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    stack.add_theme_constant_override("separation",6)
    scroll.add_child(stack)
    var toggle := Button.new()
    toggle.name = "FG09ProfileDetailToggle"
    toggle.text = "Chi tiết"
    toggle.tooltip_text = "Mở toàn bộ nội dung hồ sơ gốc và chỉ số chính xác."
    toggle.toggle_mode = true
    toggle.custom_minimum_size = Vector2(104,27)
    toggle.size_flags_horizontal = Control.SIZE_SHRINK_END
    IMPERIAL_UI02.skin_navigation(toggle,false)
    _fg05_raster_button(toggle,"resources/manual",17)
    toggle.add_theme_font_size_override("font_size",12)
    stack.add_child(toggle)
    var cards := VBoxContainer.new()
    cards.name = "FG09ProfileSummary"
    cards.set_meta("fg10_tab",tab_name)
    cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    cards.add_theme_constant_override("separation",6)
    stack.add_child(cards)
    var snapshot: Dictionary = _disciple_snapshot(actor)
    var life: Dictionary = snapshot.get("life",{})
    var progress: Dictionary = snapshot.get("progression",{})
    var combat: Dictionary = snapshot.get("combat",{})
    var stats: Dictionary = combat.get("stats",{})
    var lines: Array[String] = []
    for raw in exact.split("\n",false):
        var line := str(raw).strip_edges()
        if not line.is_empty():
            lines.append(line)
    var handled: Array[String] = []
    match tab_name:
        "Tổng Quan", "Thuộc tính":
            for line in lines:
                if line.begins_with("Trọng thương:") or line.begins_with("Đang điều trị trọng thương"):
                    var warning := _fg10_card(cards,"Trọng thương",line,"resources/jade_pills",line)
                    warning.add_theme_stylebox_override("panel",_fg09_surface(Color("492e25"),Color("c39166")))
            if bool(snapshot.get("authentic_v2",false)) and bool(progress.get("ready",false)):
                var hp := float(life.get("hp",actor.hp))
                var max_hp := float(life.get("max_hp",actor.max_hp))
                var stamina := float(life.get("expedition_stamina",actor.stamina))
                var vitals := _fg10_row(cards)
                _fg10_card(vitals,"HP","%s/%s"%[_fg09_number(hp),_fg09_number(max_hp)],"resources/jade_pills","HP %.0f/%.0f"%[hp,max_hp])
                _fg10_card(vitals,"Thể lực","%s/100"%_fg09_number(stamina),"resources/body_orb","Thể lực %.0f/100"%stamina)
                var power := _fg10_row(cards)
                var attack := float(stats.get("attack",0.0))
                var defense := float(stats.get("defense",0.0))
                _fg10_card(power,"Công",_fg09_number(attack),"resources/sword","Công %.1f"%attack)
                _fg10_card(power,"Thủ",_fg09_number(defense),"resources/gold_orb","Thủ %.1f"%defense)
                handled.assign(["HP ","Công ","Tu Vi: ","Luyện Thể: "])
            var count := 0
            for line in lines:
                var skip := false
                for prefix in handled:
                    if line.begins_with(prefix):
                        skip = true
                var urgent := line.begins_with("Trọng thương:") or line.begins_with("Đang điều trị trọng thương")
                if urgent:
                    continue
                if skip:
                    continue
                if tab_name == "Thuộc tính" and not (line.begins_with("Linh Căn:") or line.begins_with("Đặc Chất:") or line.begins_with("Huyết Mạch:") or not bool(progress.get("ready",false))):
                    continue
                if count < 4:
                    _fg10_line_tile(cards,line,"facilities/disciple" if count == 0 else "")
                    count += 1
        "Công pháp":
            var loadout := _fg10_row(cards)
            var slots := 0
            for line in lines:
                if line.begins_with("Bí kíp đã lưu:") or line.begins_with("Công pháp đã học:"):
                    _fg10_line_tile(cards,line,"resources/manual",true)
                    cards.move_child(loadout,cards.get_child_count()-1)
                elif line.begins_with("• Chủ Tu:") or line.begins_with("• Phụ Tu"):
                    _fg10_line_tile(loadout,line,"resources/manual")
                    slots += 1
                elif line.begins_with("Nghiên cứu:"):
                    _fg10_line_tile(cards,line,"resources/blue_orb")
            if slots == 0:
                loadout.queue_free()
                for line in lines:
                    if line.begins_with("• "):
                        _fg10_line_tile(cards,line,"resources/manual")
        "Hành Trang":
            var balance := _fg10_row(cards)
            _fg10_card(balance,"Ví",_fg09_number(float(actor.wallet)),"resources/gold_orb","Ví cá nhân: %d"%actor.wallet,true)
            _fg10_card(balance,"Linh thạch",_fg09_number(float(actor.spirit_stones)),"resources/ling_stone","Linh thạch cá nhân: %d"%actor.spirit_stones,true)
            _fg10_card(balance,"Cống hiến",_fg09_number(float(actor.contribution_points)),"resources/disciple_token","Điểm cống hiến: %d"%actor.contribution_points,true)
            for line in lines:
                if line.begins_with("Hành trang ·") or line.begins_with("Hàng giao dịch cá nhân ·") or line.begins_with("Chiến lợi phẩm chờ nhập ·"):
                    _fg10_line_tile(cards,line,"resources/cargo")
                elif line.begins_with("• "):
                    _fg10_line_tile(cards,line,"resources/cargo")
        "Huyết Mạch", "Thể Chất":
            var glyph := "resources/spirit_flask" if tab_name == "Huyết Mạch" else "resources/body_orb"
            for i in range(lines.size()):
                _fg10_line_tile(cards,lines[i],glyph if i == 0 else "",i == 0)
        "Quan hệ":
            for line in lines:
                if line.begins_with("Đồng hành ưu tiên:"):
                    _fg10_line_tile(cards,line,"facilities/disciple",true)
                elif line.begins_with("• "):
                    var chunks := line.trim_prefix("• ").split(" · ",false,1)
                    if chunks.size() == 2:
                        _fg10_card(cards,chunks[0],chunks[1],"resources/disciple_token",line)
                    else:
                        _fg10_line_tile(cards,line,"resources/disciple_token")
    if cards.get_child_count() == 0:
        for line in lines:
            _fg10_line_tile(cards,line,"resources/manual")
    original.custom_minimum_size.x = 0
    original.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    original.text = exact
    original.tooltip_text = exact
    original.add_theme_font_size_override("font_size",14)
    original.add_theme_color_override("font_color",FG_WHITE)
    original.hide()
    stack.add_child(original)
    toggle.toggled.connect(func(open: bool) -> void:
        cards.visible = not open
        original.visible = open
        toggle.text = "Tóm tắt" if open else "Chi tiết"
        scroll.scroll_vertical = 0)

const FG10_GEAR_ATLAS := preload("res://art/uiux/imperial_ui02/resources/profile_gear_atlas.png")
const FG10_GEAR_SLOTS := ["weapon","armor","talisman","head","cloak","bracers","gloves","belt","boots","pendant","ring"]

func _fg10_slot_icon(slot: String) -> Texture2D:
    var index := FG10_GEAR_SLOTS.find(slot)
    if index < 0:
        return IMPERIAL_UI02.texture("resources/cargo")
    var icon := AtlasTexture.new()
    icon.atlas = FG10_GEAR_ATLAS
    icon.region = Rect2((index%4)*96,floori(float(index)/4.0)*96,96,96)
    icon.filter_clip = true
    return icon

func _fg10_gear_color(grade: String) -> Color:
    if grade.begins_with("r24_grade6_"):
        var rank := clampi(grade.trim_prefix("r24_grade6_").to_int(),1,6)
        return [Color("9cb6a9"),Color("75c9a4"),Color("8ebbf1"),Color("bf9aed"),Color("eab875"),Color("f5dfa1")][rank-1]
    if grade.begins_with("r24_grade_"):
        var rank := clampi(grade.trim_prefix("r24_grade_").to_int(),1,12)
        return [Color("9cb6a9"),Color("75c9a4"),Color("8ebbf1"),Color("bf9aed"),Color("eab875"),Color("f5dfa1")][floori(float(rank-1)/2.0)]
    return VIS_EQUIPMENT.color_for(grade)

func _fg10_effect_excerpt(item: Dictionary) -> String:
    if item.is_empty():
        return "Chưa trang bị"
    var effects := _disciple_equipment_effect_text(item).trim_prefix("Thuộc tính vật phẩm: ")
    var pieces := effects.split(" · ",false)
    var brief: Array[String] = []
    for i in range(mini(3,pieces.size())):
        brief.append(_fg10_compact_line(pieces[i]))
    return " · ".join(brief) if not brief.is_empty() else effects

func _fg09_equipment_grid(manager: VBoxContainer,scroll: ScrollContainer,actor: DiscipleState) -> void:
    # Existing command-bearing controls remain attached and maintain exact
    # signals, option metadata, prices, disabled state and comparison source.
    var slot_keys: Array[String] = []
    for raw in manager.get_children():
        var key := str(raw.name)
        if key.begins_with("EquipmentCurrent_"):
            slot_keys.append(key.trim_prefix("EquipmentCurrent_"))
    if slot_keys.is_empty():
        return
    var wallet := manager.get_node_or_null("EquipmentWallet") as Label
    if wallet != null:
        var equipped_count := 0
        for key in slot_keys:
            if not equipment_system.equipped_item(state,actor,StringName(key)).is_empty():
                equipped_count += 1
        wallet.tooltip_text = wallet.text
        wallet.text = "Đang dùng %d/%d  ·  Ví %s  ·  Ngân khố %s" % [
            equipped_count,slot_keys.size(),_fg09_number(float(actor.wallet)),_fg09_number(float(state.sect.treasury))]
        wallet.add_theme_font_size_override("font_size",13)
        wallet.add_theme_color_override("font_color",FG_MUTE)
        wallet.mouse_filter = Control.MOUSE_FILTER_PASS
    var note := manager.get_node_or_null("EquipmentCombatV2Note") as Label
    if note != null:
        note.text = "Chọn ô để xem chỉ số và trang bị"
        note.custom_minimum_size.y = 14
    var grid := GridContainer.new()
    grid.name = "FG09EquipmentSlots"
    grid.columns = 6
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation",5)
    grid.add_theme_constant_override("v_separation",5)
    manager.add_child(grid)
    manager.move_child(grid,mini(2,manager.get_child_count()-1))
    for slot_key in slot_keys:
        var slot := StringName(slot_key)
        var equipped: Dictionary = equipment_system.equipped_item(state,actor,slot)
        var locked := bool(actor.locked_equipment_slots.get(slot_key,false))
        var button := Button.new()
        button.name = "FG09GearSlot_"+slot_key
        button.set_meta("fg09_slot",slot_key)
        var grade := str(equipped.get("quality","pham"))
        var edge := Color("48685a") if equipped.is_empty() else _fg10_gear_color(grade)
        button.set_meta("fg09_edge",edge)
        button.set_meta("fg10_equipped",not equipped.is_empty())
        button.set_meta("fg10_locked",locked)
        var enhancement := int(equipped.get("r24_enhancement",0))
        var display_state := "Trống" if equipped.is_empty() else ("+%d"%enhancement if bool(equipped.get("r24_earned",false)) else "Đã mặc")
        if locked:
            display_state += " · Khóa"
        button.text = "%s\n%s"%[_equipment_slot_name(slot),display_state]
        button.tooltip_text = "%s · %s\n%s" % [_equipment_slot_name(slot),
            "Chưa trang bị" if equipped.is_empty() else str(equipped.get("name",equipped.get("id","?"))),
            "Ô khóa" if locked else "Tự động"]
        if not equipped.is_empty():
            button.tooltip_text += "\n"+equipment_system.quality_name(StringName(grade))+"\n"+_disciple_equipment_effect_text(equipped)
        button.custom_minimum_size = Vector2(0,62)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.clip_text = true
        button.add_theme_font_size_override("font_size",11)
        button.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
        button.icon = _fg10_slot_icon(slot_key)
        button.expand_icon = true
        button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
        button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
        button.add_theme_constant_override("icon_max_width",29)
        button.add_theme_constant_override("h_separation",1)
        button.pressed.connect(Callable(self,"_fg09_select_gear_slot").bind(manager,slot_key))
        grid.add_child(button)
        var current := manager.get_node_or_null("EquipmentCurrent_"+slot_key) as Label
        if current != null:
            current.tooltip_text = button.tooltip_text
            current.set_meta("fg10_grade_color",edge)
            current.text = "%s · %s"%[_equipment_slot_name(slot),"Chưa trang bị" if equipped.is_empty() else str(equipped.get("name",equipped.get("id","?")))]
            if not equipped.is_empty():
                current.text += " · "+equipment_system.quality_name(StringName(grade))
                if bool(equipped.get("r24_earned",false)):
                    current.text += " +%d"%enhancement
            if locked:
                current.text += " · Khóa"
            var effect_label := _fg09_label(_fg10_effect_excerpt(equipped),12,FG_MUTE)
            effect_label.name = "FG10GearStats_"+slot_key
            effect_label.tooltip_text = button.tooltip_text
            effect_label.max_lines_visible = 2
            manager.add_child(effect_label)
            manager.move_child(effect_label,current.get_index()+1)
    if not slot_keys.has(_fg09_equipment_slot):
        _fg09_equipment_slot = slot_keys[0]
    _fg09_select_gear_slot(manager,_fg09_equipment_slot)
    scroll.set_deferred("scroll_vertical",0)

func _fg09_select_gear_slot(manager: VBoxContainer,slot_key: String) -> void:
    _fg09_equipment_slot = slot_key
    for child in manager.get_children():
        var key := str(child.name)
        if child is Control:
            for prefix in ["EquipmentCurrent_","EquipmentControls_","EquipmentPreview_","FG10GearStats_"]:
                if key.begins_with(prefix):
                    (child as Control).visible = key.trim_prefix(prefix) == slot_key
                    break
            if child is Label and key.begins_with("EquipmentCurrent_"):
                var label := child as Label
                label.add_theme_font_size_override("font_size",15)
                label.add_theme_color_override("font_color",label.get_meta("fg10_grade_color",FG_GOLD))
    var grid := manager.get_node_or_null("FG09EquipmentSlots") as GridContainer
    if grid == null:
        return
    for raw in grid.get_children():
        var button := raw as Button
        if button == null:
            continue
        var selected := str(button.get_meta("fg09_slot","")) == slot_key
        var equipped := bool(button.get_meta("fg10_equipped",false))
        var edge: Color = button.get_meta("fg09_edge",FG_MUTE)
        FG10_GOLDEN.apply_gear_slot(button,selected,equipped,bool(button.get_meta("fg10_locked",false)),edge)
        button.add_theme_color_override("font_color",FG_GOLD if selected else (FG_WHITE if equipped else FG_MUTE))
        button.add_theme_color_override("font_hover_color",FG_WHITE)
        button.add_theme_color_override("font_pressed_color",FG_GOLD)
        button.add_theme_color_override("icon_normal_color",Color.WHITE if equipped or selected else Color("9baea4"))

func _vis_toggle_profile_reduced(disciple_id: StringName, tab_name: String) -> void:
    VIS_QUALITY.cycle_mode()
    _open_disciple_deep_screen(disciple_id, tab_name, true)


# MASTERPLAN-01: only map/UI policy, no new world-placement Save field.
# The existing paid ResidenceSystem is preserved. New UI offers a preplanned
# lot rather than exposing player placement or relocation on the map.
const MASTERPLAN_DISTRICT_TABS := [
    {"name":"ĐẠI ĐIỆN","key":"main_hall","hint":"Trung tâm quyền lực và chính sách"},
    {"name":"NỘI VIỆN","key":"residence","hint":"Đệ Tử Xá, Dẫn Tiên và chăm sóc"},
    {"name":"TU LUYỆN","key":"cultivation","hint":"Tu luyện và rèn thân"},
    {"name":"SẢN XUẤT","key":"forge","hint":"Kho, luyện khí, luyện đan và tài nguyên"},
    {"name":"SĂN YÊU","key":"gate","hint":"Cổng xuất chinh · Ra thế giới săn yêu"}
]

func _build_construction_ui() -> void:
    super._build_construction_ui()
    if state == null or int(state.sect.world_layout_version) < 2:
        return
    if build_mode_button != null:
        build_mode_button.text = "QUY HOẠCH"
        build_mode_button.position = Vector2(20,90)
        build_mode_button.size = Vector2(167,45)
        build_mode_button.tooltip_text = "Mở rộng nhà theo lô đã quy hoạch; không kéo-thả công trình."
    if build_mode_panel != null:
        build_mode_panel.size = Vector2(392,450)
        build_mode_panel.add_theme_stylebox_override("panel",
            _art05_style(Color(0.026,0.10,0.12,0.99),ART05_GOLD,2,13))
        for child in build_mode_panel.get_children():
            if child is Label:
                var label := child as Label
                if label.text == "KIẾN THIẾT TÔNG MÔN":
                    label.text = "QUY HOẠCH TÔNG MÔN"
                    label.add_theme_color_override("font_color",ART05_GOLD)
                elif label.text == "ĐẶT TRÊN BẢN ĐỒ":
                    label.text = "KHU NỘI VIỆN · ĐỆ TỬ XÁ"
                    label.add_theme_color_override("font_color",ART05_MUTE)
                elif label.text.begins_with("Đệ Tử Xá: có giao dịch"):
                    label.text = "Vị trí được chọn sẵn theo quy hoạch.\nGiữ nguyên chi phí xây và điều kiện Đại Điện."
                    label.add_theme_color_override("font_color",ART05_WHITE)
                elif label.text == "DI DỜI NHÀ PHỤ ĐỦ ĐIỀU KIỆN":
                    label.visible = false
        var moves := build_mode_panel.get_node_or_null("RelocatableResidenceList") as Control
        if moves != null:
            moves.visible = false
        var open_hall := build_mode_panel.get_node_or_null("BuildModeOpenHall") as Button
        if open_hall != null:
            open_hall.position = Vector2(18,247)
            open_hall.text = "ĐẠI ĐIỆN · XEM ĐIỀU KIỆN MỞ RỘNG"
        # These three dynamic labels were inherited from the light-paper
        # panel and rendered nearly black on the dark ART05 surface.
        if build_mode_description != null:
            build_mode_description.add_theme_color_override("font_color",ART05_WHITE)
            build_mode_description.add_theme_font_size_override("font_size",14)
            build_mode_description.position = Vector2(18,52)
            build_mode_description.size = Vector2(354,74)
        if build_mode_feedback != null:
            build_mode_feedback.position = Vector2(18,291)
            build_mode_feedback.size = Vector2(354,44)
            build_mode_feedback.add_theme_color_override("font_color",ART05_GOLD)
            build_mode_feedback.add_theme_font_size_override("font_size",12)
        if build_mode_site_label != null:
            build_mode_site_label.position = Vector2(18,337)
            build_mode_site_label.size = Vector2(354,52)
            build_mode_site_label.add_theme_color_override("font_color",ART05_WHITE)
            build_mode_site_label.add_theme_font_size_override("font_size",12)
        if build_mode_confirm != null:
            build_mode_confirm.position = Vector2(18,393)
        var cancel := build_mode_panel.get_node_or_null("CancelMapConstruction") as Button
        if cancel != null:
            cancel.position = Vector2(198,393)
    # District tabs operate on the same camera as building hitboxes.
    for index in range(MASTERPLAN_DISTRICT_TABS.size()):
        var row: Dictionary = MASTERPLAN_DISTRICT_TABS[index]
        var key := str(row["key"])
        var nav := Button.new()
        nav.name = "MasterplanDistrict_"+key
        nav.text = str(row["name"])
        nav.tooltip_text = str(row["hint"])
        nav.position = Vector2(205+index*196,90)
        nav.size = Vector2(185,45)
        nav.z_index = 28
        nav.add_theme_font_size_override("font_size",13)
        nav.add_theme_color_override("font_color",ART05_WHITE)
        nav.add_theme_color_override("font_hover_color",ART05_GOLD)
        nav.add_theme_stylebox_override("normal",_art05_style(
            Color(0.035,0.15,0.16,0.95),Color(0.54,0.68,0.60,0.7),1,9))
        nav.add_theme_stylebox_override("hover",_art05_style(
            Color(0.11,0.25,0.25,0.99),ART05_GOLD,2,9))
        nav.add_theme_stylebox_override("pressed",_art05_style(
            Color(0.18,0.25,0.19,0.99),ART05_GOLD,2,9))
        nav.pressed.connect(Callable(self,"_art05_focus_masterplan_district").bind(key))
        add_child(nav)

func _art05_focus_masterplan_district(destination: String, close_panels: bool = true) -> void:
    if iso_world == null or state == null:
        return
    if close_panels:
        _leave_build_mode(true)
        _close_building_operation_panel(true)
        _close_disciple_summary(true)
    _art05_dock_destination = StringName(destination)
    _art05_dock_collapsed = false
    _art05_refresh_sect_master_dock()
    var anchors := SectResidenceSiteV1.map_anchors(int(state.sect.world_layout_version))
    var cell: Vector2i = anchors.get(destination,Vector2i(89,96))
    var world_point := SectIsometricWorldV1.LEGACY_ANCHOR \
        + SectIsometricWorldV1.project(Vector2(cell)) \
        - SectIsometricWorldV1.project(SectIsometricWorldV1.CENTER_CELL)
    # Shift the chosen landmark into the unobstructed center-left map area.
    var transform := SectMapCamera.focus_transform(world_point,0.88)
    var target: Vector2 = transform["position"]
    target.x -= 78.0
    _apply_camera(float(transform["zoom"]),SectMapCamera.clamp_position(target,float(transform["zoom"])),true)
    _art05_sync_map_chrome()

func _enter_build_mode() -> void:
    super._enter_build_mode()
    if iso_world != null and state != null and int(state.sect.world_layout_version) >= 2:
        iso_world.set_masterplan_plots_visible(true)
        if iso_viewport != null:
            iso_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _leave_build_mode(clear_selection: bool = true) -> void:
    if iso_world != null:
        iso_world.set_masterplan_plots_visible(false)
    super._leave_build_mode(clear_selection)

func _focus_buildable_residence_area() -> void:
    if state == null or int(state.sect.world_layout_version) < 2:
        super._focus_buildable_residence_area()
        return
    _art05_focus_masterplan_district("residence",false)

func _begin_residence_construction() -> void:
    super._begin_residence_construction()
    if state == null or int(state.sect.world_layout_version) < 2:
        return
    var chosen := SectResidenceSiteV1.UNSELECTED
    for raw_site in SectResidenceSiteV1.annex_sites(int(state.sect.world_layout_version)):
        var site: Vector2i = raw_site
        if not bool(SectResidenceSiteV1.check(state,site).get("ok",false)):
            continue
        if not _residence_site_actor_conflict_reason(site).is_empty():
            continue
        chosen = site
        break
    if chosen == SectResidenceSiteV1.UNSELECTED:
        build_mode_kind = ""
        if build_mode_feedback != null:
            build_mode_feedback.text = "Các lô đã quy hoạch hiện chưa đủ điều kiện. Hãy nâng cấp Đại Điện hoặc chờ lô trống."
        _refresh_build_mode_panel()
        return
    # Use the existing real build quote and click-confirm transaction.
    super._select_build_mode_site(chosen)

func _select_build_mode_site(site: Vector2i) -> void:
    if state != null and int(state.sect.world_layout_version) >= 2 and build_mode_active:
        # The user cannot override the planned plot by tapping arbitrary terrain.
        return
    super._select_build_mode_site(site)

func _begin_residence_relocation(house_id: StringName) -> void:
    if state != null and int(state.sect.world_layout_version) >= 2:
        if build_mode_feedback != null:
            build_mode_feedback.text = "Chế độ quy hoạch cố định chưa hỗ trợ di dời nhà."
        return
    super._begin_residence_relocation(house_id)

func _refresh_build_mode_panel(last_check: Dictionary = {}) -> void:
    super._refresh_build_mode_panel(last_check)
    if state == null or int(state.sect.world_layout_version) < 2 or build_mode_panel == null:
        return
    var build_house := build_mode_panel.get_node_or_null("BuildCatalogResidence") as Button
    if build_house != null:
        build_house.text = "MỞ RỘNG ĐỆ TỬ XÁ · LÔ CỐ ĐỊNH"
    if build_mode_site_label != null:
        if build_mode_site == SectResidenceSiteV1.UNSELECTED:
            build_mode_site_label.text = "Lô vàng: vị trí dự kiến. Chọn Mở rộng để tự tìm lô hợp lệ; không cần bấm đất."
        elif build_mode_confirm != null and build_mode_confirm.disabled:
            # Keep the canonical rejection reason instead of telling players to
            # confirm a blocked transaction. The fixed plan has no free pick.
            var conflict := _residence_site_actor_conflict_reason(build_mode_site)
            if conflict == "house_plot_actor_occupied":
                build_mode_site_label.text = "Lô quy hoạch (%d, %d): Đệ tử đang đứng trên lô/lối ra. Chờ di chuyển rồi thử lại." % [
                    build_mode_site.x,build_mode_site.y]
            # Other failed cost/site/Hall gates retain the base human-readable
            # reason authored by P3.2.
        else:
            build_mode_site_label.text = "Lô đã quy hoạch (%d, %d) · Xác nhận để khởi công." % [
                build_mode_site.x,build_mode_site.y]
    if build_mode_site_label != null:
        var blocked := build_mode_site != SectResidenceSiteV1.UNSELECTED and build_mode_confirm != null and build_mode_confirm.disabled
        build_mode_site_label.add_theme_color_override("font_color",Color(1.0,0.72,0.51) if blocked else ART05_WHITE)
    # Compact planning card: retain all canonical reasons in tooltips.
    for label in [build_mode_description,build_mode_feedback,build_mode_site_label]:
        if label != null:
            label.tooltip_text = label.text
            label.mouse_filter = Control.MOUSE_FILTER_PASS
            label.clip_text = true
    if build_house != null:
        build_house.text = "Mở rộng Đệ Tử Xá"
    for key in ["BuildCatalogResidence","BuildModeOpenHall","ConfirmMapConstruction","CancelMapConstruction"]:
        var button := build_mode_panel.get_node_or_null(key) as Button
        if button == null:
            continue
        var primary: bool = str(key) == "ConfirmMapConstruction" or str(key) == "BuildCatalogResidence"
        # CI531: the ornamental raster button was compressed to a thin
        # stripe through the text. Use independent icon and solid action face.
        var normal := _art05_style(Color("d4b16a") if primary else Color("23463e"),Color("aa9262") if primary else Color("58796e"),1,7)
        var hover := _art05_style(Color("eed29b") if primary else Color("315e51"),FG_GOLD,1,7)
        var pressed := _art05_style(Color("b69553") if primary else Color("19372f"),FG_GOLD,1,7)
        var disabled := _art05_style(Color("243d37"),Color("526558"),1,7)
        for box in [normal,hover,pressed,disabled]:
            box.content_margin_left = 10.0
            box.content_margin_right = 10.0
            box.content_margin_top = 3.0
            box.content_margin_bottom = 3.0
            box.shadow_size = 0
        button.add_theme_stylebox_override("normal",normal)
        button.add_theme_stylebox_override("hover",hover)
        button.add_theme_stylebox_override("pressed",pressed)
        button.add_theme_stylebox_override("disabled",disabled)
        button.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
        button.add_theme_font_size_override("font_size",14)
        button.add_theme_color_override("font_color",FG_DEEP if primary else FG_WHITE)
        button.add_theme_color_override("font_hover_color",FG_DEEP if primary else FG_WHITE)
        button.add_theme_color_override("font_pressed_color",FG_DEEP if primary else FG_WHITE)
        button.add_theme_color_override("font_disabled_color",FG_MUTE)
        button.clip_text = true
        button.tooltip_text = button.text
        if str(key) == "BuildCatalogResidence":
            _fg05_raster_button(button,"facilities/disciple",22)
        elif str(key) == "BuildModeOpenHall":
            _fg05_raster_button(button,"resources/manual",20)
    if build_mode_kind == "relocate":
        build_mode_kind = ""
        if build_mode_confirm != null:
            build_mode_confirm.disabled = true


# UI-MOCKUP-01: one real Godot screen, one resource authority, no fabricated
# inventory, combat state, construction progress, map pixels or saved settings.
var _art05_dock_panel: Panel
var _art05_dock_heading: Label
var _art05_dock_status: Label
var _art05_dock_body: Label
var _art05_dock_portrait: TextureRect
var _art05_dock_manage: Button
var _art05_district_links: Array[Button] = []
const A2_DISTRICT_LINKS := [
    [["main_hall","Đại Điện"]],
    [["residence","Đệ Tử Xá"],["guidance","Dẫn Tiên"],["medicine","Dược Phòng"]],
    [["cultivation","Tu Luyện"],["ren_than_duong","Rèn Thân"]],
    [["forge","Luyện Khí"],["warehouse","Kho"],["alchemy_hall","Luyện Đan"],["mine","Mỏ Khoáng"],["linh_forest","Linh Lâm"],["spirit_field","Linh Điền"]],
    [["gate","Xuất Chinh"]]
]
var _art05_dock_destination: StringName = &"main_hall"
var _art05_dock_collapsed := false
var _art05_active_nav := "home"

const ART05_SECT_DESCRIPTIONS := {
    "main_hall":"Điều hành tông môn, mở giới hạn và ban chính sách.",
    "residence":"Theo dõi sức chứa, sinh hoạt và quản lý đệ tử.",
    "cultivation":"Điều phối tu luyện, tu vi và rèn thân.",
    "forge":"Luyện khí, chế tác và kiểm soát sản xuất.",
    "warehouse":"Quản lý vật tư, đan dược, nguyên liệu và trang bị.",
    "guidance":"Chiêu mộ ứng viên, xem Lục Duy và phẩm chất.",
    "mine":"Khai thác khoáng vật và phân công đệ tử.",
    "linh_forest":"Thu hoạch linh mộc theo chu kỳ sản xuất.",
    "spirit_field":"Canh tác linh điền, thu hoạch và nhập Kho.",
    "gate":"Chuyển đến Thế Giới để thám hiểm hoặc xuất chinh."
}

# Keep the compact ART05 two-line header. Iron is the immediately actionable
# construction stock; the full material list remains in Warehouse and tooltip.
func _refresh_top_bar() -> void:
    if state == null or resource_label == null or time_label == null:
        return
    super._refresh_top_bar()
    var detail := "Đệ tử %d/%d  ·  Thiết %s/%s" % [state.disciples.size(),state.sect.disciple_capacity,_compact_number(_warehouse_quantity(&"thanh_thiet")),_compact_number(_warehouse_available(&"thanh_thiet"))]
    if IMPERIAL_UI02.sync_hud_values(resource_label,_compact_number(state.sect.treasury),_compact_number(state.sect.spirit_stones),str(state.sect.treasury),str(state.sect.spirit_stones),detail):
        return
    resource_label.text = "Tiền %s   ·  Linh thạch %s\nĐệ tử %d/%d  ·  Thiết %d/%d" % [
        _compact_number(state.sect.treasury),
        _compact_number(state.sect.spirit_stones),
        state.disciples.size(),
        state.sect.disciple_capacity,
        _warehouse_quantity(&"thanh_thiet"),
        _warehouse_available(&"thanh_thiet")
    ]

func _refresh_all() -> void:
    var imperial_receipts := _imperial_ui02_live.observe(state)
    super._refresh_all()
    if _building_operation_is_open() and not _pve_hunt_overlay_is_open():
        var live_site := _imperial_ui02_live.site_for(state,selected_building,_selected_operation_building())
        _imperial_ui02_live.play_receipts(building_operation_panel,live_site,imperial_receipts)
    else:
        _imperial_ui02_live.clear_panel(building_operation_panel)
    _art05_sync_map_chrome()
    if _art05_dock_panel != null:
        _art05_refresh_sect_master_dock()

func _process(delta: float) -> void:
    super._process(delta)
    if not runtime_ready or not is_inside_tree():
        return
    # Keep the approved animated environmental layer above the retained
    # native terrain and below the original actor/UI overlay. It uses the
    # SAME actual camera transform and viewport clip, not a new map.
    # A changing petal or water phase must not request a redraw of 10k+
    # static world primitives in the native SubViewport.
    var permitted := _native_map_active() and not production_underlay_frozen and not _pve_hunt_overlay_is_open() and not _popup_is_open() and not _art05_facility_modal_open() and not _building_operation_is_open()
    if permitted and _imperial_ui02_env == null and iso_view_container!=null and iso_viewport!=null:
        _imperial_ui02_env_clip=Control.new()
        _imperial_ui02_env_clip.name="ImperialNativeEnvironmentClip"
        _imperial_ui02_env_clip.mouse_filter=Control.MOUSE_FILTER_IGNORE
        _imperial_ui02_env_clip.clip_contents=true
        _imperial_ui02_env_clip.position=iso_view_container.position
        _imperial_ui02_env_clip.size=iso_view_container.size
        _imperial_ui02_env_clip.z_index=iso_view_container.z_index
        add_child(_imperial_ui02_env_clip)
        move_child(_imperial_ui02_env_clip,iso_view_container.get_index()+1)
        _imperial_ui02_env=IMPERIAL_UI02_ENV.new()
        _imperial_ui02_env.name="ImperialUI02NativeEnvironment"
        _imperial_ui02_env_clip.add_child(_imperial_ui02_env)
        _imperial_ui02_env.call("configure",iso_world.imperial_space)
    if _imperial_ui02_env == null or iso_world == null or iso_viewport == null:
        return
    _imperial_ui02_env_clip.visible=permitted
    # The previous child inherited the SubViewport canvas transform.
    # Apply that exact transform in the screen-space clipped parent.
    var camera_transform:=iso_world.get_canvas_transform()
    if not _imperial_ui02_env.transform.is_equal_approx(camera_transform):
        _imperial_ui02_env.transform=camera_transform
    _imperial_ui02_env_elapsed += delta
    if _imperial_ui02_env_elapsed < 0.125:
        return
    var elapsed := _imperial_ui02_env_elapsed
    _imperial_ui02_env_elapsed = 0.0
    var probe:=runtime_perf_probe_enabled and _native_map_active()
    var started:=Time.get_ticks_usec() if probe else 0
    var dirty:=bool(_imperial_ui02_env.call("sync",iso_world.camera,Vector2(iso_viewport.size),elapsed,permitted))
    if probe:
        _native_perf_add("environment_sync_calls",1)
        _native_perf_add("environment_sync_usec",Time.get_ticks_usec()-started)
        if dirty:
            _native_perf_add("environment_dirty_events",1)
    # No UPDATE_ONCE here. Camera, placement, and actual production art
    # still invalidate the original map via the existing canonical paths.

# CanvasItem z_index changes rendering, not Control input order. A map
# shortcut added after the popup used to intercept real clicks on profiles.
func _art05_sync_map_chrome() -> void:
    var modal := _popup_is_open() or _pve_hunt_overlay_is_open() or _art05_facility_modal_open() or _building_operation_is_open()
    # Returning from a modal restores the map navigation selection; no stale
    # selection remains after Escape or the existing close action.
    var party_shade := pve_party_picker_shade as Control
    if not modal and (party_shade == null or not party_shade.is_visible_in_tree()) and _art05_active_nav != "home":
        var deep_screen := find_child("DiscipleDeepScreen",true,false) as Control
        if deep_screen == null or not deep_screen.is_visible_in_tree():
            _art05_activate_nav(0)
    for entry in MASTERPLAN_DISTRICT_TABS:
        var tab := get_node_or_null("MasterplanDistrict_"+str(entry["key"])) as Button
        if tab != null:
            tab.visible = not modal
            var active := str(entry["key"]) == str(_art05_dock_destination)
            IMPERIAL_UI02.skin_tab(tab,str(entry["key"]),active)
    _art05_fit_camera_rail()
    if gp1_guide_panel != null:
        # Collapsing a district card must not disable actionable onboarding.
        # The canonical guide handles its own progression, dismissal and modals.
        _refresh_gp1_first_minutes_guide()
        if modal:
            gp1_guide_panel.visible = false
        elif state != null and int(state.sect.world_layout_version) >= SectResidenceSiteV1.APPROVED_LAYOUT:
            gp1_guide_panel.position = Vector2(1000,82) if _art05_dock_collapsed else Vector2(144,82)

# Trim only empty panel area. Do not move existing camera controls or
# truncate special roof/closeup/follow actions when native sources are active.
func _art05_fit_camera_rail() -> void:
    if camera_controls_panel == null:
        return
    var bottom_edge := 0.0
    for child in camera_controls_panel.get_children():
        if child is Control and child.visible:
            bottom_edge = maxf(bottom_edge,child.position.y+child.size.y)
    if bottom_edge > 0.0:
        camera_controls_panel.size.y = bottom_edge+8.0

func _add_dim() -> void:
    super._add_dim()
    if popup_layer != null and popup_layer.get_parent() == self:
        move_child(popup_layer,get_child_count()-1)
    _art05_sync_map_chrome()

func _clear_popup() -> void:
    super._clear_popup()
    _art05_sync_map_chrome()

# Reuse the canonical buttons, actual map camera and existing actions.
# This is not a standalone HTML shell and introduces no duplicate controls.
func _art05_install_mockup_shell() -> void:
    if resource_label == null:
        return
    var top := resource_label.get_parent() as Panel
    if top != null:
        top.add_theme_stylebox_override("panel",_map01_texture_style(MAP01_HUD_TOP))
        for child in top.get_children():
            if not (child is Label):
                continue
            var label := child as Label
            if label.text == "TÔNG MÔN BÁ ĐẠO":
                label.position = Vector2(78,9)
                label.size = Vector2(420,34)
                label.add_theme_font_size_override("font_size",25)
                label.add_theme_color_override("font_color",ART05_GOLD)
            elif label.text == "TÔNG SƯ":
                label.visible = false
        time_label.position = Vector2(80,43)
        time_label.size = Vector2(435,22)
        time_label.add_theme_color_override("font_color",ART05_MUTE)
        var playbook := Button.new()
        playbook.name = "OneGamePlaybookButton"
        playbook.text = "Lộ trình"
        playbook.tooltip_text = "Mở lộ trình phát triển tông môn bất cứ lúc nào"
        playbook.position = Vector2(709,18)
        playbook.size = Vector2(114,36)
        playbook.add_theme_font_size_override("font_size",15)
        playbook.icon = IMPERIAL_UI02.texture("resources/manual")
        playbook.expand_icon = true
        playbook.add_theme_constant_override("icon_max_width",20)
        IMPERIAL_UI02.skin_navigation(playbook,false)
        playbook.pressed.connect(_art05_open_playbook)
        top.add_child(playbook)
    resource_label.position = Vector2(840,10)
    resource_label.size = Vector2(414,57)
    resource_label.add_theme_font_size_override("font_size",15)
    resource_label.add_theme_color_override("font_color",ART05_WHITE)
    resource_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    resource_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _refresh_top_bar()
    # The first-minute card should guide without masking a full district.
    if gp1_guide_panel != null:
        gp1_guide_panel.position = Vector2(144,82)
        gp1_guide_panel.size = Vector2(260,124)
        if gp1_guide_title != null:
            gp1_guide_title.position = Vector2(12,9)
            gp1_guide_title.size = Vector2(222,27)
            gp1_guide_title.add_theme_font_size_override("font_size",15)
        if gp1_guide_description != null:
            gp1_guide_description.position = Vector2(12,39)
            gp1_guide_description.size = Vector2(236,44)
            gp1_guide_description.add_theme_font_size_override("font_size",12)
        if gp1_guide_button != null:
            gp1_guide_button.position = Vector2(12,83)
            gp1_guide_button.size = Vector2(236,32)
            gp1_guide_button.add_theme_font_size_override("font_size",13)
        var guide_close := gp1_guide_panel.get_node_or_null("Gp1GuideDismiss") as Button
        if guide_close != null:
            guide_close.position = Vector2(226,5)
            guide_close.size = Vector2(30,29)

    var bottom := get_node_or_null("PlayerBottomBar") as Panel
    if bottom != null:
        var bottom_skin := IMPERIAL_UI02.surface_style("shell")
        bottom_skin.set_border_width_all(0)
        bottom_skin.border_width_top = 2
        bottom_skin.shadow_size = 4
        bottom.add_theme_stylebox_override("panel",bottom_skin)
        var old_mark := bottom.get_node_or_null("Art05SectSignature") as Control
        if old_mark != null:
            old_mark.visible = false
        var ordered: Array[Button] = []
        for child in bottom.get_children():
            if child is Button:
                ordered.append(child as Button)
        if ordered.size() == 5:
            var nav_margin := 18.0
            var nav_gap := 10.0
            var nav_width := (bottom.size.x-nav_margin*2.0-nav_gap*4.0)/5.0
            for i in range(ordered.size()):
                var button := ordered[i]
                var active := i == 0
                button.position = Vector2(nav_margin+i*(nav_width+nav_gap),9)
                button.size = Vector2(nav_width,bottom.size.y-18.0)
                button.text = ["Tông Môn","Đệ Tử","Kho","Thế Giới","Săn Yêu"][i]
                button.tooltip_text = [
                    "Về bản đồ tông môn và quản lý công trình",
                    "Xem tư chất, linh căn, công pháp và trang bị đệ tử",
                    "Xem tài nguyên thực có và lượng dùng được",
                    "Chọn khu vực lịch luyện và đường ra ngoài",
                    "Lập đội và vào bãi săn Thanh Trúc Lâm"
                ][i]
                button.add_theme_font_size_override("font_size",IMPERIAL_UI02.TYPE_SCALE["body_strong"])
                button.add_theme_font_override("font",SECT_UI_THEME.font_face("strong"))
                button.icon = IMPERIAL_UI02.texture(["facilities/main_hall","facilities/disciple","facilities/warehouse","facilities/world_map","facilities/pve"][i])
                IMPERIAL_UI02.skin_global_navigation(button,active)
                var select_callback := Callable(self,"_art05_activate_nav").bind(i)
                if not button.pressed.is_connected(select_callback):
                    button.pressed.connect(select_callback)
    # Narrow horizontal navigation ribbon leaves more of the terrain visible.
    if build_mode_button != null:
        build_mode_button.position = Vector2(16,82)
        build_mode_button.size = Vector2(116,33)
        IMPERIAL_UI02.skin_navigation(build_mode_button,false)
    for i in range(MASTERPLAN_DISTRICT_TABS.size()):
        var key := str(MASTERPLAN_DISTRICT_TABS[i]["key"])
        var tab := get_node_or_null("MasterplanDistrict_"+key) as Button
        if tab != null:
            tab.position = Vector2(16,124+i*33)
            # End at x=140, preserving the existing guide/card x=144 clearance.
            tab.size = Vector2(124,30)
            tab.add_theme_font_size_override("font_size",IMPERIAL_UI02.TYPE_SCALE["body"])
            tab.add_theme_font_override("font",SECT_UI_THEME.font_face("body"))
            tab.clip_text = true
    if camera_controls_panel != null:
        # Leave the five district buttons ending at y=286 unobstructed.
        camera_controls_panel.position = Vector2(18,295)
        if focus_readout != null:
            focus_readout.visible = false
        camera_controls_panel.size = Vector2(58,346 if _native_map_active() else 332)
        camera_controls_panel.add_theme_stylebox_override("panel",IMPERIAL_UI02.surface_style("jade"))
        for c in camera_controls_panel.get_children():
            if c is Button:
                var camera_button := c as Button
                IMPERIAL_UI02.skin_navigation(camera_button,false)
            elif c is Label:
                (c as Label).add_theme_color_override("font_color",ART05_WHITE)
    var camera_help := get_node_or_null("CameraHintBackground") as Control
    if camera_help != null:
        camera_help.visible = false
    if camera_hint != null:
        camera_hint.visible = false

func _map01_texture_style(texture: Texture2D) -> StyleBoxTexture:
    var result := StyleBoxTexture.new()
    result.texture = texture
    return result

func _map01_nav_style(active: bool, icon_button: bool = false) -> StyleBoxFlat:
    var result := StyleBoxFlat.new()
    result.bg_color = Color(0.15,0.20,0.17,0.65) if active else Color(0.025,0.065,0.07,0.20)
    result.border_color = ART05_GOLD if active else Color(0.0,0.0,0.0,0.0)
    result.border_width_bottom = 2 if active else 0
    result.set_corner_radius_all(4)
    result.content_margin_left = 40.0 if icon_button else 4.0
    result.content_margin_right = 4.0
    return result

func _bottom_action(action: String) -> void:
    if action != "disciples":
        super._bottom_action(action)
        return
    if state == null:
        return
    var ids: Array = state.disciples.keys()
    ids.sort()
    var profile_id: StringName = selected_id
    if not state.disciples.has(profile_id):
        if ids.is_empty():
            return
        profile_id = StringName(ids[0])
    deep_restore_summary = _disciple_summary_is_open() and selected_id == profile_id
    _open_disciple_deep_screen(profile_id,"Thuộc tính")

func _art05_activate_nav(index: int) -> void:
    _art05_active_nav = ["home","disciples","warehouse","world","hunt"][clampi(index,0,4)]
    var bottom := get_node_or_null("PlayerBottomBar") as Panel
    if bottom == null:
        return
    var i := 0
    for child in bottom.get_children():
        if not (child is Button):
            continue
        var active := i == index
        var button := child as Button
        IMPERIAL_UI02.skin_global_navigation(button,active)
        i += 1

func _art05_dock_label(parent: Control, content: String, at: Vector2,
        size_px: Vector2, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = content
    label.position = at
    label.size = size_px
    label.add_theme_font_size_override("font_size",font_size)
    label.add_theme_color_override("font_color",color)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(label)
    return label

func _art05_build_sect_master_dock() -> void:
    _art05_dock_panel = Panel.new()
    _art05_dock_panel.name = "SectMasterOverviewDock"
    _art05_dock_panel.position = Vector2(1000,128)
    _art05_dock_panel.size = Vector2(264,362)
    _art05_dock_panel.z_index = 31
    _art05_dock_panel.mouse_filter = Control.MOUSE_FILTER_STOP
    _art05_dock_panel.add_theme_stylebox_override("panel",_art05_style(
        Color(0.022,0.115,0.119,0.965),ART05_GOLD,2,15))
    add_child(_art05_dock_panel)
    _art05_dock_portrait = TextureRect.new()
    _art05_dock_portrait.name = "SectMasterBuildingPortrait"
    _art05_dock_portrait.position = Vector2(11,12)
    _art05_dock_portrait.size = Vector2(78,68)
    _art05_dock_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    _art05_dock_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    _art05_dock_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _art05_dock_panel.add_child(_art05_dock_portrait)
    _art05_dock_heading = _art05_dock_label(_art05_dock_panel,"ĐẠI ĐIỆN",
        Vector2(91,13),Vector2(142,48),19,ART05_GOLD)
    _art05_dock_status = _art05_dock_label(_art05_dock_panel,"",
        Vector2(14,82),Vector2(236,48),14,ART05_WHITE)
    var section1 := _art05_dock_label(_art05_dock_panel,"CHỨC NĂNG",
        Vector2(14,137),Vector2(236,19),13,ART05_GOLD)
    section1.name = "SectMasterDockFunctionHeading"
    section1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    _art05_dock_body = _art05_dock_label(_art05_dock_panel,"",
        Vector2(14,158),Vector2(236,62),12,ART05_WHITE)
    for index in range(6):
        var shortcut := Button.new()
        shortcut.name = "A2DistrictLink%d" % index
        shortcut.position = Vector2(14+(index%2)*120,224+floori(float(index)/2.0)*28)
        shortcut.size = Vector2(114,25)
        shortcut.add_theme_font_size_override("font_size",12)
        shortcut.add_theme_color_override("font_color",ART05_WHITE)
        shortcut.add_theme_stylebox_override("normal",_art05_style(Color(0.055,0.20,0.19,0.99),ART05_MUTE,1,7))
        shortcut.add_theme_stylebox_override("hover",_art05_style(Color(0.12,0.27,0.24,0.99),ART05_GOLD,1,7))
        shortcut.pressed.connect(_art05_open_district_link.bind(index))
        shortcut.visible = false
        _art05_dock_panel.add_child(shortcut)
        _art05_district_links.append(shortcut)
    _art05_dock_manage = Button.new()
    _art05_dock_manage.name = "SectMasterManage"
    _art05_dock_manage.text = "QUẢN LÝ"
    _art05_dock_manage.position = Vector2(14,310)
    _art05_dock_manage.size = Vector2(236,40)
    _art05_dock_manage.add_theme_font_size_override("font_size",18)
    _art05_dock_manage.add_theme_color_override("font_color",ART05_DEEP)
    _art05_dock_manage.add_theme_stylebox_override("normal",_art05_style(
        ART05_GOLD,Color(1.0,0.87,0.57,1.0),2,12))
    _art05_dock_manage.add_theme_stylebox_override("hover",_art05_style(
        Color(1.0,0.89,0.64),ART05_WHITE,2,12))
    _art05_dock_manage.pressed.connect(_art05_manage_selected_district)
    _art05_dock_panel.add_child(_art05_dock_manage)
    var close := Button.new()
    close.name = "SectMasterDockClose"
    close.text = "×"
    close.position = Vector2(227,6)
    close.size = Vector2(31,30)
    close.tooltip_text = "Ẩn thẻ thông tin. Chọn một khu để mở lại."
    close.add_theme_font_size_override("font_size",18)
    close.add_theme_color_override("font_color",ART05_GOLD)
    close.pressed.connect(_art05_collapse_dock)
    _art05_dock_panel.add_child(close)
    IMPERIAL_UI02.skin_dock(_art05_dock_panel,_art05_dock_manage)

func _art05_open_district_link(index: int) -> void:
    if index < 0 or index >= _art05_district_links.size():
        return
    var destination := str(_art05_district_links[index].get_meta("destination",""))
    if destination.is_empty():
        return
    _art05_dock_destination = StringName(destination)
    _art05_manage_selected_district()

func _art05_refresh_district_links(destination: String) -> void:
    var links: Array = []
    for district in A2_DISTRICT_LINKS:
        for entry in district:
            if str(entry[0]) == destination:
                links = district
                break
        if not links.is_empty():
            break
    # A one-link district already has its manage button. Do not waste a
    # line on a disabled duplicate. Short districts use a smaller card.
    # Keep only alternative destinations: the current site already has
    # its primary manage action, so no dead duplicate buttons.
    var alternatives: Array = []
    for entry in links:
        if str(entry[0]) != destination:
            alternatives.append(entry)
    links = alternatives
    var shown := links.size()
    var shortcut_rows := ceili(float(shown)/2.0)
    var action_y := 224.0+float(shortcut_rows)*28.0
    _art05_dock_manage.position.y = action_y
    _art05_dock_panel.size.y = action_y+52.0
    for index in range(_art05_district_links.size()):
        var shortcut := _art05_district_links[index]
        shortcut.visible = index < shown
        if shortcut.visible:
            var entry: Array = links[index]
            shortcut.text = str(entry[1])
            shortcut.set_meta("destination",str(entry[0]))
            shortcut.disabled = false

# Content-sized opt-in review of the existing quick-info dock.
# Retain all visible controls, their input bounds and original commands.
func _neo_compact_dock_layout() -> void:
    var heading := _art05_dock_panel.get_node_or_null("SectMasterDockFunctionHeading") as Label
    if heading == null:
        return
    var status_height := maxf(22.0,_art05_dock_status.get_minimum_size().y+2.0)
    var body_height := maxf(18.0,_art05_dock_body.get_minimum_size().y+2.0)
    var heading_y := 82.0+status_height+5.0
    var body_y := heading_y+heading.size.y+2.0
    var shortcut_y := body_y+body_height+7.0
    var visible_count := 0
    for shortcut in _art05_district_links:
        if shortcut.visible:
            visible_count += 1
    var action_y := shortcut_y+float(ceili(float(visible_count)/2.0))*28.0
    if action_y+52.0 > 502.0:
        _art05_dock_status.size.y = 48.0
        heading.position.y = 137.0
        _art05_dock_body.position.y = 158.0
        _art05_dock_body.size.y = 62.0
        for index in range(_art05_district_links.size()):
            _art05_district_links[index].position.y = 224.0+floorf(float(index)/2.0)*28.0
        return
    _art05_dock_status.size.y = status_height
    heading.position.y = heading_y
    _art05_dock_body.position.y = body_y
    _art05_dock_body.size.y = body_height
    var visible_index := 0
    for shortcut in _art05_district_links:
        if shortcut.visible:
            shortcut.position.y = shortcut_y+floorf(float(visible_index)/2.0)*28.0
            visible_index += 1
    _art05_dock_manage.position.y = action_y
    _art05_dock_panel.size.y = action_y+52.0
    if not _art05_dock_panel.has_meta("neo_review_surface"):
        var finish := _art05_style(Color("253941"),Color("628087"),1,8)
        finish.shadow_size = 2
        _art05_dock_panel.add_theme_stylebox_override("panel",finish)
        _art05_dock_panel.set_meta("neo_review_surface",true)

func _art05_collapse_dock() -> void:
    _art05_dock_collapsed = true
    _art05_refresh_sect_master_dock()
    _art05_sync_map_chrome()

func _art05_manage_selected_district() -> void:
    if _art05_dock_destination == SectMapPresentation.DEST_GATE:
        _bottom_action("world")
        _art05_activate_nav(3)
        return
    _open_player_building(_art05_dock_destination)

# Facility overlays are modal even though their legacy authority host is a
# direct child rather than a popup. Keep map controls out of their input path.
func _art05_facility_modal_open() -> bool:
    for node_name in ["DaiDienScreenV1","DanTienScreenV2","DaiDienScreenB1V1","DeTuXaScreenB1V1","DanTienScreenB1V1"]:
        var node := get_node_or_null(node_name) as Control
        if node != null and not node.is_queued_for_deletion() and node.is_visible_in_tree():
            return true
    return false

func _open_player_building(destination: StringName, instance_id: StringName = &"") -> void:
    super._open_player_building(destination,instance_id)
    _art05_refresh_sect_master_dock()
    _art05_sync_map_chrome()

func _open_building(destination: StringName, instance_id: StringName = &"") -> void:
    if destination != selected_building or (instance_id != &"" and instance_id != selected_production_instance_id):
        _facility_tab_index = 0
        _facility_action_section = "crew" if destination in [SectMapPresentation.DEST_MINE,SectMapPresentation.DEST_LINH_FOREST] else "production"
        _facility_action_worker = ""
        _facility_action_page = 0
        _facility_action_query = ""
        _facility_action_all = false
        _facility_action_signature = ""
    _art05_dock_destination = destination
    _art05_dock_collapsed = false
    super._open_building(destination,instance_id)
    # Hide onboarding immediately, not only after the next simulation refresh:
    # it must never compete with a newly opened management panel.
    if gp1_guide_panel != null:
        gp1_guide_panel.visible = false
    _art05_refresh_sect_master_dock()
    _art05_sync_map_chrome()

func _art05_refresh_sect_master_dock() -> void:
    if _art05_dock_panel == null or state == null:
        return
    _art05_dock_panel.visible = not _art05_dock_collapsed \
        and not _building_operation_is_open() and not _popup_is_open() and not _art05_facility_modal_open() \
        and not (build_mode_panel != null and build_mode_panel.visible) \
        and not _disciple_summary_is_open() and not _pve_hunt_overlay_is_open()
    # The ring was started only when the dock was created. Synchronize the
    # existing context before the early return: hidden docks must stop work,
    # and Full/Reduced/Off must be restored on the next visible refresh.
    var selection_ring := _art05_dock_panel.get_node_or_null("ImperialUI02SelectedRing") as Control
    if selection_ring != null:
        selection_ring.call("set_context","selection_ring",_art05_dock_panel.is_visible_in_tree())
    if not _art05_dock_panel.visible:
        return
    var dest := str(_art05_dock_destination)
    var short_names := {
        "main_hall":"ĐẠI ĐIỆN","residence":"ĐỆ TỬ XÁ",
        "guidance":"DẪN TIÊN ĐÀI","cultivation":"TU LUYỆN",
        "forge":"LUYỆN KHÍ","warehouse":"KHO TÔNG MÔN",
        "mine":"MỎ KHOÁNG","linh_forest":"LINH LÂM",
        "spirit_field":"LINH ĐIỀN","gate":"CỔNG TÔNG MÔN"
    }
    _art05_dock_heading.text = str(short_names.get(dest,_building_name(_art05_dock_destination)))
    var live: BuildingState = null
    if _art05_dock_destination == SectMapPresentation.DEST_MAIN_HALL:
        live = SectHallSystemV1.hall(state)
    elif _art05_dock_destination == SectMapPresentation.DEST_RESIDENCE:
        var houses := SectResidenceSystemV1.all_houses(state)
        if not houses.is_empty():
            live = houses[0]
    else:
        for raw in state.buildings.values():
            if raw is BuildingState and str(raw.building_type) == dest:
                live = raw as BuildingState
                break
    var level := "Lv%d" % live.level if live != null else "Điểm điều phối"
    var assigned := 0
    if live != null:
        for raw_disciple in state.disciples.values():
            if raw_disciple is DiscipleState and str(raw_disciple.worksite_building_id) == str(live.id):
                assigned += 1
    _art05_dock_status.text = "CẤP / KHU VỰC    %s\nĐỆ TỬ                 %d / %d" % [
        level,state.disciples.size(),state.sect.disciple_capacity]
    if dest in ["mine","linh_forest","spirit_field"] and live != null:
        _art05_dock_status.text = "%s · %d người phân công\nĐã sản xuất: %d đơn vị" % [level,assigned,maxi(0,int(live.metrics.get("units_produced",0)))]
    var description := str(ART05_SECT_DESCRIPTIONS.get(dest,
        "Chọn Quản lý để xem số liệu và điều phối thực tế."))
    if dest == "main_hall":
        description += "\nChiêu mộ lệnh: %d" % state.sect.disciple_recruitment_tokens
    elif dest == "residence":
        description += "\nĐệ Tử Xá: %d nhà" % SectResidenceSystemV1.all_houses(state).size()
    _art05_dock_body.text = description
    _art05_refresh_district_links(dest)
    if _alchemy_review_direction() == "neo":
        _neo_compact_dock_layout()
    _art05_dock_manage.text = str({"gate":"RA THẾ GIỚI","guidance":"CHIÊU MỘ","mine":"ĐIỀU PHỐI MỎ","linh_forest":"ĐIỀU PHỐI RỪNG","spirit_field":"ĐIỀU PHỐI RUỘNG","warehouse":"MỞ KHO","cultivation":"TU LUYỆN"}.get(dest,"QUẢN LÝ"))
    if _art05_dock_portrait != null:
        var source: Texture2D = _master_facility_texture(dest,str(live.id) if live != null else "")
        if iso_world != null and iso_world._master_active():
            _art05_dock_portrait.texture = source
            return
        source = VIS11_AB.texture_for(_art05_dock_destination,&"A")
        if source == null:
            source = VIS08_ORIGINAL_BUILDINGS.texture_for(_art05_dock_destination)
        if source == null and SectIsometricWorldV1.MAP01_LANDMARKS.has(dest):
            source = SectIsometricWorldV1.MAP01_LANDMARKS[dest]
        if source == null and ART05_BUILDING_VARIANT.supported(_art05_dock_destination):
            source = ART05_BUILDING_VARIANT.texture_for(_art05_dock_destination,&"A",false)
        _art05_dock_portrait.texture = source


# UI-MOCKUP-02: categorized inventory in the existing real Warehouse modal.
# Read-only; the actual stock, reservations and item rules remain in WarehouseSystem.
func _art02_show_warehouse_items() -> void:
    if state == null or building_operation_live_content == null:
        return
    var browser := VBoxContainer.new()
    browser.name = "SectWarehouseInventoryBrowser"
    browser.add_theme_constant_override("separation",7)
    var search := LineEdit.new()
    search.name = "WarehouseInventorySearch"
    search.placeholder_text = "Tìm vật tư hoặc trang bị"
    search.text = _warehouse_inventory_query
    search.custom_minimum_size.y = 40
    search.add_theme_font_size_override("font_size",15)
    search.add_theme_color_override("font_color",FG_DEEP)
    search.add_theme_color_override("font_placeholder_color",Color("526b61"))
    search.add_theme_stylebox_override("normal",_art05_style(Color("fff4d7"),Color("bda36a"),1,7))
    search.add_theme_stylebox_override("focus",_art05_style(Color("fff4d7"),FG_JADE,2,7))
    var filters := HBoxContainer.new()
    filters.name = "WarehouseInventoryFilters"
    filters.add_theme_constant_override("separation",6)
    var category := OptionButton.new()
    category.name = "WarehouseInventoryCategory"
    category.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var category_options := [
        ["Mọi nhóm","all"],
        ["Khoáng · Linh Mộc","materials"],
        ["Yêu đan · Dược","medicine"],
        ["Công pháp · Phụ kiện","manuals"],
        ["Vật phẩm khác","other"],
        ["Trang bị trong Kho","equipment"]
    ]
    for option in category_options:
        category.add_item(str(option[0]))
        category.set_item_metadata(category.item_count-1,str(option[1]))
    var sort := OptionButton.new()
    sort.name = "WarehouseInventorySort"
    sort.custom_minimum_size.x = 178
    for option in [["Tên A–Z","name"],["Tồn kho nhiều","amount"],["Dùng được nhiều","available"]]:
        sort.add_item(str(option[0]))
        sort.set_item_metadata(sort.item_count-1,str(option[1]))
    search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    category.custom_minimum_size.x = 230
    category.size_flags_horizontal = Control.SIZE_FILL
    filters.add_child(search)
    filters.add_child(category)
    filters.add_child(sort)
    browser.add_child(filters)
    var results := VBoxContainer.new()
    results.name = "SectWarehouseInventoryResults"
    results.add_theme_constant_override("separation",7)
    browser.add_child(results)
    building_operation_live_content.add_child(browser)
    building_operation_live_content.move_child(browser,1)
    _select_warehouse_option(category,_warehouse_inventory_category)
    _select_warehouse_option(sort,_warehouse_inventory_sort)
    search.text_changed.connect(_warehouse_inventory_search_changed.bind(category,sort,results))
    category.item_selected.connect(_warehouse_inventory_filter_changed.bind(search,category,sort,results))
    sort.item_selected.connect(_warehouse_inventory_filter_changed.bind(search,category,sort,results))
    _populate_warehouse_inventory(results)

func _select_warehouse_option(control: OptionButton, wanted: String) -> void:
    for index in range(control.item_count):
        if str(control.get_item_metadata(index)) == wanted:
            control.select(index)
            return
    control.select(0)

func _warehouse_inventory_search_changed(query: String, category: OptionButton,
        sort: OptionButton, results: VBoxContainer) -> void:
    _warehouse_inventory_query = query
    _warehouse_inventory_category = str(category.get_item_metadata(category.selected))
    _warehouse_inventory_sort = str(sort.get_item_metadata(sort.selected))
    _populate_warehouse_inventory(results)

func _warehouse_inventory_filter_changed(_index: int, search: LineEdit,
        category: OptionButton, sort: OptionButton, results: VBoxContainer) -> void:
    _warehouse_inventory_query = search.text
    _warehouse_inventory_category = str(category.get_item_metadata(category.selected))
    _warehouse_inventory_sort = str(sort.get_item_metadata(sort.selected))
    _populate_warehouse_inventory(results)

func _warehouse_category_for_family(family: String) -> String:
    if family in ["mineral","wood","building_component"]:
        return "materials"
    if family in ["monster_core","essence","herb","alchemy_material","medicine","pill"]:
        return "medicine"
    if family.begins_with("v63_codex") or family in ["manual","fragment","technique_material"]:
        return "manuals"
    return "other"

func _warehouse_category_title(category: String) -> String:
    return str({
        "materials":"KHOÁNG · LINH MỘC",
        "medicine":"YÊU ĐAN · LINH TỦY · LINH DƯỢC",
        "manuals":"CÔNG PHÁP · PHỤ KIỆN",
        "other":"VẬT PHẨM KHÁC",
        "equipment":"TRANG BỊ TRONG KHO"
    }.get(category,"VẬT PHẨM KHÁC"))

func _warehouse_inventory_records() -> Array[Dictionary]:
    var records: Array[Dictionary] = []
    var warehouse := WarehouseSystem.new()
    var registry := ResourceRegistry.new()
    var ids: Array[StringName] = warehouse_display_resource_ids
    if ids.is_empty():
        ids = registry.all_resource_ids()
    var ordered: Array[StringName] = [&"thanh_thiet",&"yeu_dan",&"linh_tuy"]
    for resource_id in ids:
        if resource_id not in ordered:
            ordered.append(resource_id)
    for resource_id in ordered:
        if not registry.has(resource_id):
            continue
        var exact_bulk := _warehouse_ui_v3_bulk(resource_id)
        var amount := warehouse.v3_quantity(state,resource_id) if exact_bulk else warehouse.quantity(state,resource_id)
        if amount <= 0:
            continue
        var available := warehouse.v3_available_quantity(state,resource_id) if exact_bulk else warehouse.available_quantity(state,resource_id)
        var unit := " đv V3" if exact_bulk else (" lô" if WarehouseSystem.v3_unit_scale(resource_id) > 1 else "")
        var family := str(registry.family(resource_id))
        records.append({
            "kind":"resource","id":str(resource_id),
            "name":registry.display_name(resource_id),"family":family,
            "category":_warehouse_category_for_family(family),
            "total":amount,"available":available,
            "unit":unit,"exact_bulk":exact_bulk,
            "reserved":maxi(0,amount-available)
        })
    if state.sect.equipment_enabled:
        for raw_id in state.sect.equipment_items.keys():
            var item: Dictionary = state.sect.equipment_items[str(raw_id)]
            if StringName(item.get("location","")) != EquipmentSystem.LOCATION_STORAGE:
                continue
            var item_id := str(raw_id)
            var reserved := R24EarnedGear.item_reserved(state,item_id)
            var owner_id := str(item.get("owner_id",""))
            var owner_assigned := not owner_id.is_empty()
            var owner_name := "Không có chủ sở hữu"
            if not owner_id.is_empty():
                var owner: DiscipleState = state.disciples.get(StringName(owner_id),null)
                owner_name = owner.display_name if owner != null else "Chủ sở hữu chưa có hồ sơ"
            records.append({
                "kind":"equipment","id":item_id,
                "name":str(item.get("name",item_id)),
                "family":equipment_system.quality_name(StringName(item.get("quality","pham"))),
                "category":"equipment","total":1,
                "available":0 if reserved or owner_assigned else 1,
                "reserved":1 if reserved else 0,
                "owner":owner_name,"owner_assigned":owner_assigned,
                "slot":str(item.get("slot","")),
                "effect":_disciple_equipment_effect_text(item).trim_prefix("Thuộc tính vật phẩm: "),
                "reserved_item":reserved
            })
    return records

func _populate_warehouse_inventory(results: VBoxContainer) -> void:
    if results == null or not is_instance_valid(results) or state == null:
        return
    for child in results.get_children():
        results.remove_child(child)
        child.queue_free()
    var records := _warehouse_inventory_records()
    var query := _normalize_roster_search(_warehouse_inventory_query)
    var filtered: Array[Dictionary] = []
    for record in records:
        var category := str(record.get("category","other"))
        if _warehouse_inventory_category != "all" and category != _warehouse_inventory_category:
            continue
        var haystack := "%s %s %s %s %s" % [
            str(record.get("name","")),str(record.get("id","")),
            str(record.get("family","")),str(record.get("owner","")),
            str(record.get("effect",""))
        ]
        if not query.is_empty() and not _normalize_roster_search(haystack).contains(query):
            continue
        filtered.append(record)
    filtered.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
        if _warehouse_inventory_sort == "amount" or _warehouse_inventory_sort == "available":
            var field := "available" if _warehouse_inventory_sort == "available" else "total"
            var difference := int(a.get(field,0))-int(b.get(field,0))
            if difference != 0:
                return difference > 0
        var name_order := str(a.get("name","")).nocasecmp_to(str(b.get("name","")))
        if name_order != 0:
            return name_order < 0
        return str(a.get("id","")) < str(b.get("id",""))
    )
    var count := Label.new()
    count.name = "WarehouseInventoryCount"
    count.text = "%d mục phù hợp · %d mục có trong Kho" % [filtered.size(),records.size()]
    count.add_theme_font_size_override("font_size",12)
    count.add_theme_color_override("font_color",ART05_GOLD)
    results.add_child(count)
    if filtered.is_empty():
        var empty := Label.new()
        empty.name = "SectWarehouseEmpty"
        empty.text = "Không tìm thấy vật phẩm theo bộ lọc hiện tại." if not records.is_empty() else "Kho hiện chưa có vật tư hoặc trang bị."
        empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        empty.add_theme_color_override("font_color",ART05_MUTE)
        results.add_child(empty)
        _facility_apply_light_controls(results)
        return
    # One global sorted stock grid; the existing category filter remains.
    var grid := GridContainer.new()
    grid.name = "Art02WarehouseStockGallery"
    grid.columns = 5
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation",8)
    grid.add_theme_constant_override("v_separation",8)
    var stock_heading := Label.new()
    stock_heading.name = "WarehouseGroupLabel_stock"
    stock_heading.text = "VẬT TƯ & NGUYÊN LIỆU"
    stock_heading.add_theme_font_size_override("font_size",15)
    results.add_child(stock_heading)
    results.add_child(grid)
    var equipment_rows: Array[Dictionary] = []
    for record in filtered:
        if str(record.get("category","")) == "equipment":
            equipment_rows.append(record)
            continue
        var id := StringName(str(record.get("id","")))
        var total := int(record.get("total",0))
        var available := int(record.get("available",0))
        var reserved := int(record.get("reserved",0))
        var unit := str(record.get("unit",""))
        var exact_bulk := bool(record.get("exact_bulk",false))
        var detail: String = "Có "+(str(available) if exact_bulk else _compact_number(available))+unit
        if reserved > 0:
            detail += " · Giữ "+(str(reserved) if exact_bulk else _compact_number(reserved))+unit
        var card := _art02_item_card(id,str(record.get("name",id)),detail,FG_GOLD)
        # Reuse matching parent master, never a generic bag for both refined
        # products. Keep exact ID/name/stock unchanged.
        if not ResourceRegistry.v3_refined_base(id).is_empty():
            var item_header := card.get_child(0).get_child(0) as HBoxContainer
            if item_header != null and item_header.get_child_count()>0:
                var old_icon := item_header.get_child(0) as Control
                if old_icon != null:
                    item_header.remove_child(old_icon)
                    old_icon.queue_free()
                    var artwork := _facility04_picture(item_header,_production_raster_texture(id),Vector2(38,38))
                    item_header.move_child(artwork,0)
        card.custom_minimum_size = Vector2(220,76)
        card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        var top := card.get_child(0).get_child(0) as HBoxContainer
        if top != null and top.get_child_count() > 1:
            var name_label := top.get_child(1) as Label
            if name_label != null:
                name_label.add_theme_font_size_override("font_size",14)
                name_label.tooltip_text = name_label.text
                name_label.mouse_filter = Control.MOUSE_FILTER_PASS
                name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
                name_label.max_lines_visible = 2
        var quantity := card.find_child("ItemQuantityDetail",true,false) as Label
        if quantity != null:
            quantity.clip_text = false
            quantity.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            quantity.add_theme_font_size_override("font_size",13)
        card.tooltip_text = "%s · %s\nTổng trong Kho: %d%s · Có thể dùng: %d%s · Đang dự trữ: %d%s" % [
            str(record.get("name",id)),_warehouse_category_title(str(record.get("category","other"))),total,unit,available,unit,reserved,unit
        ]
        if quantity != null:
            quantity.tooltip_text = card.tooltip_text
            quantity.mouse_filter = Control.MOUSE_FILTER_PASS
        grid.add_child(card)
    if grid.get_child_count() == 0:
        stock_heading.hide()
        grid.hide()
    if not equipment_rows.is_empty():
        var gear_heading := Label.new()
        gear_heading.name = "WarehouseGroupLabel_equipment"
        gear_heading.text = "TRANG BỊ · %d" % equipment_rows.size()
        gear_heading.add_theme_font_size_override("font_size",15)
        results.add_child(gear_heading)
        var gear_grid := GridContainer.new()
        gear_grid.name = "WarehouseEquipmentGrid"
        gear_grid.columns = 3
        gear_grid.add_theme_constant_override("h_separation",8)
        gear_grid.add_theme_constant_override("v_separation",8)
        results.add_child(gear_grid)
        for record in equipment_rows:
            var gear_card := _warehouse_equipment_card(record)
            gear_card.custom_minimum_size.x = 365
            gear_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            gear_grid.add_child(gear_card)
    # Search and sorting replace the result subtree outside the facility refresh.
    _facility_apply_light_controls(results)

func _warehouse_equipment_card(record: Dictionary) -> PanelContainer:
    var card := PanelContainer.new()
    card.name = "WarehouseEquipment_%s" % str(record.get("id","item"))
    card.custom_minimum_size = Vector2(0,74)
    card.mouse_filter = Control.MOUSE_FILTER_PASS
    card.add_theme_stylebox_override("panel",_art05_style(
        Color(0.09,0.17,0.19,0.96),ART05_GOLD.darkened(0.24),1,8))
    var stack := VBoxContainer.new()
    stack.add_theme_constant_override("separation",2)
    card.add_child(stack)
    var title := Label.new()
    title.text = str(record.get("name","Trang bị"))
    title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    title.add_theme_font_size_override("font_size",13)
    title.add_theme_color_override("font_color",Color("f7f0dc"))
    var headline := HBoxContainer.new()
    headline.add_theme_constant_override("separation",6)
    stack.add_child(headline)
    var slot_key: String = str(record.get("slot",""))
    var category_art: String = "resources/sword" if slot_key == "weapon" else ("resources/talisman" if slot_key == "talisman" else "resources/cargo")
    _facility04_picture(headline,IMPERIAL_UI02.texture(category_art),Vector2(28,28))
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.tooltip_text = title.text
    title.mouse_filter = Control.MOUSE_FILTER_PASS
    title.max_lines_visible = 2
    headline.add_child(title)
    var status := Label.new()
    var availability := "Đang giữ chỗ" if bool(record.get("reserved_item",false)) else (
        "Đã có chủ sở hữu" if bool(record.get("owner_assigned",false)) else "Có thể dùng")
    status.text = "%s · %s · %s" % [
        _warehouse_equipment_slot_title(str(record.get("slot",""))),availability,
        str(record.get("owner","Không có chủ sở hữu"))
    ]
    status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status.add_theme_font_size_override("font_size",13)
    status.add_theme_color_override("font_color",ART05_GOLD)
    stack.add_child(status)
    var effect := Label.new()
    effect.text = str(record.get("effect",""))
    effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    effect.max_lines_visible = 1
    effect.mouse_filter = Control.MOUSE_FILTER_PASS
    effect.add_theme_font_size_override("font_size",13)
    effect.tooltip_text = effect.text
    effect.add_theme_color_override("font_color",ART05_WHITE)
    stack.add_child(effect)
    card.tooltip_text = "%s · %s\n%s" % [
        str(record.get("name","Trang bị")),str(record.get("family","Phàm phẩm")),
        str(record.get("effect","Không có thuộc tính mô tả"))
    ]
    return card

func _warehouse_equipment_slot_title(slot: String) -> String:
    return str({
        "weapon":"Vũ khí","head":"Mũ","armor":"Giáp","cloak":"Áo choàng",
        "bracers":"Hộ uyển","gloves":"Bao tay","belt":"Đai lưng",
        "boots":"Giày","pendant":"Dây chuyền","ring":"Nhẫn",
        "talisman":"Pháp bảo"
    }.get(slot,"Trang bị"))


# ASCHAR-GAME-01: real 12-school/36-branch onboarding from the disciple profile.
# School choice uses existing serialized v63_combat_branch_id, never a new Save
# schema or fake combat unlock; every learning/equipping request is delegated to
# the canonical V63 combat authority and respects its release gate.
var _aschar_school_screen: SectSchoolSkillsScreenV1

func _aschar_open_school_skills(disciple_id: StringName) -> void:
    if state == null or not state.disciples.has(disciple_id):
        return
    _clear_popup()
    _add_dim()
    var screen: SectSchoolSkillsScreenV1 = SCHOOL_SKILLS_SCREEN.new()
    screen.name = "SectSchoolSkillsScreenV1"
    screen.position = Vector2(48,81)
    screen.size = Vector2(1184,549)
    screen.attach(state,disciple_id)
    screen.branch_requested.connect(_aschar_assign_branch)
    screen.skill_action_requested.connect(_aschar_skill_action)
    screen.close_requested.connect(Callable(self,"_aschar_close_school_skills").bind(disciple_id))
    popup_layer.add_child(screen)
    _aschar_school_screen = screen
    _art05_reveal_popup(screen)

func _aschar_close_school_skills(disciple_id: StringName) -> void:
    _aschar_school_screen = null
    _open_disciple_deep_screen(disciple_id,"Công pháp")

func _aschar_assign_branch(disciple_id: StringName, branch_id: String) -> void:
    if state == null or not state.disciples.has(disciple_id):
        return
    var disciple: DiscipleState = state.disciples[disciple_id]
    var result := {"ok":false,"reason":"Phiên chơi chưa cho phép ghi dữ liệu"}
    if runtime_session != null and runtime_session.owner != null and not runtime_session.owner.runtime_write_blocked:
        if disciple.region_id == &"sect" and disciple.active_pve_encounter_id.is_empty() and disciple.injury_level == 0 and disciple.hp > 0.0:
            result = SectASCharCandidateBridgeV1.assign_branch(state,disciple,branch_id)
        else:
            result.reason = "Đệ tử phải ở tông môn và đủ sức khỏe"
    if bool(result.get("ok",false)):
        # Recreate only this presentation actor, keeping its live simulation ID,
        # route, job, inventory and position completely intact.
        _recycle_modular_actor(str(disciple_id))
        _refresh_world_actor_visibility()
        _autosave_runtime()
        if _aschar_school_screen != null and is_instance_valid(_aschar_school_screen):
            _aschar_school_screen.show_feedback("Đã bái môn: %s. Ngoại hình đổi theo môn phái." % str(result.get("name","")))
    else:
        if _aschar_school_screen != null and is_instance_valid(_aschar_school_screen):
            _aschar_school_screen.show_feedback("Không thể bái môn: "+str(result.get("reason","")))
    if _aschar_school_screen != null and is_instance_valid(_aschar_school_screen):
        _aschar_school_screen.refresh()

func _aschar_skill_action(disciple_id: StringName,skill_id: String,action: String) -> void:
    # Use the canonical profile implementation: it also handles V2 study,
    # equip/cancel methods, legacy method upgrades and Save authority.
    super._aschar_skill_action(disciple_id,skill_id,action)

# PRODUCT-UX: a reopenable player guide, not a second simulation or fake rewards.
# Every card invokes the existing authoritative OneGame navigation.
func _gameplay_playbook_snapshot() -> Dictionary:
    var ready := 0
    var employed := 0
    var assigned_school := 0
    var injured := 0
    var hunting := 0
    var candidate_id: StringName = &""
    var unassigned_id: StringName = &""
    var ids: Array = state.disciples.keys()
    ids.sort()
    for raw_id in ids:
        var disciple: DiscipleState = state.disciples[raw_id]
        if disciple.injury_level != 0 or disciple.hp <= 0.0:
            injured += 1
        if not disciple.active_pve_encounter_id.is_empty():
            hunting += 1
        if not disciple.worksite_building_id.is_empty():
            employed += 1
        if not str(disciple.v63_combat_branch_id).is_empty():
            assigned_school += 1
        if _multicamp_member_eligibility_reason(disciple).is_empty():
            ready += 1
        if disciple.region_id != &"sect" or not disciple.active_pve_encounter_id.is_empty() or disciple.injury_level != 0 or disciple.hp <= 0.0:
            continue
        if candidate_id == &"" or disciple.id == selected_id:
            candidate_id = disciple.id
        if str(disciple.v63_combat_branch_id).is_empty() and unassigned_id == &"":
            unassigned_id = disciple.id
    return {"ready":ready,"employed":employed,"school":assigned_school,"injured":injured,
        "hunting":hunting,"candidate":candidate_id,"unassigned":unassigned_id}

# E2: derived milestones only. No parallel quest ledger, fake rewards,
# progression migration or new Save fields. Each milestone can be revisited.
func _gameplay_e2_progress_snapshot() -> Dictionary:
    var out := {"disciples":state.disciples.size(),"schools":0,"advanced":0,
        "armed":0,"cultivation_floor":0,"body_floor":0,"production_sites":0,
        "production_batches":0,"houses":0,"hall":0,"pve_wins":0,"pve_kills":0,"boss_wins":0}
    for raw in state.disciples.values():
        var d: DiscipleState = raw
        if not str(d.v63_combat_branch_id).is_empty():
            out["schools"] = int(out["schools"])+1
        for skill_id in d.v63_equipped_skill_ids:
            var definition := V63HumanSkillCombatSystem.skill_definition(str(skill_id))
            if str(definition.get("generation","")) in ["immortal","divine"]:
                out["advanced"] = int(out["advanced"])+1
                break
        if not d.learned_combat_skills.is_empty() or not d.v63_equipped_skill_ids.is_empty():
            out["armed"] = int(out["armed"])+1
        var progress := DiscipleRealmProgressV2.current(d)
        if bool(progress.get("ok",false)):
            out["cultivation_floor"] = maxi(int(out["cultivation_floor"]),int(progress["cultivation_global_floor"]))
            out["body_floor"] = maxi(int(out["body_floor"]),int(progress["body_global_floor"]))
    for raw in state.buildings.values():
        var building: BuildingState = raw
        if building.status != BuildingSystem.STATUS_ACTIVE:
            continue
        if building.building_type == BuildingSystem.TYPE_MAIN_HALL:
            out["hall"] = maxi(int(out["hall"]),building.level)
        elif building.building_type == BuildingSystem.TYPE_RESIDENCE:
            out["houses"] = int(out["houses"])+1
        elif building.building_type in [BuildingSystem.TYPE_MINE,BuildingSystem.TYPE_LINH_FOREST,BuildingSystem.TYPE_SPIRIT_FIELD,BuildingSystem.TYPE_ALCHEMY_HALL]:
            var batches := int(building.metrics.get("production_batches",0))
            out["production_batches"] = int(out["production_batches"])+batches
            if batches > 0:
                out["production_sites"] = int(out["production_sites"])+1
    for id in state.sect.v2_pve_settlement_receipts:
        var receipt: Dictionary = state.sect.v2_pve_settlement_receipts[id]
        out["pve_kills"] = int(out["pve_kills"])+maxi(0,int(receipt.get("kills",0)))
        if str(receipt.get("outcome","")) == "win":
            out["pve_wins"] = int(out["pve_wins"])+1
            if str(id).begins_with("pve:v63_boss:"):
                out["boss_wins"] = int(out["boss_wins"])+1
    for id in state.sect.v2_pve_active_runs:
        if state.sect.v2_pve_settlement_receipts.has(id):
            continue
        var run: Dictionary = state.sect.v2_pve_active_runs[id]
        var population: Dictionary = run.get("camp_population",{})
        out["pve_kills"] = int(out["pve_kills"])+maxi(0,int(population.get("world_total_kills",0)))
    return out

func _gameplay_e2_goal_rows() -> Array:
    var p := _gameplay_e2_progress_snapshot()
    return [
        ["01  KHỞI LẬP","Có sáu đệ tử và một Đệ Tử Xá hoạt động.", "%d/6 đệ tử · %d nhà" % [p["disciples"],p["houses"]],int(p["disciples"]) >= 6 and int(p["houses"]) >= 1,"residence"],
        ["02  ĐẶT NỀN MÓNG","Hoàn thành sản xuất tại ba cơ sở.", "%d/3 cơ sở · %d lô" % [p["production_sites"],p["production_batches"]],int(p["production_sites"]) >= 3,"production"],
        ["03  TRUYỀN THỪA","Chọn nhánh cho sáu đệ tử, học kỹ năng chiến đấu.", "%d/6 chọn nhánh · %d/6 có kỹ năng" % [p["schools"],p["armed"]],int(p["schools"]) >= 6 and int(p["armed"]) >= 6,"school"],
        ["04  LỊCH LUYỆN","Hạ yêu thú trong thế giới săn hoặc thắng một trận PvE.", "%d yêu thú · %d trận thắng" % [p["pve_kills"],p["pve_wins"]],int(p["pve_kills"]) >= 1 or int(p["pve_wins"]) >= 1,"hunt"],
        ["05  HƯNG THỊNH","Đại Điện cấp 2 và có hai Đệ Tử Xá hoạt động.", "Đại Điện Lv%d · %d/2 nhà" % [p["hall"],p["houses"]],int(p["hall"]) >= 2 and int(p["houses"]) >= 2,"hall"],
        ["06  TIÊN ĐỒ","Có đệ tử đạt đại cảnh giới 2 ở cả hai hướng phát triển (có thể khác người).", "Tu Vi tầng %d/11 · Thể tầng %d/11" % [p["cultivation_floor"],p["body_floor"]],int(p["cultivation_floor"]) >= 11 and int(p["body_floor"]) >= 11,"cultivation"],
        ["07  THÁCH ĐẤU","Thắng một Boss có biên nhận kết thúc trận.", "%d trận Boss thắng" % p["boss_wins"],int(p["boss_wins"]) >= 1,"hunt"],
        ["08  ĐẠI TÔNG MÔN","Mở rộng tới 30 đệ tử và truyền thừa nâng cao.", "%d/30 đệ tử · %d có kỹ năng nâng cao" % [p["disciples"],p["advanced"]],int(p["disciples"]) >= 30 and int(p["advanced"]) >= 6,"hall"]
    ]

func _gameplay_e2_progress_screen() -> void:
    if state == null or popup_layer == null or _pve_hunt_overlay_is_open():
        return
    _clear_popup()
    _add_dim()
    var panel := Panel.new()
    panel.name = "OneGameProgression"
    panel.position = Vector2(46,80)
    panel.size = Vector2(1188,620)
    panel.z_index = 45
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    panel.add_theme_stylebox_override("panel",_art05_style(ART05_DEEP,ART05_GOLD,2,18))
    popup_layer.add_child(panel)
    var rows := _gameplay_e2_goal_rows()
    var completed := 0
    for row in rows:
        if bool(row[3]):
            completed += 1
    _art05_dock_label(panel,"TIẾN TRÌNH TÔNG MÔN   %d/%d" % [completed,rows.size()],Vector2(20,12),Vector2(850,35),25,ART05_GOLD)
    _art05_dock_label(panel,"Mục tiêu tự chọn · đọc trực tiếp Save hiện tại · không phát thưởng hoặc khóa chức năng.",Vector2(20,49),Vector2(1040,25),14,ART05_MUTE)
    var back := Button.new()
    back.name = "OneGameProgressBack"
    back.text = "Lộ trình"
    back.position = Vector2(1055,14)
    back.size = Vector2(112,36)
    back.pressed.connect(_art05_open_playbook)
    panel.add_child(back)
    var economy := EconomySystem.new()
    var cash := economy.daily_market_cashflow(state)
    var arrears := int(economy.unpaid_work_wages(state).get("total",0))
    var warehouse := WarehouseSystem.new()
    var finances := "Linh thạch %s  |  Thanh Thiết %s  |  Linh Mộc %s  |  Thu chi ghi nhận hôm nay %+d LT  |  Nợ lương %d LT" % [
        _compact_number(state.sect.spirit_stones),_compact_number(warehouse.quantity(state,&"thanh_thiet")),
        _compact_number(warehouse.quantity(state,&"linh_moc")),int(cash.get("net_recorded",0)),arrears]
    _art05_dock_label(panel,finances,Vector2(20,82),Vector2(1145,26),15,ART05_WHITE)
    for i in range(rows.size()):
        var item: Array = rows[i]
        var tile := Panel.new()
        tile.position = Vector2(20+(i%2)*577,119+floori(float(i)/2.0)*122)
        tile.size = Vector2(561,112)
        var done := bool(item[3])
        tile.add_theme_stylebox_override("panel",_art05_style(ART05_JADE,Color(0.42,0.65,0.46) if done else Color(0.32,0.49,0.42),1,12))
        panel.add_child(tile)
        _art05_dock_label(tile,str(item[0]),Vector2(12,7),Vector2(370,26),17,ART05_GOLD)
        _art05_dock_label(tile,"ĐẠT" if done else "ĐANG PHÁT TRIỂN",Vector2(397,9),Vector2(150,23),12,Color(0.66,0.92,0.69) if done else ART05_MUTE)
        _art05_dock_label(tile,str(item[1]),Vector2(12,34),Vector2(530,38),14,ART05_WHITE)
        _art05_dock_label(tile,str(item[2]),Vector2(12,77),Vector2(395,28),14,ART05_MUTE)
        var action := Button.new()
        action.name = "OneGameGoal_"+str(i)
        action.text = "QUẢN LÝ"
        action.position = Vector2(426,76)
        action.size = Vector2(122,28)
        action.pressed.connect(_art05_playbook_action.bind(str(item[4])))
        tile.add_child(action)

func _art05_open_playbook() -> void:
    if state == null or popup_layer == null or _pve_hunt_overlay_is_open():
        return
    _dismiss_facility_screens()
    if build_mode_active:
        _leave_build_mode(false)
    _close_building_operation_panel(true)
    _close_disciple_summary(true)
    _clear_popup()
    _add_dim()
    var snapshot := _gameplay_playbook_snapshot()
    var count := state.disciples.size()
    var panel := Panel.new()
    panel.name = "OneGamePlaybook"
    panel.position = Vector2(46,80)
    panel.size = Vector2(1188,620)
    panel.z_index = 45
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    panel.add_theme_stylebox_override("panel",_art05_style(FG_DEEP,FG_GOLD,2,18))
    popup_layer.add_child(panel)
    _art05_dock_label(panel,"LỘ TRÌNH TÔNG CHỦ",Vector2(20,12),Vector2(670,36),25,FG_GOLD)
    var next_step := "Phân công sản xuất, tu luyện và mở rộng tông môn."
    if count == 0:
        next_step = "Bắt đầu: tuyển đệ tử tại Dẫn Tiên Đài."
    elif int(snapshot["injured"]) > 0:
        next_step = "Có đệ tử bị thương. Kiểm tra Dược Phòng trước khi xuất chinh."
    elif int(snapshot["school"]) < count:
        next_step = "Chọn môn phái cho đệ tử chưa có truyền thừa."
    elif int(snapshot["employed"]) == 0:
        next_step = "Phân công người sản xuất để tạo nguồn vật tư."
    elif int(snapshot["ready"]) > 0:
        next_step = "Có đệ tử đủ điều kiện lịch luyện. Chọn bãi săn hoặc Boss."
    elif count >= state.sect.disciple_capacity:
        next_step = "Đã đạt giới hạn đệ tử. Kiểm tra Đại Điện và Đệ Tử Xá."
    else:
        next_step = "Đệ tử đang bận. Kiểm tra phân công hoặc chờ hoàn tất công việc."
    _art05_dock_label(panel,next_step,Vector2(20,51),Vector2(1130,25),15,FG_WHITE)
    var summary := "Đệ tử %d/%d  |  Chiêu mộ lệnh %d  |  Đủ điều kiện săn %d  |  Có nơi làm việc %d  |  Đang săn %d  |  Bị thương/gục %d" % [
        count,state.sect.disciple_capacity,state.sect.disciple_recruitment_tokens,int(snapshot["ready"]),
        int(snapshot["employed"]),int(snapshot["hunting"]),int(snapshot["injured"])]
    _art05_dock_label(panel,summary,Vector2(20,80),Vector2(1148,24),14,FG_MUTE)
    var close := Button.new()
    close.name = "OneGamePlaybookClose"
    close.text = "Đóng"
    close.position = Vector2(1072,14)
    close.size = Vector2(96,36)
    close.add_theme_color_override("font_color",FG_WHITE)
    close.add_theme_stylebox_override("normal",_art05_style(FG_JADE,FG_GOLD,1,8))
    close.pressed.connect(_clear_popup)
    panel.add_child(close)
    var goals := Button.new()
    goals.name = "OneGameProgressButton"
    goals.text = "TIẾN TRÌNH"
    goals.position = Vector2(901,14)
    goals.size = Vector2(155,36)
    var archive := Button.new()
    archive.name = "OneGameSectArchive"
    archive.text = "TÀNG KINH CÁC"
    archive.position = Vector2(704,14)
    archive.size = Vector2(181,36)
    archive.disabled = not state.sect.v63_learning_opt_in or not state.sect.v2_pve_active_runs.is_empty() or not state.sect.b3_hunt.is_empty()
    archive.tooltip_text = "Bật Truyền thừa và kết thúc PvE trước khi quản lý bí kíp."
    archive.pressed.connect(_gameplay_e3_open_archive)
    panel.add_child(archive)
    goals.pressed.connect(_gameplay_e2_progress_screen)
    panel.add_child(goals)
    IMPERIAL_UI02.skin_navigation(goals,false)
    IMPERIAL_UI02.skin_navigation(archive,false)
    var transmission_ready := V63HumanSkillCombatSystem.is_enabled(state,V63FeatureGates.persisted_preview_overrides(state)) and state.sect.v63_learning_opt_in
    var recommended: String = "production"
    if count == 0:
        recommended = "recruit"
    elif int(snapshot["injured"]) > 0:
        recommended = "medicine"
    elif int(snapshot["school"]) < count:
        recommended = "school"
    elif int(snapshot["employed"]) == 0:
        recommended = "production"
    elif int(snapshot["ready"]) > 0:
        recommended = "hunt"
    elif count >= state.sect.disciple_capacity:
        recommended = "residence"
    var cards := [
        ["DẪN TIÊN ĐÀI","Chiêu mộ và chọn ứng viên.","recruit"],
        ["ĐỆ TỬ XÁ","Nơi ở, sức chứa và sinh hoạt.","residence"],
        ["ĐẠI ĐIỆN","Giới hạn, quản trị và chính sách.","hall"],
        ["MÔN PHÁI","%d/%d đệ tử đã chọn nhánh." % [int(snapshot["school"]),count],"school"],
        ["TU LUYỆN","Công pháp, tu vi, đột phá.","cultivation"],
        ["RÈN THÂN ĐƯỜNG","Phân công rèn thân, luyện thể.","body"],
        ["DƯỢC PHÒNG","Theo dõi sức khỏe, hồi phục.","medicine"],
        ["LỊCH LUYỆN","%d người đủ điều kiện săn." % int(snapshot["ready"]),"hunt"],
        ["MỎ KHOÁNG","Phân công và khai thác khoáng.","production"],
        ["LINH LÂM","Thu hoạch linh mộc.","forest"],
        ["LINH ĐIỀN","Chọn cây, chăm sóc, thu hoạch.","field"],
        ["KHO TÔNG MÔN","Xem vật tư và trang bị.","warehouse"],
        ["LUYỆN ĐAN","Chuyển nguyên liệu thành đan.","craft"],
        ["LUYỆN KHÍ","Chế tạo và quản lý trang bị.","forge"],
        ["CỔNG TÔNG MÔN","Mở điều phối xuất chinh.","gate"],
        ["TRUYỀN THỪA","Đã bật · chọn môn phái và học." if transmission_ready else "Bật chế độ học nâng cao tự chọn.","transmission"]
    ]
    var glyphs := ["facilities/recruitment_altar","facilities/disciple_residence","facilities/main_hall","resources/sword","facilities/cultivation_altar","facilities/body_training","facilities/medicine_hall","facilities/pve","facilities/mine","facilities/forest","facilities/field","facilities/warehouse","facilities/alchemy","facilities/forge","facilities/sect_gate","resources/manual"]
    for i in range(cards.size()):
        var item: Array = cards[i]
        var action := str(item[2])
        var tile := Panel.new()
        tile.position = Vector2(20+(i%4)*290,113+floori(float(i)/4.0)*123)
        tile.size = Vector2(278,112)
        var priority: bool = action == recommended
        var tile_style := _art05_style(Color("254b40") if priority else Color("173631"),FG_GOLD if priority else Color("58796e"),2 if priority else 1,8)
        tile_style.shadow_size = 0
        tile.add_theme_stylebox_override("panel",tile_style)
        panel.add_child(tile)
        var glyph := TextureRect.new()
        glyph.texture = IMPERIAL_UI02.texture(str(glyphs[i]))
        if glyph.texture == null:
            glyph.texture = IMPERIAL_UI02.texture("resources/manual")
        glyph.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        glyph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        glyph.position = Vector2(9,11)
        glyph.size = Vector2(48,48)
        glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
        tile.add_child(glyph)
        _art05_dock_label(tile,str(item[0]),Vector2(64,8),Vector2(205,25),15,FG_GOLD)
        var hint := str(item[1])
        var recruit_first := count == 0 and action in ["school","cultivation","hunt"]
        if recruit_first:
            hint = "Cần chiêu mộ đệ tử trước."
        elif action == "school" and snapshot["candidate"] == &"":
            hint = "Chưa có đệ tử khỏe tại tông môn."
        _art05_dock_label(tile,hint,Vector2(64,34),Vector2(203,38),12,FG_WHITE)
        tile.tooltip_text = hint
        var button := Button.new()
        button.name = "OneGamePlaybook_"+action
        button.text = "TUYỂN TRƯỚC" if recruit_first else "MỞ"
        if action == "hunt" and int(snapshot["hunting"]) > 0:
            button.text = "TIẾP TỤC"
        if action == "transmission" and not transmission_ready:
            button.text = "BẬT"
        button.position = Vector2(145,74)
        button.size = Vector2(121,32)
        button.tooltip_text = hint
        button.add_theme_color_override("font_color",FG_DEEP if priority else FG_WHITE)
        button.add_theme_stylebox_override("normal",_art05_style(FG_GOLD if priority else Color("26483d"),FG_GOLD if priority else Color("6e8b7e"),1,6))
        button.pressed.connect(_art05_playbook_action.bind("recruit" if recruit_first else action))
        tile.add_child(button)
    if gp1_guide_panel != null:
        gp1_guide_panel.visible = false
    _art05_refresh_sect_master_dock()

func _gameplay_e3_open_archive() -> void:
    if state == null or not state.sect.v63_learning_opt_in or not state.sect.v2_pve_active_runs.is_empty() or not state.sect.b3_hunt.is_empty():
        return
    if runtime_session == null or runtime_session.owner == null or runtime_session.owner.runtime_write_blocked:
        return
    var packed := load("res://scenes/p2/p2_3_techniques.tscn") as PackedScene
    if packed == null:
        return
    _clear_popup()
    _add_dim()
    var screen := packed.instantiate() as Control
    if screen == null:
        return
    var overrides := _current_v63_preview_overrides()
    screen.set("initial_state_override",state)
    screen.set("external_scheduler_mode",true)
    screen.set("archive_preview_overrides",overrides)
    screen.set("learning_preview_overrides",overrides)
    screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screen.z_index = 50
    screen.connect("close_requested",Callable(self,"_gameplay_e3_close_archive"))
    popup_layer.add_child(screen)

func _gameplay_e3_close_archive() -> void:
    _clear_popup()
    _autosave_runtime()
    _art05_open_playbook()

func _art05_playbook_action(action: String) -> void:
    if state == null:
        return
    if action == "transmission":
        if V63HumanSkillCombatSystem.is_enabled(state,V63FeatureGates.persisted_preview_overrides(state)) and state.sect.v63_learning_opt_in:
            _art05_playbook_action("school")
            return
        var button := popup_layer.find_child("OneGamePlaybook_transmission",true,false) as Button
        if button == null or button.disabled:
            return
        if runtime_session == null or runtime_session.owner == null or runtime_session.owner.runtime_write_blocked:
            button.text = "CHƯA SẴN SÀNG"
            return
        if not state.sect.v2_pve_active_runs.is_empty() or not state.sect.b3_hunt.is_empty():
            button.text = "DỪNG SĂN TRƯỚC"
            return
        button.disabled = true
        button.text = "ĐANG LƯU"
        var enabled := await _set_v63_preview_gate(true,true,true)
        if enabled:
            _art05_open_playbook()
        elif is_instance_valid(button):
            button.disabled = false
            button.text = "THỬ LẠI"
        return
    _clear_popup()
    var snapshot := _gameplay_playbook_snapshot()
    var target_id: StringName = snapshot["candidate"]
    if state.disciples.is_empty() and action in ["school","cultivation","hunt"]:
        _open_player_building(SectMapPresentation.DEST_GUIDANCE)
        return
    match action:
        "recruit":
            _open_player_building(SectMapPresentation.DEST_GUIDANCE)
        "residence":
            _open_player_building(SectMapPresentation.DEST_RESIDENCE)
        "hall":
            _open_player_building(SectMapPresentation.DEST_MAIN_HALL)
        "school":
            var unassigned: StringName = snapshot["unassigned"]
            if unassigned != &"":
                target_id = unassigned
            if target_id != &"":
                _aschar_open_school_skills(target_id)
            else:
                _open_player_building(SectMapPresentation.DEST_RESIDENCE)
        "production":
            _open_building(SectMapPresentation.DEST_MINE)
        "forest":
            _open_building(SectMapPresentation.DEST_LINH_FOREST)
        "field":
            _open_building(SectMapPresentation.DEST_SPIRIT_FIELD)
        "cultivation":
            if target_id != &"":
                _open_disciple_deep_screen(target_id,"Công pháp")
            else:
                _open_building(SectMapPresentation.DEST_CULTIVATION)
        "body":
            _open_building(SectMapPresentation.DEST_BODY_TRAINING)
        "medicine":
            _open_building(SectMapPresentation.DEST_MEDICINE)
        "hunt":
            _open_pve_party_picker()
        "craft":
            _open_building(SectMapPresentation.DEST_ALCHEMY_HALL)
        "forge":
            _open_building(SectMapPresentation.DEST_FORGE)
        "warehouse":
            _open_building(SectMapPresentation.DEST_WAREHOUSE)
        "gate":
            _open_building(SectMapPresentation.DEST_GATE)

func _r2_operation_caption(node_name: String, caption: String, at: Vector2, dimensions: Vector2) -> void:
    var label := building_operation_panel.get_node_or_null(node_name) as Label
    if label == null:
        label = Label.new()
        label.name = node_name
        label.mouse_filter = Control.MOUSE_FILTER_IGNORE
        building_operation_panel.add_child(label)
    label.text = caption
    label.position = at
    label.size = dimensions
    label.add_theme_font_size_override("font_size",13)
    label.add_theme_color_override("font_color",ART05_GOLD)
    label.z_index = 2

func _r2_skin_party_picker() -> void:
    if pve_party_picker_panel == null:
        return
    pve_party_picker_panel.add_theme_stylebox_override("panel",_art05_style(Color("102c2a"),FG_GOLD,2,10))
    for node in pve_party_picker_panel.get_children():
        if node is Label:
            var label := node as Label
            label.add_theme_color_override("font_color",FG_GOLD if label.text.begins_with("CHỌN ĐỘI") else FG_WHITE)
            if label.text.begins_with("Đi săn tự do:"):
                label.text = "Săn tự do 1–30 · Săn theo vùng tối đa 6 · Boss: xem điều kiện đội hình."
        elif node is Button:
            var button := node as Button
            var primary := button == pve_party_picker_start
            var icon_key: String = str({"PvePartyPickerStart":"facilities/pve","PvePartyPickerBossStart":"resources/sword","PvePartyPickerHistory":"resources/manual","PvePartyPickerLatestResult":"resources/cargo"}.get(str(button.name),""))
            if not icon_key.is_empty():
                _fg05_raster_button(button,icon_key,22)
            button.add_theme_color_override("font_color",FG_DEEP if primary else FG_WHITE)
            button.add_theme_color_override("font_disabled_color",FG_MUTE)
            button.clip_text = true
            button.add_theme_stylebox_override("normal",_art05_style(FG_GOLD if primary else FG_JADE,FG_GOLD if primary else Color("658479"),1,6))
            button.add_theme_stylebox_override("hover",_art05_style(Color(0.23,0.43,0.35),FG_GOLD,2,9))
            button.add_theme_stylebox_override("disabled",_art05_style(Color(0.055,0.14,0.15,0.98),Color(0.34,0.38,0.31,0.8),1,9))
    if pve_party_picker_feedback != null:
        pve_party_picker_feedback.add_theme_color_override("font_color",Color(1.0,0.68,0.43))

# Existing eligibility and toggled commands remain in the base picker.
func _populate_pve_party_picker() -> void:
    super._populate_pve_party_picker()
    if state == null or pve_party_picker_list == null:
        return
    if pve_party_picker_reasons != null:
        pve_party_picker_reasons.text = pve_party_picker_reasons.text.replace("Boss chỉ nhận đúng 6.","Boss: xem điều kiện đội hình.")
    for raw_id in pve_party_picker_checks:
        var check := pve_party_picker_checks[raw_id] as CheckBox
        if check == null:
            continue
        check.custom_minimum_size = Vector2(216,74)
        check.clip_text = true
        check.clip_contents = true
        check.add_theme_font_size_override("font_size",13)
        for key in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color"]:
            check.add_theme_color_override(key,FG_WHITE)
        check.add_theme_stylebox_override("normal",_art05_style(FG_JADE,Color("53766a"),1,7))
        check.add_theme_stylebox_override("hover",_art05_style(FG_JADE.lightened(0.12),FG_GOLD,1,7))
        check.add_theme_stylebox_override("pressed",_art05_style(Color("315b47"),FG_GOLD,2,7))
        check.add_theme_stylebox_override("hover_pressed",_art05_style(Color("315b47"),FG_GOLD,2,7))
        var actor: DiscipleState = state.disciples.get(StringName(str(raw_id)))
        if actor != null:
            check.icon = _disciple_visual_portrait_texture(actor)
            check.expand_icon = true
            check.add_theme_constant_override("icon_max_width",44)
            var hp := ProgressBar.new()
            hp.name = "FG07PartyHP"
            hp.mouse_filter = Control.MOUSE_FILTER_IGNORE
            hp.show_percentage = false
            hp.max_value = maxf(1.0,actor.max_hp)
            hp.value = clampf(actor.hp,0.0,hp.max_value)
            var bg := _art05_style(Color("132622"),Color.TRANSPARENT,0,2)
            var fill := _art05_style(Color("70bd7d") if hp.value/hp.max_value >= 0.72 else Color("d6ad65"),Color.TRANSPARENT,0,2)
            for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
                bg.set_content_margin(side,0)
                fill.set_content_margin(side,0)
            bg.shadow_size = 0
            fill.shadow_size = 0
            hp.add_theme_stylebox_override("background",bg)
            hp.add_theme_stylebox_override("fill",fill)
            check.add_child(hp)
            hp.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
            hp.offset_left = 10
            hp.offset_right = -10
            hp.offset_top = -9
            hp.offset_bottom = -4
    if _alchemy_review_direction() == "neo":
        _neo_fit_party_picker()

# Join-one is a distinct existing mode. Boss/new-world/history controls
# are not applicable there; full picker and its history are restored intact.
func _neo_fit_party_picker() -> void:
    var panel := pve_party_picker_panel
    if panel == null:
        return
    var scroll := panel.get_node_or_null("PvePartyEligibleListScroll") as ScrollContainer
    if scroll == null:
        return
    if not pve_party_picker_join_mode:
        if not panel.has_meta("neo_join_layout"):
            return
        panel.remove_meta("neo_join_layout")
        panel.position = Vector2(80,45)
        panel.size = Vector2(1120,630)
        pve_party_picker_list.columns = 3
        for node in panel.get_children():
            if node is Control and node.has_meta("neo_join_rect"):
                var rect: Rect2 = node.get_meta("neo_join_rect")
                node.position = rect.position
                node.size = rect.size
                node.remove_meta("neo_join_rect")
            if node is Control and node.has_meta("neo_join_visible"):
                node.visible = bool(node.get_meta("neo_join_visible"))
                node.remove_meta("neo_join_visible")
            if node is Label and node.has_meta("neo_join_text"):
                node.text = str(node.get_meta("neo_join_text"))
                node.remove_meta("neo_join_text")
        return
    panel.set_meta("neo_join_layout",true)
    var hidden_names := ["R24RegionPicker","PvePartyPickerBossBriefing","PvePartyPickerBossSelector","PvePartyPickerBossStart","PveExternalVfxStatus"]
    for node in panel.get_children():
        if not node is Control:
            continue
        var control := node as Control
        if not control.has_meta("neo_join_rect"):
            control.set_meta("neo_join_rect",Rect2(control.position,control.size))
        if str(control.name) in hidden_names:
            if not control.has_meta("neo_join_visible"):
                control.set_meta("neo_join_visible",control.visible)
            control.hide()
        if control is Label:
            var label := control as Label
            if label.text.begins_with("CHỌN ĐỘI") or label.has_meta("neo_join_text") and label.name != "PvePartyEligibilityReasons":
                if not label.has_meta("neo_join_text"):
                    label.set_meta("neo_join_text",label.text)
                label.text = "THÊM ĐỆ TỬ VÀO BÃI SĂN" if label.position.y < 40.0 else "Chọn một đệ tử khỏe, rảnh."
                label.size.x = 620.0
            elif label.text.begins_with("Săn tự do 1–30"):
                label.set_meta("neo_join_text",label.text)
                label.text = "Chọn một đệ tử khỏe, rảnh."
                label.size.x = 620.0
    pve_party_picker_count.size.x = 620.0
    pve_party_picker_list.columns = 2
    for check in pve_party_picker_checks.values():
        if check is CheckBox:
            check.custom_minimum_size.x = 286.0
    scroll.position = Vector2(24,134)
    var list_height := clampf(float(ceili(float(pve_party_picker_checks.size())/2.0))*78.0,78.0,260.0)
    scroll.size = Vector2(632,list_height)
    pve_party_picker_reasons.position = Vector2(24,scroll.position.y+list_height+8.0)
    pve_party_picker_reasons.size.x = 632.0
    pve_party_picker_reasons.size.y = maxf(50.0,_neo_label_height(pve_party_picker_reasons,50.0))
    pve_party_picker_feedback.position = Vector2(24,pve_party_picker_reasons.position.y+pve_party_picker_reasons.size.y+4.0)
    pve_party_picker_feedback.size = Vector2(632,42)
    pve_party_picker_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var footer_y := pve_party_picker_feedback.position.y+46.0
    var cancel := panel.get_node_or_null("PvePartyPickerCancel") as Button
    if cancel != null:
        cancel.position = Vector2(360,footer_y)
    pve_party_picker_start.position = Vector2(490,footer_y)
    panel.size = Vector2(680,footer_y+50.0)
    panel.position = (Vector2(1280,720)-panel.size)*0.5

func _refresh_pve_result_history() -> void:
    super._refresh_pve_result_history()
    if pve_party_picker_history_list == null:
        return
    var empty := pve_party_picker_history_list.get_node_or_null("PveHistoryEmpty") as Label
    if empty != null:
        var space := Control.new()
        space.custom_minimum_size.y = 82
        space.mouse_filter = Control.MOUSE_FILTER_IGNORE
        pve_party_picker_history_list.add_child(space)
        pve_party_picker_history_list.move_child(space,0)
        var icon := TextureRect.new()
        icon.name = "FGHistoryEmptyGlyph"
        icon.texture = IMPERIAL_UI02.texture("resources/manual")
        icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        icon.custom_minimum_size = Vector2(82,82)
        icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
        pve_party_picker_history_list.add_child(icon)
        pve_party_picker_history_list.move_child(icon,1)
        empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        empty.add_theme_font_size_override("font_size",17)
        empty.add_theme_color_override("font_color",FG_WHITE)
        return
    for child in pve_party_picker_history_list.get_children():
        if child is Button:
            var button := child as Button
            button.icon = IMPERIAL_UI02.texture("facilities/pve")
            button.expand_icon = true
            button.add_theme_constant_override("icon_max_width",30)
            button.add_theme_font_size_override("font_size",15)
            button.custom_minimum_size.y = 46
            button.add_theme_stylebox_override("normal",_art05_style(FG_JADE,Color("63806d"),1,7))
            button.add_theme_stylebox_override("hover",_art05_style(Color("416757"),FG_GOLD,1,7))
