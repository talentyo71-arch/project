extends Node3D

const MAP_SIZE = 540.0
const OCEAN_LOBBY_ORIGIN := Vector3(0.0, -0.6, -780.0)
const TERRAIN_RES = 128
const PROFILE_CFG_PATH = "user://oxide_profile_v1.cfg"
const PROP_CULL_DIST = 135.0
const BOT_ACTIVE_DIST = 115.0

const FOUND_SIZE = 4.0
const FOUND_THICK = 0.4
const WALL_HEIGHT = 3.0
const WALL_THICK = 0.28

const MODEL_DIRS = ["res://модель/", "res://models/"]
const SFX_DIRS = ["res://модель/", "res://assets/sfx/", "res://sfx/"]

const GLB_NAMES = {
	"ak47": "ak47.glb",
	"mp5": "mp5.glb",
	"smg": "smg.glb",
	"revolver": "revolver.glb",
	"pistol": "pistol.glb",
	"rifle": "rifle.glb",
	"shotgun": "shotgun.glb",
	"c4": "c4.glb",
	"bow": "bow.glb",
	"spear": "spear.glb",
	"hatchet": "hatchet.glb",
	"pickaxe": "pickaxe.glb",
	"medkit": "medkit.glb",
	"bandage": "bandage.glb",
	"sleeping_bag": "sleeping_bag.glb",
	"furnace": "furnace.glb",
	"crate": "crate.glb",
	"barrel": "barrel.glb",
	"workbench_l1": "workbench_l1.glb",
	"workbench_l2": "workbench_l2.glb",
	"workbench_l3": "workbench_l3.glb"
}

const SFX_KEYS = [
	"ak_shot", "mp5_shot", "pistol_shot", "revolver_shot", "rifle_shot", "shotgun_shot", "smg_shot", "bow_shot",
	"hitmarker_body", "hitmarker_head", "hit_rock", "hit_wood", "hit_flesh",
	"reload", "draw", "jump", "step", "place", "craft", "heal", "bandage",
	"bot_shot", "bot_down", "player_hurt", "c4_boom"
]

const SERVERS = [
	{ "name": "DEAD REEF VANILLA #1", "online": "94/100", "ping": "18ms", "mode": "VANILLA", "region": "EU", "wipe": "14.12", "tag": "OFFICIAL" },
	{ "name": "OXIDE ISLAND X2", "online": "87/100", "ping": "24ms", "mode": "MODDED X2", "region": "EU", "wipe": "16.12", "tag": "POP" },
	{ "name": "HARDCORE CLANS", "online": "98/100", "ping": "39ms", "mode": "HARDCORE", "region": "RU", "wipe": "12.12", "tag": "RAID" },
	{ "name": "REEF SOLO/DUO X3", "online": "62/100", "ping": "29ms", "mode": "MODDED X3", "region": "EU", "wipe": "17.12", "tag": "NEW" }
]

const BUILD_TIERS = [
	{ "id": "wood", "name": "Дерево", "res_id": "wood", "mult": 1.0, "color": Color(0.56, 0.34, 0.16) },
	{ "id": "stone", "name": "Камень", "res_id": "stone", "mult": 1.5, "color": Color(0.52, 0.54, 0.57) },
	{ "id": "metal", "name": "Металл", "res_id": "metal_ingot", "mult": 2.0, "color": Color(0.32, 0.36, 0.42) },
	{ "id": "hqm", "name": "МВК", "res_id": "metal_ore", "mult": 2.6, "color": Color(0.18, 0.22, 0.28) }
]

const MENU_SKINS = [
	{
		"id": "reef_stalker",
		"name": "REEF STALKER",
		"price": 0,
		"suit": Color(0.15, 0.18, 0.15),
		"armor": Color(0.10, 0.11, 0.13),
		"visor": Color(0.96, 0.42, 0.14),
		"pouch": Color(0.28, 0.22, 0.14),
		"accent": Color(0.95, 0.55, 0.18)
	},
	{
		"id": "crimson_tide",
		"name": "CRIMSON TIDE",
		"price": 200,
		"suit": Color(0.14, 0.13, 0.16),
		"armor": Color(0.24, 0.08, 0.08),
		"visor": Color(1.0, 0.24, 0.16),
		"pouch": Color(0.45, 0.12, 0.10),
		"accent": Color(1.0, 0.30, 0.18)
	},
	{
		"id": "cobalt_wraith",
		"name": "COBALT WRAITH",
		"price": 350,
		"suit": Color(0.10, 0.14, 0.20),
		"armor": Color(0.14, 0.28, 0.46),
		"visor": Color(0.25, 0.82, 1.0),
		"pouch": Color(0.18, 0.34, 0.48),
		"accent": Color(0.25, 0.82, 1.0)
	},
	{
		"id": "gold_warden",
		"name": "GOLD WARDEN",
		"price": 500,
		"suit": Color(0.15, 0.14, 0.11),
		"armor": Color(0.58, 0.42, 0.12),
		"visor": Color(1.0, 0.80, 0.22),
		"pouch": Color(0.36, 0.26, 0.10),
		"accent": Color(1.0, 0.78, 0.20)
	}
]

var selected_menu_skin_id: String = "reef_stalker"
var unlocked_menu_skins: Array = ["reef_stalker"]
var _reef_shop_panel: Panel
var _reef_options_panel: Panel
var _reef_inventory_panel: Panel
var _reef_server_select_panel: Panel
var _reef_srv_filter_mode: String = "ALL"
var _reef_srv_search_text: String = ""
var _reef_srv_fav_name: String = "DEAD REEF VANILLA #1"
var _reef_srv_selected_idx: int = 0

var _reef_hero_detail_node: Node3D
var _reef_backdrop_root: Node3D
var _reef_scene_boat_group: Node3D
var _reef_scene_rig_group: Node3D
var _reef_scene_rappel_bots: Array = []
var _reef_scene_port_cargo_group: Node3D
var _reef_scene_muzzle_flash: MeshInstance3D
var _reef_scene_lighthouse_group: Node3D
var _reef_scene_recycler_group: Node3D
var _reef_scene_bone_hero: Node3D
var _reef_scene_bow_grp: Node3D
var _reef_scene_bow_string: MeshInstance3D
var _reef_scene_bow_arrow: Node3D
var _reef_scene_lighthouse_beam: Node3D
var _reef_scene_rec_wheel: Node3D
var _reef_scene_patrol_tank: Node3D
var _world_sphere_tank: Node3D
var _reef_scene_boat_prop: Node3D
var _reef_btn_editor_panel: Panel
var _reef_btn_editor_selected: String = "ADS"
var _reef_custom_btn_offsets: Dictionary = {}
var _reef_custom_btn_scales: Dictionary = {}
var _reef_weapon_slots: Dictionary = {}
var _reef_weapon_slots_panel: Panel
var _rpg_reload_rocket: Node3D
var _rpg_reload_hand: Node3D
var _heal_forearm_node: Node3D
var _heal_bandage_wrap: Node3D
var _heal_syringe_node: Node3D
var _copter_flight_pad: Panel
var _copter_thr_up: bool = false
var _copter_thr_dn: bool = false
var _copter_mv_fwd: bool = false
var _copter_mv_back: bool = false
var _copter_turn_l: bool = false
var _copter_turn_r: bool = false
var _reef_backpack_tier: int = 0
var _reef_clothing_slots: Dictionary = { "head": "none", "torso": "none", "legs": "none" }
var _reef_gear_panel: Panel
var _reef_hqm_set_equipped: bool = false
var _reef_bg_timer: float = 0.0
var _reef_bg_scene_idx: int = 0
var _reef_bg_fade_rect: ColorRect
var _reef_settings_tab: String = "audio"
var _reef_view_dist_mode: int = 1 # 0 = Близкая, 1 = Средняя, 2 = Дальняя
var _reef_shadow_mode: int = 1 # 0 = Нет, 1 = Пятно, 2 = Полные
var _reef_vol_master: float = 100.0
var _reef_vol_combat: float = 100.0
var _reef_vol_env: float = 100.0
var _reef_vol_ui: float = 100.0
var _reef_vol_voice: float = 100.0


const BUILD_PIECES_DATA = [
	{ "id": "foundation", "name": "Фундамент", "cat": "floor", "icon": "🧱", "base_cost": 50, "hp": 500, "size": Vector3(4.0, 0.4, 4.0), "y_off": 0.2, "requires_craft": false },
	{ "id": "floor", "name": "Пол", "cat": "floor", "icon": "⬜", "base_cost": 40, "hp": 320, "size": Vector3(4.0, 0.28, 4.0), "y_off": 3.34, "requires_craft": false },
	{ "id": "wall", "name": "Стена", "cat": "floor", "icon": "🧱", "base_cost": 40, "hp": 350, "size": Vector3(4.0, 3.0, 0.28), "y_off": 1.7, "requires_craft": false },
	{ "id": "doorway", "name": "Проём", "cat": "floor", "icon": "🚪", "base_cost": 35, "hp": 300, "size": Vector3(4.0, 3.0, 0.28), "y_off": 1.7, "requires_craft": false },
	{ "id": "roof", "name": "Крыша", "cat": "roof", "icon": "⛺", "base_cost": 45, "hp": 320, "size": Vector3(4.0, 0.28, 4.4), "y_off": 4.2, "requires_craft": false },
	{ "id": "stairs", "name": "Лестница", "cat": "stairs", "icon": "🪜", "base_cost": 45, "hp": 280, "size": Vector3(3.4, 0.28, 4.0), "y_off": 1.7, "requires_craft": false },
	{ "id": "sleeping_bag", "name": "Спальник", "cat": "interior", "icon": "🛏️", "base_cost": 30, "hp": 120, "size": Vector3(1.1, 0.25, 2.1), "y_off": 0.0, "requires_craft": true, "craft_id": "item_sleeping_bag" },
	{ "id": "furnace", "name": "Печь", "cat": "interior", "icon": "🔥", "base_cost": 60, "hp": 400, "size": Vector3(1.3, 1.8, 1.3), "y_off": 0.0, "requires_craft": true, "craft_id": "item_furnace" },
	{ "id": "crate", "name": "Ящик", "cat": "interior", "icon": "📦", "base_cost": 35, "hp": 250, "size": Vector3(1.3, 0.85, 0.9), "y_off": 0.0, "requires_craft": true, "craft_id": "item_crate" },
	{ "id": "workbench_l1", "name": "Верстак 1", "cat": "interior", "icon": "🛠️", "base_cost": 75, "hp": 450, "size": Vector3(1.5, 1.05, 1.0), "y_off": 0.0, "requires_craft": true, "craft_id": "item_workbench_l1" },
	{ "id": "workbench_l2", "name": "Верстак 2", "cat": "interior", "icon": "⚙️", "base_cost": 150, "hp": 550, "size": Vector3(1.6, 1.25, 1.05), "y_off": 0.0, "requires_craft": true, "craft_id": "item_workbench_l2" },
	{ "id": "workbench_l3", "name": "Верстак 3", "cat": "interior", "icon": "🔩", "base_cost": 250, "hp": 650, "size": Vector3(1.7, 1.45, 1.1), "y_off": 0.0, "requires_craft": true, "craft_id": "item_workbench_l3" }
]
var _reef_lobby_hud_panel: Panel = null
var _reef_srv_rebuild_list: Callable = Callable()
var _reef_scene_lock: bool = false
var _reef_dbg_hud_lbl: Label = null
var _reef_dbg_lock_btn: Button = null
var _reef_fps_smooth: float = 60.0
var _reef_lobby_music_fade_out: bool = false
var _reef_prelobby_active: bool = false
var _reef_prelobby_timer: float = 0.0
var _reef_prelobby_duration: float = 4.2
var _reef_prelobby_done: bool = false
var _reef_cutscene_skip_btn: Button = null
var _reef_cutscene_sfx_player: AudioStreamPlayer = null
var _reef_cutscene_stage_sfx_played: int = -1
var _reef_cam_tilt: float = 0.0
var _reef_cam_shake: float = 0.0
var _reef_look_ahead_prev: Vector3 = Vector3.ZERO


var _reef_lobby_scene_lbl: Label = null

func _reef_build_lobby_hud() -> void:
	if not is_instance_valid(menu_layer):
		return
	if is_instance_valid(_reef_lobby_hud_panel):
		_reef_lobby_hud_panel.queue_free()
		_reef_lobby_hud_panel = null

	var p := Panel.new()
	p.name = "ReefLobbyRustHud"
	p.position = Vector2(22, 180)
	p.size = Vector2(258, 252)
	p.z_index = 40
	p.add_theme_stylebox_override("panel", _make_rust_box(Color(0.06, 0.07, 0.09, 0.84), Color(0.88, 0.34, 0.12, 0.85), 4))
	menu_layer.add_child(p)
	_reef_lobby_hud_panel = p

	var bar := ColorRect.new()
	bar.position = Vector2(0, 0)
	bar.size = Vector2(5, 252)
	bar.color = Color(0.95, 0.38, 0.12, 1.0)
	p.add_child(bar)

	var title := Label.new()
	title.text = "DEAD REEF"
	title.position = Vector2(16, 12)
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(1.0, 0.96, 0.90))
	p.add_child(title)

	var fav_name := _reef_srv_fav_name if _reef_srv_fav_name != "" else "DEAD REEF VANILLA #1"
	var sub := Label.new()
	sub.text = "Избранный: %s" % fav_name
	sub.position = Vector2(16, 38)
	sub.size = Vector2(230, 28)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", Color(0.76, 0.80, 0.86))
	p.add_child(sub)

	var play_btn := Button.new()
	play_btn.position = Vector2(16, 72)
	play_btn.size = Vector2(226, 40)
	play_btn.text = "БЫСТРЫЙ ВХОД"
	play_btn.add_theme_font_size_override("font_size", 12)
	play_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.42, 0.66, 0.16, 0.98), Color(0.78, 0.96, 0.44, 0.95), 3))
	play_btn.pressed.connect(func():
		_start_join_cutscene(fav_name)
	)
	p.add_child(play_btn)

	var srv_btn := Button.new()
	srv_btn.position = Vector2(16, 120)
	srv_btn.size = Vector2(226, 34)
	srv_btn.text = "СПИСОК СЕРВЕРОВ"
	srv_btn.add_theme_font_size_override("font_size", 11)
	srv_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.88, 0.34, 0.12, 0.95), Color(1.0, 0.72, 0.34, 0.90), 3))
	srv_btn.pressed.connect(func():
		_open_reef_server_select_panel()
	)
	p.add_child(srv_btn)

	var scene_names := ["НЕФТЕВЫШКА", "КАРГО", "МАЯК", "СФЕРА + ТАНК"]
	var cur_s := clampi(_reef_bg_scene_idx, 0, scene_names.size() - 1)
	var scene_btn := Button.new()
	scene_btn.position = Vector2(16, 162)
	scene_btn.size = Vector2(226, 32)
	scene_btn.text = "СЦЕНА: %s ▸" % scene_names[cur_s]
	scene_btn.add_theme_font_size_override("font_size", 10)
	scene_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.14, 0.16, 0.20, 0.94), Color(0.45, 0.50, 0.58, 0.75), 3))
	scene_btn.pressed.connect(func():
		_reef_bg_scene_idx = (_reef_bg_scene_idx + 1) % 4
		_reef_lobby_cutscene_timer = 0.0
		_reef_build_lobby_hud()
	)
	p.add_child(scene_btn)

	var gfx_btn := Button.new()
	gfx_btn.position = Vector2(16, 202)
	gfx_btn.size = Vector2(226, 32)
	gfx_btn.text = "ГРАФИКА / FPS"
	gfx_btn.add_theme_font_size_override("font_size", 10)
	gfx_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.14, 0.16, 0.20, 0.94), Color(0.45, 0.50, 0.58, 0.75), 3))
	gfx_btn.pressed.connect(func():
		if has_method("_open_reef_options_panel"):
			call("_open_reef_options_panel")
	)
	p.add_child(gfx_btn)


const CRAFT_RECIPES = [
	{ "cat": "weapons", "id": "revolver", "icon": "🔫", "name": "Револьвер", "type": "gun", "auto": false, "rate": 0.28, "power": 42, "recoil": 0.13, "ammo": 6, "mag_size": 6, "cost_metal": 50, "cost_scrap": 15, "wb": 1, "time": "2с" },
	{ "cat": "weapons", "id": "pistol", "icon": "🔫", "name": "P250", "type": "gun", "auto": false, "rate": 0.17, "power": 36, "recoil": 0.10, "ammo": 10, "mag_size": 10, "cost_metal": 70, "cost_scrap": 25, "wb": 1, "time": "3с" },
	{ "cat": "weapons", "id": "mp5", "icon": "🧨", "name": "MP5", "type": "gun", "auto": true, "rate": 0.095, "power": 30, "recoil": 0.08, "ammo": 30, "mag_size": 30, "cost_metal": 105, "cost_scrap": 50, "wb": 2, "time": "4с" },
	{ "cat": "weapons", "id": "rifle", "icon": "🎯", "name": "SAR", "type": "gun", "auto": false, "rate": 0.25, "power": 64, "recoil": 0.16, "ammo": 16, "mag_size": 16, "cost_metal": 135, "cost_scrap": 70, "wb": 2, "time": "5с" },
	{ "cat": "weapons", "id": "shotgun", "icon": "💥", "name": "Дробовик", "type": "gun", "auto": false, "rate": 0.72, "power": 78, "recoil": 0.22, "ammo": 6, "mag_size": 6, "cost_metal": 90, "cost_scrap": 35, "wb": 1, "time": "3с" },
	{ "cat": "weapons", "id": "ak47", "icon": "⚔️", "name": "AK-47", "type": "gun", "auto": true, "rate": 0.13, "power": 46, "recoil": 0.15, "ammo": 30, "mag_size": 30, "cost_metal": 175, "cost_scrap": 85, "wb": 3, "time": "6с" },
	{ "cat": "weapons", "id": "c4", "icon": "💣", "name": "C4 Взрывчатка", "type": "raid_c4", "rate": 0.65, "raid_dmg": 550, "recoil": 0.10, "cost_sulfur": 60, "cost_metal": 40, "wb": 2, "time": "4с" },
	{ "cat": "meds", "id": "medkit", "icon": "💉", "name": "Шприц", "type": "med", "heal": 45, "cost_metal": 35, "cost_scrap": 10, "wb": 1, "time": "2с" },
	{ "cat": "meds", "id": "bandage", "icon": "🩹", "name": "Бинт", "type": "bandage", "heal": 22, "cost_wood": 35, "cost_metal": 0, "cost_scrap": 0, "wb": 1, "time": "1с" },
	{ "cat": "res", "id": "gunpowder", "icon": "🧪", "name": "Порох x20", "type": "res", "give_id": "gunpowder", "give_name": "Порох", "give_cnt": 20, "cost_sulfur": 20, "cost_wood": 20, "wb": 1, "time": "2с" },
	{ "cat": "res", "id": "metal_ingot", "icon": "🪙", "name": "Металл x15", "type": "res", "give_id": "metal_ingot", "give_name": "Металл", "give_cnt": 15, "cost_ore": 15, "cost_wood": 25, "wb": 1, "time": "2с" },
	{ "cat": "res", "id": "craft_556", "icon": "🔸", "name": "5.56 Патр. x30", "type": "res", "give_id": "ammo_556", "give_name": "5.56 Патр.", "give_cnt": 30, "cost_metal": 15, "cost_sulfur": 15, "wb": 1, "time": "2с" },
	{ "cat": "res", "id": "craft_9mm", "icon": "🔹", "name": "9мм Патр. x30", "type": "res", "give_id": "ammo_9mm", "give_name": "9мм Патр.", "give_cnt": 30, "cost_metal": 10, "cost_sulfur": 10, "wb": 1, "time": "2с" },
	{ "cat": "res", "id": "craft_12g", "icon": "🔴", "name": "12к Дробь x16", "type": "res", "give_id": "ammo_12g", "give_name": "12к Дробь", "give_cnt": 16, "cost_metal": 12, "cost_sulfur": 14, "wb": 1, "time": "2с" },
	{ "cat": "res", "id": "craft_rocket", "icon": "🚀", "name": "Ракета РПГ x2", "type": "res", "give_id": "rocket", "give_name": "Ракета РПГ", "give_cnt": 2, "cost_metal": 35, "cost_sulfur": 60, "wb": 2, "time": "4с" },
	{ "cat": "interior", "id": "item_sleeping_bag", "icon": "🛏️", "name": "Спальник", "type": "interior_item", "place_id": "sleeping_bag", "cost_wood": 30, "wb": 1, "time": "2с" },
	{ "cat": "interior", "id": "item_furnace", "icon": "🔥", "name": "Печь", "type": "interior_item", "place_id": "furnace", "cost_wood": 35, "cost_ore": 25, "wb": 1, "time": "3с" },
	{ "cat": "interior", "id": "item_crate", "icon": "📦", "name": "Ящик", "type": "interior_item", "place_id": "crate", "cost_wood": 35, "wb": 1, "time": "2с" },
	{ "cat": "interior", "id": "item_workbench_l1", "icon": "🛠️", "name": "Верстак 1", "type": "interior_item", "place_id": "workbench_l1", "cost_wood": 50, "cost_metal": 25, "wb": 1, "time": "4с" },
	{ "cat": "interior", "id": "item_workbench_l2", "icon": "⚙️", "name": "Верстак 2", "type": "interior_item", "place_id": "workbench_l2", "cost_metal": 80, "cost_scrap": 40, "wb": 2, "time": "5с" },
	{ "cat": "interior", "id": "item_workbench_l3", "icon": "🔩", "name": "Верстак 3", "type": "interior_item", "place_id": "workbench_l3", "cost_metal": 140, "cost_scrap": 80, "wb": 3, "time": "6с" }
]

const MONUMENTS_RT = [
	{ "name": "РТ Спутник", "pos": Vector2(-88.0, -76.0), "color": Color(0.95, 0.55, 0.15) },
	{ "name": "РТ Военная База", "pos": Vector2(105.0, -82.0), "color": Color(0.92, 0.24, 0.20) },
	{ "name": "РТ Водоочистка", "pos": Vector2(-95.0, 86.0), "color": Color(0.24, 0.72, 0.95) },
	{ "name": "РТ Аэродром", "pos": Vector2(112.0, 74.0), "color": Color(0.88, 0.78, 0.25) },
	{ "name": "РТ Радар", "pos": Vector2(6.0, -116.0), "color": Color(0.75, 0.45, 0.95) },
	{ "name": "РТ Нефтевышка", "pos": Vector2(165.0, 125.0), "color": Color(1.0, 0.35, 0.15) },
	{ "name": "РТ Подводный Отсек", "pos": Vector2(-150.0, 130.0), "color": Color(0.15, 0.85, 0.95) }
]

const HAND_BASE_POS = Vector3(0.27, -0.23, -0.44)
const SAFE_ZONE_POS = Vector2(28.0, 20.0)
const SAFE_ZONE_RADIUS = 19.0

var noise_height: FastNoiseLite
var noise_biome: FastNoiseLite
var sfx_playback: AudioStreamGeneratorPlayback
var _sfx_cache: Dictionary = {}
var _glb_cache: Dictionary = {}
var _shared_mats: Dictionary = {}
var _build_tier_mats: Dictionary = {}
var _icon_textures: Dictionary = {}
var _loaded_models_count: int = 0
var _loaded_sfx_count: int = 0

var player_nick: String = "Survivor_RU"
var player_coins: int = 500
var custom_bag_pos: Vector3 = Vector3.ZERO
var has_custom_bag: bool = false
var _v47_placed_bag_pos: Vector3 = Vector3.ZERO
var _v47_has_placed_bag: bool = false
var _v47_bag_cd_timer: float = 0.0
var _v47_btn_bag_ref: Button

var _cam_angle: float = 0.42
var _world_spawned: bool = false
var _grass_shader_mat: ShaderMaterial = null
var _ui_tick: float = 0.0
var _cull_tick: float = 0.0
var _bot_ai_tick: float = 0.0
var _day_time: float = 0.35

var sun_light: DirectionalLight3D
var cutscene_cam: Camera3D
var cutscene_hero: Node3D
var cargo_ship_node: Node3D
var cargo_angle: float = 0.0
var train_car_node: Node3D
var train_t: float = 0.0
var underground_turrets: Array = []

var cutscene_active: bool = false
var cutscene_timer: float = 0.0
var cutscene_duration: float = 3.8
var cutscene_camp_pos: Vector3 = Vector3(28.0, 4.0, 20.0)

var menu_layer: CanvasLayer
var menu_ui: Panel
var nick_edit: LineEdit
var coins_lbl: Label
var in_cutscene_menu: bool = true

var island_bots: Array = []
var world_nodes: Array = []
var safe_turrets: Array = []
var loot_containers: Array = []
var raid_targets: Array = []
var active_arrows: Array = []

var player_body: CharacterBody3D
var head_pivot: Node3D
var fps_cam: Camera3D
var hand_holder: Node3D
var active_hand_model: Node3D
var syringe_plunger: Node3D
var bow_string_node: Node3D
var bow_arrow_node: Node3D
var muzzle_light: OmniLight3D
var aim_ray: RayCast3D
var ghost_node: Node3D
var mat_ghost_ok: StandardMaterial3D
var mat_ghost_bad: StandardMaterial3D

var preview_subvp: SubViewport
var preview_char_root: Node3D
var preview_hand_slot: Node3D
var preview_yaw: float = 0.4

var foundations_list: Array = []
var placed_pieces: Array = []
var walls_list: Array = []
var build_idx: int = 0
var build_tier_idx: int = 0
var snap_side_idx: int = 0
var ghost_valid: bool = false
var build_mode_active: bool = false
var gameplay_active: bool = false
var is_dead: bool = false
var is_sprinting: bool = false
var is_firing_held: bool = false
var fire_cooldown: float = 0.0
var reload_timer: float = 0.0
var reload_duration: float = 1.35
var is_reloading: bool = false

var heal_anim_active: bool = false
var heal_anim_timer: float = 0.0
var heal_anim_duration: float = 1.25
var heal_anim_type: String = "medkit"
var heal_applied: bool = false
var heal_pending_amount: float = 45.0

var draw_anim_timer: float = 0.0
var draw_anim_duration: float = 0.56
var _reef_drawn_weapon_id: String = ""
var _reef_draw_hand_node: Node3D = null
var _reef_draw_bolt_node: Node3D = null
var _reef_reload_weapon_id: String = ""
var _reef_reload_mag_node: Node3D = null
var _reef_reload_bolt_node: Node3D = null
var _reef_reload_hand_node: Node3D = null
var vel_y: float = 0.0
var step_dist_acc: float = 0.0
var bob_phase: float = 0.0
var recoil_z: float = 0.0
var recoil_pitch: float = 0.0
var cam_recoil_pitch: float = 0.0
var cam_recoil_yaw: float = 0.0
var cam_shake: float = 0.0

var joy_touch_id: int = -1
var look_touch_id: int = -1
var joy_center: Vector2 = Vector2.ZERO
var move_vec: Vector2 = Vector2.ZERO

var hp_val: float = 100.0
var armor_val: float = 50.0
var hunger_val: float = 200.0
var water_val: float = 180.0
var active_hb_slot: int = 0
var workbench_level: int = 1

var furnace_wood: int = 60
var furnace_ore: int = 40
var furnace_sulfur: int = 30
var furnace_metal_ingots: int = 10
var furnace_gunpowder: int = 15
var furnace_charcoal: int = 20
var furnace_progress: float = 0.0

var hud_layer: CanvasLayer
var hud_root: Control
var skip_cutscene_btn: Button
var death_panel: Panel
var death_reason_lbl: Label

var inventory_panel: Panel
var inv_open: bool = false
var inv_grid_buttons: Array = []
var inv_selected_idx: int = -1
var inv_info_lbl: Label
var inv_hp_lbl: Label
var inv_hotbar_strip: HBoxContainer
var inv_hb_buttons: Array = []

var craft_panel: Panel
var craft_open: bool = false
var craft_cat: String = "weapons"
var craft_selected_recipe: Dictionary = {}
var craft_list_box: GridContainer
var craft_detail_lbl: Label
var craft_res_lbl: Label
var craft_btn_action: Button

var furnace_panel: Panel
var furnace_open: bool = false
var furnace_status_lbl: Label

var action_feed_lbl: Label
var harvest_popup_lbl: Label
var harvest_popup_timer: float = 0.0
var hitmarker_lbl: Label
var hitmarker_timer: float = 0.0
var compass_lbl: Label
var zone_banner_lbl: Label
var joy_bg_ui: Control
var joy_knob_ui: Control
var hotbar_items: Array = []
var radial_menu: Control
var tier_buttons_ui: Array = []
var hb_buttons: Array = []
var status_lbl: Label
var hp_bar_ui: ProgressBar
var hp_text_lbl: Label
var armor_bar_ui: ProgressBar
var armor_text_lbl: Label
var hunger_bar_ui: ProgressBar
var hunger_text_lbl: Label
var water_bar_ui: ProgressBar
var water_text_lbl: Label

var map_panel: Panel
var map_open: bool = false
var map_canvas: Control

var container_panel: Panel
var container_open: bool = false
var active_container_meta: Dictionary = {}
var container_grid_buttons: Array = []
var container_title_lbl: Label

var bag_items: Array = [
	{ "id": "hatchet", "name": "Топор", "type": "tool", "favors": "wood", "rate": 0.56, "power": 26, "recoil": 0.13, "count": 1 },
	{ "id": "pickaxe", "name": "Кирка", "type": "tool", "favors": "ore", "rate": 0.56, "power": 30, "recoil": 0.13, "count": 1 },
	{ "id": "ak47", "name": "АК-47", "type": "gun", "auto": true, "rate": 0.13, "power": 46, "recoil": 0.15, "ammo": 30, "mag_size": 30, "count": 1 },
	{ "id": "mp5", "name": "MP5", "type": "gun", "auto": true, "rate": 0.095, "power": 30, "recoil": 0.08, "ammo": 30, "mag_size": 30, "count": 1 },
	{ "id": "rpg", "name": "РПГ-7", "type": "rpg", "rate": 0.85, "recoil": 0.28, "ammo": 3, "mag_size": 3, "count": 1 },
	{ "id": "rocket", "name": "Ракета РПГ", "icon": "🚀", "type": "ammo", "count": 6 },
	{ "id": "ammo_556", "name": "5.56 Патр.", "icon": "🔸", "type": "ammo", "count": 120 },
	{ "id": "ammo_9mm", "name": "9мм Патр.", "icon": "🔹", "type": "ammo", "count": 120 },
	{ "id": "ammo_12g", "name": "12к Дробь", "icon": "🔴", "type": "ammo", "count": 48 },
	{ "id": "c4", "name": "C4 Рейд", "type": "raid_c4", "rate": 0.65, "raid_dmg": 550, "recoil": 0.10, "count": 3 },
	{ "id": "metal_facemask", "name": "Металл маска", "type": "armor", "slot": "head", "armor_pts": 35, "color": Color(0.24, 0.27, 0.32), "count": 1 },
	{ "id": "metal_chestplate", "name": "Нагрудник МВК", "type": "armor", "slot": "chest", "armor_pts": 45, "color": Color(0.20, 0.24, 0.29), "count": 1 },
	{ "id": "road_leggings", "name": "Штаны защиты", "type": "armor", "slot": "legs", "armor_pts": 20, "color": Color(0.16, 0.18, 0.22), "count": 1 },
	{ "id": "medkit", "name": "Шприц", "type": "med", "heal": 45, "count": 4 },
	{ "id": "bandage", "name": "Бинт", "type": "bandage", "heal": 22, "count": 5 },
	{ "id": "spear", "name": "Копьё", "type": "melee", "favors": "flesh", "rate": 0.62, "power": 40, "recoil": 0.11, "count": 1 },
	{ "id": "wood", "name": "Дерево", "type": "res", "count": 1200 },
	{ "id": "stone", "name": "Камень", "type": "res", "count": 800 },
	{ "id": "metal_ore", "name": "Руда МВК", "type": "res", "count": 400 },
	{ "id": "sulfur_ore", "name": "Сера", "type": "res", "count": 350 },
	{ "id": "metal_ingot", "name": "Металл", "type": "res", "count": 650 },
	{ "id": "gunpowder", "name": "Порох", "type": "res", "count": 240 },
	{ "id": "scrap", "name": "Скрап", "type": "res", "count": 400 }
]


# --- v151: Настройки FPS и графики в стиле мобильных шутеров (PUBG-style) ---
const _REEF_FPS_CFG_PATH := "user://reef_fps_settings.cfg"
const _REEF_FPS_PRESETS := [
	{
		"id": "smooth",
		"label": "Плавно",
		"max_fps": 60,
		"scale_3d": 0.62,
		"msaa": Viewport.MSAA_DISABLED,
		"glow": false,
		"bloom": 0.0,
		"glow_intensity": 0.0,
		"fog": false,
		"tonemap": Environment.TONE_MAPPER_LINEAR
	},
	{
		"id": "battery",
		"label": "Энергосбережение",
		"max_fps": 30,
		"scale_3d": 0.54,
		"msaa": Viewport.MSAA_DISABLED,
		"glow": false,
		"bloom": 0.0,
		"glow_intensity": 0.0,
		"fog": false,
		"tonemap": Environment.TONE_MAPPER_LINEAR
	},
	{
		"id": "balanced",
		"label": "Баланс",
		"max_fps": 60,
		"scale_3d": 0.72,
		"msaa": Viewport.MSAA_DISABLED,
		"glow": true,
		"bloom": 0.14,
		"glow_intensity": 0.55,
		"fog": true,
		"tonemap": Environment.TONE_MAPPER_ACES
	},
	{
		"id": "extreme",
		"label": "Экстримально",
		"max_fps": 120,
		"scale_3d": 0.78,
		"msaa": Viewport.MSAA_DISABLED,
		"glow": true,
		"bloom": 0.18,
		"glow_intensity": 0.65,
		"fog": true,
		"tonemap": Environment.TONE_MAPPER_ACES
	},
	{
		"id": "hdr",
		"label": "HDR",
		"max_fps": 60,
		"scale_3d": 0.90,
		"msaa": Viewport.MSAA_2X,
		"glow": true,
		"bloom": 0.34,
		"glow_intensity": 1.05,
		"fog": true,
		"tonemap": Environment.TONE_MAPPER_FILMIC
	},
	{
		"id": "hdr_plus",
		"label": "HDR+",
		"max_fps": 90,
		"scale_3d": 1.00,
		"msaa": Viewport.MSAA_4X,
		"glow": true,
		"bloom": 0.45,
		"glow_intensity": 1.25,
		"fog": true,
		"tonemap": Environment.TONE_MAPPER_AGX
	}
]

var _reef_fps_preset_id: String = "smooth"
var _reef_fps_panel: PanelContainer = null
var _reef_fps_btn_refs: Dictionary = {}

func _reef_find_preset(preset_id: String) -> Dictionary:
	for p in _REEF_FPS_PRESETS:
		if str(p.get("id", "")) == preset_id:
			return p
	return _REEF_FPS_PRESETS[0]

func _reef_save_fps_preset(preset_id: String) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("graphics", "fps_preset", preset_id)
	cfg.save(_REEF_FPS_CFG_PATH)
	cfg.set_value("lobby", "fav_server", _reef_srv_fav_name)
	cfg.set_value("lobby", "srv_filter", _reef_srv_filter_mode)
	cfg.save("user://reef_save.cfg")

func _reef_load_fps_preset_id() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(_REEF_FPS_CFG_PATH) != OK:
		return "smooth"
	return str(cfg.get_value("graphics", "fps_preset", "smooth"))

func _reef_apply_fps_preset(preset_id: String, save_cfg: bool = true) -> void:
	var p := _reef_find_preset(preset_id)
	_reef_fps_preset_id = str(p.get("id", "smooth"))

	var vp := get_viewport()
	if vp != null:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = float(p.get("scale_3d", 0.62))
		vp.msaa_3d = int(p.get("msaa", Viewport.MSAA_DISABLED))
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED

	Engine.max_fps = int(p.get("max_fps", 60))

	var we_node := get_node_or_null("WorldEnvironment")
	if we_node != null and (we_node as WorldEnvironment).environment != null:
		var env: Environment = (we_node as WorldEnvironment).environment
		env.glow_enabled = bool(p.get("glow", false))
		env.glow_bloom = float(p.get("bloom", 0.0))
		env.glow_intensity = float(p.get("glow_intensity", 0.0))
		env.fog_enabled = bool(p.get("fog", false))
		env.tonemap_mode = int(p.get("tonemap", Environment.TONE_MAPPER_LINEAR))

	if save_cfg:
		_reef_save_fps_preset(_reef_fps_preset_id)
	_reef_refresh_fps_buttons_ui()
	if has_method("_push_action_feed"):
		_push_action_feed("Графика: %s (%d FPS)" % [str(p.get("label", "")), int(p.get("max_fps", 60))])

func _push_action_feed(msg: String) -> void:
	if has_node(".") and get("action_feed_lbl") != null and is_instance_valid(action_feed_lbl):
		action_feed_lbl.text = msg

func _reef_refresh_fps_buttons_ui() -> void:
	for k in _reef_fps_btn_refs.keys():
		var btn: Button = _reef_fps_btn_refs[k]
		if not is_instance_valid(btn):
			continue
		var active := (str(k) == _reef_fps_preset_id)
		btn.add_theme_stylebox_override("normal", _make_rust_box(
			Color(0.82, 0.42, 0.14, 0.96) if active else Color(0.14, 0.16, 0.20, 0.92),
			Color(1.0, 0.80, 0.45, 0.95) if active else Color(0.35, 0.38, 0.44, 0.70),
			6
		))

func _reef_build_fps_settings_ui(parent_hud: Control) -> void:
	if is_instance_valid(_reef_fps_panel):
		return
	var fps_btn := Button.new()
	fps_btn.name = "ReefFpsQuickBtn"
	fps_btn.text = "FPS"
	fps_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	fps_btn.position = Vector2(-334, 10)
	fps_btn.size = Vector2(76, 38)
	fps_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.15, 0.17, 0.21, 0.92), Color(0.95, 0.62, 0.25, 0.85), 6))
	fps_btn.pressed.connect(_reef_toggle_fps_panel)
	parent_hud.add_child(fps_btn)

	var panel := PanelContainer.new()
	panel.name = "ReefFpsPanel"
	panel.visible = false
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(360, 310)
	panel.position = Vector2(-180, -155)
	panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.08, 0.11, 0.96), Color(0.95, 0.62, 0.25, 0.88), 8))

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 7)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "НАСТРОЙКИ FPS И ГРАФИКИ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.48, 1.0))
	vbox.add_child(title)

	_reef_fps_btn_refs.clear()
	for p in _REEF_FPS_PRESETS:
		var pid := str(p.get("id", "smooth"))
		var lbl := "%s  —  %d FPS" % [str(p.get("label", pid)), int(p.get("max_fps", 60))]
		var b := Button.new()
		b.text = lbl
		b.custom_minimum_size = Vector2(0, 34)
		b.pressed.connect(_reef_apply_fps_preset.bind(pid, true))
		vbox.add_child(b)
		_reef_fps_btn_refs[pid] = b

	var close_b := Button.new()
	close_b.text = "Закрыть"
	close_b.pressed.connect(func(): panel.visible = false)
	vbox.add_child(close_b)

	parent_hud.add_child(panel)
	_reef_fps_panel = panel
	_reef_refresh_fps_buttons_ui()

func _reef_toggle_fps_panel() -> void:
	if not is_instance_valid(_reef_fps_panel):
		return
	_reef_fps_panel.visible = not _reef_fps_panel.visible
	_reef_refresh_fps_buttons_ui()

func _ready() -> void:
	_optimize_mobile_viewport()
	_load_profile()
	_init_custom_icon_textures()
	_init_shared_materials()
	_setup_audio()
	_preload_glb_models()
	_setup_realistic_sky_and_lighting()
	_reef_apply_fps_preset(_reef_load_fps_preset_id(), false)
	_init_noises()
	_build_terrain_and_roads()
	_build_monuments_and_safe_city()
	_build_cargo_train_and_underwater()
	_init_menu_and_cutscene()

func _optimize_mobile_viewport() -> void:
	var vp = get_viewport()
	if vp:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = 0.62
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	Engine.max_fps = 60

func _make_icon_texture(kind: String) -> ImageTexture:
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var fg := Color(0.98, 0.98, 1.0, 1.0)
	var warm := Color(1.0, 0.78, 0.35, 1.0)
	var accent := Color(1.0, 0.44, 0.16, 1.0)

	if kind == "fire":
		# Патронник / патрон: пуля сверху (диагональ вправо-вверх) + гильза с пояском и капсюлем
		for y in range(10, 54):
			for x in range(10, 54):
				var u := float(x - 32) * 0.7071 + float(y - 32) * 0.7071
				var v := -float(x - 32) * 0.7071 + float(y - 32) * 0.7071
				# Гильза: v от -2 до +16, |u| <= 6.5
				if v >= -2.0 and v <= 16.0 and absf(u) <= 6.5:
					var col := warm
					if absf(v - 14.5) <= 1.1:
						col = fg
					img.set_pixel(x, y, col)
				# Конус/пуля: v от -17 до -2, сужается к носу
				elif v >= -17.0 and v < -2.0:
					var t := clampf((v - (-17.0)) / 15.0, 0.0, 1.0)
					var half_w := lerpf(1.4, 6.2, t)
					if absf(u) <= half_w:
						img.set_pixel(x, y, accent if v < -11.0 else fg)
	elif kind == "menu" or kind == "settings":
		# Три ровные горизонтальные полоски
		var bar_ys := [17, 32, 47]
		for by in bar_ys:
			for y in range(by - 3, by + 4):
				for x in range(12, 52):
					img.set_pixel(x, y, accent if by == 32 else fg)
	elif kind == "bag":
		# Рюкзачок: лямки сверху, корпус рюкзака, карман спереди
		for y in range(11, 21):
			for x in range(20, 44):
				if (x >= 20 and x <= 25) or (x >= 39 and x <= 44) or (y <= 14 and x >= 25 and x <= 39):
					img.set_pixel(x, y, warm)
		for y in range(20, 53):
			for x in range(16, 48):
				var in_body := (x >= 18 and x <= 46 and y >= 21 and y <= 51)
				var is_border := in_body and (x <= 20 or x >= 44 or y <= 23 or y >= 49)
				var is_pocket := (x >= 22 and x <= 42 and y >= 33 and y <= 46)
				var is_flap := (x >= 21 and x <= 43 and y >= 31 and y <= 34)
				if is_flap:
					img.set_pixel(x, y, accent)
				elif is_border:
					img.set_pixel(x, y, fg)
				elif is_pocket:
					img.set_pixel(x, y, Color(0.22, 0.25, 0.30, 0.95))
				elif in_body:
					img.set_pixel(x, y, Color(0.14, 0.16, 0.20, 0.90))
	elif kind == "craft":
		# Молоток: боёк сверху слева-направо + рукоять по диагонали
		for y in range(12, 54):
			for x in range(12, 54):
				var u := float(x - 32) * 0.7071 + float(y - 32) * 0.7071
				var v := -float(x - 32) * 0.7071 + float(y - 32) * 0.7071
				# Рукоять вниз-вправо
				if u >= -2.0 and u <= 18.0 and absf(v - 1.5) <= 3.2:
					img.set_pixel(x, y, warm)
				# Головка молотка поперёк
				if absf(u + 4.0) <= 5.5 and v >= -15.0 and v <= 12.0:
					img.set_pixel(x, y, accent if v < -9.0 or v > 6.0 else fg)
	elif kind == "aim" or kind == "scope":
		# Прицел: внешнее кольцо, перекрестие и красная точка в центре
		var c := Vector2(32.0, 32.0)
		for y in range(10, 54):
			for x in range(10, 54):
				var p := Vector2(float(x), float(y))
				var dist := p.distance_to(c)
				if absf(dist - 14.0) <= 2.0:
					img.set_pixel(x, y, fg)
				elif (absf(float(x) - 32.0) <= 1.8 and dist >= 6.0 and dist <= 20.0) or (absf(float(y) - 32.0) <= 1.8 and dist >= 6.0 and dist <= 20.0):
					img.set_pixel(x, y, fg)
				elif dist <= 3.2:
					img.set_pixel(x, y, accent)
	elif kind == "jump":
		for y in range(12, 52):
			for x in range(14, 50):
				var tri := (y >= 14 and y <= 34 and absf(float(x) - 32.0) <= float(y - 14) * 0.85)
				var stem := (y > 32 and y <= 50 and absf(float(x) - 32.0) <= 5.5)
				if tri or stem:
					img.set_pixel(x, y, fg)
	elif kind == "reload":
		var c := Vector2(32.0, 32.0)
		for y in range(12, 52):
			for x in range(12, 52):
				var p := Vector2(float(x), float(y))
				var d := p.distance_to(c)
				if d >= 12.5 and d <= 17.5 and not (x > 32 and y < 32):
					img.set_pixel(x, y, fg)
		for i in range(11):
			img.set_pixel(42 + i, 16 + i, accent)
			img.set_pixel(42 + i, 16 - i + 10, accent)
	elif kind == "rotate":
		var c := Vector2(32.0, 32.0)
		for y in range(14, 50):
			for x in range(14, 50):
				var p := Vector2(float(x), float(y))
				var d := p.distance_to(c)
				if d >= 11.5 and d <= 16.0 and not (x < 32 and y > 32):
					img.set_pixel(x, y, fg)
	elif kind == "use":
		for y in range(16, 48):
			for x in range(16, 48):
				if x <= 18 or x >= 45 or y <= 18 or y >= 45 or (absf(float(x) - 32.0) <= 5.0 and y >= 30):
					img.set_pixel(x, y, accent if y >= 30 else fg)
	elif kind == "map":
		for y in range(14, 50):
			for x in range(14, 50):
				if x <= 16 or x >= 47 or y <= 16 or y >= 47 or absf(float(x) - 32.0) <= 1.2 or absf(float(y) - 32.0) <= 1.2:
					img.set_pixel(x, y, fg)
		for y in range(36, 45):
			for x in range(36, 45):
				img.set_pixel(x, y, accent)
	elif kind == "item_weapon":
		# Детализированный силуэт штурмовой винтовки: ствол, пламегаситель, прицел, магазин, приклад
		for y in range(20, 44):
			for x in range(8, 56):
				var barrel := (y >= 26 and y <= 31 and x >= 10 and x <= 52)
				var muzzle := (y >= 25 and y <= 32 and x >= 50 and x <= 55)
				var receiver := (y >= 24 and y <= 34 and x >= 22 and x <= 42)
				var sight := (y >= 20 and y <= 24 and x >= 28 and x <= 36)
				var mag := (x >= 31 and x <= 38 and y >= 34 and y <= 45)
				var stock := (y >= 26 and y <= 38 and x >= 9 and x <= 22)
				if muzzle:
					img.set_pixel(x, y, accent)
				elif sight:
					img.set_pixel(x, y, warm)
				elif mag:
					img.set_pixel(x, y, Color(0.75, 0.42, 0.22, 1.0))
				elif barrel or receiver or stock:
					var edge := (x == 10 or x == 51 or y == 26 or y == 31)
					img.set_pixel(x, y, fg if edge else Color(0.55, 0.58, 0.64, 1.0))
	elif kind == "item_med":
		# Шприц / аптечка с медицинским крестом и шкалой
		for y in range(14, 50):
			for x in range(14, 50):
				var card := (x >= 18 and x <= 46 and y >= 18 and y <= 46)
				var border := card and (x <= 19 or x >= 45 or y <= 19 or y >= 45)
				var h_bar := (y >= 29 and y <= 35 and x >= 24 and x <= 40)
				var v_bar := (x >= 29 and x <= 35 and y >= 24 and y <= 40)
				if h_bar or v_bar:
					img.set_pixel(x, y, Color(1.0, 0.26, 0.22, 1.0))
				elif border:
					img.set_pixel(x, y, fg)
				elif card:
					img.set_pixel(x, y, Color(0.88, 0.90, 0.92, 0.95))
	elif kind == "item_res":
		# Слиток / кристалл ресурса с гранями и бликом
		for y in range(16, 48):
			for x in range(14, 50):
				var ingot := (y >= 22 and y <= 42 and absf(float(x - 32)) <= (14.0 - float(absf(float(y - 32))) * 0.45))
				if ingot:
					var hi := (y < 29 and x < 34)
					img.set_pixel(x, y, warm if hi else accent)
	elif kind == "item_interior":
		# Ящик / верстак / элемент базы с рёбрами жёсткости
		for y in range(16, 48):
			for x in range(16, 48):
				var box := (x >= 18 and x <= 46 and y >= 20 and y <= 46)
				var rib := (box and (x <= 20 or x >= 44 or y <= 22 or y >= 44 or absf(float(y - 32)) <= 1.2))
				if rib:
					img.set_pixel(x, y, warm)
				elif box:
					img.set_pixel(x, y, Color(0.58, 0.36, 0.18, 0.96))
	else:
		for y in range(16, 48):
			for x in range(16, 48):
				if (y >= 16 and y <= 22) or (absf(float(x) - 32.0) <= 4.0 and y >= 22 and y <= 47):
					img.set_pixel(x, y, fg)

	return ImageTexture.create_from_image(img)
func _init_custom_icon_textures() -> void:
	var keys = ["fire", "jump", "reload", "rotate", "use", "craft", "map", "build", "bag", "menu", "aim"]
	for k in keys:
		_icon_textures[k] = _make_icon_texture(k)

func _init_shared_materials() -> void:
	var m_steel = StandardMaterial3D.new()
	m_steel.albedo_color = Color(0.24, 0.27, 0.31); m_steel.metallic = 0.80; m_steel.roughness = 0.30
	_shared_mats["steel"] = m_steel

	var m_gunmetal = StandardMaterial3D.new()
	m_gunmetal.albedo_color = Color(0.18, 0.20, 0.24); m_gunmetal.metallic = 0.72; m_gunmetal.roughness = 0.36
	_shared_mats["gunmetal"] = m_gunmetal

	var m_wood = StandardMaterial3D.new()
	m_wood.albedo_color = Color(0.42, 0.21, 0.09); m_wood.roughness = 0.72
	_shared_mats["wood"] = m_wood

	var m_crate_wood = StandardMaterial3D.new()
	m_crate_wood.albedo_color = Color(0.56, 0.36, 0.18); m_crate_wood.roughness = 0.78
	_shared_mats["crate_wood"] = m_crate_wood

	var m_barrel_red = StandardMaterial3D.new()
	m_barrel_red.albedo_color = Color(0.76, 0.16, 0.12); m_barrel_red.metallic = 0.45; m_barrel_red.roughness = 0.48
	_shared_mats["barrel_red"] = m_barrel_red

	var m_barrel_blue = StandardMaterial3D.new()
	m_barrel_blue.albedo_color = Color(0.16, 0.42, 0.76); m_barrel_blue.metallic = 0.45; m_barrel_blue.roughness = 0.48
	_shared_mats["barrel_blue"] = m_barrel_blue

	var m_hazmat = StandardMaterial3D.new()
	m_hazmat.albedo_color = Color(0.92, 0.66, 0.12); m_hazmat.roughness = 0.52
	_shared_mats["hazmat"] = m_hazmat

	var m_stone = StandardMaterial3D.new()
	m_stone.albedo_color = Color(0.46, 0.48, 0.51); m_stone.roughness = 0.85
	_shared_mats["stone"] = m_stone

	var m_metal_ore = StandardMaterial3D.new()
	m_metal_ore.albedo_color = Color(0.64, 0.38, 0.22); m_metal_ore.metallic = 0.58; m_metal_ore.roughness = 0.48
	_shared_mats["metal_ore"] = m_metal_ore

	var m_sulfur_ore = StandardMaterial3D.new()
	m_sulfur_ore.albedo_color = Color(0.92, 0.78, 0.20); m_sulfur_ore.roughness = 0.60
	_shared_mats["sulfur_ore"] = m_sulfur_ore

	var m_fabric = StandardMaterial3D.new()
	m_fabric.albedo_color = Color(0.22, 0.33, 0.20); m_fabric.roughness = 0.85
	_shared_mats["fabric"] = m_fabric

	var m_pillow = StandardMaterial3D.new()
	m_pillow.albedo_color = Color(0.78, 0.74, 0.66); m_pillow.roughness = 0.85
	_shared_mats["pillow"] = m_pillow

	var m_ember = StandardMaterial3D.new()
	m_ember.albedo_color = Color(1.0, 0.42, 0.10); m_ember.emission_enabled = true; m_ember.emission = Color(1.0, 0.35, 0.05); m_ember.emission_energy_multiplier = 2.8
	_shared_mats["ember"] = m_ember

	var m_safe_glow = StandardMaterial3D.new()
	m_safe_glow.albedo_color = Color(0.22, 0.88, 0.48); m_safe_glow.emission_enabled = true; m_safe_glow.emission = Color(0.20, 0.88, 0.48); m_safe_glow.emission_energy_multiplier = 2.0
	_shared_mats["safe_glow"] = m_safe_glow

	var m_turret_red = StandardMaterial3D.new()
	m_turret_red.albedo_color = Color(0.95, 0.20, 0.15); m_turret_red.emission_enabled = true; m_turret_red.emission = Color(1.0, 0.18, 0.12); m_turret_red.emission_energy_multiplier = 2.4
	_shared_mats["turret_red"] = m_turret_red

	var m_glass = StandardMaterial3D.new()
	m_glass.albedo_color = Color(0.58, 0.94, 0.78, 0.62); m_glass.roughness = 0.12; m_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shared_mats["glass"] = m_glass

	var m_med_red = StandardMaterial3D.new()
	m_med_red.albedo_color = Color(0.88, 0.20, 0.18); m_med_red.roughness = 0.42
	_shared_mats["med_red"] = m_med_red

	var m_bandage = StandardMaterial3D.new()
	m_bandage.albedo_color = Color(0.95, 0.93, 0.88); m_bandage.roughness = 0.82
	_shared_mats["bandage"] = m_bandage

	var m_skin = StandardMaterial3D.new()
	m_skin.albedo_color = Color(0.78, 0.56, 0.42); m_skin.roughness = 0.75
	_shared_mats["skin"] = m_skin

	_build_tier_mats.clear()
	for t in BUILD_TIERS:
		var tm = StandardMaterial3D.new()
		tm.albedo_color = t["color"]
		tm.roughness = 0.76 if t["id"] in ["wood", "stone"] else 0.36
		tm.metallic = 0.0 if t["id"] in ["wood", "stone"] else (0.78 if t["id"] == "metal" else 0.90)
		_build_tier_mats[t["id"]] = tm

func _get_build_tier_cost(piece_idx: int) -> int:
	return max(10, int(round(float(BUILD_PIECES_DATA[piece_idx]["base_cost"]) * float(BUILD_TIERS[build_tier_idx]["mult"]))))

func _get_build_tier_mat() -> StandardMaterial3D:
	return _build_tier_mats.get(str(BUILD_TIERS[build_tier_idx]["id"]), _shared_mats["crate_wood"])

func _find_existing_model_path(key: String) -> String:
	var fname = GLB_NAMES.get(key, key + ".glb")
	for d in MODEL_DIRS:
		var full = d.path_join(fname)
		if ResourceLoader.exists(full) or FileAccess.file_exists(full): return full
	return ""

func _preload_glb_models() -> void:
	_glb_cache.clear(); _loaded_models_count = 0
	for key in GLB_NAMES.keys():
		var found_path = _find_existing_model_path(key)
		if found_path != "":
			var res = ResourceLoader.load(found_path)
			if res is PackedScene or res is Mesh:
				_glb_cache[key] = res; _loaded_models_count += 1

func _try_instantiate_glb(key: String) -> Node3D:
	if not _glb_cache.has(key):
		var found_path = _find_existing_model_path(key)
		if found_path != "" and (ResourceLoader.exists(found_path) or FileAccess.file_exists(found_path)):
			var r = ResourceLoader.load(found_path)
			if r != null: _glb_cache[key] = r
	var cached = _glb_cache.get(key, null)
	if cached is PackedScene:
		var inst = (cached as PackedScene).instantiate()
		if inst is Node3D: return inst as Node3D
		if inst != null: var wrap = Node3D.new(); wrap.add_child(inst); return wrap
	elif cached is Mesh:
		var mi = MeshInstance3D.new(); mi.mesh = cached as Mesh; return mi
	return null

func _find_existing_sfx_path(key: String) -> String:
	var exts = [".ogg", ".wav", ".mp3"]
	for d in SFX_DIRS:
		for ext in exts:
			var full = d.path_join(key + ext)
			if ResourceLoader.exists(full) or FileAccess.file_exists(full): return full
	return ""

func _setup_audio() -> void:
	var ap = AudioStreamPlayer.new(); var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050.0; gen.buffer_length = 0.25
	ap.stream = gen; add_child(ap); ap.play()
	sfx_playback = ap.get_stream_playback()
	_sfx_cache.clear(); _loaded_sfx_count = 0
	for key in SFX_KEYS:
		var found_path = _find_existing_sfx_path(key)
		if found_path != "":
			var st = ResourceLoader.load(found_path)
			if st is AudioStream: _sfx_cache[key] = st; _loaded_sfx_count += 1

func _play_custom_sfx(key: String, pitch_min: float = 0.96, pitch_max: float = 1.04) -> bool:
	var st: AudioStream = _sfx_cache.get(key, null)
	if st == null: return false
	var p = AudioStreamPlayer.new(); p.stream = st; p.pitch_scale = randf_range(pitch_min, pitch_max)
	add_child(p); p.play(); p.finished.connect(p.queue_free); return true

func _reef_play_shaped_sfx(dur: float, f1: float, f2: float, noise_mix: float, vol: float = 0.40, lp_start: float = 2600.0, lp_end: float = 420.0, pitch_mult: float = 1.0) -> void:
	if not sfx_playback: return
	var sr := 22050.0
	var frames := maxi(1, int(sr * dur))
	var ph := 0.0
	var lp_state := 0.0
	var atk_frames := maxi(1, int(sr * 0.0025))
	for i in range(frames):
		if sfx_playback.get_frames_available() <= 0: break
		var t := float(i) / float(frames)
		var atk := clampf(float(i + 1) / float(atk_frames), 0.0, 1.0)
		var dec := pow(maxf(0.0, 1.0 - t), 2.15)
		var env := atk * dec
		var cur_f := lerpf(f1, f2, pow(t, 0.72)) * pitch_mult
		ph += cur_f / sr
		var tone := sin(ph * TAU) * 0.72 + sin(ph * TAU * 0.5) * 0.28
		var raw_n := randf_range(-1.0, 1.0)
		var cutoff := lerpf(lp_start, lp_end, t) * pitch_mult
		var rc := 1.0 / (TAU * maxf(60.0, cutoff))
		var dt := 1.0 / sr
		var alpha := dt / (rc + dt)
		lp_state += alpha * (raw_n - lp_state)
		var mix_s := lerpf(tone, lp_state * 1.45, clampf(noise_mix, 0.0, 1.0))
		var s := tanh(mix_s * env * vol * 1.35) * 0.82
		sfx_playback.push_frame(Vector2(s, s))

func _reef_play_explosion_sfx(dist_m: float = 0.0, heavy: bool = true) -> void:
	if _play_custom_sfx("c4_boom", 0.90, 1.02): return
	var atten := clampf(1.0 - (dist_m / 150.0), 0.14, 1.0)
	var dur := 0.68 if heavy else 0.44
	var vol := (0.62 if heavy else 0.46) * atten
	_reef_play_shaped_sfx(dur, 118.0 if heavy else 145.0, 24.0, 0.72, vol, 1450.0, 160.0, randf_range(0.92, 1.05))
	_reef_play_shaped_sfx(dur * 0.65, 62.0, 20.0, 0.45, vol * 0.85, 420.0, 95.0, randf_range(0.94, 1.04))

func _play_sfx(dur: float, f1: float, f2: float, noise_mix: float, vol: float = 0.45) -> void:
	_reef_play_shaped_sfx(dur, f1, f2, noise_mix, minf(vol, 0.55), 2400.0, 380.0, 1.0)

func _play_weapon_shot_sfx(wid: String) -> void:
	var pm := randf_range(0.96, 1.04)
	if wid == "ak47":
		if _play_custom_sfx("ak_shot", 0.96, 1.04): return
		_reef_play_shaped_sfx(0.17, 165.0, 38.0, 0.68, 0.46, 2200.0, 340.0, pm)
	elif wid == "mp5":
		if _play_custom_sfx("mp5_shot", 0.97, 1.03) or _play_custom_sfx("smg_shot", 0.97, 1.03): return
		_reef_play_shaped_sfx(0.10, 320.0, 85.0, 0.72, 0.38, 2500.0, 520.0, pm)
	elif wid == "revolver":
		if _play_custom_sfx("revolver_shot", 0.96, 1.04) or _play_custom_sfx("pistol_shot", 0.96, 1.04): return
		_reef_play_shaped_sfx(0.15, 240.0, 52.0, 0.66, 0.42, 2300.0, 420.0, pm)
	elif wid == "pistol":
		if _play_custom_sfx("pistol_shot", 0.96, 1.04) or _play_custom_sfx("smg_shot", 0.96, 1.04): return
		_reef_play_shaped_sfx(0.12, 280.0, 68.0, 0.65, 0.38, 2400.0, 480.0, pm)
	elif wid == "rifle":
		if _play_custom_sfx("rifle_shot", 0.96, 1.04) or _play_custom_sfx("ak_shot", 0.95, 1.02): return
		_reef_play_shaped_sfx(0.22, 185.0, 34.0, 0.72, 0.50, 2600.0, 320.0, pm)
	elif wid == "shotgun":
		if _play_custom_sfx("shotgun_shot", 0.95, 1.05) or _play_custom_sfx("ak_shot", 0.90, 0.98): return
		_reef_play_shaped_sfx(0.21, 132.0, 28.0, 0.78, 0.52, 1950.0, 260.0, pm)
	elif wid == "rpg":
		if _play_custom_sfx("rpg_shot", 0.94, 1.04) or _play_custom_sfx("rocket_launch", 0.94, 1.04): return
		_reef_play_shaped_sfx(0.34, 125.0, 28.0, 0.76, 0.54, 1750.0, 240.0, pm)
		_reef_play_explosion_sfx(18.0, false)
	else:
		if _play_custom_sfx("smg_shot", 0.95, 1.05): return
		_reef_play_shaped_sfx(0.13, 220.0, 56.0, 0.70, 0.40, 2100.0, 400.0, pm)

func _play_event_sfx(key: String, dur: float, f1: float, f2: float, noise_mix: float, vol: float = 0.4, p_min: float = 0.95, p_max: float = 1.05) -> void:
	if _play_custom_sfx(key, p_min, p_max): return
	var pm := randf_range(p_min, p_max)
	if key == "bot_shot":
		_reef_play_shaped_sfx(0.13, 190.0, 46.0, 0.62, 0.24, 1450.0, 260.0, pm)
	elif key == "bot_down":
		_reef_play_shaped_sfx(0.26, 150.0, 36.0, 0.52, 0.44, 1200.0, 210.0, pm)
	elif key == "player_hurt":
		_reef_play_shaped_sfx(0.15, 112.0, 42.0, 0.34, 0.36, 900.0, 180.0, pm)
	elif key == "step":
		_reef_play_shaped_sfx(0.055, 105.0, 54.0, 0.48, 0.12, 950.0, 240.0, pm)
	elif key == "c4_boom":
		_reef_play_explosion_sfx(0.0, true)
	else:
		_reef_play_shaped_sfx(dur, f1, f2, noise_mix, minf(vol, 0.46), 1900.0, 360.0, pm)

func _reef_play_headshot_sfx() -> void:
	if _play_custom_sfx("hitmarker_head", 0.97, 1.03):
		return
	for p_path in ["res://sfx/headshot.ogg", "res://sfx/headshot.wav", "res://sfx/headshot.mp3"]:
		if ResourceLoader.exists(p_path):
			var st: AudioStream = ResourceLoader.load(p_path)
			if st != null:
				_sfx_cache["hitmarker_head"] = st
				var pl := AudioStreamPlayer.new()
				pl.stream = st
				pl.pitch_scale = randf_range(0.97, 1.03)
				add_child(pl)
				pl.play()
				pl.finished.connect(pl.queue_free)
				return
	# Синтезированный характерный звук хэдшота в стиле Rust: звонкий щелчок + хруст + короткий звон
	_reef_play_shaped_sfx(0.045, 2950.0, 1480.0, 0.48, 0.48, 4800.0, 1650.0, randf_range(0.97, 1.03))
	_reef_play_shaped_sfx(0.11, 2240.0, 1120.0, 0.14, 0.44, 3900.0, 1200.0, randf_range(0.98, 1.02))

func _play_hitmarker_sfx(is_headshot: bool) -> void:
	if is_headshot:
		_reef_play_headshot_sfx()
	else:
		if _play_custom_sfx("hitmarker_body", 0.98, 1.04): return
		_play_sfx(0.06, 1180.0, 640.0, 0.22, 0.45)

func _setup_realistic_sky_and_lighting() -> void:
	var env = Environment.new(); env.background_mode = Environment.BG_SKY
	var sky = Sky.new(); var sky_sh = Shader.new()
	sky_sh.code = """
shader_type sky;
uniform vec3 sky_zenith : source_color = vec3(0.06, 0.14, 0.34);
uniform vec3 sky_upper_mid : source_color = vec3(0.22, 0.25, 0.48);
uniform vec3 sky_rose_band : source_color = vec3(0.96, 0.44, 0.24);
uniform vec3 sky_sun_gold : source_color = vec3(1.35, 0.76, 0.22);
uniform vec3 sky_horizon_blue : source_color = vec3(0.42, 0.50, 0.70);
uniform vec3 sun_dir = vec3(0.32, 0.09, -0.94);

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i); float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0)); float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm3(vec2 p) {
	float v = 0.0; float amp = 0.56;
	for (int i = 0; i < 3; i++) {
		v += amp * vnoise(p);
		p = p * 2.05 + vec2(1.9, -1.2);
		amp *= 0.5;
	}
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	vec3 sdir = normalize(sun_dir);
	float h = clamp(dir.y, 0.0, 1.0);
	vec3 h_xz = normalize(vec3(dir.x, 0.0, dir.z) + vec3(0.0001));
	vec3 s_xz = normalize(vec3(sdir.x, 0.0, sdir.z) + vec3(0.0001));
	float sun_az = clamp(dot(h_xz, s_xz), 0.0, 1.0);
	float sun_spread = pow(sun_az, 1.85);
	float sun_focus = pow(sun_az, 6.0);

	// Мягкий закатный градиент над линией горизонта как в реалистичном сумерковом закате
	vec3 low_sky = mix(sky_horizon_blue, sky_rose_band, clamp(sun_spread * 0.88 + 0.14, 0.0, 1.0));
	low_sky = mix(low_sky, sky_sun_gold, sun_focus * (1.0 - smoothstep(0.0, 0.28, h)));

	vec3 col = mix(low_sky, sky_upper_mid, smoothstep(0.03, 0.30, h));
	col = mix(col, sky_zenith, smoothstep(0.24, 0.82, h));

	// Низкое закатное солнце с мягкой короной и тёплым свечением над горизонтом
	float sun_dot = max(dot(dir, sdir), 0.0);
	float glow_atmos = pow(sun_dot, 2.2) * 1.10;
	float glow_corona = pow(sun_dot, 16.0) * 2.50;
	float sun_core = pow(smoothstep(0.9962, 0.9996, sun_dot), 1.4) * 8.6;
	col += vec3(1.45, 0.68, 0.20) * glow_atmos + vec3(1.70, 0.96, 0.34) * glow_corona + vec3(2.05, 1.45, 0.78) * sun_core;

	// Вытянутые закатные облака с золотым нижним краем и прохладным сине-фиолетовым верхом
	if (dir.y > 0.01) {
		vec2 uv_clouds = vec2(dir.x, dir.z * 0.55) / (dir.y + 0.14) * 1.05 + vec2(TIME * 0.005, TIME * 0.0015);
		float base_n = fbm3(uv_clouds);
		float streak_n = vnoise(vec2(uv_clouds.x * 2.4, uv_clouds.y * 5.2) - vec2(TIME * 0.008, 0.0));
		float cloud_density = clamp(base_n * 0.74 + streak_n * 0.32, 0.0, 1.15);

		float cloud_alpha = smoothstep(0.42, 0.70, cloud_density) * smoothstep(0.01, 0.14, dir.y) * (1.0 - smoothstep(0.62, 0.92, h) * 0.65);
		float sun_lit = pow(sun_dot, 1.8) * smoothstep(0.38, 0.80, cloud_density);

		vec3 cloud_shadow = mix(vec3(0.22, 0.24, 0.42), vec3(0.48, 0.25, 0.36), sun_spread);
		vec3 cloud_mid = mix(vec3(0.86, 0.44, 0.34), vec3(1.26, 0.56, 0.22), sun_spread);
		vec3 cloud_bright = vec3(1.42, 0.82, 0.34) + vec3(1.30, 0.70, 0.24) * sun_lit;

		vec3 cloud_final = mix(cloud_shadow, cloud_mid, smoothstep(0.42, 0.66, cloud_density));
		cloud_final = mix(cloud_final, cloud_bright, smoothstep(0.60, 0.90, cloud_density + sun_lit * 0.30));

		col = mix(col, cloud_final, clamp(cloud_alpha * 0.86, 0.0, 0.90));
	}

	COLOR = col;
}
"""
	var smat = ShaderMaterial.new(); smat.shader = sky_sh; sky.sky_material = smat; env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = 1.12; env.tonemap_white = 1.32
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_sky_contribution = 0.66
	env.glow_enabled = true; env.glow_hdr_threshold = 0.96; env.glow_hdr_scale = 1.85; env.glow_intensity = 0.98; env.glow_strength = 1.04; env.glow_bloom = 0.34
	env.fog_enabled = true; env.fog_light_color = Color(0.66, 0.46, 0.44); env.fog_density = 0.00045

	var we = WorldEnvironment.new(); we.environment = env; add_child(we)

	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-9.5, 22.0, 0.0); sun_light.light_color = Color(1.0, 0.68, 0.38); sun_light.light_energy = 2.45; sun_light.shadow_enabled = false
	add_child(sun_light)

func _init_noises() -> void:
	noise_height = FastNoiseLite.new(); noise_height.seed = randi(); noise_height.frequency = 0.0065; noise_height.fractal_octaves = 3
	noise_biome = FastNoiseLite.new(); noise_biome.seed = randi() + 500; noise_biome.frequency = 0.0035

var _reef_ridge_noise: FastNoiseLite = null

func _reef_ensure_ridge_noise() -> FastNoiseLite:
	if _reef_ridge_noise == null:
		_reef_ridge_noise = FastNoiseLite.new()
		_reef_ridge_noise.seed = 20261218
		_reef_ridge_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		_reef_ridge_noise.frequency = 0.0115
		_reef_ridge_noise.fractal_type = FastNoiseLite.FRACTAL_RIDGED
		_reef_ridge_noise.fractal_octaves = 4
	return _reef_ridge_noise

func get_terrain_height(x: float, z: float) -> float:
	var dist_center: float = Vector2(x, z).length()
	var island_mask: float = clampf(1.0 - pow(dist_center / (MAP_SIZE * 0.46), 2.35), -0.35, 1.0)
	var n_base: float = noise_height.get_noise_2d(x, z)
	var rn: FastNoiseLite = _reef_ensure_ridge_noise()
	var ridge_raw: float = rn.get_noise_2d(x * 0.85, z * 0.85)
	var ridge_peak: float = clampf((ridge_raw + 0.35) * 0.75, 0.0, 1.35)
	var macro_undulation: float = sin(x * 0.018 + cos(z * 0.014) * 1.4) * cos(z * 0.016 - sin(x * 0.012) * 1.2)
	var hill_mass: float = (n_base + 0.55) * 16.5 + pow(ridge_peak, 1.45) * 14.5 + macro_undulation * 4.2
	var h: float = hill_mass * island_mask
	return maxf(-3.4, h - 1.4)

func is_on_rust_road(x: float, z: float) -> bool:
	var d_ring = abs(Vector2(x - 16.0, z - 16.0).length() - 36.0)
	var d_diag = abs((x - 16.0) - (z - 16.0) * 0.75)
	return d_ring < 3.6 or d_diag < 3.2

func get_biome_color(x: float, z: float, h: float) -> Color:
	if is_on_rust_road(x, z) and h > 0.2: return Color(0.36, 0.34, 0.31)
	if h < 0.65: return Color(0.79, 0.71, 0.49)
	var b: float = noise_biome.get_noise_2d(x, z)
	if h > 13.5 or (b > 0.24 and h > 6.5):
		return Color(0.89, 0.93, 0.98)
	if h > 9.5:
		return Color(0.42, 0.44, 0.48)
	if b < -0.22:
		return Color(0.76, 0.58, 0.34)
	if b > -0.04:
		return Color(0.13, 0.37, 0.12)
	return Color(0.23, 0.42, 0.16)

func _build_terrain_and_roads() -> void:
	var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step = MAP_SIZE / float(TERRAIN_RES); var half = MAP_SIZE * 0.5
	for gz in range(TERRAIN_RES):
		for gx in range(TERRAIN_RES):
			var x0 = -half + gx * step; var z0 = -half + gz * step
			var x1 = x0 + step; var z1 = z0 + step
			var p00 = Vector3(x0, get_terrain_height(x0, z0), z0); var p10 = Vector3(x1, get_terrain_height(x1, z0), z0)
			var p01 = Vector3(x0, get_terrain_height(x0, z1), z1); var p11 = Vector3(x1, get_terrain_height(x1, z1), z1)
			st.set_color(get_biome_color(x0, z0, p00.y)); st.add_vertex(p00)
			st.set_color(get_biome_color(x1, z0, p10.y)); st.add_vertex(p10)
			st.set_color(get_biome_color(x0, z1, p01.y)); st.add_vertex(p01)
			st.set_color(get_biome_color(x1, z0, p10.y)); st.add_vertex(p10)
			st.set_color(get_biome_color(x1, z1, p11.y)); st.add_vertex(p11)
			st.set_color(get_biome_color(x0, z1, p01.y)); st.add_vertex(p01)
	st.generate_normals(); var terrain_mesh = st.commit()
	var t_mat = StandardMaterial3D.new(); t_mat.vertex_color_use_as_albedo = true; t_mat.roughness = 0.88; t_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var body = StaticBody3D.new(); var mi = MeshInstance3D.new(); mi.mesh = terrain_mesh; mi.material_override = t_mat
	var col = CollisionShape3D.new(); col.shape = terrain_mesh.create_trimesh_shape()
	body.add_child(mi); body.add_child(col); add_child(body)

func _build_detailed_barrel(is_red: bool = true) -> Node3D:
	var glb = _try_instantiate_glb("barrel")
	if glb != null: return glb
	var root = Node3D.new()
	var cyl = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = 0.34; cm.bottom_radius = 0.34; cm.height = 0.92; cm.radial_segments = 12
	cyl.mesh = cm; cyl.position.y = 0.46; cyl.material_override = _shared_mats["barrel_red"] if is_red else _shared_mats["barrel_blue"]
	cyl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(cyl)

	# Верхняя крышка и нижний цоколь
	var cap_mi = MeshInstance3D.new(); var cap_m = CylinderMesh.new(); cap_m.top_radius = 0.335; cap_m.bottom_radius = 0.345; cap_m.height = 0.04; cap_m.radial_segments = 12
	cap_mi.mesh = cap_m; cap_mi.position.y = 0.93; cap_mi.material_override = _shared_mats["gunmetal"]
	cap_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(cap_mi)

	var bung_mi = MeshInstance3D.new(); var bung_m = CylinderMesh.new(); bung_m.top_radius = 0.055; bung_m.bottom_radius = 0.055; bung_m.height = 0.04; bung_m.radial_segments = 8
	bung_mi.mesh = bung_m; bung_mi.position = Vector3(0.14, 0.95, 0.08); bung_mi.material_override = _shared_mats["steel"]
	bung_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(bung_mi)

	# Усиленные обручи и мелкие скобы/клёпки
	var ring_m = CylinderMesh.new(); ring_m.top_radius = 0.358; ring_m.bottom_radius = 0.358; ring_m.height = 0.065; ring_m.radial_segments = 12
	for ry in [0.16, 0.46, 0.76]:
		var rg = MeshInstance3D.new(); rg.mesh = ring_m; rg.position.y = ry; rg.material_override = _shared_mats["gunmetal"]
		rg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(rg)

	var clamp_m = BoxMesh.new(); clamp_m.size = Vector3(0.06, 0.11, 0.05)
	for ci in range(4):
		var ang := float(ci) * (TAU * 0.25) + 0.35
		var cl = MeshInstance3D.new(); cl.mesh = clamp_m
		cl.position = Vector3(cos(ang) * 0.365, 0.76, sin(ang) * 0.365)
		cl.rotation.y = -ang
		cl.material_override = _shared_mats["steel"]
		cl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(cl)
	return root

func _build_underground_turret() -> Node3D:
	var root = Node3D.new()
	var pod = MeshInstance3D.new(); var pm = CylinderMesh.new(); pm.top_radius = 0.38; pm.bottom_radius = 0.52; pm.height = 0.95; pm.radial_segments = 10
	pod.mesh = pm; pod.position.y = 0.48; pod.material_override = _shared_mats["gunmetal"]; root.add_child(pod)
	var head = MeshInstance3D.new(); var hm = BoxMesh.new(); hm.size = Vector3(0.46, 0.32, 0.56)
	head.mesh = hm; head.position.y = 1.02; head.material_override = _shared_mats["steel"]; root.add_child(head)
	var eye = MeshInstance3D.new(); var em = SphereMesh.new(); em.radius = 0.08; em.height = 0.16; em.radial_segments = 8; em.rings = 5
	eye.mesh = em; eye.position = Vector3(0.0, 1.04, 0.29); eye.material_override = _shared_mats["turret_red"]; root.add_child(eye)
	return root

func _build_cargo_ship_and_train() -> void:
	# Крупный детализированный карго-корабль на воде
	cargo_ship_node = Node3D.new()
	cargo_ship_node.scale = Vector3.ONE * 1.32
	var hull = MeshInstance3D.new(); var hm = BoxMesh.new(); hm.size = Vector3(10.2, 2.8, 29.0)
	hull.mesh = hm; hull.position.y = 0.5; hull.material_override = _shared_mats["barrel_red"]; cargo_ship_node.add_child(hull)
	var deck = MeshInstance3D.new(); var dm = BoxMesh.new(); dm.size = Vector3(10.6, 0.45, 29.4)
	deck.mesh = dm; deck.position.y = 2.0; deck.material_override = _shared_mats["gunmetal"]; cargo_ship_node.add_child(deck)
	var bow = MeshInstance3D.new(); var bowm = CylinderMesh.new(); bowm.top_radius = 5.1; bowm.bottom_radius = 3.0; bowm.height = 7.2; bowm.radial_segments = 4
	bow.mesh = bowm; bow.position = Vector3(0.0, 0.8, 17.5); bow.rotation.x = PI * 0.5; bow.rotation.y = PI * 0.25; bow.material_override = _shared_mats["barrel_red"]; cargo_ship_node.add_child(bow)
	var bridge = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(6.4, 4.2, 5.8)
	bridge.mesh = bm; bridge.position = Vector3(0.0, 4.1, -8.8); bridge.material_override = _shared_mats["steel"]; cargo_ship_node.add_child(bridge)
	var upper_b = MeshInstance3D.new(); var ubm = BoxMesh.new(); ubm.size = Vector3(5.2, 1.8, 4.0)
	upper_b.mesh = ubm; upper_b.position = Vector3(0.0, 6.8, -8.5); upper_b.material_override = _shared_mats["steel"]; cargo_ship_node.add_child(upper_b)

	var cont_mat_a = StandardMaterial3D.new(); cont_mat_a.albedo_color = Color(0.18, 0.46, 0.72); cont_mat_a.roughness = 0.55
	var cont_mat_b = StandardMaterial3D.new(); cont_mat_b.albedo_color = Color(0.78, 0.56, 0.16); cont_mat_b.roughness = 0.55
	var cont_mesh = BoxMesh.new(); cont_mesh.size = Vector3(2.5, 2.1, 6.4)
	var c_specs = [
		[Vector3(-2.4, 3.25, 2.5), cont_mat_a],
		[Vector3(2.4, 3.25, 2.5), cont_mat_b],
		[Vector3(-2.4, 3.25, 9.8), cont_mat_b],
		[Vector3(2.4, 3.25, 9.8), cont_mat_a],
		[Vector3(-2.4, 5.35, 2.5), cont_mat_b],
		[Vector3(2.4, 5.35, 9.8), cont_mat_a]
	]
	for cs in c_specs:
		var cm = MeshInstance3D.new()
		cm.mesh = cont_mesh
		cm.position = cs[0]
		cm.material_override = cs[1]
		cargo_ship_node.add_child(cm)

	var helipad = MeshInstance3D.new(); var hpm = CylinderMesh.new(); hpm.top_radius = 4.2; hpm.bottom_radius = 4.4; hpm.height = 0.25; hpm.radial_segments = 16
	helipad.mesh = hpm; helipad.position = Vector3(0.0, 2.28, -2.2); helipad.material_override = _shared_mats["steel"]; cargo_ship_node.add_child(helipad)

	var w_wing = MeshInstance3D.new(); var wwm = BoxMesh.new(); wwm.size = Vector3(9.8, 0.4, 1.6)
	w_wing.mesh = wwm; w_wing.position = Vector3(0.0, 5.8, -6.4); w_wing.material_override = _shared_mats["steel"]; cargo_ship_node.add_child(w_wing)

	var w_pipe_m = CylinderMesh.new(); w_pipe_m.top_radius = 0.20; w_pipe_m.bottom_radius = 0.22; w_pipe_m.height = 5.4; w_pipe_m.radial_segments = 8
	for wpx in [-3.1, 3.1]:
		var wp = MeshInstance3D.new(); wp.mesh = w_pipe_m; wp.position = Vector3(wpx, 4.0, -11.0); wp.material_override = _shared_mats["barrel_red"]; cargo_ship_node.add_child(wp)

	var w_cable_m = CylinderMesh.new(); w_cable_m.top_radius = 0.03; w_cable_m.bottom_radius = 0.03; w_cable_m.height = 4.8; w_cable_m.radial_segments = 4
	for wcx in [-0.5, 0.5]:
		var wc = MeshInstance3D.new(); wc.mesh = w_cable_m; wc.position = Vector3(wcx, 5.6, 6.2); wc.material_override = _shared_mats["gunmetal"]; cargo_ship_node.add_child(wc)
	add_child(cargo_ship_node)

	# Поезд (локомотив + вагон)
	train_car_node = Node3D.new()
	var loco = MeshInstance3D.new(); var lm = BoxMesh.new(); lm.size = Vector3(2.4, 2.6, 7.5)
	loco.mesh = lm; loco.position.y = 1.4; loco.material_override = _shared_mats["barrel_red"]; train_car_node.add_child(loco)
	var wagon = MeshInstance3D.new(); var wm = BoxMesh.new(); wm.size = Vector3(2.3, 1.9, 6.8)
	wagon.mesh = wm; wagon.position = Vector3(0.0, 1.1, -8.5); wagon.material_override = _shared_mats["steel"]; train_car_node.add_child(wagon)
	add_child(train_car_node)

func _build_cargo_train_and_underwater() -> void:
	_build_cargo_ship_and_train()
	# Подводная лаборатория (Underwater Lab) с отсеками, переходами, ящиками и турелями
	var ux = -150.0; var uz = 130.0; var uy = -1.6
	var u_root = Node3D.new(); u_root.position = Vector3(ux, uy, uz)
	var dome = MeshInstance3D.new(); var dm = CylinderMesh.new(); dm.top_radius = 6.8; dm.bottom_radius = 7.4; dm.height = 4.4; dm.radial_segments = 16
	dome.mesh = dm; dome.position.y = 2.1; dome.material_override = _shared_mats["steel"]; u_root.add_child(dome)

	var lab_mod_mat = StandardMaterial3D.new(); lab_mod_mat.albedo_color = Color(0.16, 0.34, 0.44); lab_mod_mat.metallic = 0.5; lab_mod_mat.roughness = 0.4
	var lab_glow_mat = StandardMaterial3D.new(); lab_glow_mat.albedo_color = Color(0.20, 0.88, 0.98); lab_glow_mat.emission_enabled = true; lab_glow_mat.emission = Color(0.20, 0.88, 0.98); lab_glow_mat.emission_energy_multiplier = 2.0
	var mod_mesh = BoxMesh.new(); mod_mesh.size = Vector3(4.6, 2.8, 4.6)
	var tube_mesh = CylinderMesh.new(); tube_mesh.top_radius = 0.9; tube_mesh.bottom_radius = 0.9; tube_mesh.height = 3.6; tube_mesh.radial_segments = 10

	var m_west = MeshInstance3D.new(); m_west.mesh = mod_mesh; m_west.position = Vector3(-7.6, 1.8, 0.0); m_west.material_override = lab_mod_mat; u_root.add_child(m_west)
	var m_east = MeshInstance3D.new(); m_east.mesh = mod_mesh; m_east.position = Vector3(7.6, 1.8, 0.0); m_east.material_override = lab_mod_mat; u_root.add_child(m_east)
	var t_west = MeshInstance3D.new(); t_west.mesh = tube_mesh; t_west.rotation.z = PI * 0.5; t_west.position = Vector3(-5.2, 1.8, 0.0); t_west.material_override = _shared_mats["steel"]; u_root.add_child(t_west)
	var t_east = MeshInstance3D.new(); t_east.mesh = tube_mesh; t_east.rotation.z = PI * 0.5; t_east.position = Vector3(5.2, 1.8, 0.0); t_east.material_override = _shared_mats["steel"]; u_root.add_child(t_east)
	var beacon_u = MeshInstance3D.new(); var bmu = SphereMesh.new(); bmu.radius = 0.45; bmu.height = 0.9; bmu.radial_segments = 8; bmu.rings = 5
	beacon_u.mesh = bmu; beacon_u.position = Vector3(0.0, 4.6, 0.0); beacon_u.material_override = lab_glow_mat; u_root.add_child(beacon_u)
	add_child(u_root)

	underground_turrets.clear()
	for off in [Vector2(-4.5, -3.5), Vector2(4.5, 3.5), Vector2(165.0 - ux, 125.0 - uz)]:
		var tur = _build_underground_turret()
		tur.position = Vector3(ux + off.x, maxf(0.2, get_terrain_height(ux + off.x, uz + off.y)), uz + off.y)
		add_child(tur); underground_turrets.append(tur)

	_spawn_loot_container(Vector3(ux, maxf(0.4, get_terrain_height(ux, uz)), uz), "Ящик Подводной Лаборатории", [
		{ "id": "ak47", "name": "АК-47", "type": "gun", "auto": true, "rate": 0.13, "power": 46, "recoil": 0.15, "ammo": 30, "mag_size": 30, "count": 1 },
		{ "id": "c4", "name": "C4 Рейд", "type": "raid_c4", "rate": 0.65, "raid_dmg": 550, "recoil": 0.10, "count": 2 },
		{ "id": "scrap", "name": "Скрап", "type": "res", "count": 160 }
	])

	# Морская нефтевышка (Oil Rig) с опорами, палубой, буровой вышкой и ящиком лута
	var ox = 165.0; var oz = 125.0; var oy = maxf(-0.4, get_terrain_height(ox, oz))
	var rig_root = Node3D.new(); rig_root.position = Vector3(ox, oy, oz)
	var leg_mesh = CylinderMesh.new(); leg_mesh.top_radius = 0.75; leg_mesh.bottom_radius = 1.05; leg_mesh.height = 6.2; leg_mesh.radial_segments = 10
	for lx in [-4.2, 4.2]:
		for lz in [-4.2, 4.2]:
			var leg = MeshInstance3D.new(); leg.mesh = leg_mesh; leg.position = Vector3(lx, 2.8, lz); leg.material_override = _shared_mats["gunmetal"]; rig_root.add_child(leg)
	var plat = MeshInstance3D.new(); var plm = BoxMesh.new(); plm.size = Vector3(11.6, 0.6, 11.6)
	plat.mesh = plm; plat.position = Vector3(0.0, 5.8, 0.0); plat.material_override = _shared_mats["steel"]; rig_root.add_child(plat)
	var derrick = MeshInstance3D.new(); var drm = CylinderMesh.new(); drm.top_radius = 0.55; drm.bottom_radius = 1.65; drm.height = 8.5; drm.radial_segments = 8
	derrick.mesh = drm; derrick.position = Vector3(-2.4, 10.2, -2.2); derrick.material_override = _shared_mats["barrel_red"]; rig_root.add_child(derrick)
	var flare = MeshInstance3D.new(); var flm = SphereMesh.new(); flm.radius = 0.6; flm.height = 1.2; flm.radial_segments = 8; flm.rings = 5
	var fl_mat = StandardMaterial3D.new(); fl_mat.albedo_color = Color(1.0, 0.42, 0.12); fl_mat.emission_enabled = true; fl_mat.emission = Color(1.0, 0.42, 0.12); fl_mat.emission_energy_multiplier = 2.6
	flare.mesh = flm; flare.position = Vector3(-2.4, 14.8, -2.2); flare.material_override = fl_mat; rig_root.add_child(flare)
	add_child(rig_root)

	_spawn_loot_container(Vector3(ox + 2.2, oy + 6.1, oz + 2.0), "Ящик Нефтевышки (Oil Rig)", [
		{ "id": "mp5", "name": "MP5", "type": "gun", "auto": true, "rate": 0.095, "power": 30, "recoil": 0.08, "ammo": 30, "mag_size": 30, "count": 1 },
		{ "id": "metal_ingot", "name": "Металл", "type": "res", "count": 120 },
		{ "id": "scrap", "name": "Скрап", "type": "res", "count": 180 }
	])

	_v31_build_copters_and_vehicle_props()

func _build_monuments_and_safe_city() -> void:
	var rt_mat = StandardMaterial3D.new(); rt_mat.albedo_color = Color(0.26, 0.29, 0.34); rt_mat.metallic = 0.55; rt_mat.roughness = 0.45
	var room_wall_mat = StandardMaterial3D.new(); room_wall_mat.albedo_color = Color(0.21, 0.23, 0.27); room_wall_mat.metallic = 0.45; room_wall_mat.roughness = 0.55
	var room_trim_mat = StandardMaterial3D.new(); room_trim_mat.albedo_color = Color(0.58, 0.34, 0.16); room_trim_mat.metallic = 0.2; room_trim_mat.roughness = 0.65
	var crate_wood_mat = StandardMaterial3D.new(); crate_wood_mat.albedo_color = Color(0.46, 0.30, 0.16); crate_wood_mat.roughness = 0.78
	var barrel_red_mat = StandardMaterial3D.new(); barrel_red_mat.albedo_color = Color(0.76, 0.18, 0.15); barrel_red_mat.metallic = 0.35; barrel_red_mat.roughness = 0.42
	var barrel_blue_mat = StandardMaterial3D.new(); barrel_blue_mat.albedo_color = Color(0.16, 0.42, 0.68); barrel_blue_mat.metallic = 0.35; barrel_blue_mat.roughness = 0.42

	var crate_mesh = BoxMesh.new(); crate_mesh.size = Vector3(1.15, 0.95, 1.15)
	var small_crate_mesh = BoxMesh.new(); small_crate_mesh.size = Vector3(0.82, 0.68, 0.82)
	var barrel_mesh = CylinderMesh.new(); barrel_mesh.top_radius = 0.44; barrel_mesh.bottom_radius = 0.44; barrel_mesh.height = 1.18; barrel_mesh.radial_segments = 12
	var wall_side_mesh = BoxMesh.new(); wall_side_mesh.size = Vector3(5.6, 2.8, 0.32)
	var wall_back_mesh = BoxMesh.new(); wall_back_mesh.size = Vector3(0.32, 2.8, 5.6)
	var door_pillar_mesh = BoxMesh.new(); door_pillar_mesh.size = Vector3(1.5, 2.8, 0.32)
	var roof_mesh = BoxMesh.new(); roof_mesh.size = Vector3(6.1, 0.26, 6.1)

	for i in range(MONUMENTS_RT.size()):
		var rt = MONUMENTS_RT[i]
		var rpos: Vector2 = rt["pos"]; var rt_y = maxf(-0.4, get_terrain_height(rpos.x, rpos.y))
		var rt_root = Node3D.new(); rt_root.position = Vector3(rpos.x, rt_y, rpos.y)

		# Основание площадки РТ
		var pad = MeshInstance3D.new(); var pm = CylinderMesh.new(); pm.top_radius = 7.4; pm.bottom_radius = 8.0; pm.height = 0.5; pm.radial_segments = 16
		pad.mesh = pm; pad.position.y = 0.25; pad.material_override = rt_mat; rt_root.add_child(pad)

		# Объёмная комната с открытым входом, задней и боковыми стенами + крышей
		var room_node = Node3D.new()
		room_node.position = Vector3(-2.6, 0.5, -2.2)
		room_node.rotation.y = float(i) * 0.45

		var w_back = MeshInstance3D.new(); w_back.mesh = wall_back_mesh; w_back.position = Vector3(-2.65, 1.4, 0.0); w_back.material_override = room_wall_mat; room_node.add_child(w_back)
		var w_left = MeshInstance3D.new(); w_left.mesh = wall_side_mesh; w_left.position = Vector3(0.0, 1.4, -2.65); w_left.material_override = room_wall_mat; room_node.add_child(w_left)
		var w_right = MeshInstance3D.new(); w_right.mesh = wall_side_mesh; w_right.position = Vector3(0.0, 1.4, 2.65); w_right.material_override = room_wall_mat; room_node.add_child(w_right)
		var d_left = MeshInstance3D.new(); d_left.mesh = door_pillar_mesh; d_left.position = Vector3(2.65, 1.4, -1.9); d_left.material_override = room_wall_mat; room_node.add_child(d_left)
		var d_right = MeshInstance3D.new(); d_right.mesh = door_pillar_mesh; d_right.position = Vector3(2.65, 1.4, 1.9); d_right.material_override = room_wall_mat; room_node.add_child(d_right)
		var roof = MeshInstance3D.new(); roof.mesh = roof_mesh; roof.position = Vector3(0.0, 2.93, 0.0); roof.material_override = room_trim_mat; room_node.add_child(roof)

		# Ящики внутри комнаты
		var room_c1 = MeshInstance3D.new(); room_c1.mesh = crate_mesh; room_c1.position = Vector3(-1.4, 0.48, -1.4); room_c1.material_override = crate_wood_mat; room_node.add_child(room_c1)
		var room_c2 = MeshInstance3D.new(); room_c2.mesh = small_crate_mesh; room_c2.position = Vector3(-1.4, 1.28, -1.4); room_c2.material_override = rt_mat; room_node.add_child(room_c2)
		var room_c3 = MeshInstance3D.new(); room_c3.mesh = crate_mesh; room_c3.position = Vector3(-1.4, 0.48, 1.3); room_c3.material_override = crate_wood_mat; room_node.add_child(room_c3)
		rt_root.add_child(room_node)

		# Вышка и маяк монумента
		var tower = MeshInstance3D.new(); var twm = CylinderMesh.new(); twm.top_radius = 0.65; twm.bottom_radius = 1.15; twm.height = 9.5; twm.radial_segments = 10
		tower.mesh = twm; tower.position = Vector3(1.8, 4.8, -1.8); tower.material_override = rt_mat; rt_root.add_child(tower)
		var beacon = MeshInstance3D.new(); var bcm = SphereMesh.new(); bcm.radius = 0.55; bcm.height = 1.1; bcm.radial_segments = 8; bcm.rings = 5
		var bmat = StandardMaterial3D.new(); bmat.albedo_color = rt["color"]; bmat.emission_enabled = true; bmat.emission = rt["color"]; bmat.emission_energy_multiplier = 2.2
		beacon.mesh = bcm; beacon.position = Vector3(1.8, 9.9, -1.8); beacon.material_override = bmat; rt_root.add_child(beacon)

		# Бочки и ящики вокруг площадки РТ
		var b_offsets = [Vector2(4.2, 0.8), Vector2(4.8, 1.8), Vector2(3.6, 2.2), Vector2(-4.4, 2.6), Vector2(-3.5, 3.3)]
		for b_i in range(b_offsets.size()):
			var bo = b_offsets[b_i]
			var barrel = MeshInstance3D.new()
			barrel.mesh = barrel_mesh
			barrel.position = Vector3(bo.x, 1.09, bo.y)
			barrel.material_override = barrel_red_mat if (b_i % 2 == 0) else barrel_blue_mat
			rt_root.add_child(barrel)

		var out_c1 = MeshInstance3D.new(); out_c1.mesh = crate_mesh; out_c1.position = Vector3(1.2, 0.98, 3.6); out_c1.material_override = crate_wood_mat; rt_root.add_child(out_c1)
		var out_c2 = MeshInstance3D.new(); out_c2.mesh = small_crate_mesh; out_c2.position = Vector3(2.4, 0.84, 3.4); out_c2.material_override = rt_mat; rt_root.add_child(out_c2)

		# Если это РТ Радар/Спутник или первое РТ — строим крупную купольную «Сферу» на опорах и танк
		if i == 0 or i == 4:
			var sp_dome := MeshInstance3D.new()
			var sp_dm := SphereMesh.new()
			sp_dm.radius = 4.2; sp_dm.height = 7.6; sp_dm.radial_segments = 12; sp_dm.rings = 7
			sp_dome.mesh = sp_dm; sp_dome.position = Vector3(-1.5, 6.2, -1.5); sp_dome.material_override = rt_mat
			sp_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rt_root.add_child(sp_dome)
			for sl_x in [-2.8, -0.2]:
				for sl_z in [-2.8, -0.2]:
					var leg_m_rt := CylinderMesh.new()
					leg_m_rt.top_radius = 0.28; leg_m_rt.bottom_radius = 0.36; leg_m_rt.height = 4.2; leg_m_rt.radial_segments = 6
					var leg_rt := MeshInstance3D.new()
					leg_rt.mesh = leg_m_rt; leg_rt.position = Vector3(sl_x, 2.5, sl_z); leg_rt.material_override = rt_mat
					leg_rt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					rt_root.add_child(leg_rt)
			if i == 4 and not is_instance_valid(_world_sphere_tank):
				var w_tank := Node3D.new()
				w_tank.position = Vector3(rpos.x + 6.5, rt_y + 0.5, rpos.y + 4.5)
				var w_hull := MeshInstance3D.new()
				var w_hm := BoxMesh.new(); w_hm.size = Vector3(2.4, 0.85, 4.0)
				w_hull.mesh = w_hm; w_hull.position.y = 0.75; w_hull.material_override = rt_mat
				w_hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				w_tank.add_child(w_hull)
				var w_tur := MeshInstance3D.new()
				var w_tm := BoxMesh.new(); w_tm.size = Vector3(1.75, 0.65, 2.0)
				w_tur.mesh = w_tm; w_tur.position = Vector3(0.0, 1.45, -0.1); w_tur.material_override = room_trim_mat
				w_tur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				w_tank.add_child(w_tur)
				var w_gun := MeshInstance3D.new()
				var w_gm := CylinderMesh.new(); w_gm.top_radius = 0.10; w_gm.bottom_radius = 0.14; w_gm.height = 2.6; w_gm.radial_segments = 8
				w_gun.mesh = w_gm; w_gun.position = Vector3(0.0, 1.5, -2.1); w_gun.rotation.x = PI * 0.5; w_gun.material_override = rt_mat
				w_gun.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				w_tank.add_child(w_gun)
				add_child(w_tank)
				_world_sphere_tank = w_tank

		add_child(rt_root)
		var rt_title = "Ящик: " + str(rt["name"])
		_spawn_loot_container(Vector3(rpos.x + 2.4, rt_y, rpos.y + 1.8), rt_title, [
			{ "id": "scrap", "name": "Скрап", "type": "res", "count": 75 },
			{ "id": "metal_ingot", "name": "Металл", "type": "res", "count": 50 },
			{ "id": "gunpowder", "name": "Порох", "type": "res", "count": 40 }
		])

	# Рейдовая база с укреплёнными стенами и лутом внутри (пробивается C4 / взрывчаткой)
	var rx = 52.0; var rz = -22.0; var ry = maxf(0.4, get_terrain_height(rx, rz))
	_spawn_raid_wall(Vector3(rx, ry + 1.5, rz - 2.0), Vector3(4.0, 3.0, 0.35), 400, "Рейд-Стена")
	_spawn_raid_wall(Vector3(rx + 2.0, ry + 1.5, rz), Vector3(0.35, 3.0, 4.0), 400, "Рейд-Стена")
	_spawn_loot_container(Vector3(rx, ry, rz), "Рейд-Сейф", [
		{ "id": "ak47", "name": "АК-47", "type": "gun", "auto": true, "rate": 0.13, "power": 46, "recoil": 0.15, "ammo": 30, "mag_size": 30, "count": 1 },
		{ "id": "scrap", "name": "Скрап", "type": "res", "count": 180 },
		{ "id": "metal_ingot", "name": "Металл", "type": "res", "count": 150 }
	])

	var sx = SAFE_ZONE_POS.x; var sz = SAFE_ZONE_POS.y; var sy = maxf(0.4, get_terrain_height(sx, sz))
	cutscene_camp_pos = Vector3(sx, sy + 1.1, sz)

	var wb1 = _build_detailed_workbench(1); wb1.position = Vector3(sx - 2.4, sy, sz + 1.4); add_child(wb1)
	var wb2 = _build_detailed_workbench(2); wb2.position = Vector3(sx + 0.0, sy, sz + 1.4); add_child(wb2)
	var wb3 = _build_detailed_workbench(3); wb3.position = Vector3(sx + 2.4, sy, sz + 1.4); add_child(wb3)
	var bag = _build_detailed_sleeping_bag(); bag.position = Vector3(sx - 3.6, sy, sz - 1.4); add_child(bag)
	var furnace_node = _spawn_interactive_furnace(Vector3(sx + 3.4, sy, sz - 1.2)); add_child(furnace_node)



	_reef_build_coastal_lighthouse()
	safe_turrets.clear()
# --- v146: Прибрежный маяк, кусты, деревья и каменные детали на карте ---
func _reef_build_coastal_lighthouse() -> void:
	var lx: float = 138.0
	var lz: float = -112.0
	var ly: float = maxf(0.4, get_terrain_height(lx, lz))
	var lh_root := Node3D.new()
	lh_root.name = "ReefCoastalLighthouse"
	lh_root.position = Vector3(lx, ly, lz)

	var base_mat := StandardMaterial3D.new()
	base_mat.albedo_color = Color(0.32, 0.34, 0.38)
	base_mat.roughness = 0.85

	var white_mat := StandardMaterial3D.new()
	white_mat.albedo_color = Color(0.90, 0.91, 0.94)
	white_mat.roughness = 0.65

	var red_mat := StandardMaterial3D.new()
	red_mat.albedo_color = Color(0.78, 0.20, 0.16)
	red_mat.roughness = 0.62

	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color(0.14, 0.16, 0.20)
	dark_mat.metallic = 0.45
	dark_mat.roughness = 0.45

	var lamp_mat := StandardMaterial3D.new()
	lamp_mat.albedo_color = Color(1.0, 0.82, 0.42)
	lamp_mat.emission_enabled = true
	lamp_mat.emission = Color(1.0, 0.68, 0.24)
	lamp_mat.emission_energy_multiplier = 3.2

	var plinth_m := CylinderMesh.new()
	plinth_m.top_radius = 4.6
	plinth_m.bottom_radius = 5.4
	plinth_m.height = 2.2
	plinth_m.radial_segments = 14
	var plinth := MeshInstance3D.new()
	plinth.mesh = plinth_m
	plinth.position.y = 1.1
	plinth.material_override = base_mat
	plinth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_root.add_child(plinth)

	var seg_heights := [4.6, 4.6, 4.6, 4.2]
	var seg_y: float = 2.2
	for s_i in range(seg_heights.size()):
		var sh: float = seg_heights[s_i]
		var t_prog: float = float(s_i) / float(seg_heights.size())
		var r_bot: float = lerpf(3.5, 2.1, t_prog)
		var r_top: float = lerpf(3.5, 2.1, float(s_i + 1) / float(seg_heights.size()))
		var seg_m := CylinderMesh.new()
		seg_m.top_radius = r_top
		seg_m.bottom_radius = r_bot
		seg_m.height = sh
		seg_m.radial_segments = 14
		var seg := MeshInstance3D.new()
		seg.mesh = seg_m
		seg.position.y = seg_y + sh * 0.5
		seg.material_override = white_mat if (s_i % 2 == 0) else red_mat
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lh_root.add_child(seg)
		seg_y += sh

	var deck_m := CylinderMesh.new()
	deck_m.top_radius = 2.75
	deck_m.bottom_radius = 2.55
	deck_m.height = 0.45
	deck_m.radial_segments = 14
	var deck := MeshInstance3D.new()
	deck.mesh = deck_m
	deck.position.y = seg_y + 0.22
	deck.material_override = dark_mat
	deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_root.add_child(deck)

	var lantern_m := CylinderMesh.new()
	lantern_m.top_radius = 1.35
	lantern_m.bottom_radius = 1.35
	lantern_m.height = 2.1
	lantern_m.radial_segments = 12
	var lantern := MeshInstance3D.new()
	lantern.mesh = lantern_m
	lantern.position.y = seg_y + 1.5
	lantern.material_override = lamp_mat
	lantern.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_root.add_child(lantern)

	var cap_m := CylinderMesh.new()
	cap_m.top_radius = 0.08
	cap_m.bottom_radius = 1.65
	cap_m.height = 1.6
	cap_m.radial_segments = 12
	var cap_mi := MeshInstance3D.new()
	cap_mi.mesh = cap_m
	cap_mi.position.y = seg_y + 3.3
	cap_mi.material_override = dark_mat
	cap_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_root.add_child(cap_mi)

	var light_n := OmniLight3D.new()
	light_n.position.y = seg_y + 1.5
	light_n.light_color = Color(1.0, 0.72, 0.30)
	light_n.light_energy = 4.5
	light_n.omni_range = 34.0
	lh_root.add_child(light_n)

	var rock_m := SphereMesh.new()
	rock_m.radius = 1.35
	rock_m.height = 1.45
	rock_m.radial_segments = 8
	rock_m.rings = 5
	var bush_m := SphereMesh.new()
	bush_m.radius = 0.85
	bush_m.height = 0.85
	bush_m.radial_segments = 8
	bush_m.rings = 5
	var bush_c_mat := StandardMaterial3D.new()
	bush_c_mat.albedo_color = Color(0.16, 0.40, 0.13)
	bush_c_mat.roughness = 0.82

	for k in range(10):
		var ang: float = float(k) * (TAU / 10.0)
		var rx_o: float = lx + cos(ang) * 7.5
		var rz_o: float = lz + sin(ang) * 7.5
		var ry_o: float = get_terrain_height(rx_o, rz_o)
		if k % 2 == 0:
			var rk := MeshInstance3D.new()
			rk.mesh = rock_m
			rk.position = Vector3(rx_o - lx, ry_o - ly + 0.35, rz_o - lz)
			rk.scale = Vector3(1.2, 0.75, 1.05)
			rk.material_override = base_mat
			rk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lh_root.add_child(rk)
		else:
			var bs := MeshInstance3D.new()
			bs.mesh = bush_m
			bs.position = Vector3(rx_o - lx, ry_o - ly + 0.30, rz_o - lz)
			bs.scale = Vector3(1.25, 0.85, 1.15)
			bs.material_override = bush_c_mat
			bs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lh_root.add_child(bs)

	add_child(lh_root)

func _spawn_raid_wall(pos: Vector3, sz: Vector3, hp: int, label_name: String) -> void:
	var body = StaticBody3D.new(); body.position = pos
	var col = CollisionShape3D.new(); var bs = BoxShape3D.new(); bs.size = sz; col.shape = bs; body.add_child(col)
	var mi = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = sz; mi.mesh = bm; mi.material_override = _shared_mats["steel"]; body.add_child(mi)
	body.set_meta("type", "raid_wall"); body.set_meta("hp", hp); body.set_meta("label_name", label_name)
	add_child(body); raid_targets.append(body)

func _build_detailed_workbench(level: int) -> Node3D:
	var glb = _try_instantiate_glb("workbench_l%d" % level)
	if glb != null: return glb
	var root = Node3D.new(); var top = MeshInstance3D.new(); var tm = BoxMesh.new(); tm.size = Vector3(1.5 + level * 0.1, 0.14, 1.0 + level * 0.05)
	top.mesh = tm; top.position.y = 0.88; top.material_override = _shared_mats["steel"] if level >= 2 else _shared_mats["wood"]; root.add_child(top)
	var lm = BoxMesh.new(); lm.size = Vector3(0.12, 0.84, 0.12)
	for lx in [-0.64, 0.64]:
		for lz in [-0.40, 0.40]:
			var leg = MeshInstance3D.new(); leg.mesh = lm; leg.position = Vector3(lx, 0.42, lz); leg.material_override = _shared_mats["steel"]; root.add_child(leg)
	return root

func _build_detailed_sleeping_bag() -> Node3D:
	var glb = _try_instantiate_glb("sleeping_bag")
	if glb != null: return glb
	var root = Node3D.new()
	var base = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(1.08, 0.16, 2.08); base.mesh = bm; base.position.y = 0.08; base.material_override = _shared_mats["fabric"]; root.add_child(base)
	var pillow = MeshInstance3D.new(); var pm = BoxMesh.new(); pm.size = Vector3(0.76, 0.14, 0.38); pillow.mesh = pm; pillow.position = Vector3(0.0, 0.19, -0.76); pillow.material_override = _shared_mats["pillow"]; root.add_child(pillow)
	return root

func _build_detailed_furnace() -> Node3D:
	var glb = _try_instantiate_glb("furnace")
	if glb != null: return glb
	var root = Node3D.new()
	var dome = MeshInstance3D.new(); var dm = CylinderMesh.new(); dm.top_radius = 0.36; dm.bottom_radius = 0.68; dm.height = 1.25; dm.radial_segments = 12; dome.mesh = dm; dome.position.y = 0.625; dome.material_override = _shared_mats["stone"]; root.add_child(dome)
	var fire = MeshInstance3D.new(); var fm = BoxMesh.new(); fm.size = Vector3(0.46, 0.38, 0.26); fire.mesh = fm; fire.position = Vector3(0.0, 0.34, 0.52); fire.material_override = _shared_mats["ember"]; root.add_child(fire)
	return root

func _build_detailed_crate() -> Node3D:
	var glb = _try_instantiate_glb("crate")
	if glb != null: return glb
	var root = Node3D.new()
	var box = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(1.26, 0.68, 0.80); box.mesh = bm; box.position.y = 0.34; box.material_override = _shared_mats["crate_wood"]; root.add_child(box)
	var lid = MeshInstance3D.new(); var lm = BoxMesh.new(); lm.size = Vector3(1.32, 0.10, 0.86); lid.mesh = lm; lid.position.y = 0.72; lid.material_override = _shared_mats["wood"]; root.add_child(lid)
	var strap = MeshInstance3D.new(); var sm = BoxMesh.new(); sm.size = Vector3(0.10, 0.78, 0.84); strap.mesh = sm; strap.position.y = 0.36; strap.material_override = _shared_mats["steel"]; root.add_child(strap)
	return root

func _build_detailed_syringe() -> Node3D:
	var glb = _try_instantiate_glb("medkit")
	if glb != null: return glb
	var root = Node3D.new()
	var barrel = MeshInstance3D.new(); var bm = CylinderMesh.new(); bm.top_radius = 0.034; bm.bottom_radius = 0.034; bm.height = 0.22; bm.radial_segments = 12; barrel.mesh = bm; barrel.rotation.x = PI * 0.5; barrel.position = Vector3(0.0, 0.0, -0.14); barrel.material_override = _shared_mats["glass"]; root.add_child(barrel)
	var fluid = MeshInstance3D.new(); var flm = CylinderMesh.new(); flm.top_radius = 0.026; flm.bottom_radius = 0.026; flm.height = 0.16; flm.radial_segments = 10; fluid.mesh = flm; fluid.rotation.x = PI * 0.5; fluid.position = Vector3(0.0, 0.0, -0.15); fluid.material_override = _shared_mats["med_red"]; root.add_child(fluid)
	var plunger_grp = Node3D.new(); var cap = MeshInstance3D.new(); var pm = CylinderMesh.new(); pm.top_radius = 0.028; pm.bottom_radius = 0.028; pm.height = 0.022; pm.radial_segments = 12; cap.mesh = pm; cap.rotation.x = PI * 0.5; cap.position = Vector3(0.0, 0.0, 0.055); cap.material_override = _shared_mats["med_red"]; plunger_grp.add_child(cap); root.add_child(plunger_grp)
	syringe_plunger = plunger_grp
	return root

func _build_detailed_bandage() -> Node3D:
	var glb = _try_instantiate_glb("bandage")
	if glb != null: return glb
	var root = Node3D.new()
	var roll = MeshInstance3D.new(); var rm = CylinderMesh.new(); rm.top_radius = 0.058; rm.bottom_radius = 0.058; rm.height = 0.09; rm.radial_segments = 14; roll.mesh = rm; roll.rotation.z = PI * 0.5; roll.position = Vector3(0.0, -0.01, -0.14); roll.material_override = _shared_mats["bandage"]; root.add_child(roll)
	return root

var _reef_unarmed_left_hand: Node3D = null
var _reef_unarmed_right_hand: Node3D = null
var _reef_airborne_prev: bool = false

func _reef_build_unarmed_hands() -> Node3D:
	var h_root := Node3D.new()
	var sleeve_mat := StandardMaterial3D.new()
	sleeve_mat.albedo_color = Color(0.26, 0.30, 0.22)
	sleeve_mat.roughness = 0.85

	var l_grp := Node3D.new()
	l_grp.position = Vector3(-0.18, -0.10, -0.24)
	l_grp.rotation = Vector3(deg_to_rad(14.0), deg_to_rad(12.0), deg_to_rad(-8.0))
	var l_arm := MeshInstance3D.new(); var la_m := BoxMesh.new(); la_m.size = Vector3(0.068, 0.068, 0.24)
	l_arm.mesh = la_m; l_arm.position = Vector3(0.0, 0.0, 0.08); l_arm.material_override = sleeve_mat
	l_grp.add_child(l_arm)
	var l_palm := MeshInstance3D.new(); var lp_m := BoxMesh.new(); lp_m.size = Vector3(0.072, 0.058, 0.085)
	l_palm.mesh = lp_m; l_palm.position = Vector3(0.0, -0.005, -0.05); l_palm.material_override = _shared_mats["skin"]
	l_grp.add_child(l_palm)
	h_root.add_child(l_grp)
	_reef_unarmed_left_hand = l_grp

	var r_grp := Node3D.new()
	r_grp.position = Vector3(0.18, -0.10, -0.24)
	r_grp.rotation = Vector3(deg_to_rad(14.0), deg_to_rad(-12.0), deg_to_rad(8.0))
	var r_arm := MeshInstance3D.new(); var ra_m := BoxMesh.new(); ra_m.size = Vector3(0.068, 0.068, 0.24)
	r_arm.mesh = ra_m; r_arm.position = Vector3(0.0, 0.0, 0.08); r_arm.material_override = sleeve_mat
	r_grp.add_child(r_arm)
	var r_palm := MeshInstance3D.new(); var rp_m := BoxMesh.new(); rp_m.size = Vector3(0.072, 0.058, 0.085)
	r_palm.mesh = rp_m; r_palm.position = Vector3(0.0, -0.005, -0.05); r_palm.material_override = _shared_mats["skin"]
	r_grp.add_child(r_palm)
	h_root.add_child(r_grp)
	_reef_unarmed_right_hand = r_grp

	return h_root

func _reef_build_rust_style_gun(wid: String) -> Node3D:
	var g_root := Node3D.new()

	var wrap_mat := StandardMaterial3D.new()
	wrap_mat.albedo_color = Color(0.76, 0.68, 0.54)
	wrap_mat.roughness = 0.90

	var tape_blue_mat := StandardMaterial3D.new()
	tape_blue_mat.albedo_color = Color(0.22, 0.44, 0.72)
	tape_blue_mat.roughness = 0.75

	var ak_orange_mat := StandardMaterial3D.new()
	ak_orange_mat.albedo_color = Color(0.88, 0.34, 0.12)
	ak_orange_mat.roughness = 0.52

	var len_body := 0.48 if wid == "rifle" else (0.42 if wid in ["ak47", "shotgun", "thompson"] else (0.30 if wid in ["mp5", "smg"] else 0.20))
	var body_mat: Material = _shared_mats["gunmetal"]
	if wid == "rifle":
		body_mat = wrap_mat
	elif wid == "mp5":
		body_mat = _shared_mats["gunmetal"]

	var body := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(0.064, 0.098, len_body)
	body.mesh = bm; body.material_override = body_mat
	g_root.add_child(body)

	# Цевьё и характерные накладки/обмотки по референсам
	var hg_len := len_body * (0.78 if wid == "thompson" else 0.68)
	var handguard := MeshInstance3D.new()
	var hgm := BoxMesh.new(); hgm.size = Vector3(0.070, 0.068, hg_len)
	handguard.mesh = hgm; handguard.position = Vector3(0.0, -0.008, -len_body * 0.52)
	if wid == "ak47":
		handguard.material_override = _shared_mats["wood"]
		for ri in range(3):
			var ring := MeshInstance3D.new()
			var r_m := BoxMesh.new(); r_m.size = Vector3(0.075, 0.074, 0.022)
			ring.mesh = r_m; ring.position = Vector3(0.0, -0.008, -len_body * 0.34 - float(ri) * 0.065)
			ring.material_override = ak_orange_mat
			g_root.add_child(ring)
	elif wid == "thompson":
		handguard.material_override = _shared_mats["wood"]
		var strap := MeshInstance3D.new()
		var st_m := BoxMesh.new(); st_m.size = Vector3(0.076, 0.074, 0.035)
		strap.mesh = st_m; strap.position = Vector3(0.0, -0.008, -len_body * 0.62)
		strap.material_override = wrap_mat
		g_root.add_child(strap)
	elif wid == "rifle":
		handguard.material_override = wrap_mat
		var cord := MeshInstance3D.new()
		var cd_m := BoxMesh.new(); cd_m.size = Vector3(0.076, 0.104, 0.032)
		cord.mesh = cd_m; cord.position = Vector3(0.0, 0.0, -0.08)
		cord.material_override = _shared_mats["wood"]
		g_root.add_child(cord)
	elif wid == "shotgun":
		handguard.material_override = _shared_mats["gunmetal"]
		var shell_tube := MeshInstance3D.new()
		var sh_m := CylinderMesh.new(); sh_m.top_radius = 0.016; sh_m.bottom_radius = 0.016; sh_m.height = 0.18; sh_m.radial_segments = 8
		shell_tube.mesh = sh_m; shell_tube.rotation.x = PI * 0.5; shell_tube.position = Vector3(0.0, -0.032, -len_body * 0.55)
		shell_tube.material_override = _shared_mats["wood"]
		g_root.add_child(shell_tube)
	else:
		handguard.material_override = _shared_mats["gunmetal"]
	g_root.add_child(handguard)

	# Прицельные элементы / верхняя планка
	var top_rail := MeshInstance3D.new()
	var trm := BoxMesh.new(); trm.size = Vector3(0.032, 0.022, len_body * 0.72)
	top_rail.mesh = trm; top_rail.position = Vector3(0.0, 0.056, -0.02)
	top_rail.material_override = _shared_mats["steel"]
	g_root.add_child(top_rail)

	# Ствол и дульные детали
	var brl_len := 0.42 if wid == "rifle" else (0.36 if wid == "ak47" else (0.26 if wid == "shotgun" else (0.20 if wid == "thompson" else 0.16)))
	var barrel := MeshInstance3D.new()
	var brm := CylinderMesh.new(); brm.top_radius = 0.017; brm.bottom_radius = 0.020; brm.height = brl_len; brm.radial_segments = 10
	barrel.mesh = brm; barrel.rotation.x = PI * 0.5; barrel.position = Vector3(0.0, 0.015, -len_body * 0.5 - brl_len * 0.5)
	barrel.material_override = _shared_mats["steel"]
	g_root.add_child(barrel)

	if wid == "rifle":
		var b_tape := MeshInstance3D.new()
		var bt_m := CylinderMesh.new(); bt_m.top_radius = 0.023; bt_m.bottom_radius = 0.023; bt_m.height = 0.034; bt_m.radial_segments = 10
		b_tape.mesh = bt_m; b_tape.rotation.x = PI * 0.5; b_tape.position = Vector3(0.0, 0.015, -len_body * 0.5 - brl_len * 0.72)
		b_tape.material_override = tape_blue_mat
		g_root.add_child(b_tape)

	var muzzle := MeshInstance3D.new()
	var mzm := CylinderMesh.new(); mzm.top_radius = 0.025; mzm.bottom_radius = 0.024; mzm.height = 0.068; mzm.radial_segments = 10
	muzzle.mesh = mzm; muzzle.rotation.x = PI * 0.5; muzzle.position = Vector3(0.0, 0.015, -len_body * 0.5 - brl_len - 0.02)
	muzzle.material_override = ak_orange_mat if wid == "ak47" else _shared_mats["gunmetal"]
	g_root.add_child(muzzle)

	# Приклад по силуэту оружия (лопатообразный у АК-47, скелетный у Томпсона и винтовки, массивный в ткани у дробовика)
	if wid == "ak47":
		var strut := MeshInstance3D.new(); var st_m := BoxMesh.new(); st_m.size = Vector3(0.034, 0.034, 0.14)
		strut.mesh = st_m; strut.position = Vector3(0.0, -0.015, len_body * 0.5 + 0.06); strut.material_override = tape_blue_mat
		g_root.add_child(strut)
		var paddle := MeshInstance3D.new(); var pd_m := BoxMesh.new(); pd_m.size = Vector3(0.036, 0.145, 0.11)
		paddle.mesh = pd_m; paddle.position = Vector3(0.0, -0.055, len_body * 0.5 + 0.15); paddle.rotation.x = 0.24; paddle.material_override = ak_orange_mat
		g_root.add_child(paddle)
	elif wid in ["thompson", "rifle"]:
		var top_bar := MeshInstance3D.new(); var tb_m := BoxMesh.new(); tb_m.size = Vector3(0.026, 0.024, 0.18)
		top_bar.mesh = tb_m; top_bar.position = Vector3(0.0, 0.022, len_body * 0.5 + 0.09); top_bar.material_override = _shared_mats["steel"]
		g_root.add_child(top_bar)
		var bot_bar := MeshInstance3D.new(); var bb_m := BoxMesh.new(); bb_m.size = Vector3(0.026, 0.024, 0.16)
		bot_bar.mesh = bb_m; bot_bar.position = Vector3(0.0, -0.088, len_body * 0.5 + 0.08); bot_bar.rotation.x = -0.18; bot_bar.material_override = _shared_mats["steel"]
		g_root.add_child(bot_bar)
		var butt_p := MeshInstance3D.new(); var bp_m := BoxMesh.new(); bp_m.size = Vector3(0.030, 0.125, 0.032)
		butt_p.mesh = bp_m; butt_p.position = Vector3(0.0, -0.035, len_body * 0.5 + 0.17); butt_p.material_override = _shared_mats["wood"]
		g_root.add_child(butt_p)
	elif wid == "shotgun":
		var stock := MeshInstance3D.new(); var skm := BoxMesh.new(); skm.size = Vector3(0.058, 0.135, 0.25)
		stock.mesh = skm; stock.position = Vector3(0.0, -0.045, len_body * 0.5 + 0.11); stock.rotation.x = 0.22; stock.material_override = wrap_mat
		g_root.add_child(stock)
	else:
		var stock := MeshInstance3D.new(); var skm := BoxMesh.new(); skm.size = Vector3(0.048, 0.105, 0.19)
		stock.mesh = skm; stock.position = Vector3(0.0, -0.025, len_body * 0.5 + 0.09); stock.material_override = _shared_mats["gunmetal"]
		g_root.add_child(stock)

	# Пистолетная рукоятка
	var p_grip := MeshInstance3D.new()
	var pgm := BoxMesh.new(); pgm.size = Vector3(0.042, 0.115, 0.056)
	p_grip.mesh = pgm; p_grip.position = Vector3(0.0, -0.095, len_body * 0.22); p_grip.rotation.x = 0.26
	p_grip.material_override = _shared_mats["wood"] if wid in ["ak47", "thompson", "rifle"] else _shared_mats["gunmetal"]
	g_root.add_child(p_grip)

	# Магазин или барабан револьвера
	if wid in ["ak47", "mp5", "smg", "thompson", "rifle"]:
		var mag := MeshInstance3D.new()
		var mgm := BoxMesh.new(); mgm.size = Vector3(0.040, 0.175, 0.068)
		mag.mesh = mgm; mag.position = Vector3(0.0, -0.11, -0.05)
		mag.rotation.x = -0.34 if wid in ["ak47", "mp5", "smg"] else -0.12
		mag.material_override = _shared_mats["steel"]
		g_root.add_child(mag)
	elif wid == "revolver":
		var cyl := MeshInstance3D.new()
		var clm := CylinderMesh.new(); clm.top_radius = 0.032; clm.bottom_radius = 0.032; clm.height = 0.065; clm.radial_segments = 8
		cyl.mesh = clm; cyl.rotation.x = PI * 0.5; cyl.position = Vector3(0.0, 0.005, -0.05)
		cyl.material_override = _shared_mats["steel"]
		g_root.add_child(cyl)

	return g_root

var _reef_cached_gun_templates: Dictionary = {}
var _reef_fx_cap_max: int = 36
var _reef_opt_tick_acc: float = 0.0

func _reef_get_cached_gun_template(wid: String) -> Node3D:
	if not _reef_cached_gun_templates.has(wid) or not is_instance_valid(_reef_cached_gun_templates[wid]):
		var tpl := _reef_build_mega_detailed_gun(wid)
		_reef_cached_gun_templates[wid] = tpl
		return tpl
	var cached: Node3D = _reef_cached_gun_templates[wid]
	var inst: Node3D = cached.duplicate()
	_reef_enable_gun_sun_and_shadows(inst)
	return inst

func _reef_top_level_opt_step(delta: float) -> void:
	_reef_opt_tick_acc += delta
	if _reef_opt_tick_acc >= 0.25:
		_reef_opt_tick_acc = 0.0
		while _reef_fx_items.size() > _reef_fx_cap_max:
			var oldest: Dictionary = _reef_fx_items[0]
			var old_n: Node3D = oldest.get("node", null)
			if is_instance_valid(old_n):
				old_n.queue_free()
			_reef_fx_items.remove_at(0)

func _reef_create_sun_specular_mat(base_col: Color, met: float = 0.72, rough: float = 0.34, rim_val: float = 0.32) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = base_col
	m.metallic = clampf(met, 0.0, 1.0)
	m.roughness = clampf(rough, 0.06, 0.98)
	m.rim_enabled = true
	m.rim = clampf(rim_val, 0.0, 1.0)
	m.rim_tint = 0.65
	return m

func _reef_enable_gun_sun_and_shadows(gun_root: Node3D) -> void:
	if not is_instance_valid(gun_root):
		return
	for ch in gun_root.get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var sun_glint := OmniLight3D.new()
	sun_glint.name = "GunSunGlintLight"
	sun_glint.position = Vector3(0.28, 0.34, -0.22)
	sun_glint.light_color = Color(1.0, 0.90, 0.72)
	sun_glint.light_energy = 0.45
	sun_glint.omni_range = 1.6
	sun_glint.shadow_enabled = false
	gun_root.add_child(sun_glint)

func _reef_build_mega_detailed_gun(wid: String) -> Node3D:
	var g_root := _reef_build_rust_style_gun(wid)

	var steel_glint := _reef_create_sun_specular_mat(Color(0.76, 0.79, 0.84), 0.88, 0.24, 0.42)
	var gunmetal_glint := _reef_create_sun_specular_mat(Color(0.22, 0.24, 0.28), 0.82, 0.32, 0.35)
	var wood_glint := _reef_create_sun_specular_mat(Color(0.46, 0.25, 0.12), 0.14, 0.62, 0.24)
	var orange_glint := _reef_create_sun_specular_mat(Color(0.92, 0.36, 0.12), 0.45, 0.38, 0.35)
	var blue_glint := _reef_create_sun_specular_mat(Color(0.20, 0.46, 0.78), 0.40, 0.42, 0.32)

	var len_body := 0.48 if wid == "rifle" else (0.42 if wid in ["ak47", "shotgun", "thompson"] else (0.30 if wid in ["mp5", "smg"] else 0.20))
	var brl_len := 0.42 if wid == "rifle" else (0.36 if wid == "ak47" else (0.26 if wid == "shotgun" else (0.20 if wid == "thompson" else 0.16)))

	# 1. Окно выброса гильз, переводчик огня, спусковой крючок и спусковая скоба
	var eject_port := MeshInstance3D.new()
	var ep_m := BoxMesh.new(); ep_m.size = Vector3(0.012, 0.036, 0.068)
	eject_port.mesh = ep_m; eject_port.position = Vector3(0.033, 0.012, -0.02); eject_port.material_override = gunmetal_glint
	g_root.add_child(eject_port)

	var selector := MeshInstance3D.new()
	var sl_m := BoxMesh.new(); sl_m.size = Vector3(0.014, 0.012, 0.034)
	selector.mesh = sl_m; selector.position = Vector3(0.036, 0.014, 0.055); selector.material_override = steel_glint
	g_root.add_child(selector)

	var trigger_guard := MeshInstance3D.new()
	var tg_m := BoxMesh.new(); tg_m.size = Vector3(0.024, 0.034, 0.058)
	trigger_guard.mesh = tg_m; trigger_guard.position = Vector3(0.0, -0.058, len_body * 0.12); trigger_guard.material_override = gunmetal_glint
	g_root.add_child(trigger_guard)

	var trigger_blade := MeshInstance3D.new()
	var tb_m := BoxMesh.new(); tb_m.size = Vector3(0.010, 0.024, 0.012)
	trigger_blade.mesh = tb_m; trigger_blade.position = Vector3(0.0, -0.052, len_body * 0.11); trigger_blade.rotation.x = 0.25; trigger_blade.material_override = steel_glint
	g_root.add_child(trigger_blade)

	# 2. Заклёпки / штифты вдоль ствольной коробки
	for pin_i in range(4):
		var pin := MeshInstance3D.new()
		var pn_m := CylinderMesh.new(); pn_m.top_radius = 0.0055; pn_m.bottom_radius = 0.0055; pn_m.height = 0.072; pn_m.radial_segments = 6
		pin.mesh = pn_m; pin.rotation.z = PI * 0.5
		pin.position = Vector3(0.0, 0.022 if pin_i % 2 == 0 else -0.022, -len_body * 0.30 + float(pin_i) * 0.065)
		pin.material_override = steel_glint
		g_root.add_child(pin)

	# 3. Целик, мушка и защитные ушки мушки
	var rear_sight := MeshInstance3D.new()
	var rs_m := BoxMesh.new(); rs_m.size = Vector3(0.028, 0.018, 0.020)
	rear_sight.mesh = rs_m; rear_sight.position = Vector3(0.0, 0.074, 0.03); rear_sight.material_override = steel_glint
	g_root.add_child(rear_sight)

	var front_sight := MeshInstance3D.new()
	var fs_m := BoxMesh.new(); fs_m.size = Vector3(0.010, 0.024, 0.014)
	front_sight.mesh = fs_m; front_sight.position = Vector3(0.0, 0.036, -len_body * 0.5 - brl_len + 0.02); front_sight.material_override = steel_glint
	g_root.add_child(front_sight)

	# 4. Рёбра на цевье / рукоятке / прикладе
	for rib_i in range(5):
		var rib := MeshInstance3D.new()
		var rb_m := BoxMesh.new(); rb_m.size = Vector3(0.074, 0.010, 0.012)
		rib.mesh = rb_m
		rib.position = Vector3(0.0, -0.008, -len_body * 0.28 - float(rib_i) * 0.038)
		rib.material_override = orange_glint if wid == "ak47" else wood_glint
		g_root.add_child(rib)

	for g_rib in range(3):
		var grip_band := MeshInstance3D.new()
		var gb_m := BoxMesh.new(); gb_m.size = Vector3(0.046, 0.012, 0.060)
		grip_band.mesh = gb_m
		grip_band.position = Vector3(0.0, -0.078 - float(g_rib) * 0.022, len_body * 0.22 + float(g_rib) * 0.006)
		grip_band.rotation.x = 0.26
		grip_band.material_override = blue_glint if wid == "ak47" else steel_glint
		g_root.add_child(grip_band)

	# 5. Пятка магазина или каморы барабана револьвера
	if wid in ["ak47", "mp5", "smg", "thompson", "rifle"]:
		var mag_base := MeshInstance3D.new()
		var mb_m := BoxMesh.new(); mb_m.size = Vector3(0.046, 0.020, 0.076)
		mag_base.mesh = mb_m; mag_base.position = Vector3(0.0, -0.195, -0.02); mag_base.rotation.x = -0.34 if wid in ["ak47", "mp5", "smg"] else -0.12
		mag_base.material_override = gunmetal_glint
		g_root.add_child(mag_base)
	elif wid == "revolver":
		for ch_i in range(6):
			var ang := float(ch_i) * (TAU / 6.0)
			var flute := MeshInstance3D.new()
			var fl_m := CylinderMesh.new(); fl_m.top_radius = 0.007; fl_m.bottom_radius = 0.007; fl_m.height = 0.056; fl_m.radial_segments = 6
			flute.mesh = fl_m; flute.rotation.x = PI * 0.5
			flute.position = Vector3(cos(ang) * 0.022, 0.005 + sin(ang) * 0.022, -0.05)
			flute.material_override = steel_glint
			g_root.add_child(flute)

	# 6. Прорези дульного тормоза / пламегасителя
	for slot_i in range(2):
		var slot := MeshInstance3D.new()
		var slt_m := BoxMesh.new(); slt_m.size = Vector3(0.056, 0.009, 0.010)
		slot.mesh = slt_m
		slot.position = Vector3(0.0, 0.015, -len_body * 0.5 - brl_len - 0.005 - float(slot_i) * 0.022)
		slot.material_override = steel_glint
		g_root.add_child(slot)

	_reef_attach_dense_micro_details(wid, g_root)
	_reef_enable_gun_sun_and_shadows(g_root)
	return g_root

func _reef_add_detail_mesh(parent: Node3D, m: Mesh, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO, cast_sh: bool = false) -> void:
	if not is_instance_valid(parent):
		return
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

func _reef_attach_dense_micro_details(wid: String, g_root: Node3D) -> void:
	if not is_instance_valid(g_root):
		return
	var m_steel := _reef_create_sun_specular_mat(Color(0.80, 0.83, 0.88), 0.90, 0.22, 0.45)
	var m_dark := _reef_create_sun_specular_mat(Color(0.18, 0.20, 0.24), 0.82, 0.34, 0.32)
	var m_brass := _reef_create_sun_specular_mat(Color(0.88, 0.68, 0.24), 0.88, 0.26, 0.38)
	var m_wood := _reef_create_sun_specular_mat(Color(0.45, 0.24, 0.11), 0.14, 0.64, 0.22)
	var m_orange := _reef_create_sun_specular_mat(Color(0.94, 0.36, 0.12), 0.45, 0.36, 0.36)
	var m_blue := _reef_create_sun_specular_mat(Color(0.20, 0.48, 0.80), 0.42, 0.40, 0.34)

	var b_pin := CylinderMesh.new(); b_pin.top_radius = 0.0045; b_pin.bottom_radius = 0.0045; b_pin.height = 0.078; b_pin.radial_segments = 6
	var b_notch := BoxMesh.new(); b_notch.size = Vector3(0.076, 0.007, 0.007)
	var b_grip_slat := BoxMesh.new(); b_grip_slat.size = Vector3(0.049, 0.007, 0.062)
	var b_rail_tooth := BoxMesh.new(); b_rail_tooth.size = Vector3(0.036, 0.008, 0.008)
	var b_cartridge := CylinderMesh.new(); b_cartridge.top_radius = 0.0055; b_cartridge.bottom_radius = 0.006; b_cartridge.height = 0.024; b_cartridge.radial_segments = 6

	var len_body := 0.48 if wid == "rifle" else (0.42 if wid in ["ak47", "shotgun", "thompson"] else (0.30 if wid in ["mp5", "smg"] else 0.20))
	var brl_len := 0.42 if wid == "rifle" else (0.36 if wid == "ak47" else (0.26 if wid == "shotgun" else (0.20 if wid == "thompson" else 0.16)))

	# Плотный ряд заклёпок и винтов вдоль корпуса и ствольной коробки
	for i in range(10):
		var z_off := -len_body * 0.46 + float(i) * (len_body * 0.92 / 9.0)
		var y_off := 0.036 if (i % 2 == 0) else -0.036
		_reef_add_detail_mesh(g_root, b_pin, m_brass if (i % 3 == 0) else m_steel, Vector3(0.0, y_off, z_off), Vector3(0.0, 0.0, PI * 0.5), false)

	# Насечки и рёбра вдоль цевья
	for j in range(12):
		var z_hg := -len_body * 0.22 - float(j) * 0.020
		var col_hg: Material = m_orange if (wid == "ak47" and j % 3 == 0) else (m_blue if (wid == "rifle" and j > 8) else m_dark)
		_reef_add_detail_mesh(g_root, b_notch, col_hg, Vector3(0.0, -0.010, z_hg), Vector3.ZERO, false)

	# Зубцы верхней планки / прицельной направляющей
	for k in range(11):
		var z_tr := -len_body * 0.36 + float(k) * 0.032
		_reef_add_detail_mesh(g_root, b_rail_tooth, m_steel, Vector3(0.0, 0.072, z_tr), Vector3.ZERO, false)

	# Поперечные накладки/насечки на пистолетной рукоятке
	for g in range(8):
		var t_g := float(g) / 7.0
		var p_g := Vector3(0.0, lerpf(-0.055, -0.142, t_g), len_body * 0.22 + t_g * 0.025)
		_reef_add_detail_mesh(g_root, b_grip_slat, m_wood if (g % 2 == 0) else m_dark, p_g, Vector3(0.26, 0.0, 0.0), false)

	# Детали магазина или барабана + патроны
	if wid in ["ak47", "mp5", "smg", "thompson", "rifle"]:
		for m_i in range(6):
			var mp := float(m_i) / 5.0
			var m_pos := Vector3(0.0, lerpf(-0.06, -0.185, mp), -0.05 - mp * 0.035)
			_reef_add_detail_mesh(g_root, b_notch, m_brass if (m_i == 0) else m_steel, m_pos, Vector3(-0.32 if wid in ["ak47", "mp5", "smg"] else -0.12, 0.0, 0.0), false)
	elif wid == "revolver":
		for c_i in range(6):
			var ang := float(c_i) * (TAU / 6.0)
			var c_pos := Vector3(cos(ang) * 0.017, 0.005 + sin(ang) * 0.017, -0.082)
			_reef_add_detail_mesh(g_root, b_cartridge, m_brass, c_pos, Vector3(PI * 0.5, 0.0, 0.0), false)

	# Кольца и муфта вдоль ствола
	for b_i in range(6):
		var bp := float(b_i) / 5.0
		var bz := -len_body * 0.5 - 0.02 - bp * (brl_len - 0.02)
		_reef_add_detail_mesh(g_root, b_notch, m_blue if (wid == "rifle" and b_i == 4) else m_steel, Vector3(0.0, 0.015, bz), Vector3.ZERO, false)


var _reef_craft_popup_lbl: Label = null
var _reef_craft_popup_timer: float = 0.0

func _reef_show_craft_above_stats(item_name: String, cnt: int) -> void:
	if not is_instance_valid(_reef_craft_popup_lbl):
		return
	_reef_craft_popup_lbl.text = "%s +%d" % [item_name, maxi(1, cnt)]
	_reef_craft_popup_lbl.visible = true
	_reef_craft_popup_timer = 1.65

func _reef_tick_craft_popup(delta: float) -> void:
	if _reef_craft_popup_timer > 0.0:
		_reef_craft_popup_timer -= delta
		if _reef_craft_popup_timer <= 0.0 and is_instance_valid(_reef_craft_popup_lbl):
			_reef_craft_popup_lbl.visible = false

var _reef_biome_ground_built: bool = false
var _reef_biome_mat_cache: Dictionary = {}
var _reef_ground_col_shapes: Dictionary = {}
var _reef_item_icon_cache: Dictionary = {}
var _reef_mega_opt_initialized: bool = false
var _reef_mega_opt_timer: float = 0.0
var _reef_mega_cull_cursor: int = 0

func _reef_get_ground_mat(key: String, col: Color, met: float, rough: float, rim_v: float = 0.25) -> StandardMaterial3D:
	if _reef_biome_mat_cache.has(key) and _reef_biome_mat_cache[key] != null:
		return _reef_biome_mat_cache[key]
	var m: StandardMaterial3D = _reef_create_sun_specular_mat(col, met, rough, rim_v)
	_reef_biome_mat_cache[key] = m
	return m

func _reef_get_terrain_normal(x: float, z: float) -> Vector3:
	var eps: float = 0.65
	var h_l: float = get_terrain_height(x - eps, z)
	var h_r: float = get_terrain_height(x + eps, z)
	var h_d: float = get_terrain_height(x, z - eps)
	var h_u: float = get_terrain_height(x, z + eps)
	return Vector3(h_l - h_r, 2.0 * eps, h_d - h_u).normalized()

func _reef_align_node_to_terrain(node_3d: Node3D, x: float, z: float, sink_offset: float, align_slope: float = 0.85) -> void:
	var gy: float = get_terrain_height(x, z)
	var nrm: Vector3 = _reef_get_terrain_normal(x, z)
	var blended_up: Vector3 = Vector3.UP.lerp(nrm, clampf(align_slope, 0.0, 1.0)).normalized()
	var yaw: float = node_3d.rotation.y
	var fwd_raw: Vector3 = Vector3(sin(yaw), 0.0, cos(yaw))
	var right_v: Vector3 = blended_up.cross(fwd_raw).normalized()
	if right_v.length_squared() < 0.0001:
		right_v = Vector3.RIGHT
	var fwd_v: Vector3 = right_v.cross(blended_up).normalized()
	var b: Basis = Basis(right_v, blended_up, fwd_v)
	node_3d.global_transform = Transform3D(b, Vector3(x, gy - sink_offset, z))

func _reef_get_box_col_shape(sz: Vector3) -> BoxShape3D:
	var key: String = "%.3f_%.3f_%.3f" % [sz.x, sz.y, sz.z]
	if _reef_ground_col_shapes.has(key) and _reef_ground_col_shapes[key] != null:
		return _reef_ground_col_shapes[key]
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(maxf(0.18, sz.x), maxf(0.18, sz.y), maxf(0.18, sz.z))
	_reef_ground_col_shapes[key] = bs
	return bs

func _reef_attach_solid_body(holder: Node3D, mesh_res: Mesh, mat_res: StandardMaterial3D, x: float, z: float, sc: Vector3, sink_offset: float, yaw_deg: float, align_slope: float, with_collision: bool) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 1
	body.rotation.y = deg_to_rad(yaw_deg)
	_reef_align_node_to_terrain(body, x, z, sink_offset, align_slope)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh_res
	mi.material_override = mat_res
	mi.scale = sc
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	body.add_child(mi)
	if with_collision:
		var col: CollisionShape3D = CollisionShape3D.new()
		var raw_ext: Vector3 = mesh_res.get_aabb().size * sc
		col.shape = _reef_get_box_col_shape(Vector3(absf(raw_ext.x) * 0.95, absf(raw_ext.y) * 0.95, absf(raw_ext.z) * 0.95))
		body.add_child(col)
	holder.add_child(body)

func _reef_populate_ground_details_once() -> void:
	if _reef_biome_ground_built:
		return
	_reef_biome_ground_built = true
	var holder: Node3D = Node3D.new()
	holder.name = "ReefBiomeGroundDetails"
	add_child(holder)
	var m_sand_dark: StandardMaterial3D = _reef_get_ground_mat("sand_d", Color(0.68, 0.50, 0.27), 0.0, 0.92, 0.20)
	var m_sand_light: StandardMaterial3D = _reef_get_ground_mat("sand_l", Color(0.84, 0.67, 0.40), 0.0, 0.88, 0.28)
	var m_dry_wood: StandardMaterial3D = _reef_get_ground_mat("dry_w", Color(0.38, 0.27, 0.16), 0.0, 0.86, 0.18)
	var m_moss_dark: StandardMaterial3D = _reef_get_ground_mat("moss_d", Color(0.11, 0.24, 0.09), 0.0, 0.85, 0.26)
	var m_leaf_bright: StandardMaterial3D = _reef_get_ground_mat("leaf_b", Color(0.19, 0.44, 0.14), 0.04, 0.72, 0.34)
	var m_root_wet: StandardMaterial3D = _reef_get_ground_mat("root_w", Color(0.24, 0.15, 0.09), 0.0, 0.82, 0.22)
	var m_snow_drift: StandardMaterial3D = _reef_get_ground_mat("snow_dr", Color(0.88, 0.93, 0.98), 0.02, 0.78, 0.36)
	var m_ice_glint: StandardMaterial3D = _reef_get_ground_mat("ice_gl", Color(0.64, 0.84, 0.98), 0.55, 0.20, 0.48)
	var m_winter_stone: StandardMaterial3D = _reef_get_ground_mat("w_stone", Color(0.25, 0.29, 0.35), 0.12, 0.80, 0.26)
	var m_hummock: BoxMesh = BoxMesh.new(); m_hummock.size = Vector3(0.95, 0.24, 0.82)
	var m_pebble: BoxMesh = BoxMesh.new(); m_pebble.size = Vector3(0.46, 0.26, 0.38)
	var m_blade: BoxMesh = BoxMesh.new(); m_blade.size = Vector3(0.16, 0.46, 0.06)
	var m_root_seg: CylinderMesh = CylinderMesh.new(); m_root_seg.top_radius = 0.08; m_root_seg.bottom_radius = 0.12; m_root_seg.height = 1.35; m_root_seg.radial_segments = 6
	var rng: RandomNumberGenerator = RandomNumberGenerator.new(); rng.seed = 20261217
	for i in range(95):
		var ang: float = rng.randf_range(PI * 0.55, PI * 1.05); var rad: float = rng.randf_range(38.0, 145.0)
		var gx: float = cos(ang) * rad; var gz: float = sin(ang) * rad
		if get_terrain_height(gx, gz) < 0.5: continue
		var pick: int = i % 3
		if pick == 0: _reef_attach_solid_body(holder, m_hummock, m_sand_light if (i % 2 == 0) else m_sand_dark, gx, gz, Vector3(rng.randf_range(0.85, 1.85), rng.randf_range(0.7, 1.35), rng.randf_range(0.85, 1.75)), 0.05, rng.randf_range(0.0, 360.0), 0.90, true)
		elif pick == 1: _reef_attach_solid_body(holder, m_pebble, m_sand_dark, gx, gz, Vector3(rng.randf_range(0.8, 1.6), rng.randf_range(0.7, 1.3), rng.randf_range(0.8, 1.6)), 0.05, rng.randf_range(0.0, 360.0), 0.85, true)
		else: _reef_attach_solid_body(holder, m_root_seg, m_dry_wood, gx, gz, Vector3(0.85, rng.randf_range(0.6, 1.15), 0.85), 0.04, rng.randf_range(0.0, 360.0), 0.85, true)
	for j in range(110):
		var ang_j: float = rng.randf_range(-0.35, 0.65); var rad_j: float = rng.randf_range(35.0, 145.0)
		var jx: float = cos(ang_j) * rad_j; var jz: float = sin(ang_j) * rad_j
		if get_terrain_height(jx, jz) < 0.6: continue
		var j_pick: int = j % 3
		if j_pick == 0: _reef_attach_solid_body(holder, m_blade, m_leaf_bright if (j % 2 == 0) else m_moss_dark, jx, jz, Vector3(1.15, rng.randf_range(0.85, 1.75), 1.05), 0.04, rng.randf_range(0.0, 360.0), 0.90, true)
		elif j_pick == 1: _reef_attach_solid_body(holder, m_hummock, m_moss_dark, jx, jz, Vector3(rng.randf_range(0.95, 1.75), rng.randf_range(0.75, 1.45), rng.randf_range(0.95, 1.65)), 0.05, rng.randf_range(0.0, 360.0), 0.90, true)
		else: _reef_attach_solid_body(holder, m_root_seg, m_root_wet, jx, jz, Vector3(0.90, rng.randf_range(0.65, 1.25), 0.90), 0.05, rng.randf_range(0.0, 360.0), 0.85, true)
	for k in range(105):
		var ang_s: float = rng.randf_range(-PI * 0.95, -PI * 0.25); var rad_s: float = rng.randf_range(36.0, 148.0)
		var sx: float = cos(ang_s) * rad_s; var sz: float = sin(ang_s) * rad_s
		if get_terrain_height(sx, sz) < 0.6: continue
		var s_pick: int = k % 3
		if s_pick == 0: _reef_attach_solid_body(holder, m_hummock, m_snow_drift, sx, sz, Vector3(rng.randf_range(1.0, 2.0), rng.randf_range(0.8, 1.7), rng.randf_range(1.0, 1.9)), 0.05, rng.randf_range(0.0, 360.0), 0.90, true)
		elif s_pick == 1: _reef_attach_solid_body(holder, m_pebble, m_ice_glint, sx, sz, Vector3(rng.randf_range(0.75, 1.45), rng.randf_range(0.9, 1.8), rng.randf_range(0.75, 1.45)), 0.05, rng.randf_range(0.0, 360.0), 0.85, true)
		else: _reef_attach_solid_body(holder, m_pebble, m_winter_stone, sx, sz, Vector3(rng.randf_range(0.95, 1.85), rng.randf_range(0.75, 1.55), rng.randf_range(0.95, 1.75)), 0.05, rng.randf_range(0.0, 360.0), 0.85, true)

var _reef_build_snap_size: float = 4.0
var _reef_wall_height: float = 3.2
var _reef_wall_thick: float = 0.28
var _reef_ceil_thick: float = 0.26
var _reef_found_thick: float = 0.55

func _reef_snap_xz(v: float) -> float:
	return snappedf(v, _reef_build_snap_size)

func _reef_compute_build_placement(piece_type: String, raw_pos: Vector3, yaw_deg: float, aim_pitch_deg: float) -> Dictionary:
	var step: float = _reef_build_snap_size; var half: float = step * 0.5
	var sx: float = _reef_snap_xz(raw_pos.x); var sz: float = _reef_snap_xz(raw_pos.z)
	var base_ground_y: float = get_terrain_height(sx, sz)
	var elev_boost: float = clampf((-aim_pitch_deg - 8.0) * 0.14, 0.0, 6.4)
	var snapped_elev: float = snappedf(elev_boost, 0.4)
	if piece_type == "foundation":
		var target_y: float = base_ground_y + snapped_elev
		var best_dist: float = 999999.0; var nearest_found_y: float = -999999.0
		for p in placed_pieces:
			if typeof(p) != TYPE_DICTIONARY: continue
			if str(p.get("type", "")) == "foundation":
				var fpos: Vector3 = p.get("pos", Vector3.ZERO)
				var d2: float = Vector2(fpos.x - sx, fpos.z - sz).length()
				if d2 <= step * 1.45 and d2 < best_dist:
					best_dist = d2; nearest_found_y = fpos.y
		if nearest_found_y > -900000.0 and snapped_elev < 0.25:
			target_y = nearest_found_y
		return { "pos": Vector3(sx, target_y, sz), "rot_y": snappedf(yaw_deg, 90.0), "size": Vector3(step, _reef_found_thick, step) }
	if piece_type == "wall":
		var r_snap: float = snappedf(yaw_deg, 90.0); var rad: float = deg_to_rad(r_snap)
		var outward: Vector3 = Vector3(sin(rad), 0.0, cos(rad)).normalized()
		var cell_x: float = _reef_snap_xz(raw_pos.x - outward.x * (half * 0.35))
		var cell_z: float = _reef_snap_xz(raw_pos.z - outward.z * (half * 0.35))
		var support_top_y: float = get_terrain_height(cell_x, cell_z) + _reef_found_thick * 0.5
		for p in placed_pieces:
			if typeof(p) != TYPE_DICTIONARY: continue
			var ppos: Vector3 = p.get("pos", Vector3.ZERO)
			if absf(ppos.x - cell_x) <= half + 0.1 and absf(ppos.z - cell_z) <= half + 0.1:
				var ptype := str(p.get("type", ""))
				if ptype == "foundation": support_top_y = maxf(support_top_y, ppos.y + _reef_found_thick * 0.5)
				elif ptype == "ceiling" or ptype == "roof": support_top_y = maxf(support_top_y, ppos.y + _reef_ceil_thick * 0.5)
		var edge_dist: float = half - _reef_wall_thick * 0.5
		return { "pos": Vector3(cell_x + outward.x * edge_dist, support_top_y + _reef_wall_height * 0.5, cell_z + outward.z * edge_dist), "rot_y": r_snap, "size": Vector3(step, _reef_wall_height, _reef_wall_thick) }
	if piece_type == "ceiling" or piece_type == "roof":
		var top_y: float = base_ground_y + _reef_found_thick * 0.5 + _reef_wall_height + _reef_ceil_thick * 0.5 + snapped_elev
		var found_top: float = -999999.0; var max_wall_top: float = -999999.0
		for p in placed_pieces:
			if typeof(p) != TYPE_DICTIONARY: continue
			var ppos: Vector3 = p.get("pos", Vector3.ZERO)
			if absf(ppos.x - sx) <= half + 0.35 and absf(ppos.z - sz) <= half + 0.35:
				var ptype := str(p.get("type", ""))
				if ptype == "foundation": found_top = maxf(found_top, ppos.y + _reef_found_thick * 0.5)
				elif ptype == "wall": max_wall_top = maxf(max_wall_top, ppos.y + _reef_wall_height * 0.5)
		if max_wall_top > -900000.0 and snapped_elev < 0.25: top_y = max_wall_top + _reef_ceil_thick * 0.5
		elif found_top > -900000.0 and snapped_elev < 0.25: top_y = found_top + _reef_wall_height + _reef_ceil_thick * 0.5
		return { "pos": Vector3(sx, top_y, sz), "rot_y": snappedf(yaw_deg, 90.0), "size": Vector3(step, _reef_ceil_thick, step) }
	return { "pos": Vector3(sx, base_ground_y + snapped_elev, sz), "rot_y": snappedf(yaw_deg, 90.0), "size": Vector3(step, 0.4, step) }

var _reef_train_throttle: float = 0.0
var _reef_train_brake: bool = true
var _reef_train_manual_override: bool = false

func _reef_clamp_control_to_viewport(ctrl: Control, margin: float = 8.0) -> void:
	if not is_instance_valid(ctrl): return
	var vp_rect: Rect2 = get_viewport().get_visible_rect()
	var vp_w: float = maxf(320.0, vp_rect.size.x); var vp_h: float = maxf(240.0, vp_rect.size.y)
	var w: float = maxf(24.0, ctrl.size.x); var h: float = maxf(24.0, ctrl.size.y)
	if w > vp_w - margin * 2.0:
		var sc_w: float = (vp_w - margin * 2.0) / w
		ctrl.scale = Vector2(minf(ctrl.scale.x, sc_w), minf(ctrl.scale.y, sc_w))
		w *= ctrl.scale.x; h *= ctrl.scale.y
	var min_x: float = margin; var max_x: float = maxf(min_x, vp_w - w - margin)
	var min_y: float = margin; var max_y: float = maxf(min_y, vp_h - h - margin)
	ctrl.position = Vector2(clampf(ctrl.position.x, min_x, max_x), clampf(ctrl.position.y, min_y, max_y))

func _reef_fit_all_hud_panels_on_screen() -> void:
	if not is_instance_valid(hud_root): return
	for ch in hud_root.get_children():
		if ch is Control:
			var c_ctrl: Control = ch as Control
			if c_ctrl.visible or c_ctrl.size.x > 64.0:
				_reef_clamp_control_to_viewport(c_ctrl, 8.0)
			for sub in c_ctrl.get_children():
				if sub is Control:
					_reef_clamp_control_to_viewport(sub as Control, 8.0)

func _reef_control_train_movement(delta: float) -> void:
	var move_fwd: float = 0.0
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W): move_fwd += 1.0
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S): move_fwd -= 1.0
	if Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_B):
		_reef_train_brake = true; _reef_train_throttle = 0.0; _reef_train_manual_override = false
	elif absf(move_fwd) > 0.01:
		_reef_train_brake = false; _reef_train_manual_override = true; _reef_train_throttle = move_fwd
	else:
		_reef_train_throttle = move_toward(_reef_train_throttle, 0.0, delta * 2.5)
		if absf(_reef_train_throttle) < 0.02:
			_reef_train_throttle = 0.0
			if not _reef_train_manual_override:
				_reef_train_brake = true

func _reef_px_rect(img: Image, x0: int, y0: int, x1: int, y1: int, col: Color) -> void:
	var w: int = img.get_width(); var h: int = img.get_height()
	var ax0: int = clampi(mini(x0, x1), 0, w - 1); var ay0: int = clampi(mini(y0, y1), 0, h - 1)
	var ax1: int = clampi(maxi(x0, x1), 0, w - 1); var ay1: int = clampi(maxi(y0, y1), 0, h - 1)
	for y in range(ay0, ay1 + 1):
		for x in range(ax0, ax1 + 1):
			img.set_pixel(x, y, col)

func _reef_px_line(img: Image, x0: int, y0: int, x1: int, y1: int, thick: int, col: Color) -> void:
	var steps: int = maxi(absi(x1 - x0), absi(y1 - y0)) + 1
	for i in range(steps):
		var t: float = float(i) / float(maxi(1, steps - 1))
		var cx: int = int(round(lerpf(float(x0), float(x1), t))); var cy: int = int(round(lerpf(float(y0), float(y1), t)))
		_reef_px_rect(img, cx - thick, cy - thick, cx + thick, cy + thick, col)

func _reef_px_circle(img: Image, cx: int, cy: int, rad: int, col: Color) -> void:
	var r2: int = rad * rad
	for dy in range(-rad, rad + 1):
		for dx in range(-rad, rad + 1):
			if dx * dx + dy * dy <= r2:
				var px: int = cx + dx; var py: int = cy + dy
				if px >= 0 and py >= 0 and px < img.get_width() and py < img.get_height():
					img.set_pixel(px, py, col)

func _reef_get_item_icon(item_data: Dictionary) -> ImageTexture:
	var rid := str(item_data.get("id", item_data.get("give_id", ""))).to_lower()
	var rcat := str(item_data.get("cat", "")).to_lower()
	var key := rid if rid != "" else rcat
	if _reef_item_icon_cache.has(key) and _reef_item_icon_cache[key] != null:
		return _reef_item_icon_cache[key]
	var sz: int = 64
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	_reef_px_rect(img, 2, 2, 61, 61, Color(0.08, 0.10, 0.14, 0.92))
	_reef_px_rect(img, 3, 3, 60, 3, Color(0.26, 0.30, 0.38, 0.85))
	_reef_px_rect(img, 3, 60, 60, 60, Color(0.26, 0.30, 0.38, 0.85))
	_reef_px_rect(img, 3, 3, 3, 60, Color(0.26, 0.30, 0.38, 0.85))
	_reef_px_rect(img, 60, 3, 60, 60, Color(0.26, 0.30, 0.38, 0.85))
	if rid.contains("ak") or rid.contains("rifle") or rid.contains("ar"):
		_reef_px_line(img, 8, 42, 20, 34, 2, Color(0.58, 0.31, 0.14, 1.0))
		_reef_px_rect(img, 19, 30, 38, 36, Color(0.24, 0.27, 0.32, 1.0))
		_reef_px_rect(img, 20, 31, 37, 32, Color(0.52, 0.58, 0.66, 1.0))
		_reef_px_line(img, 28, 36, 33, 49, 2, Color(0.76, 0.34, 0.14, 1.0))
		_reef_px_rect(img, 38, 31, 50, 35, Color(0.62, 0.34, 0.16, 1.0))
		_reef_px_rect(img, 50, 32, 58, 34, Color(0.75, 0.80, 0.88, 1.0))
	elif rid.contains("rocket") or rid.contains("rpg") or rid.contains("missile"):
		_reef_px_line(img, 14, 50, 48, 16, 3, Color(0.86, 0.88, 0.92, 1.0))
		_reef_px_line(img, 44, 14, 52, 20, 2, Color(0.95, 0.32, 0.18, 1.0))
		_reef_px_line(img, 48, 16, 51, 13, 1, Color(1.0, 0.48, 0.22, 1.0))
		_reef_px_line(img, 16, 48, 11, 39, 2, Color(0.95, 0.35, 0.18, 1.0))
		_reef_px_line(img, 16, 48, 25, 53, 2, Color(0.95, 0.35, 0.18, 1.0))
		_reef_px_circle(img, 12, 52, 3, Color(1.0, 0.75, 0.22, 1.0))
	elif rid.contains("pistol") or rid.contains("semi") or rid.contains("handgun"):
		_reef_px_rect(img, 18, 25, 50, 32, Color(0.32, 0.36, 0.42, 1.0))
		_reef_px_rect(img, 19, 26, 49, 27, Color(0.72, 0.78, 0.86, 1.0))
		_reef_px_line(img, 22, 32, 18, 46, 2, Color(0.18, 0.20, 0.24, 1.0))
	elif rid.contains("shotgun") or rid.contains("pump"):
		_reef_px_line(img, 8, 41, 22, 33, 2, Color(0.55, 0.29, 0.13, 1.0))
		_reef_px_rect(img, 21, 30, 57, 34, Color(0.36, 0.40, 0.46, 1.0))
		_reef_px_rect(img, 36, 34, 48, 37, Color(0.65, 0.36, 0.17, 1.0))
	elif rid.contains("bandage") or rid.contains("med") or rid.contains("heal") or rcat == "meds":
		_reef_px_circle(img, 24, 38, 11, Color(0.92, 0.94, 0.97, 1.0))
		_reef_px_circle(img, 24, 38, 4, Color(0.45, 0.50, 0.58, 1.0))
		_reef_px_rect(img, 32, 32, 54, 42, Color(0.96, 0.97, 0.99, 1.0))
		_reef_px_rect(img, 42, 16, 48, 28, Color(0.92, 0.22, 0.22, 1.0))
		_reef_px_rect(img, 39, 19, 51, 25, Color(0.92, 0.22, 0.22, 1.0))
	elif rid.contains("wood"):
		_reef_px_circle(img, 22, 26, 8, Color(0.66, 0.42, 0.22, 1.0))
		_reef_px_circle(img, 22, 26, 4, Color(0.86, 0.68, 0.45, 1.0))
		_reef_px_circle(img, 36, 38, 9, Color(0.58, 0.36, 0.18, 1.0))
		_reef_px_circle(img, 36, 38, 4, Color(0.82, 0.63, 0.40, 1.0))
		_reef_px_rect(img, 24, 20, 52, 32, Color(0.52, 0.31, 0.15, 1.0))
	elif rid.contains("sulfur"):
		_reef_px_line(img, 20, 48, 22, 18, 3, Color(0.96, 0.86, 0.18, 1.0))
		_reef_px_line(img, 34, 48, 42, 22, 3, Color(1.0, 0.92, 0.28, 1.0))
		_reef_px_line(img, 44, 48, 50, 30, 2, Color(0.85, 0.74, 0.14, 1.0))
		_reef_px_rect(img, 14, 46, 52, 52, Color(0.45, 0.42, 0.14, 1.0))
	elif rid.contains("metal") or rid.contains("ingot") or rid.contains("ore"):
		_reef_px_line(img, 16, 42, 26, 24, 4, Color(0.66, 0.72, 0.80, 1.0))
		_reef_px_line(img, 26, 24, 50, 24, 4, Color(0.88, 0.92, 0.98, 1.0))
		_reef_px_line(img, 50, 24, 42, 42, 4, Color(0.52, 0.58, 0.66, 1.0))
		_reef_px_rect(img, 16, 40, 42, 46, Color(0.42, 0.47, 0.54, 1.0))
	elif rid.contains("scrap"):
		_reef_px_circle(img, 32, 32, 13, Color(0.64, 0.42, 0.26, 1.0))
		_reef_px_circle(img, 32, 32, 5, Color(0.12, 0.14, 0.18, 1.0))
		_reef_px_rect(img, 30, 14, 34, 50, Color(0.74, 0.48, 0.30, 1.0))
		_reef_px_rect(img, 14, 30, 50, 34, Color(0.74, 0.48, 0.30, 1.0))
	elif rid.contains("found") or rid.contains("wall") or rid.contains("ceil") or rid.contains("roof") or rcat == "interior":
		_reef_px_rect(img, 14, 44, 50, 50, Color(0.62, 0.58, 0.52, 1.0))
		_reef_px_rect(img, 18, 22, 22, 44, Color(0.76, 0.52, 0.28, 1.0))
		_reef_px_rect(img, 42, 22, 46, 44, Color(0.76, 0.52, 0.28, 1.0))
		_reef_px_rect(img, 14, 16, 50, 22, Color(0.58, 0.62, 0.68, 1.0))
	else:
		_reef_px_rect(img, 16, 18, 48, 48, Color(0.72, 0.44, 0.20, 1.0))
		_reef_px_line(img, 16, 18, 48, 48, 1, Color(0.95, 0.68, 0.34, 1.0))
		_reef_px_line(img, 48, 18, 16, 48, 1, Color(0.95, 0.68, 0.34, 1.0))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_reef_item_icon_cache[key] = tex
	return tex

func _reef_apply_mega_60fps_low_ram_tuning() -> void:
	if _reef_mega_opt_initialized: return
	_reef_mega_opt_initialized = true
	Engine.max_fps = 60
	Engine.physics_ticks_per_second = 60
	Engine.max_physics_steps_per_frame = 2
	var vp: Viewport = get_viewport()
	if is_instance_valid(vp):
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		if vp.get_visible_rect().size.x > 1366.0:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = clampf(1280.0 / maxf(1.0, vp.get_visible_rect().size.x), 0.68, 1.0)
		else:
			vp.scaling_3d_scale = 0.90

func _reef_cull_distant_3d_nodes_budgeted(delta: float) -> void:
	_reef_mega_opt_timer += delta
	if _reef_mega_opt_timer < 0.08: return
	_reef_mega_opt_timer = 0.0
	var cam: Camera3D = get_viewport().get_camera_3d()
	if not is_instance_valid(cam): return
	var cam_pos: Vector3 = cam.global_position
	var max_vis_dist2: float = 165.0 * 165.0
	var ch_list: Array = get_children()
	var total: int = ch_list.size()
	if total == 0: return
	var batch: int = mini(36, total)
	for b in range(batch):
		var idx: int = (_reef_mega_cull_cursor + b) % total
		var n: Node = ch_list[idx]
		if n is Node3D and not (n is Camera3D):
			var n3: Node3D = n as Node3D
			var n_name: String = n3.name.to_lower()
			if n_name.contains("player") or n_name.contains("sun") or n_name.contains("worldenv") or n_name.contains("train"):
				n3.visible = true
				continue
			var d2: float = cam_pos.distance_squared_to(n3.global_position)
			if d2 > 2500.0 and d2 < 9000000.0:
				n3.visible = (d2 <= max_vis_dist2)
			else:
				n3.visible = true
	_reef_mega_cull_cursor = (_reef_mega_cull_cursor + batch) % total

# --- v141: Кастомизация кнопок без прыжков в левый угол + сохранение позиции после "Готово" + статичные иконки с белой обводкой ---
var _reef_hud_btn_saved_pos: Dictionary = {}
var _reef_hud_btn_icon_cache: Dictionary = {}
var _reef_hud_layout_locked: bool = true

func _reef_make_white_outlined_action_icon(kind_key: String) -> ImageTexture:
	if _reef_hud_btn_icon_cache.has(kind_key) and _reef_hud_btn_icon_cache[kind_key] != null:
		return _reef_hud_btn_icon_cache[kind_key]
	var sz: int = 56
	var fill_img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	fill_img.fill(Color(0.0, 0.0, 0.0, 0.0))

	if kind_key.contains("shoot") or kind_key.contains("fire") or kind_key.contains("ammo") or kind_key.contains("bullet"):
		# Патрон / пуля в центре
		_reef_px_rect(fill_img, 22, 34, 34, 48, Color(0.88, 0.72, 0.24, 1.0))
		_reef_px_rect(fill_img, 23, 20, 33, 34, Color(0.96, 0.42, 0.16, 1.0))
		_reef_px_circle(fill_img, 28, 20, 5, Color(1.0, 0.52, 0.20, 1.0))
		_reef_px_rect(fill_img, 21, 48, 35, 51, Color(0.98, 0.88, 0.42, 1.0))
	elif kind_key.contains("jump") or kind_key.contains("up"):
		# Стрелка прыжка вверх
		_reef_px_rect(fill_img, 25, 22, 31, 46, Color(0.32, 0.90, 0.56, 1.0))
		_reef_px_line(fill_img, 15, 28, 28, 13, 3, Color(0.32, 0.90, 0.56, 1.0))
		_reef_px_line(fill_img, 41, 28, 28, 13, 3, Color(0.32, 0.90, 0.56, 1.0))
	elif kind_key.contains("reload") or kind_key.contains("rot"):
		# Перезарядка / магазин
		_reef_px_rect(fill_img, 18, 18, 38, 24, Color(0.45, 0.78, 1.0, 1.0))
		_reef_px_rect(fill_img, 24, 24, 34, 44, Color(0.75, 0.82, 0.92, 1.0))
	elif kind_key.contains("crouch") or kind_key.contains("down") or kind_key.contains("sit"):
		# Присед вниз
		_reef_px_rect(fill_img, 25, 12, 31, 35, Color(0.96, 0.76, 0.26, 1.0))
		_reef_px_line(fill_img, 15, 29, 28, 44, 3, Color(0.96, 0.76, 0.26, 1.0))
		_reef_px_line(fill_img, 41, 29, 28, 44, 3, Color(0.96, 0.76, 0.26, 1.0))
	elif kind_key.contains("use") or kind_key.contains("hand") or kind_key.contains("grab") or kind_key.contains("interact"):
		# Взаимодействие / ладонь
		_reef_px_rect(fill_img, 20, 26, 36, 44, Color(0.96, 0.64, 0.28, 1.0))
		_reef_px_rect(fill_img, 18, 16, 22, 28, Color(0.96, 0.64, 0.28, 1.0))
		_reef_px_rect(fill_img, 25, 13, 29, 28, Color(0.96, 0.64, 0.28, 1.0))
		_reef_px_rect(fill_img, 32, 15, 36, 28, Color(0.96, 0.64, 0.28, 1.0))
		_reef_px_rect(fill_img, 38, 19, 42, 30, Color(0.96, 0.64, 0.28, 1.0))
	elif kind_key.contains("bag") or kind_key.contains("inv") or kind_key.contains("craft"):
		# Рюкзак / инвентарь / крафт
		_reef_px_rect(fill_img, 17, 20, 39, 45, Color(0.95, 0.56, 0.22, 1.0))
		_reef_px_rect(fill_img, 23, 13, 33, 20, Color(0.95, 0.56, 0.22, 1.0))
		_reef_px_rect(fill_img, 22, 28, 34, 33, Color(1.0, 0.88, 0.45, 1.0))
	else:
		# Прицел / универсальное действие
		_reef_px_circle(fill_img, 28, 28, 11, Color(0.45, 0.86, 1.0, 1.0))
		_reef_px_circle(fill_img, 28, 28, 5, Color(0.08, 0.10, 0.14, 1.0))

	# Строим чёткую белую обводку вокруг непрозрачных пикселей силуэта
	var out_img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	out_img.fill(Color(0.0, 0.0, 0.0, 0.0))
	for y in range(sz):
		for x in range(sz):
			var c: Color = fill_img.get_pixel(x, y)
			if c.a > 0.2:
				out_img.set_pixel(x, y, c)
			else:
				var near_white: bool = false
				for oy in range(-2, 3):
					for ox in range(-2, 3):
						if ox == 0 and oy == 0: continue
						if ox * ox + oy * oy <= 5:
							var nx: int = x + ox; var ny: int = y + oy
							if nx >= 0 and ny >= 0 and nx < sz and ny < sz:
								if fill_img.get_pixel(nx, ny).a > 0.2:
									near_white = true
									break
						if near_white: break
				if near_white:
					out_img.set_pixel(x, y, Color(1.0, 1.0, 1.0, 1.0))

	var tex: ImageTexture = ImageTexture.create_from_image(out_img)
	_reef_hud_btn_icon_cache[kind_key] = tex
	return tex

func _reef_stabilize_hud_buttons_and_icons() -> void:
	if not is_instance_valid(hud_root): return
	var vp_sz: Vector2 = get_viewport().get_visible_rect().size
	for ch in hud_root.get_children():
		if ch is Button:
			var b: Button = ch as Button
			var b_key: String = str(b.get_instance_id())
			# Запрещаем сброс координат в (0,0) и фиксируем позицию при выходе из режима редактирования
			if not _reef_hud_btn_saved_pos.has(b_key):
				_reef_hud_btn_saved_pos[b_key] = b.position
			else:
				var saved_p: Vector2 = _reef_hud_btn_saved_pos[b_key]
				if b.position.distance_to(Vector2.ZERO) < 2.0 and saved_p.distance_to(Vector2.ZERO) > 12.0:
					b.position = saved_p
				else:
					b.position = Vector2(
						clampf(b.position.x, 6.0, maxf(6.0, vp_sz.x - b.size.x - 6.0)),
						clampf(b.position.y, 6.0, maxf(6.0, vp_sz.y - b.size.y - 6.0))
					)
					_reef_hud_btn_saved_pos[b_key] = b.position
			# Назначаем статичную иконку с белой обводкой под назначение кнопки (без дублирования текста поверх иконки)
			var low_t: String = (b.name + " " + b.text).to_lower()
			var icon_k: String = "action"
			if low_t.contains("shoot") or low_t.contains("fire") or low_t.contains("стрел") or low_t.contains("огонь"): icon_k = "shoot"
			elif low_t.contains("jump") or low_t.contains("прыж"): icon_k = "jump"
			elif low_t.contains("reload") or low_t.contains("перезар"): icon_k = "reload"
			elif low_t.contains("crouch") or low_t.contains("присед"): icon_k = "crouch"
			elif low_t.contains("use") or low_t.contains("взят") or low_t.contains("использ"): icon_k = "use"
			elif low_t.contains("bag") or low_t.contains("inv") or low_t.contains("craft") or low_t.contains("рюкзак") or low_t.contains("крафт"): icon_k = "bag"
			var ic_tex: ImageTexture = _reef_make_white_outlined_action_icon(icon_k)
			if b.icon != ic_tex:
				b.icon = ic_tex
				b.expand_icon = true
				b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER

# --- v142: Вступительная 3D-катсцена при входе в игру (новая идея: высадка у маяка и сигнальный дроп) ---
var _reef_intro_scene_root: Node3D = null
var _reef_intro_beacon_light: OmniLight3D = null
var _reef_intro_banner_lbl: Label = null
var _reef_intro_duration: float = 8.5

# --- v143: Динамичная мелодия без резких верхов для катсцены и старта ---
var _reef_intro_music_player: AudioStreamPlayer = null
var _reef_intro_music_fade_timer: float = 0.0

func _reef_start_intro_music_track() -> void:
	if not is_instance_valid(_reef_intro_music_player):
		_reef_intro_music_player = AudioStreamPlayer.new()
		_reef_intro_music_player.name = "ReefIntroMusicPlayer"
		_reef_intro_music_player.bus = "Master"
		add_child(_reef_intro_music_player)
	var candidates := [
		"res://intro_dynamic_theme.wav",
		"res://докумен/Раст дебаг/сфх/intro_dynamic_theme.wav",
		"res://sfx/intro_dynamic_theme.wav"
	]
	var chosen_stream: AudioStream = null
	for p in candidates:
		if ResourceLoader.exists(p):
			var st := ResourceLoader.load(p)
			if st is AudioStream:
				chosen_stream = st
				break
	if chosen_stream != null:
		_reef_intro_music_player.stream = chosen_stream
		_reef_intro_music_player.volume_db = -3.0
		_reef_intro_music_player.play()
		_reef_intro_music_fade_timer = 0.0

func _reef_stop_intro_music_track() -> void:
	if is_instance_valid(_reef_intro_music_player) and _reef_intro_music_player.playing:
		_reef_intro_music_player.stop()

func _reef_build_opening_cutscene_prop() -> void:
	if is_instance_valid(_reef_intro_scene_root):
		_reef_intro_scene_root.queue_free()
	_reef_intro_scene_root = Node3D.new()
	_reef_intro_scene_root.name = "ReefOpeningCutsceneProp"
	add_child(_reef_intro_scene_root)

	var base_x: float = 18.0
	var base_z: float = -22.0
	var gy: float = get_terrain_height(base_x, base_z)
	var anchor := Vector3(base_x, gy, base_z)

	# Сигнальный ящик припасов на берегу
	var crate_mi := MeshInstance3D.new()
	var crate_box := BoxMesh.new()
	crate_box.size = Vector3(1.6, 1.1, 1.3)
	crate_mi.mesh = crate_box
	crate_mi.position = anchor + Vector3(0.0, 0.55, 0.0)
	var crate_mat := _reef_create_sun_specular_mat(Color(0.86, 0.34, 0.14), 0.25, 0.58, 0.35)
	crate_mi.material_override = crate_mat
	_reef_intro_scene_root.add_child(crate_mi)

	# Сигнальный маячок / стробоскоп над ящиком
	var beacon_mi := MeshInstance3D.new()
	var beacon_cyl := CylinderMesh.new()
	beacon_cyl.top_radius = 0.08
	beacon_cyl.bottom_radius = 0.14
	beacon_cyl.height = 2.4
	beacon_cyl.radial_segments = 8
	beacon_mi.mesh = beacon_cyl
	beacon_mi.position = anchor + Vector3(0.0, 2.2, 0.0)
	var beacon_mat := StandardMaterial3D.new()
	beacon_mat.albedo_color = Color(1.0, 0.55, 0.18)
	beacon_mat.emission_enabled = true
	beacon_mat.emission = Color(1.0, 0.45, 0.12)
	beacon_mat.emission_energy_multiplier = 3.5
	beacon_mi.material_override = beacon_mat
	_reef_intro_scene_root.add_child(beacon_mi)

	_reef_intro_beacon_light = OmniLight3D.new()
	_reef_intro_beacon_light.position = anchor + Vector3(0.0, 3.2, 0.0)
	_reef_intro_beacon_light.light_color = Color(1.0, 0.52, 0.18)
	_reef_intro_beacon_light.light_energy = 4.0
	_reef_intro_beacon_light.omni_range = 18.0
	_reef_intro_scene_root.add_child(_reef_intro_beacon_light)

	# Плашка подсказки вступительной катсцены
	if is_instance_valid(hud_root) and not is_instance_valid(_reef_intro_banner_lbl):
		_reef_intro_banner_lbl = Label.new()
		_reef_intro_banner_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
		_reef_intro_banner_lbl.position = Vector2(0, 56)
		_reef_intro_banner_lbl.size = Vector2(get_viewport().get_visible_rect().size.x, 34)
		_reef_intro_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_reef_intro_banner_lbl.add_theme_font_size_override("font_size", 15)
		_reef_intro_banner_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.62))
		_reef_intro_banner_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07))
		_reef_intro_banner_lbl.add_theme_constant_override("outline_size", 4)
		_reef_intro_banner_lbl.visible = false
		hud_root.add_child(_reef_intro_banner_lbl)

func _reef_clear_opening_cutscene_prop() -> void:
	if is_instance_valid(_reef_intro_scene_root):
		_reef_intro_scene_root.queue_free()
		_reef_intro_scene_root = null
	_reef_intro_beacon_light = null
	if is_instance_valid(_reef_intro_banner_lbl):
		_reef_intro_banner_lbl.visible = false

func _reef_process_opening_cutscene(delta: float) -> void:
	if not cutscene_active:
		if is_instance_valid(_reef_intro_banner_lbl) and _reef_intro_banner_lbl.visible:
			_reef_intro_banner_lbl.visible = false
		return
	if not is_instance_valid(cutscene_cam):
		return
	cutscene_timer += delta
	var t: float = cutscene_timer
	var base_x: float = 18.0
	var base_z: float = -22.0
	var gy: float = get_terrain_height(base_x, base_z)
	var focus_pt := Vector3(base_x, gy + 1.4, base_z)

	if is_instance_valid(_reef_intro_banner_lbl):
		_reef_intro_banner_lbl.visible = true
		var vp_w: float = maxf(320.0, get_viewport().get_visible_rect().size.x)
		_reef_intro_banner_lbl.size = Vector2(vp_w, 34)
		if t < 3.2:
			_reef_intro_banner_lbl.text = "ПОБЕРЕЖЬЕ ОСТРОВА • ЗАМЕЧЕН СИГНАЛЬНЫЙ ЯЩИК"
		elif t < 6.4:
			_reef_intro_banner_lbl.text = "РАЗВЕДКА БЕРЕГОВОЙ ЛИНИИ • ГОТОВЬ ОРУЖИЕ И РЕСУРСЫ"
		else:
			_reef_intro_banner_lbl.text = "ВЫСАДКА ЗАВЕРШЕНА • ВЫЖИВАЙ"

	var cam_pos: Vector3 = cutscene_cam.position
	var target_fov: float = 62.0
	if t < 3.2:
		var p1: float = clampf(t / 3.2, 0.0, 1.0)
		var ang1: float = lerpf(-0.75, -0.15, p1)
		var dist1: float = lerpf(24.0, 13.5, p1)
		var h1: float = lerpf(9.5, 4.2, p1)
		cam_pos = focus_pt + Vector3(cos(ang1) * dist1, h1, sin(ang1) * dist1)
		target_fov = lerpf(64.0, 56.0, p1)
	elif t < 6.4:
		var p2: float = clampf((t - 3.2) / 3.2, 0.0, 1.0)
		var ang2: float = lerpf(-0.15, 0.68, p2)
		var dist2: float = lerpf(13.5, 8.2, p2)
		var h2: float = lerpf(4.2, 2.3, p2)
		cam_pos = focus_pt + Vector3(cos(ang2) * dist2, h2, sin(ang2) * dist2)
		target_fov = lerpf(56.0, 66.0, p2)
	else:
		var p3: float = clampf((t - 6.4) / maxf(0.1, _reef_intro_duration - 6.4), 0.0, 1.0)
		if is_instance_valid(player_body):
			var p_target: Vector3 = player_body.global_position + Vector3(0.0, 1.65, 0.0)
			cam_pos = cam_pos.lerp(p_target, clampf(p3 * 0.25 + delta * 3.0, 0.0, 1.0))
			focus_pt = p_target + Vector3(0.0, 0.2, -3.5)
		target_fov = lerpf(66.0, 74.0, p3)

	var min_ground_y: float = get_terrain_height(cam_pos.x, cam_pos.z) + 1.4
	if cam_pos.y < min_ground_y:
		cam_pos.y = min_ground_y

	cutscene_cam.fov = target_fov
	cutscene_cam.look_at_from_position(cam_pos, focus_pt, Vector3.UP)

	if is_instance_valid(_reef_intro_beacon_light):
		var pulse: float = 0.65 + 0.35 * sin(t * 9.0)
		_reef_intro_beacon_light.light_energy = 2.5 + pulse * 3.5

	if t >= _reef_intro_duration:
		_finish_join_cutscene()

# --- v145: Негромкий красивый шум воды с мягким изменением у берега ---
var _reef_gentle_water_player: AudioStreamPlayer = null

func _reef_update_gentle_water_ambient() -> void:
	if not is_instance_valid(_reef_gentle_water_player):
		_reef_gentle_water_player = AudioStreamPlayer.new()
		_reef_gentle_water_player.name = "ReefGentleWaterAmbient"
		_reef_gentle_water_player.bus = "Master"
		add_child(_reef_gentle_water_player)
	if _reef_gentle_water_player.stream == null:
		var w_paths := [
			"res://gentle_water_ambient.wav",
			"res://докумен/Раст дебаг/сфх/gentle_water_ambient.wav",
			"res://sfx/gentle_water_ambient.wav"
		]
		for wp in w_paths:
			if ResourceLoader.exists(wp):
				var st := ResourceLoader.load(wp)
				if st is AudioStream:
					_reef_gentle_water_player.stream = st
					break
	if _reef_gentle_water_player.stream == null:
		return
	if not _reef_gentle_water_player.playing:
		_reef_gentle_water_player.volume_db = -18.0
		_reef_gentle_water_player.play()
	# Негромкий уровень: чуть слышнее у воды/берега (-14 dB), тише в глубине острова (-23 dB)
	var target_db: float = -19.0
	if is_instance_valid(player_body) and gameplay_active and not is_dead:
		var ppos: Vector3 = player_body.global_position
		var dist_c: float = Vector2(ppos.x, ppos.z).length()
		var shore_factor: float = clampf((dist_c - 65.0) / 145.0, 0.0, 1.0)
		if ppos.y < 1.5:
			shore_factor = maxf(shore_factor, 0.85)
		target_db = lerpf(-23.0, -14.0, shore_factor)
	elif in_cutscene_menu or cutscene_active:
		target_db = -16.5
	_reef_gentle_water_player.volume_db = lerpf(_reef_gentle_water_player.volume_db, target_db, 0.12)

func _reef_use_building_plan() -> void:
	_play_event_sfx("click", 0.08, 560.0, 740.0, 0.15, 0.35)
	_toggle_build_radial()

func _reef_build_building_plan_model() -> Node3D:
	var root := Node3D.new()
	var board_mat := _reef_create_sun_specular_mat(Color(0.32, 0.20, 0.11), 0.15, 0.68, 0.20)
	var sheet_mat := _reef_create_sun_specular_mat(Color(0.14, 0.36, 0.68), 0.10, 0.55, 0.28)
	var line_mat := _reef_create_sun_specular_mat(Color(0.88, 0.94, 1.0), 0.05, 0.45, 0.45)
	var clip_mat := _reef_create_sun_specular_mat(Color(0.76, 0.79, 0.84), 0.88, 0.25, 0.35)
	var pencil_mat := _reef_create_sun_specular_mat(Color(0.92, 0.72, 0.16), 0.20, 0.45, 0.25)

	var holder := Node3D.new()
	holder.position = Vector3(0.04, -0.05, -0.26)
	holder.rotation = Vector3(deg_to_rad(-28.0), deg_to_rad(-16.0), deg_to_rad(8.0))
	root.add_child(holder)

	var backing := MeshInstance3D.new()
	var bk_m := BoxMesh.new(); bk_m.size = Vector3(0.24, 0.012, 0.32)
	backing.mesh = bk_m; backing.material_override = board_mat
	holder.add_child(backing)

	var sheet := MeshInstance3D.new()
	var sh_m := BoxMesh.new(); sh_m.size = Vector3(0.21, 0.008, 0.28)
	sheet.mesh = sh_m; sheet.position = Vector3(0.0, 0.009, 0.005); sheet.material_override = sheet_mat
	holder.add_child(sheet)

	# Линии чертежа (рамка и план комнат/фундамента)
	for li in range(4):
		var l_box := MeshInstance3D.new()
		var l_m := BoxMesh.new()
		if li < 2:
			l_m.size = Vector3(0.17, 0.004, 0.006)
			l_box.position = Vector3(0.0, 0.014, -0.07 + float(li) * 0.14)
		else:
			l_m.size = Vector3(0.006, 0.004, 0.146)
			l_box.position = Vector3(-0.085 + float(li - 2) * 0.17, 0.014, 0.003)
		l_box.mesh = l_m; l_box.material_override = line_mat
		holder.add_child(l_box)

	var clip := MeshInstance3D.new()
	var cl_m := BoxMesh.new(); cl_m.size = Vector3(0.09, 0.018, 0.026)
	clip.mesh = cl_m; clip.position = Vector3(0.0, 0.015, -0.142); clip.material_override = clip_mat
	holder.add_child(clip)

	var pencil := MeshInstance3D.new()
	var pn_m := CylinderMesh.new(); pn_m.top_radius = 0.005; pn_m.bottom_radius = 0.005; pn_m.height = 0.19; pn_m.radial_segments = 6
	pencil.mesh = pn_m; pencil.rotation = Vector3(PI * 0.5, 0.0, deg_to_rad(32.0))
	pencil.position = Vector3(0.05, 0.018, 0.02); pencil.material_override = pencil_mat
	holder.add_child(pencil)

	_reef_enable_gun_sun_and_shadows(root)
	return root

func _reef_build_detailed_sleeping_bag_v127() -> Node3D:
	var root := _build_detailed_sleeping_bag()
	var strap_mat := _reef_create_sun_specular_mat(Color(0.20, 0.22, 0.25), 0.35, 0.65, 0.25)
	var fold_mat := _reef_create_sun_specular_mat(Color(0.36, 0.52, 0.30), 0.10, 0.78, 0.22)
	for s_i in range(2):
		var strap := MeshInstance3D.new()
		var sm := BoxMesh.new(); sm.size = Vector3(1.12, 0.19, 0.08)
		strap.mesh = sm; strap.position = Vector3(0.0, 0.095, -0.15 + float(s_i) * 0.65); strap.material_override = strap_mat
		root.add_child(strap)
	var roll_top := MeshInstance3D.new()
	var rm := CylinderMesh.new(); rm.top_radius = 0.12; rm.bottom_radius = 0.12; rm.height = 1.06; rm.radial_segments = 10
	roll_top.mesh = rm; roll_top.rotation.z = PI * 0.5; roll_top.position = Vector3(0.0, 0.16, 0.88); roll_top.material_override = fold_mat
	root.add_child(roll_top)
	_reef_enable_gun_sun_and_shadows(root)
	return root

func _reef_build_detailed_crate_v127() -> Node3D:
	var root := _build_detailed_crate()
	var trim_mat := _reef_create_sun_specular_mat(Color(0.68, 0.72, 0.78), 0.85, 0.28, 0.38)
	var lock_mat := _reef_create_sun_specular_mat(Color(0.86, 0.66, 0.22), 0.88, 0.25, 0.35)
	for x_s in [-0.62, 0.62]:
		var corner := MeshInstance3D.new()
		var cm := BoxMesh.new(); cm.size = Vector3(0.06, 0.78, 0.86)
		corner.mesh = cm; corner.position = Vector3(x_s, 0.38, 0.0); corner.material_override = trim_mat
		root.add_child(corner)
	var clasp := MeshInstance3D.new()
	var clm := BoxMesh.new(); clm.size = Vector3(0.14, 0.12, 0.05)
	clasp.mesh = clm; clasp.position = Vector3(0.0, 0.58, 0.43); clasp.material_override = lock_mat
	root.add_child(clasp)
	_reef_enable_gun_sun_and_shadows(root)
	return root

func _reef_build_detailed_door_v127() -> Node3D:
	var root := Node3D.new()
	var wood_m := _reef_create_sun_specular_mat(Color(0.42, 0.24, 0.12), 0.15, 0.65, 0.25)
	var iron_m := _reef_create_sun_specular_mat(Color(0.24, 0.26, 0.30), 0.85, 0.32, 0.35)
	var leaf := MeshInstance3D.new()
	var lm := BoxMesh.new(); lm.size = Vector3(1.15, 2.25, 0.08)
	leaf.mesh = lm; leaf.position = Vector3(0.0, 1.125, 0.0); leaf.material_override = wood_m
	root.add_child(leaf)
	for bar_y in [0.45, 1.15, 1.85]:
		var bar := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(1.20, 0.09, 0.11)
		bar.mesh = bm; bar.position = Vector3(0.0, bar_y, 0.0); bar.material_override = iron_m
		root.add_child(bar)
	var handle := MeshInstance3D.new()
	var hm := BoxMesh.new(); hm.size = Vector3(0.04, 0.14, 0.14)
	handle.mesh = hm; handle.position = Vector3(0.42, 1.05, 0.08); handle.material_override = iron_m
	root.add_child(handle)
	_reef_enable_gun_sun_and_shadows(root)
	return root

func _reef_get_clear_item_icon(iid: String) -> String:
	if iid == "building_plan" or iid == "plan": return "📐"
	if iid == "sleeping_bag" or iid == "item_sleeping_bag": return "🛏️"
	if iid == "crate" or iid == "item_crate" or iid == "locker": return "🗄️"
	if iid == "door" or iid == "doorway": return "🚪"
	if iid == "furnace" or iid == "item_furnace": return "🔥"
	if iid == "workbench_l1" or iid == "item_workbench_l1": return "🛠️"
	if iid == "ak47" or iid == "rifle": return "🔫"
	if iid == "thompson" or iid == "mp5" or iid == "smg": return "🔫"
	if iid == "shotgun": return "🔫"
	if iid == "revolver" or iid == "pistol": return "🔫"
	if iid == "hatchet": return "🪓"
	if iid == "pickaxe": return "⛏️"
	if iid == "spear": return "🗡️"
	if iid == "medkit": return "💉"
	if iid == "bandage": return "🩹"
	if iid == "wood": return "🪵"
	if iid == "metal_ingot": return "🪙"
	if iid == "scrap": return "⚙️"
	return ""

func _build_detailed_c4() -> Node3D:
	var root = Node3D.new()
	var mat_pack = StandardMaterial3D.new(); mat_pack.albedo_color = Color(0.76, 0.72, 0.56); mat_pack.roughness = 0.88
	var mat_tape = StandardMaterial3D.new(); mat_tape.albedo_color = Color(0.14, 0.14, 0.15); mat_tape.roughness = 0.65
	var mat_metal = StandardMaterial3D.new(); mat_metal.albedo_color = Color(0.28, 0.30, 0.34); mat_metal.metallic = 0.75; mat_metal.roughness = 0.35
	var mat_pcb = StandardMaterial3D.new(); mat_pcb.albedo_color = Color(0.08, 0.36, 0.18); mat_pcb.roughness = 0.45
	var mat_lcd = StandardMaterial3D.new(); mat_lcd.albedo_color = Color(0.05, 0.18, 0.08); mat_lcd.emission_enabled = true; mat_lcd.emission = Color(0.18, 0.95, 0.35); mat_lcd.emission_energy_multiplier = 1.6
	var mat_wire_r = StandardMaterial3D.new(); mat_wire_r.albedo_color = Color(0.86, 0.16, 0.12); mat_wire_r.roughness = 0.45
	var mat_wire_b = StandardMaterial3D.new(); mat_wire_b.albedo_color = Color(0.16, 0.42, 0.88); mat_wire_b.roughness = 0.45
	var mat_led = StandardMaterial3D.new(); mat_led.albedo_color = Color(1.0, 0.12, 0.08); mat_led.emission_enabled = true; mat_led.emission = Color(1.0, 0.10, 0.05); mat_led.emission_energy_multiplier = 3.0

	# Два блока пластида (C4)
	for bx in [-0.042, 0.042]:
		var blk = MeshInstance3D.new()
		var bm = BoxMesh.new(); bm.size = Vector3(0.072, 0.058, 0.21)
		blk.mesh = bm; blk.position = Vector3(bx, -0.02, -0.14)
		blk.material_override = mat_pack; blk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(blk)

	# Две полосы чёрной изоленты, стягивающие блоки
	for tz in [-0.20, -0.08]:
		var strap = MeshInstance3D.new()
		var sm = BoxMesh.new(); sm.size = Vector3(0.162, 0.066, 0.026)
		strap.mesh = sm; strap.position = Vector3(0.0, -0.02, tz)
		strap.material_override = mat_tape; strap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(strap)

	# Плата детонатора сверху
	var pcb = MeshInstance3D.new()
	var pm = BoxMesh.new(); pm.size = Vector3(0.095, 0.014, 0.095)
	pcb.mesh = pm; pcb.position = Vector3(0.0, 0.015, -0.14)
	pcb.material_override = mat_pcb; pcb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(pcb)

	# Металлический экран/таймер
	var bezel = MeshInstance3D.new()
	var bzm = BoxMesh.new(); bzm.size = Vector3(0.074, 0.016, 0.044)
	bezel.mesh = bzm; bezel.position = Vector3(0.0, 0.024, -0.155)
	bezel.material_override = mat_metal; bezel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(bezel)

	var lcd = MeshInstance3D.new()
	var lm = BoxMesh.new(); lm.size = Vector3(0.062, 0.010, 0.032)
	lcd.mesh = lm; lcd.position = Vector3(0.0, 0.030, -0.155)
	lcd.material_override = mat_lcd; lcd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(lcd)

	# Кнопочная панель (3x2 мелкие клавиши)
	for row in range(2):
		for col in range(3):
			var key = MeshInstance3D.new()
			var km = BoxMesh.new(); km.size = Vector3(0.016, 0.010, 0.014)
			key.mesh = km
			key.position = Vector3(-0.022 + float(col) * 0.022, 0.026, -0.118 + float(row) * 0.018)
			key.material_override = mat_metal; key.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(key)

	# Красный и синий провода к детонатору
	var wr = MeshInstance3D.new()
	var wm = CylinderMesh.new(); wm.top_radius = 0.005; wm.bottom_radius = 0.005; wm.height = 0.085; wm.radial_segments = 6
	wr.mesh = wm; wr.position = Vector3(-0.052, 0.016, -0.15); wr.rotation.z = PI * 0.5
	wr.material_override = mat_wire_r; wr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(wr)

	var wb = MeshInstance3D.new()
	wb.mesh = wm; wb.position = Vector3(0.052, 0.016, -0.13); wb.rotation.z = PI * 0.5
	wb.material_override = mat_wire_b; wb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(wb)

	# Антенна сбоку
	var ant = MeshInstance3D.new()
	var am = CylinderMesh.new(); am.top_radius = 0.004; am.bottom_radius = 0.006; am.height = 0.14; am.radial_segments = 6
	ant.mesh = am; ant.position = Vector3(0.062, 0.068, -0.185)
	ant.material_override = mat_metal; ant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ant)

	# Мигающий красный светодиод (имя C4Led для мигания после броска)
	var led = MeshInstance3D.new()
	led.name = "C4Led"
	var led_m = SphereMesh.new(); led_m.radius = 0.014; led_m.height = 0.028; led_m.radial_segments = 8; led_m.rings = 5
	led.mesh = led_m; led.position = Vector3(0.036, 0.030, -0.192)
	led.material_override = mat_led; led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(led)
	return root

func _build_detailed_weapon(item_id: String) -> Node3D:
	if item_id in ["building_plan", "plan"]: return _reef_build_building_plan_model()
	if item_id in ["sleeping_bag", "item_sleeping_bag"]: return _reef_build_detailed_sleeping_bag_v127()
	if item_id in ["crate", "item_crate", "locker"]: return _reef_build_detailed_crate_v127()
	if item_id in ["door", "doorway"]: return _reef_build_detailed_door_v127()
	syringe_plunger = null; bow_string_node = null; bow_arrow_node = null
	if item_id == "medkit": return _build_detailed_syringe()
	if item_id == "bandage": return _build_detailed_bandage()
	var glb = _try_instantiate_glb(item_id)
	if glb != null: return glb
	var root = Node3D.new()
	if item_id == "c4":
		return _build_detailed_c4()
	if item_id == "spear":
		var shaft = MeshInstance3D.new(); var sm = CylinderMesh.new(); sm.top_radius = 0.018; sm.bottom_radius = 0.020; sm.height = 1.42; sm.radial_segments = 8; shaft.mesh = sm; shaft.rotation.x = PI * 0.5; shaft.position = Vector3(0.0, -0.02, -0.28); shaft.material_override = _shared_mats["wood"]; root.add_child(shaft)
		var tip = MeshInstance3D.new(); var tm = CylinderMesh.new(); tm.top_radius = 0.003; tm.bottom_radius = 0.036; tm.height = 0.24; tm.radial_segments = 6; tip.mesh = tm; tip.rotation.x = PI * 0.5; tip.position = Vector3(0.0, -0.02, -1.06); tip.material_override = _shared_mats["steel"]; root.add_child(tip)
		return root
	if item_id == "hatchet":
		var handle = MeshInstance3D.new(); var hm = BoxMesh.new(); hm.size = Vector3(0.038, 0.56, 0.048); handle.mesh = hm; handle.position = Vector3(0.0, -0.14, -0.14); handle.rotation.x = 0.25; handle.material_override = _shared_mats["wood"]; root.add_child(handle)
		var blade = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(0.032, 0.15, 0.24); blade.mesh = bm; blade.position = Vector3(0.0, 0.09, -0.22); blade.material_override = _shared_mats["steel"]; root.add_child(blade)
		return root
	if item_id == "pickaxe":
		var handle = MeshInstance3D.new(); var hm = BoxMesh.new(); hm.size = Vector3(0.038, 0.58, 0.044); handle.mesh = hm; handle.position = Vector3(0.0, -0.15, -0.14); handle.rotation.x = 0.22; handle.material_override = _shared_mats["wood"]; root.add_child(handle)
		var head = MeshInstance3D.new(); var hdm = BoxMesh.new(); hdm.size = Vector3(0.030, 0.045, 0.42); head.mesh = hdm; head.position = Vector3(0.0, 0.09, -0.16); head.material_override = _shared_mats["gunmetal"]; root.add_child(head)
		return root
	if item_id in ["empty", "hands", "fists", "none", ""]:
		return _reef_build_unarmed_hands()
	if item_id in ["ak47", "mp5", "smg", "thompson", "revolver", "pistol", "rifle", "shotgun"]:
		return _reef_get_cached_gun_template(item_id)
	if item_id == "rpg":
		var rpg_mat := StandardMaterial3D.new()
		rpg_mat.albedo_color = Color(0.24, 0.30, 0.18)
		rpg_mat.roughness = 0.52
		rpg_mat.metallic = 0.35

		var tube := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.052; tm.bottom_radius = 0.052; tm.height = 0.96; tm.radial_segments = 14
		tube.mesh = tm; tube.rotation.x = PI * 0.5; tube.position = Vector3(0.0, 0.01, -0.22)
		tube.material_override = rpg_mat; root.add_child(tube)

		var rear_cone := MeshInstance3D.new()
		var rcm := CylinderMesh.new()
		rcm.top_radius = 0.095; rcm.bottom_radius = 0.052; rcm.height = 0.18; rcm.radial_segments = 14
		rear_cone.mesh = rcm; rear_cone.rotation.x = PI * 0.5; rear_cone.position = Vector3(0.0, 0.01, 0.32)
		rear_cone.material_override = _shared_mats["gunmetal"]; rear_cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(rear_cone)

		var grip := MeshInstance3D.new()
		var gm := BoxMesh.new(); gm.size = Vector3(0.044, 0.14, 0.055)
		grip.mesh = gm; grip.position = Vector3(0.0, -0.09, -0.06); grip.rotation.x = -0.22
		grip.material_override = _shared_mats["wood"]; grip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(grip)

		var sight_ring := MeshInstance3D.new()
		var srm := TorusMesh.new(); srm.inner_radius = 0.022; srm.outer_radius = 0.028; srm.rings = 12; srm.ring_segments = 8
		sight_ring.mesh = srm; sight_ring.position = Vector3(0.0, 0.095, -0.34)
		sight_ring.material_override = _shared_mats["steel"]; sight_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(sight_ring)

		var front_flare := MeshInstance3D.new()
		var ffm := CylinderMesh.new()
		ffm.top_radius = 0.056; ffm.bottom_radius = 0.072; ffm.height = 0.14; ffm.radial_segments = 14
		front_flare.mesh = ffm; front_flare.rotation.x = PI * 0.5; front_flare.position = Vector3(0.0, 0.01, -0.74)
		front_flare.material_override = _shared_mats["gunmetal"]; root.add_child(front_flare)

		var warhead := MeshInstance3D.new()
		var whm := CylinderMesh.new()
		whm.top_radius = 0.012; whm.bottom_radius = 0.068; whm.height = 0.24; whm.radial_segments = 12
		warhead.mesh = whm; warhead.rotation.x = PI * 0.5; warhead.position = Vector3(0.0, 0.01, -0.90)
		warhead.material_override = _shared_mats["barrel_red"]; root.add_child(warhead)

		var sight := MeshInstance3D.new()
		var sm := BoxMesh.new(); sm.size = Vector3(0.048, 0.065, 0.22)
		sight.mesh = sm; sight.position = Vector3(-0.075, 0.075, -0.24)
		sight.material_override = _shared_mats["steel"]; root.add_child(sight)

		var rear_grip := MeshInstance3D.new()
		var rgm := BoxMesh.new(); rgm.size = Vector3(0.042, 0.15, 0.055)
		rear_grip.mesh = rgm; rear_grip.position = Vector3(0.0, -0.09, -0.14); rear_grip.rotation.x = 0.22
		rear_grip.material_override = _shared_mats["wood"]; rear_grip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(rear_grip)

		var front_grip := MeshInstance3D.new()
		var fgm := BoxMesh.new(); fgm.size = Vector3(0.040, 0.12, 0.048)
		front_grip.mesh = fgm; front_grip.position = Vector3(0.0, -0.08, -0.44); front_grip.rotation.x = -0.18
		front_grip.material_override = _shared_mats["wood"]; root.add_child(front_grip)
		return root

	var rock = MeshInstance3D.new(); var rkm = SphereMesh.new(); rkm.radius = 0.11; rkm.height = 0.18; rkm.radial_segments = 8; rkm.rings = 5; rock.mesh = rkm; rock.position = Vector3(0.0, -0.02, -0.12); rock.material_override = _shared_mats["stone"]; root.add_child(rock)
	return root

func _build_character_rig(with_weapon_slot: bool = false, variant: Dictionary = {}) -> Dictionary:
	var suit_col: Color = variant.get("suit", Color(0.90, 0.64, 0.12))
	var armor_col: Color = variant.get("armor", Color(0.18, 0.20, 0.24))
	var visor_col: Color = variant.get("visor", Color(0.95, 0.30, 0.16))
	var m_suit = StandardMaterial3D.new(); m_suit.albedo_color = suit_col; m_suit.roughness = 0.65
	var m_arm = StandardMaterial3D.new(); m_arm.albedo_color = armor_col; m_arm.metallic = 0.55; m_arm.roughness = 0.45
	var m_vis = StandardMaterial3D.new(); m_vis.albedo_color = visor_col; m_vis.emission_enabled = true; m_vis.emission = visor_col; m_vis.emission_energy_multiplier = 1.8
	var root = Node3D.new()
	var torso = MeshInstance3D.new(); var tm = BoxMesh.new(); tm.size = Vector3(0.66, 0.84, 0.36); torso.mesh = tm; torso.position.y = 1.02; torso.material_override = m_suit; root.add_child(torso)
	var vest = MeshInstance3D.new(); var vm = BoxMesh.new(); vm.size = Vector3(0.70, 0.52, 0.40); vest.mesh = vm; vest.position.y = 1.14; vest.material_override = m_arm; root.add_child(vest)
	var head = MeshInstance3D.new(); var hm = BoxMesh.new(); hm.size = Vector3(0.42, 0.42, 0.42); head.mesh = hm; head.position.y = 1.68; head.material_override = m_suit; root.add_child(head)
	var helmet = MeshInstance3D.new(); var hlm = BoxMesh.new(); hlm.size = Vector3(0.46, 0.24, 0.46); helmet.mesh = hlm; helmet.position.y = 1.80; helmet.material_override = m_arm; root.add_child(helmet)
	var visor = MeshInstance3D.new(); var vsm = BoxMesh.new(); vsm.size = Vector3(0.38, 0.11, 0.10); visor.mesh = vsm; visor.position = Vector3(0.0, 1.68, -0.20); visor.material_override = m_vis; root.add_child(visor)
	var leg_m = BoxMesh.new(); leg_m.size = Vector3(0.24, 0.62, 0.26)
	var leg_l = MeshInstance3D.new(); leg_l.mesh = leg_m; leg_l.position = Vector3(-0.17, 0.31, 0.0); leg_l.material_override = m_suit
	var leg_r = MeshInstance3D.new(); leg_r.mesh = leg_m; leg_r.position = Vector3(0.17, 0.31, 0.0); leg_r.material_override = m_suit
	root.add_child(leg_l); root.add_child(leg_r)
	var arm_m = BoxMesh.new(); arm_m.size = Vector3(0.18, 0.56, 0.18)
	var arm_l = MeshInstance3D.new(); arm_l.mesh = arm_m; arm_l.position = Vector3(-0.44, 1.05, -0.14); arm_l.rotation.x = -0.55; arm_l.material_override = m_suit
	var arm_r = MeshInstance3D.new(); arm_r.mesh = arm_m; arm_r.position = Vector3(0.44, 1.05, -0.18); arm_r.rotation.x = -0.75; arm_r.material_override = m_suit
	root.add_child(arm_l); root.add_child(arm_r)
	var w_slot: Node3D = null
	if with_weapon_slot: w_slot = Node3D.new(); w_slot.position = Vector3(0.34, 1.12, -0.32); root.add_child(w_slot)
	return { "root": root, "leg_l": leg_l, "leg_r": leg_r, "weapon_slot": w_slot }

func _spawn_interactive_furnace(pos: Vector3) -> StaticBody3D:
	var body = StaticBody3D.new(); body.position = pos
	var col = CollisionShape3D.new(); var bs = BoxShape3D.new(); bs.size = Vector3(1.35, 1.8, 1.35); col.shape = bs; col.position.y = 0.9; body.add_child(col)
	body.add_child(_build_detailed_furnace()); body.set_meta("type", "furnace"); return body

func _spawn_loot_container(pos: Vector3, title: String, items: Array) -> void:
	var body = StaticBody3D.new(); body.position = pos
	var col = CollisionShape3D.new(); var bs = BoxShape3D.new(); bs.size = Vector3(1.3, 0.85, 0.9); col.shape = bs; col.position.y = 0.42; body.add_child(col)
	body.add_child(_build_detailed_crate())
	var beacon_mi := MeshInstance3D.new()
	var beacon_m := SphereMesh.new(); beacon_m.radius = 0.09; beacon_m.height = 0.18; beacon_m.radial_segments = 6; beacon_m.rings = 3
	beacon_mi.mesh = beacon_m
	beacon_mi.position = Vector3(0.0, 1.08, 0.0)
	beacon_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var beacon_mat := StandardMaterial3D.new()
	beacon_mat.albedo_color = Color(1.0, 0.72, 0.24)
	beacon_mat.emission_enabled = true
	beacon_mat.emission = Color(1.0, 0.62, 0.16)
	beacon_mat.emission_energy_multiplier = 2.2
	beacon_mi.material_override = beacon_mat
	body.add_child(beacon_mi)
	body.set_meta("type", "container"); body.set_meta("title", title); body.set_meta("loot", items)
	add_child(body); loot_containers.append(body)

func _load_profile() -> void:
	var cfg = ConfigFile.new()
	if cfg.load(PROFILE_CFG_PATH) == OK:
		player_nick = cfg.get_value("p", "nick", "Survivor_RU")
		player_coins = cfg.get_value("p", "coins", 500)

func _save_profile() -> void:
	var cfg = ConfigFile.new()
	cfg.set_value("p", "nick", player_nick); cfg.set_value("p", "coins", player_coins); cfg.save(PROFILE_CFG_PATH)

func _make_rust_box(bg_col: Color, border_col: Color = Color(0.32, 0.35, 0.39, 0.78), radius: int = 4) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.bg_color = bg_col; sb.border_color = border_col; sb.set_border_width_all(1); sb.set_corner_radius_all(radius)
	return sb

func _make_icon_btn(icon_key: String, pos: Vector2, sz: Vector2, bg_col: Color = Color(0.11, 0.12, 0.15, 0.90), border_col: Color = Color(0.85, 0.35, 0.18, 0.85), radius: int = 5) -> Button:
	var b = Button.new()
	b.position = pos; b.size = sz; b.text = ""
	b.icon = _icon_textures.get(icon_key, null)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.expand_icon = true
	b.add_theme_stylebox_override("normal", _make_rust_box(bg_col, border_col, radius))
	b.add_theme_stylebox_override("pressed", _make_rust_box(bg_col.lightened(0.18), border_col, radius))
	return b

func _get_active_menu_skin() -> Dictionary:
	for sk in MENU_SKINS:
		if str(sk.get("id", "")) == selected_menu_skin_id:
			return sk
	return MENU_SKINS[0]

func _build_detailed_reef_skin_rig(sk: Dictionary) -> Dictionary:
	var rig := _build_character_rig(true, {
		"suit": sk.get("suit", Color(0.15, 0.18, 0.15)),
		"armor": sk.get("armor", Color(0.10, 0.11, 0.13)),
		"visor": sk.get("visor", Color(0.96, 0.42, 0.14))
	})
	var root: Node3D = rig["root"]
	var detail_root := Node3D.new()
	detail_root.name = "SkinDetails"
	root.add_child(detail_root)

	var m_pouch := StandardMaterial3D.new()
	m_pouch.albedo_color = sk.get("pouch", Color(0.28, 0.22, 0.14))
	m_pouch.roughness = 0.72

	var m_acc := StandardMaterial3D.new()
	m_acc.albedo_color = sk.get("accent", Color(0.95, 0.55, 0.18))
	m_acc.metallic = 0.45
	m_acc.roughness = 0.36

	var m_metal: StandardMaterial3D = _shared_mats.get("gunmetal", StandardMaterial3D.new())

	# Рюкзак за спиной с верхним клапаном, боковыми карманами и ремнями
	var pack_m := BoxMesh.new()
	pack_m.size = Vector3(0.44, 0.52, 0.18)
	var pack_mi := MeshInstance3D.new()
	pack_mi.mesh = pack_m
	pack_mi.position = Vector3(0.0, 1.12, 0.25)
	pack_mi.material_override = m_pouch
	pack_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	detail_root.add_child(pack_mi)

	var lid_m := BoxMesh.new()
	lid_m.size = Vector3(0.46, 0.12, 0.20)
	var lid_mi := MeshInstance3D.new()
	lid_mi.mesh = lid_m
	lid_mi.position = Vector3(0.0, 1.38, 0.25)
	lid_mi.material_override = m_acc
	lid_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	detail_root.add_child(lid_mi)

	# Боковые подсумки на поясе и нагруднике
	var pouch_m := BoxMesh.new()
	pouch_m.size = Vector3(0.13, 0.16, 0.12)
	var pouch_coords := [
		Vector3(-0.37, 0.88, 0.06),
		Vector3(0.37, 0.88, 0.06),
		Vector3(-0.18, 1.24, -0.21),
		Vector3(0.18, 1.24, -0.21),
		Vector3(-0.24, 1.06, 0.26),
		Vector3(0.24, 1.06, 0.26),
	]
	for p_i in range(pouch_coords.size()):
		var p_mi := MeshInstance3D.new()
		p_mi.mesh = pouch_m
		p_mi.position = pouch_coords[p_i]
		p_mi.material_override = m_pouch if p_i % 2 == 0 else m_metal
		p_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		detail_root.add_child(p_mi)

	# Плечевые накладки и коленные щитки
	var pad_m := BoxMesh.new()
	pad_m.size = Vector3(0.22, 0.12, 0.24)
	for sx in [-0.46, 0.46]:
		var sh_pad := MeshInstance3D.new()
		sh_pad.mesh = pad_m
		sh_pad.position = Vector3(sx, 1.34, -0.02)
		sh_pad.rotation.z = -0.28 if sx < 0.0 else 0.28
		sh_pad.material_override = m_acc
		sh_pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		detail_root.add_child(sh_pad)

	# Тактический гребень/антенна на шлеме
	var rail_m := BoxMesh.new()
	rail_m.size = Vector3(0.06, 0.07, 0.34)
	var rail_mi := MeshInstance3D.new()
	rail_mi.mesh = rail_m
	rail_mi.position = Vector3(0.0, 1.94, 0.02)
	rail_mi.material_override = m_acc
	rail_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	detail_root.add_child(rail_mi)

	return rig

func _apply_menu_skin_to_hero(sk: Dictionary) -> void:
	if is_instance_valid(cutscene_hero):
		cutscene_hero.queue_free()
		cutscene_hero = null
	var rig := _build_detailed_reef_skin_rig(sk)
	cutscene_hero = rig["root"]
	cutscene_hero.position = cutscene_camp_pos + Vector3(0.25, 0.0, 0.35)
	cutscene_hero.rotation.y = 0.22
	var gun_m := _build_detailed_weapon("ak47")
	gun_m.scale = Vector3.ONE * 1.15
	var w_slot_node: Node3D = rig["weapon_slot"]
	if is_instance_valid(w_slot_node):
		w_slot_node.add_child(gun_m)
	add_child(cutscene_hero)
	_reef_hero_detail_node = cutscene_hero

func _open_reef_shop_panel() -> void:
	if is_instance_valid(_reef_options_panel):
		_reef_options_panel.visible = false
	if is_instance_valid(_reef_shop_panel):
		_reef_shop_panel.queue_free()
		_reef_shop_panel = null

	var parent_ui: Node = menu_layer if (in_cutscene_menu and is_instance_valid(menu_layer)) else (hud_layer if is_instance_valid(hud_layer) else self)
	var p := Panel.new()
	p.name = "ReefSkinShop"
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.position = Vector2(-210, -155)
	p.size = Vector2(420, 310)
	p.z_index = 95
	p.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.09, 0.12, 0.97), Color(0.95, 0.44, 0.16, 0.96), 5))
	parent_ui.add_child(p)
	_reef_shop_panel = p

	var hdr := Label.new()
	hdr.text = "МАГАЗИН СКИНОВ • DEAD REEF (%d COINS)" % player_coins
	hdr.position = Vector2(14, 12)
	hdr.add_theme_font_size_override("font_size", 12)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.80, 0.38))
	p.add_child(hdr)

	for i in range(MENU_SKINS.size()):
		var sk: Dictionary = MENU_SKINS[i]
		var sid := str(sk["id"])
		var sname := str(sk["name"])
		var price := int(sk["price"])
		var is_owned := (sid in unlocked_menu_skins) or price <= 0
		var is_eq := (selected_menu_skin_id == sid)

		var row_btn := Button.new()
		row_btn.position = Vector2(14, 44 + i * 52)
		row_btn.size = Vector2(392, 44)
		row_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row_btn.add_theme_font_size_override("font_size", 11)
		var status_txt := "НАДЕТ" if is_eq else ("НАДЕТЬ" if is_owned else ("КУПИТЬ: %d COINS" % price))
		row_btn.text = "  %s  [рюкзак, подсумки, накладки, визор]  —  %s" % [sname, status_txt]
		row_btn.add_theme_stylebox_override("normal", _make_rust_box(
			Color(0.22, 0.15, 0.10, 0.94) if is_eq else Color(0.13, 0.15, 0.19, 0.92),
			Color(1.0, 0.62, 0.22, 0.95) if is_eq else Color(0.55, 0.60, 0.68, 0.75),
			3
		))
		row_btn.pressed.connect(func():
			if is_owned or sid in unlocked_menu_skins:
				selected_menu_skin_id = sid
				_apply_menu_skin_to_hero(sk)
				_open_reef_shop_panel()
			elif player_coins >= price:
				player_coins -= price
				unlocked_menu_skins.append(sid)
				selected_menu_skin_id = sid
				_save_profile()
				if is_instance_valid(coins_lbl):
					coins_lbl.text = "%s  •  %d COINS" % [player_nick, player_coins]
				_apply_menu_skin_to_hero(sk)
				_open_reef_shop_panel()
		)
		p.add_child(row_btn)

	var close_b := Button.new()
	close_b.position = Vector2(14, 262)
	close_b.size = Vector2(392, 34)
	close_b.text = "ЗАКРЫТЬ"
	close_b.pressed.connect(func():
		if is_instance_valid(_reef_shop_panel):
			_reef_shop_panel.visible = false
	)
	p.add_child(close_b)

func _open_reef_inventory_panel() -> void:
	if is_instance_valid(_reef_shop_panel):
		_reef_shop_panel.visible = false
	if is_instance_valid(_reef_options_panel):
		_reef_options_panel.visible = false
	if is_instance_valid(_v11_settings_panel):
		_v11_settings_panel.visible = false
	if is_instance_valid(_reef_inventory_panel):
		_reef_inventory_panel.queue_free()
		_reef_inventory_panel = null

	var parent_ui: Node = menu_layer if (in_cutscene_menu and is_instance_valid(menu_layer)) else (hud_layer if is_instance_valid(hud_layer) else self)
	var p := Panel.new()
	p.name = "ReefInventoryPanel"
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.position = Vector2(-240, -165)
	p.size = Vector2(480, 330)
	p.z_index = 96
	p.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.09, 0.12, 0.98), Color(0.95, 0.44, 0.16, 0.96), 5))
	parent_ui.add_child(p)
	_reef_inventory_panel = p

	var hdr := Label.new()
	hdr.text = "ИНВЕНТАРЬ • DEAD REEF (%d ПОЗИЦИЙ)" % bag_items.size()
	hdr.position = Vector2(16, 12)
	hdr.add_theme_font_size_override("font_size", 13)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.80, 0.38))
	p.add_child(hdr)

	var max_show := mini(bag_items.size(), 12)
	for i in range(max_show):
		var it: Dictionary = bag_items[i]
		var col := i % 2
		var row := i / 2
		var card := Panel.new()
		card.position = Vector2(16 + col * 226, 44 + row * 38)
		card.size = Vector2(216, 32)
		card.add_theme_stylebox_override("panel", _make_rust_box(Color(0.12, 0.14, 0.18, 0.92), Color(0.45, 0.50, 0.58, 0.7), 3))
		p.add_child(card)

		var lbl := Label.new()
		lbl.text = "%s  ×%d" % [str(it.get("name", it.get("id", "Item"))), int(it.get("count", 1))]
		lbl.position = Vector2(10, 8)
		lbl.add_theme_font_size_override("font_size", 11)
		card.add_child(lbl)

	var refill_btn := Button.new()
	refill_btn.position = Vector2(16, 282)
	refill_btn.size = Vector2(216, 34)
	refill_btn.text = "ПОПОЛНИТЬ ПАТРОНЫ И МЕД"
	refill_btn.pressed.connect(func():
		for it in bag_items:
			var iid := str(it.get("id", ""))
			if iid in ["ammo_556", "ammo_9mm", "ammo_12g"]:
				it["count"] = int(it.get("count", 0)) + 120
			elif iid in ["medkit", "bandage"]:
				it["count"] = int(it.get("count", 0)) + 4
		_open_reef_inventory_panel()
	)
	p.add_child(refill_btn)

	var close_b := Button.new()
	close_b.position = Vector2(248, 282)
	close_b.size = Vector2(216, 34)
	close_b.text = "ЗАКРЫТЬ"
	close_b.pressed.connect(func():
		if is_instance_valid(_reef_inventory_panel):
			_reef_inventory_panel.visible = false
	)
	p.add_child(close_b)

func _apply_custom_btn_transform(btn_key: String) -> void:
	var target_b: Control = null
	if btn_key == "ADS" and is_instance_valid(_v11_ads_btn):
		target_b = _v11_ads_btn
	if not is_instance_valid(target_b):
		return
	var base_pos := Vector2(-176.0, -186.0)
	var off: Vector2 = _reef_custom_btn_offsets.get(btn_key, Vector2.ZERO)
	var sc: float = float(_reef_custom_btn_scales.get(btn_key, 1.0))
	target_b.position = base_pos + off
	target_b.scale = Vector2.ONE * sc

func _get_hud_editor_icon_tex(key_name: String) -> Texture2D:
	var map_keys := {
		"FIRE": "fire",
		"ADS": "aim",
		"JUMP": "jump",
		"USE": "use",
		"RELOAD": "reload",
		"ROTATE": "rotate",
		"CRAFT": "craft",
		"MAP": "map",
		"BUILD": "build",
		"INV": "bag",
		"MENU": "menu",
		"JOY": "item_interior",
	}
	var ik: String = str(map_keys.get(key_name, "use"))
	if not _icon_textures.has(ik):
		_icon_textures[ik] = _make_icon_texture(ik)
	return _icon_textures.get(ik)

func _open_reef_button_editor() -> void:
	if is_instance_valid(_v11_settings_panel):
		_v11_settings_panel.visible = false
	if is_instance_valid(_reef_btn_editor_panel):
		_reef_btn_editor_panel.queue_free()
		_reef_btn_editor_panel = null

	var parent_ui: Node = menu_layer if (in_cutscene_menu and is_instance_valid(menu_layer)) else (hud_layer if is_instance_valid(hud_layer) else self)
	var vp_sz := get_viewport().get_visible_rect().size if get_viewport() else Vector2(1280, 720)

	var root_p := Panel.new()
	root_p.name = "ReefButtonEditorLightClean"
	root_p.position = Vector2(0, 0)
	root_p.size = vp_sz
	root_p.z_index = 115
	root_p.add_theme_stylebox_override("panel", _make_rust_box(Color(0.84, 0.91, 0.96, 0.96), Color(0.28, 0.56, 0.78, 0.85), 0))
	parent_ui.add_child(root_p)
	_reef_btn_editor_panel = root_p

	var sky_band := ColorRect.new()
	sky_band.color = Color(0.92, 0.96, 0.99, 0.85)
	sky_band.position = Vector2(0.0, 0.0)
	sky_band.size = Vector2(vp_sz.x, vp_sz.y * 0.48)
	sky_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_p.add_child(sky_band)

	var sea_band := ColorRect.new()
	sea_band.color = Color(0.68, 0.84, 0.93, 0.75)
	sea_band.position = Vector2(0.0, vp_sz.y * 0.48)
	sea_band.size = Vector2(vp_sz.x, vp_sz.y * 0.52)
	sea_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_p.add_child(sea_band)

	var hdr := Label.new()
	hdr.text = "НАСТРОЙКА КНОПОК HUD • ИКОНКИ И ПЕРЕТАСКИВАНИЕ"
	hdr.position = Vector2(20, 12)
	hdr.add_theme_font_size_override("font_size", 14)
	hdr.add_theme_color_override("font_color", Color(0.10, 0.24, 0.36))
	root_p.add_child(hdr)

	var cur_off: Vector2 = _reef_custom_btn_offsets.get(_reef_btn_editor_selected, Vector2.ZERO)
	var cur_sc: float = float(_reef_custom_btn_scales.get(_reef_btn_editor_selected, 1.0))

	var info_lbl := Label.new()
	info_lbl.text = "Выбрана: %s  |  Смещение: (%.0f, %.0f)  |  Масштаб: %.0f%%  |  Поставь палец и тяни!" % [_reef_btn_editor_selected, cur_off.x, cur_off.y, cur_sc * 100.0]
	info_lbl.position = Vector2(20, 104)
	info_lbl.add_theme_font_size_override("font_size", 11)
	info_lbl.add_theme_color_override("font_color", Color(0.10, 0.24, 0.36))
	root_p.add_child(info_lbl)

	var btn_keys: Array = ["FIRE", "ADS", "JUMP", "USE", "RELOAD", "ROTATE", "CRAFT", "MAP", "BUILD", "INV", "MENU", "JOY"]
	var disp_btns: Dictionary = {}
	var sel_btns: Dictionary = {}
	var drag_state := { "active": false, "key": "", "last_pos": Vector2.ZERO, "moved": false }

	var refresh_styles := func():
		for k_any in btn_keys:
			var kk := str(k_any)
			var is_s := (_reef_btn_editor_selected == kk)
			if sel_btns.has(kk) and is_instance_valid(sel_btns[kk]):
				var sb: Button = sel_btns[kk]
				sb.add_theme_stylebox_override("normal", _make_rust_box(Color(0.92, 0.44, 0.14, 0.96) if is_s else Color(0.96, 0.98, 1.0, 0.92), Color(0.14, 0.36, 0.56, 0.90), 4))
			if disp_btns.has(kk) and is_instance_valid(disp_btns[kk]):
				var db: Button = disp_btns[kk]
				db.add_theme_stylebox_override("normal", _make_rust_box(Color(0.92, 0.44, 0.14, 0.96) if is_s else Color(0.14, 0.34, 0.52, 0.92), Color(1.0, 1.0, 1.0, 0.95) if is_s else Color(0.85, 0.92, 0.98, 0.85), 5))
		var co: Vector2 = _reef_custom_btn_offsets.get(_reef_btn_editor_selected, Vector2.ZERO)
		var cs: float = float(_reef_custom_btn_scales.get(_reef_btn_editor_selected, 1.0))
		info_lbl.text = "Выбрана: %s  |  Смещение: (%.0f, %.0f)  |  Масштаб: %.0f%%  |  Поставь палец и тяни!" % [_reef_btn_editor_selected, co.x, co.y, cs * 100.0]

	for bi in range(btn_keys.size()):
		var k := str(btn_keys[bi])
		var sel_b := Button.new()
		var row_i := bi / 6
		var col_i := bi % 6
		sel_b.position = Vector2(20.0 + float(col_i) * 84.0, 38.0 + float(row_i) * 32.0)
		sel_b.size = Vector2(78.0, 27.0)
		sel_b.text = k
		sel_b.icon = _get_hud_editor_icon_tex(k)
		sel_b.expand_icon = true
		sel_b.add_theme_font_size_override("font_size", 9)
		sel_b.pressed.connect(func():
			_reef_btn_editor_selected = k
			refresh_styles.call()
		)
		root_p.add_child(sel_b)
		sel_btns[k] = sel_b

	for bi in range(btn_keys.size()):
		var k := str(btn_keys[bi])
		var boff: Vector2 = _reef_custom_btn_offsets.get(k, Vector2.ZERO)
		var bsc: float = float(_reef_custom_btn_scales.get(k, 1.0))
		var disp_btn := Button.new()
		disp_btn.text = k
		disp_btn.icon = _get_hud_editor_icon_tex(k)
		disp_btn.expand_icon = true
		var base_x := clampf(vp_sz.x * 0.42 + float(bi % 4) * 104.0, 16.0, maxf(16.0, vp_sz.x - 110.0))
		var base_y := clampf(vp_sz.y * 0.28 + float(bi / 4) * 76.0, 196.0, maxf(196.0, vp_sz.y - 68.0))
		var b_sz := Vector2(92.0 * bsc, 44.0 * bsc)
		disp_btn.size = b_sz
		disp_btn.position = Vector2(
			clampf(base_x + boff.x, 8.0, maxf(8.0, vp_sz.x - b_sz.x - 8.0)),
			clampf(base_y + boff.y, 192.0, maxf(192.0, vp_sz.y - b_sz.y - 8.0))
		)
		var b_ref := disp_btn
		var k_ref := k
		var bx_ref := base_x
		var by_ref := base_y
		b_ref.button_down.connect(func():
			drag_state["active"] = true
			drag_state["key"] = k_ref
			drag_state["moved"] = false
			drag_state["last_pos"] = get_viewport().get_mouse_position() if get_viewport() else Vector2.ZERO
			_reef_btn_editor_selected = k_ref
			refresh_styles.call()
		)
		b_ref.button_up.connect(func():
			if bool(drag_state["active"]) and str(drag_state["key"]) == k_ref:
				drag_state["active"] = false
				_apply_custom_btn_transform(k_ref)
				refresh_styles.call()
		)
		b_ref.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventScreenTouch:
				if ev.pressed:
					drag_state["active"] = true
					drag_state["key"] = k_ref
					drag_state["moved"] = false
					drag_state["last_pos"] = ev.position
					_reef_btn_editor_selected = k_ref
					refresh_styles.call()
				else:
					if bool(drag_state["active"]) and str(drag_state["key"]) == k_ref:
						drag_state["active"] = false
						_apply_custom_btn_transform(k_ref)
						refresh_styles.call()
			elif ev is InputEventScreenDrag and bool(drag_state["active"]) and str(drag_state["key"]) == k_ref:
				var delta_s: Vector2 = ev.position - Vector2(drag_state["last_pos"])
				drag_state["last_pos"] = ev.position
				drag_state["moved"] = true
				var cur_sz: Vector2 = b_ref.size
				var new_pos := Vector2(
					clampf(b_ref.position.x + delta_s.x, 8.0, maxf(8.0, vp_sz.x - cur_sz.x - 8.0)),
					clampf(b_ref.position.y + delta_s.y, 192.0, maxf(192.0, vp_sz.y - cur_sz.y - 8.0))
				)
				b_ref.position = new_pos
				var cur_os := Vector2(new_pos.x - bx_ref, new_pos.y - by_ref)
				_reef_custom_btn_offsets[k_ref] = cur_os
				info_lbl.text = "Выбрана: %s  |  Смещение: (%.0f, %.0f)  |  Масштаб: %.0f%%  |  Поставь палец и тяни!" % [k_ref, cur_os.x, cur_os.y, float(_reef_custom_btn_scales.get(k_ref, 1.0)) * 100.0]
				b_ref.accept_event()
			elif ev is InputEventMouseMotion and bool(drag_state["active"]) and str(drag_state["key"]) == k_ref:
				var delta_p: Vector2 = ev.global_position - Vector2(drag_state["last_pos"])
				drag_state["last_pos"] = ev.global_position
				drag_state["moved"] = true
				var cur_sz2: Vector2 = b_ref.size
				var new_pos2 := Vector2(
					clampf(b_ref.position.x + delta_p.x, 8.0, maxf(8.0, vp_sz.x - cur_sz2.x - 8.0)),
					clampf(b_ref.position.y + delta_p.y, 192.0, maxf(192.0, vp_sz.y - cur_sz2.y - 8.0))
				)
				b_ref.position = new_pos2
				var cur_o2 := Vector2(new_pos2.x - bx_ref, new_pos2.y - by_ref)
				_reef_custom_btn_offsets[k_ref] = cur_o2
				info_lbl.text = "Выбрана: %s  |  Смещение: (%.0f, %.0f)  |  Масштаб: %.0f%%  |  Поставь палец и тяни!" % [k_ref, cur_o2.x, cur_o2.y, float(_reef_custom_btn_scales.get(k_ref, 1.0)) * 100.0]
				b_ref.accept_event()
		)
		root_p.add_child(disp_btn)
		disp_btns[k] = disp_btn

	refresh_styles.call()

	var move_specs: Array = [
		{ "txt": "← ВЛЕВО", "dx": -18.0, "dy": 0.0, "x": 20.0, "y": 128.0 },
		{ "txt": "ВПРАВО →", "dx": 18.0, "dy": 0.0, "x": 124.0, "y": 128.0 },
		{ "txt": "↑ ВВЕРХ", "dx": 0.0, "dy": -18.0, "x": 228.0, "y": 128.0 },
		{ "txt": "ВНИЗ ↓", "dx": 0.0, "dy": 18.0, "x": 332.0, "y": 128.0 },
	]
	for ms in move_specs:
		var mb := Button.new()
		mb.position = Vector2(float(ms["x"]), float(ms["y"]))
		mb.size = Vector2(96, 34)
		mb.text = str(ms["txt"])
		mb.add_theme_font_size_override("font_size", 10)
		var mdx := float(ms["dx"])
		var mdy := float(ms["dy"])
		mb.pressed.connect(func():
			var noff: Vector2 = _reef_custom_btn_offsets.get(_reef_btn_editor_selected, Vector2.ZERO) + Vector2(mdx, mdy)
			_reef_custom_btn_offsets[_reef_btn_editor_selected] = noff
			_apply_custom_btn_transform(_reef_btn_editor_selected)
			if disp_btns.has(_reef_btn_editor_selected) and is_instance_valid(disp_btns[_reef_btn_editor_selected]):
				var db: Button = disp_btns[_reef_btn_editor_selected]
				db.position += Vector2(mdx, mdy)
			refresh_styles.call()
		)
		root_p.add_child(mb)

	var size_down := Button.new()
	size_down.position = Vector2(20, 170)
	size_down.size = Vector2(142, 34)
	size_down.text = "РАЗМЕР -"
	size_down.pressed.connect(func():
		var nsc := clampf(float(_reef_custom_btn_scales.get(_reef_btn_editor_selected, 1.0)) - 0.12, 0.65, 1.65)
		_reef_custom_btn_scales[_reef_btn_editor_selected] = nsc
		_apply_custom_btn_transform(_reef_btn_editor_selected)
		if disp_btns.has(_reef_btn_editor_selected) and is_instance_valid(disp_btns[_reef_btn_editor_selected]):
			var db: Button = disp_btns[_reef_btn_editor_selected]
			db.size = Vector2(92.0 * nsc, 44.0 * nsc)
		refresh_styles.call()
	)
	root_p.add_child(size_down)

	var size_up := Button.new()
	size_up.position = Vector2(172, 170)
	size_up.size = Vector2(142, 34)
	size_up.text = "РАЗМЕР +"
	size_up.pressed.connect(func():
		var nsc := clampf(float(_reef_custom_btn_scales.get(_reef_btn_editor_selected, 1.0)) + 0.12, 0.65, 1.65)
		_reef_custom_btn_scales[_reef_btn_editor_selected] = nsc
		_apply_custom_btn_transform(_reef_btn_editor_selected)
		if disp_btns.has(_reef_btn_editor_selected) and is_instance_valid(disp_btns[_reef_btn_editor_selected]):
			var db: Button = disp_btns[_reef_btn_editor_selected]
			db.size = Vector2(92.0 * nsc, 44.0 * nsc)
		refresh_styles.call()
	)
	root_p.add_child(size_up)

	var done_btn := Button.new()
	done_btn.position = Vector2(20, vp_sz.y - 54)
	done_btn.size = Vector2(180, 36)
	done_btn.text = "ГОТОВО"
	done_btn.pressed.connect(func():
		for k_any in btn_keys:
			_apply_custom_btn_transform(str(k_any))
		if is_instance_valid(_reef_btn_editor_panel):
			_reef_btn_editor_panel.visible = false
	)
	root_p.add_child(done_btn)

func _open_reef_options_panel() -> void:
	if is_instance_valid(_reef_shop_panel):
		_reef_shop_panel.visible = false
	if is_instance_valid(_reef_options_panel):
		_reef_options_panel.queue_free()
		_reef_options_panel = null

	var parent_ui: Node = menu_layer if (in_cutscene_menu and is_instance_valid(menu_layer)) else (hud_layer if is_instance_valid(hud_layer) else self)
	var p := Panel.new()
	p.name = "ReefOptionsPanel"
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.position = Vector2(-195, -135)
	p.size = Vector2(390, 270)
	p.z_index = 95
	p.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.09, 0.12, 0.97), Color(0.95, 0.44, 0.16, 0.96), 5))
	parent_ui.add_child(p)
	_reef_options_panel = p

	var hdr := Label.new()
	hdr.text = "ОПЦИИ • DEAD REEF"
	hdr.position = Vector2(14, 12)
	hdr.add_theme_font_size_override("font_size", 13)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.80, 0.38))
	p.add_child(hdr)

	var aim_assist_btn := Button.new()
	aim_assist_btn.position = Vector2(14, 50)
	aim_assist_btn.size = Vector2(362, 38)
	aim_assist_btn.text = "ПРИЦЕЛИВАНИЕ И ПРИЦЕНТРОЙКА: АКТИВНО"
	aim_assist_btn.pressed.connect(func():
		_v11_toggle_ads()
		if is_instance_valid(action_feed_lbl):
			action_feed_lbl.text = "ADS: %s" % ("ON" if _v11_ads_active else "OFF")
	)
	p.add_child(aim_assist_btn)

	var layout_btn := Button.new()
	layout_btn.position = Vector2(14, 98)
	layout_btn.size = Vector2(362, 38)
	layout_btn.text = "РАСКЛАДКА КНОПОК HUD"
	layout_btn.pressed.connect(func():
		_v29_hud_layout_idx = (_v29_hud_layout_idx + 1) % 3
		if is_instance_valid(_v11_ads_btn):
			_v11_ads_btn.position = Vector2(-176.0 - float(_v29_hud_layout_idx) * 16.0, -186.0)
	)
	p.add_child(layout_btn)

	var close_b := Button.new()
	close_b.position = Vector2(14, 220)
	close_b.size = Vector2(362, 36)
	close_b.text = "ЗАКРЫТЬ"
	close_b.pressed.connect(func():
		if is_instance_valid(_reef_options_panel):
			_reef_options_panel.visible = false
	)
	p.add_child(close_b)

func _hide_and_clear_lobby_hero() -> void:
	if is_instance_valid(cutscene_hero):
		cutscene_hero.visible = false
		cutscene_hero.queue_free()
		cutscene_hero = null
	_reef_hero_detail_node = null

func _open_reef_server_select_panel() -> void:
	if is_instance_valid(_reef_shop_panel):
		_reef_shop_panel.visible = false
	if is_instance_valid(_reef_options_panel):
		_reef_options_panel.visible = false
	if is_instance_valid(_reef_inventory_panel):
		_reef_inventory_panel.visible = false
	if is_instance_valid(_v11_settings_panel):
		_v11_settings_panel.visible = false
	if is_instance_valid(_reef_server_select_panel):
		_reef_server_select_panel.queue_free()
		_reef_server_select_panel = null

	var parent_ui: Node = menu_layer if (in_cutscene_menu and is_instance_valid(menu_layer)) else (hud_layer if is_instance_valid(hud_layer) else self)

	# Тёмная виньетка-подложка в стиле Rust
	var backdrop := ColorRect.new()
	backdrop.name = "ReefServerBackdrop"
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.03, 0.04, 0.06, 0.62)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.z_index = 101
	parent_ui.add_child(backdrop)

	var p := Panel.new()
	p.name = "ReefServerSelectPanel"
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.position = Vector2(-430, -235)
	p.size = Vector2(860, 470)
	p.z_index = 102
	p.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.08, 0.10, 0.98), Color(0.88, 0.34, 0.12, 0.95), 4))
	parent_ui.add_child(p)
	_reef_server_select_panel = p

	backdrop.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if is_instance_valid(backdrop):
				backdrop.queue_free()
			if is_instance_valid(_reef_server_select_panel):
				_reef_server_select_panel.queue_free()
				_reef_server_select_panel = null
	)

	# Верхняя плашка Rust-браузера
	var top_bar := Panel.new()
	top_bar.position = Vector2(0, 0)
	top_bar.size = Vector2(860, 54)
	top_bar.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.12, 0.15, 0.99), Color(0.26, 0.28, 0.33, 0.7), 0))
	p.add_child(top_bar)

	var accent_strip := ColorRect.new()
	accent_strip.position = Vector2(0, 0)
	accent_strip.size = Vector2(6, 54)
	accent_strip.color = Color(0.92, 0.36, 0.12, 1.0)
	top_bar.add_child(accent_strip)

	var hdr := Label.new()
	hdr.text = "SERVER BROWSER  //  DEAD REEF"
	hdr.position = Vector2(18, 9)
	hdr.add_theme_font_size_override("font_size", 16)
	hdr.add_theme_color_override("font_color", Color(0.98, 0.94, 0.88))
	top_bar.add_child(hdr)

	var sub := Label.new()
	sub.text = "Официальные и модифицированные острова • 60 FPS Ready"
	sub.position = Vector2(18, 30)
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", Color(0.72, 0.76, 0.82))
	top_bar.add_child(sub)

	# Вкладки фильтров слева сверху
	var tabs := [
		{ "id": "ALL", "label": "ВСЕ" },
		{ "id": "OFFICIAL", "label": "ОФИЦИАЛ" },
		{ "id": "MODDED", "label": "МОДЫ" },
		{ "id": "FAV", "label": "ИЗБРАННОЕ" }
	]
	for ti in range(tabs.size()):
		var td: Dictionary = tabs[ti]
		var tid := str(td.get("id", "ALL"))
		var tbtn := Button.new()
		tbtn.position = Vector2(360 + ti * 96, 12)
		tbtn.size = Vector2(90, 30)
		tbtn.text = str(td.get("label", tid))
		tbtn.add_theme_font_size_override("font_size", 10)
		var active_tab := (_reef_srv_filter_mode == tid)
		tbtn.add_theme_stylebox_override("normal", _make_rust_box(
			Color(0.88, 0.34, 0.12, 0.98) if active_tab else Color(0.16, 0.18, 0.22, 0.95),
			Color(1.0, 0.74, 0.36, 0.95) if active_tab else Color(0.32, 0.35, 0.40, 0.75), 3
		))
		tbtn.pressed.connect(func():
			_reef_srv_filter_mode = tid
			if is_instance_valid(backdrop):
				backdrop.queue_free()
			_open_reef_server_select_panel()
		)
		top_bar.add_child(tbtn)

	var close_x := Button.new()
	close_x.position = Vector2(812, 12)
	close_x.size = Vector2(34, 30)
	close_x.text = "✕"
	close_x.add_theme_stylebox_override("normal", _make_rust_box(Color(0.22, 0.10, 0.10, 0.95), Color(0.85, 0.30, 0.25, 0.85), 3))
	close_x.pressed.connect(func():
		if is_instance_valid(backdrop):
			backdrop.queue_free()
		if is_instance_valid(_reef_server_select_panel):
			_reef_server_select_panel.queue_free()
			_reef_server_select_panel = null
	)
	top_bar.add_child(close_x)

	# Поиск по названию
	var search_edit := LineEdit.new()
	search_edit.position = Vector2(16, 66)
	search_edit.size = Vector2(420, 32)
	search_edit.placeholder_text = "Поиск сервера (Vanilla, X2, Hardcore, Solo)..."
	search_edit.text = _reef_srv_search_text
	search_edit.add_theme_font_size_override("font_size", 11)
	p.add_child(search_edit)

	var refresh_btn := Button.new()
	refresh_btn.position = Vector2(446, 66)
	refresh_btn.size = Vector2(118, 32)
	refresh_btn.text = "ОБНОВИТЬ"
	refresh_btn.add_theme_font_size_override("font_size", 10)
	refresh_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.16, 0.19, 0.24, 0.96), Color(0.48, 0.54, 0.62, 0.8), 3))
	p.add_child(refresh_btn)

	# Заголовки колонок списка
	var col_hdr := Panel.new()
	col_hdr.position = Vector2(16, 106)
	col_hdr.size = Vector2(548, 26)
	col_hdr.add_theme_stylebox_override("panel", _make_rust_box(Color(0.12, 0.14, 0.18, 0.95), Color(0.24, 0.26, 0.30, 0.6), 2))
	p.add_child(col_hdr)

	var c1 := Label.new(); c1.text = "СЕРВЕР"; c1.position = Vector2(12, 5); c1.add_theme_font_size_override("font_size", 10); c1.add_theme_color_override("font_color", Color(0.75, 0.78, 0.84)); col_hdr.add_child(c1)
	var c2 := Label.new(); c2.text = "ОНЛАЙН"; c2.position = Vector2(335, 5); c2.add_theme_font_size_override("font_size", 10); c2.add_theme_color_override("font_color", Color(0.75, 0.78, 0.84)); col_hdr.add_child(c2)
	var c3 := Label.new(); c3.text = "ПИНГ"; c3.position = Vector2(465, 5); c3.add_theme_font_size_override("font_size", 10); c3.add_theme_color_override("font_color", Color(0.75, 0.78, 0.84)); col_hdr.add_child(c3)

	# Правая карточка-инспектор выбранного сервера (как в Rust)
	var insp := Panel.new()
	insp.position = Vector2(576, 66)
	insp.size = Vector2(268, 388)
	insp.add_theme_stylebox_override("panel", _make_rust_box(Color(0.10, 0.11, 0.14, 0.97), Color(0.36, 0.39, 0.46, 0.85), 4))
	p.add_child(insp)

	var insp_banner := ColorRect.new()
	insp_banner.position = Vector2(0, 0)
	insp_banner.size = Vector2(268, 96)
	insp_banner.color = Color(0.16, 0.12, 0.11, 1.0)
	insp.add_child(insp_banner)

	var insp_badge := Label.new()
	insp_badge.text = "OFFICIAL • EU"
	insp_badge.position = Vector2(14, 12)
	insp_badge.add_theme_font_size_override("font_size", 10)
	insp_badge.add_theme_color_override("font_color", Color(1.0, 0.62, 0.25))
	insp.add_child(insp_badge)

	var insp_title := Label.new()
	insp_title.text = "DEAD REEF VANILLA #1"
	insp_title.position = Vector2(14, 32)
	insp_title.size = Vector2(240, 52)
	insp_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	insp_title.add_theme_font_size_override("font_size", 15)
	insp_title.add_theme_color_override("font_color", Color(1.0, 0.97, 0.92))
	insp.add_child(insp_title)

	var insp_stats := Label.new()
	insp_stats.position = Vector2(14, 112)
	insp_stats.size = Vector2(240, 150)
	insp_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	insp_stats.add_theme_font_size_override("font_size", 11)
	insp_stats.add_theme_color_override("font_color", Color(0.80, 0.84, 0.89))
	insp.add_child(insp_stats)

	var fav_btn := Button.new()
	fav_btn.position = Vector2(14, 286)
	fav_btn.size = Vector2(240, 34)
	fav_btn.text = "★ В ИЗБРАННОЕ"
	fav_btn.add_theme_font_size_override("font_size", 11)
	fav_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.18, 0.20, 0.25, 0.96), Color(0.85, 0.68, 0.25, 0.85), 3))
	insp.add_child(fav_btn)

	var join_main := Button.new()
	join_main.position = Vector2(14, 330)
	join_main.size = Vector2(240, 44)
	join_main.text = "ПОДКЛЮЧИТЬСЯ"
	join_main.add_theme_font_size_override("font_size", 13)
	join_main.add_theme_stylebox_override("normal", _make_rust_box(Color(0.42, 0.66, 0.16, 0.98), Color(0.76, 0.95, 0.42, 0.95), 4))
	insp.add_child(join_main)

	# Контейнер строк серверов
	var list_box := VBoxContainer.new()
	list_box.position = Vector2(16, 138)
	list_box.size = Vector2(548, 316)
	list_box.add_theme_constant_override("separation", 6)
	p.add_child(list_box)

	var selected_srv_ref := [SERVERS[clampi(_reef_srv_selected_idx, 0, SERVERS.size() - 1)]]

	var rebuild_list: Callable = Callable()
	rebuild_list = func():
		for ch in list_box.get_children():
			ch.queue_free()
		var q := _reef_srv_search_text.strip_edges().to_lower()
		var filtered: Array = []
		for i in range(SERVERS.size()):
			var srv: Dictionary = SERVERS[i]
			var sname := str(srv.get("name", "SERVER"))
			var smode := str(srv.get("mode", "VANILLA"))
			var stag := str(srv.get("tag", "OFFICIAL"))
			if _reef_srv_filter_mode == "OFFICIAL" and stag != "OFFICIAL":
				continue
			if _reef_srv_filter_mode == "MODDED" and not smode.begins_with("MODDED"):
				continue
			if _reef_srv_filter_mode == "FAV" and sname != _reef_srv_fav_name:
				continue
			if q != "" and sname.to_lower().find(q) == -1 and smode.to_lower().find(q) == -1:
				continue
			filtered.append({ "idx": i, "srv": srv })

		if filtered.is_empty():
			var empty_lbl := Label.new()
			empty_lbl.text = "Серверы по фильтру не найдены"
			empty_lbl.add_theme_font_size_override("font_size", 12)
			empty_lbl.add_theme_color_override("font_color", Color(0.75, 0.78, 0.84))
			list_box.add_child(empty_lbl)
			return

		for k in range(filtered.size()):
			var entry: Dictionary = filtered[k]
			var orig_idx: int = int(entry.get("idx", 0))
			var srv: Dictionary = entry.get("srv", {})
			var sname := str(srv.get("name", "SERVER"))
			var sonline := str(srv.get("online", "0/100"))
			var sping := str(srv.get("ping", "20ms"))
			var smode := str(srv.get("mode", "VANILLA"))
			var sregion := str(srv.get("region", "EU"))
			var swipe := str(srv.get("wipe", "14.12"))
			var is_sel := (orig_idx == _reef_srv_selected_idx)
			var is_fav := (sname == _reef_srv_fav_name)

			var row := Panel.new()
			row.custom_minimum_size = Vector2(548, 66)
			row.add_theme_stylebox_override("panel", _make_rust_box(
				Color(0.18, 0.14, 0.12, 0.98) if is_sel else Color(0.11, 0.13, 0.16, 0.94),
				Color(0.95, 0.44, 0.16, 0.98) if is_sel else Color(0.28, 0.31, 0.36, 0.70), 3
			))
			list_box.add_child(row)

			var star_lbl := Label.new()
			star_lbl.text = "★" if is_fav else "☆"
			star_lbl.position = Vector2(10, 18)
			star_lbl.add_theme_font_size_override("font_size", 15)
			star_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.25) if is_fav else Color(0.50, 0.54, 0.60))
			row.add_child(star_lbl)

			var n_lbl := Label.new()
			n_lbl.text = sname
			n_lbl.position = Vector2(32, 10)
			n_lbl.add_theme_font_size_override("font_size", 13)
			n_lbl.add_theme_color_override("font_color", Color(1.0, 0.97, 0.92))
			row.add_child(n_lbl)

			var m_lbl := Label.new()
			m_lbl.text = "%s  •  %s  •  Вайп: %s" % [smode, sregion, swipe]
			m_lbl.position = Vector2(32, 31)
			m_lbl.add_theme_font_size_override("font_size", 10)
			m_lbl.add_theme_color_override("font_color", Color(0.74, 0.78, 0.84))
			row.add_child(m_lbl)

			# Мини-полоса заполненности онлайна
			var parts := sonline.split("/")
			var cur_p := float(parts[0].to_int()) if parts.size() >= 1 else 50.0
			var max_p := maxf(1.0, float(parts[1].to_int()) if parts.size() >= 2 else 100.0)
			var ratio := clampf(cur_p / max_p, 0.0, 1.0)

			var bar_bg := ColorRect.new()
			bar_bg.position = Vector2(328, 36)
			bar_bg.size = Vector2(114, 6)
			bar_bg.color = Color(0.22, 0.25, 0.30, 1.0)
			row.add_child(bar_bg)

			var bar_fg := ColorRect.new()
			bar_fg.position = Vector2(328, 36)
			bar_fg.size = Vector2(114.0 * ratio, 6)
			bar_fg.color = Color(0.95, 0.44, 0.16, 1.0) if ratio > 0.85 else Color(0.55, 0.82, 0.28, 1.0)
			row.add_child(bar_fg)

			var p_lbl := Label.new()
			p_lbl.text = sonline
			p_lbl.position = Vector2(328, 14)
			p_lbl.add_theme_font_size_override("font_size", 11)
			p_lbl.add_theme_color_override("font_color", Color(0.92, 0.95, 0.98))
			row.add_child(p_lbl)

			var ping_lbl := Label.new()
			ping_lbl.text = sping
			ping_lbl.position = Vector2(456, 22)
			ping_lbl.add_theme_font_size_override("font_size", 11)
			var p_val := sping.to_int()
			ping_lbl.add_theme_color_override("font_color", Color(0.55, 0.92, 0.42) if p_val <= 25 else (Color(1.0, 0.78, 0.30) if p_val <= 45 else Color(0.95, 0.38, 0.32)))
			row.add_child(ping_lbl)

			var pick_btn := Button.new()
			pick_btn.position = Vector2(0, 0)
			pick_btn.size = Vector2(548, 66)
			pick_btn.flat = true
			pick_btn.pressed.connect(func():
				_reef_srv_selected_idx = orig_idx
				selected_srv_ref[0] = srv
				insp_badge.text = "%s • %s" % [str(srv.get("tag", "OFFICIAL")), sregion]
				insp_title.text = sname
				insp_stats.text = "Режим: %s\nОнлайн: %s\nПинг: %s\nПоследний вайп: %s\nКарта: Dead Reef Archipelago (3.5 km)" % [smode, sonline, sping, swipe]
				fav_btn.text = "★ В ИЗБРАННОМ" if (sname == _reef_srv_fav_name) else "☆ В ИЗБРАННОЕ"
				rebuild_list.call()
			)
			row.add_child(pick_btn)

	var cur_srv: Dictionary = selected_srv_ref[0]
	insp_badge.text = "%s • %s" % [str(cur_srv.get("tag", "OFFICIAL")), str(cur_srv.get("region", "EU"))]
	insp_title.text = str(cur_srv.get("name", "SERVER"))
	insp_stats.text = "Режим: %s\nОнлайн: %s\nПинг: %s\nПоследний вайп: %s\nКарта: Dead Reef Archipelago (3.5 km)" % [
		str(cur_srv.get("mode", "VANILLA")),
		str(cur_srv.get("online", "0/100")),
		str(cur_srv.get("ping", "20ms")),
		str(cur_srv.get("wipe", "14.12"))
	]
	fav_btn.text = "★ В ИЗБРАННОМ" if (str(cur_srv.get("name", "")) == _reef_srv_fav_name) else "☆ В ИЗБРАННОЕ"

	search_edit.text_changed.connect(func(txt: String):
		_reef_srv_search_text = txt
		rebuild_list.call()
	)
	refresh_btn.pressed.connect(func():
		_push_action_feed("Список серверов обновлён")
		rebuild_list.call()
	)
	fav_btn.pressed.connect(func():
		var sn := str(selected_srv_ref[0].get("name", ""))
		if sn != "":
			_reef_srv_fav_name = sn
			fav_btn.text = "★ В ИЗБРАННОМ"
			_push_action_feed("Избранный сервер: %s" % sn)
			rebuild_list.call()
	)
	join_main.pressed.connect(func():
		var sn := str(selected_srv_ref[0].get("name", "DEAD REEF VANILLA #1"))
		if is_instance_valid(backdrop):
			backdrop.queue_free()
		if is_instance_valid(_reef_server_select_panel):
			_reef_server_select_panel.visible = false
		_start_join_cutscene(sn)
	)

	rebuild_list.call()

func _build_reef_dynamic_scenes(anchor: Vector3) -> void:
	if is_instance_valid(_reef_backdrop_root):
		_reef_backdrop_root.queue_free()
		_reef_backdrop_root = null
	_reef_scene_rappel_bots.clear()

	var bg_root := Node3D.new()
	bg_root.name = "DeadReefOceanScenes"
	add_child(bg_root)
	_reef_backdrop_root = bg_root

	# Детализированная волновая поверхность океана с плавным качанием и мягким отражением заката (оптимизировано для мобильных GPU)
	var water_sh := Shader.new()
	water_sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

varying vec3 v_world_pos;
varying float v_wave_h;

float wave_height(vec2 p, float t) {
	float w1 = sin(p.x * 0.22 + p.y * 0.14 + t * 1.45) * 0.24;
	float w2 = sin(p.x * -0.15 + p.y * 0.28 + t * 1.15) * 0.16;
	float w3 = cos(p.x * 0.48 - p.y * 0.36 + t * 2.10) * 0.07;
	float w4 = sin((p.x + p.y) * 0.85 - t * 2.75) * 0.035;
	return w1 + w2 + w3 + w4;
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME;
	float h0 = wave_height(wp.xz, t);
	float eps = 0.35;
	float hx = wave_height(wp.xz + vec2(eps, 0.0), t);
	float hz = wave_height(wp.xz + vec2(0.0, eps), t);

	VERTEX.y += h0;
	v_wave_h = h0;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	NORMAL = normalize(vec3(h0 - hx, eps * 0.85, h0 - hz));
}

void fragment() {
	vec2 p = v_world_pos.xz;
	float t = TIME;

	// Мелкая волновая рябь для красивого рассеивания солнечного света по воде
	float r1 = sin(p.x * 2.8 + p.y * 2.1 + t * 2.5);
	float r2 = cos(p.x * -3.4 + p.y * 2.9 - t * 2.0);
	float r3 = sin(p.x * 6.2 - p.y * 5.1 + t * 3.4);
	vec3 ripple_n = normalize(vec3(
		(r1 * 0.48 + r3 * 0.28) * 0.16,
		1.0,
		(r2 * 0.48 - r3 * 0.28) * 0.16
	));
	vec3 N = normalize(mix(NORMAL, ripple_n, 0.62));
	vec3 V = normalize(CAMERA_POSITION_WORLD - v_world_pos);
	vec3 L = normalize(vec3(0.56, 0.20, -0.80));

	// Френель для мягкого отражения неба под скользящим углом
	float fresnel = pow(1.0 - max(dot(N, V), 0.0), 3.4);
	float refl_strength = clamp(0.16 + fresnel * 0.38, 0.12, 0.50);

	// Цвет воды: глубокий сине-бирюзовый без коричневых оттенков
	float crest_mask = smoothstep(0.06, 0.32, v_wave_h);
	vec3 deep_water = vec3(0.05, 0.22, 0.38);
	vec3 shallow_water = vec3(0.12, 0.50, 0.68);
	vec3 base_col = mix(deep_water, shallow_water, clamp(crest_mask * 0.72 + 0.28, 0.0, 1.0));

	// Отражение закатного неба и градиента
	vec3 R = reflect(-V, N);
	float ry = clamp(R.y, 0.0, 1.0);
	vec3 refl_zenith = vec3(0.16, 0.22, 0.46);
	vec3 refl_horizon = vec3(1.02, 0.58, 0.26);
	vec3 refl_col = mix(refl_horizon, refl_zenith, smoothstep(0.0, 0.45, ry));

	// Яркое свечение от солнца и солнечная дорожка по волнам
	vec3 H = normalize(L + V);
	float ndoth = max(dot(N, H), 0.0);
	float sun_glitter = pow(ndoth, 96.0) * 1.85 + pow(ndoth, 24.0) * 0.55 + pow(ndoth, 6.0) * 0.16;
	vec3 to_sun_xz = normalize(vec3(L.x, 0.0, L.z) + vec3(0.0001));
	vec3 view_dir_xz = normalize(vec3(V.x, 0.0, V.z) + vec3(0.0001));
	float path_align = pow(max(dot(-view_dir_xz, to_sun_xz), 0.0), 4.0);
	float shimmer_bands = smoothstep(0.15, 0.95, 0.5 + 0.5 * sin(p.x * 1.4 - p.y * 1.1 + t * 2.2)) * (0.5 + 0.5 * r3);
	float sun_path_glow = path_align * (0.22 + 0.55 * shimmer_bands + pow(ndoth, 18.0) * 0.85);

	float foam = smoothstep(0.24, 0.40, v_wave_h + r3 * 0.04) * 0.30;

	vec3 final_col = mix(base_col, refl_col, refl_strength);
	final_col = mix(final_col, vec3(0.90, 0.96, 1.0), foam);
	final_col += vec3(1.18, 0.82, 0.42) * (sun_glitter + sun_path_glow);

	ALBEDO = final_col;
	ROUGHNESS = 0.15;
	METALLIC = 0.14;
	ALPHA = 0.94;
}
"""
	var water_mat := ShaderMaterial.new()
	water_mat.shader = water_sh

	var wave_sheet := MeshInstance3D.new()
	var w_plane := PlaneMesh.new()
	w_plane.size = Vector2(260.0, 260.0)
	w_plane.subdivide_width = 56
	w_plane.subdivide_depth = 56
	wave_sheet.mesh = w_plane
	wave_sheet.position = anchor + Vector3(0.0, 0.02, -8.0)
	wave_sheet.material_override = water_mat
	wave_sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bg_root.add_child(wave_sheet)

	var m_crest := StandardMaterial3D.new()
	m_crest.albedo_color = Color(0.84, 0.95, 1.0, 0.42)
	m_crest.roughness = 0.25
	m_crest.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var crest_m := BoxMesh.new()
	crest_m.size = Vector3(3.8, 0.035, 0.16)
	for wi in range(10):
		var cr := MeshInstance3D.new()
		cr.mesh = crest_m
		cr.position = anchor + Vector3(-16.0 + float(wi % 5) * 8.5, 0.08, 6.0 - float(wi / 5) * 14.0)
		cr.material_override = m_crest
		cr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bg_root.add_child(cr)

	var m_hull := StandardMaterial3D.new()
	m_hull.albedo_color = Color(0.24, 0.15, 0.09)
	m_hull.roughness = 0.65
	m_hull.metallic = 0.22

	var m_ship_hull := StandardMaterial3D.new()
	m_ship_hull.albedo_color = Color(0.16, 0.22, 0.30)
	m_ship_hull.roughness = 0.52
	m_ship_hull.metallic = 0.35

	var m_deck_line := StandardMaterial3D.new()
	m_deck_line.albedo_color = Color(0.86, 0.26, 0.16)
	m_deck_line.roughness = 0.50

	var m_cabin := StandardMaterial3D.new()
	m_cabin.albedo_color = Color(0.90, 0.92, 0.94)
	m_cabin.roughness = 0.42

	var m_steel: StandardMaterial3D = _shared_mats.get("steel", StandardMaterial3D.new())
	var m_wood: StandardMaterial3D = _shared_mats.get("wood", StandardMaterial3D.new())
	var m_rope := StandardMaterial3D.new()
	m_rope.albedo_color = Color(0.16, 0.16, 0.18)
	m_rope.roughness = 0.80

	var m_cont_red := StandardMaterial3D.new()
	m_cont_red.albedo_color = Color(0.74, 0.18, 0.14)
	m_cont_red.roughness = 0.55

	var m_cont_blue := StandardMaterial3D.new()
	m_cont_blue.albedo_color = Color(0.16, 0.42, 0.68)
	m_cont_blue.roughness = 0.55

	var m_glow := StandardMaterial3D.new()
	m_glow.albedo_color = Color(1.0, 0.56, 0.18)
	m_glow.emission_enabled = true
	m_glow.emission = Color(1.0, 0.56, 0.18)
	m_glow.emission_energy_multiplier = 2.8

	# --- СЦЕНА 0: Детализированная морская лодка с бойцами плывёт к нефтевышке ---
	var boat_grp := Node3D.new()
	boat_grp.name = "SceneOceanBoatCrew"
	boat_grp.position = anchor + Vector3(-5.5, 0.0, 8.0)
	boat_grp.rotation.y = -0.58
	bg_root.add_child(boat_grp)
	_reef_scene_boat_group = boat_grp

	var boat_accent_mat := StandardMaterial3D.new()
	boat_accent_mat.albedo_color = Color(0.86, 0.54, 0.16)
	boat_accent_mat.roughness = 0.45

	var boat_dark_mat := StandardMaterial3D.new()
	boat_dark_mat.albedo_color = Color(0.14, 0.16, 0.20)
	boat_dark_mat.metallic = 0.55
	boat_dark_mat.roughness = 0.42

	var nav_red_mat := StandardMaterial3D.new()
	nav_red_mat.albedo_color = Color(0.95, 0.18, 0.14)
	nav_red_mat.emission_enabled = true
	nav_red_mat.emission = Color(0.95, 0.18, 0.14)
	nav_red_mat.emission_energy_multiplier = 2.2

	var nav_green_mat := StandardMaterial3D.new()
	nav_green_mat.albedo_color = Color(0.16, 0.92, 0.42)
	nav_green_mat.emission_enabled = true
	nav_green_mat.emission = Color(0.16, 0.92, 0.42)
	nav_green_mat.emission_energy_multiplier = 2.2

	# Основной корпус и приподнятый носовой форштевень
	var hull_m := BoxMesh.new()
	hull_m.size = Vector3(1.82, 0.58, 4.95)
	var hull_mi := MeshInstance3D.new()
	hull_mi.mesh = hull_m
	hull_mi.position = Vector3(0.0, 0.24, 0.0)
	hull_mi.material_override = m_hull
	hull_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boat_grp.add_child(hull_mi)

	var bow_m := BoxMesh.new()
	bow_m.size = Vector3(1.26, 0.56, 1.55)
	var bow_mi := MeshInstance3D.new()
	bow_mi.mesh = bow_m
	bow_mi.position = Vector3(0.0, 0.30, -2.92)
	bow_mi.rotation.x = 0.24
	bow_mi.material_override = m_hull
	bow_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boat_grp.add_child(bow_mi)

	var bow_cap_m := BoxMesh.new()
	bow_cap_m.size = Vector3(0.54, 0.38, 0.72)
	var bow_cap := MeshInstance3D.new()
	bow_cap.mesh = bow_cap_m
	bow_cap.position = Vector3(0.0, 0.52, -3.52)
	bow_cap.rotation.x = 0.36
	bow_cap.material_override = boat_dark_mat
	bow_cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boat_grp.add_child(bow_cap)

	# Привальные бортовые полосы и леерные стойки
	var rub_rail_m := BoxMesh.new()
	rub_rail_m.size = Vector3(0.10, 0.11, 5.10)
	var rail_post_m := CylinderMesh.new()
	rail_post_m.top_radius = 0.022
	rail_post_m.bottom_radius = 0.025
	rail_post_m.height = 0.42
	rail_post_m.radial_segments = 6
	var rail_top_m := BoxMesh.new()
	rail_top_m.size = Vector3(0.04, 0.035, 3.8)
	for b_side in [-0.94, 0.94]:
		var rr := MeshInstance3D.new()
		rr.mesh = rub_rail_m
		rr.position = Vector3(b_side, 0.46, -0.05)
		rr.material_override = boat_accent_mat
		rr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boat_grp.add_child(rr)

		var r_top := MeshInstance3D.new()
		r_top.mesh = rail_top_m
		r_top.position = Vector3(b_side * 0.96, 0.74, -0.35)
		r_top.material_override = m_steel
		r_top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boat_grp.add_child(r_top)

		for rp_z in [-1.85, -0.65, 0.55, 1.35]:
			var rp := MeshInstance3D.new()
			rp.mesh = rail_post_m
			rp.position = Vector3(b_side * 0.96, 0.54, rp_z)
			rp.material_override = m_steel
			rp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			boat_grp.add_child(rp)

	# Палубные сиденья (банки), рулевая консоль со штурвалом и ходовые огни
	var bench_m := BoxMesh.new()
	bench_m.size = Vector3(1.52, 0.14, 0.44)
	for bz in [-1.45, 0.25, 1.65]:
		var bnc := MeshInstance3D.new()
		bnc.mesh = bench_m
		bnc.position = Vector3(0.0, 0.52, bz)
		bnc.material_override = m_rope
		bnc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boat_grp.add_child(bnc)

	var helm_m := BoxMesh.new()
	helm_m.size = Vector3(0.56, 0.72, 0.44)
	var helm_mi := MeshInstance3D.new()
	helm_mi.mesh = helm_m
	helm_mi.position = Vector3(0.42, 0.88, 0.45)
	helm_mi.material_override = boat_dark_mat
	helm_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boat_grp.add_child(helm_mi)

	var wheel_ring_m := CylinderMesh.new()
	wheel_ring_m.top_radius = 0.20
	wheel_ring_m.bottom_radius = 0.20
	wheel_ring_m.height = 0.04
	wheel_ring_m.radial_segments = 10
	var helm_wheel := MeshInstance3D.new()
	helm_wheel.mesh = wheel_ring_m
	helm_wheel.position = Vector3(0.42, 1.24, 0.22)
	helm_wheel.rotation.x = PI * 0.35
	helm_wheel.material_override = m_steel
	helm_wheel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boat_grp.add_child(helm_wheel)

	var nav_m := SphereMesh.new()
	nav_m.radius = 0.075
	nav_m.height = 0.14
	var nav_l := MeshInstance3D.new()
	nav_l.mesh = nav_m
	nav_l.position = Vector3(-0.62, 0.62, -3.25)
	nav_l.material_override = nav_red_mat
	boat_grp.add_child(nav_l)

	var nav_r := MeshInstance3D.new()
	nav_r.mesh = nav_m
	nav_r.position = Vector3(0.62, 0.62, -3.25)
	nav_r.material_override = nav_green_mat
	boat_grp.add_child(nav_r)

	# Мелкий груз на палубе: топливная канистра и ящик с лутом
	var jerry_m := BoxMesh.new()
	jerry_m.size = Vector3(0.32, 0.44, 0.20)
	var jerry := MeshInstance3D.new()
	jerry.mesh = jerry_m
	jerry.position = Vector3(-0.48, 0.74, 1.48)
	jerry.rotation.y = 0.28
	jerry.material_override = m_cont_red
	jerry.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boat_grp.add_child(jerry)

	var cargo_box_m := BoxMesh.new()
	cargo_box_m.size = Vector3(0.58, 0.38, 0.44)
	var cargo_box := MeshInstance3D.new()
	cargo_box.mesh = cargo_box_m
	cargo_box.position = Vector3(0.0, 0.72, -1.95)
	cargo_box.material_override = m_cont_blue
	cargo_box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boat_grp.add_child(cargo_box)

	# Подвесной лодочный мотор с колпаком, дейдвудом, плитой и вращающимся винтом
	var ob_grp := Node3D.new()
	ob_grp.position = Vector3(0.0, 0.56, 2.62)
	boat_grp.add_child(ob_grp)

	var ob_m := BoxMesh.new()
	ob_m.size = Vector3(0.54, 0.52, 0.68)
	var ob_mi := MeshInstance3D.new()
	ob_mi.mesh = ob_m
	ob_mi.position = Vector3(0.0, 0.34, 0.05)
	ob_mi.material_override = boat_dark_mat
	ob_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ob_grp.add_child(ob_mi)

	var ob_stripe_m := BoxMesh.new()
	ob_stripe_m.size = Vector3(0.56, 0.10, 0.70)
	var ob_stripe := MeshInstance3D.new()
	ob_stripe.mesh = ob_stripe_m
	ob_stripe.position = Vector3(0.0, 0.38, 0.05)
	ob_stripe.material_override = boat_accent_mat
	ob_stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ob_grp.add_child(ob_stripe)

	var leg_m: Mesh = BoxMesh.new()
	leg_m.size = Vector3(0.18, 0.74, 0.24)
	var leg_mi := MeshInstance3D.new()
	leg_mi.mesh = leg_m
	leg_mi.position = Vector3(0.0, -0.24, 0.14)
	leg_mi.material_override = boat_dark_mat
	leg_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ob_grp.add_child(leg_mi)

	var prop_pivot := Node3D.new()
	prop_pivot.position = Vector3(0.0, -0.56, 0.30)
	ob_grp.add_child(prop_pivot)
	_reef_scene_boat_prop = prop_pivot

	var blade_m := BoxMesh.new()
	blade_m.size = Vector3(0.06, 0.30, 0.03)
	for bl_i in range(3):
		var bld := MeshInstance3D.new()
		bld.mesh = blade_m
		bld.position = Vector3(0.0, 0.10, 0.0)
		bld.rotation.z = float(bl_i) * (TAU / 3.0)
		bld.material_override = boat_accent_mat
		bld.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var bld_holder := Node3D.new()
		bld_holder.rotation.z = float(bl_i) * (TAU / 3.0)
		bld.position = Vector3(0.0, 0.11, 0.0)
		bld.rotation.z = 0.0
		bld_holder.add_child(bld)
		prop_pivot.add_child(bld_holder)

	var man1 := _build_detailed_reef_skin_rig(_get_active_menu_skin())["root"] as Node3D
	man1.position = Vector3(0.0, 0.56, 1.15)
	man1.scale = Vector3.ONE * 0.90
	boat_grp.add_child(man1)

	var man2 := _build_detailed_reef_skin_rig(MENU_SKINS[1 if MENU_SKINS.size() > 1 else 0])["root"] as Node3D
	man2.position = Vector3(0.0, 0.56, -0.85)
	man2.scale = Vector3.ONE * 0.90
	var rifle2 := _build_detailed_weapon("ak47")
	rifle2.scale = Vector3.ONE * 1.15
	rifle2.position = Vector3(0.28, 1.15, -0.38)
	man2.add_child(rifle2)
	boat_grp.add_child(man2)

	var rig_grp := Node3D.new()
	rig_grp.name = "SceneOilRigRappel"
	rig_grp.position = anchor + Vector3(7.5, 0.0, -16.5)
	rig_grp.scale = Vector3.ONE * 1.45
	bg_root.add_child(rig_grp)
	_reef_scene_rig_group = rig_grp

	var rig_yellow_mat := StandardMaterial3D.new()
	rig_yellow_mat.albedo_color = Color(0.92, 0.66, 0.12)
	rig_yellow_mat.roughness = 0.42
	rig_yellow_mat.metallic = 0.55

	var rig_blue_mat := StandardMaterial3D.new()
	rig_blue_mat.albedo_color = Color(0.18, 0.36, 0.56)
	rig_blue_mat.roughness = 0.52
	rig_blue_mat.metallic = 0.35

	var rig_win_mat := StandardMaterial3D.new()
	rig_win_mat.albedo_color = Color(1.0, 0.80, 0.42)
	rig_win_mat.emission_enabled = true
	rig_win_mat.emission = Color(1.0, 0.72, 0.32)
	rig_win_mat.emission_energy_multiplier = 2.1

	var hdr_flare_mat := StandardMaterial3D.new()
	hdr_flare_mat.albedo_color = Color(1.0, 0.54, 0.14)
	hdr_flare_mat.emission_enabled = true
	hdr_flare_mat.emission = Color(1.25, 0.56, 0.12)
	hdr_flare_mat.emission_energy_multiplier = 3.5

	var hdr_warn_mat := StandardMaterial3D.new()
	hdr_warn_mat.albedo_color = Color(1.0, 0.28, 0.12)
	hdr_warn_mat.emission_enabled = true
	hdr_warn_mat.emission = Color(1.20, 0.28, 0.10)
	hdr_warn_mat.emission_energy_multiplier = 2.8

	# Массивные опорные ноги, нижний пояс и распорки платформы
	leg_m = CylinderMesh.new()
	leg_m.top_radius = 0.62
	leg_m.bottom_radius = 0.92
	leg_m.height = 10.6
	leg_m.radial_segments = 6
	var brace_h_m := BoxMesh.new()
	brace_h_m.size = Vector3(9.4, 0.32, 0.32)
	var brace_d_m := BoxMesh.new()
	brace_d_m.size = Vector3(0.28, 5.8, 0.28)
	for lx in [-4.6, 0.0, 4.6]:
		for lz in [-4.6, 4.6]:
			var leg := MeshInstance3D.new()
			leg.mesh = leg_m
			leg.position = Vector3(lx, 4.8, lz)
			leg.material_override = rig_yellow_mat
			leg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rig_grp.add_child(leg)

	for bz in [-4.6, 0.0, 4.6]:
		var brace := MeshInstance3D.new()
		brace.mesh = brace_h_m
		brace.position = Vector3(0.0, 3.6, bz)
		brace.material_override = rig_yellow_mat
		brace.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_grp.add_child(brace)

		var d_brace := MeshInstance3D.new()
		d_brace.mesh = brace_d_m
		d_brace.position = Vector3(0.0, 6.6, bz)
		d_brace.rotation.z = 0.68
		d_brace.material_override = rig_yellow_mat
		d_brace.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_grp.add_child(d_brace)

	# Многоярусные палубы нефтевышки и переходные лестницы с перилами
	var deck1_m := BoxMesh.new()
	deck1_m.size = Vector3(14.2, 0.85, 14.2)
	var deck1 := MeshInstance3D.new()
	deck1.mesh = deck1_m
	deck1.position = Vector3(0.0, 9.5, 0.0)
	deck1.material_override = m_steel
	deck1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(deck1)

	var deck1_trim_m := BoxMesh.new()
	deck1_trim_m.size = Vector3(14.4, 0.34, 14.4)
	var deck1_trim := MeshInstance3D.new()
	deck1_trim.mesh = deck1_trim_m
	deck1_trim.position = Vector3(0.0, 9.85, 0.0)
	deck1_trim.material_override = rig_yellow_mat
	deck1_trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(deck1_trim)

	var upper_deck_m := BoxMesh.new()
	upper_deck_m.size = Vector3(10.2, 0.56, 10.2)
	var upper_deck := MeshInstance3D.new()
	upper_deck.mesh = upper_deck_m
	upper_deck.position = Vector3(0.0, 12.8, 0.0)
	upper_deck.material_override = m_steel
	upper_deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(upper_deck)

	# Наклонные марши лестниц между ярусами палуб
	var stair_ramp_m := BoxMesh.new()
	stair_ramp_m.size = Vector3(1.15, 0.22, 4.4)
	for st_x in [-2.8, 2.8]:
		var ramp := MeshInstance3D.new()
		ramp.mesh = stair_ramp_m
		ramp.position = Vector3(st_x, 11.2, 4.9)
		ramp.rotation.x = 0.64
		ramp.material_override = rig_yellow_mat
		ramp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_grp.add_child(ramp)

	# Ограждения по краю палуб
	var r_side_m := BoxMesh.new()
	r_side_m.size = Vector3(14.0, 0.42, 0.14)
	for rz in [-6.95, 6.95]:
		var r_bar := MeshInstance3D.new()
		r_bar.mesh = r_side_m
		r_bar.position = Vector3(0.0, 10.25, rz)
		r_bar.material_override = rig_yellow_mat
		r_bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_grp.add_child(r_bar)

	# Выносная вертолётная площадка (helipad) с жёлтым кругом и разметкой H
	var heli_strut_m := BoxMesh.new()
	heli_strut_m.size = Vector3(5.6, 0.36, 0.42)
	for hz_s in [4.2, 7.6]:
		var h_strut := MeshInstance3D.new()
		h_strut.mesh = heli_strut_m
		h_strut.position = Vector3(8.6, 9.3, hz_s)
		h_strut.rotation.z = -0.14
		h_strut.material_override = rig_yellow_mat
		h_strut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_grp.add_child(h_strut)

	var heli_pad_m := CylinderMesh.new()
	heli_pad_m.top_radius = 3.45
	heli_pad_m.bottom_radius = 3.55
	heli_pad_m.height = 0.32
	heli_pad_m.radial_segments = 16
	var heli_pad := MeshInstance3D.new()
	heli_pad.mesh = heli_pad_m
	heli_pad.position = Vector3(9.8, 10.1, 5.8)
	heli_pad.material_override = rig_blue_mat
	heli_pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(heli_pad)

	var heli_ring_m := CylinderMesh.new()
	heli_ring_m.top_radius = 2.65
	heli_ring_m.bottom_radius = 2.65
	heli_ring_m.height = 0.06
	heli_ring_m.radial_segments = 16
	var heli_ring := MeshInstance3D.new()
	heli_ring.mesh = heli_ring_m
	heli_ring.position = Vector3(9.8, 10.28, 5.8)
	heli_ring.material_override = rig_yellow_mat
	heli_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(heli_ring)

	# Высокая решётчатая буровая вышка (дерик) + кронблок + маячок
	var derrick_m := CylinderMesh.new()
	derrick_m.top_radius = 0.58
	derrick_m.bottom_radius = 2.25
	derrick_m.height = 13.0
	derrick_m.radial_segments = 4
	var derrick := MeshInstance3D.new()
	derrick.mesh = derrick_m
	derrick.position = Vector3(0.0, 19.4, 0.0)
	derrick.rotation.y = PI * 0.25
	derrick.material_override = rig_yellow_mat
	derrick.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(derrick)

	var crown_m := BoxMesh.new()
	crown_m.size = Vector3(1.9, 0.72, 1.9)
	var crown := MeshInstance3D.new()
	crown.mesh = crown_m
	crown.position = Vector3(0.0, 26.1, 0.0)
	crown.material_override = m_cont_red
	crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(crown)

	var top_beacon_m := SphereMesh.new()
	top_beacon_m.radius = 0.36
	top_beacon_m.height = 0.62
	top_beacon_m.radial_segments = 8
	top_beacon_m.rings = 5
	var top_beacon := MeshInstance3D.new()
	top_beacon.mesh = top_beacon_m
	top_beacon.position = Vector3(0.0, 26.75, 0.0)
	top_beacon.material_override = hdr_warn_mat
	rig_grp.add_child(top_beacon)

	# Газовый факел с ярким HDR-свечением и отводная стрела
	var flare_arm_m := BoxMesh.new()
	flare_arm_m.size = Vector3(6.4, 0.42, 0.42)
	var flare_arm := MeshInstance3D.new()
	flare_arm.mesh = flare_arm_m
	flare_arm.position = Vector3(-5.4, 12.6, 1.8)
	flare_arm.rotation.z = -0.34
	flare_arm.material_override = rig_yellow_mat
	flare_arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(flare_arm)

	var flare_m := SphereMesh.new()
	flare_m.radius = 0.85
	flare_m.height = 1.45
	flare_m.radial_segments = 8
	flare_m.rings = 5
	var flare := MeshInstance3D.new()
	flare.mesh = flare_m
	flare.position = Vector3(-8.4, 13.8, 1.8)
	flare.material_override = hdr_flare_mat
	rig_grp.add_child(flare)

	# Кран-стрела, вертикальные резервуары, светящиеся окна модулей и спасательная шлюпка
	var boom_m := BoxMesh.new()
	boom_m.size = Vector3(0.66, 0.66, 9.8)
	var boom := MeshInstance3D.new()
	boom.mesh = boom_m
	boom.position = Vector3(0.0, 17.2, 3.8)
	boom.rotation.x = -0.44
	boom.material_override = rig_yellow_mat
	boom.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(boom)

	var tank_m := CylinderMesh.new()
	tank_m.top_radius = 1.38
	tank_m.bottom_radius = 1.38
	tank_m.height = 3.8
	tank_m.radial_segments = 10
	for tx in [-3.4, 3.4]:
		var tank := MeshInstance3D.new()
		tank.mesh = tank_m
		tank.position = Vector3(tx, 11.8, -2.8)
		tank.material_override = m_cabin
		tank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_grp.add_child(tank)

	var rig_pipe_m := CylinderMesh.new()
	rig_pipe_m.top_radius = 0.18
	rig_pipe_m.bottom_radius = 0.18
	rig_pipe_m.height = 9.4
	rig_pipe_m.radial_segments = 8
	for px_r in [-2.2, 2.2]:
		var r_pipe := MeshInstance3D.new()
		r_pipe.mesh = rig_pipe_m
		r_pipe.position = Vector3(px_r, 5.2, -2.6)
		r_pipe.material_override = m_cont_red
		r_pipe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_grp.add_child(r_pipe)

	var rig_cont_m := BoxMesh.new()
	rig_cont_m.size = Vector3(2.4, 1.75, 4.8)
	var rig_win_m := BoxMesh.new()
	rig_win_m.size = Vector3(2.46, 0.28, 3.8)
	for c_sx in [-3.8, 3.8]:
		var r_cont := MeshInstance3D.new()
		r_cont.mesh = rig_cont_m
		r_cont.position = Vector3(c_sx, 10.75, 2.2)
		r_cont.material_override = rig_blue_mat if c_sx < 0.0 else m_cont_red
		r_cont.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_grp.add_child(r_cont)

		var r_win := MeshInstance3D.new()
		r_win.mesh = rig_win_m
		r_win.position = Vector3(c_sx, 11.05, 2.2)
		r_win.material_override = rig_win_mat
		rig_grp.add_child(r_win)

	# Спасательная оранжевая шлюпка по правому борту платформы
	var boat_hull_m := BoxMesh.new()
	boat_hull_m.size = Vector3(1.35, 0.72, 3.2)
	var lifeboat := MeshInstance3D.new()
	lifeboat.mesh = boat_hull_m
	lifeboat.position = Vector3(7.35, 9.35, -1.8)
	lifeboat.material_override = m_cont_red
	lifeboat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_grp.add_child(lifeboat)

	var rope_m := CylinderMesh.new()
	rope_m.top_radius = 0.03
	rope_m.bottom_radius = 0.03
	rope_m.height = 9.5
	rope_m.radial_segments = 4
	for bi in range(2):
		var bx := -3.2 if bi == 0 else 3.2
		var bz := 5.8 if bi == 0 else 5.6
		var rope := MeshInstance3D.new()
		rope.mesh = rope_m
		rope.position = Vector3(bx, 7.6, bz)
		rope.material_override = m_rope
		rope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_grp.add_child(rope)

		var rbot := _build_detailed_reef_skin_rig(MENU_SKINS[2 if bi == 0 and MENU_SKINS.size() > 2 else 3])["root"] as Node3D
		rbot.position = Vector3(bx, 5.2, bz)
		rbot.scale = Vector3.ONE * 0.88
		var rw := _build_detailed_weapon("mp5")
		rw.scale = Vector3.ONE * 1.1
		rw.position = Vector3(0.24, 1.05, -0.35)
		rbot.add_child(rw)
		rig_grp.add_child(rbot)
		_reef_scene_rappel_bots.append({ "node": rbot, "base_y": 5.2, "phase": float(bi) * 2.1 })

	# --- СЦЕНА 1: Настоящий корабль КАРГО + портовый жёлтый кран и причал (по референсу) ---
	var port_grp := Node3D.new()
	port_grp.name = "ScenePortCargoHazmat"
	port_grp.position = anchor + Vector3(0.0, 0.0, -8.0)
	port_grp.visible = false
	bg_root.add_child(port_grp)
	_reef_scene_port_cargo_group = port_grp

	# Бетонный портовый причал у борта судна
	var pier_m := BoxMesh.new()
	pier_m.size = Vector3(24.0, 1.5, 4.6)
	var pier := MeshInstance3D.new()
	pier.mesh = pier_m
	pier.position = Vector3(1.5, 0.65, -14.8)
	pier.material_override = m_steel
	pier.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	port_grp.add_child(pier)

	# Высокий жёлтый портовый козловый/портальный кран на причале (как на референсе КАРГО)
	var gantry_leg_m := CylinderMesh.new()
	gantry_leg_m.top_radius = 0.28
	gantry_leg_m.bottom_radius = 0.34
	gantry_leg_m.height = 8.4
	gantry_leg_m.radial_segments = 6
	for glx in [-2.6, 2.6]:
		for glz in [-1.8, 1.8]:
			var g_leg := MeshInstance3D.new()
			g_leg.mesh = gantry_leg_m
			g_leg.position = Vector3(1.2 + glx, 4.8, -14.8 + glz)
			g_leg.material_override = rig_yellow_mat
			g_leg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			port_grp.add_child(g_leg)

	var gantry_top_m := BoxMesh.new()
	gantry_top_m.size = Vector3(6.2, 0.75, 4.4)
	var gantry_top := MeshInstance3D.new()
	gantry_top.mesh = gantry_top_m
	gantry_top.position = Vector3(1.2, 9.2, -14.8)
	gantry_top.material_override = rig_yellow_mat
	gantry_top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	port_grp.add_child(gantry_top)

	var gantry_arm_m := BoxMesh.new()
	gantry_arm_m.size = Vector3(12.5, 0.55, 0.85)
	var gantry_arm := MeshInstance3D.new()
	gantry_arm.mesh = gantry_arm_m
	gantry_arm.position = Vector3(-1.5, 10.2, -14.8)
	gantry_arm.material_override = rig_yellow_mat
	gantry_arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	port_grp.add_child(gantry_arm)

	var ship := Node3D.new()
	ship.name = "CargoShipVessel"
	ship.position = Vector3(2.5, 0.35, -9.5)
	ship.rotation.y = 1.42
	ship.scale = Vector3.ONE * 1.42
	port_grp.add_child(ship)

	# Основной корпус, киль и ватерлиния-полоса
	var s_hull_m := BoxMesh.new()
	s_hull_m.size = Vector3(6.0, 2.35, 21.0)
	var s_hull := MeshInstance3D.new()
	s_hull.mesh = s_hull_m
	s_hull.position = Vector3(0.0, 0.80, 0.0)
	s_hull.material_override = m_ship_hull
	s_hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(s_hull)

	var s_deck_m := BoxMesh.new()
	s_deck_m.size = Vector3(6.25, 0.26, 21.2)
	var s_deck := MeshInstance3D.new()
	s_deck.mesh = s_deck_m
	s_deck.position = Vector3(0.0, 2.02, 0.0)
	s_deck.material_override = m_steel
	s_deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(s_deck)

	var s_stripe_m := BoxMesh.new()
	s_stripe_m.size = Vector3(6.16, 0.36, 21.1)
	var s_stripe := MeshInstance3D.new()
	s_stripe.mesh = s_stripe_m
	s_stripe.position = Vector3(0.0, 1.60, 0.0)
	s_stripe.material_override = m_deck_line
	s_stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(s_stripe)

	# Заострённый нос корабля, носовой фальшборт и бульб
	var s_bow_m := CylinderMesh.new()
	s_bow_m.top_radius = 3.05
	s_bow_m.bottom_radius = 1.82
	s_bow_m.height = 6.5
	s_bow_m.radial_segments = 4
	var s_bow := MeshInstance3D.new()
	s_bow.mesh = s_bow_m
	s_bow.position = Vector3(0.0, 0.92, -12.6)
	s_bow.rotation.x = PI * 0.5
	s_bow.rotation.y = PI * 0.25
	s_bow.material_override = m_ship_hull
	s_bow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(s_bow)

	var bulb_m := SphereMesh.new()
	bulb_m.radius = 0.88
	bulb_m.height = 1.55
	bulb_m.radial_segments = 8
	bulb_m.rings = 5
	var bow_bulb := MeshInstance3D.new()
	bow_bulb.mesh = bulb_m
	bow_bulb.position = Vector3(0.0, 0.16, -14.8)
	bow_bulb.material_override = m_cont_red
	bow_bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(bow_bulb)

	# Бортовые фальшборты / леера вдоль палубы
	var rail_m := BoxMesh.new()
	rail_m.size = Vector3(0.14, 0.56, 20.6)
	for rx in [-3.02, 3.02]:
		var rail := MeshInstance3D.new()
		rail.mesh = rail_m
		rail.position = Vector3(rx, 2.38, 0.0)
		rail.material_override = m_steel
		rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ship.add_child(rail)

	# Многоярусная надстройка-рубка на корме, пояс окон, радарная мачта и труба
	var bridge_m := BoxMesh.new()
	bridge_m.size = Vector3(5.2, 3.1, 4.2)
	var bridge := MeshInstance3D.new()
	bridge.mesh = bridge_m
	bridge.position = Vector3(0.0, 3.55, 7.3)
	bridge.material_override = m_cabin
	bridge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(bridge)

	var upper_cab_m := BoxMesh.new()
	upper_cab_m.size = Vector3(4.4, 1.4, 2.9)
	var upper_cab := MeshInstance3D.new()
	upper_cab.mesh = upper_cab_m
	upper_cab.position = Vector3(0.0, 5.7, 7.0)
	upper_cab.material_override = m_cabin
	upper_cab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(upper_cab)

	var win_band_m := BoxMesh.new()
	win_band_m.size = Vector3(4.52, 0.44, 3.02)
	var win_band := MeshInstance3D.new()
	win_band.mesh = win_band_m
	win_band.position = Vector3(0.0, 5.88, 7.0)
	win_band.material_override = rig_win_mat
	ship.add_child(win_band)

	var funnel_m := CylinderMesh.new()
	funnel_m.top_radius = 0.62
	funnel_m.bottom_radius = 0.82
	funnel_m.height = 2.5
	funnel_m.radial_segments = 8
	var funnel := MeshInstance3D.new()
	funnel.mesh = funnel_m
	funnel.position = Vector3(0.0, 6.1, 8.7)
	funnel.material_override = m_cont_red
	funnel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(funnel)

	var mast_m := CylinderMesh.new()
	mast_m.top_radius = 0.08
	mast_m.bottom_radius = 0.18
	mast_m.height = 4.9
	mast_m.radial_segments = 6
	var mast := MeshInstance3D.new()
	mast.mesh = mast_m
	mast.position = Vector3(0.0, 8.6, 6.9)
	mast.material_override = m_steel
	mast.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(mast)

	var radar_bar_m := BoxMesh.new()
	radar_bar_m.size = Vector3(2.3, 0.15, 0.25)
	var radar_bar := MeshInstance3D.new()
	radar_bar.mesh = radar_bar_m
	radar_bar.position = Vector3(0.0, 9.85, 6.9)
	radar_bar.material_override = m_deck_line
	radar_bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(radar_bar)

	# Вертолётная площадка (helipad) на носовой части палубы
	var helipad_m := CylinderMesh.new()
	helipad_m.top_radius = 2.45
	helipad_m.bottom_radius = 2.55
	helipad_m.height = 0.24
	helipad_m.radial_segments = 14
	var helipad := MeshInstance3D.new()
	helipad.mesh = helipad_m
	helipad.position = Vector3(0.0, 2.22, -9.2)
	helipad.material_override = rig_yellow_mat
	helipad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(helipad)

	# Плотный штабель разноцветных грузовых контейнеров на палубе КАРГО (как на референсе)
	var c_box_m := BoxMesh.new()
	c_box_m.size = Vector3(2.2, 1.58, 5.4)
	var cont_specs := [
		[Vector3(-1.46, 2.92, -4.8), m_cont_red],
		[Vector3(1.46, 2.92, -4.8), m_cont_blue],
		[Vector3(-1.46, 2.92, 1.2), rig_yellow_mat],
		[Vector3(1.46, 2.92, 1.2), m_cont_red],
		[Vector3(-1.46, 4.50, 1.2), m_cont_blue],
		[Vector3(1.46, 4.50, -4.8), rig_yellow_mat],
		[Vector3(-1.46, 4.50, -4.8), m_cont_red],
		[Vector3(1.46, 4.50, 1.2), m_cont_blue],
	]
	for cs in cont_specs:
		var cm := MeshInstance3D.new()
		cm.mesh = c_box_m
		cm.position = cs[0]
		cm.material_override = cs[1]
		cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ship.add_child(cm)

	# Ящики снабжения на открытом участке палубы
	var crate_deck_m := BoxMesh.new()
	crate_deck_m.size = Vector3(0.98, 0.88, 0.98)
	for cr_pos in [Vector3(1.75, 2.55, -1.8), Vector3(1.82, 2.55, -2.9)]:
		var d_cr := MeshInstance3D.new()
		d_cr.mesh = crate_deck_m
		d_cr.position = cr_pos
		d_cr.material_override = m_rope
		d_cr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ship.add_child(d_cr)

	# Два палубных крана со стрелами и тросами
	var crane_post_m := CylinderMesh.new()
	crane_post_m.top_radius = 0.24
	crane_post_m.bottom_radius = 0.38
	crane_post_m.height = 5.8
	crane_post_m.radial_segments = 8
	var jib_m := BoxMesh.new()
	jib_m.size = Vector3(0.26, 0.26, 6.6)
	var cable_m := CylinderMesh.new()
	cable_m.top_radius = 0.025
	cable_m.bottom_radius = 0.025
	cable_m.height = 4.2
	cable_m.radial_segments = 4

	for cr_z in [-1.8, 4.4]:
		var crane_post := MeshInstance3D.new()
		crane_post.mesh = crane_post_m
		crane_post.position = Vector3(0.0, 4.85, cr_z)
		crane_post.material_override = rig_yellow_mat
		crane_post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ship.add_child(crane_post)

		var crane_jib := MeshInstance3D.new()
		crane_jib.mesh = jib_m
		crane_jib.position = Vector3(0.0, 6.8, cr_z - 2.2)
		crane_jib.rotation.x = 0.48
		crane_jib.material_override = rig_yellow_mat
		crane_jib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ship.add_child(crane_jib)

		for c_off in [-0.32, 0.32]:
			var cable := MeshInstance3D.new()
			cable.mesh = cable_m
			cable.position = Vector3(c_off, 5.45, cr_z - 4.4)
			cable.material_override = m_rope
			cable.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ship.add_child(cable)

	# Крылья ходового мостика, трубы и сигнальные огни
	var wing_m := BoxMesh.new()
	wing_m.size = Vector3(8.4, 0.36, 1.4)
	var bridge_wing := MeshInstance3D.new()
	bridge_wing.mesh = wing_m
	bridge_wing.position = Vector3(0.0, 4.9, 6.0)
	bridge_wing.material_override = m_steel
	bridge_wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(bridge_wing)

	var pipe_m := CylinderMesh.new()
	pipe_m.top_radius = 0.14
	pipe_m.bottom_radius = 0.16
	pipe_m.height = 4.7
	pipe_m.radial_segments = 8
	for px in [-2.6, 2.6]:
		var pipe := MeshInstance3D.new()
		pipe.mesh = pipe_m
		pipe.position = Vector3(px, 3.4, 8.9)
		pipe.material_override = m_cont_red
		pipe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ship.add_child(pipe)

	nav_red_mat = StandardMaterial3D.new()
	nav_red_mat.albedo_color = Color(1.0, 0.22, 0.18)
	nav_red_mat.emission_enabled = true
	nav_red_mat.emission = Color(1.0, 0.20, 0.15)
	nav_red_mat.emission_energy_multiplier = 2.4

	nav_green_mat = StandardMaterial3D.new()
	nav_green_mat.albedo_color = Color(0.18, 1.0, 0.45)
	nav_green_mat.emission_enabled = true
	nav_green_mat.emission = Color(0.15, 1.0, 0.40)
	nav_green_mat.emission_energy_multiplier = 2.4

	nav_m = SphereMesh.new()
	nav_m.radius = 0.24
	nav_m.height = 0.38
	nav_m.radial_segments = 8
	nav_m.rings = 5
	var port_light := MeshInstance3D.new()
	port_light.mesh = nav_m
	port_light.position = Vector3(-4.15, 5.02, 6.0)
	port_light.material_override = nav_red_mat
	ship.add_child(port_light)

	var stbd_light := MeshInstance3D.new()
	stbd_light.mesh = nav_m
	stbd_light.position = Vector3(4.15, 5.02, 6.0)
	stbd_light.material_override = nav_green_mat
	ship.add_child(stbd_light)

	var mast_beacon := MeshInstance3D.new()
	mast_beacon.mesh = nav_m
	mast_beacon.position = Vector3(0.0, 11.1, 6.9)
	mast_beacon.material_override = m_glow
	ship.add_child(mast_beacon)

	# Боец в ХАЗМАТЕ на открытой палубе КАРГО (виден со стороны камеры)
	var hazmat_rig := _build_detailed_reef_skin_rig({
		"suit": Color(0.96, 0.80, 0.14),
		"armor": Color(0.76, 0.60, 0.08),
		"visor": Color(0.18, 0.22, 0.28),
		"pouch": Color(0.66, 0.50, 0.08),
		"accent": Color(1.0, 0.86, 0.24)
	})
	var hazmat_node: Node3D = hazmat_rig["root"]
	hazmat_node.position = Vector3(-1.85, 2.12, -1.8)
	hazmat_node.rotation.y = -1.35
	var h_gun := _build_detailed_weapon("ak47")
	h_gun.scale = Vector3.ONE * 1.2
	h_gun.position = Vector3(0.28, 1.18, -0.45)
	hazmat_node.add_child(h_gun)

	var flash_m := SphereMesh.new()
	flash_m.radius = 0.24
	flash_m.height = 0.42
	var flash_mi := MeshInstance3D.new()
	flash_mi.mesh = flash_m
	flash_mi.position = Vector3(0.28, 1.20, -1.05)
	flash_mi.material_override = m_glow
	hazmat_node.add_child(flash_mi)
	_reef_scene_muzzle_flash = flash_mi
	ship.add_child(hazmat_node)

	# --- СЦЕНА 2: Морской маяк на волнах (ржавая круговая лестница, детали и луч) ---
	var lh_grp := Node3D.new()
	lh_grp.name = "SceneOceanLighthouse"
	lh_grp.position = anchor + Vector3(3.0, 0.0, -10.0)
	lh_grp.visible = false
	bg_root.add_child(lh_grp)
	_reef_scene_lighthouse_group = lh_grp

	var rust_mat := StandardMaterial3D.new()
	rust_mat.albedo_color = Color(0.46, 0.19, 0.09)
	rust_mat.roughness = 0.88
	rust_mat.metallic = 0.25

	var rust_dark_mat := StandardMaterial3D.new()
	rust_dark_mat.albedo_color = Color(0.28, 0.11, 0.05)
	rust_dark_mat.roughness = 0.92
	rust_dark_mat.metallic = 0.18

	var base_m := CylinderMesh.new()
	base_m.top_radius = 2.85
	base_m.bottom_radius = 3.45
	base_m.height = 1.8
	base_m.radial_segments = 12
	var lh_base := MeshInstance3D.new()
	lh_base.mesh = base_m
	lh_base.position = Vector3(0.0, 0.9, 0.0)
	lh_base.material_override = m_steel
	lh_base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_grp.add_child(lh_base)

	var door_m := BoxMesh.new()
	door_m.size = Vector3(0.95, 1.85, 0.45)
	var lh_door := MeshInstance3D.new()
	lh_door.mesh = door_m
	lh_door.position = Vector3(0.0, 1.25, 2.85)
	lh_door.material_override = rust_dark_mat
	lh_door.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_grp.add_child(lh_door)

	var tower_m := CylinderMesh.new()
	tower_m.top_radius = 1.42
	tower_m.bottom_radius = 2.62
	tower_m.height = 12.6
	tower_m.radial_segments = 10
	var tower := MeshInstance3D.new()
	tower.mesh = tower_m
	tower.position = Vector3(0.0, 6.2, 0.0)
	tower.material_override = m_cabin
	tower.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_grp.add_child(tower)

	# Поясные ржавые кольца-перемычки по высоте башни
	var ring_band_m := CylinderMesh.new()
	ring_band_m.top_radius = 2.28
	ring_band_m.bottom_radius = 2.34
	ring_band_m.height = 0.22
	ring_band_m.radial_segments = 12
	var mid_ring := MeshInstance3D.new()
	mid_ring.mesh = ring_band_m
	mid_ring.position = Vector3(0.0, 6.4, 0.0)
	mid_ring.material_override = rust_mat
	mid_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_grp.add_child(mid_ring)

	# Ржавая металлическая круговая (винтовая) лестница вокруг башни с перилами
	var step_m := BoxMesh.new()
	step_m.size = Vector3(0.92, 0.11, 0.34)
	rail_post_m = CylinderMesh.new()
	rail_post_m.top_radius = 0.025
	rail_post_m.bottom_radius = 0.032
	rail_post_m.height = 0.72
	rail_post_m.radial_segments = 5
	var handrail_m := BoxMesh.new()
	handrail_m.size = Vector3(0.05, 0.05, 0.52)

	var num_steps := 36
	var stair_start_y := 1.45
	var stair_end_y := 11.85
	for s_i in range(num_steps):
		var frac := float(s_i) / float(max(1, num_steps - 1))
		var sy := lerpf(stair_start_y, stair_end_y, frac)
		# Радиус башни уменьшается к верху, ступень вынесена наружу от поверхности башни
		var tower_r_at_y := lerpf(2.62, 1.42, clampf((sy - 0.0) / 12.6, 0.0, 1.0))
		var step_r := tower_r_at_y + 0.36
		var ang := frac * TAU * 2.25
		var sx := cos(ang) * step_r
		var sz := sin(ang) * step_r

		var step_mi := MeshInstance3D.new()
		step_mi.mesh = step_m
		step_mi.position = Vector3(sx, sy, sz)
		step_mi.rotation.y = -ang + PI * 0.5
		step_mi.rotation.x = 0.08
		step_mi.material_override = rust_mat
		step_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lh_grp.add_child(step_mi)

		# Внешняя стойка перил и поручень через шаг для оптимизации draw calls
		if (s_i % 2) == 0:
			var out_r := step_r + 0.40
			var post_mi := MeshInstance3D.new()
			post_mi.mesh = rail_post_m
			post_mi.position = Vector3(cos(ang) * out_r, sy + 0.36, sin(ang) * out_r)
			post_mi.material_override = rust_dark_mat
			post_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lh_grp.add_child(post_mi)

			var rail_mi := MeshInstance3D.new()
			rail_mi.mesh = handrail_m
			rail_mi.position = Vector3(cos(ang) * out_r, sy + 0.72, sin(ang) * out_r)
			rail_mi.rotation.y = -ang + PI * 0.5
			rail_mi.rotation.z = -0.14
			rail_mi.material_override = rust_mat
			rail_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lh_grp.add_child(rail_mi)

	# Галерея, фонарная камера, купол и вращающийся луч маяка
	var gallery_m := CylinderMesh.new()
	gallery_m.top_radius = 2.25
	gallery_m.bottom_radius = 1.9
	gallery_m.height = 0.58
	gallery_m.radial_segments = 12
	var gallery := MeshInstance3D.new()
	gallery.mesh = gallery_m
	gallery.position = Vector3(0.0, 12.5, 0.0)
	gallery.material_override = m_cont_red
	gallery.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_grp.add_child(gallery)

	var lamp := MeshInstance3D.new()
	lamp.mesh = flare_m
	lamp.position = Vector3(0.0, 13.15, 0.0)
	lamp.material_override = m_glow
	lh_grp.add_child(lamp)

	var dome_m: Mesh = CylinderMesh.new()
	dome_m.top_radius = 0.04
	dome_m.bottom_radius = 1.78
	dome_m.height = 1.55
	dome_m.radial_segments = 12
	var dome := MeshInstance3D.new()
	dome.mesh = dome_m
	dome.position = Vector3(0.0, 14.3, 0.0)
	dome.material_override = m_cont_red
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh_grp.add_child(dome)
	var m_rivet := StandardMaterial3D.new()
	m_rivet.albedo_color = Color(0.18, 0.14, 0.12)
	m_rivet.metallic = 0.80
	m_rivet.roughness = 0.35
	for r_i in range(16):
		var ang := float(r_i) * TAU / 16.0
		var bolt := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.09; bm.bottom_radius = 0.09; bm.height = 0.14; bm.radial_segments = 6
		bolt.mesh = bm
		bolt.position = Vector3(cos(ang) * 2.72, 1.55, sin(ang) * 2.72)
		bolt.material_override = m_rivet
		bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lh_grp.add_child(bolt)
	for band_y in [3.2, 6.2, 9.4, 12.2]:
		var band := MeshInstance3D.new()
		var bdm := CylinderMesh.new()
		var rad := lerpf(2.58, 1.56, clampf(band_y / 13.0, 0.0, 1.0))
		bdm.top_radius = rad + 0.09; bdm.bottom_radius = rad + 0.09; bdm.height = 0.24; bdm.radial_segments = 16
		band.mesh = bdm
		band.position = Vector3(0.0, band_y, 0.0)
		band.material_override = m_rivet
		band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lh_grp.add_child(band)


	var beam_pivot := Node3D.new()
	beam_pivot.name = "LighthouseBeamPivot"
	beam_pivot.position = Vector3(0.0, 13.15, 0.0)
	lh_grp.add_child(beam_pivot)
	_reef_scene_lighthouse_beam = beam_pivot

	var beam_mat := StandardMaterial3D.new()
	beam_mat.albedo_color = Color(1.0, 0.86, 0.48, 0.24)
	beam_mat.emission_enabled = true
	beam_mat.emission = Color(1.0, 0.84, 0.42)
	beam_mat.emission_energy_multiplier = 2.2
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var beam_cone_m := CylinderMesh.new()
	beam_cone_m.top_radius = 0.28
	beam_cone_m.bottom_radius = 3.8
	beam_cone_m.height = 24.0
	beam_cone_m.radial_segments = 10
	var beam_cone := MeshInstance3D.new()
	beam_cone.mesh = beam_cone_m
	beam_cone.rotation.x = PI * 0.5
	beam_cone.position = Vector3(0.0, -0.35, -12.2)
	beam_cone.material_override = beam_mat
	beam_cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam_pivot.add_child(beam_cone)

	# --- СЦЕНА 3: РТ «Сфера», танк, переработчик и боец в костяном сете с луком (крупный план + детали) ---
	var rec_grp := Node3D.new()
	rec_grp.name = "SceneRecyclerBoneBow"
	rec_grp.position = anchor + Vector3(0.0, 0.0, -3.2)
	rec_grp.scale = Vector3.ONE * 1.22
	rec_grp.visible = false
	bg_root.add_child(rec_grp)
	_reef_scene_recycler_group = rec_grp

	var rt_deck_mat := StandardMaterial3D.new()
	rt_deck_mat.albedo_color = Color(0.24, 0.27, 0.31)
	rt_deck_mat.metallic = 0.52
	rt_deck_mat.roughness = 0.48

	var rt_hazard_mat := StandardMaterial3D.new()
	rt_hazard_mat.albedo_color = Color(0.88, 0.62, 0.12)
	rt_hazard_mat.roughness = 0.45

	var tank_armor_mat := StandardMaterial3D.new()
	tank_armor_mat.albedo_color = Color(0.25, 0.30, 0.22)
	tank_armor_mat.metallic = 0.62
	tank_armor_mat.roughness = 0.42

	var tank_track_mat := StandardMaterial3D.new()
	tank_track_mat.albedo_color = Color(0.11, 0.12, 0.14)
	tank_track_mat.roughness = 0.78

	var sphere_shell_mat := StandardMaterial3D.new()
	sphere_shell_mat.albedo_color = Color(0.32, 0.36, 0.42)
	sphere_shell_mat.metallic = 0.68
	sphere_shell_mat.roughness = 0.34

	# Основание площадки РТ «Сфера» с бордюром и предупреждающей полосой
	var plat_m := BoxMesh.new()
	plat_m.size = Vector3(14.5, 0.55, 12.5)
	var plat := MeshInstance3D.new()
	plat.mesh = plat_m
	plat.position = Vector3(0.0, 0.275, 0.0)
	plat.material_override = rt_deck_mat
	plat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rec_grp.add_child(plat)

	var curb_m := BoxMesh.new()
	curb_m.size = Vector3(14.6, 0.16, 0.24)
	for cz in [-6.15, 6.15]:
		var curb := MeshInstance3D.new()
		curb.mesh = curb_m
		curb.position = Vector3(0.0, 0.62, cz)
		curb.material_override = rt_hazard_mat
		curb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rec_grp.add_child(curb)

	# Купольная «Сфера» РТ на опорах с антенной и маячком на заднем плане площадки
	var sphere_grp := Node3D.new()
	sphere_grp.position = Vector3(-4.6, 0.55, -3.6)
	rec_grp.add_child(sphere_grp)

	var s_leg_m := CylinderMesh.new()
	s_leg_m.top_radius = 0.20
	s_leg_m.bottom_radius = 0.26
	s_leg_m.height = 3.2
	s_leg_m.radial_segments = 8
	for slx in [-1.45, 1.45]:
		for slz in [-1.45, 1.45]:
			var s_leg := MeshInstance3D.new()
			s_leg.mesh = s_leg_m
			s_leg.position = Vector3(slx, 1.6, slz)
			s_leg.material_override = rt_deck_mat
			s_leg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			sphere_grp.add_child(s_leg)

	dome_m = SphereMesh.new()
	dome_m.radius = 2.55
	dome_m.height = 4.6
	dome_m.radial_segments = 14
	dome_m.rings = 8
	var dome_mi := MeshInstance3D.new()
	dome_mi.mesh = dome_m
	dome_mi.position = Vector3(0.0, 4.35, 0.0)
	dome_mi.material_override = sphere_shell_mat
	dome_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sphere_grp.add_child(dome_mi)

	var dome_band_m := CylinderMesh.new()
	dome_band_m.top_radius = 2.60
	dome_band_m.bottom_radius = 2.60
	dome_band_m.height = 0.26
	dome_band_m.radial_segments = 14
	var dome_band := MeshInstance3D.new()
	dome_band.mesh = dome_band_m
	dome_band.position = Vector3(0.0, 4.35, 0.0)
	dome_band.material_override = rt_hazard_mat
	dome_band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sphere_grp.add_child(dome_band)

	# Детализированный переработчик (корпус, приёмный лоток, вытяжная труба, вращающийся маховик, лампа, кабели и мелкий лут)
	var rec_machine := Node3D.new()
	rec_machine.position = Vector3(-1.35, 0.55, -0.85)
	rec_grp.add_child(rec_machine)

	var rec_body_m := BoxMesh.new()
	rec_body_m.size = Vector3(2.25, 2.35, 1.95)
	var rec_body := MeshInstance3D.new()
	rec_body.mesh = rec_body_m
	rec_body.position = Vector3(0.0, 1.18, 0.0)
	rec_body.material_override = m_cont_red
	rec_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rec_machine.add_child(rec_body)
	var m_rib := StandardMaterial3D.new()
	m_rib.albedo_color = Color(0.16, 0.18, 0.21)
	m_rib.metallic = 0.75
	m_rib.roughness = 0.38
	for rz in [-0.65, 0.0, 0.65]:
		var rib := MeshInstance3D.new()
		var rbm := BoxMesh.new()
		rbm.size = Vector3(1.48, 0.12, 0.12)
		rib.mesh = rbm
		rib.position = Vector3(0.0, 0.85, rz)
		rib.material_override = m_rib
		rib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rec_machine.add_child(rib)
	var tray := MeshInstance3D.new()
	var trm := BoxMesh.new()
	trm.size = Vector3(1.12, 0.16, 0.52)
	tray.mesh = trm
	tray.position = Vector3(0.0, 0.42, 0.92)
	tray.rotation.x = 0.28
	tray.material_override = m_rib
	tray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rec_machine.add_child(tray)


	var rec_trim_m := BoxMesh.new()
	rec_trim_m.size = Vector3(2.34, 0.24, 2.04)
	var rec_trim := MeshInstance3D.new()
	rec_trim.mesh = rec_trim_m
	rec_trim.position = Vector3(0.0, 2.28, 0.0)
	rec_trim.material_override = rt_hazard_mat
	rec_trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rec_machine.add_child(rec_trim)

	var chute_m := BoxMesh.new()
	chute_m.size = Vector3(1.35, 0.42, 0.92)
	var chute := MeshInstance3D.new()
	chute.mesh = chute_m
	chute.position = Vector3(0.0, 1.55, 1.12)
	chute.rotation.x = 0.28
	chute.material_override = m_steel
	chute.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rec_machine.add_child(chute)

	# Вращающийся маховик/шкив на боковине переработчика
	var wheel_pivot := Node3D.new()
	wheel_pivot.position = Vector3(1.18, 1.38, 0.15)
	rec_machine.add_child(wheel_pivot)
	_reef_scene_rec_wheel = wheel_pivot

	var wheel_m := CylinderMesh.new()
	wheel_m.top_radius = 0.48
	wheel_m.bottom_radius = 0.48
	wheel_m.height = 0.14
	wheel_m.radial_segments = 12
	var wheel_mi := MeshInstance3D.new()
	wheel_mi.mesh = wheel_m
	wheel_mi.rotation.z = PI * 0.5
	wheel_mi.material_override = rt_hazard_mat
	wheel_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wheel_pivot.add_child(wheel_mi)

	var spoke_m := BoxMesh.new()
	spoke_m.size = Vector3(0.18, 0.88, 0.10)
	var wheel_spoke := MeshInstance3D.new()
	wheel_spoke.mesh = spoke_m
	wheel_spoke.material_override = m_steel
	wheel_spoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wheel_pivot.add_child(wheel_spoke)

	var rec_pipe_m := CylinderMesh.new()
	rec_pipe_m.top_radius = 0.13
	rec_pipe_m.bottom_radius = 0.16
	rec_pipe_m.height = 2.5
	rec_pipe_m.radial_segments = 8
	var rec_pipe := MeshInstance3D.new()
	rec_pipe.mesh = rec_pipe_m
	rec_pipe.position = Vector3(-0.85, 2.75, -0.35)
	rec_pipe.material_override = m_steel
	rec_pipe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rec_machine.add_child(rec_pipe)

	var rec_lamp_m := SphereMesh.new()
	rec_lamp_m.radius = 0.18
	rec_lamp_m.height = 0.30
	rec_lamp_m.radial_segments = 8
	rec_lamp_m.rings = 5
	var rec_lamp := MeshInstance3D.new()
	rec_lamp.mesh = rec_lamp_m
	rec_lamp.position = Vector3(0.0, 2.55, 0.78)
	rec_lamp.material_override = m_glow
	rec_machine.add_child(rec_lamp)

	# Куча мелких деталей вокруг: ящики, бочки, канистры, кабельные короба и мелкие патроны/коробки
	var crate_sm := BoxMesh.new()
	crate_sm.size = Vector3(0.95, 0.78, 0.95)
	var mini_box_m := BoxMesh.new()
	mini_box_m.size = Vector3(0.36, 0.24, 0.28)
	var fuel_drum_m := CylinderMesh.new()
	fuel_drum_m.top_radius = 0.34
	fuel_drum_m.bottom_radius = 0.34
	fuel_drum_m.height = 0.92
	fuel_drum_m.radial_segments = 10
	var cable_strip_m := BoxMesh.new()
	cable_strip_m.size = Vector3(4.6, 0.06, 0.14)

	for c_idx in range(4):
		var cr := MeshInstance3D.new()
		cr.mesh = crate_sm
		cr.position = Vector3(1.65 + float(c_idx % 2) * 1.05, 0.94, -1.65 + float(c_idx / 2) * 1.02)
		cr.material_override = m_cont_blue if (c_idx % 2 == 0) else m_rope
		cr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rec_grp.add_child(cr)

		var mb := MeshInstance3D.new()
		mb.mesh = mini_box_m
		mb.position = cr.position + Vector3(0.0, 0.51, 0.0)
		mb.rotation.y = float(c_idx) * 0.55
		mb.material_override = rt_hazard_mat if (c_idx % 2 == 1) else m_steel
		mb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rec_grp.add_child(mb)

	for d_i in range(3):
		var drm := MeshInstance3D.new()
		drm.mesh = fuel_drum_m
		drm.position = Vector3(-3.35 + float(d_i) * 0.76, 1.01, 1.75 + float(d_i % 2) * 0.42)
		drm.material_override = m_cont_red if d_i != 1 else m_cont_blue
		drm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rec_grp.add_child(drm)

	var floor_cable := MeshInstance3D.new()
	floor_cable.mesh = cable_strip_m
	floor_cable.position = Vector3(-0.6, 0.58, 0.55)
	floor_cable.rotation.y = -0.35
	floor_cable.material_override = m_rope
	floor_cable.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rec_grp.add_child(floor_cable)

	# Патрульный танк на площадке РТ (корпус, гусеницы с катками, башня, люк, пушка и маячок)
	var tank_grp := Node3D.new()
	tank_grp.position = Vector3(3.6, 0.55, 1.85)
	tank_grp.rotation.y = -0.78
	rec_grp.add_child(tank_grp)
	_reef_scene_patrol_tank = tank_grp

	var t_hull_m := BoxMesh.new()
	t_hull_m.size = Vector3(2.15, 0.72, 3.65)
	var t_hull := MeshInstance3D.new()
	t_hull.mesh = t_hull_m
	t_hull.position = Vector3(0.0, 0.68, 0.0)
	t_hull.material_override = tank_armor_mat
	t_hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tank_grp.add_child(t_hull)

	var t_track_m := BoxMesh.new()
	t_track_m.size = Vector3(0.46, 0.58, 3.82)
	var t_roller_m := CylinderMesh.new()
	t_roller_m.top_radius = 0.24
	t_roller_m.bottom_radius = 0.24
	t_roller_m.height = 0.50
	t_roller_m.radial_segments = 8
	for tx_s in [-1.12, 1.12]:
		var trk := MeshInstance3D.new()
		trk.mesh = t_track_m
		trk.position = Vector3(tx_s, 0.34, 0.0)
		trk.material_override = tank_track_mat
		trk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tank_grp.add_child(trk)
		for rl_i in range(4):
			var rl := MeshInstance3D.new()
			rl.mesh = t_roller_m
			rl.position = Vector3(tx_s, 0.28, -1.25 + float(rl_i) * 0.82)
			rl.rotation.z = PI * 0.5
			rl.material_override = m_steel
			rl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			tank_grp.add_child(rl)

	var t_turret_m := BoxMesh.new()
	t_turret_m.size = Vector3(1.58, 0.56, 1.85)
	var t_turret := MeshInstance3D.new()
	t_turret.mesh = t_turret_m
	t_turret.position = Vector3(0.0, 1.28, -0.15)
	t_turret.material_override = tank_armor_mat
	t_turret.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tank_grp.add_child(t_turret)

	var t_barrel_m := CylinderMesh.new()
	t_barrel_m.top_radius = 0.09
	t_barrel_m.bottom_radius = 0.12
	t_barrel_m.height = 2.35
	t_barrel_m.radial_segments = 8
	var t_barrel := MeshInstance3D.new()
	t_barrel.mesh = t_barrel_m
	t_barrel.position = Vector3(0.0, 1.32, -1.95)
	t_barrel.rotation.x = PI * 0.5
	t_barrel.material_override = m_steel
	t_barrel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tank_grp.add_child(t_barrel)

	var t_beacon_m := SphereMesh.new()
	t_beacon_m.radius = 0.14
	t_beacon_m.height = 0.24
	var t_beacon := MeshInstance3D.new()
	t_beacon.mesh = t_beacon_m
	t_beacon.position = Vector3(0.45, 1.66, 0.35)
	t_beacon.material_override = m_glow
	tank_grp.add_child(t_beacon)

	# Персонаж в костяном сете с луком у переработчика (колчан, стрелы, костяные наплечники, рукоять и наконечник)
	var bone_rig := _build_detailed_reef_skin_rig({
		"suit": Color(0.88, 0.84, 0.72),
		"armor": Color(0.95, 0.92, 0.82),
		"visor": Color(0.22, 0.18, 0.16),
		"pouch": Color(0.42, 0.30, 0.20),
		"accent": Color(1.0, 0.88, 0.64)
	})
	var bone_node: Node3D = bone_rig["root"]
	bone_node.position = Vector3(0.45, 0.55, 1.15)
	bone_node.scale = Vector3.ONE * 1.08
	bone_node.rotation.y = -0.52

	var bone_mat := StandardMaterial3D.new()
	bone_mat.albedo_color = Color(0.95, 0.91, 0.80)
	bone_mat.roughness = 0.45

	# Костяные наплечники с рёбрами и шипами-клыками (оптимизировано: SHADOW_CASTING_SETTING_OFF)
	var pauldron_m := BoxMesh.new()
	pauldron_m.size = Vector3(0.26, 0.14, 0.28)
	var rib_m := CylinderMesh.new()
	rib_m.top_radius = 0.018
	rib_m.bottom_radius = 0.032
	rib_m.height = 0.24
	rib_m.radial_segments = 6
	for side_s in [-1.0, 1.0]:
		var pauldron := MeshInstance3D.new()
		pauldron.mesh = pauldron_m
		pauldron.position = Vector3(side_s * 0.30, 1.46, 0.0)
		pauldron.rotation.z = -side_s * 0.26
		pauldron.material_override = bone_mat
		pauldron.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bone_node.add_child(pauldron)

		for r_i in range(2):
			var rib := MeshInstance3D.new()
			rib.mesh = rib_m
			rib.position = Vector3(side_s * 0.36, 1.50 + float(r_i) * 0.04, -0.07 + float(r_i) * 0.14)
			rib.rotation.z = -side_s * 0.62
			rib.material_override = bone_mat
			rib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bone_node.add_child(rib)

	# Колчан за спиной со стрелами и оперением
	var quiver_grp := Node3D.new()
	quiver_grp.position = Vector3(-0.08, 1.24, 0.23)
	quiver_grp.rotation.z = -0.34
	quiver_grp.rotation.x = 0.12

	var quiv_m := CylinderMesh.new()
	quiv_m.top_radius = 0.075
	quiv_m.bottom_radius = 0.062
	quiv_m.height = 0.56
	quiv_m.radial_segments = 8
	var quiver_body := MeshInstance3D.new()
	quiver_body.mesh = quiv_m
	quiver_body.material_override = m_rope
	quiver_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	quiver_grp.add_child(quiver_body)

	var quiv_rim_m := CylinderMesh.new()
	quiv_rim_m.top_radius = 0.084
	quiv_rim_m.bottom_radius = 0.084
	quiv_rim_m.height = 0.045
	quiv_rim_m.radial_segments = 8
	var quiv_rim := MeshInstance3D.new()
	quiv_rim.mesh = quiv_rim_m
	quiv_rim.position = Vector3(0.0, 0.26, 0.0)
	quiv_rim.material_override = bone_mat
	quiv_rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	quiver_grp.add_child(quiv_rim)

	var q_shaft_m := CylinderMesh.new()
	q_shaft_m.top_radius = 0.008
	q_shaft_m.bottom_radius = 0.008
	q_shaft_m.height = 0.68
	q_shaft_m.radial_segments = 5
	var q_fletch_m := BoxMesh.new()
	q_fletch_m.size = Vector3(0.036, 0.085, 0.006)
	var arrow_offsets := [Vector2(-0.025, -0.02), Vector2(0.022, -0.015), Vector2(0.0, 0.024), Vector2(-0.018, 0.018)]
	for a_idx in range(arrow_offsets.size()):
		var ao: Vector2 = arrow_offsets[a_idx]
		var a_shaft := MeshInstance3D.new()
		a_shaft.mesh = q_shaft_m
		a_shaft.position = Vector3(ao.x, 0.14 + float(a_idx % 2) * 0.03, ao.y)
		a_shaft.rotation.z = ao.x * 1.4
		a_shaft.material_override = m_rope
		a_shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		quiver_grp.add_child(a_shaft)

		var a_fletch := MeshInstance3D.new()
		a_fletch.mesh = q_fletch_m
		a_fletch.position = a_shaft.position + Vector3(0.0, 0.30, 0.0)
		a_fletch.rotation.y = float(a_idx) * 0.65
		a_fletch.material_override = m_cont_red if (a_idx % 2 == 0) else bone_mat
		a_fletch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		quiver_grp.add_child(a_fletch)

	bone_node.add_child(quiver_grp)

	# Детализированный лук в руке + заряженная стрела с костяным наконечником
	var bow_grp := Node3D.new()
	bow_grp.position = Vector3(0.32, 1.24, -0.42)

	var grip_m := CylinderMesh.new()
	grip_m.top_radius = 0.026
	grip_m.bottom_radius = 0.026
	grip_m.height = 0.24
	grip_m.radial_segments = 8
	var bow_grip := MeshInstance3D.new()
	bow_grip.mesh = grip_m
	bow_grip.position = Vector3(0.0, 0.0, -0.04)
	bow_grip.material_override = bone_mat
	bow_grip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bow_grp.add_child(bow_grip)

	var limb_m := BoxMesh.new()
	limb_m.size = Vector3(0.038, 0.62, 0.046)
	var upper_limb := MeshInstance3D.new()
	upper_limb.mesh = limb_m
	upper_limb.position = Vector3(0.0, 0.34, -0.02)
	upper_limb.rotation.x = 0.28
	upper_limb.material_override = m_rope
	upper_limb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bow_grp.add_child(upper_limb)

	var lower_limb := MeshInstance3D.new()
	lower_limb.mesh = limb_m
	lower_limb.position = Vector3(0.0, -0.34, -0.02)
	lower_limb.rotation.x = -0.28
	lower_limb.material_override = m_rope
	lower_limb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bow_grp.add_child(lower_limb)

	var string_m := CylinderMesh.new()
	string_m.top_radius = 0.008
	string_m.bottom_radius = 0.008
	string_m.height = 1.24
	string_m.radial_segments = 4
	var bow_str := MeshInstance3D.new()
	bow_str.mesh = string_m
	bow_str.position = Vector3(0.0, 0.0, 0.08)
	bow_str.material_override = m_deck_line
	bow_str.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bow_grp.add_child(bow_str)

	# Заряженная стрела на полке лука (в отдельном узле для анимации оттяжки)
	var nocked_arrow_grp := Node3D.new()
	nocked_arrow_grp.position = Vector3(0.02, 0.04, 0.0)

	var nocked_shaft_m := CylinderMesh.new()
	nocked_shaft_m.top_radius = 0.008
	nocked_shaft_m.bottom_radius = 0.008
	nocked_shaft_m.height = 0.78
	nocked_shaft_m.radial_segments = 5
	var nocked_shaft := MeshInstance3D.new()
	nocked_shaft.mesh = nocked_shaft_m
	nocked_shaft.rotation.x = PI * 0.5
	nocked_shaft.position = Vector3(0.0, 0.0, -0.28)
	nocked_shaft.material_override = m_rope
	nocked_shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nocked_arrow_grp.add_child(nocked_shaft)

	var tip_m := CylinderMesh.new()
	tip_m.top_radius = 0.003
	tip_m.bottom_radius = 0.024
	tip_m.height = 0.11
	tip_m.radial_segments = 4
	var nocked_tip := MeshInstance3D.new()
	nocked_tip.mesh = tip_m
	nocked_tip.rotation.x = PI * 0.5
	nocked_tip.position = Vector3(0.0, 0.0, -0.71)
	nocked_tip.material_override = bone_mat
	nocked_tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nocked_arrow_grp.add_child(nocked_tip)

	var nocked_fletch := MeshInstance3D.new()
	nocked_fletch.mesh = q_fletch_m
	nocked_fletch.rotation.x = PI * 0.5
	nocked_fletch.position = Vector3(0.0, 0.0, 0.06)
	nocked_fletch.material_override = m_cont_red
	nocked_fletch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nocked_arrow_grp.add_child(nocked_fletch)

	bow_grp.add_child(nocked_arrow_grp)
	bone_node.add_child(bow_grp)
	rec_grp.add_child(bone_node)

	_reef_scene_bone_hero = bone_node
	_reef_scene_bow_grp = bow_grp
	_reef_scene_bow_string = bow_str
	_reef_scene_bow_arrow = nocked_arrow_grp


func _set_reef_bg_scene(idx: int) -> void:
	_reef_bg_scene_idx = posmod(idx, 4)
	if is_instance_valid(_reef_scene_boat_group):
		_reef_scene_boat_group.visible = (_reef_bg_scene_idx == 0)
	if is_instance_valid(_reef_scene_rig_group):
		_reef_scene_rig_group.visible = (_reef_bg_scene_idx == 0)
	if is_instance_valid(_reef_scene_port_cargo_group):
		_reef_scene_port_cargo_group.visible = (_reef_bg_scene_idx == 1)
	if is_instance_valid(_reef_scene_lighthouse_group):
		_reef_scene_lighthouse_group.visible = (_reef_bg_scene_idx == 2)
	if is_instance_valid(_reef_scene_recycler_group):
		_reef_scene_recycler_group.visible = (_reef_bg_scene_idx == 3)


var _reef_lobby_music_player: AudioStreamPlayer = null

func _reef_start_lobby_music() -> void:
	if not is_instance_valid(_reef_lobby_music_player):
		_reef_lobby_music_player = AudioStreamPlayer.new()
		_reef_lobby_music_player.name = "ReefLobbyMusicPlayer"
		_reef_lobby_music_player.bus = "Master"
		add_child(_reef_lobby_music_player)
	var paths := [
		"res://lobby_melody_loop.wav",
		"res://докумен/Раст дебаг/сфх/lobby_melody_loop.wav",
		"res://intro_dynamic_theme.wav"
	]
	for p in paths:
		if ResourceLoader.exists(p):
			var st := ResourceLoader.load(p)
			if st is AudioStream:
				if st is AudioStreamWAV:
					st.loop_mode = AudioStreamWAV.LOOP_FORWARD
				_reef_lobby_music_player.stream = st
				_reef_lobby_music_player.volume_db = -5.0
				_reef_lobby_music_player.play()
				return

func _reef_stop_lobby_music() -> void:
	if is_instance_valid(_reef_lobby_music_player) and _reef_lobby_music_player.playing:
		_reef_lobby_music_player.stop()


var _reef_lobby_micro_root: Node3D = null
var _reef_lobby_actors_anim: Array = []
var _reef_lobby_cutscene_timer: float = 0.0
var _reef_lobby_cutscene_phase: int = 0

func _reef_build_lobby_micro_scenes() -> void:
	if is_instance_valid(_reef_lobby_micro_root):
		_reef_lobby_micro_root.queue_free()
		_reef_lobby_micro_root = null
	_reef_lobby_actors_anim.clear()

	var root := Node3D.new()
	root.name = "ReefLobbyMicroCutscenes"
	add_child(root)
	_reef_lobby_micro_root = root

	# PBR-материалы с рельефом и металлом (без тяжёлых теней на мелочах)
	var m_rust := StandardMaterial3D.new()
	m_rust.albedo_color = Color(0.39, 0.16, 0.08)
	m_rust.metallic = 0.25; m_rust.roughness = 0.84
	var m_steel := StandardMaterial3D.new()
	m_steel.albedo_color = Color(0.20, 0.24, 0.29)
	m_steel.metallic = 0.78; m_steel.roughness = 0.36
	var m_iron := StandardMaterial3D.new()
	m_iron.albedo_color = Color(0.11, 0.12, 0.14)
	m_iron.metallic = 0.86; m_iron.roughness = 0.30
	var m_haz := StandardMaterial3D.new()
	m_haz.albedo_color = Color(0.86, 0.64, 0.08)
	m_haz.metallic = 0.12; m_haz.roughness = 0.56
	var m_stone := StandardMaterial3D.new()
	m_stone.albedo_color = Color(0.56, 0.54, 0.50)
	m_stone.roughness = 0.90
	var m_glass := StandardMaterial3D.new()
	m_glass.albedo_color = Color(1.0, 0.86, 0.45)
	m_glass.emission_enabled = true
	m_glass.emission = Color(1.0, 0.72, 0.24)
	m_glass.emission_energy_multiplier = 2.4
	var m_beam := StandardMaterial3D.new()
	m_beam.albedo_color = Color(1.0, 0.84, 0.44, 0.22)
	m_beam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_beam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var m_water := StandardMaterial3D.new()
	m_water.albedo_color = Color(0.06, 0.18, 0.24, 0.78)
	m_water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_water.metallic = 0.45; m_water.roughness = 0.18

	# --- СЦЕНА 0: Нефтевышка — ферма, вертолётная палуба, катер с бойцами (MultiMesh) ---
	var rig_origin := _reef_scene_rig_group.global_position if is_instance_valid(_reef_scene_rig_group) else (OCEAN_LOBBY_ORIGIN + Vector3(-18.0, 0.0, -14.0))
	var s0 := Node3D.new()
	s0.name = "MicroCutscene_RigAssault"
	s0.position = rig_origin
	root.add_child(s0)

	# 4 несущие опоры + раскосы
	for leg_i in range(4):
		var lx := -7.5 if (leg_i % 2 == 0) else 7.5
		var lz := -7.5 if (leg_i < 2) else 7.5
		var leg := MeshInstance3D.new()
		var lm := CylinderMesh.new()
		lm.top_radius = 0.75; lm.bottom_radius = 1.05; lm.height = 14.0; lm.radial_segments = 10
		leg.mesh = lm; leg.position = Vector3(lx, 6.5, lz); leg.material_override = m_iron
		leg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s0.add_child(leg)

	var deck := MeshInstance3D.new()
	var dm := BoxMesh.new(); dm.size = Vector3(19.0, 1.0, 19.0)
	deck.mesh = dm; deck.position = Vector3(0.0, 13.5, 0.0); deck.material_override = m_steel
	deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s0.add_child(deck)

	var helipad := MeshInstance3D.new()
	var hpm := CylinderMesh.new(); hpm.top_radius = 5.4; hpm.bottom_radius = 5.6; hpm.height = 0.25; hpm.radial_segments = 20
	helipad.mesh = hpm; helipad.position = Vector3(0.0, 14.1, 0.0); helipad.material_override = m_haz
	helipad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s0.add_child(helipad)

	# MultiMesh ограждений и огней вокруг платформы (1 draw call)
	var rig_mm := MultiMesh.new()
	rig_mm.transform_format = MultiMesh.TRANSFORM_3D
	rig_mm.instance_count = 32
	var rig_mesh := CylinderMesh.new(); rig_mesh.top_radius = 0.14; rig_mesh.bottom_radius = 0.20; rig_mesh.height = 1.5; rig_mesh.radial_segments = 6
	rig_mm.mesh = rig_mesh
	for i in range(32):
		var a := float(i) * TAU / 32.0
		var xf := Transform3D(Basis(), Vector3(cos(a) * 11.2, 14.5, sin(a) * 11.2))
		rig_mm.set_instance_transform(i, xf)
	var rig_mmi := MultiMeshInstance3D.new()
	rig_mmi.multimesh = rig_mm; rig_mmi.material_override = m_haz
	rig_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s0.add_child(rig_mmi)

	# Катер с рубкой, мотором и 3 бойцами (шлемы + торс + оружие)
	var boat_pivot := Node3D.new(); boat_pivot.name = "AssaultBoatPivot"
	s0.add_child(boat_pivot)
	var hull := MeshInstance3D.new(); var hm := BoxMesh.new(); hm.size = Vector3(2.5, 1.0, 7.6)
	hull.mesh = hm; hull.position = Vector3(16.0, 1.0, 0.0); hull.material_override = m_steel
	hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boat_pivot.add_child(hull)
	var cabin := MeshInstance3D.new(); var cbm := BoxMesh.new(); cbm.size = Vector3(1.8, 1.2, 2.4)
	cabin.mesh = cbm; cabin.position = Vector3(16.0, 2.0, -1.3); cabin.material_override = m_rust
	cabin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boat_pivot.add_child(cabin)
	for crew_i in range(3):
		var soldier := Node3D.new(); soldier.position = Vector3(16.0, 1.55, -0.2 + crew_i * 1.45)
		var torso := MeshInstance3D.new(); var tm := CylinderMesh.new(); tm.top_radius = 0.26; tm.bottom_radius = 0.30; tm.height = 1.15; tm.radial_segments = 8
		torso.mesh = tm; torso.position.y = 0.58; torso.material_override = m_iron if crew_i == 0 else m_rust
		torso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; soldier.add_child(torso)
		var helm := MeshInstance3D.new(); var hlm := CylinderMesh.new(); hlm.top_radius = 0.20; hlm.bottom_radius = 0.25; hlm.height = 0.36; hlm.radial_segments = 8
		helm.mesh = hlm; helm.position.y = 1.32; helm.material_override = m_haz if crew_i == 1 else m_iron
		helm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; soldier.add_child(helm)
		var gun := MeshInstance3D.new(); var gm := BoxMesh.new(); gm.size = Vector3(0.10, 0.14, 0.95)
		gun.mesh = gm; gun.position = Vector3(0.0, 0.78, 0.52); gun.material_override = m_iron
		gun.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; soldier.add_child(gun)
		boat_pivot.add_child(soldier)
	_reef_lobby_actors_anim.append({"node": boat_pivot, "mode": "orbit_slow", "speed": 0.26, "scene": 0})

	# --- СЦЕНА 1: Карго — контейнеры с рёбрами, портальный кран, патруль в хазмате ---
	var cargo_origin := _reef_scene_port_cargo_group.global_position if is_instance_valid(_reef_scene_port_cargo_group) else (OCEAN_LOBBY_ORIGIN + Vector3(16.0, 0.0, -10.0))
	var s1 := Node3D.new(); s1.name = "MicroCutscene_CargoHazmat"; s1.position = cargo_origin
	root.add_child(s1)
	var deck_c := MeshInstance3D.new(); var dcm := BoxMesh.new(); dcm.size = Vector3(26.0, 1.2, 14.0)
	deck_c.mesh = dcm; deck_c.position = Vector3(0.0, 0.6, 0.0); deck_c.material_override = m_iron
	deck_c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s1.add_child(deck_c)
	for c_i in range(10):
		var c_node := Node3D.new()
		c_node.position = Vector3(-10.0 + (c_i % 5) * 5.0, 2.4, -3.4 if c_i < 5 else 3.4)
		var body := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(2.4, 2.4, 5.4)
		body.mesh = bm; body.material_override = m_haz if c_i % 2 == 0 else m_rust
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c_node.add_child(body)
		for rib_i in range(3):
			var rib := MeshInstance3D.new(); var rm := BoxMesh.new(); rm.size = Vector3(2.52, 0.14, 5.52)
			rib.mesh = rm; rib.position.y = -0.8 + rib_i * 0.8; rib.material_override = m_iron
			rib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c_node.add_child(rib)
		s1.add_child(c_node)
	var crane_pivot := Node3D.new(); crane_pivot.position = Vector3(0.0, 1.2, 0.0)
	var mast := MeshInstance3D.new(); var mm := CylinderMesh.new(); mm.top_radius = 0.7; mm.bottom_radius = 1.1; mm.height = 12.0; mm.radial_segments = 8
	mast.mesh = mm; mast.position.y = 6.0; mast.material_override = m_haz
	mast.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; crane_pivot.add_child(mast)
	var boom := MeshInstance3D.new(); var bmm := BoxMesh.new(); bmm.size = Vector3(1.1, 1.0, 16.0)
	boom.mesh = bmm; boom.position = Vector3(0.0, 11.8, 5.5); boom.rotation.x = -0.18; boom.material_override = m_steel
	boom.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; crane_pivot.add_child(boom)
	s1.add_child(crane_pivot)
	_reef_lobby_actors_anim.append({"node": crane_pivot, "mode": "orbit_slow", "speed": 0.18, "scene": 1})

	var haz_p := Node3D.new(); haz_p.position = Vector3(0.0, 1.3, 0.0)
	var h_body := MeshInstance3D.new(); var hbm := CylinderMesh.new(); hbm.top_radius = 0.30; hbm.bottom_radius = 0.28; hbm.height = 1.25; hbm.radial_segments = 8
	h_body.mesh = hbm; h_body.position.y = 0.65; h_body.material_override = m_haz
	h_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; haz_p.add_child(h_body)
	var h_mask := MeshInstance3D.new(); var hmm := CylinderMesh.new(); hmm.top_radius = 0.24; hmm.bottom_radius = 0.24; hmm.height = 0.42; hmm.radial_segments = 8
	h_mask.mesh = hmm; h_mask.position.y = 1.44; h_mask.material_override = m_glass
	h_mask.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; haz_p.add_child(h_mask)
	s1.add_child(haz_p)
	_reef_lobby_actors_anim.append({"node": haz_p, "mode": "patrol_x", "amp": 9.0, "speed": 0.55, "scene": 1})

	# --- СЦЕНА 2: Маяк — ступенчатый цоколь, контрфорсы, галерея, фонарь, прожектор ---
	var lh_origin := _reef_scene_lighthouse_group.global_position if is_instance_valid(_reef_scene_lighthouse_group) else (OCEAN_LOBBY_ORIGIN + Vector3(0.0, 0.0, -18.0))
	var s2 := Node3D.new(); s2.name = "MicroCutscene_LighthouseHero"; s2.position = lh_origin
	root.add_child(s2)

	var base_step := MeshInstance3D.new(); var bsm := CylinderMesh.new(); bsm.top_radius = 5.6; bsm.bottom_radius = 6.4; bsm.height = 2.0; bsm.radial_segments = 16
	base_step.mesh = bsm; base_step.position.y = 1.0; base_step.material_override = m_stone
	base_step.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s2.add_child(base_step)

	var shaft := MeshInstance3D.new(); var shm := CylinderMesh.new(); shm.top_radius = 2.2; shm.bottom_radius = 4.2; shm.height = 14.5; shm.radial_segments = 18
	shaft.mesh = shm; shaft.position.y = 9.2; shaft.material_override = m_rust
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s2.add_child(shaft)

	# Контрфорсы-рёбра вокруг башни (MultiMesh)
	var butt_mm := MultiMesh.new(); butt_mm.transform_format = MultiMesh.TRANSFORM_3D; butt_mm.instance_count = 12
	var butt_m := BoxMesh.new(); butt_m.size = Vector3(0.45, 11.0, 0.75); butt_mm.mesh = butt_m
	for i in range(12):
		var a := float(i) * TAU / 12.0
		var xf := Transform3D(Basis().rotated(Vector3.UP, -a), Vector3(cos(a) * 3.3, 7.6, sin(a) * 3.3))
		butt_mm.set_instance_transform(i, xf)
	var butt_mmi := MultiMeshInstance3D.new(); butt_mmi.multimesh = butt_mm; butt_mmi.material_override = m_iron
	butt_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s2.add_child(butt_mmi)

	# Галерея + перила + фонарь + купол
	var gal := MeshInstance3D.new(); var glm := CylinderMesh.new(); glm.top_radius = 3.5; glm.bottom_radius = 2.5; glm.height = 1.0; glm.radial_segments = 18
	gal.mesh = glm; gal.position.y = 16.6; gal.material_override = m_steel
	gal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s2.add_child(gal)

	var lantern := MeshInstance3D.new(); var lnm := CylinderMesh.new(); lnm.top_radius = 1.65; lnm.bottom_radius = 1.65; lnm.height = 2.6; lnm.radial_segments = 14
	lantern.mesh = lnm; lantern.position.y = 18.4; lantern.material_override = m_glass
	lantern.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s2.add_child(lantern)

	var dome := MeshInstance3D.new(); var dmm := CylinderMesh.new(); dmm.top_radius = 0.25; dmm.bottom_radius = 2.05; dmm.height = 2.2; dmm.radial_segments = 16
	dome.mesh = dmm; dome.position.y = 20.7; dome.material_override = m_iron
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s2.add_child(dome)

	var beam_pivot := Node3D.new(); beam_pivot.position = Vector3(0.0, 18.4, 0.0)
	var ray := MeshInstance3D.new(); var rym := CylinderMesh.new(); rym.top_radius = 0.22; rym.bottom_radius = 3.6; rym.height = 28.0; rym.radial_segments = 12
	ray.mesh = rym; ray.rotation.z = PI * 0.5; ray.position.x = 14.0; ray.material_override = m_beam
	ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; beam_pivot.add_child(ray)
	s2.add_child(beam_pivot)
	_reef_lobby_actors_anim.append({"node": beam_pivot, "mode": "spin_y", "speed": 0.72, "scene": 2})

	# --- СЦЕНА 3: Сфера — сегментированный купол, башня танка, стойки, часовой ---
	var rec_origin := _reef_scene_recycler_group.global_position if is_instance_valid(_reef_scene_recycler_group) else (OCEAN_LOBBY_ORIGIN + Vector3(0.0, 0.0, -8.0))
	var s3 := Node3D.new(); s3.name = "MicroCutscene_SphereArena"; s3.position = rec_origin
	root.add_child(s3)

	var ring_mm := MultiMesh.new(); ring_mm.transform_format = MultiMesh.TRANSFORM_3D; ring_mm.instance_count = 16
	var ring_m := CylinderMesh.new(); ring_m.top_radius = 0.24; ring_m.bottom_radius = 0.32; ring_m.height = 4.2; ring_m.radial_segments = 8
	ring_mm.mesh = ring_m
	for i in range(16):
		var a := float(i) * TAU / 16.0
		var xf := Transform3D(Basis(), Vector3(cos(a) * 10.5, 2.1, sin(a) * 10.5))
		ring_mm.set_instance_transform(i, xf)
	var ring_mmi := MultiMeshInstance3D.new(); ring_mmi.multimesh = ring_mm; ring_mmi.material_override = m_steel
	ring_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s3.add_child(ring_mmi)

	var turret := Node3D.new(); turret.position = Vector3(3.2, 1.8, -1.8)
	var t_box := MeshInstance3D.new(); var tbm := BoxMesh.new(); tbm.size = Vector3(2.4, 1.2, 2.8)
	t_box.mesh = tbm; t_box.material_override = m_iron; t_box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; turret.add_child(t_box)
	var barrel := MeshInstance3D.new(); var brm := CylinderMesh.new(); brm.top_radius = 0.16; brm.bottom_radius = 0.22; brm.height = 4.6; brm.radial_segments = 8
	barrel.mesh = brm; barrel.rotation.x = PI * 0.5; barrel.position = Vector3(0.0, 0.1, 2.6); barrel.material_override = m_steel
	barrel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; turret.add_child(barrel)
	s3.add_child(turret)
	_reef_lobby_actors_anim.append({"node": turret, "mode": "orbit_slow", "speed": 0.35, "scene": 3})

	var sentry := Node3D.new(); sentry.position = Vector3(-4.0, 0.4, 2.6)
	var s_body := MeshInstance3D.new(); var sbm := CylinderMesh.new(); sbm.top_radius = 0.28; sbm.bottom_radius = 0.30; sbm.height = 1.45; sbm.radial_segments = 8
	s_body.mesh = sbm; s_body.position.y = 0.75; s_body.material_override = m_rust
	s_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sentry.add_child(s_body)
	s3.add_child(sentry)
	_reef_lobby_actors_anim.append({"node": sentry, "mode": "bob_y", "base_y": 0.4, "speed": 2.2, "scene": 3})

func _reef_update_lobby_micro_scenes(delta: float, t_sec: float) -> void:
	if not is_instance_valid(_reef_lobby_micro_root):
		return
	# Живые микро-сценарии сцен лобби (без тяжёлых теней)
	if is_instance_valid(_reef_scene_lighthouse_beam):
		_reef_scene_lighthouse_beam.rotation.x = sin(t_sec * 0.45) * 0.12
	if is_instance_valid(_reef_scene_patrol_tank):
		_reef_scene_patrol_tank.rotation.y = -0.78 + sin(t_sec * 0.52) * 0.35
	if is_instance_valid(_reef_scene_rec_wheel):
		_reef_scene_rec_wheel.rotation.x += delta * 1.4

	_reef_lobby_cutscene_timer += delta
	# Авто-цикл катсцен каждые 12 сек, если игрок не переключил вручную только что
	if not _reef_scene_lock and _reef_lobby_cutscene_timer >= 12.0:
		_reef_lobby_cutscene_timer = 0.0
	if is_instance_valid(_reef_lobby_micro_root):
		_reef_lobby_micro_root.visible = in_cutscene_menu
		_set_reef_bg_scene(_reef_bg_scene_idx + 1)
	for sub_name in ["MicroCutscene_RigAssault", "MicroCutscene_CargoHazmat", "MicroCutscene_LighthouseHero", "MicroCutscene_SphereArena"]:
		var sub_n := _reef_lobby_micro_root.get_node_or_null(sub_name)
		if sub_n is Node3D:
			var sub_idx := 0
			if sub_name == "MicroCutscene_CargoHazmat":
				sub_idx = 1
			elif sub_name == "MicroCutscene_LighthouseHero":
				sub_idx = 2
			elif sub_name == "MicroCutscene_SphereArena":
				sub_idx = 3
			(sub_n as Node3D).visible = (sub_idx == _reef_bg_scene_idx)
	for item in _reef_lobby_actors_anim:
		var n: Node3D = item.get("node")
		if not is_instance_valid(n):
			continue
		var sc: int = int(item.get("scene", -1))
		if sc != _reef_bg_scene_idx:
			continue
		if not n.visible:
			continue
		var mode: String = str(item.get("mode", ""))
		var spd: float = float(item.get("speed", 1.0))
		if mode == "orbit_slow" or mode == "spin_y":
			n.rotation.y += delta * spd
		elif mode == "patrol_x":
			var amp: float = float(item.get("amp", 5.0))
			n.position.x = sin(t_sec * spd) * amp
		elif mode == "bob_y":
			var by: float = float(item.get("base_y", 1.0))
			n.position.y = by + sin(t_sec * spd) * 0.14


func _reef_build_debug_hud() -> void:
	if not is_instance_valid(menu_layer):
		return
	if is_instance_valid(_reef_dbg_hud_lbl):
		_reef_dbg_hud_lbl.queue_free()
		_reef_dbg_hud_lbl = null

	var box := Panel.new()
	box.name = "ReefLobbyDebugHud"
	box.position = Vector2(960, 18)
	box.size = Vector2(296, 86)
	box.z_index = 45
	box.add_theme_stylebox_override("panel", _make_rust_box(Color(0.05, 0.06, 0.08, 0.80), Color(0.88, 0.34, 0.12, 0.75), 3))
	menu_layer.add_child(box)

	_reef_dbg_hud_lbl = Label.new()
	_reef_dbg_hud_lbl.position = Vector2(10, 8)
	_reef_dbg_hud_lbl.size = Vector2(276, 36)
	_reef_dbg_hud_lbl.add_theme_font_size_override("font_size", 11)
	_reef_dbg_hud_lbl.add_theme_color_override("font_color", Color(0.95, 0.92, 0.86))
	box.add_child(_reef_dbg_hud_lbl)

	_reef_dbg_lock_btn = Button.new()
	_reef_dbg_lock_btn.position = Vector2(10, 48)
	_reef_dbg_lock_btn.size = Vector2(134, 28)
	_reef_dbg_lock_btn.text = "АВТО: ВКЛ"
	_reef_dbg_lock_btn.add_theme_font_size_override("font_size", 10)
	_reef_dbg_lock_btn.pressed.connect(func():
		_reef_scene_lock = not _reef_scene_lock
		if is_instance_valid(_reef_dbg_lock_btn):
			_reef_dbg_lock_btn.text = "АВТО: ВЫКЛ" if _reef_scene_lock else "АВТО: ВКЛ"
	)
	box.add_child(_reef_dbg_lock_btn)

	var reset_btn := Button.new()
	reset_btn.position = Vector2(152, 48)
	reset_btn.size = Vector2(134, 28)
	reset_btn.text = "СБРОС КАМЕРЫ"
	reset_btn.add_theme_font_size_override("font_size", 10)
	reset_btn.pressed.connect(func():
		_cam_angle = 0.0
		_reef_lobby_cutscene_timer = 0.0
	)
	box.add_child(reset_btn)

func _reef_update_debug_hud(delta: float) -> void:
	if not is_instance_valid(_reef_dbg_hud_lbl):
		return
	_reef_dbg_hud_lbl.visible = in_cutscene_menu
	if not in_cutscene_menu:
		return
	var inst_fps := 1.0 / maxf(delta, 0.0001)
	_reef_fps_smooth = lerpf(_reef_fps_smooth, inst_fps, clampf(delta * 6.0, 0.0, 1.0))
	var names := ["НЕФТЕВЫШКА", "КАРГО", "МАЯК", "СФЕРА"]
	var sn: String = names[clampi(_reef_bg_scene_idx, 0, 3)]
	var mode_txt := "LOCK" if _reef_scene_lock else "AUTO"
	_reef_dbg_hud_lbl.text = "FPS: %.0f | СЦЕНА: %s [%s]\nТаймер: %.1fs / 12.0s" % [_reef_fps_smooth, sn, mode_txt, _reef_lobby_cutscene_timer]


func _reef_ensure_cutscene_sfx() -> void:
	if not is_instance_valid(_reef_cutscene_sfx_player):
		_reef_cutscene_sfx_player = AudioStreamPlayer.new()
		_reef_cutscene_sfx_player.name = "ReefCutsceneSfx"
		_reef_cutscene_sfx_player.bus = "Master"
		add_child(_reef_cutscene_sfx_player)

func _reef_play_cutscene_cue(stage: int) -> void:
	if _reef_cutscene_stage_sfx_played == stage:
		return
	_reef_cutscene_stage_sfx_played = stage
	_reef_ensure_cutscene_sfx()
	var path := "res://gentle_water_ambient.wav"
	var vol := -14.0
	if stage == 1:
		path = "res://lobby_melody_loop.wav"
		vol = -18.0
	elif stage == 2:
		path = "res://intro_dynamic_theme.wav"
		vol = -12.0
	if ResourceLoader.exists(path):
		var st := ResourceLoader.load(path)
		if st is AudioStream:
			_reef_cutscene_sfx_player.stream = st
			_reef_cutscene_sfx_player.volume_db = vol
			_reef_cutscene_sfx_player.play()

func _reef_start_prelobby_prologue() -> void:
	if _reef_prelobby_done:
		return
	_reef_prelobby_active = true
	_reef_prelobby_timer = 0.0
	_reef_cutscene_stage_sfx_played = -1
	_reef_play_cutscene_cue(0)
	if is_instance_valid(_reef_lobby_hud_panel):
		_reef_lobby_hud_panel.visible = false
	if is_instance_valid(_reef_dbg_hud_lbl) and _reef_dbg_hud_lbl.get_parent() is Control:
		(_reef_dbg_hud_lbl.get_parent() as Control).visible = false
	_reef_show_skip_button(true, "ПРОПУСТИТЬ ПРОЛОГ")

func _reef_finish_prelobby_prologue() -> void:
	_reef_prelobby_active = false
	_reef_prelobby_done = true
	_reef_cam_tilt = 0.0
	_reef_cam_shake = 0.0
	if is_instance_valid(cutscene_cam):
		cutscene_cam.fov = 70.0
		cutscene_cam.rotation.z = 0.0
	if is_instance_valid(_reef_lobby_hud_panel):
		_reef_lobby_hud_panel.visible = true
	if is_instance_valid(_reef_dbg_hud_lbl) and _reef_dbg_hud_lbl.get_parent() is Control:
		(_reef_dbg_hud_lbl.get_parent() as Control).visible = true
	_reef_show_skip_button(false, "")
	if is_instance_valid(_reef_lobby_music_player) and not _reef_lobby_music_player.playing:
		_reef_lobby_music_player.volume_db = -26.0
		_reef_lobby_music_player.play()

func _reef_show_skip_button(show_btn: bool, label_txt: String) -> void:
	if not show_btn:
		if is_instance_valid(_reef_cutscene_skip_btn):
			_reef_cutscene_skip_btn.visible = false
		return
	if not is_instance_valid(menu_layer):
		return
	if not is_instance_valid(_reef_cutscene_skip_btn):
		_reef_cutscene_skip_btn = Button.new()
		_reef_cutscene_skip_btn.name = "ReefCutsceneSkipBtn"
		_reef_cutscene_skip_btn.position = Vector2(1070, 640)
		_reef_cutscene_skip_btn.size = Vector2(190, 44)
		_reef_cutscene_skip_btn.z_index = 60
		_reef_cutscene_skip_btn.add_theme_font_size_override("font_size", 13)
		_reef_cutscene_skip_btn.pressed.connect(func():
			if _reef_prelobby_active:
				_reef_finish_prelobby_prologue()
			elif cutscene_active:
				cutscene_timer = maxf(cutscene_timer, cutscene_duration)
		)
		menu_layer.add_child(_reef_cutscene_skip_btn)
	_reef_cutscene_skip_btn.text = label_txt
	_reef_cutscene_skip_btn.visible = true

func _reef_clamp_cam_safe_y(pos: Vector3, min_clear: float) -> float:
	var h_ter := get_terrain_height(pos.x, pos.z)
	var h_sea := OCEAN_LOBBY_ORIGIN.y + 1.8
	return maxf(pos.y, maxf(h_ter + min_clear, h_sea))

func _init_menu_and_cutscene() -> void:
	var ocean_anchor := OCEAN_LOBBY_ORIGIN
	_build_reef_dynamic_scenes(ocean_anchor)
	_set_reef_bg_scene(0)

	cutscene_cam = Camera3D.new()
	cutscene_cam.fov = 56.0
	cutscene_cam.far = 240.0
	cutscene_cam.position = ocean_anchor + Vector3(-1.5, 3.2, 16.5)
	cutscene_cam.look_at_from_position(cutscene_cam.position, ocean_anchor + Vector3(3.5, 4.5, -14.0), Vector3.UP)
	cutscene_cam.current = true
	add_child(cutscene_cam)

	menu_layer = CanvasLayer.new()
	add_child(menu_layer)

	menu_ui = Panel.new()
	menu_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_ui.add_theme_stylebox_override("panel", _make_rust_box(Color(0.58, 0.80, 0.94, 0.14), Color(0, 0, 0, 0), 0))
	menu_layer.add_child(menu_ui)

	_reef_bg_fade_rect = ColorRect.new()
	_reef_bg_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_reef_bg_fade_rect.color = Color(0.02, 0.03, 0.05, 0.0)
	_reef_bg_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_layer.add_child(_reef_bg_fade_rect)

	var title_lbl := Label.new()
	title_lbl.text = "DEAD REEF"
	title_lbl.position = Vector2(24, 14)
	title_lbl.add_theme_font_size_override("font_size", 32)
	title_lbl.add_theme_color_override("font_color", Color(0.98, 0.97, 0.95))
	menu_ui.add_child(title_lbl)

	var beta_badge := Panel.new()
	beta_badge.position = Vector2(218, 22)
	beta_badge.size = Vector2(54, 22)
	beta_badge.add_theme_stylebox_override("panel", _make_rust_box(Color(0.14, 0.16, 0.20, 0.85), Color(0.92, 0.92, 0.95, 0.85), 3))
	menu_ui.add_child(beta_badge)

	var beta_lbl := Label.new()
	beta_lbl.text = "BETA"
	beta_lbl.position = Vector2(10, 3)
	beta_lbl.add_theme_font_size_override("font_size", 11)
	beta_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.90))
	beta_badge.add_child(beta_lbl)

	var profile_box := Panel.new()
	profile_box.position = Vector2(24, 56)
	profile_box.size = Vector2(248, 46)
	profile_box.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.09, 0.12, 0.82), Color(0.88, 0.45, 0.18, 0.75), 4))
	menu_ui.add_child(profile_box)

	coins_lbl = Label.new()
	coins_lbl.text = "%s  •  %d COINS" % [player_nick, player_coins]
	coins_lbl.position = Vector2(10, 4)
	coins_lbl.add_theme_font_size_override("font_size", 11)
	coins_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.36))
	profile_box.add_child(coins_lbl)

	nick_edit = LineEdit.new()
	nick_edit.position = Vector2(10, 21)
	nick_edit.size = Vector2(174, 21)
	nick_edit.text = player_nick
	profile_box.add_child(nick_edit)

	var save_nick_btn := Button.new()
	save_nick_btn.position = Vector2(190, 21)
	save_nick_btn.size = Vector2(48, 21)
	save_nick_btn.text = "OK"
	save_nick_btn.add_theme_font_size_override("font_size", 10)
	save_nick_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.22, 0.18, 0.14, 0.92), Color(0.95, 0.52, 0.20, 0.88), 3))
	save_nick_btn.pressed.connect(func():
		if nick_edit.text.strip_edges() != "":
			player_nick = nick_edit.text.strip_edges()
			_save_profile()
			coins_lbl.text = "%s  •  %d COINS" % [player_nick, player_coins]
	)
	profile_box.add_child(save_nick_btn)

	var nav_items: Array = [
		{ "label": "ИГРАТЬ", "active": true, "action": "servers" },
		{ "label": "МАГАЗИН", "active": false, "action": "shop" },
		{ "label": "ИНВЕНТАРЬ", "active": false, "action": "inventory" },
		{ "label": "ОПЦИИ", "active": false, "action": "options" },
		{ "label": "НАСТРОЙКИ", "active": false, "action": "settings" },
	]
	for ni in range(nav_items.size()):
		var item: Dictionary = nav_items[ni]
		var is_act: bool = bool(item["active"])
		var row := Control.new()
		row.position = Vector2(24, 124 + ni * 38)
		row.size = Vector2(220, 32)
		menu_ui.add_child(row)

		if is_act:
			var accent_bar := ColorRect.new()
			accent_bar.color = Color(0.96, 0.34, 0.12, 1.0)
			accent_bar.position = Vector2(0, 2)
			accent_bar.size = Vector2(4, 26)
			row.add_child(accent_bar)

		var nb := Button.new()
		nb.position = Vector2(12 if is_act else 4, 0)
		nb.size = Vector2(198, 30)
		nb.text = str(item["label"])
		nb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		nb.add_theme_font_size_override("font_size", 18 if is_act else 14)
		nb.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0) if is_act else Color(0.86, 0.88, 0.90))
		var flat_style := StyleBoxFlat.new()
		flat_style.bg_color = Color(0.05, 0.07, 0.10, 0.38) if is_act else Color(0.05, 0.07, 0.10, 0.16)
		flat_style.set_corner_radius_all(3)
		nb.add_theme_stylebox_override("normal", flat_style)
		nb.add_theme_stylebox_override("hover", flat_style)
		nb.add_theme_stylebox_override("pressed", flat_style)
		var act_key := str(item["action"])
		nb.pressed.connect(func():
			_play_event_sfx("click", 0.08, 520.0, 380.0, 0.2, 0.35)
			if act_key == "servers":
				_open_reef_server_select_panel()
			elif act_key == "shop":
				_open_reef_shop_panel()
			elif act_key == "inventory":
				_open_reef_inventory_panel()
			elif act_key == "options":
				_open_reef_options_panel()
			elif act_key == "settings":
				_toggle_settings_panel()
		)
		row.add_child(nb)

	var top_right := Panel.new()
	top_right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right.position = Vector2(-224, 14)
	top_right.size = Vector2(204, 34)
	top_right.add_theme_stylebox_override("panel", _make_rust_box(Color(0.08, 0.10, 0.13, 0.84), Color(0.85, 0.55, 0.22, 0.65), 4))
	menu_ui.add_child(top_right)

	var shop_mini := Button.new()
	shop_mini.position = Vector2(6, 5)
	shop_mini.size = Vector2(92, 24)
	shop_mini.text = "МАГАЗИН"
	shop_mini.add_theme_font_size_override("font_size", 10)
	shop_mini.add_theme_stylebox_override("normal", _make_rust_box(Color(0.24, 0.16, 0.10, 0.92), Color(0.95, 0.55, 0.20, 0.85), 3))
	shop_mini.pressed.connect(_open_reef_shop_panel)
	top_right.add_child(shop_mini)

	var cfg_mini := Button.new()
	cfg_mini.position = Vector2(104, 5)
	cfg_mini.size = Vector2(94, 24)
	cfg_mini.text = "≡ НАСТРОЙКИ"
	cfg_mini.add_theme_font_size_override("font_size", 10)
	cfg_mini.add_theme_stylebox_override("normal", _make_rust_box(Color(0.18, 0.20, 0.24, 0.92), Color(0.90, 0.58, 0.24, 0.82), 3))
	cfg_mini.pressed.connect(_toggle_settings_panel)
	top_right.add_child(cfg_mini)

	var play_btn := Button.new()
	play_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	play_btn.position = Vector2(-224, -68)
	play_btn.size = Vector2(204, 54)
	play_btn.text = "PLAY  •  SERVERS"
	play_btn.add_theme_font_size_override("font_size", 13)
	play_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.88, 0.36, 0.10, 0.96), Color(1.0, 0.76, 0.34, 0.95), 4))
	play_btn.pressed.connect(_open_reef_server_select_panel)
	menu_ui.add_child(play_btn)
	_reef_start_lobby_music()
	_reef_build_lobby_hud()

func _call_cargo_airdrop() -> void:
	var ax = SAFE_ZONE_POS.x + randf_range(-28.0, 38.0)
	var az = SAFE_ZONE_POS.y + randf_range(-28.0, 38.0)
	var ay = maxf(0.4, get_terrain_height(ax, az))
	_spawn_loot_container(Vector3(ax, ay, az), "Карго Аирдроп", [
		{ "id": "ak47", "name": "АК-47", "type": "gun", "auto": true, "rate": 0.13, "power": 46, "recoil": 0.15, "ammo": 30, "mag_size": 30, "count": 1 },
		{ "id": "c4", "name": "C4 Рейд", "type": "raid_c4", "rate": 0.65, "raid_dmg": 550, "recoil": 0.10, "count": 2 },
		{ "id": "scrap", "name": "Скрап", "type": "res", "count": 120 }
	])
	if is_instance_valid(action_feed_lbl): action_feed_lbl.text = "AIRDROP: X:%d Z:%d" % [int(ax), int(az)]

func _return_to_main_menu() -> void:
	in_cutscene_menu = true; cutscene_active = false; gameplay_active = false; is_firing_held = false
	inv_open = false; craft_open = false; furnace_open = false; map_open = false; container_open = false
	if is_instance_valid(skip_cutscene_btn): skip_cutscene_btn.visible = false
	if is_instance_valid(hud_root): hud_root.visible = false
	if is_instance_valid(fps_cam): fps_cam.current = false
	if is_instance_valid(cutscene_cam): cutscene_cam.current = true
	if is_instance_valid(menu_ui):
		menu_ui.visible = true
		coins_lbl.text = "%s  •  %d COINS" % [player_nick, player_coins]

func _show_harvest_gain(amount: int, label_text: String) -> void:
	if not is_instance_valid(harvest_popup_lbl): return
	# Выводим уведомление над левым верхним блоком под компасом/зоной, не на середине экрана
	harvest_popup_lbl.text = "+%d %s" % [amount, label_text]; harvest_popup_lbl.visible = true; harvest_popup_timer = 1.05

func _show_hitmarker(is_headshot: bool) -> void:
	if not is_instance_valid(hitmarker_lbl): return
	hitmarker_lbl.text = "✕" if is_headshot else "✖"
	hitmarker_lbl.add_theme_color_override("font_color", Color(1.0, 0.20, 0.18) if is_headshot else Color(1.0, 0.96, 0.88))
	hitmarker_lbl.visible = true; hitmarker_timer = 0.22; _play_hitmarker_sfx(is_headshot)

var _reef_atmo_mm_inst: MultiMeshInstance3D = null
var _reef_atmo_mm: MultiMesh = null
var _reef_atmo_seeds: Array = []
var _reef_atmo_accum: float = 0.0

func _ensure_reef_atmosphere_particles() -> void:
	if is_instance_valid(_reef_atmo_mm_inst):
		return
	var mote_mat := StandardMaterial3D.new()
	mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mote_mat.albedo_color = Color(1.0, 0.86, 0.62, 0.42)
	mote_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED

	var quad := QuadMesh.new()
	quad.size = Vector2(0.055, 0.055)

	var count := 64
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = count
	mm.mesh = quad
	_reef_atmo_seeds.clear()
	for i in range(count):
		_reef_atmo_seeds.append(Vector4(
			randf_range(-16.0, 16.0),
			randf_range(0.4, 7.5),
			randf_range(-16.0, 16.0),
			randf() * TAU
		))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "AtmosphereMotes"
	mmi.multimesh = mm
	mmi.material_override = mote_mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	_reef_atmo_mm = mm
	_reef_atmo_mm_inst = mmi

func _update_reef_atmosphere_fx(delta: float, day_arc: float) -> void:
	_reef_atmo_accum += delta
	if _reef_atmo_accum < 0.08:
		return
	_reef_atmo_accum = 0.0

	if not is_instance_valid(_reef_atmo_mm_inst):
		_ensure_reef_atmosphere_particles()

	var center := Vector3(SAFE_ZONE_POS.x, 3.0, SAFE_ZONE_POS.y)
	if is_instance_valid(player_body):
		center = player_body.global_position
		var we_node := get_node_or_null("WorldEnvironment")
		if we_node and we_node is WorldEnvironment and (we_node as WorldEnvironment).environment != null:
			var env_ref: Environment = (we_node as WorldEnvironment).environment
			var dusk_col := Color(0.62, 0.42, 0.56)
			var noon_col := Color(0.64, 0.78, 0.90)
			env_ref.fog_light_color = dusk_col.lerp(noon_col, day_arc)
			var h_factor := clampf((14.0 - center.y) / 14.0, 0.65, 1.35)
			var base_dens := 0.00055 * h_factor
			env_ref.fog_density = lerpf(base_dens * 1.25, base_dens * 0.85, day_arc)

	if is_instance_valid(_reef_atmo_mm) and is_instance_valid(_reef_atmo_mm_inst):
		_reef_atmo_mm_inst.visible = gameplay_active and not is_dead
		if _reef_atmo_mm_inst.visible:
			var t_sec := float(Time.get_ticks_msec()) * 0.001
			for i in range(_reef_atmo_seeds.size()):
				var s: Vector4 = _reef_atmo_seeds[i]
				var wx := center.x + s.x + sin(t_sec * 0.65 + s.w) * 1.35
				var wy := center.y + s.y + cos(t_sec * 0.90 + s.w * 1.3) * 0.55 - 1.2
				var wz := center.z + s.z + cos(t_sec * 0.58 + s.w * 0.7) * 1.35
				var xf := Transform3D(Basis(), Vector3(wx, wy, wz))
				_reef_atmo_mm.set_instance_transform(i, xf)

func _process(delta: float) -> void:
	_day_time = fmod(_day_time + delta * 0.004, 1.0)
	var day_arc := sin(_day_time * PI)
	if is_instance_valid(sun_light):
		var sun_pitch = lerpf(-12.0, -52.0, day_arc)
		sun_light.rotation_degrees = Vector3(sun_pitch, 35.0 + _day_time * 90.0, 0.0)
		sun_light.light_color = Color(1.0, 0.62, 0.34).lerp(Color(1.0, 0.90, 0.74), day_arc)
		sun_light.light_energy = lerpf(1.75, 2.55, day_arc)
	_update_reef_atmosphere_fx(delta, day_arc)

	if is_instance_valid(cargo_ship_node):
		cargo_angle += delta * 0.08
		if (Engine.get_process_frames() % 2) == 0:
			var cx_s = cos(cargo_angle) * 215.0; var cz_s = sin(cargo_angle) * 215.0
			cargo_ship_node.position = Vector3(cx_s, -0.35, cz_s)
			cargo_ship_node.rotation.y = -cargo_angle

	_v31_process_vehicles(delta)
	_reef_update_gentle_water_ambient()
	_reef_process_opening_cutscene(delta)

	if in_cutscene_menu and is_instance_valid(cutscene_cam):
		_reef_bg_timer += delta
		var cycle_len := 9.0
		var fade_dur := 0.85
		if _reef_bg_timer >= cycle_len:
			_reef_bg_timer = 0.0
			_set_reef_bg_scene(_reef_bg_scene_idx + 1)
		if is_instance_valid(_reef_bg_fade_rect):
			var a := 0.0
			if _reef_bg_timer < fade_dur:
				a = (1.0 - (_reef_bg_timer / fade_dur)) * 0.65
			elif _reef_bg_timer > cycle_len - fade_dur:
				a = ((_reef_bg_timer - (cycle_len - fade_dur)) / fade_dur) * 0.65
			_reef_bg_fade_rect.color = Color(0.02, 0.03, 0.05, a)

		var t_msec := float(Time.get_ticks_msec()) * 0.001
		if is_instance_valid(_reef_scene_boat_group) and _reef_scene_boat_group.visible:
			var boat_prog := fmod(_reef_bg_timer / cycle_len, 1.0)
			var b_pos := OCEAN_LOBBY_ORIGIN + Vector3(-5.5 + boat_prog * 10.5, sin(t_msec * 3.2) * 0.08, 8.0 - boat_prog * 16.5)
			_reef_scene_boat_group.position = b_pos
			_reef_scene_boat_group.rotation.z = sin(t_msec * 2.4) * 0.045
			_reef_scene_boat_group.rotation.x = sin(t_msec * 1.9) * 0.025
			if is_instance_valid(_reef_scene_boat_prop):
				_reef_scene_boat_prop.rotation.z = t_msec * 28.0
			for r_entry in _reef_scene_rappel_bots:
				var r_node: Node3D = r_entry.get("node")
				if is_instance_valid(r_node):
					var by := float(r_entry.get("base_y", 5.2))
					var ph := float(r_entry.get("phase", 0.0))
					r_node.position.y = by - 1.6 + sin(t_msec * 1.5 + ph) * 1.6

		if is_instance_valid(_reef_scene_muzzle_flash) and _reef_scene_port_cargo_group and _reef_scene_port_cargo_group.visible:
			_reef_scene_muzzle_flash.visible = (fmod(t_msec * 8.5, 1.0) < 0.35)

		if is_instance_valid(_reef_scene_recycler_group) and _reef_scene_recycler_group.visible:
			var draw_p := clampf(sin(t_msec * 1.45) * 0.5 + 0.5, 0.0, 1.0)
			var pull_z := draw_p * 0.24
			if is_instance_valid(_reef_scene_bone_hero):
				_reef_scene_bone_hero.position.y = 0.55 + sin(t_msec * 2.1) * 0.025
				_reef_scene_bone_hero.rotation.y = -0.52 + sin(t_msec * 0.85) * 0.14
			if is_instance_valid(_reef_scene_bow_grp):
				_reef_scene_bow_grp.rotation.x = -draw_p * 0.08
			if is_instance_valid(_reef_scene_bow_string):
				_reef_scene_bow_string.position.z = 0.08 + pull_z
			if is_instance_valid(_reef_scene_bow_arrow):
				_reef_scene_bow_arrow.position.z = pull_z
			if is_instance_valid(_reef_scene_rec_wheel):
				_reef_scene_rec_wheel.rotation.x = t_msec * 2.2
			if is_instance_valid(_reef_scene_patrol_tank):
				_reef_scene_patrol_tank.position.x = 3.6 + sin(t_msec * 0.45) * 1.35
				_reef_scene_patrol_tank.rotation.y = -0.78 + sin(t_msec * 0.65) * 0.22
		if is_instance_valid(_world_sphere_tank):
			_world_sphere_tank.rotation.y = sin(t_msec * 0.35) * 0.45

		if is_instance_valid(_reef_scene_lighthouse_group) and _reef_scene_lighthouse_group.visible:
			if is_instance_valid(_reef_scene_lighthouse_beam):
				_reef_scene_lighthouse_beam.rotation.y = sin(t_msec * 0.65) * 1.15

		_cam_angle += delta * 0.10
		if is_instance_valid(_reef_backdrop_root):
			var beacon := _reef_backdrop_root.get_node_or_null("LobbyBeaconPivot")
			if beacon is Node3D:
				(beacon as Node3D).rotation.y += delta * 0.55
		var cam_target := OCEAN_LOBBY_ORIGIN + Vector3(-2.5, 4.2, -12.0)
		var cam_pos := OCEAN_LOBBY_ORIGIN + Vector3(2.2 + cos(_cam_angle * 0.7) * 5.2, 4.4 + sin(_cam_angle * 1.1) * 0.45, 14.0 + sin(_cam_angle * 0.7) * 3.2)
		if _reef_bg_scene_idx == 0 and is_instance_valid(_reef_scene_rig_group):
			cam_target = _reef_scene_rig_group.global_position + Vector3(0.0, 9.5, 0.0)
			cam_pos = cam_target + Vector3(cos(_cam_angle * 0.55) * 26.0, 4.2 + sin(_cam_angle * 0.8) * 1.6, sin(_cam_angle * 0.55) * 26.0)
		elif _reef_bg_scene_idx == 1 and is_instance_valid(_reef_scene_port_cargo_group):
			cam_target = _reef_scene_port_cargo_group.global_position + Vector3(0.0, 5.2, 0.0)
			cam_pos = cam_target + Vector3(cos(_cam_angle * 0.5) * 24.0, 5.5 + sin(_cam_angle * 0.7) * 1.2, sin(_cam_angle * 0.5) * 24.0)
		elif _reef_bg_scene_idx == 2 and is_instance_valid(_reef_scene_lighthouse_group):
			cam_target = _reef_scene_lighthouse_group.global_position + Vector3(0.0, 9.8, 0.0)
			cam_pos = cam_target + Vector3(cos(_cam_angle * 0.52) * 25.5, 6.2 + sin(_cam_angle * 0.75) * 1.6, sin(_cam_angle * 0.52) * 25.5)
		elif _reef_bg_scene_idx == 3 and is_instance_valid(_reef_scene_recycler_group):
			cam_target = _reef_scene_recycler_group.global_position + Vector3(0.0, 3.8, 0.0)
			cam_pos = cam_target + Vector3(cos(_cam_angle * 0.65) * 14.5, 3.2 + sin(_cam_angle * 0.95) * 0.9, sin(_cam_angle * 0.65) * 14.5)
		if _reef_prelobby_active:
			_reef_prelobby_timer += delta
			var pt := clampf(_reef_prelobby_timer / maxf(1.0, _reef_prelobby_duration), 0.0, 1.0)
			var pe := pt * pt * (3.0 - 2.0 * pt)
			var lh_p := _reef_scene_lighthouse_group.global_position if is_instance_valid(_reef_scene_lighthouse_group) else (OCEAN_LOBBY_ORIGIN + Vector3(0.0, 0.0, -18.0))
			var p_start := lh_p + Vector3(-38.0, 18.0, 26.0)
			var p_end := cam_pos
			cam_pos = p_start.lerp(p_end, pe)
			cam_pos.y = _reef_clamp_cam_safe_y(cam_pos, 4.0)
			cam_target = (lh_p + Vector3(0.0, 10.5, 0.0)).lerp(cam_target, pe)
			cutscene_cam.fov = lerpf(78.0, 68.0, pe)
			_reef_cam_tilt = sin(pe * PI) * 0.045
			_reef_cam_shake = (1.0 - pe) * 0.08
			if is_instance_valid(_reef_lobby_music_player):
				if not _reef_lobby_music_player.playing:
					_reef_lobby_music_player.volume_db = -36.0
					_reef_lobby_music_player.play()
				_reef_lobby_music_player.volume_db = lerpf(-36.0, -8.0, pe)
			if pt >= 1.0:
				_reef_finish_prelobby_prologue()
		else:
			var fwd := (cam_target - cam_pos).normalized()
			_reef_look_ahead_prev = _reef_look_ahead_prev.lerp(cam_target + fwd * 2.2, clampf(delta * 4.0, 0.0, 1.0))
			cam_target = _reef_look_ahead_prev
			cam_pos.y = _reef_clamp_cam_safe_y(cam_pos, 3.2)
			cutscene_cam.fov = lerpf(cutscene_cam.fov, 68.0, clampf(delta * 3.0, 0.0, 1.0))
			_reef_cam_tilt = sin(_cam_angle * 0.8) * 0.015
			_reef_cam_shake = maxf(0.0, _reef_cam_shake - delta * 0.25)
		var jx := sin(t_msec * 37.0) * _reef_cam_shake
		var jy := cos(t_msec * 43.0) * _reef_cam_shake
		cutscene_cam.position = cam_pos + Vector3(jx, jy, 0.0)
		cutscene_cam.look_at_from_position(cutscene_cam.position, cam_target, Vector3.UP)
		cutscene_cam.rotation.z += _reef_cam_tilt
		return

	if cutscene_active and is_instance_valid(cutscene_cam):
		cutscene_timer += delta
		var load_dur := maxf(2.6, cutscene_duration)
		var t := clampf(cutscene_timer / load_dur, 0.0, 1.0)
		var ease_t := t * t * (3.0 - 2.0 * t)
		var p_pos := player_body.global_position if is_instance_valid(player_body) else Vector3(SAFE_ZONE_POS.x, get_terrain_height(SAFE_ZONE_POS.x, SAFE_ZONE_POS.y) + 1.6, SAFE_ZONE_POS.y)
		var orbit_ang := lerpf(-2.35, -0.85, ease_t)
		var radius := lerpf(145.0, 18.0, ease_t)
		var cam_h := lerpf(58.0, 5.2, ease_t)
		var cx := p_pos.x + cos(orbit_ang) * radius
		var cz := p_pos.z + sin(orbit_ang) * radius
		var cy := maxf(get_terrain_height(cx, cz) + 3.5, p_pos.y + cam_h)
		var look_target := p_pos + Vector3(0.0, lerpf(6.5, 1.4, ease_t), 0.0)
		if t < 0.35 and is_instance_valid(_reef_scene_lighthouse_group):
			var pt := t / 0.35
			var lh_p := _reef_scene_lighthouse_group.global_position
			cx = lh_p.x + cos(lerpf(0.4, 1.3, pt)) * lerpf(28.0, 16.0, pt)
			cz = lh_p.z + sin(lerpf(0.4, 1.3, pt)) * lerpf(28.0, 16.0, pt)
			cy = lh_p.y + lerpf(14.0, 8.5, pt)
			look_target = lh_p + Vector3(0.0, 8.2, 0.0)
		elif t < 0.70 and is_instance_valid(_reef_scene_port_cargo_group):
			var pt2 := (t - 0.35) / 0.35
			var cg_p := _reef_scene_port_cargo_group.global_position
			cx = cg_p.x + cos(lerpf(-0.6, 0.5, pt2)) * lerpf(32.0, 19.0, pt2)
			cz = cg_p.z + sin(lerpf(-0.6, 0.5, pt2)) * lerpf(32.0, 19.0, pt2)
			cy = cg_p.y + lerpf(15.0, 7.5, pt2)
			look_target = cg_p + Vector3(0.0, 5.2, 0.0)
		if t >= 0.70:
			var zt := (t - 0.70) / 0.30
			var ze := zt * zt * (3.0 - 2.0 * zt)
			var drop_r := lerpf(42.0, 9.5, ze)
			cx = p_pos.x + cos(-1.15) * drop_r
			cz = p_pos.z + sin(-1.15) * drop_r
			cy = maxf(get_terrain_height(cx, cz) + 2.4, p_pos.y + lerpf(16.0, 2.6, ze))
			look_target = p_pos + Vector3(0.0, 1.5, 0.0)
		cutscene_cam.position = Vector3(cx, cy, cz)
		cutscene_cam.look_at_from_position(cutscene_cam.position, look_target, Vector3.UP)
		_reef_show_skip_button(true, "ПРОПУСТИТЬ")
		if t < 0.35:
			_reef_play_cutscene_cue(0)
			cutscene_cam.fov = lerpf(68.0, 74.0, t / 0.35)
			_reef_cam_tilt = sin((t / 0.35) * PI) * 0.03
		elif t < 0.70:
			_reef_play_cutscene_cue(1)
			cutscene_cam.fov = lerpf(74.0, 70.0, (t - 0.35) / 0.35)
			_reef_cam_tilt = -sin(((t - 0.35) / 0.35) * PI) * 0.025
		else:
			_reef_play_cutscene_cue(2)
			cutscene_cam.fov = lerpf(70.0, 62.0, (t - 0.70) / 0.30)
			_reef_cam_tilt = 0.0
		cutscene_cam.position.y = _reef_clamp_cam_safe_y(cutscene_cam.position, 2.4)
		cutscene_cam.rotation.z += _reef_cam_tilt
		if is_instance_valid(_reef_lobby_music_player) and _reef_lobby_music_player.playing:
			_reef_lobby_music_player.volume_db = lerpf(-6.0, -48.0, clampf(t * 1.8, 0.0, 1.0))
			if t >= 0.55:
				_reef_lobby_music_player.stop()
		if t >= 0.99:
			_reef_show_skip_button(false, "")
		_reef_update_join_loading_overlay(t)
		if cutscene_timer >= load_dur:
			_finish_join_cutscene()
		return

	_update_flying_arrows(delta)
	_v38_tick_falling_bodies(delta)
	_v42_optimize_world_lod(delta)
	_v11_process_tick(delta)
	_update_furnace_smelting(delta)
	if not gameplay_active or is_dead: return

	if hitmarker_timer > 0.0:
		hitmarker_timer = maxf(0.0, hitmarker_timer - delta)
		if hitmarker_timer <= 0.0 and is_instance_valid(hitmarker_lbl): hitmarker_lbl.visible = false

	if harvest_popup_timer > 0.0:
		harvest_popup_timer = maxf(0.0, harvest_popup_timer - delta)
		if harvest_popup_timer <= 0.0 and is_instance_valid(harvest_popup_lbl): harvest_popup_lbl.visible = false

	if draw_anim_timer > 0.0: draw_anim_timer = maxf(0.0, draw_anim_timer - delta)

	if is_instance_valid(fps_cam) and is_instance_valid(head_pivot):
		var step_pitch = move_toward(cam_recoil_pitch, 0.0, delta * 0.85)
		var delta_pitch = cam_recoil_pitch - step_pitch; cam_recoil_pitch = step_pitch
		head_pivot.rotation.x = clampf(head_pivot.rotation.x + delta_pitch, -1.35, 1.35)
		var step_yaw = move_toward(cam_recoil_yaw, 0.0, delta * 0.65)
		var delta_yaw = cam_recoil_yaw - step_yaw; cam_recoil_yaw = step_yaw
		if is_instance_valid(player_body): player_body.rotate_y(delta_yaw)
		cam_shake = move_toward(cam_shake, 0.0, delta * 2.8)
		fps_cam.position = Vector3(randf_range(-cam_shake, cam_shake) * 0.045, randf_range(-cam_shake, cam_shake) * 0.045, 0.0)

	if is_reloading:
		reload_timer = maxf(0.0, reload_timer - delta)
		if reload_timer <= 0.0:
			is_reloading = false
			var held = hotbar_items[active_hb_slot]
			if not held.is_empty():
				var wid := str(held.get("id", ""))
				var ammo_id := _v46_get_weapon_ammo_id(wid)
				var mag := int(held.get("mag_size", 30))
				var cur := int(held.get("ammo", 0))
				var need := maxi(0, mag - cur)
				var take := mini(need, _res_count(ammo_id))
				if take > 0:
					_spend_res(ammo_id, take)
					held["ammo"] = cur + take
					action_feed_lbl.text = "AMMO %d (%s: %d)" % [int(held["ammo"]), _v46_get_weapon_ammo_label(wid), _res_count(ammo_id)]
				else:
					action_feed_lbl.text = "НЕТ ПАТРОНОВ (%s)!" % _v46_get_weapon_ammo_label(wid)
				_refresh_hb_ui(); _refresh_inventory_ui()

	if heal_anim_active:
		heal_anim_timer += delta; var prog = clampf(heal_anim_timer / heal_anim_duration, 0.0, 1.0)
		if not heal_applied and prog >= 0.65:
			heal_applied = true; hp_val = minf(100.0, hp_val + heal_pending_amount); _sync_vitals_ui()
		if heal_anim_timer >= heal_anim_duration:
			heal_anim_active = false; heal_anim_timer = 0.0
			if is_instance_valid(syringe_plunger): syringe_plunger.position.z = 0.0
			_cleanup_heal_props()

	if _v47_bag_cd_timer > 0.0:
		_v47_bag_cd_timer = maxf(0.0, _v47_bag_cd_timer - delta)
		_v47_refresh_bag_respawn_btn()

	if fire_cooldown > 0.0: fire_cooldown = maxf(0.0, fire_cooldown - delta)
	if is_firing_held and not build_mode_active and not inv_open and not craft_open and not furnace_open and not map_open and not container_open and fire_cooldown <= 0.0:
		_fire_or_build()

	_cull_tick += delta
	if _cull_tick >= 0.45: _cull_tick = 0.0

	_bot_ai_tick += delta
	if _bot_ai_tick >= 0.12: var step_dt = _bot_ai_tick; _bot_ai_tick = 0.0; _update_bots_and_turrets(step_dt)

	_update_compass_and_zone()
	if _grass_shader_mat != null and is_instance_valid(player_body): _grass_shader_mat.set_shader_parameter("player_pos", player_body.global_position)

func _update_furnace_smelting(delta: float) -> void:
	if furnace_wood > 0 and (furnace_ore > 0 or furnace_sulfur > 0):
		furnace_progress += delta * 0.45
		if furnace_progress >= 1.0:
			furnace_progress = 0.0; furnace_wood = max(0, furnace_wood - 2); furnace_charcoal += 1
			if furnace_ore > 0: furnace_ore -= 1; furnace_metal_ingots += 1
			elif furnace_sulfur > 0: furnace_sulfur -= 1; furnace_gunpowder += 2
		if furnace_open and is_instance_valid(furnace_status_lbl): _refresh_furnace_ui()

func _update_flying_arrows(delta: float) -> void:
	for i in range(active_arrows.size() - 1, -1, -1):
		var arr_data = active_arrows[i]; var node: Node3D = arr_data["node"]
		if not is_instance_valid(node): active_arrows.remove_at(i); continue
		var vel: Vector3 = arr_data["vel"]; vel.y -= 9.8 * delta; arr_data["vel"] = vel
		var next_pos = node.global_position + vel * delta; var gy = get_terrain_height(next_pos.x, next_pos.z)
		node.global_position = next_pos; node.look_at(next_pos + vel.normalized(), Vector3.UP); arr_data["life"] = float(arr_data["life"]) - delta
		var hit_something = false
		for b in island_bots:
			if is_instance_valid(b) and b.global_position.distance_to(next_pos + Vector3(0, -1.0, 0)) < 1.35:
				_damage_bot(b, int(arr_data["dmg"]), next_pos.y >= (b.global_position.y + 1.48)); hit_something = true; break
		if not hit_something and next_pos.y <= gy: hit_something = true
		if hit_something or float(arr_data["life"]) <= 0.0: node.queue_free(); active_arrows.remove_at(i)

func _reef_build_bot_loot(bot_node: Node) -> Array:
	var max_hp := 100
	if is_instance_valid(bot_node):
		max_hp = int(bot_node.get_meta("max_hp", 100))
	var is_boss := max_hp >= 220
	var is_elite := max_hp >= 145
	var scrap_cnt := randi_range(85, 130) if is_boss else (randi_range(55, 85) if is_elite else randi_range(35, 60))
	var metal_cnt := randi_range(55, 90) if is_boss else (randi_range(32, 55) if is_elite else randi_range(18, 35))
	var med_cnt := 4 if is_boss else (3 if is_elite else 2)
	var out: Array = [
		{ "id": "scrap", "name": "Скрап", "type": "res", "count": scrap_cnt },
		{ "id": "metal_ingot", "name": "Металл", "type": "res", "count": metal_cnt },
		{ "id": "medkit", "name": "Шприц", "type": "med", "heal": 45, "count": med_cnt }
	]
	if is_boss or is_elite:
		out.append({ "id": "sulfur", "name": "Сера", "type": "res", "count": randi_range(35, 70) if is_boss else randi_range(20, 40) })
	return out

func _damage_bot(target: Node, base_dmg: int, is_headshot: bool) -> void:
	var final_dmg = int(round(float(base_dmg) * (2.0 if is_headshot else 1.0)))
	_show_hitmarker(is_headshot)
	var bhp = int(target.get_meta("hp", 100)) - final_dmg; target.set_meta("hp", bhp)
	action_feed_lbl.text = "%s -%d" % ["HEAD" if is_headshot else "BODY", final_dmg]
	if bhp <= 0:
		_play_event_sfx("bot_down", 0.30, 220.0, 48.0, 0.65, 0.55, 0.92, 1.04)
		var raw_bot_name := str(target.get_meta("bot_name", "Мародёр"))
		var loot_title := ("Мародёр: " + raw_bot_name) if not raw_bot_name.begins_with("Мародёр") else raw_bot_name
		var bot_loot: Array = _reef_build_bot_loot(target)
		_v38_spawn_fallen_marauder_body(target.global_position, loot_title, bot_loot)
		target.set_meta("hp", int(target.get_meta("max_hp", 100)))
		var home: Vector3 = target.get_meta("home_pos", Vector3(SAFE_ZONE_POS.x + 110.0, 2.0, SAFE_ZONE_POS.y + 110.0))
		var rx: float = home.x
		var rz: float = home.z
		if is_instance_valid(player_body) and Vector2(rx, rz).distance_to(Vector2(player_body.global_position.x, player_body.global_position.z)) < 85.0:
			var ang_away := randf() * TAU
			rz = clampf(player_body.global_position.z + sin(ang_away) * 125.0, -175.0, 175.0)
			rx = clampf(player_body.global_position.x + cos(ang_away) * 125.0, -175.0, 175.0)
		target.position = Vector3(rx, maxf(0.4, get_terrain_height(rx, rz)) + 0.3, rz)

func _cull_distant_world_objects() -> void:
	if not is_instance_valid(player_body): return
	var p_xz = Vector2(player_body.position.x, player_body.position.z)
	for n in world_nodes:
		if is_instance_valid(n): n.visible = Vector2(n.position.x, n.position.z).distance_to(p_xz) <= PROP_CULL_DIST

func _update_compass_and_zone() -> void:
	if not is_instance_valid(player_body) or not is_instance_valid(compass_lbl) or not is_instance_valid(zone_banner_lbl): return
	var yaw_deg = fposmod(-rad_to_deg(player_body.rotation.y), 360.0)
	var dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	var d_idx = int(round(yaw_deg / 45.0)) % 8
	compass_lbl.text = "%s %d° | X:%d Z:%d" % [dirs[d_idx], int(round(yaw_deg)), int(round(player_body.position.x)), int(round(player_body.position.z))]
	var in_safe = Vector2(player_body.position.x, player_body.position.z).distance_to(SAFE_ZONE_POS) <= SAFE_ZONE_RADIUS
	zone_banner_lbl.text = "SAFE ZONE" if in_safe else "ISLAND"

func _sync_vitals_ui() -> void:
	hp_val = clampf(hp_val, 0.0, 100.0); armor_val = clampf(armor_val, 0.0, 100.0)
	hunger_val = clampf(hunger_val, 0.0, 250.0); water_val = clampf(water_val, 0.0, 250.0)
	if is_instance_valid(hp_bar_ui): hp_bar_ui.value = hp_val
	if is_instance_valid(hp_text_lbl): hp_text_lbl.text = "HP %d" % int(round(hp_val))
	if is_instance_valid(armor_bar_ui): armor_bar_ui.value = armor_val
	if is_instance_valid(armor_text_lbl): armor_text_lbl.text = "ARM %d" % int(round(armor_val))
	if is_instance_valid(hunger_bar_ui): hunger_bar_ui.value = hunger_val
	if is_instance_valid(hunger_text_lbl): hunger_text_lbl.text = "FOOD %d" % int(round(hunger_val))
	if is_instance_valid(water_bar_ui): water_bar_ui.value = water_val
	if is_instance_valid(water_text_lbl): water_text_lbl.text = "H2O %d" % int(round(water_val))

func _update_hand_animations(delta: float, moving_on_floor: bool) -> void:
	if not is_instance_valid(hand_holder): return
	recoil_z = move_toward(recoil_z, 0.0, delta * 1.25); recoil_pitch = move_toward(recoil_pitch, 0.0, delta * 0.55)
	var ads_pos := Vector3(0.0, -0.105, -0.22)
	var base_aim_pos := ads_pos if _v11_ads_active else HAND_BASE_POS
	var target_pos = base_aim_pos + Vector3(0.0, 0.0, recoil_z); var target_rot = Vector3(recoil_pitch * (0.55 if _v11_ads_active else 1.0), 0.0, 0.0)
	var on_fl := true
	if is_instance_valid(player_body):
		on_fl = player_body.is_on_floor()
	if not on_fl:
		target_pos.y += 0.035
		target_pos.z += 0.025
		target_rot.x -= deg_to_rad(9.0)
	_reef_airborne_prev = not on_fl

	if moving_on_floor:
		var step_rate = 11.5 if is_sprinting else 7.5; bob_phase += delta * step_rate; step_dist_acc += delta * step_rate
		if step_dist_acc >= PI: step_dist_acc -= PI; _play_event_sfx("step", 0.06, 130.0, 75.0, 0.55, 0.16, 0.88, 1.12)
		target_pos.x += cos(bob_phase * 0.5) * (0.026 if is_sprinting else 0.016)
		target_pos.y += abs(sin(bob_phase)) * (0.032 if is_sprinting else 0.020)
		if is_sprinting:
			target_pos.x += 0.035
			target_pos.y -= 0.025
			target_rot.y -= deg_to_rad(14.0)
			target_rot.z -= deg_to_rad(10.0)

	if _reef_drawn_weapon_id in ["empty", "hands", "fists", "none", ""]:
		var swing_a := sin(bob_phase) * (0.045 if is_sprinting else 0.022)
		var lift_a: float = abs(cos(bob_phase)) * (0.035 if is_sprinting else 0.015)
		var air_lift := 0.05 if not on_fl else 0.0
		if is_instance_valid(_reef_unarmed_left_hand):
			_reef_unarmed_left_hand.position = Vector3(-0.18, -0.10 + lift_a + air_lift, -0.24 - swing_a)
			_reef_unarmed_left_hand.rotation.x = deg_to_rad(14.0) + swing_a * 3.5 - (deg_to_rad(16.0) if not on_fl else 0.0)
		if is_instance_valid(_reef_unarmed_right_hand):
			_reef_unarmed_right_hand.position = Vector3(0.18, -0.10 + lift_a + air_lift, -0.24 + swing_a)
			_reef_unarmed_right_hand.rotation.x = deg_to_rad(14.0) - swing_a * 3.5 - (deg_to_rad(16.0) if not on_fl else 0.0)
	if draw_anim_timer > 0.0:
		var rem_r := clampf(draw_anim_timer / maxf(0.01, draw_anim_duration), 0.0, 1.0)
		var p := 1.0 - rem_r
		var ease_out := rem_r * rem_r
		if _reef_drawn_weapon_id == "ak47":
			# АК-47: плавный вынос из нижней стойки без задирания вверх за экран
			var up_w := 1.0 - smoothstep(0.25, 0.85, p)
			target_pos.y -= 0.09 * up_w
			target_pos.x += 0.03 * up_w
			target_pos.z += 0.04 * up_w
			target_rot.x += deg_to_rad(24.0) * up_w
			var rack_w := sin(clampf((p - 0.22) / 0.52, 0.0, 1.0) * PI)
			if is_instance_valid(_reef_draw_bolt_node):
				_reef_draw_bolt_node.position.z = -0.06 + rack_w * 0.075
			if is_instance_valid(_reef_draw_hand_node):
				_reef_draw_hand_node.position = Vector3(0.03, 0.02, -0.04 + rack_w * 0.085)
		elif _reef_drawn_weapon_id in ["mp5", "smg"]:
			# MP5: поворачивается на бок и боковая рука заряжает/передёргивает затвор
			var side_w := 1.0 - smoothstep(0.35, 0.85, p)
			target_pos.x += 0.05 * side_w
			target_rot.z += deg_to_rad(72.0) * side_w
			target_rot.y += deg_to_rad(16.0) * side_w
			var rack_m := sin(clampf((p - 0.20) / 0.52, 0.0, 1.0) * PI)
			if is_instance_valid(_reef_draw_bolt_node):
				_reef_draw_bolt_node.position.z = -0.05 - rack_m * 0.065
			if is_instance_valid(_reef_draw_hand_node):
				_reef_draw_hand_node.position = Vector3(0.05, 0.02, -0.03 - rack_m * 0.07)
		elif _reef_drawn_weapon_id == "thompson":
			# Томпсон: чёткое снятие с предохранителя при взятии в руку
			var safety_w := sin(clampf(p / 0.65, 0.0, 1.0) * PI)
			target_rot.x -= deg_to_rad(10.0) * safety_w
			target_rot.z -= deg_to_rad(14.0) * safety_w
			if is_instance_valid(_reef_draw_hand_node):
				_reef_draw_hand_node.position = Vector3(0.02, -0.02, -0.04) + Vector3(0.015, 0.015, 0.0) * safety_w
		elif _reef_drawn_weapon_id == "pistol":
			# Пистолет: передёргивание затвора при взятии в руку
			var slide_w := sin(clampf((p - 0.15) / 0.60, 0.0, 1.0) * PI)
			target_rot.z += deg_to_rad(18.0) * slide_w
			target_pos.z -= 0.03 * slide_w
			if is_instance_valid(_reef_draw_bolt_node):
				_reef_draw_bolt_node.position.z = -0.03 + slide_w * 0.055
			if is_instance_valid(_reef_draw_hand_node):
				_reef_draw_hand_node.position = Vector3(0.02, 0.02, -0.02 + slide_w * 0.06)
		elif _reef_drawn_weapon_id == "revolver":
			# Револьвер: крутит барабан и встряхивает его запястьем
			var spin_p := clampf(p / 0.65, 0.0, 1.0)
			var flick_w := sin(clampf((p - 0.45) / 0.45, 0.0, 1.0) * PI)
			target_rot.z += spin_p * TAU * 1.5
			target_pos.y -= 0.035 * flick_w
			target_rot.x += deg_to_rad(22.0) * flick_w
			if is_instance_valid(_reef_draw_bolt_node):
				_reef_draw_bolt_node.position = Vector3(0.0, -0.01, -0.03)
				_reef_draw_bolt_node.rotation.z = spin_p * TAU * 2.0
		else:
			target_pos.y -= 0.22 * ease_out; target_pos.x -= 0.07 * ease_out; target_pos.z += 0.10 * ease_out
			target_rot.x -= deg_to_rad(38.0) * ease_out; target_rot.z += deg_to_rad(18.0) * ease_out
	else:
		if is_instance_valid(_reef_draw_hand_node):
			_reef_draw_hand_node.queue_free(); _reef_draw_hand_node = null
		if is_instance_valid(_reef_draw_bolt_node):
			_reef_draw_bolt_node.queue_free(); _reef_draw_bolt_node = null
	if is_reloading:
		var r_prog = 1.0 - clampf(reload_timer / maxf(0.01, reload_duration), 0.0, 1.0); var dip = sin(r_prog * PI)
		target_pos.y -= 0.12 * dip; target_pos.x -= 0.05 * dip; target_rot.z -= deg_to_rad(28.0) * dip
		var lever_pull := sin(clampf((r_prog - 0.72) / 0.28, 0.0, 1.0) * PI)
		target_pos.z += 0.025 * lever_pull
		target_rot.x += deg_to_rad(9.0) * lever_pull
		if is_instance_valid(_reef_reload_bolt_node):
			if _reef_reload_weapon_id == "revolver":
				var swing_out := sin(clampf(r_prog / 0.75, 0.0, 1.0) * PI)
				_reef_reload_bolt_node.position = Vector3(0.035 * swing_out, -0.015 * swing_out, -0.06)
				_reef_reload_bolt_node.rotation.z = r_prog * TAU * 2.0
			else:
				_reef_reload_bolt_node.position.z = -0.05 + lever_pull * 0.075
		if is_instance_valid(_reef_reload_mag_node):
			if r_prog < 0.42:
				var drop_t: float = r_prog / 0.42
				_reef_reload_mag_node.position = Vector3(0.0, -0.09 - drop_t * 0.24, -0.05 + drop_t * 0.04)
				_reef_reload_mag_node.rotation.x = -drop_t * 0.55
			elif r_prog < 0.76:
				var ins_t: float = (r_prog - 0.42) / 0.34
				_reef_reload_mag_node.position = Vector3(0.0, lerpf(-0.30, -0.09, ins_t), -0.05)
				_reef_reload_mag_node.rotation.x = lerpf(-0.45, 0.0, ins_t)
			else:
				_reef_reload_mag_node.position = Vector3(0.0, -0.09, -0.05)
				_reef_reload_mag_node.rotation.x = 0.0
		if is_instance_valid(_reef_reload_hand_node):
			if r_prog < 0.72:
				var m_p: Vector3 = _reef_reload_mag_node.position if is_instance_valid(_reef_reload_mag_node) else Vector3(0.0, -0.14, -0.05)
				_reef_reload_hand_node.position = m_p + Vector3(0.02, -0.03, 0.01)
			else:
				_reef_reload_hand_node.position = Vector3(0.04, 0.03, -0.04 + lever_pull * 0.08)
		var held_rel: Dictionary = hotbar_items[active_hb_slot] if (active_hb_slot >= 0 and active_hb_slot < hotbar_items.size()) else {}
		if str(held_rel.get("id", "")) == "rpg" and is_instance_valid(_rpg_reload_rocket) and is_instance_valid(_rpg_reload_hand):
			# 4-фазная реалистичная перезарядка РПГ:
			# 1: Опускаем и поворачиваем трубу в удобный угол (0.00..0.24)
			# 2: Достаём новую ракету и подводим хвостом к дулу (0.24..0.52)
			# 3: Проталкиваем ракету в ствол до упора с лёгким поворотом (0.52..0.80)
			# 4: Щелчок фиксатора и возврат РПГ в боевую стойку (0.80..1.00)
			var tilt_w := 0.0
			if r_prog < 0.24:
				tilt_w = smoothstep(0.0, 0.24, r_prog)
			elif r_prog < 0.80:
				tilt_w = 1.0
			else:
				tilt_w = 1.0 - smoothstep(0.80, 1.0, r_prog)

			# Плавный наклон трубы РПГ для удобства заряжания
			target_pos.x -= 0.055 * tilt_w
			target_pos.y -= 0.095 * tilt_w
			target_pos.z += 0.035 * tilt_w
			target_rot.x += deg_to_rad(14.0) * tilt_w
			target_rot.y += deg_to_rad(22.0) * tilt_w
			target_rot.z -= deg_to_rad(24.0) * tilt_w

			var r_pos: Vector3 = Vector3(-0.26, -0.22, -0.44)
			var r_rot: Vector3 = Vector3(deg_to_rad(-18.0), deg_to_rad(12.0), 0.0)
			var h_off: Vector3 = Vector3(-0.02, -0.025, 0.14)

			if r_prog < 0.24:
				var t1: float = smoothstep(0.0, 0.24, r_prog)
				r_pos = Vector3(-0.34, -0.32, -0.36).lerp(Vector3(-0.18, -0.10, -0.82), t1)
				r_rot = Vector3(deg_to_rad(-28.0), deg_to_rad(18.0), 0.0).lerp(Vector3(deg_to_rad(-6.0), deg_to_rad(8.0), 0.0), t1)
			elif r_prog < 0.52:
				var t2: float = smoothstep(0.24, 0.52, r_prog)
				r_pos = Vector3(-0.18, -0.10, -0.82).lerp(Vector3(0.0, 0.015, -0.78), t2)
				r_rot = Vector3(deg_to_rad(-6.0), deg_to_rad(8.0), 0.0).lerp(Vector3.ZERO, t2)
			elif r_prog < 0.80:
				var t3: float = smoothstep(0.52, 0.80, r_prog)
				r_pos = Vector3(0.0, 0.015, -0.78).lerp(Vector3(0.0, 0.015, -0.44), t3)
				r_rot = Vector3(0.0, 0.0, t3 * deg_to_rad(90.0))
				h_off = Vector3(-0.015, -0.02, 0.16).lerp(Vector3(-0.015, -0.02, 0.06), t3)
			else:
				var t4: float = smoothstep(0.80, 1.0, r_prog)
				var lock_kick: float = sin(t4 * PI)
				target_pos.z += 0.032 * lock_kick
				target_rot.x += deg_to_rad(8.0) * lock_kick
				r_pos = Vector3(0.0, 0.015, -0.44 + lock_kick * 0.025)
				r_rot = Vector3(0.0, 0.0, deg_to_rad(90.0))
				h_off = Vector3(-0.015, -0.02, 0.06).lerp(Vector3(-0.20, -0.18, 0.18), t4)

			_rpg_reload_rocket.position = r_pos
			_rpg_reload_rocket.rotation = r_rot
			_rpg_reload_hand.position = r_pos + h_off
			_rpg_reload_hand.rotation = Vector3(deg_to_rad(12.0) * tilt_w, deg_to_rad(-16.0) * tilt_w, deg_to_rad(22.0) * tilt_w)
		elif is_instance_valid(_rpg_reload_rocket):
			_rpg_reload_rocket.queue_free(); _rpg_reload_rocket = null
			if is_instance_valid(_rpg_reload_hand):
				_rpg_reload_hand.queue_free(); _rpg_reload_hand = null
	else:
		if is_instance_valid(_rpg_reload_rocket):
			_rpg_reload_rocket.queue_free(); _rpg_reload_rocket = null
		if is_instance_valid(_rpg_reload_hand):
			_rpg_reload_hand.queue_free(); _rpg_reload_hand = null
		if is_instance_valid(_reef_reload_mag_node):
			_reef_reload_mag_node.queue_free(); _reef_reload_mag_node = null
		if is_instance_valid(_reef_reload_bolt_node):
			_reef_reload_bolt_node.queue_free(); _reef_reload_bolt_node = null
		if is_instance_valid(_reef_reload_hand_node):
			_reef_reload_hand_node.queue_free(); _reef_reload_hand_node = null
	if heal_anim_active:
		var h_prog = clampf(heal_anim_timer / heal_anim_duration, 0.0, 1.0)
		if heal_anim_type == "med":
			# Укол шприцем точно в руку: подвод -> укол -> ввод препарата -> отвод
			var inject_p := 0.0
			if h_prog < 0.35:
				inject_p = (h_prog / 0.35) * 0.75
			elif h_prog < 0.78:
				inject_p = 0.75 + ((h_prog - 0.35) / 0.43) * 0.25
			else:
				inject_p = maxf(0.0, 1.0 - ((h_prog - 0.78) / 0.22))
			target_pos = HAND_BASE_POS.lerp(Vector3(0.05, -0.11, -0.26), inject_p)
			target_rot.x = deg_to_rad(12.0) * inject_p
			if is_instance_valid(_heal_syringe_node):
				var poke_z := lerpf(-0.14, -0.25, clampf((h_prog - 0.25) / 0.30, 0.0, 1.0))
				_heal_syringe_node.position = Vector3(-0.08, -0.06, poke_z)
				_heal_syringe_node.rotation = Vector3(0.18, -0.28, -0.15)
			if is_instance_valid(syringe_plunger):
				syringe_plunger.position.z = -0.14 * clampf((h_prog - 0.45) / 0.30, 0.0, 1.0)
		else:
			# Бинт аккуратно обматывает руку витками по мере прогресса
			var wrap_env := sin(h_prog * PI)
			target_pos = HAND_BASE_POS.lerp(Vector3(-0.02, -0.11, -0.26), wrap_env)
			target_pos.z += cos(h_prog * PI * 4.0) * 0.03 * wrap_env
			target_rot.z = h_prog * TAU * 1.5
			if is_instance_valid(_heal_bandage_wrap):
				var chs := _heal_bandage_wrap.get_children()
				for ci in range(chs.size()):
					var c_node := chs[ci] as Node3D
					if is_instance_valid(c_node):
						var seg_p := clampf((h_prog * float(chs.size()) - float(ci)) * 1.25, 0.0, 1.0)
						c_node.scale = Vector3.ONE * maxf(0.01, seg_p)
						c_node.rotation.z = seg_p * TAU
	target_pos.y = clampf(target_pos.y, -0.45, -0.08)
	hand_holder.position = hand_holder.position.lerp(target_pos, minf(1.0, delta * 20.0))
	hand_holder.rotation.x = lerp_angle(hand_holder.rotation.x, target_rot.x, minf(1.0, delta * 20.0))
	hand_holder.rotation.y = lerp_angle(hand_holder.rotation.y, target_rot.y, minf(1.0, delta * 20.0))
	_reef_tick_fx_nodes(delta)
	_reef_top_level_opt_step(delta)
	_reef_tick_craft_popup(delta)
	hand_holder.rotation.z = lerp_angle(hand_holder.rotation.z, target_rot.z, minf(1.0, delta * 20.0))

func _spawn_world_life() -> void:
	if _world_spawned: return
	_world_spawned = true
	_spawn_trees_and_ores()
	call_deferred("_spawn_grass_and_bushes")
	call_deferred("_spawn_island_bots")

func _spawn_island_bots() -> void:
	var bot_specs = [
		{ "name": "Разведчик", "pos": Vector2(118.0, 96.0), "hp": 80, "dmg": 6, "suit": Color(0.24, 0.34, 0.22), "armor": Color(0.20, 0.22, 0.25), "visor": Color(0.25, 0.92, 0.45) },
		{ "name": "Стрелок", "pos": Vector2(-96.0, 108.0), "hp": 110, "dmg": 10, "suit": Color(0.32, 0.28, 0.22), "armor": Color(0.18, 0.20, 0.24), "visor": Color(0.95, 0.58, 0.15) },
		{ "name": "Тяж Рейдер", "pos": Vector2(132.0, -104.0), "hp": 165, "dmg": 14, "suit": Color(0.18, 0.20, 0.24), "armor": Color(0.12, 0.13, 0.16), "visor": Color(1.0, 0.22, 0.18) },
		{ "name": "Учёный РТ", "pos": Vector2(-114.0, -96.0), "hp": 130, "dmg": 12, "suit": Color(0.82, 0.80, 0.28), "armor": Color(0.22, 0.24, 0.28), "visor": Color(1.0, 0.30, 0.20) },
		{ "name": "Охотник", "pos": Vector2(-128.0, 88.0), "hp": 100, "dmg": 9, "suit": Color(0.28, 0.38, 0.28), "armor": Color(0.20, 0.24, 0.20), "visor": Color(0.92, 0.35, 0.22) },
		{ "name": "Мародёр Джунглей", "pos": Vector2(104.0, 116.0), "hp": 115, "dmg": 11, "suit": Color(0.16, 0.34, 0.14), "armor": Color(0.20, 0.22, 0.20), "visor": Color(1.0, 0.55, 0.12) },
		{ "name": "Следопыт Джунглей", "pos": Vector2(142.0, 64.0), "hp": 95, "dmg": 9, "suit": Color(0.19, 0.38, 0.16), "armor": Color(0.18, 0.20, 0.18), "visor": Color(0.35, 0.95, 0.45) },
		{ "name": "Страж Пустыни", "pos": Vector2(-108.0, 74.0), "hp": 125, "dmg": 12, "suit": Color(0.68, 0.54, 0.32), "armor": Color(0.24, 0.20, 0.16), "visor": Color(1.0, 0.35, 0.12) },
		{ "name": "Каратель Дюн", "pos": Vector2(-78.0, 134.0), "hp": 140, "dmg": 13, "suit": Color(0.58, 0.44, 0.26), "armor": Color(0.20, 0.18, 0.16), "visor": Color(1.0, 0.20, 0.15) },
		{ "name": "Снегоступ", "pos": Vector2(-136.0, -118.0), "hp": 135, "dmg": 12, "suit": Color(0.84, 0.88, 0.94), "armor": Color(0.22, 0.28, 0.36), "visor": Color(0.25, 0.85, 1.0) },
		{ "name": "Ледяной Дозор", "pos": Vector2(-156.0, -84.0), "hp": 150, "dmg": 14, "suit": Color(0.78, 0.85, 0.92), "armor": Color(0.18, 0.24, 0.32), "visor": Color(1.0, 0.28, 0.22) },
		{ "name": "Рейдер Дороги", "pos": Vector2(88.0, -124.0), "hp": 120, "dmg": 11, "suit": Color(0.28, 0.26, 0.24), "armor": Color(0.16, 0.16, 0.18), "visor": Color(1.0, 0.45, 0.10) },
		{ "name": "Охранник РТ", "pos": Vector2(-124.0, -64.0), "hp": 145, "dmg": 13, "suit": Color(0.76, 0.72, 0.24), "armor": Color(0.20, 0.22, 0.26), "visor": Color(1.0, 0.22, 0.18) },
		{ "name": "Снайпер Холмов", "pos": Vector2(46.0, -148.0), "hp": 105, "dmg": 15, "suit": Color(0.22, 0.28, 0.20), "armor": Color(0.18, 0.20, 0.22), "visor": Color(1.0, 0.18, 0.18) },
		{ "name": "Бандит Берега", "pos": Vector2(152.0, 24.0), "hp": 90, "dmg": 8, "suit": Color(0.36, 0.24, 0.20), "armor": Color(0.20, 0.20, 0.22), "visor": Color(0.95, 0.48, 0.15) },
		{ "name": "Штурмовик", "pos": Vector2(112.0, -76.0), "hp": 160, "dmg": 14, "suit": Color(0.16, 0.18, 0.22), "armor": Color(0.10, 0.12, 0.15), "visor": Color(1.0, 0.15, 0.15) },
		{ "name": "Джагернаут", "pos": Vector2(96.0, -108.0), "hp": 280, "dmg": 18, "suit": Color(0.15, 0.17, 0.20), "armor": Color(0.24, 0.27, 0.32), "visor": Color(1.0, 0.28, 0.12), "juggernaut": true },
		{ "name": "Тяж Джагернаут", "pos": Vector2(-94.0, -126.0), "hp": 320, "dmg": 20, "suit": Color(0.14, 0.15, 0.18), "armor": Color(0.26, 0.29, 0.34), "visor": Color(1.0, 0.18, 0.12), "juggernaut": true },
		{ "name": "Разведчик Севера", "pos": Vector2(-68.0, -146.0), "hp": 110, "dmg": 10, "suit": Color(0.72, 0.78, 0.85), "armor": Color(0.22, 0.26, 0.30), "visor": Color(0.30, 0.90, 1.0) },
		{ "name": "Бродяга", "pos": Vector2(-64.0, 122.0), "hp": 95, "dmg": 9, "suit": Color(0.30, 0.28, 0.25), "armor": Color(0.20, 0.20, 0.22), "visor": Color(0.90, 0.65, 0.20) }
	]
	var cap = CapsuleShape3D.new(); cap.radius = 0.45; cap.height = 1.85
	for sp in bot_specs:
		var b_body = CharacterBody3D.new()
		var raw_pos: Vector2 = sp["pos"]
		if raw_pos.distance_to(SAFE_ZONE_POS) < 85.0:
			var dir_from_safe: Vector2 = (raw_pos - SAFE_ZONE_POS) if raw_pos.distance_to(SAFE_ZONE_POS) > 0.01 else Vector2(1.0, 1.0)
			raw_pos = SAFE_ZONE_POS + dir_from_safe.normalized() * 115.0
		var bx = clampf(float(raw_pos.x), -175.0, 175.0)
		var bz = clampf(float(raw_pos.y), -175.0, 175.0)
		var by = maxf(0.4, get_terrain_height(bx, bz)) + 0.2
		b_body.position = Vector3(bx, by, bz)
		var bcol = CollisionShape3D.new(); bcol.shape = cap; bcol.position.y = 0.92; b_body.add_child(bcol)
		var rig = _build_character_rig(true, sp)
		if bool(sp.get("juggernaut", false)):
			rig["root"].scale = Vector3(1.18, 1.15, 1.18)
		b_body.add_child(rig["root"])
		var gun_mesh = MeshInstance3D.new(); var gm = BoxMesh.new(); gm.size = Vector3(0.06, 0.09, 0.44); gun_mesh.mesh = gm; gun_mesh.material_override = _shared_mats["gunmetal"]
		var bw_slot: Node3D = rig["weapon_slot"]; bw_slot.add_child(gun_mesh)
		b_body.set_meta("type", "player"); b_body.set_meta("bot_name", sp["name"]); b_body.set_meta("hp", sp["hp"]); b_body.set_meta("max_hp", sp["hp"]); b_body.set_meta("dmg", sp["dmg"])
		b_body.set_meta("shoot_cd", randf_range(1.2, 2.4)); b_body.set_meta("patrol_angle", randf() * TAU); b_body.set_meta("home_pos", Vector3(bx, by, bz))
		b_body.set_meta("leg_l", rig["leg_l"]); b_body.set_meta("leg_r", rig["leg_r"])
		add_child(b_body); island_bots.append(b_body)

func _update_bots_and_turrets(delta: float) -> void:
	if not is_instance_valid(player_body) or is_dead: return
	var p_pos = player_body.global_position; var p_xz = Vector2(p_pos.x, p_pos.z); var player_in_safe = p_xz.distance_to(SAFE_ZONE_POS) <= SAFE_ZONE_RADIUS
	for b in island_bots:
		if not is_instance_valid(b): continue
		var b_pos = b.global_position; var b_xz = Vector2(b_pos.x, b_pos.z)
		if b_xz.distance_to(p_xz) > BOT_ACTIVE_DIST: continue
		if b_xz.distance_to(SAFE_ZONE_POS) <= SAFE_ZONE_RADIUS:
			b.velocity = (b_pos - Vector3(SAFE_ZONE_POS.x, b_pos.y, SAFE_ZONE_POS.y)).normalized() * 6.5; b.move_and_slide(); continue
		var to_p = p_pos - b_pos; var dist = Vector2(to_p.x, to_p.z).length(); var cd = float(b.get_meta("shoot_cd")) - delta; b.set_meta("shoot_cd", cd)
		var walk_swing = sin(Time.get_ticks_msec() * 0.008) * 0.45; var ll: Node3D = b.get_meta("leg_l"); var lr: Node3D = b.get_meta("leg_r")
		if dist < 44.0 and not player_in_safe:
			var target_yaw = atan2(-to_p.x, -to_p.z); b.rotation.y = lerp_angle(b.rotation.y, target_yaw, minf(1.0, delta * 7.5))
			var strafe_dir := 1.0 if (int(b.get_instance_id()) % 2 == 0) else -1.0
			var strafe_wave := sin(float(Time.get_ticks_msec()) * 0.0022 + float(b.get_instance_id() % 11)) * strafe_dir
			var fwd_move := -3.4 if dist > 13.5 else (1.4 if dist < 8.5 else 0.0)
			var side_move := strafe_wave * 2.4
			var move_x := sin(target_yaw) * fwd_move + cos(target_yaw) * side_move
			var move_z := cos(target_yaw) * fwd_move - sin(target_yaw) * side_move
			b.velocity = Vector3(move_x, -9.8, move_z)
			b.move_and_slide()
			if is_instance_valid(ll) and is_instance_valid(lr): ll.rotation.x = walk_swing; lr.rotation.x = -walk_swing
			if cd <= 0.0:
				var is_heavy := int(b.get_meta("max_hp", 100)) >= 220
				b.set_meta("shoot_cd", randf_range(1.05, 1.75) if is_heavy else randf_range(1.35, 2.35))
				_bot_fire_at_player(b, dist)
		else:
			var ang = float(b.get_meta("patrol_angle")) + delta * 0.42; b.set_meta("patrol_angle", ang)
			var home: Vector3 = b.get_meta("home_pos"); var goal = home + Vector3(cos(ang) * 8.0, 0.0, sin(ang) * 8.0); var d_goal = goal - b_pos
			if Vector2(d_goal.x, d_goal.z).length() > 0.5:
				var yaw = atan2(-d_goal.x, -d_goal.z); b.rotation.y = lerp_angle(b.rotation.y, yaw, minf(1.0, delta * 4.0))
				b.velocity = Vector3(sin(yaw) * -2.2, -9.8, cos(yaw) * -2.2); b.move_and_slide()
				if is_instance_valid(ll) and is_instance_valid(lr): ll.rotation.x = walk_swing * 0.7; lr.rotation.x = -walk_swing * 0.7
		var gy = get_terrain_height(b.position.x, b.position.z)
		if b.position.y < gy: b.position.y = gy

func _bot_fire_at_player(bot: CharacterBody3D, dist: float) -> void:
	var hit_prob = clampf(0.45 - dist * 0.008, 0.10, 0.45)
	_play_event_sfx("bot_shot", 0.18, 260.0, 75.0, 0.85, 0.32, 0.92, 1.08)
	if randf() <= hit_prob:
		var base_d = int(bot.get_meta("dmg", 8)); var dmg = randi_range(max(4, base_d - 2), base_d + 3)
		var absorbed = dmg * (1.0 - clampf(armor_val / 150.0, 0.0, 0.6))
		hp_val = maxf(0.0, hp_val - absorbed); armor_val = maxf(0.0, armor_val - dmg * 0.25)
		_sync_vitals_ui(); _play_event_sfx("player_hurt", 0.14, 150.0, 65.0, 0.45, 0.35, 0.9, 1.1)
		if hp_val <= 0.0: _trigger_player_death(str(bot.get_meta("bot_name")))

func _trigger_player_death(reason: String) -> void:
	is_dead = true; is_firing_held = false; hunger_val = maxf(40.0, hunger_val - 25.0); water_val = maxf(40.0, water_val - 25.0)
	if is_instance_valid(player_body):
		custom_bag_pos = player_body.global_position; has_custom_bag = true
		_spawn_loot_container(custom_bag_pos, "Рюкзак", [{ "id": "scrap", "name": "Скрап", "type": "res", "count": 30 }, { "id": "wood", "name": "Дерево", "type": "res", "count": 100 }])
	_v18_open_death_screen(reason, custom_bag_pos if has_custom_bag else Vector3(SAFE_ZONE_POS.x, 1.0, SAFE_ZONE_POS.y))

func _respawn_player(to_bag: bool) -> void:
	if to_bag:
		if not _v47_has_placed_bag:
			if is_instance_valid(action_feed_lbl): action_feed_lbl.text = "Сначала установи спальник!"
			return
		if _v47_bag_cd_timer > 0.0:
			if is_instance_valid(action_feed_lbl): action_feed_lbl.text = "Спальник на КД: %ds" % int(ceil(_v47_bag_cd_timer))
			return
	is_dead = false; hp_val = 100.0; armor_val = 40.0; hunger_val = maxf(120.0, hunger_val); water_val = maxf(120.0, water_val)
	_sync_vitals_ui()
	if is_instance_valid(death_panel): death_panel.visible = false
	var target_p: Vector3
	if to_bag and _v47_has_placed_bag:
		target_p = _v47_placed_bag_pos + Vector3(0.0, 1.15, 0.0)
		_v47_bag_cd_timer = 45.0
		_v47_refresh_bag_respawn_btn()
	else:
		target_p = Vector3(SAFE_ZONE_POS.x - 2.0, 2.0, SAFE_ZONE_POS.y + 4.0)
		target_p.y = get_terrain_height(target_p.x, target_p.z) + 1.2
	if is_instance_valid(player_body): player_body.position = target_p

func _make_grass_blade_mesh(mat: Material) -> ArrayMesh:
	var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blades = [
		[Vector3(-0.18, 0.0, 0.0), Vector3(0.18, 0.0, 0.0), Vector3(0.10, 0.85, 0.14)],
		[Vector3(-0.06, 0.0, -0.18), Vector3(0.06, 0.0, 0.18), Vector3(-0.12, 0.78, 0.12)],
		[Vector3(-0.14, 0.0, -0.10), Vector3(0.14, 0.0, 0.10), Vector3(0.14, 0.66, -0.10)],
		[Vector3(-0.10, 0.0, 0.14), Vector3(0.10, 0.0, -0.14), Vector3(-0.15, 0.72, -0.12)]
	]
	for b in blades:
		st.set_color(Color(0.14, 0.32, 0.10)); st.add_vertex(b[0]); st.set_color(Color(0.14, 0.32, 0.10)); st.add_vertex(b[1]); st.set_color(Color(0.52, 0.74, 0.25)); st.add_vertex(b[2])
	st.generate_normals(); var m = st.commit(); m.surface_set_material(0, mat); return m

func _create_interactive_grass_material() -> ShaderMaterial:
	var sh = Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform vec3 player_pos = vec3(0.0, -100.0, 0.0);
uniform float bend_radius = 2.2;
uniform float bend_strength = 0.85;
void vertex() {
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float height_mask = clamp(VERTEX.y / 0.85, 0.0, 1.0);
	VERTEX.x += sin(TIME * 2.3 + world_pos.x * 0.45 + world_pos.z * 0.35) * 0.09 * height_mask;
	vec2 diff = world_pos.xz - player_pos.xz;
	float dist = length(diff);
	if (dist < bend_radius && abs(world_pos.y - player_pos.y) < 2.2) {
		float push = (1.0 - dist / bend_radius) * height_mask;
		vec2 dir = dist > 0.001 ? normalize(diff) : vec2(1.0, 0.0);
		VERTEX.xz += dir * push * bend_strength;
		VERTEX.y -= push * 0.45;
	}
}
void fragment() { ALBEDO = COLOR.rgb; ROUGHNESS = 0.90; }
"""
	var sm = ShaderMaterial.new(); sm.shader = sh; return sm

func _spawn_grass_and_bushes() -> void:
	_grass_shader_mat = _create_interactive_grass_material()
	var grass_mm = MultiMesh.new(); grass_mm.transform_format = MultiMesh.TRANSFORM_3D; grass_mm.instance_count = 9000; grass_mm.mesh = _make_grass_blade_mesh(_grass_shader_mat)
	var idx = 0
	for i in range(32000):
		if idx >= 9000: break
		var x = randf_range(-225.0, 225.0); var z = randf_range(-225.0, 225.0); var h = get_terrain_height(x, z)
		if h > 0.5 and h < 13.0 and not is_on_rust_road(x, z):
			var b_g = noise_biome.get_noise_2d(x, z)
			var is_jungle = (b_g > -0.04 and b_g <= 0.22 and h < 10.5)
			var sc_xz = randf_range(1.15, 2.25) if is_jungle else randf_range(0.9, 1.7)
			var sc_y = randf_range(1.85, 3.25) if is_jungle else randf_range(0.95, 1.8)
			var t = Transform3D().rotated(Vector3.UP, randf() * TAU).scaled(Vector3(sc_xz, sc_y, sc_xz)); t.origin = Vector3(x, h + 0.01, z)
			grass_mm.set_instance_transform(idx, t); idx += 1
	grass_mm.visible_instance_count = idx
	var g_inst = MultiMeshInstance3D.new(); g_inst.multimesh = grass_mm; g_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g_inst.visibility_range_end = 42.0; g_inst.visibility_range_end_margin = 8.0; add_child(g_inst)

	# Кусты, подлесок и папоротники (MultiMesh)
	var bush_mat = StandardMaterial3D.new(); bush_mat.albedo_color = Color(0.15, 0.37, 0.12); bush_mat.roughness = 0.82
	var fern_mat = StandardMaterial3D.new(); fern_mat.albedo_color = Color(0.21, 0.50, 0.15); fern_mat.roughness = 0.78

	var bush_mesh = SphereMesh.new(); bush_mesh.radius = 0.72; bush_mesh.height = 0.80; bush_mesh.radial_segments = 8; bush_mesh.rings = 5
	var bush_mm = MultiMesh.new(); bush_mm.transform_format = MultiMesh.TRANSFORM_3D; bush_mm.instance_count = 2200; bush_mm.mesh = bush_mesh
	var b_idx = 0
	for i in range(9500):
		if b_idx >= 2200: break
		var bx = randf_range(-210.0, 210.0); var bz = randf_range(-210.0, 210.0); var bh = get_terrain_height(bx, bz)
		if bh > 0.8 and bh < 11.0 and not is_on_rust_road(bx, bz):
			var b_sc = randf_range(0.65, 1.85)
			var bt = Transform3D().rotated(Vector3.UP, randf() * TAU).scaled(Vector3(b_sc * 1.2, b_sc * 0.82, b_sc * 1.2))
			bt.origin = Vector3(bx, bh + 0.25 * b_sc, bz)
			bush_mm.set_instance_transform(b_idx, bt); b_idx += 1
	bush_mm.visible_instance_count = b_idx
	var bush_inst = MultiMeshInstance3D.new(); bush_inst.multimesh = bush_mm; bush_inst.material_override = bush_mat; bush_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; bush_inst.visibility_range_end = 52.0; bush_inst.visibility_range_end_margin = 8.0; add_child(bush_inst)

	# Папоротники (густые веера вай по лесу, берегам и джунглям)
	var fern_mesh = CylinderMesh.new(); fern_mesh.top_radius = 0.025; fern_mesh.bottom_radius = 0.18; fern_mesh.height = 1.25; fern_mesh.radial_segments = 6
	var fern_mm = MultiMesh.new(); fern_mm.transform_format = MultiMesh.TRANSFORM_3D; fern_mm.instance_count = 1400; fern_mm.mesh = fern_mesh
	var f_idx = 0
	for i in range(6500):
		if f_idx >= 1400: break
		var fx = randf_range(-205.0, 205.0); var fz = randf_range(-205.0, 205.0); var fh = get_terrain_height(fx, fz)
		if fh > 0.7 and fh < 10.5 and not is_on_rust_road(fx, fz) and noise_biome.get_noise_2d(fx, fz) > -0.18:
			var f_sc = randf_range(0.75, 1.55)
			var ft = Transform3D().rotated(Vector3.UP, randf() * TAU).rotated(Vector3.RIGHT, randf_range(0.50, 1.05)).scaled(Vector3.ONE * f_sc)
			ft.origin = Vector3(fx, fh + 0.28 * f_sc, fz)
			fern_mm.set_instance_transform(f_idx, ft); f_idx += 1
	fern_mm.visible_instance_count = f_idx
	var fern_inst = MultiMeshInstance3D.new(); fern_inst.multimesh = fern_mm; fern_inst.material_override = fern_mat; fern_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fern_inst.visibility_range_end = 48.0; fern_inst.visibility_range_end_margin = 8.0; add_child(fern_inst)

func _spawn_trees_and_ores() -> void:
	world_nodes.clear()
	var pine_mat = StandardMaterial3D.new(); pine_mat.albedo_color = Color(0.13, 0.34, 0.12); pine_mat.roughness = 0.84
	var pine_tip_mat = StandardMaterial3D.new(); pine_tip_mat.albedo_color = Color(0.21, 0.46, 0.17); pine_tip_mat.roughness = 0.82
	var snow_pine_mat = StandardMaterial3D.new(); snow_pine_mat.albedo_color = Color(0.84, 0.90, 0.96); snow_pine_mat.roughness = 0.76

	var birch_bark_mat = StandardMaterial3D.new(); birch_bark_mat.albedo_color = Color(0.92, 0.93, 0.95); birch_bark_mat.roughness = 0.72
	var birch_scar_mat = StandardMaterial3D.new(); birch_scar_mat.albedo_color = Color(0.14, 0.14, 0.16); birch_scar_mat.roughness = 0.88
	var birch_leaf_mat = StandardMaterial3D.new(); birch_leaf_mat.albedo_color = Color(0.32, 0.62, 0.20); birch_leaf_mat.roughness = 0.78
	var birch_leaf_hi_mat = StandardMaterial3D.new(); birch_leaf_hi_mat.albedo_color = Color(0.45, 0.72, 0.24); birch_leaf_hi_mat.roughness = 0.75

	var oak_trunk_mat = StandardMaterial3D.new(); oak_trunk_mat.albedo_color = Color(0.28, 0.18, 0.11); oak_trunk_mat.roughness = 0.88
	var oak_leaf_mat = StandardMaterial3D.new(); oak_leaf_mat.albedo_color = Color(0.18, 0.42, 0.14); oak_leaf_mat.roughness = 0.82
	var oak_leaf_hi_mat = StandardMaterial3D.new(); oak_leaf_hi_mat.albedo_color = Color(0.28, 0.54, 0.18); oak_leaf_hi_mat.roughness = 0.78

	var cyl = CylinderMesh.new(); cyl.top_radius = 0.16; cyl.bottom_radius = 0.46; cyl.height = 7.2; cyl.radial_segments = 8
	var birch_trunk_m = CylinderMesh.new(); birch_trunk_m.top_radius = 0.11; birch_trunk_m.bottom_radius = 0.24; birch_trunk_m.height = 6.8; birch_trunk_m.radial_segments = 7
	var birch_scar_m = BoxMesh.new(); birch_scar_m.size = Vector3(0.26, 0.14, 0.06)
	var oak_trunk_m = CylinderMesh.new(); oak_trunk_m.top_radius = 0.24; oak_trunk_m.bottom_radius = 0.54; oak_trunk_m.height = 5.2; oak_trunk_m.radial_segments = 8

	var trunk_col = CylinderShape3D.new(); trunk_col.radius = 0.44; trunk_col.height = 7.2
	var cones: Array = []
	for tier in range(4):
		var cone = CylinderMesh.new(); cone.top_radius = 0.04; cone.bottom_radius = 2.85 - tier * 0.52; cone.height = 2.9 - tier * 0.35; cone.radial_segments = 8; cones.append(cone)

	var foliage_puff_m = SphereMesh.new(); foliage_puff_m.radius = 1.45; foliage_puff_m.height = 2.15; foliage_puff_m.radial_segments = 8; foliage_puff_m.rings = 5
	var birch_puff_m = SphereMesh.new(); birch_puff_m.radius = 1.15; birch_puff_m.height = 1.75; birch_puff_m.radial_segments = 7; birch_puff_m.rings = 5

	var sph = SphereMesh.new(); sph.radius = 1.45; sph.height = 1.85; sph.radial_segments = 9; sph.rings = 5
	var chip_m = SphereMesh.new(); chip_m.radius = 0.52; chip_m.height = 0.65; chip_m.radial_segments = 7; chip_m.rings = 4
	var rshape = SphereShape3D.new(); rshape.radius = 1.45
	var bshape = CylinderShape3D.new(); bshape.radius = 0.36; bshape.height = 0.92
	var rfm = CylinderMesh.new(); rfm.top_radius = 0.44; rfm.bottom_radius = 0.72; rfm.height = 1.1; rfm.radial_segments = 7
	var bark_rib_m = BoxMesh.new(); bark_rib_m.size = Vector3(0.10, 2.4, 0.08)
	var br_m = CylinderMesh.new(); br_m.top_radius = 0.035; br_m.bottom_radius = 0.16; br_m.height = 1.65; br_m.radial_segments = 5

	for i in range(185):
		var angle = randf() * TAU; var rad = randf_range(12.0, 130.0); var x = SAFE_ZONE_POS.x + cos(angle) * rad; var z = SAFE_ZONE_POS.y + sin(angle) * rad; var h = get_terrain_height(x, z)
		if h < 1.0 or is_on_rust_road(x, z): continue
		var roll_kind = i % 6
		if roll_kind == 0 or roll_kind == 1:
			var ore_kind = "stone" if roll_kind == 0 else ("metal_ore" if i % 2 == 0 else "sulfur_ore")
			var ore_mat = _shared_mats["stone"] if ore_kind == "stone" else (_shared_mats["metal_ore"] if ore_kind == "metal_ore" else _shared_mats["sulfur_ore"])
			var rock = StaticBody3D.new(); var rmi = MeshInstance3D.new(); rmi.mesh = sph; rmi.material_override = ore_mat; rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; rock.add_child(rmi)
			# Мелкие каменные выступы и сколы вокруг породы
			for c_i in range(3):
				var c_ang := float(c_i) * 2.09 + float(i % 5) * 0.3
				var c_mi = MeshInstance3D.new(); c_mi.mesh = chip_m
				c_mi.position = Vector3(cos(c_ang) * 0.92, -0.25, sin(c_ang) * 0.92)
				c_mi.scale = Vector3(1.1, 0.72, 0.95)
				c_mi.rotation = Vector3(0.25 * cos(c_ang), -c_ang, 0.25 * sin(c_ang))
				c_mi.material_override = ore_mat
				c_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				rock.add_child(c_mi)
			var rcol = CollisionShape3D.new(); rcol.shape = rshape; rock.add_child(rcol)
			var sc = randf_range(0.85, 1.35); rock.scale = Vector3.ONE * sc; rock.position = Vector3(x, h + 0.45 * sc, z)
			rock.set_meta("type", ore_kind); rock.set_meta("hp", 110); add_child(rock); world_nodes.append(rock)
		elif roll_kind == 2:
			var brl = StaticBody3D.new(); brl.add_child(_build_detailed_barrel(i % 4 == 2))
			var bcol = CollisionShape3D.new(); bcol.shape = bshape; bcol.position.y = 0.46; brl.add_child(bcol)
			brl.position = Vector3(x, h, z); brl.set_meta("type", "barrel"); brl.set_meta("hp", 60)
			add_child(brl); world_nodes.append(brl)
		else:
			var tree = StaticBody3D.new()
			var b_val = noise_biome.get_noise_2d(x, z)
			var is_snow = (h > 10.5 or b_val > 0.22)
			var tree_variant := i % 3

			if is_snow or tree_variant == 0:
				# Вид 1: Ярусная хвойная ель / сосна с деталями ствола и ветками-лапами
				var trunk = MeshInstance3D.new(); trunk.mesh = cyl; trunk.position.y = 3.6; trunk.material_override = _shared_mats["wood"]; trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tree.add_child(trunk)
				var root_flare = MeshInstance3D.new(); root_flare.mesh = rfm; root_flare.position.y = 0.55; root_flare.material_override = _shared_mats["wood"]; root_flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tree.add_child(root_flare)
				for rk_i in range(4):
					var rk_ang := float(rk_i) * (TAU * 0.25) + 0.2
					var rk_b = MeshInstance3D.new(); rk_b.mesh = br_m
					rk_b.scale = Vector3(1.15, 0.55, 1.15)
					rk_b.position = Vector3(cos(rk_ang) * 0.42, 0.24, sin(rk_ang) * 0.42)
					rk_b.rotation = Vector3(sin(rk_ang) * 1.18, -rk_ang, -cos(rk_ang) * 1.18)
					rk_b.material_override = _shared_mats["wood"]
					rk_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					tree.add_child(rk_b)
				for rib_i in range(4):
					var rib_ang := float(rib_i) * (TAU * 0.25) + 0.5
					var rib_mi = MeshInstance3D.new(); rib_mi.mesh = bark_rib_m
					rib_mi.position = Vector3(cos(rib_ang) * 0.26, 2.1, sin(rib_ang) * 0.26)
					rib_mi.rotation.y = -rib_ang
					rib_mi.material_override = _shared_mats["wood"]
					rib_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					tree.add_child(rib_mi)
				for tier in range(4):
					var crown = MeshInstance3D.new(); crown.mesh = cones[tier]; crown.position.y = 3.4 + tier * 1.25; crown.rotation.y = tier * 0.65
					crown.material_override = snow_pine_mat if is_snow else (pine_tip_mat if tier == 3 else pine_mat)
					crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					tree.add_child(crown)
					for br_i in range(4):
						var br = MeshInstance3D.new(); br.mesh = br_m
						var ang_b = tier * 0.65 + float(br_i) * (TAU * 0.25)
						var rad_b = (1.12 - tier * 0.14)
						br.position = Vector3(cos(ang_b) * rad_b, 3.05 + tier * 1.25, sin(ang_b) * rad_b)
						br.rotation = Vector3(sin(ang_b) * 0.98, -ang_b, -cos(ang_b) * 0.98)
						br.material_override = snow_pine_mat if is_snow else pine_mat
						br.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						tree.add_child(br)
			elif tree_variant == 1:
				# Вид 2: Светлоствольная берёза с ветками, штрихами коры и пышной листвой
				var b_trunk = MeshInstance3D.new(); b_trunk.mesh = birch_trunk_m; b_trunk.position.y = 3.4; b_trunk.material_override = birch_bark_mat; b_trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tree.add_child(b_trunk)
				for sc_i in range(6):
					var scar = MeshInstance3D.new(); scar.mesh = birch_scar_m
					var s_ang = float(sc_i) * 1.15 + float(i % 3) * 0.4
					var s_y = 0.95 + float(sc_i) * 0.85
					scar.position = Vector3(cos(s_ang) * 0.15, s_y, sin(s_ang) * 0.15)
					scar.rotation.y = -s_ang + PI * 0.5
					scar.material_override = birch_scar_mat
					scar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					tree.add_child(scar)
				for b_br_i in range(4):
					var b_ang := float(b_br_i) * 1.57 + 0.3
					var b_limb = MeshInstance3D.new(); b_limb.mesh = br_m
					b_limb.scale = Vector3(0.68, 0.75, 0.68)
					b_limb.position = Vector3(cos(b_ang) * 0.45, 4.4 + float(b_br_i % 2) * 0.65, sin(b_ang) * 0.45)
					b_limb.rotation = Vector3(sin(b_ang) * 0.65, -b_ang, -cos(b_ang) * 0.65)
					b_limb.material_override = birch_bark_mat
					b_limb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					tree.add_child(b_limb)
				var b_offsets := [
					Vector3(0.0, 6.6, 0.0),
					Vector3(0.95, 5.7, 0.55),
					Vector3(-0.90, 5.9, -0.50),
					Vector3(0.35, 7.3, -0.75)
				]
				for p_i in range(b_offsets.size()):
					var puff = MeshInstance3D.new(); puff.mesh = birch_puff_m
					puff.position = b_offsets[p_i]
					puff.scale = Vector3.ONE * (1.12 if p_i == 0 else 0.88)
					puff.material_override = birch_leaf_hi_mat if (p_i % 2 == 0) else birch_leaf_mat
					puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					tree.add_child(puff)
			else:
				# Вид 3: Ширококронное лиственное дерево (дуб/клён) с ветками, рёбрами ствола и кроной
				var o_trunk = MeshInstance3D.new(); o_trunk.mesh = oak_trunk_m; o_trunk.position.y = 2.6; o_trunk.material_override = oak_trunk_mat; o_trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tree.add_child(o_trunk)
				var o_flare = MeshInstance3D.new(); o_flare.mesh = rfm; o_flare.position.y = 0.52; o_flare.material_override = oak_trunk_mat; o_flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tree.add_child(o_flare)
				for o_br_i in range(4):
					var o_ang := float(o_br_i) * (TAU * 0.25) + 0.45
					var o_limb = MeshInstance3D.new(); o_limb.mesh = br_m
					o_limb.scale = Vector3(1.05, 0.88, 1.05)
					o_limb.position = Vector3(cos(o_ang) * 0.68, 4.1 + float(o_br_i % 2) * 0.45, sin(o_ang) * 0.68)
					o_limb.rotation = Vector3(sin(o_ang) * 0.72, -o_ang, -cos(o_ang) * 0.72)
					o_limb.material_override = oak_trunk_mat
					o_limb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					tree.add_child(o_limb)
				var o_offsets := [
					Vector3(0.0, 5.8, 0.0),
					Vector3(1.25, 4.9, 0.45),
					Vector3(-1.20, 5.0, -0.45),
					Vector3(0.0, 5.2, 1.15),
					Vector3(0.15, 6.7, -0.20)
				]
				for op_i in range(o_offsets.size()):
					var o_puff = MeshInstance3D.new(); o_puff.mesh = foliage_puff_m
					o_puff.position = o_offsets[op_i]
					o_puff.scale = Vector3.ONE * (1.22 if op_i == 0 else 0.92)
					o_puff.material_override = oak_leaf_hi_mat if (op_i == 4 or op_i == 1) else oak_leaf_mat
					o_puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					tree.add_child(o_puff)

			var tcol = CollisionShape3D.new(); tcol.shape = trunk_col; tcol.position.y = 3.6; tree.add_child(tcol)
			tree.position = Vector3(x, h, z); tree.set_meta("type", "wood"); tree.set_meta("hp", 100); add_child(tree); world_nodes.append(tree)


func _init_fps_and_hud() -> void:
	player_body = CharacterBody3D.new()
	player_body.position = Vector3(SAFE_ZONE_POS.x - 3.0, maxf(0.6, get_terrain_height(SAFE_ZONE_POS.x - 3.0, SAFE_ZONE_POS.y + 5.0)) + 1.2, SAFE_ZONE_POS.y + 5.0)
	var pcol = CollisionShape3D.new(); var cap = CapsuleShape3D.new(); cap.radius = 0.42; cap.height = 1.78; pcol.shape = cap; pcol.position.y = 0.9; player_body.add_child(pcol)
	head_pivot = Node3D.new(); head_pivot.position = Vector3(0.0, 1.62, 0.0); player_body.add_child(head_pivot)
	fps_cam = Camera3D.new(); fps_cam.fov = 74.0; fps_cam.far = 260.0; head_pivot.add_child(fps_cam)
	aim_ray = RayCast3D.new(); aim_ray.target_position = Vector3(0.0, 0.0, -75.0); aim_ray.enabled = true; fps_cam.add_child(aim_ray)
	hand_holder = Node3D.new(); hand_holder.position = HAND_BASE_POS; fps_cam.add_child(hand_holder)
	muzzle_light = OmniLight3D.new(); muzzle_light.position = Vector3(0.0, 0.04, -0.68); muzzle_light.light_color = Color(1.0, 0.74, 0.30); muzzle_light.light_energy = 0.0; muzzle_light.omni_range = 6.5; hand_holder.add_child(muzzle_light)
	add_child(player_body)

	mat_ghost_ok = StandardMaterial3D.new(); mat_ghost_ok.albedo_color = Color(0.22, 0.88, 0.42, 0.32); mat_ghost_ok.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_ghost_bad = StandardMaterial3D.new(); mat_ghost_bad.albedo_color = Color(0.92, 0.22, 0.18, 0.35); mat_ghost_bad.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_node = Node3D.new(); var gmi = MeshInstance3D.new(); gmi.mesh = BoxMesh.new(); gmi.material_override = mat_ghost_ok; ghost_node.add_child(gmi); ghost_node.visible = false; add_child(ghost_node)

	hotbar_items = [bag_items[0], bag_items[1], bag_items[2], bag_items[3], bag_items[4], bag_items[5]]

	hud_layer = CanvasLayer.new(); add_child(hud_layer)
	if not is_instance_valid(hud_root):
		hud_root = Control.new()
		hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
		hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(hud_root)
	_ensure_reef_minimap_ui()

	compass_lbl = Label.new(); compass_lbl.position = Vector2(180, 8); compass_lbl.add_theme_font_size_override("font_size", 12); compass_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.65)); hud_root.add_child(compass_lbl)
	zone_banner_lbl = Label.new(); zone_banner_lbl.position = Vector2(180, 24); zone_banner_lbl.add_theme_font_size_override("font_size", 11); zone_banner_lbl.add_theme_color_override("font_color", Color(0.45, 0.95, 0.65)); hud_root.add_child(zone_banner_lbl)

	var cross = Label.new(); cross.text = "+"; cross.add_theme_font_size_override("font_size", 20); cross.set_anchors_preset(Control.PRESET_CENTER); cross.position = Vector2(-5, -13); hud_root.add_child(cross)

	hitmarker_lbl = Label.new(); hitmarker_lbl.text = "✖"; hitmarker_lbl.add_theme_font_size_override("font_size", 24); hitmarker_lbl.set_anchors_preset(Control.PRESET_CENTER); hitmarker_lbl.position = Vector2(-9, -15); hitmarker_lbl.visible = false; hud_root.add_child(hitmarker_lbl)

	# Уведомление о добыче вынесено под статус/компасс (вверх), чтобы не загораживать центр экрана
	harvest_popup_lbl = Label.new(); harvest_popup_lbl.position = Vector2(14, 42); harvest_popup_lbl.visible = false; harvest_popup_lbl.add_theme_font_size_override("font_size", 14); harvest_popup_lbl.add_theme_color_override("font_color", Color(0.55, 1.0, 0.45)); hud_root.add_child(harvest_popup_lbl)

	status_lbl = Label.new(); status_lbl.position = Vector2(14, 8); status_lbl.add_theme_font_size_override("font_size", 12); hud_root.add_child(status_lbl)
	action_feed_lbl = Label.new(); action_feed_lbl.position = Vector2(14, 24); action_feed_lbl.add_theme_font_size_override("font_size", 12); action_feed_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45)); hud_root.add_child(action_feed_lbl)

	joy_bg_ui = Panel.new(); joy_bg_ui.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); joy_bg_ui.position = Vector2(24, -124); joy_bg_ui.size = Vector2(96, 96); joy_bg_ui.add_theme_stylebox_override("panel", _make_rust_box(Color(0.08, 0.09, 0.10, 0.48), Color(0.6, 0.6, 0.6, 0.45), 48)); hud_root.add_child(joy_bg_ui)
	joy_knob_ui = Panel.new(); joy_knob_ui.position = Vector2(30, 30); joy_knob_ui.size = Vector2(36, 36); joy_knob_ui.add_theme_stylebox_override("panel", _make_rust_box(Color(0.88, 0.88, 0.88, 0.72), Color(1, 1, 1, 0.85), 18)); joy_bg_ui.add_child(joy_knob_ui)

	var jump_btn = _make_icon_btn("jump", Vector2(0, 0), Vector2(46, 46)); jump_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); jump_btn.position = Vector2(-64, -246); jump_btn.pressed.connect(_trigger_jump); hud_root.add_child(jump_btn)
	var use_btn = _make_icon_btn("use", Vector2(0, 0), Vector2(46, 46)); use_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); use_btn.position = Vector2(-118, -246); use_btn.pressed.connect(_interact_world_object); hud_root.add_child(use_btn)
	var rel_btn = _make_icon_btn("reload", Vector2(0, 0), Vector2(46, 46)); rel_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); rel_btn.position = Vector2(-118, -192); rel_btn.pressed.connect(_start_reload); hud_root.add_child(rel_btn)
	var rot_btn = _make_icon_btn("rotate", Vector2(0, 0), Vector2(46, 46)); rot_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); rot_btn.position = Vector2(-118, -138); rot_btn.pressed.connect(func(): snap_side_idx = (snap_side_idx + 1) % 4); hud_root.add_child(rot_btn)

	var fire_btn = _make_icon_btn("fire", Vector2(0, 0), Vector2(74, 74), Color(0.78, 0.24, 0.14, 0.90), Color(1.0, 0.55, 0.35, 0.95), 37)
	fire_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); fire_btn.position = Vector2(-90, -186)
	fire_btn.button_down.connect(func(): is_firing_held = true; if fire_cooldown <= 0.0: _fire_or_build())
	fire_btn.button_up.connect(func(): is_firing_held = false); hud_root.add_child(fire_btn)

	var menu_btn = _make_icon_btn("menu", Vector2(0, 0), Vector2(38, 38)); menu_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT); menu_btn.position = Vector2(-246, 10); menu_btn.pressed.connect(_return_to_main_menu); hud_root.add_child(menu_btn)
	var craft_top_btn = _make_icon_btn("craft", Vector2(0, 0), Vector2(38, 38)); craft_top_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT); craft_top_btn.position = Vector2(-202, 10); craft_top_btn.pressed.connect(_toggle_craft_ui); hud_root.add_child(craft_top_btn)
	var map_btn = _make_icon_btn("map", Vector2(0, 0), Vector2(38, 38)); map_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT); map_btn.position = Vector2(-158, 10); map_btn.pressed.connect(_toggle_map_ui); hud_root.add_child(map_btn)
	var plan_btn := Button.new()
	plan_btn.text = "📐 PLAN"
	plan_btn.custom_minimum_size = Vector2(68, 38)
	plan_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	plan_btn.position = Vector2(-144, 10)
	plan_btn.add_theme_font_size_override("font_size", 11)
	plan_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.14, 0.24, 0.36, 0.94), Color(0.45, 0.72, 0.96, 0.9), 4))
	plan_btn.add_theme_stylebox_override("hover", _make_rust_box(Color(0.20, 0.34, 0.50, 0.96), Color(0.65, 0.85, 1.0, 1.0), 4))
	plan_btn.pressed.connect(_reef_use_building_plan)
	hud_root.add_child(plan_btn)
	var bag_btn = _make_icon_btn("bag", Vector2(0, 0), Vector2(38, 38)); bag_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT); bag_btn.position = Vector2(-70, 10); bag_btn.pressed.connect(_toggle_inventory_ui); hud_root.add_child(bag_btn)

	# Чёткий HUD: HP, Броня, Голод (FOOD), Жажда (H2O)
	var bars_box = Panel.new(); bars_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); bars_box.position = Vector2(-204, -92); bars_box.size = Vector2(190, 84)
	bars_box.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.08, 0.10, 0.92), Color(0.35, 0.38, 0.42, 0.8), 4)); hud_root.add_child(bars_box)
	_reef_craft_popup_lbl = Label.new()
	_reef_craft_popup_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_reef_craft_popup_lbl.position = Vector2(-204, -118)
	_reef_craft_popup_lbl.size = Vector2(190, 22)
	_reef_craft_popup_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reef_craft_popup_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_reef_craft_popup_lbl.visible = false
	_reef_craft_popup_lbl.add_theme_font_size_override("font_size", 12)
	_reef_craft_popup_lbl.add_theme_color_override("font_color", Color(0.98, 0.86, 0.36))
	_reef_craft_popup_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07))
	_reef_craft_popup_lbl.add_theme_constant_override("outline_size", 3)
	hud_root.add_child(_reef_craft_popup_lbl)

	hp_bar_ui = ProgressBar.new(); hp_bar_ui.position = Vector2(6, 5); hp_bar_ui.size = Vector2(178, 17); hp_bar_ui.max_value = 100.0; hp_bar_ui.value = hp_val; hp_bar_ui.show_percentage = false
	hp_bar_ui.add_theme_stylebox_override("fill", _make_rust_box(Color(0.30, 0.76, 0.24), Color(0, 0, 0, 0), 3)); bars_box.add_child(hp_bar_ui)
	hp_text_lbl = Label.new(); hp_text_lbl.position = Vector2(12, 4); hp_text_lbl.add_theme_font_size_override("font_size", 11); hp_text_lbl.add_theme_color_override("font_color", Color(1, 1, 1)); bars_box.add_child(hp_text_lbl)

	armor_bar_ui = ProgressBar.new(); armor_bar_ui.position = Vector2(6, 25); armor_bar_ui.size = Vector2(178, 15); armor_bar_ui.max_value = 100.0; armor_bar_ui.value = armor_val; armor_bar_ui.show_percentage = false
	armor_bar_ui.add_theme_stylebox_override("fill", _make_rust_box(Color(0.22, 0.56, 0.90), Color(0, 0, 0, 0), 3)); bars_box.add_child(armor_bar_ui)
	armor_text_lbl = Label.new(); armor_text_lbl.position = Vector2(12, 24); armor_text_lbl.add_theme_font_size_override("font_size", 10); armor_text_lbl.add_theme_color_override("font_color", Color(1, 1, 1)); bars_box.add_child(armor_text_lbl)

	hunger_bar_ui = ProgressBar.new(); hunger_bar_ui.position = Vector2(6, 44); hunger_bar_ui.size = Vector2(86, 16); hunger_bar_ui.max_value = 250.0; hunger_bar_ui.value = hunger_val; hunger_bar_ui.show_percentage = false
	hunger_bar_ui.add_theme_stylebox_override("fill", _make_rust_box(Color(0.90, 0.54, 0.16), Color(0, 0, 0, 0), 2)); bars_box.add_child(hunger_bar_ui)
	hunger_text_lbl = Label.new(); hunger_text_lbl.position = Vector2(10, 44); hunger_text_lbl.add_theme_font_size_override("font_size", 10); hunger_text_lbl.add_theme_color_override("font_color", Color(1, 1, 1)); bars_box.add_child(hunger_text_lbl)

	water_bar_ui = ProgressBar.new(); water_bar_ui.position = Vector2(98, 44); water_bar_ui.size = Vector2(86, 16); water_bar_ui.max_value = 250.0; water_bar_ui.value = water_val; water_bar_ui.show_percentage = false
	water_bar_ui.add_theme_stylebox_override("fill", _make_rust_box(Color(0.20, 0.72, 0.92), Color(0, 0, 0, 0), 2)); bars_box.add_child(water_bar_ui)
	water_text_lbl = Label.new(); water_text_lbl.position = Vector2(102, 44); water_text_lbl.add_theme_font_size_override("font_size", 10); water_text_lbl.add_theme_color_override("font_color", Color(1, 1, 1)); bars_box.add_child(water_text_lbl)

	var hb_bar = HBoxContainer.new(); hb_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); hb_bar.position = Vector2(-192, -62); hb_bar.size = Vector2(384, 54); hb_bar.add_theme_constant_override("separation", 4); hud_root.add_child(hb_bar)
	hb_buttons.clear()
	for i in range(6):
		var sbtn = Button.new(); sbtn.custom_minimum_size = Vector2(60, 50); sbtn.add_theme_font_size_override("font_size", 10)
		sbtn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.09, 0.10, 0.12, 0.90)))
		var slot_idx = i; sbtn.pressed.connect(func(): _select_slot(slot_idx)); hb_bar.add_child(sbtn); hb_buttons.append(sbtn)

	radial_menu = Control.new()
	radial_menu.set_anchors_preset(Control.PRESET_CENTER)
	radial_menu.position = Vector2(0, 0)
	radial_menu.size = Vector2(0, 0)
	radial_menu.visible = false
	hud_root.add_child(radial_menu)

	var ring_bg := Panel.new()
	ring_bg.position = Vector2(-196, -196)
	ring_bg.size = Vector2(392, 392)
	ring_bg.add_theme_stylebox_override("panel", _make_rust_box(Color(0.86, 0.84, 0.80, 0.96), Color(0.55, 0.52, 0.48, 0.85), 196))
	ring_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radial_menu.add_child(ring_bg)

	var inner_ring := Panel.new()
	inner_ring.position = Vector2(-104, -104)
	inner_ring.size = Vector2(208, 208)
	inner_ring.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.13, 0.16, 0.98), Color(0.32, 0.35, 0.40, 0.90), 104))
	inner_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radial_menu.add_child(inner_ring)

	var center_piece_lbl := Label.new()
	center_piece_lbl.name = "RadialCenterPieceLbl"
	center_piece_lbl.position = Vector2(-84, -46)
	center_piece_lbl.size = Vector2(168, 62)
	center_piece_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_piece_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	center_piece_lbl.add_theme_font_size_override("font_size", 15)
	center_piece_lbl.add_theme_color_override("font_color", Color(0.95, 0.95, 0.96))
	center_piece_lbl.text = "🧱\nСтена"
	radial_menu.add_child(center_piece_lbl)

	var center_cost_lbl := Label.new()
	center_cost_lbl.name = "RadialCenterCostLbl"
	center_cost_lbl.position = Vector2(-64, 22)
	center_cost_lbl.size = Vector2(128, 28)
	center_cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_cost_lbl.add_theme_font_size_override("font_size", 13)
	center_cost_lbl.add_theme_color_override("font_color", Color(0.96, 0.48, 0.24))
	center_cost_lbl.text = "🪵 4"
	radial_menu.add_child(center_cost_lbl)

	var tier_row = HBoxContainer.new()
	tier_row.position = Vector2(-156, -234)
	tier_row.size = Vector2(312, 30)
	tier_row.add_theme_constant_override("separation", 6)
	radial_menu.add_child(tier_row)
	tier_buttons_ui.clear()
	for ti in range(BUILD_TIERS.size()):
		var t_info = BUILD_TIERS[ti]; var tbtn = Button.new(); tbtn.custom_minimum_size = Vector2(74, 28); tbtn.text = str(t_info["name"]); tbtn.add_theme_font_size_override("font_size", 10)
		var tidx = ti; tbtn.pressed.connect(func(): build_tier_idx = tidx; _refresh_build_tier_ui()); tier_row.add_child(tbtn); tier_buttons_ui.append(tbtn)

	var b_cat_row = HBoxContainer.new()
	b_cat_row.position = Vector2(-164, 204)
	b_cat_row.size = Vector2(328, 30)
	b_cat_row.add_theme_constant_override("separation", 6)
	radial_menu.add_child(b_cat_row)
	var b_wheel_host := Control.new(); b_wheel_host.position = Vector2(0, 0); radial_menu.add_child(b_wheel_host)
	var build_cats = [
		{ "id": "floor", "title": "Пол" },
		{ "id": "roof", "title": "Крыши" },
		{ "id": "stairs", "title": "Лестницы" },
		{ "id": "interior", "title": "Интерьер" }
	]
	var b_cat_btns: Array = []
	for bci in range(build_cats.size()):
		var bc_info = build_cats[bci]
		var bc_btn = Button.new(); bc_btn.custom_minimum_size = Vector2(78, 28); bc_btn.text = str(bc_info["title"]); bc_btn.add_theme_font_size_override("font_size", 10)
		var cid_str = str(bc_info["id"])
		bc_btn.pressed.connect(func(): _v45_select_radial_cat(cid_str, b_wheel_host, b_cat_btns))
		b_cat_row.add_child(bc_btn); b_cat_btns.append(bc_btn)
	_v45_select_radial_cat("floor", b_wheel_host, b_cat_btns)

	var build_mode_badge := Button.new()
	build_mode_badge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	build_mode_badge.position = Vector2(-152, -108)
	build_mode_badge.size = Vector2(136, 46)
	build_mode_badge.text = "🧱 Стройка"
	build_mode_badge.add_theme_font_size_override("font_size", 13)
	build_mode_badge.add_theme_stylebox_override("normal", _make_rust_box(Color(0.68, 0.56, 0.34, 0.96), Color(0.92, 0.80, 0.52, 0.90), 8))
	build_mode_badge.pressed.connect(_toggle_build_radial)
	hud_root.add_child(build_mode_badge)

	skip_cutscene_btn = Button.new(); skip_cutscene_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT); skip_cutscene_btn.position = Vector2(-132, 12); skip_cutscene_btn.size = Vector2(116, 34); skip_cutscene_btn.text = "SKIP >>"; skip_cutscene_btn.visible = false
	skip_cutscene_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.78, 0.22, 0.12, 0.95), Color(1.0, 0.5, 0.3, 0.9), 4))
	skip_cutscene_btn.pressed.connect(_finish_join_cutscene); hud_root.add_child(skip_cutscene_btn)
	_v31_build_vehicle_hud()

	_refresh_build_tier_ui(); _build_rust_craft_ui(); _build_rust_inventory_ui(); _build_furnace_ui(); _build_container_ui(); _build_map_ui(); _build_death_ui(); _sync_vitals_ui(); _select_slot(0)
	_v11_init_extras()
	_reef_build_fps_settings_ui(hud_root)

func _refresh_build_tier_ui() -> void:
	for ti in range(tier_buttons_ui.size()):
		var b: Button = tier_buttons_ui[ti]; b.add_theme_stylebox_override("normal", _make_rust_box(Color(0.76, 0.28, 0.15, 0.95) if ti == build_tier_idx else Color(0.14, 0.16, 0.19, 0.92)))

var _reef_fav_recipe_ids: Array = ["ak47", "bandage"]
var _reef_fav_btn_ui: Button = null
var _reef_cat_btns_ui: Array = []
var _reef_craft_status_badge: Label = null

func _reef_is_fav_recipe(r: Dictionary) -> bool:
	var rid := str(r.get("id", ""))
	return rid != "" and _reef_fav_recipe_ids.has(rid)

func _reef_toggle_fav_recipe() -> void:
	if craft_selected_recipe.is_empty():
		return
	var rid := str(craft_selected_recipe.get("id", ""))
	if rid == "":
		return
	if _reef_fav_recipe_ids.has(rid):
		_reef_fav_recipe_ids.erase(rid)
	else:
		_reef_fav_recipe_ids.append(rid)
	_play_event_sfx("click", 0.07, 620.0, 880.0, 0.12, 0.30)
	_refresh_craft_ui()

func _build_rust_craft_ui() -> void:
	craft_panel = Panel.new(); craft_panel.set_anchors_preset(Control.PRESET_FULL_RECT); craft_panel.visible = false
	craft_panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.02, 0.03, 0.05, 0.90), Color(0, 0, 0, 0), 0)); hud_root.add_child(craft_panel)

	var main_win = Panel.new(); main_win.set_anchors_preset(Control.PRESET_CENTER); main_win.position = Vector2(-426, -196); main_win.size = Vector2(852, 392)
	main_win.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.08, 0.11, 0.98), Color(0.95, 0.44, 0.18, 0.95), 6)); craft_panel.add_child(main_win)

	var top_bar = Panel.new(); top_bar.position = Vector2(0, 0); top_bar.size = Vector2(852, 48)
	top_bar.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.13, 0.17, 0.99), Color(0.95, 0.44, 0.18, 0.70), 6)); main_win.add_child(top_bar)

	var hdr_lbl = Label.new(); hdr_lbl.text = "⚡ WORKBENCH & CRAFT"; hdr_lbl.position = Vector2(14, 12)
	hdr_lbl.add_theme_font_size_override("font_size", 15); hdr_lbl.add_theme_color_override("font_color", Color(1.0, 0.56, 0.24)); top_bar.add_child(hdr_lbl)

	_reef_cat_btns_ui.clear()
	var cats = [
		{ "id": "fav", "title": "★ FAVORITES" },
		{ "id": "weapons", "title": "WEAPONS" },
		{ "id": "meds", "title": "MEDS" },
		{ "id": "res", "title": "RESOURCES" },
		{ "id": "interior", "title": "INTERIOR" }
	]
	for ci in range(cats.size()):
		var c_info = cats[ci]; var c_btn = Button.new()
		c_btn.position = Vector2(218 + ci * 108, 8); c_btn.size = Vector2(102, 32); c_btn.text = c_info["title"]
		c_btn.add_theme_font_size_override("font_size", 10)
		var cid = str(c_info["id"])
		c_btn.pressed.connect(func(): craft_cat = cid; _select_first_recipe_in_cat(); _refresh_craft_ui())
		top_bar.add_child(c_btn)
		_reef_cat_btns_ui.append({ "id": cid, "btn": c_btn })

	var close_craft_btn = Button.new(); close_craft_btn.position = Vector2(780, 8); close_craft_btn.size = Vector2(58, 32); close_craft_btn.text = "✕"
	close_craft_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.32, 0.11, 0.11, 0.95), Color(0.95, 0.35, 0.30, 0.85), 4))
	close_craft_btn.pressed.connect(_toggle_craft_ui); top_bar.add_child(close_craft_btn)

	var left_card = Panel.new(); left_card.position = Vector2(12, 56); left_card.size = Vector2(492, 324)
	left_card.add_theme_stylebox_override("panel", _make_rust_box(Color(0.09, 0.10, 0.14, 0.96), Color(0.26, 0.31, 0.38, 0.85), 5)); main_win.add_child(left_card)

	var scroll = ScrollContainer.new(); scroll.position = Vector2(10, 10); scroll.size = Vector2(472, 304); left_card.add_child(scroll)
	craft_list_box = GridContainer.new(); craft_list_box.columns = 4; craft_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	craft_list_box.add_theme_constant_override("h_separation", 8); craft_list_box.add_theme_constant_override("v_separation", 8); scroll.add_child(craft_list_box)

	var right_card = Panel.new(); right_card.position = Vector2(514, 56); right_card.size = Vector2(326, 324)
	right_card.add_theme_stylebox_override("panel", _make_rust_box(Color(0.10, 0.12, 0.16, 0.98), Color(0.95, 0.44, 0.18, 0.55), 5)); main_win.add_child(right_card)

	craft_detail_lbl = Label.new(); craft_detail_lbl.position = Vector2(14, 12); craft_detail_lbl.size = Vector2(298, 62)
	craft_detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD; craft_detail_lbl.add_theme_font_size_override("font_size", 14)
	craft_detail_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.86)); right_card.add_child(craft_detail_lbl)

	_reef_fav_btn_ui = Button.new(); _reef_fav_btn_ui.position = Vector2(14, 78); _reef_fav_btn_ui.size = Vector2(298, 32)
	_reef_fav_btn_ui.add_theme_font_size_override("font_size", 11)
	_reef_fav_btn_ui.pressed.connect(_reef_toggle_fav_recipe); right_card.add_child(_reef_fav_btn_ui)

	craft_res_lbl = Label.new(); craft_res_lbl.position = Vector2(14, 118); craft_res_lbl.size = Vector2(298, 124)
	craft_res_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD; craft_res_lbl.add_theme_font_size_override("font_size", 12)
	craft_res_lbl.add_theme_color_override("font_color", Color(0.96, 0.84, 0.48)); right_card.add_child(craft_res_lbl)

	_reef_craft_status_badge = Label.new(); _reef_craft_status_badge.position = Vector2(14, 242); _reef_craft_status_badge.size = Vector2(298, 20)
	_reef_craft_status_badge.add_theme_font_size_override("font_size", 11); right_card.add_child(_reef_craft_status_badge)

	craft_btn_action = Button.new(); craft_btn_action.position = Vector2(14, 266); craft_btn_action.size = Vector2(298, 46)
	craft_btn_action.text = "CRAFT"; craft_btn_action.add_theme_font_size_override("font_size", 13); right_card.add_child(craft_btn_action)
	craft_btn_action.pressed.connect(_craft_selected_recipe)
	_select_first_recipe_in_cat()

func _select_first_recipe_in_cat() -> void:
	if craft_cat == "fav":
		for r in CRAFT_RECIPES:
			if _reef_is_fav_recipe(r):
				craft_selected_recipe = r
				return
	for r in CRAFT_RECIPES:
		if str(r.get("cat", "weapons")) == craft_cat:
			craft_selected_recipe = r
			return
	if CRAFT_RECIPES.size() > 0:
		craft_selected_recipe = CRAFT_RECIPES[0]

func _can_craft_recipe(r: Dictionary) -> bool:
	if r.is_empty(): return false
	if int(r.get("cost_metal", 0)) > _res_count("metal_ingot"): return false
	if int(r.get("cost_scrap", 0)) > _res_count("scrap"): return false
	if int(r.get("cost_wood", 0)) > _res_count("wood"): return false
	if int(r.get("cost_sulfur", 0)) > _res_count("sulfur_ore"): return false
	if int(r.get("cost_ore", 0)) > _res_count("metal_ore"): return false
	return true

func _craft_selected_recipe() -> void:
	if craft_selected_recipe.is_empty() or not _can_craft_recipe(craft_selected_recipe): return
	if int(craft_selected_recipe.get("cost_metal", 0)) > 0: _spend_res("metal_ingot", int(craft_selected_recipe["cost_metal"]))
	if int(craft_selected_recipe.get("cost_scrap", 0)) > 0: _spend_res("scrap", int(craft_selected_recipe["cost_scrap"]))
	if int(craft_selected_recipe.get("cost_wood", 0)) > 0: _spend_res("wood", int(craft_selected_recipe["cost_wood"]))
	if int(craft_selected_recipe.get("cost_sulfur", 0)) > 0: _spend_res("sulfur_ore", int(craft_selected_recipe["cost_sulfur"]))
	if int(craft_selected_recipe.get("cost_ore", 0)) > 0: _spend_res("metal_ore", int(craft_selected_recipe["cost_ore"]))
	if str(craft_selected_recipe.get("type", "gun")) == "res":
		var _r_name := str(craft_selected_recipe.get("give_name", "Ресурс"))
		var _r_cnt := int(craft_selected_recipe.get("give_cnt", 10))
		_add_res(str(craft_selected_recipe.get("give_id", "metal_ingot")), _r_name, _r_cnt)
		_reef_show_craft_above_stats(_r_name, _r_cnt)
	else:
		var new_it = craft_selected_recipe.duplicate(); new_it["count"] = 1; bag_items.append(new_it)
		for hi in range(hotbar_items.size()):
			if hotbar_items[hi].is_empty(): hotbar_items[hi] = new_it; break
		_reef_show_craft_above_stats(str(craft_selected_recipe.get("name", "Предмет")), 1)
	_play_event_sfx("craft", 0.18, 420.0, 880.0, 0.2, 0.4, 0.95, 1.05)
	_refresh_craft_ui(); _refresh_inventory_ui(); _refresh_hb_ui()

func _refresh_craft_ui() -> void:
	for cb in _reef_cat_btns_ui:
		var d: Dictionary = cb
		var btn: Button = d.get("btn", null)
		var cid := str(d.get("id", ""))
		if is_instance_valid(btn):
			var act := (cid == craft_cat)
			var is_f_tab := (cid == "fav")
			btn.add_theme_stylebox_override("normal", _make_rust_box(
				Color(0.95, 0.48, 0.16, 0.98) if act else (Color(0.22, 0.18, 0.10, 0.94) if is_f_tab else Color(0.14, 0.16, 0.21, 0.94)),
				Color(1.0, 0.78, 0.30, 1.0) if (act and is_f_tab) else (Color(1.0, 0.65, 0.32, 1.0) if act else Color(0.34, 0.38, 0.46, 0.75)),
				4
			))
			btn.add_theme_color_override("font_color", Color(0.06, 0.07, 0.09) if act else (Color(1.0, 0.84, 0.36) if is_f_tab else Color(0.88, 0.91, 0.96)))

	if not is_instance_valid(craft_list_box): return
	for ch in craft_list_box.get_children(): ch.queue_free()
	var shown_cnt: int = 0
	for r in CRAFT_RECIPES:
		if craft_cat == "fav":
			if not _reef_is_fav_recipe(r): continue
		else:
			if str(r.get("cat", "weapons")) != craft_cat: continue
		shown_cnt += 1
		var row_btn = Button.new(); row_btn.custom_minimum_size = Vector2(108, 92); row_btn.autowrap_mode = TextServer.AUTOWRAP_WORD
		var is_sel: bool = (not craft_selected_recipe.is_empty() and str(craft_selected_recipe.get("id", "")) == str(r.get("id", "")))
		var is_fv := _reef_is_fav_recipe(r)
		var can_now := _can_craft_recipe(r)
		var bg_c := Color(0.26, 0.15, 0.10, 0.98) if is_sel else (Color(0.14, 0.19, 0.15, 0.95) if can_now else Color(0.12, 0.14, 0.18, 0.92))
		var bd_c := Color(1.0, 0.56, 0.22, 1.0) if is_sel else (Color(1.0, 0.82, 0.28, 0.95) if is_fv else (Color(0.28, 0.68, 0.38, 0.75) if can_now else Color(0.30, 0.34, 0.40, 0.7)))
		row_btn.add_theme_stylebox_override("normal", _make_rust_box(bg_c, bd_c, 4))
		row_btn.icon = _reef_get_item_icon(r)
		row_btn.expand_icon = true
		var star_prefix := "★ " if is_fv else ""
		row_btn.text = "%s%s\nWB %d" % [star_prefix, str(r.get("name", "")), int(r.get("wb", 1))]
		row_btn.add_theme_font_size_override("font_size", 11)
		var rec_copy = r; row_btn.pressed.connect(func(): craft_selected_recipe = rec_copy; _refresh_craft_ui()); craft_list_box.add_child(row_btn)

	if shown_cnt == 0 and craft_cat == "fav":
		var empty_lbl := Label.new()
		empty_lbl.text = "Нет избранных рецептов.\nНажми ☆ ADD TO FAVORITES справа, чтобы закрепить нужный предмет."
		empty_lbl.add_theme_font_size_override("font_size", 12)
		empty_lbl.add_theme_color_override("font_color", Color(0.75, 0.80, 0.88))
		craft_list_box.add_child(empty_lbl)

	if is_instance_valid(craft_detail_lbl):
		if craft_selected_recipe.is_empty():
			craft_detail_lbl.text = "Выберите рецепт слева"
		else:
			craft_detail_lbl.text = "%s\n⏱ %s   •   🛠 WB %d" % [str(craft_selected_recipe.get("name", "")), str(craft_selected_recipe.get("time", "2с")), int(craft_selected_recipe.get("wb", 1))]

	if is_instance_valid(_reef_fav_btn_ui):
		var sel_fv := _reef_is_fav_recipe(craft_selected_recipe)
		_reef_fav_btn_ui.disabled = craft_selected_recipe.is_empty()
		_reef_fav_btn_ui.text = "★ IN FAVORITES (REMOVE)" if sel_fv else "☆ ADD TO FAVORITES"
		_reef_fav_btn_ui.add_theme_stylebox_override("normal", _make_rust_box(
			Color(0.32, 0.24, 0.08, 0.96) if sel_fv else Color(0.16, 0.19, 0.25, 0.95),
			Color(1.0, 0.82, 0.28, 0.95) if sel_fv else Color(0.45, 0.50, 0.60, 0.8),
			4
		))
		_reef_fav_btn_ui.add_theme_color_override("font_color", Color(1.0, 0.86, 0.34) if sel_fv else Color(0.90, 0.93, 0.98))

	if is_instance_valid(craft_res_lbl):
		var lines: Array = []
		if int(craft_selected_recipe.get("cost_metal", 0)) > 0: lines.append("• METAL: %d / %d" % [_res_count("metal_ingot"), int(craft_selected_recipe["cost_metal"])])
		if int(craft_selected_recipe.get("cost_scrap", 0)) > 0: lines.append("• SCRAP: %d / %d" % [_res_count("scrap"), int(craft_selected_recipe["cost_scrap"])])
		if int(craft_selected_recipe.get("cost_wood", 0)) > 0: lines.append("• WOOD: %d / %d" % [_res_count("wood"), int(craft_selected_recipe["cost_wood"])])
		if int(craft_selected_recipe.get("cost_sulfur", 0)) > 0: lines.append("• SULFUR: %d / %d" % [_res_count("sulfur_ore"), int(craft_selected_recipe["cost_sulfur"])])
		if int(craft_selected_recipe.get("cost_ore", 0)) > 0: lines.append("• ORE: %d / %d" % [_res_count("metal_ore"), int(craft_selected_recipe["cost_ore"])])
		craft_res_lbl.text = "\n".join(lines)

	var can_c := _can_craft_recipe(craft_selected_recipe)
	if is_instance_valid(_reef_craft_status_badge):
		if craft_selected_recipe.is_empty():
			_reef_craft_status_badge.text = ""
		elif can_c:
			_reef_craft_status_badge.text = "✓ RESOURCES READY"
			_reef_craft_status_badge.add_theme_color_override("font_color", Color(0.42, 0.95, 0.52))
		else:
			_reef_craft_status_badge.text = "✕ NOT ENOUGH RESOURCES"
			_reef_craft_status_badge.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))

	if is_instance_valid(craft_btn_action):
		craft_btn_action.disabled = not can_c
		craft_btn_action.text = "⚡ CRAFT NOW" if can_c else "LOCKED (RESOURCES)"
		craft_btn_action.add_theme_stylebox_override("normal", _make_rust_box(
			Color(0.88, 0.36, 0.12, 0.98) if can_c else Color(0.18, 0.20, 0.24, 0.90),
			Color(1.0, 0.68, 0.30, 1.0) if can_c else Color(0.32, 0.35, 0.40, 0.6),
			5
		))

func _toggle_craft_ui() -> void:
	craft_open = not craft_open; craft_panel.visible = craft_open
	if craft_open: is_firing_held = false; inv_open = false; if is_instance_valid(inventory_panel): inventory_panel.visible = false; _refresh_craft_ui()

func _build_death_ui() -> void:
	_v18_build_death_screen()

func _build_furnace_ui() -> void:
	furnace_panel = Panel.new(); furnace_panel.set_anchors_preset(Control.PRESET_CENTER); furnace_panel.position = Vector2(-220, -150); furnace_panel.size = Vector2(440, 300); furnace_panel.visible = false; furnace_panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.08, 0.09, 0.11, 0.96), Color(0.95, 0.45, 0.15, 0.9))); hud_root.add_child(furnace_panel)
	furnace_status_lbl = Label.new(); furnace_status_lbl.position = Vector2(14, 16); furnace_status_lbl.size = Vector2(412, 125); furnace_status_lbl.add_theme_font_size_override("font_size", 13); furnace_panel.add_child(furnace_status_lbl)
	var b_wood = Button.new(); b_wood.position = Vector2(14, 152); b_wood.size = Vector2(130, 36); b_wood.text = "+30 WOOD"; b_wood.pressed.connect(func(): var amt = min(30, _res_count("wood")); if amt > 0: _spend_res("wood", amt); furnace_wood += amt; _refresh_furnace_ui()); furnace_panel.add_child(b_wood)
	var b_ore = Button.new(); b_ore.position = Vector2(154, 152); b_ore.size = Vector2(130, 36); b_ore.text = "+20 ORE"; b_ore.pressed.connect(func(): var amt = min(20, _res_count("metal_ore")); if amt > 0: _spend_res("metal_ore", amt); furnace_ore += amt; _refresh_furnace_ui()); furnace_panel.add_child(b_ore)
	var b_sul = Button.new(); b_sul.position = Vector2(294, 152); b_sul.size = Vector2(130, 36); b_sul.text = "+20 SULFUR"; b_sul.pressed.connect(func(): var amt = min(20, _res_count("sulfur_ore")); if amt > 0: _spend_res("sulfur_ore", amt); furnace_sulfur += amt; _refresh_furnace_ui()); furnace_panel.add_child(b_sul)
	var b_take = Button.new(); b_take.position = Vector2(14, 198); b_take.size = Vector2(412, 42); b_take.text = "TAKE ALL"
	b_take.pressed.connect(func():
		if furnace_metal_ingots > 0: _add_res("metal_ingot", "Металл", furnace_metal_ingots); furnace_metal_ingots = 0
		if furnace_gunpowder > 0: _add_res("gunpowder", "Порох", furnace_gunpowder); furnace_gunpowder = 0
		if furnace_charcoal > 0: _add_res("wood", "Дерево", furnace_charcoal); furnace_charcoal = 0
		_refresh_furnace_ui()
	); furnace_panel.add_child(b_take)
	var b_close = Button.new(); b_close.position = Vector2(14, 250); b_close.size = Vector2(412, 36); b_close.text = "CLOSE"; b_close.pressed.connect(func(): furnace_open = false; furnace_panel.visible = false); furnace_panel.add_child(b_close)

func _refresh_furnace_ui() -> void:
	if not is_instance_valid(furnace_status_lbl): return
	furnace_status_lbl.text = "WOOD:%d  ORE:%d  SULFUR:%d  (%d%%)\nMETAL:%d  GP:%d  CHAR:%d" % [furnace_wood, furnace_ore, furnace_sulfur, int(furnace_progress * 100.0), furnace_metal_ingots, furnace_gunpowder, furnace_charcoal]

func _build_map_ui() -> void:
	map_panel = Panel.new()
	map_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_panel.visible = false
	map_panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.03, 0.05, 0.07, 0.90), Color(0, 0, 0, 0), 0))
	hud_root.add_child(map_panel)

	var card := Panel.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.position = Vector2(-220, -205)
	card.size = Vector2(440, 410)
	card.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.11, 0.15, 0.98), Color(0.28, 0.65, 0.90, 0.92), 6))
	map_panel.add_child(card)

	var coords_lbl := Label.new()
	coords_lbl.name = "MapCoordsHeader"
	coords_lbl.position = Vector2(14, 8)
	coords_lbl.size = Vector2(360, 22)
	coords_lbl.add_theme_font_size_override("font_size", 13)
	coords_lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	card.add_child(coords_lbl)

	map_canvas = Control.new()
	map_canvas.position = Vector2(14, 34)
	map_canvas.size = Vector2(412, 358)
	map_canvas.draw.connect(_draw_map_grid_and_markers)
	card.add_child(map_canvas)

	var close_m := Button.new()
	close_m.position = Vector2(394, 6)
	close_m.size = Vector2(34, 24)
	close_m.text = "X"
	close_m.pressed.connect(_toggle_map_ui)
	card.add_child(close_m)

func _draw_map_grid_and_markers() -> void:
	if not is_instance_valid(map_canvas): return
	var w: float = map_canvas.size.x
	var h: float = map_canvas.size.y
	var px: int = int(round(player_body.position.x)) if is_instance_valid(player_body) else 0
	var pz: int = int(round(player_body.position.z)) if is_instance_valid(player_body) else 0
	var hdr: Label = map_canvas.get_parent().get_node_or_null("MapCoordsHeader")
	if is_instance_valid(hdr):
		hdr.text = "X: %d / Z: %d" % [px, pz]

	# Глубокое море и контур процедурного острова с биомами
	map_canvas.draw_rect(Rect2(0, 0, w, h), Color(0.06, 0.16, 0.22, 1.0))
	var cx_map: float = w * 0.5
	var cy_map: float = h * 0.5
	var rad_map: float = minf(w, h) * 0.42

	# Внешние острова и архипелаги
	map_canvas.draw_circle(Vector2(cx_map - rad_map * 0.72, cy_map - rad_map * 0.58), rad_map * 0.22, Color(0.28, 0.25, 0.18, 0.95))
	map_canvas.draw_circle(Vector2(cx_map + rad_map * 0.75, cy_map - rad_map * 0.45), rad_map * 0.20, Color(0.26, 0.29, 0.19, 0.95))
	map_canvas.draw_circle(Vector2(cx_map - rad_map * 0.78, cy_map + rad_map * 0.48), rad_map * 0.24, Color(0.32, 0.27, 0.17, 0.95))
	map_canvas.draw_circle(Vector2(cx_map + rad_map * 0.68, cy_map + rad_map * 0.62), rad_map * 0.21, Color(0.25, 0.30, 0.18, 0.95))

	# Основной массив острова
	map_canvas.draw_circle(Vector2(cx_map, cy_map), rad_map * 0.86, Color(0.23, 0.28, 0.16, 1.0))
	map_canvas.draw_circle(Vector2(cx_map - rad_map * 0.16, cy_map - rad_map * 0.12), rad_map * 0.54, Color(0.35, 0.26, 0.17, 0.95))
	map_canvas.draw_circle(Vector2(cx_map + rad_map * 0.12, cy_map + rad_map * 0.14), rad_map * 0.46, Color(0.28, 0.33, 0.17, 0.92))
	# Снежная вершина в центре острова
	map_canvas.draw_circle(Vector2(cx_map - rad_map * 0.08, cy_map - rad_map * 0.14), rad_map * 0.20, Color(0.84, 0.87, 0.90, 0.92))

	# Дорожное кольцо по острову
	var road_col := Color(0.55, 0.46, 0.35, 0.72)
	var segs: int = 24
	for s in range(segs):
		var a0: float = (TAU / float(segs)) * float(s)
		var a1: float = (TAU / float(segs)) * float(s + 1)
		var p0 := Vector2(cx_map, cy_map) + Vector2(cos(a0), sin(a0)) * (rad_map * 0.48)
		var p1 := Vector2(cx_map, cy_map) + Vector2(cos(a1), sin(a1)) * (rad_map * 0.48)
		map_canvas.draw_line(p0, p1, road_col, 2.0)

	# Координатная сетка
	var cell: float = w / 6.0
	for c in range(7):
		map_canvas.draw_line(Vector2(c * cell, 0), Vector2(c * cell, h), Color(0.78, 0.90, 0.98, 0.16), 1.0)
		map_canvas.draw_line(Vector2(0, c * cell), Vector2(w, c * cell), Color(0.78, 0.90, 0.98, 0.16), 1.0)

	# Рисуем значок каждого РТ и строго ПОД ним его название
	var font: Font = ThemeDB.fallback_font
	for i in range(MONUMENTS_RT.size()):
		var rt: Dictionary = MONUMENTS_RT[i]
		var rp: Vector2 = rt["pos"]
		var mx: float = clampf(((rp.x + MAP_SIZE * 0.5) / MAP_SIZE) * w, 34.0, w - 34.0)
		var my: float = clampf(((rp.y + MAP_SIZE * 0.5) / MAP_SIZE) * h, 18.0, h - 28.0)
		var rcol: Color = rt.get("color", Color(0.95, 0.55, 0.2))

		# Значок РТ (ромб/квадрат с обводкой)
		var box_sz: float = 12.0
		map_canvas.draw_rect(Rect2(mx - box_sz * 0.5 - 1.5, my - box_sz * 0.5 - 1.5, box_sz + 3.0, box_sz + 3.0), Color(0.05, 0.06, 0.08, 0.95))
		map_canvas.draw_rect(Rect2(mx - box_sz * 0.5, my - box_sz * 0.5, box_sz, box_sz), rcol)
		map_canvas.draw_circle(Vector2(mx, my), 2.5, Color(0.08, 0.09, 0.11, 0.95))

		# Название РТ строго ПОД значком
		var rname: String = str(rt.get("name", "РТ"))
		var text_w: float = float(rname.length()) * 5.6
		var tx: float = clampf(mx - text_w * 0.5, 4.0, w - text_w - 4.0)
		var ty: float = minf(my + 18.0, h - 4.0)
		map_canvas.draw_rect(Rect2(tx - 2.0, ty - 10.0, text_w + 4.0, 12.5), Color(0.05, 0.06, 0.08, 0.78))
		map_canvas.draw_string(font, Vector2(tx, ty), rname, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.97, 0.90))

	# Сейф-зона
	var sx_m: float = ((SAFE_ZONE_POS.x + MAP_SIZE * 0.5) / MAP_SIZE) * w
	var sy_m: float = ((SAFE_ZONE_POS.y + MAP_SIZE * 0.5) / MAP_SIZE) * h
	map_canvas.draw_circle(Vector2(sx_m, sy_m), 8.5, Color(0.08, 0.10, 0.09, 0.9))
	map_canvas.draw_circle(Vector2(sx_m, sy_m), 6.0, Color(0.25, 0.92, 0.55, 0.95))
	map_canvas.draw_string(font, Vector2(sx_m - 26, sy_m + 17), "Сейф-зона", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.68, 1.0, 0.82))

	# Позиция самого игрока
	if is_instance_valid(player_body):
		var pmx: float = ((player_body.position.x + MAP_SIZE * 0.5) / MAP_SIZE) * w
		var pmy: float = ((player_body.position.z + MAP_SIZE * 0.5) / MAP_SIZE) * h
		map_canvas.draw_circle(Vector2(pmx, pmy), 8.0, Color(0.0, 0.0, 0.0, 0.7))
		map_canvas.draw_circle(Vector2(pmx, pmy), 5.5, Color(1.0, 0.25, 0.15, 1.0))
func _toggle_map_ui() -> void:
	map_open = not map_open; map_panel.visible = map_open; if map_open and is_instance_valid(map_canvas): map_canvas.queue_redraw()

func _build_container_ui() -> void:
	container_panel = Panel.new()
	container_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	container_panel.visible = false
	container_panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.03, 0.04, 0.06, 0.72), Color(0, 0, 0, 0), 0))
	hud_root.add_child(container_panel)

	# Кнопка закрытия X в правом верхнем углу экрана (по референсу)
	var close_top_btn := Button.new()
	close_top_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close_top_btn.position = Vector2(-66, 14)
	close_top_btn.size = Vector2(48, 48)
	close_top_btn.text = "✕"
	close_top_btn.add_theme_font_size_override("font_size", 18)
	close_top_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.16, 0.18, 0.22, 0.92), Color(0.55, 0.58, 0.64, 0.75), 24))
	close_top_btn.pressed.connect(_close_container_ui)
	container_panel.add_child(close_top_btn)

	var split_box := HBoxContainer.new()
	split_box.set_anchors_preset(Control.PRESET_CENTER)
	split_box.position = Vector2(-430, -185)
	split_box.size = Vector2(860, 380)
	split_box.add_theme_constant_override("separation", 14)
	container_panel.add_child(split_box)

	# Левая панель: Сумка + строка хотбара (по референсу)
	var left_bag_win := Panel.new()
	left_bag_win.custom_minimum_size = Vector2(366, 376)
	left_bag_win.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.13, 0.16, 0.96), Color(0.26, 0.30, 0.36, 0.85), 8))
	split_box.add_child(left_bag_win)

	var bag_hdr := Label.new()
	bag_hdr.text = "🎒 Сумка"
	bag_hdr.position = Vector2(14, 10)
	bag_hdr.add_theme_font_size_override("font_size", 13)
	bag_hdr.add_theme_color_override("font_color", Color(0.92, 0.94, 0.97))
	left_bag_win.add_child(bag_hdr)

	var bag_stat_lbl := Label.new()
	bag_stat_lbl.name = "BagStatLbl"
	bag_stat_lbl.text = "1/2   🛡 150"
	bag_stat_lbl.position = Vector2(236, 10)
	bag_stat_lbl.add_theme_font_size_override("font_size", 12)
	bag_stat_lbl.add_theme_color_override("font_color", Color(0.76, 0.82, 0.90))
	left_bag_win.add_child(bag_stat_lbl)

	var bag_grid := GridContainer.new()
	bag_grid.name = "ContBagGrid"
	bag_grid.columns = 6
	bag_grid.position = Vector2(12, 34)
	bag_grid.add_theme_constant_override("h_separation", 4)
	bag_grid.add_theme_constant_override("v_separation", 4)
	left_bag_win.add_child(bag_grid)

	var hb_row_cont := HBoxContainer.new()
	hb_row_cont.name = "ContHbRow"
	hb_row_cont.position = Vector2(12, 314)
	hb_row_cont.add_theme_constant_override("separation", 4)
	left_bag_win.add_child(hb_row_cont)

	# Правая панель: Большой сундук / Контейнер + «Забрать всё» и «Сложить» (по референсу)
	var right_box_win := Panel.new()
	right_box_win.custom_minimum_size = Vector2(476, 376)
	right_box_win.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.13, 0.16, 0.96), Color(0.26, 0.30, 0.36, 0.85), 8))
	split_box.add_child(right_box_win)

	container_title_lbl = Label.new()
	container_title_lbl.position = Vector2(14, 10)
	container_title_lbl.text = "📦 Большой сундук"
	container_title_lbl.add_theme_font_size_override("font_size", 13)
	container_title_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.52))
	right_box_win.add_child(container_title_lbl)

	var box_cap_lbl := Label.new()
	box_cap_lbl.name = "BoxCapLbl"
	box_cap_lbl.text = "⇄ Свайп   0 / 40"
	box_cap_lbl.position = Vector2(342, 10)
	box_cap_lbl.add_theme_font_size_override("font_size", 12)
	box_cap_lbl.add_theme_color_override("font_color", Color(0.76, 0.82, 0.90))
	right_box_win.add_child(box_cap_lbl)

	var cgrid := GridContainer.new()
	cgrid.columns = 8
	cgrid.position = Vector2(12, 34)
	cgrid.add_theme_constant_override("h_separation", 4)
	cgrid.add_theme_constant_override("v_separation", 4)
	right_box_win.add_child(cgrid)

	container_grid_buttons.clear()
	for i in range(40):
		var b := Button.new()
		b.custom_minimum_size = Vector2(53, 46)
		b.add_theme_font_size_override("font_size", 9)
		var idx := i
		b.pressed.connect(func(): _take_container_item(idx))
		cgrid.add_child(b)
		container_grid_buttons.append(b)

	var take_all_btn := Button.new()
	take_all_btn.position = Vector2(12, 314)
	take_all_btn.size = Vector2(222, 48)
	take_all_btn.text = "⬇ Забрать всё"
	take_all_btn.add_theme_font_size_override("font_size", 13)
	take_all_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.24, 0.62, 0.34, 0.98), Color(0.38, 0.82, 0.50, 0.90), 6))
	take_all_btn.pressed.connect(_take_all_container_items)
	right_box_win.add_child(take_all_btn)

	var store_btn := Button.new()
	store_btn.position = Vector2(242, 314)
	store_btn.size = Vector2(222, 48)
	store_btn.text = "📦 Сложить"
	store_btn.add_theme_font_size_override("font_size", 13)
	store_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.20, 0.23, 0.28, 0.98), Color(0.45, 0.49, 0.56, 0.85), 6))
	store_btn.pressed.connect(_store_selected_into_container)
	right_box_win.add_child(store_btn)

func _take_all_container_items() -> void:
	var raw_loot = active_container_meta.get("loot", [])
	var loot: Array = raw_loot if raw_loot is Array else []
	for item in loot:
		if item is Dictionary:
			var it: Dictionary = item
			if str(it.get("type", "res")) == "res":
				_add_res(str(it.get("id", "scrap")), str(it.get("name", "Лут")), int(it.get("count", 1)))
			else:
				bag_items.append(it.duplicate(true))
	loot.clear()
	_refresh_container_ui()
	_refresh_inventory_ui()
	_refresh_hb_ui()

func _store_selected_into_container() -> void:
	var raw_loot = active_container_meta.get("loot", [])
	var loot: Array = raw_loot if raw_loot is Array else []
	if loot.size() >= 40: return
	var move_idx := inv_selected_idx if (inv_selected_idx >= 0 and inv_selected_idx < bag_items.size()) else (bag_items.size() - 1 if bag_items.size() > 0 else -1)
	if move_idx < 0: return
	var moved: Dictionary = bag_items[move_idx].duplicate(true)
	bag_items.remove_at(move_idx)
	if inv_selected_idx == move_idx: inv_selected_idx = -1
	loot.append(moved)
	_refresh_container_ui()
	_refresh_inventory_ui()
	_refresh_hb_ui()

func _open_container_ui(box_node: Node) -> void:
	var raw_loot = box_node.get_meta("loot", [])
	var loot_arr: Array = raw_loot if raw_loot is Array else []
	active_container_meta = { "node": box_node, "loot": loot_arr }
	var raw_title := str(box_node.get_meta("title", "Большой сундук"))
	container_title_lbl.text = "📦 " + raw_title
	container_open = true; container_panel.visible = true; _refresh_container_ui()

func _refresh_container_ui() -> void:
	var raw_loot = active_container_meta.get("loot", [])
	var loot: Array = raw_loot if raw_loot is Array else []
	var cap_lbl := container_panel.find_child("BoxCapLbl", true, false) as Label
	if is_instance_valid(cap_lbl):
		cap_lbl.text = "⇄ Свайп   %d / 40" % loot.size()
	if loot.is_empty():
		var box_node: Node = active_container_meta.get("node", null); _close_container_ui()
		if is_instance_valid(box_node) and not bool(box_node.get_meta("is_corpse", false)):
			loot_containers.erase(box_node); box_node.queue_free()
		return
	for i in range(40):
		if i >= container_grid_buttons.size(): break
		var btn: Button = container_grid_buttons[i]
		if i < loot.size():
			var slot_item: Dictionary = loot[i]
			var s_icon := _v45_get_item_icon(slot_item)
			var s_name = str(slot_item.get("name", ""))
			var s_cnt = int(slot_item.get("count", 1))
			var cnt_str := ("x%d" % s_cnt) if s_cnt > 1 else "1"
			btn.text = "%s\n%s %s" % [s_icon, s_name.substr(0, 4), cnt_str]
			btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.16, 0.19, 0.24, 0.96), Color(0.36, 0.41, 0.49, 0.85), 5))
		else:
			btn.text = ""
			btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.13, 0.15, 0.19, 0.85), Color(0.25, 0.29, 0.35, 0.65), 5))

func _take_container_item(idx: int) -> void:
	var raw_loot = active_container_meta.get("loot", [])
	var loot: Array = raw_loot if raw_loot is Array else []
	if idx < 0 or idx >= loot.size(): return
	var it: Dictionary = loot[idx]
	if str(it.get("type", "res")) == "res": _add_res(str(it.get("id", "scrap")), str(it.get("name", "Лут")), int(it.get("count", 1)))
	else: bag_items.append(it.duplicate())
	loot.remove_at(idx); _refresh_container_ui(); _refresh_inventory_ui(); _refresh_hb_ui()

func _close_container_ui() -> void:
	container_open = false; container_panel.visible = false; active_container_meta.clear()

func _build_rust_inventory_ui() -> void:
	inventory_panel = Panel.new()
	inventory_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	inventory_panel.visible = false
	inventory_panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.03, 0.04, 0.06, 0.72), Color(0, 0, 0, 0), 0))
	hud_root.add_child(inventory_panel)

	var close_inv_top := Button.new()
	close_inv_top.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close_inv_top.position = Vector2(-66, 14)
	close_inv_top.size = Vector2(48, 48)
	close_inv_top.text = "✕"
	close_inv_top.add_theme_font_size_override("font_size", 18)
	close_inv_top.add_theme_stylebox_override("normal", _make_rust_box(Color(0.16, 0.18, 0.22, 0.92), Color(0.55, 0.58, 0.64, 0.75), 24))
	close_inv_top.pressed.connect(_toggle_inventory_ui)
	inventory_panel.add_child(close_inv_top)

	var center_box := HBoxContainer.new()
	center_box.set_anchors_preset(Control.PRESET_CENTER)
	center_box.position = Vector2(-385, -182)
	center_box.size = Vector2(770, 336)
	center_box.add_theme_constant_override("separation", 12)
	inventory_panel.add_child(center_box)

	# Левая карточка: Сумка в тёмно-графитовом стиле референса
	var bag_card := Panel.new()
	bag_card.custom_minimum_size = Vector2(368, 336)
	bag_card.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.13, 0.16, 0.96), Color(0.26, 0.30, 0.36, 0.85), 8))
	center_box.add_child(bag_card)

	var inv_bag_hdr := Label.new()
	inv_bag_hdr.text = "🎒 Сумка"
	inv_bag_hdr.position = Vector2(14, 10)
	inv_bag_hdr.add_theme_font_size_override("font_size", 13)
	inv_bag_hdr.add_theme_color_override("font_color", Color(0.92, 0.94, 0.97))
	bag_card.add_child(inv_bag_hdr)

	inv_hp_lbl = Label.new()
	inv_hp_lbl.position = Vector2(168, 10)
	inv_hp_lbl.add_theme_font_size_override("font_size", 11)
	inv_hp_lbl.add_theme_color_override("font_color", Color(0.78, 0.84, 0.92))
	bag_card.add_child(inv_hp_lbl)

	var grid := GridContainer.new()
	grid.columns = 6
	grid.position = Vector2(12, 34)
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	bag_card.add_child(grid)
	inv_grid_buttons.clear()
	for i in range(24):
		var sb := Button.new()
		sb.custom_minimum_size = Vector2(53, 56)
		sb.add_theme_font_size_override("font_size", 9)
		var idx := i
		sb.pressed.connect(func(): _on_inv_slot_clicked(idx))
		grid.add_child(sb)
		inv_grid_buttons.append(sb)

	# Средняя карточка: Персонаж / броня в тёмно-графитовом стиле референса
	var char_card := Panel.new()
	char_card.custom_minimum_size = Vector2(204, 336)
	char_card.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.13, 0.16, 0.96), Color(0.26, 0.30, 0.36, 0.85), 8))
	center_box.add_child(char_card)
	var vp_cont := SubViewportContainer.new()
	vp_cont.position = Vector2(12, 12)
	vp_cont.size = Vector2(180, 162)
	vp_cont.stretch = true
	char_card.add_child(vp_cont)
	preview_subvp = SubViewport.new()
	preview_subvp.size = Vector2i(180, 162)
	preview_subvp.own_world_3d = true
	vp_cont.add_child(preview_subvp)
	var p_light := DirectionalLight3D.new()
	p_light.rotation_degrees = Vector3(-30, 35, 0)
	p_light.light_energy = 1.4
	preview_subvp.add_child(p_light)
	var p_cam := Camera3D.new()
	p_cam.position = Vector3(0.0, 1.35, 2.75)
	p_cam.look_at_from_position(p_cam.position, Vector3(0.0, 1.05, 0.0), Vector3.UP)
	preview_subvp.add_child(p_cam)
	var char_rig := _build_character_rig(true)
	preview_char_root = char_rig["root"]
	preview_hand_slot = char_rig["weapon_slot"]
	preview_subvp.add_child(preview_char_root)
	_v17_build_armor_slots(char_card)

	# Правая карточка: Действия с выбранным предметом
	var act_card := Panel.new()
	act_card.custom_minimum_size = Vector2(178, 336)
	act_card.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.13, 0.16, 0.96), Color(0.26, 0.30, 0.36, 0.85), 8))
	center_box.add_child(act_card)
	inv_info_lbl = Label.new()
	inv_info_lbl.text = "-"
	inv_info_lbl.position = Vector2(10, 10)
	inv_info_lbl.size = Vector2(158, 42)
	inv_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	inv_info_lbl.add_theme_font_size_override("font_size", 11)
	act_card.add_child(inv_info_lbl)

	var equip_btn := Button.new()
	equip_btn.position = Vector2(10, 56)
	equip_btn.size = Vector2(158, 30)
	equip_btn.text = "В ХОТБАР"
	equip_btn.add_theme_font_size_override("font_size", 10)
	equip_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.24, 0.62, 0.34, 0.96), Color(0.42, 0.85, 0.54, 0.85), 5))
	equip_btn.pressed.connect(_equip_selected_inv_item)
	act_card.add_child(equip_btn)

	var drop_25 := Button.new()
	drop_25.position = Vector2(10, 92)
	drop_25.size = Vector2(50, 28)
	drop_25.text = "-25"
	drop_25.add_theme_font_size_override("font_size", 10)
	drop_25.pressed.connect(func(): _drop_selected_res_amount(25))
	act_card.add_child(drop_25)
	var drop_100 := Button.new()
	drop_100.position = Vector2(64, 92)
	drop_100.size = Vector2(50, 28)
	drop_100.text = "-100"
	drop_100.add_theme_font_size_override("font_size", 10)
	drop_100.pressed.connect(func(): _drop_selected_res_amount(100))
	act_card.add_child(drop_100)
	var drop_all := Button.new()
	drop_all.position = Vector2(118, 92)
	drop_all.size = Vector2(50, 28)
	drop_all.text = "ALL"
	drop_all.add_theme_font_size_override("font_size", 10)
	drop_all.add_theme_stylebox_override("normal", _make_rust_box(Color(0.66, 0.20, 0.16, 0.96), Color(0.95, 0.42, 0.36, 0.85), 5))
	drop_all.pressed.connect(func(): _drop_selected_res_amount(999999))
	act_card.add_child(drop_all)

	var open_craft_btn := Button.new()
	open_craft_btn.position = Vector2(10, 128)
	open_craft_btn.size = Vector2(158, 34)
	open_craft_btn.text = "CRAFT"
	open_craft_btn.add_theme_font_size_override("font_size", 11)
	open_craft_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.20, 0.23, 0.28, 0.96), Color(0.45, 0.49, 0.56, 0.85), 5))
	open_craft_btn.pressed.connect(func(): _toggle_inventory_ui(); _toggle_craft_ui())
	act_card.add_child(open_craft_btn)

	var close_btn := Button.new()
	close_btn.position = Vector2(10, 294)
	close_btn.size = Vector2(158, 32)
	close_btn.text = "CLOSE"
	close_btn.add_theme_font_size_override("font_size", 11)
	close_btn.pressed.connect(_toggle_inventory_ui)
	act_card.add_child(close_btn)

	# Строка хотбара внутри инвентаря для переноса ресурсов и предметов в слот хотбара
	var hb_strip_bg := Panel.new()
	hb_strip_bg.set_anchors_preset(Control.PRESET_CENTER)
	hb_strip_bg.position = Vector2(-216, 162)
	hb_strip_bg.size = Vector2(432, 62)
	hb_strip_bg.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.13, 0.16, 0.96), Color(0.28, 0.32, 0.38, 0.88), 7))
	inventory_panel.add_child(hb_strip_bg)

	inv_hotbar_strip = HBoxContainer.new()
	inv_hotbar_strip.position = Vector2(8, 6)
	inv_hotbar_strip.size = Vector2(416, 50)
	inv_hotbar_strip.add_theme_constant_override("separation", 6)
	hb_strip_bg.add_child(inv_hotbar_strip)

	inv_hb_buttons.clear()
	for hi in range(6):
		var hbtn := Button.new()
		hbtn.custom_minimum_size = Vector2(64, 48)
		hbtn.add_theme_font_size_override("font_size", 9)
		var slot_i := hi
		hbtn.pressed.connect(func(): _on_inv_hotbar_slot_clicked(slot_i))
		inv_hotbar_strip.add_child(hbtn)
		inv_hb_buttons.append(hbtn)

func _sync_preview_character() -> void:
	if not is_instance_valid(preview_char_root) or not is_instance_valid(preview_hand_slot): return
	preview_char_root.rotation.y = preview_yaw
	for ch in preview_hand_slot.get_children(): ch.queue_free()
	var held: Dictionary = hotbar_items[active_hb_slot]
	var w_id = str(held.get("id", "rock")) if not held.is_empty() else "rock"
	var m_node = _build_detailed_weapon(w_id); m_node.scale = Vector3.ONE * 1.25; preview_hand_slot.add_child(m_node)

func _toggle_inventory_ui() -> void:
	inv_open = not inv_open; inventory_panel.visible = inv_open
	if inv_open:
		is_firing_held = false
		craft_open = false
		if is_instance_valid(craft_panel): craft_panel.visible = false
		_sync_preview_character()
		_refresh_inventory_ui()
		_refresh_hb_ui()

func _refresh_inventory_ui() -> void:
	if is_instance_valid(inv_hp_lbl):
		inv_hp_lbl.text = "1/%d   🛡 %d   ⚙%d" % [maxi(1, bag_items.size()), int(armor_val), _res_count("scrap")]
	for i in range(24):
		var btn: Button = inv_grid_buttons[i]
		if i < bag_items.size():
			var b_item: Dictionary = bag_items[i]
			var b_name = str(b_item.get("name", ""))
			var b_cnt = int(b_item.get("count", 1))
			var b_icon = _v45_get_item_icon(b_item)
			var cnt_txt := ("x%d" % b_cnt) if b_cnt > 1 else "1"
			btn.text = "%s\n%s %s" % [b_icon, b_name.substr(0, 4), cnt_txt]
			btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.24, 0.21, 0.18, 0.98) if i == inv_selected_idx else Color(0.15, 0.18, 0.22, 0.96), Color(0.95, 0.55, 0.22, 1.0) if i == inv_selected_idx else Color(0.32, 0.36, 0.43, 0.82), 5))
		else:
			btn.text = ""
			btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.13, 0.15, 0.19, 0.85), Color(0.24, 0.28, 0.34, 0.65), 5))

	for hi in range(inv_hb_buttons.size()):
		var hbtn: Button = inv_hb_buttons[hi]
		var h_it: Dictionary = hotbar_items[hi] if hi < hotbar_items.size() else {}
		if h_it.is_empty():
			hbtn.text = "[%d]\n—" % (hi + 1)
		else:
			var h_icon := _v45_get_item_icon(h_it)
			var h_name := str(h_it.get("name", "")).substr(0, 5)
			var h_cnt := int(h_it.get("count", 1))
			hbtn.text = "%s %s\n%s" % [h_icon, h_name, ("x%d" % h_cnt) if h_cnt > 1 else "1"]
		var is_sel := (hi == active_hb_slot)
		hbtn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.24, 0.20, 0.15, 0.98) if is_sel else Color(0.14, 0.16, 0.20, 0.95), Color(1.0, 0.58, 0.22, 1.0) if is_sel else Color(0.32, 0.36, 0.43, 0.82), 5))

func _on_inv_slot_clicked(idx: int) -> void:
	inv_selected_idx = idx
	if idx < bag_items.size():
		var sel: Dictionary = bag_items[idx]
		inv_info_lbl.text = "%s x%d\nВыбери слот хотбара" % [str(sel.get("name", "")), int(sel.get("count", 1))]
	else:
		inv_info_lbl.text = "-"
	_refresh_inventory_ui()

func _on_inv_hotbar_slot_clicked(hb_idx: int) -> void:
	if hb_idx < 0 or hb_idx >= 6: return
	while hotbar_items.size() < 6:
		hotbar_items.append({})
	if inv_selected_idx >= 0 and inv_selected_idx < bag_items.size():
		var chosen: Dictionary = bag_items[inv_selected_idx]
		if str(chosen.get("type", "")) == "armor":
			_v17_equip_armor_item(chosen)
			_refresh_inventory_ui()
			_refresh_hb_ui()
			return
		var prev_hb: Dictionary = hotbar_items[hb_idx]
		var moved_copy: Dictionary = chosen.duplicate(true)
		if not prev_hb.is_empty():
			bag_items[inv_selected_idx] = prev_hb.duplicate(true)
		else:
			bag_items.remove_at(inv_selected_idx)
			inv_selected_idx = -1
		hotbar_items[hb_idx] = moved_copy
		active_hb_slot = hb_idx
		_select_slot(hb_idx)
		_sync_preview_character()
		_refresh_inventory_ui()
		_refresh_hb_ui()
		inv_info_lbl.text = "В хотбар [%d]: %s" % [hb_idx + 1, str(moved_copy.get("name", ""))]
		return

	active_hb_slot = hb_idx
	_select_slot(hb_idx)
	_sync_preview_character()
	_refresh_inventory_ui()
	_refresh_hb_ui()

func _equip_selected_inv_item() -> void:
	if inv_selected_idx >= 0 and inv_selected_idx < bag_items.size():
		var chosen: Dictionary = bag_items[inv_selected_idx]
		if str(chosen.get("type", "")) == "armor":
			_v17_equip_armor_item(chosen)
			return
		_on_inv_hotbar_slot_clicked(active_hb_slot)

func _drop_selected_res_amount(req_amt: int) -> void:
	if inv_selected_idx < 0 or inv_selected_idx >= bag_items.size() or not is_instance_valid(player_body): return
	var it: Dictionary = bag_items[inv_selected_idx]
	var cur_cnt = int(it.get("count", 1))
	var drop_cnt = min(cur_cnt, req_amt if str(it.get("type", "")) == "res" else 1)
	if drop_cnt <= 0: return
	var dropped_copy = it.duplicate(); dropped_copy["count"] = drop_cnt
	var forward = -player_body.global_transform.basis.z.normalized()
	var drop_pos = player_body.global_position + forward * 1.8; drop_pos.y = get_terrain_height(drop_pos.x, drop_pos.z)
	_spawn_loot_container(drop_pos, str(it.get("name", "DROP")), [dropped_copy])
	if cur_cnt > drop_cnt:
		it["count"] = cur_cnt - drop_cnt
		inv_info_lbl.text = "%s x%d" % [str(it.get("name", "")), int(it["count"])]
	else:
		bag_items.remove_at(inv_selected_idx); inv_selected_idx = -1; inv_info_lbl.text = "-"
	_refresh_inventory_ui(); _refresh_hb_ui()
	_play_event_sfx("place", 0.12, 170.0, 75.0, 0.35, 0.35, 0.95, 1.05)

func _rebuild_hand_weapon(item_id: String = "rock") -> void:
	if not is_instance_valid(hand_holder): return
	for ch in hand_holder.get_children():
		if ch != muzzle_light: ch.queue_free()
	_reef_draw_hand_node = null
	_reef_draw_bolt_node = null
	_reef_drawn_weapon_id = item_id
	_v11_attach_scopes(item_id)
	active_hand_model = _build_detailed_weapon(item_id); hand_holder.add_child(active_hand_model); _v11_attach_scopes(item_id)

	if item_id in ["ak47", "mp5", "smg", "thompson", "pistol", "revolver", "rifle", "shotgun"]:
		var bolt_m := BoxMesh.new()
		bolt_m.size = Vector3(0.035, 0.035, 0.075)
		var bolt_n := MeshInstance3D.new()
		bolt_n.mesh = bolt_m
		bolt_n.material_override = _shared_mats["steel"]
		bolt_n.position = Vector3(0.032, 0.035, -0.06)
		hand_holder.add_child(bolt_n)
		_reef_draw_bolt_node = bolt_n

		var hand_m := BoxMesh.new()
		hand_m.size = Vector3(0.068, 0.068, 0.085)
		var hand_n := MeshInstance3D.new()
		hand_n.mesh = hand_m
		hand_n.material_override = _shared_mats["skin"]
		hand_n.position = Vector3(-0.04, -0.08, -0.08)
		hand_holder.add_child(hand_n)
		_reef_draw_hand_node = hand_n

	draw_anim_duration = 0.64 if item_id in ["ak47", "mp5", "smg", "revolver"] else (0.50 if item_id in ["thompson", "pistol"] else 0.38)
	draw_anim_timer = draw_anim_duration
	if item_id == "ak47":
		hand_holder.position = HAND_BASE_POS + Vector3(0.02, -0.18, 0.02)
		hand_holder.rotation = Vector3(deg_to_rad(28.0), 0.0, deg_to_rad(-8.0))
	elif item_id in ["mp5", "smg"]:
		hand_holder.position = HAND_BASE_POS + Vector3(0.04, -0.08, -0.02)
		hand_holder.rotation = Vector3(-deg_to_rad(8.0), deg_to_rad(18.0), deg_to_rad(68.0))
	elif item_id == "revolver":
		hand_holder.position = HAND_BASE_POS + Vector3(0.02, -0.10, -0.03)
		hand_holder.rotation = Vector3(deg_to_rad(14.0), 0.0, deg_to_rad(25.0))
	else:
		hand_holder.position = HAND_BASE_POS + Vector3(-0.07, -0.22, 0.10)
		hand_holder.rotation = Vector3(-deg_to_rad(38.0), 0.0, deg_to_rad(18.0))
	_play_event_sfx("draw", 0.10, 380.0, 620.0, 0.3, 0.22, 0.95, 1.05)

var _reef_join_recycler_room: Node3D = null
var _reef_join_bone_prop: Node3D = null
var _reef_join_spark_light: OmniLight3D = null

func _ensure_join_recycler_monument_scene() -> void:
	if is_instance_valid(_reef_join_recycler_room):
		return
	var root := Node3D.new()
	root.name = "JoinRecyclerMonumentRoom"
	root.position = Vector3(0.0, -900.0, 0.0)
	add_child(root)
	_reef_join_recycler_room = root

	# Материалы без пластика: ржавый металл, тёмный бетон, состаренная медь, кость и тёплый свет
	var rust_mat := StandardMaterial3D.new()
	rust_mat.albedo_color = Color(0.36, 0.15, 0.08)
	rust_mat.metallic = 0.52
	rust_mat.roughness = 0.86

	var dark_iron_mat := StandardMaterial3D.new()
	dark_iron_mat.albedo_color = Color(0.14, 0.15, 0.17)
	dark_iron_mat.metallic = 0.78
	dark_iron_mat.roughness = 0.58

	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.11, 0.11, 0.13)
	wall_mat.metallic = 0.08
	wall_mat.roughness = 0.92

	var shelf_wood_mat := StandardMaterial3D.new()
	shelf_wood_mat.albedo_color = Color(0.24, 0.15, 0.09)
	shelf_wood_mat.metallic = 0.04
	shelf_wood_mat.roughness = 0.88

	var bone_mat := StandardMaterial3D.new()
	bone_mat.albedo_color = Color(0.84, 0.78, 0.65)
	bone_mat.metallic = 0.02
	bone_mat.roughness = 0.74

	var warm_glow_mat := StandardMaterial3D.new()
	warm_glow_mat.albedo_color = Color(1.0, 0.56, 0.18)
	warm_glow_mat.emission_enabled = true
	warm_glow_mat.emission = Color(1.0, 0.48, 0.12)
	warm_glow_mat.emission_energy_multiplier = 3.2

	# Тёмное помещение монумента (пол, задняя и боковые стены, потолок)
	var floor_m := BoxMesh.new(); floor_m.size = Vector3(9.0, 0.4, 9.0)
	var floor_mi := MeshInstance3D.new(); floor_mi.mesh = floor_m; floor_mi.position = Vector3(0.0, -0.2, 0.0); floor_mi.material_override = wall_mat; root.add_child(floor_mi)

	var back_w := MeshInstance3D.new(); var bw_m := BoxMesh.new(); bw_m.size = Vector3(9.0, 4.4, 0.35)
	back_w.mesh = bw_m; back_w.position = Vector3(0.0, 2.0, -3.2); back_w.material_override = wall_mat; root.add_child(back_w)

	var ceil_mi := MeshInstance3D.new(); var cm_m := BoxMesh.new(); cm_m.size = Vector3(9.0, 0.35, 9.0)
	ceil_mi.mesh = cm_m; ceil_mi.position = Vector3(0.0, 4.2, 0.0); ceil_mi.material_override = wall_mat; root.add_child(ceil_mi)

	for sx in [-4.2, 4.2]:
		var side_w := MeshInstance3D.new(); var sw_m := BoxMesh.new(); sw_m.size = Vector3(0.35, 4.4, 9.0)
		side_w.mesh = sw_m; side_w.position = Vector3(sx, 2.0, 0.0); side_w.material_override = wall_mat; root.add_child(side_w)

	# Ржавые вертикальные балки и трубы вдоль стен
	for bx in [-2.8, -0.9, 1.1, 2.9]:
		var col_mi := MeshInstance3D.new(); var col_m := CylinderMesh.new()
		col_m.top_radius = 0.11; col_m.bottom_radius = 0.13; col_m.height = 4.1; col_m.radial_segments = 8
		col_mi.mesh = col_m; col_mi.position = Vector3(bx, 2.05, -2.95); col_mi.material_override = rust_mat; root.add_child(col_mi)

	var pipe_mi := MeshInstance3D.new(); var pipe_m := CylinderMesh.new()
	pipe_m.top_radius = 0.075; pipe_m.bottom_radius = 0.075; pipe_m.height = 8.0; pipe_m.radial_segments = 8
	pipe_mi.mesh = pipe_m; pipe_mi.rotation.z = PI * 0.5; pipe_mi.position = Vector3(0.0, 3.65, -2.85); pipe_mi.material_override = dark_iron_mat; root.add_child(pipe_mi)

	# Атмосферный промышленный светильник под потолком и светящиеся индикаторы
	var lamp_housing := MeshInstance3D.new(); var lh_m := BoxMesh.new(); lh_m.size = Vector3(1.4, 0.14, 0.36)
	lamp_housing.mesh = lh_m; lamp_housing.position = Vector3(-0.35, 3.92, -0.4); lamp_housing.material_override = dark_iron_mat; root.add_child(lamp_housing)
	var lamp_bulb := MeshInstance3D.new(); var lb_m := BoxMesh.new(); lb_m.size = Vector3(1.22, 0.06, 0.22)
	lamp_bulb.mesh = lb_m; lamp_bulb.position = Vector3(-0.35, 3.84, -0.4); lamp_bulb.material_override = warm_glow_mat; root.add_child(lamp_bulb)

	# Переработчик (рециклер) с приёмным лотком, ржавыми панелями и светящимся индикатором
	var rec_grp := Node3D.new(); rec_grp.name = "RecyclerUnit"; rec_grp.position = Vector3(-0.35, 0.0, -1.35); root.add_child(rec_grp)
	var rec_base := MeshInstance3D.new(); var rb_m := BoxMesh.new(); rb_m.size = Vector3(1.55, 1.15, 1.25)
	rec_base.mesh = rb_m; rec_base.position = Vector3(0.0, 0.575, 0.0); rec_base.material_override = rust_mat; rec_grp.add_child(rec_base)

	var rec_hopper := MeshInstance3D.new(); var rh_m := BoxMesh.new(); rh_m.size = Vector3(1.25, 0.28, 0.95)
	rec_hopper.mesh = rh_m; rec_hopper.position = Vector3(0.0, 1.26, 0.0); rec_hopper.material_override = dark_iron_mat; rec_grp.add_child(rec_hopper)

	var rec_glow := MeshInstance3D.new(); var rg_m := BoxMesh.new(); rg_m.size = Vector3(0.42, 0.08, 0.06)
	rec_glow.mesh = rg_m; rec_glow.position = Vector3(0.0, 0.96, 0.64); rec_glow.material_override = warm_glow_mat; rec_grp.add_child(rec_glow)

	# Полочки с кучей мелких деталей (банки, шестерёнки, проволока, канистры)
	for sh_row in range(3):
		var sy := 0.85 + float(sh_row) * 0.72
		var shelf_mi := MeshInstance3D.new(); var sh_m := BoxMesh.new(); sh_m.size = Vector3(2.3, 0.07, 0.56)
		shelf_mi.mesh = sh_m; shelf_mi.position = Vector3(2.35, sy, -2.75); shelf_mi.material_override = shelf_wood_mat; root.add_child(shelf_mi)
		for br_x in [1.35, 3.35]:
			var br_mi := MeshInstance3D.new(); var br_m := BoxMesh.new(); br_m.size = Vector3(0.06, 0.22, 0.48)
			br_mi.mesh = br_m; br_mi.position = Vector3(br_x, sy - 0.11, -2.75); br_mi.material_override = dark_iron_mat; root.add_child(br_mi)
		for item_i in range(6):
			var ix := 1.45 + float(item_i) * 0.34
			var prop_mi := MeshInstance3D.new()
			if item_i % 2 == 0:
				var pm := CylinderMesh.new(); pm.top_radius = 0.065; pm.bottom_radius = 0.065; pm.height = 0.16 + float((sh_row + item_i) % 3) * 0.04; pm.radial_segments = 8
				prop_mi.mesh = pm
			else:
				var bm := BoxMesh.new(); bm.size = Vector3(0.14, 0.12 + float(item_i % 2) * 0.05, 0.14)
				prop_mi.mesh = bm
			prop_mi.position = Vector3(ix, sy + 0.11, -2.75 + float((item_i % 3) - 1) * 0.08)
			prop_mi.material_override = rust_mat if (item_i % 3 == 0) else (bone_mat if item_i == 4 else dark_iron_mat)
			root.add_child(prop_mi)

	# Костяная броня крупным планом у экрана / над лотком переработчика
	var bone_grp := Node3D.new(); bone_grp.name = "BoneArmorCloseProp"; bone_grp.position = Vector3(-0.35, 1.45, -0.55); root.add_child(bone_grp)
	_reef_join_bone_prop = bone_grp

	var chest_mi := MeshInstance3D.new(); var ch_m := BoxMesh.new(); ch_m.size = Vector3(0.56, 0.44, 0.24)
	chest_mi.mesh = ch_m; chest_mi.material_override = bone_mat; bone_grp.add_child(chest_mi)
	for rib_i in range(-2, 3):
		var rib_mi := MeshInstance3D.new(); var rm := BoxMesh.new(); rm.size = Vector3(0.62, 0.05, 0.28)
		rib_mi.mesh = rm; rib_mi.position = Vector3(0.0, float(rib_i) * 0.085, 0.02); rib_mi.material_override = bone_mat; bone_grp.add_child(rib_mi)
	for sh_side in [-0.36, 0.36]:
		var pauldron := MeshInstance3D.new(); var pd_m := SphereMesh.new(); pd_m.radius = 0.16; pd_m.height = 0.26; pd_m.radial_segments = 10; pd_m.rings = 6
		pauldron.mesh = pd_m; pauldron.position = Vector3(sh_side, 0.14, 0.0); pauldron.material_override = bone_mat; bone_grp.add_child(pauldron)

	# Тёплый блик и мягкая подсветка в тёмном помещении
	var spot := OmniLight3D.new()
	spot.position = Vector3(-0.35, 2.35, -0.75)
	spot.light_color = Color(1.0, 0.62, 0.26)
	spot.light_energy = 3.4
	spot.omni_range = 7.5
	spot.shadow_enabled = false
	root.add_child(spot)
	_reef_join_spark_light = spot


func _start_join_cutscene(srv_name: String) -> void:
	if is_instance_valid(_reef_lobby_micro_root):
		_reef_lobby_micro_root.visible = false
	_hide_and_clear_lobby_hero()
	if is_instance_valid(_reef_join_recycler_room):
		_reef_join_recycler_room.visible = false
	if is_instance_valid(_reef_backdrop_root):
		_reef_backdrop_root.visible = false
	if is_instance_valid(_reef_server_select_panel):
		_reef_server_select_panel.visible = false
	if not is_instance_valid(player_body):
		_init_fps_and_hud()
	if not _world_spawned:
		call_deferred("_spawn_world_life")
	in_cutscene_menu = false; cutscene_active = true; cutscene_timer = 0.0; gameplay_active = false; is_dead = false
	if is_instance_valid(menu_ui): menu_ui.visible = false
	if is_instance_valid(hud_root): hud_root.visible = true
	if is_instance_valid(skip_cutscene_btn): skip_cutscene_btn.visible = true; skip_cutscene_btn.text = "ВОЙТИ >>"
	if is_instance_valid(fps_cam): fps_cam.current = false
	if is_instance_valid(cutscene_cam): cutscene_cam.current = true
	if is_instance_valid(action_feed_lbl): action_feed_lbl.text = srv_name
	_reef_update_join_loading_overlay(0.0)
	_reef_stop_lobby_music()
	_reef_start_intro_music_track()


# --- v148: Плавная загрузка в мир вместо подвальной катсцены ---
var _reef_load_overlay: Control = null
var _reef_load_bar: ProgressBar = null
var _reef_load_status_lbl: Label = null
var _reef_load_fade_rect: ColorRect = null

func _reef_ensure_join_loading_overlay() -> void:
	if is_instance_valid(_reef_load_overlay):
		return
	var parent_ui: Control = hud_root if is_instance_valid(hud_root) else null
	if parent_ui == null:
		return
	var root_ov := Control.new()
	root_ov.name = "ReefWorldLoadOverlay"
	root_ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ov.z_index = 90

	var vig := ColorRect.new()
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.color = Color(0.04, 0.05, 0.08, 0.34)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ov.add_child(vig)

	var card := PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	card.offset_left = 28.0
	card.offset_right = -28.0
	card.offset_top = -148.0
	card.offset_bottom = -28.0
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st_box := _make_rust_box(Color(0.07, 0.08, 0.11, 0.86), Color(0.95, 0.56, 0.24, 0.72), 8)
	card.add_theme_stylebox_override("panel", st_box)
	root_ov.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	card.add_child(vbox)

	var title_lbl := Label.new()
	title_lbl.text = "DEAD REEF — ЗАГРУЗКА В МИР"
	title_lbl.add_theme_font_size_override("font_size", 18)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.52, 1.0))
	vbox.add_child(title_lbl)

	_reef_load_status_lbl = Label.new()
	_reef_load_status_lbl.text = "Подготовка острова и памятников..."
	_reef_load_status_lbl.add_theme_font_size_override("font_size", 13)
	_reef_load_status_lbl.add_theme_color_override("font_color", Color(0.86, 0.89, 0.94, 0.95))
	vbox.add_child(_reef_load_status_lbl)

	_reef_load_bar = ProgressBar.new()
	_reef_load_bar.min_value = 0.0
	_reef_load_bar.max_value = 100.0
	_reef_load_bar.value = 0.0
	_reef_load_bar.custom_minimum_size = Vector2(0, 18)
	_reef_load_bar.show_percentage = true
	vbox.add_child(_reef_load_bar)

	_reef_load_fade_rect = ColorRect.new()
	_reef_load_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_reef_load_fade_rect.color = Color(0.02, 0.03, 0.05, 0.0)
	_reef_load_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ov.add_child(_reef_load_fade_rect)

	parent_ui.add_child(root_ov)
	_reef_load_overlay = root_ov

func _reef_update_join_loading_overlay(t: float) -> void:
	_reef_ensure_join_loading_overlay()
	if not is_instance_valid(_reef_load_overlay):
		return
	_reef_load_overlay.visible = true
	if is_instance_valid(_reef_load_bar):
		_reef_load_bar.value = clampf(t * 100.0, 0.0, 100.0)
	if is_instance_valid(_reef_load_status_lbl):
		if t < 0.32:
			_reef_load_status_lbl.text = "Генерация рельефа и береговой линии..."
		elif t < 0.68:
			_reef_load_status_lbl.text = "Размещение монументов, маяка и растительности..."
		elif t < 0.92:
			_reef_load_status_lbl.text = "Синхронизация снаряжения и точки спавна..."
		else:
			_reef_load_status_lbl.text = "Вход в мир..."
	if is_instance_valid(_reef_load_fade_rect):
		var fade_a := clampf((t - 0.86) / 0.14, 0.0, 0.85)
		_reef_load_fade_rect.color = Color(0.02, 0.03, 0.05, fade_a)

func _reef_hide_join_loading_overlay() -> void:
	if is_instance_valid(_reef_load_overlay):
		_reef_load_overlay.visible = false

func _finish_join_cutscene() -> void:
	_hide_and_clear_lobby_hero()
	if is_instance_valid(_reef_join_recycler_room):
		_reef_join_recycler_room.visible = false
	_reef_hide_join_loading_overlay()
	cutscene_active = false; gameplay_active = true
	if is_instance_valid(skip_cutscene_btn): skip_cutscene_btn.visible = false
	if is_instance_valid(cutscene_cam): cutscene_cam.current = false
	if is_instance_valid(fps_cam): fps_cam.current = true
	_reef_clear_opening_cutscene_prop()
	_reef_stop_intro_music_track()
	_play_sfx(0.12, 340.0, 640.0, 0.2, 0.45)

func _input(event: InputEvent) -> void:
	_v32_handle_touch_camera(event)

func _unhandled_input(event: InputEvent) -> void:
	_v32_handle_touch_camera(event)

func _v32_handle_touch_camera(event: InputEvent) -> void:
	if not gameplay_active or is_dead or inv_open or craft_open or furnace_open or map_open or container_open or not is_instance_valid(player_body): return
	if _v29_ctrl_open or _v31_veh_open: return
	var vp_size := get_viewport().get_visible_rect().size
	var hw := vp_size.x * 0.36
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < hw and joy_touch_id == -1:
				joy_touch_id = event.index
				if is_instance_valid(joy_bg_ui):
					joy_center = joy_bg_ui.global_position + Vector2(48, 48)
			elif event.index != joy_touch_id and look_touch_id == -1:
				look_touch_id = event.index
		else:
			if event.index == joy_touch_id:
				joy_touch_id = -1
				move_vec = Vector2.ZERO
				if is_instance_valid(joy_knob_ui):
					joy_knob_ui.position = Vector2(30, 30)
			elif event.index == look_touch_id:
				look_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == joy_touch_id:
			var cl: Vector2 = (event.position - joy_center).limit_length(34.0)
			move_vec = cl / 34.0
			if is_instance_valid(joy_knob_ui):
				joy_knob_ui.position = Vector2(30, 30) + cl
		else:
			if look_touch_id == -1 and event.index != joy_touch_id:
				look_touch_id = event.index
			if event.index == look_touch_id:
				var sens: float = (0.0024 if _v11_ads_active else 0.0052) * _v29_look_sens_mult
				player_body.rotate_y(-event.relative.x * sens)
				head_pivot.rotate_x(-event.relative.y * sens)
				head_pivot.rotation.x = clampf(head_pivot.rotation.x, -1.3, 1.3)

func _trigger_jump() -> void:
	if not gameplay_active or is_dead or not is_instance_valid(player_body): return
	if player_body.is_on_floor() or abs(vel_y) < 0.25:
		vel_y = 8.6
		player_body.velocity.y = vel_y
		_play_event_sfx("jump", 0.14, 180.0, 340.0, 0.25, 0.35, 0.95, 1.05)

func _interact_world_object() -> void:
	if not is_instance_valid(player_body): return
	if aim_ray.is_colliding():
		var col = aim_ray.get_collider()
		if is_instance_valid(col):
			var t = col.get_meta("type", "")
			if t == "container": _open_container_ui(col); return
			elif t == "furnace": furnace_open = true; furnace_panel.visible = true; _refresh_furnace_ui(); return
	var p_pos = player_body.global_position
	if p_pos.distance_to(Vector3(SAFE_ZONE_POS.x + 3.4, p_pos.y, SAFE_ZONE_POS.y - 1.2)) < 4.5: furnace_open = true; furnace_panel.visible = true; _refresh_furnace_ui(); return
	if _v31_try_interact_vehicles(p_pos): return
	for box in loot_containers:
		if is_instance_valid(box) and box.global_position.distance_to(p_pos) < 4.2: _open_container_ui(box); return

func _start_reload() -> void:
	if is_reloading: return
	var held: Dictionary = hotbar_items[active_hb_slot]
	if held.is_empty(): return
	var tp = str(held.get("type", "tool"))
	if tp != "gun" and tp != "bow": return
	var wid := str(held.get("id", ""))
	var ammo_id := _v46_get_weapon_ammo_id(wid)
	var avail_ammo := _res_count(ammo_id)
	if avail_ammo <= 0:
		if is_instance_valid(action_feed_lbl):
			action_feed_lbl.text = "НЕТ ПАТРОНОВ (%s) В ИНВЕНТАРЕ!" % _v46_get_weapon_ammo_label(wid)
		return
	var mag = int(held.get("mag_size", 30))
	var cur_mag = int(held.get("ammo", 0))
	if cur_mag >= mag: return
	is_reloading = true
	reload_duration = 2.15 if wid == "rpg" else (1.42 if wid in ["ak47", "rifle"] else 1.18)
	reload_timer = reload_duration
	_reef_reload_weapon_id = wid
	if is_instance_valid(hand_holder):
		if is_instance_valid(_reef_reload_mag_node):
			_reef_reload_mag_node.queue_free(); _reef_reload_mag_node = null
		if is_instance_valid(_reef_reload_bolt_node):
			_reef_reload_bolt_node.queue_free(); _reef_reload_bolt_node = null
		if is_instance_valid(_reef_reload_hand_node):
			_reef_reload_hand_node.queue_free(); _reef_reload_hand_node = null

		if wid in ["ak47", "mp5", "smg", "thompson", "rifle", "pistol", "shotgun"]:
			var mag_m := BoxMesh.new()
			mag_m.size = Vector3(0.036, 0.14, 0.058) if wid != "pistol" else Vector3(0.028, 0.095, 0.042)
			var mag_n := MeshInstance3D.new()
			mag_n.mesh = mag_m
			mag_n.material_override = _shared_mats["steel"]
			mag_n.position = Vector3(0.0, -0.09, -0.05)
			hand_holder.add_child(mag_n)
			_reef_reload_mag_node = mag_n

		if wid == "revolver":
			var cyl_m := CylinderMesh.new()
			cyl_m.top_radius = 0.032; cyl_m.bottom_radius = 0.032; cyl_m.height = 0.055; cyl_m.radial_segments = 8
			var cyl_n := MeshInstance3D.new()
			cyl_n.mesh = cyl_m
			cyl_n.rotation.x = PI * 0.5
			cyl_n.position = Vector3(0.0, 0.01, -0.06)
			cyl_n.material_override = _shared_mats["gunmetal"]
			hand_holder.add_child(cyl_n)
			_reef_reload_bolt_node = cyl_n
		else:
			var lever_m := BoxMesh.new()
			lever_m.size = Vector3(0.032, 0.032, 0.068)
			var lever_n := MeshInstance3D.new()
			lever_n.mesh = lever_m
			lever_n.position = Vector3(0.036, 0.03, -0.05)
			lever_n.material_override = _shared_mats["steel"]
			hand_holder.add_child(lever_n)
			_reef_reload_bolt_node = lever_n

		var rhand_m := BoxMesh.new()
		rhand_m.size = Vector3(0.062, 0.062, 0.078)
		var rhand_n := MeshInstance3D.new()
		rhand_n.mesh = rhand_m
		rhand_n.material_override = _shared_mats["skin"]
		rhand_n.position = Vector3(0.02, -0.09, -0.04)
		hand_holder.add_child(rhand_n)
		_reef_reload_hand_node = rhand_n
	if wid == "rpg" and is_instance_valid(hand_holder):
		if is_instance_valid(_rpg_reload_rocket):
			_rpg_reload_rocket.queue_free()
			_rpg_reload_rocket = null
		if is_instance_valid(_rpg_reload_hand):
			_rpg_reload_hand.queue_free()
			_rpg_reload_hand = null

		var m_body := StandardMaterial3D.new()
		m_body.albedo_color = Color(0.24, 0.30, 0.18)
		m_body.roughness = 0.55

		var m_warhead := StandardMaterial3D.new()
		m_warhead.albedo_color = Color(0.84, 0.32, 0.14)
		m_warhead.roughness = 0.45

		var m_skin := StandardMaterial3D.new()
		m_skin.albedo_color = Color(0.82, 0.62, 0.48)
		m_skin.roughness = 0.65

		var r_node := Node3D.new()
		r_node.name = "RpgReloadRocket"
		var r_cyl := MeshInstance3D.new()
		var r_cm := CylinderMesh.new()
		r_cm.top_radius = 0.044; r_cm.bottom_radius = 0.044; r_cm.height = 0.34; r_cm.radial_segments = 10
		r_cyl.mesh = r_cm; r_cyl.rotation.x = PI * 0.5
		r_cyl.material_override = m_body
		r_cyl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r_node.add_child(r_cyl)

		var r_tip := MeshInstance3D.new()
		var r_tm := CylinderMesh.new()
		r_tm.top_radius = 0.008; r_tm.bottom_radius = 0.046; r_tm.height = 0.14; r_tm.radial_segments = 10
		r_tip.mesh = r_tm; r_tip.rotation.x = PI * 0.5; r_tip.position.z = -0.23
		r_tip.material_override = m_warhead
		r_tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r_node.add_child(r_tip)

		hand_holder.add_child(r_node)
		_rpg_reload_rocket = r_node

		var h_node := Node3D.new()
		h_node.name = "RpgReloadHand"
		var forearm := MeshInstance3D.new()
		var f_bm := BoxMesh.new()
		f_bm.size = Vector3(0.075, 0.075, 0.28)
		forearm.mesh = f_bm; forearm.position = Vector3(0.0, 0.0, 0.14)
		forearm.material_override = m_skin
		forearm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		h_node.add_child(forearm)

		var palm := MeshInstance3D.new()
		var p_bm := BoxMesh.new()
		p_bm.size = Vector3(0.088, 0.082, 0.10)
		palm.mesh = p_bm
		palm.material_override = m_skin
		palm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		h_node.add_child(palm)

		hand_holder.add_child(h_node)
		_rpg_reload_hand = h_node
	_play_event_sfx("reload", 0.24, 620.0, 1280.0, 0.35, 0.4, 0.96, 1.04)

func _cleanup_heal_props() -> void:
	if is_instance_valid(_heal_forearm_node):
		_heal_forearm_node.queue_free()
		_heal_forearm_node = null
	if is_instance_valid(_heal_bandage_wrap):
		_heal_bandage_wrap.queue_free()
		_heal_bandage_wrap = null
	if is_instance_valid(_heal_syringe_node):
		_heal_syringe_node.queue_free()
		_heal_syringe_node = null

func _start_heal_animation(item_type: String, heal_amt: float) -> void:
	if heal_anim_active: return
	_cleanup_heal_props()
	heal_anim_active = true
	heal_anim_timer = 0.0
	heal_anim_duration = 1.45 if item_type == "bandage" else 1.25
	heal_anim_type = item_type
	heal_applied = false
	heal_pending_amount = heal_amt
	fire_cooldown = heal_anim_duration
	if item_type == "bandage":
		_play_event_sfx("bandage", 0.26, 480.0, 740.0, 0.55, 0.38, 0.95, 1.05)
	else:
		_play_event_sfx("heal", 0.24, 1100.0, 1600.0, 0.7, 0.36, 0.96, 1.04)

	if is_instance_valid(hand_holder):
		var m_skin := StandardMaterial3D.new()
		m_skin.albedo_color = Color(0.84, 0.64, 0.50)
		m_skin.roughness = 0.62

		var arm_n := Node3D.new()
		arm_n.name = "HealForearmTarget"
		arm_n.position = Vector3(-0.14, -0.06, -0.26)
		arm_n.rotation = Vector3(0.18, -0.28, -0.15)
		var forearm_mesh := MeshInstance3D.new()
		var fm := CylinderMesh.new()
		fm.top_radius = 0.044; fm.bottom_radius = 0.052; fm.height = 0.34; fm.radial_segments = 10
		forearm_mesh.mesh = fm
		forearm_mesh.rotation.x = PI * 0.5
		forearm_mesh.material_override = m_skin
		forearm_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arm_n.add_child(forearm_mesh)
		hand_holder.add_child(arm_n)
		_heal_forearm_node = arm_n

		if item_type == "bandage":
			var m_gauze := StandardMaterial3D.new()
			m_gauze.albedo_color = Color(0.95, 0.94, 0.90)
			m_gauze.roughness = 0.78
			var wrap_root := Node3D.new()
			wrap_root.name = "BandageWrapCoil"
			wrap_root.position = arm_n.position
			wrap_root.rotation = arm_n.rotation
			var band_m := CylinderMesh.new()
			band_m.top_radius = 0.054; band_m.bottom_radius = 0.054; band_m.height = 0.055; band_m.radial_segments = 12
			for wi in range(3):
				var ring := MeshInstance3D.new()
				ring.name = "BandRing_%d" % wi
				ring.mesh = band_m
				ring.rotation.x = PI * 0.5
				ring.position = Vector3(0.0, 0.0, -0.06 + float(wi) * 0.055)
				ring.scale = Vector3.ONE * 0.01
				ring.material_override = m_gauze
				ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				wrap_root.add_child(ring)
			hand_holder.add_child(wrap_root)
			_heal_bandage_wrap = wrap_root
		else:
			var m_barrel := StandardMaterial3D.new()
			m_barrel.albedo_color = Color(0.86, 0.94, 0.98, 0.85)
			m_barrel.roughness = 0.25
			var m_needle := StandardMaterial3D.new()
			m_needle.albedo_color = Color(0.78, 0.82, 0.86)
			m_needle.metallic = 0.85
			m_needle.roughness = 0.22
			var syr_n := Node3D.new()
			syr_n.name = "HealSyringe"
			syr_n.position = Vector3(0.10, -0.08, -0.20)
			var s_body := MeshInstance3D.new()
			var sbm := CylinderMesh.new()
			sbm.top_radius = 0.018; sbm.bottom_radius = 0.018; sbm.height = 0.14; sbm.radial_segments = 8
			s_body.mesh = sbm; s_body.rotation.x = PI * 0.5; s_body.material_override = m_barrel
			s_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			syr_n.add_child(s_body)

			var s_needle := MeshInstance3D.new()
			var snm := CylinderMesh.new()
			snm.top_radius = 0.003; snm.bottom_radius = 0.005; snm.height = 0.06; snm.radial_segments = 6
			s_needle.mesh = snm; s_needle.rotation.x = PI * 0.5; s_needle.position.z = -0.10; s_needle.material_override = m_needle
			s_needle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			syr_n.add_child(s_needle)

			hand_holder.add_child(syr_n)
			_heal_syringe_node = syr_n

func _physics_process(delta: float) -> void:
	if not gameplay_active or is_dead or not is_instance_valid(player_body): return
	_ui_tick += delta
	if _ui_tick >= 0.35: _ui_tick = 0.0; if is_instance_valid(status_lbl): status_lbl.text = "%s • %d FPS" % [player_nick, Engine.get_frames_per_second()]

	var was_on_floor = player_body.is_on_floor()
	if not was_on_floor:
		vel_y -= 20.0 * delta
	elif vel_y < 0.0:
		vel_y = 0.0
	var spd = 10.2 if is_sprinting else 6.6
	var dir = (player_body.transform.basis.x * move_vec.x + player_body.transform.basis.z * move_vec.y).normalized()
	player_body.velocity = Vector3(dir.x * spd, vel_y, dir.z * spd); player_body.move_and_slide()

	var ground_y = get_terrain_height(player_body.position.x, player_body.position.z)
	if player_body.position.y < ground_y and vel_y <= 0.0:
		player_body.position.y = ground_y + 0.05
		vel_y = 0.0

	_update_hand_animations(delta, dir.length() > 0.1 and player_body.is_on_floor())

	if build_mode_active:
		ghost_node.visible = true
		var snap = _calc_snap(player_body.global_position, player_body.rotation.y, build_idx)
		var gmi: MeshInstance3D = ghost_node.get_child(0); var bm: BoxMesh = gmi.mesh; bm.size = BUILD_PIECES_DATA[build_idx]["size"]
		ghost_node.position = snap["pos"]; ghost_node.rotation = snap["rot"]
		var bp_cur: Dictionary = BUILD_PIECES_DATA[build_idx]
		var req_ok: bool = _v45_has_crafted_interior(bp_cur) if bool(bp_cur.get("requires_craft", false)) else (_res_count(str(BUILD_TIERS[build_tier_idx]["res_id"])) >= _get_build_tier_cost(build_idx))
		ghost_valid = snap["valid"] and req_ok
		gmi.material_override = mat_ghost_ok if ghost_valid else mat_ghost_bad
	else:
		ghost_node.visible = false

func _calc_snap(p_pos: Vector3, yaw: float, idx: int) -> Dictionary:
	var data = BUILD_PIECES_DATA[idx]; var pid = str(data["id"])
	var raw_pos = p_pos + Vector3(-sin(yaw), 0.0, -cos(yaw)) * 3.8
	raw_pos.y = get_terrain_height(raw_pos.x, raw_pos.z) + float(data["y_off"])
	var final_rot = Vector3(0.0, yaw, 0.0); var snapped_pos = false
	if pid in ["sleeping_bag", "furnace", "crate", "workbench_l1", "workbench_l2", "workbench_l3"]:
		for f in foundations_list:
			if Vector2(f.position.x - raw_pos.x, f.position.z - raw_pos.z).length() < 2.2:
				raw_pos.x = f.position.x; raw_pos.z = f.position.z; raw_pos.y = f.position.y + FOUND_THICK * 0.5; break
		return { "pos": raw_pos, "rot": final_rot, "valid": true }
	if pid == "foundation":
		for f in foundations_list:
			var edges = [f.position + f.transform.basis.x * FOUND_SIZE, f.position - f.transform.basis.x * FOUND_SIZE, f.position + f.transform.basis.z * FOUND_SIZE, f.position - f.transform.basis.z * FOUND_SIZE]
			for edge in edges:
				if edge.distance_to(raw_pos) < 2.2:
					raw_pos = Vector3(edge.x, get_terrain_height(edge.x, edge.z) + float(data["y_off"]), edge.z); final_rot.y = f.rotation.y; snapped_pos = true; break
		return { "pos": raw_pos, "rot": final_rot, "valid": true }
	for f in foundations_list:
		if Vector2(f.position.x - raw_pos.x, f.position.z - raw_pos.z).length() < 3.6:
			var half_s = FOUND_SIZE * 0.5
			var side_offsets = [{ "pos": Vector3(0.0, 0.0, -half_s), "rot_y": f.rotation.y }, { "pos": Vector3(half_s, 0.0, 0.0), "rot_y": f.rotation.y + PI * 0.5 }, { "pos": Vector3(0.0, 0.0, half_s), "rot_y": f.rotation.y }, { "pos": Vector3(-half_s, 0.0, 0.0), "rot_y": f.rotation.y + PI * 0.5 }]
			var best_s: Dictionary = side_offsets[snap_side_idx % 4]; var best_world: Vector3 = f.position + (f.transform.basis * best_s["pos"]); var best_dist = best_world.distance_to(raw_pos)
			for s_item in side_offsets:
				var s_dict: Dictionary = s_item
				var w_p: Vector3 = f.position + (f.transform.basis * s_dict["pos"]); var dd = w_p.distance_to(raw_pos)
				if dd < best_dist: best_dist = dd; best_world = w_p; best_s = s_dict
			var base_y = f.position.y + FOUND_THICK * 0.5
			if pid in ["floor", "roof", "stairs"]: raw_pos = Vector3(f.position.x, base_y + WALL_HEIGHT + 0.14, f.position.z); final_rot.y = f.rotation.y + (snap_side_idx % 2) * (PI * 0.5)
			else: raw_pos = Vector3(best_world.x, base_y + WALL_HEIGHT * 0.5, best_world.z); final_rot.y = float(best_s["rot_y"])
			snapped_pos = true; break
	return { "pos": raw_pos, "rot": final_rot, "valid": snapped_pos }

func _place_piece(idx: int, pos: Vector3, rot: Vector3) -> void:
	var data = BUILD_PIECES_DATA[idx]; var pid = str(data["id"]); var mat_use = _get_build_tier_mat()
	var root = StaticBody3D.new(); root.position = pos; root.rotation = rot
	var col = CollisionShape3D.new(); var bs = BoxShape3D.new(); bs.size = data["size"]; col.shape = bs; root.add_child(col)
	if pid == "sleeping_bag":
		root.add_child(_build_detailed_sleeping_bag())
		_v47_placed_bag_pos = pos
		_v47_has_placed_bag = true
		_v47_bag_cd_timer = maxf(_v47_bag_cd_timer, 25.0)
		if is_instance_valid(action_feed_lbl):
			action_feed_lbl.text = "Спальник установлен! КД возрождения: %ds" % int(ceil(_v47_bag_cd_timer))
	elif pid == "furnace": root.set_meta("type", "furnace"); root.add_child(_build_detailed_furnace())
	elif pid == "crate": root.set_meta("type", "container"); root.set_meta("title", "Ящик"); root.set_meta("loot", [{ "id": "scrap", "name": "Скрап", "type": "res", "count": 15 }]); root.add_child(_build_detailed_crate()); loot_containers.append(root)
	elif pid == "workbench_l1": root.add_child(_build_detailed_workbench(1)); workbench_level = max(workbench_level, 1)
	elif pid == "workbench_l2": root.add_child(_build_detailed_workbench(2)); workbench_level = max(workbench_level, 2)
	elif pid == "workbench_l3": root.add_child(_build_detailed_workbench(3)); workbench_level = max(workbench_level, 3)
	elif pid == "doorway":
		var left_p = MeshInstance3D.new(); var lpm = BoxMesh.new(); lpm.size = Vector3(1.15, WALL_HEIGHT, WALL_THICK); left_p.mesh = lpm; left_p.position.x = -1.42; left_p.material_override = mat_use; root.add_child(left_p)
		var right_p = MeshInstance3D.new(); right_p.mesh = lpm; right_p.position.x = 1.42; right_p.material_override = mat_use; root.add_child(right_p)
		var top_p = MeshInstance3D.new(); var tpm = BoxMesh.new(); tpm.size = Vector3(1.70, 0.65, WALL_THICK); top_p.mesh = tpm; top_p.position.y = WALL_HEIGHT * 0.5 - 0.325; top_p.material_override = mat_use; root.add_child(top_p)
	else:
		var mi = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = data["size"]; mi.mesh = bm; mi.material_override = mat_use; root.add_child(mi)
	var tier_id: String = str(BUILD_TIERS[build_tier_idx]["id"])
	var tier_hp: int = 250 if tier_id == "wood" else (550 if tier_id == "stone" else 1100)
	root.set_meta("type", "raid_wall"); root.set_meta("tier_id", tier_id); root.set_meta("hp", tier_hp)
	add_child(root); raid_targets.append(root)
	if pid == "foundation": foundations_list.append(root)
	else: walls_list.append(root)

func _v20_stick_c4_and_detonate(hit_obj: Object, hit_pt: Vector3, hit_nrm: Vector3) -> void:
	var c4_node := _build_detailed_c4()
	c4_node.scale = Vector3.ONE * 1.45

	var parent_node: Node = self
	if hit_obj is Node3D:
		parent_node = hit_obj as Node3D
		c4_node.position = (hit_obj as Node3D).to_local(hit_pt + hit_nrm * 0.06)
	else:
		c4_node.position = hit_pt + hit_nrm * 0.06

	parent_node.add_child(c4_node)
	_play_event_sfx("c4_plant", 0.14, 620.0, 280.0, 0.25, 0.45)

	var t := get_tree().create_timer(1.25)
	t.timeout.connect(func():
		var world_pos: Vector3 = c4_node.global_position if is_instance_valid(c4_node) else hit_pt
		if is_instance_valid(c4_node):
			c4_node.queue_free()
		_detonate_raid_c4(hit_obj if is_instance_valid(hit_obj) else null, world_pos)
	)

func _detonate_raid_c4(_target: Node, hit_pos: Vector3) -> void:
	_play_sfx(0.52, 105.0, 20.0, 0.95, 0.90)
	cam_shake = 1.0

	var fx_root := Node3D.new()
	fx_root.position = hit_pos
	add_child(fx_root)

	# Яркий огненный купол взрыва (как на референсе)
	var dome := MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 1.25; dm.height = 1.75; dm.radial_segments = 16; dm.rings = 10
	dome.mesh = dm
	var mat_dome := StandardMaterial3D.new()
	mat_dome.albedo_color = Color(1.0, 0.62, 0.10, 0.96)
	mat_dome.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_dome.emission_enabled = true
	mat_dome.emission = Color(1.0, 0.45, 0.04)
	mat_dome.emission_energy_multiplier = 4.2
	dome.material_override = mat_dome
	fx_root.add_child(dome)

	# Горизонтальный диск ударной волны
	var ring := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 1.85; rm.bottom_radius = 1.95; rm.height = 0.14; rm.radial_segments = 18
	ring.mesh = rm; ring.position.y = 0.08
	var mat_ring := StandardMaterial3D.new()
	mat_ring.albedo_color = Color(1.0, 0.88, 0.38, 0.92)
	mat_ring.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_ring.emission_enabled = true
	mat_ring.emission = Color(1.0, 0.75, 0.20)
	mat_ring.emission_energy_multiplier = 4.5
	ring.material_override = mat_ring
	fx_root.add_child(ring)

	# Разлетающиеся осколки
	var debris_list: Array = []
	var mat_deb := StandardMaterial3D.new()
	mat_deb.albedo_color = Color(0.16, 0.15, 0.14)
	for i in range(16):
		var deb := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.18, 0.18, 0.18)
		deb.mesh = bm; deb.material_override = mat_deb
		deb.position = Vector3(randf_range(-0.35, 0.35), 0.35, randf_range(-0.35, 0.35))
		fx_root.add_child(deb)
		var ang := (TAU / 16.0) * float(i) + randf_range(-0.2, 0.2)
		debris_list.append({
			"node": deb,
			"_target": Vector3(cos(ang) * randf_range(2.8, 4.8), randf_range(2.2, 4.5), sin(ang) * randf_range(2.8, 4.8))
		})

	var tw := create_tween().set_parallel(true)
	tw.tween_property(dome, "scale", Vector3(3.1, 2.4, 3.1), 0.45).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat_dome, "albedo_color:a", 0.0, 0.52)
	tw.tween_property(ring, "scale", Vector3(3.8, 1.0, 3.8), 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat_ring, "albedo_color:a", 0.0, 0.45)
	for d in debris_list:
		var dn: Node3D = d["node"]
		tw.tween_property(dn, "position", d["_target"], 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(dn, "rotation_degrees", Vector3(340.0, 260.0, 190.0), 0.48)
	tw.chain().tween_callback(fx_root.queue_free)

	# Урон C4 = 550 (1 C4 ломает деревянную стену/дверь на 250 HP, 2 C4 ломают каменную стену на 550 HP)
	const C4_DMG := 550
	for r_node in raid_targets.duplicate():
		if is_instance_valid(r_node) and r_node.global_position.distance_to(hit_pos) < 5.5:
			var rhp: int = int(r_node.get_meta("hp", 250)) - C4_DMG
			if rhp <= 0:
				raid_targets.erase(r_node)
				foundations_list.erase(r_node)
				walls_list.erase(r_node)
				r_node.queue_free()
				if is_instance_valid(action_feed_lbl):
					action_feed_lbl.text = "C4: ПОСТРОЙКА РАЗРУШЕНА!"
			else:
				r_node.set_meta("hp", rhp)
				if is_instance_valid(action_feed_lbl):
					action_feed_lbl.text = "C4: ОСТАЛОСЬ %d HP (НУЖНО ЕЩЁ)" % rhp

var _reef_fx_items: Array = []

func _reef_spawn_muzzle_flash(wid: String) -> void:
	if not is_instance_valid(hand_holder):
		return
	var flash_root: Node3D = Node3D.new()
	flash_root.name = "MuzzleFlashFX"
	var brl_z: float = -0.78 if wid in ["rifle", "ak47", "shotgun"] else (-0.54 if wid in ["mp5", "smg", "thompson"] else -0.36)
	flash_root.position = Vector3(0.0, 0.02, brl_z)
	flash_root.rotation.z = randf() * TAU

	var mat_core: StandardMaterial3D = StandardMaterial3D.new()
	mat_core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_core.albedo_color = Color(1.0, 0.92, 0.65, 1.0)
	mat_core.emission_enabled = true
	mat_core.emission = Color(1.0, 0.68, 0.20, 1.0)
	mat_core.emission_energy_multiplier = 4.2

	var mat_flame: StandardMaterial3D = StandardMaterial3D.new()
	mat_flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_flame.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_flame.albedo_color = Color(1.0, 0.45, 0.10, 0.85)
	mat_flame.emission_enabled = true
	mat_flame.emission = Color(1.0, 0.36, 0.06, 1.0)
	mat_flame.emission_energy_multiplier = 3.0

	var cone_m: CylinderMesh = CylinderMesh.new()
	cone_m.top_radius = 0.008
	cone_m.bottom_radius = 0.065 if wid == "shotgun" else 0.042
	cone_m.height = 0.24 if wid in ["rifle", "ak47", "shotgun"] else 0.16
	cone_m.radial_segments = 6

	var flame_mi: MeshInstance3D = MeshInstance3D.new()
	flame_mi.mesh = cone_m
	flame_mi.rotation.x = -PI * 0.5
	flame_mi.position = Vector3(0.0, 0.0, -cone_m.height * 0.45)
	flame_mi.material_override = mat_flame
	flame_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash_root.add_child(flame_mi)

	var core_m: SphereMesh = SphereMesh.new()
	core_m.radius = 0.036
	core_m.height = 0.072
	core_m.radial_segments = 6
	core_m.rings = 4
	var core_mi: MeshInstance3D = MeshInstance3D.new()
	core_mi.mesh = core_m
	core_mi.material_override = mat_core
	core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash_root.add_child(core_mi)

	hand_holder.add_child(flash_root)
	_reef_fx_items.append({ "node": flash_root, "vel": Vector3.ZERO, "rot_vel": Vector3.ZERO, "life": 0.055, "max_life": 0.055, "gravity": 0.0, "scale_end": 0.2 })

func _reef_spawn_bullet_tracer(start_pos: Vector3, end_pos: Vector3, is_heavy: bool = false) -> void:
	var diff: Vector3 = end_pos - start_pos
	var dist: float = diff.length()
	if dist < 0.8 or dist > 260.0:
		return
	var dir: Vector3 = diff / dist
	var tracer_len: float = clampf(dist * 0.28, 1.8, 9.5)
	var seg_end: Vector3 = start_pos + dir * tracer_len

	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.014 if is_heavy else 0.009
	cyl.bottom_radius = 0.014 if is_heavy else 0.009
	cyl.height = tracer_len
	cyl.radial_segments = 4

	var t_mat: StandardMaterial3D = StandardMaterial3D.new()
	t_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	t_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	t_mat.albedo_color = Color(1.0, 0.78, 0.36, 0.82)
	t_mat.emission_enabled = true
	t_mat.emission = Color(1.0, 0.62, 0.16, 1.0)
	t_mat.emission_energy_multiplier = 3.2

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = cyl
	mi.material_override = t_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var mid: Vector3 = (start_pos + seg_end) * 0.5
	mi.global_position = mid
	mi.look_at(seg_end, Vector3.UP)
	mi.rotate_object_local(Vector3.RIGHT, PI * 0.5)

	var travel_vel: Vector3 = dir * minf(dist * 14.0, 145.0)
	_reef_fx_items.append({ "node": mi, "vel": travel_vel, "rot_vel": Vector3.ZERO, "life": 0.085, "max_life": 0.085, "gravity": 0.0, "scale_end": 0.35 })

func _reef_eject_shell_casing(wid: String) -> void:
	if not is_instance_valid(fps_cam):
		return
	var is_shotgun := (wid == "shotgun")
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.011 if is_shotgun else 0.0065
	cm.bottom_radius = 0.011 if is_shotgun else 0.0065
	cm.height = 0.042 if is_shotgun else 0.028
	cm.radial_segments = 6

	var c_mat: StandardMaterial3D = StandardMaterial3D.new()
	c_mat.albedo_color = Color(0.76, 0.18, 0.14) if is_shotgun else Color(0.86, 0.68, 0.24)
	c_mat.metallic = 0.25 if is_shotgun else 0.85
	c_mat.roughness = 0.35

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = c_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

	var cam_xf: Transform3D = fps_cam.global_transform
	var origin_pos: Vector3 = cam_xf.origin + cam_xf.basis.x * 0.22 - cam_xf.basis.y * 0.08 - cam_xf.basis.z * 0.38
	mi.global_position = origin_pos

	var eject_dir: Vector3 = (cam_xf.basis.x * randf_range(1.6, 2.7) + cam_xf.basis.y * randf_range(1.2, 2.1) - cam_xf.basis.z * randf_range(-0.4, 0.5)).normalized()
	var speed: float = randf_range(2.2, 3.6)
	var r_vel: Vector3 = Vector3(randf_range(12.0, 24.0), randf_range(10.0, 20.0), randf_range(12.0, 24.0))
	_reef_fx_items.append({ "node": mi, "vel": eject_dir * speed, "rot_vel": r_vel, "life": 0.42, "max_life": 0.42, "gravity": 13.5, "scale_end": 1.0 })

func _reef_tick_fx_nodes(delta: float) -> void:
	for i in range(_reef_fx_items.size() - 1, -1, -1):
		var it: Dictionary = _reef_fx_items[i]
		var n: Node3D = it.get("node", null)
		var life := float(it.get("life", 0.0)) - delta
		if not is_instance_valid(n) or life <= 0.0:
			if is_instance_valid(n):
				n.queue_free()
			_reef_fx_items.remove_at(i)
			continue
		it["life"] = life
		var vel: Vector3 = it.get("vel", Vector3.ZERO)
		var grav := float(it.get("gravity", 0.0))
		if grav > 0.0:
			vel.y -= grav * delta
			it["vel"] = vel
		if vel != Vector3.ZERO:
			n.global_position += vel * delta
		var r_vel: Vector3 = it.get("rot_vel", Vector3.ZERO)
		if r_vel != Vector3.ZERO:
			n.rotation += r_vel * delta
		var max_l := maxf(0.001, float(it.get("max_life", 0.1)))
		var prog := 1.0 - clampf(life / max_l, 0.0, 1.0)
		var s_end := float(it.get("scale_end", 1.0))
		if absf(s_end - 1.0) > 0.01:
			var sc := lerpf(1.0, s_end, prog)
			n.scale = Vector3.ONE * maxf(0.05, sc)

func _fire_or_build() -> void:
	if is_reloading or heal_anim_active: return
	if build_mode_active:
		if not ghost_valid: return
		var bp_place: Dictionary = BUILD_PIECES_DATA[build_idx]
		if bool(bp_place.get("requires_craft", false)):
			if not _v45_consume_crafted_interior(bp_place):
				if is_instance_valid(action_feed_lbl):
					action_feed_lbl.text = "Сначала скрафти в инвентарь: %s!" % str(bp_place["name"])
				return
		else:
			_spend_res(str(BUILD_TIERS[build_tier_idx]["res_id"]), _get_build_tier_cost(build_idx))
		_place_piece(build_idx, ghost_node.position, ghost_node.rotation)
		_play_event_sfx("place", 0.16, 150.0, 55.0, 0.4, 0.45, 0.94, 1.06); return

	var held: Dictionary = hotbar_items[active_hb_slot]
	if held.is_empty(): return
	var tp = str(held.get("type", "tool")); var wid = str(held.get("id", "rock")); var rec_force = float(held.get("recoil", 0.13)); fire_cooldown = float(held.get("rate", 0.55))

	if tp == "med" or tp == "bandage": _start_heal_animation(tp, float(held.get("heal", 45.0 if tp == "med" else 22.0))); return
	if tp == "gun" or tp == "bow":
		var ammo_id := _v46_get_weapon_ammo_id(wid)
		var inv_pt := _res_count(ammo_id)
		if inv_pt <= 0:
			if is_instance_valid(action_feed_lbl):
				action_feed_lbl.text = "НУЖНЫ ПАТРОНЫ %s В ИНВЕНТАРЕ!" % _v46_get_weapon_ammo_label(wid)
			return
		var cur_ammo = int(held.get("ammo", 0))
		if cur_ammo <= 0:
			_start_reload()
			return
		_spend_res(ammo_id, 1)
		held["ammo"] = cur_ammo - 1
		_refresh_hb_ui(); _refresh_inventory_ui()

	cam_recoil_pitch += rec_force * 0.16; cam_recoil_yaw += randf_range(-0.035, 0.035) * rec_force * 3.5; cam_shake = minf(1.0, cam_shake + rec_force * 2.0)

	if tp == "gun":
		_play_weapon_shot_sfx(wid); recoil_z = rec_force * 0.72; recoil_pitch = rec_force * 0.65; muzzle_light.light_energy = 3.5
		_reef_spawn_muzzle_flash(wid)
		_reef_eject_shell_casing(wid)
		if is_instance_valid(fps_cam):
			var cf := fps_cam.global_transform
			var t_start := cf.origin - cf.basis.z * 0.75 - cf.basis.y * 0.04
			var t_end := cf.origin - cf.basis.z * 72.0
			_reef_spawn_bullet_tracer(t_start, t_end, wid in ["rifle", "shotgun", "ak47"])
		get_tree().create_timer(0.04).timeout.connect(func(): if is_instance_valid(muzzle_light): muzzle_light.light_energy = 0.0)
	elif tp == "rpg" or wid == "rpg":
		var inv_rockets: int = _res_count("rocket")
		if inv_rockets <= 0:
			if is_instance_valid(action_feed_lbl): action_feed_lbl.text = "НЕТ РАКЕТ В ИНВЕНТАРЕ ДЛЯ РПГ!"
			return
		_spend_res("rocket", 1)
		var r_ammo: int = int(held.get("ammo", 0))
		held["ammo"] = maxi(0, r_ammo - 1)
		_refresh_hb_ui(); _refresh_inventory_ui()
		_refresh_hb_ui()
		recoil_z = 0.24; recoil_pitch = 0.26
		_v11_fire_rpg_rocket()
		return
	elif tp == "raid_c4":
		var cnt: int = int(held.get("count", 1))
		if cnt <= 0: return
		if is_instance_valid(hand_holder) and not hand_holder.visible:
			return
		held["count"] = cnt - 1
		_refresh_hb_ui()
		recoil_z = 0.08; recoil_pitch = 0.14
		var hit_col: Object = aim_ray.get_collider() if aim_ray.is_colliding() else null
		var hit_pt: Vector3 = aim_ray.get_collision_point() if aim_ray.is_colliding() else (fps_cam.global_position - fps_cam.global_transform.basis.z * 5.0)
		var hit_nrm: Vector3 = aim_ray.get_collision_normal() if aim_ray.is_colliding() else Vector3.UP
		_v20_stick_c4_and_detonate(hit_col, hit_pt, hit_nrm)
		if is_instance_valid(hand_holder):
			hand_holder.visible = false
		var c4_ref := held
		var respawn_t := get_tree().create_timer(3.0)
		respawn_t.timeout.connect(func():
			if is_instance_valid(hand_holder) and int(c4_ref.get("count", 0)) > 0:
				hand_holder.visible = true
				draw_anim_timer = 0.35
				draw_anim_duration = 0.35
		)
		return
	else:
		# Инструменты (топор, кирка, копьё, камень) — без звука стрельбы
		recoil_z = 0.07; recoil_pitch = 0.16

	if not aim_ray.is_colliding():
		if tp in ["tool", "melee"]:
			_play_event_sfx("swing", 0.09, 260.0, 140.0, 0.30, 0.22, 0.94, 1.06)
		return
	var target = aim_ray.get_collider()
	if not is_instance_valid(target) or not target.has_meta("type"): return
	var t_type = str(target.get_meta("type"))
	if t_type in ["container", "furnace"]:
		if tp in ["tool", "melee"]:
			_play_event_sfx("hit_wood" if t_type == "container" else "hit_rock", 0.08, 220.0, 120.0, 0.25, 0.25)
		return

	# Пули (tp == "gun") НЕ добывают деревья и руду — только ранят ботов / взрывают бочки
	if tp == "gun":
		if t_type == "player":
			_damage_bot(target, int(held.get("power", 35)), aim_ray.get_collision_point().y >= (target.global_position.y + 1.48))
		elif t_type == "barrel":
			var bpos = target.global_position; target.queue_free()
			_play_sfx(0.24, 140.0, 35.0, 0.85, 0.55)
			_spawn_loot_container(bpos, "Бочка с лутом", [{ "id": "scrap", "name": "Скрап", "type": "res", "count": 35 }, { "id": "metal_ingot", "name": "Металл", "type": "res", "count": 20 }])
		return

	# Добыча ресурсов доступна только инструментам (hatchet, pickaxe, spear, rock)
	var pwr = int(held.get("power", 22))
	if str(held.get("favors", "")) == "wood" and t_type == "wood": pwr = int(round(pwr * 1.45))
	if str(held.get("favors", "")) == "ore" and t_type in ["stone", "metal_ore", "sulfur_ore"]: pwr = int(round(pwr * 1.45))

	if t_type == "wood":
		_play_event_sfx("hit_wood", 0.14, 195.0, 82.0, 0.48, 0.45, 0.90, 1.08)
		var amt = max(5, int(round(pwr * 0.42))); _add_res("wood", "Дерево", amt); _show_harvest_gain(amt, "WOOD")
		var thp = int(target.get_meta("hp", 100)) - pwr; target.set_meta("hp", thp)
		if thp <= 0:
			_play_sfx(0.26, 130.0, 42.0, 0.65, 0.50)
			target.rotation.z = deg_to_rad(78.0); target.set_meta("type", "fallen_wood"); _add_res("wood", "Дерево", 20); _show_harvest_gain(20, "WOOD")
	elif t_type in ["stone", "metal_ore", "sulfur_ore"]:
		_play_event_sfx("hit_rock", 0.14, 340.0, 105.0, 0.68, 0.48, 0.90, 1.10)
		var res_name = "Камень" if t_type == "stone" else ("Руда МВК" if t_type == "metal_ore" else "Сера")
		var amt = max(4, int(round(pwr * 0.36))); _add_res(t_type, res_name, amt); _show_harvest_gain(amt, res_name)
		var max_rhp: int = int(target.get_meta("max_hp", 110))
		var rhp: int = int(target.get_meta("hp", max_rhp)) - pwr
		target.set_meta("hp", rhp)
		# Постепенный звук трещин/разрушения камня по мере снижения прочности
		var dmg_ratio: float = clampf(1.0 - (float(max(0, rhp)) / float(max(1, max_rhp))), 0.0, 1.0)
		_play_sfx(0.11 + dmg_ratio * 0.12, lerpf(460.0, 210.0, dmg_ratio), lerpf(160.0, 52.0, dmg_ratio), 0.72, 0.35 + dmg_ratio * 0.25)
		if rhp <= 0:
			_play_sfx(0.32, 165.0, 34.0, 0.85, 0.62)
			target.visible = false; _add_res(t_type, res_name, 15); _show_harvest_gain(15, res_name)
			var rpos = target.global_position; target.queue_free()
			_spawn_loot_container(rpos, "Руда", [{ "id": t_type, "name": res_name, "type": "res", "count": 25 }, { "id": "scrap", "name": "Скрап", "type": "res", "count": 15 }])
	elif t_type == "barrel":
		var bpos = target.global_position; target.queue_free()
		_spawn_loot_container(bpos, "Бочка с лутом", [{ "id": "scrap", "name": "Скрап", "type": "res", "count": 35 }, { "id": "metal_ingot", "name": "Металл", "type": "res", "count": 20 }])
	elif t_type == "player":
		_damage_bot(target, pwr, aim_ray.get_collision_point().y >= (target.global_position.y + 1.48))

func _toggle_build_radial() -> void:
	if build_mode_active: build_mode_active = false; ghost_node.visible = false; hand_holder.visible = true; radial_menu.visible = false
	else: radial_menu.visible = not radial_menu.visible

func _select_slot(idx: int) -> void:
	active_hb_slot = idx; is_reloading = false; reload_timer = 0.0; heal_anim_active = false; heal_anim_timer = 0.0
	var held: Dictionary = hotbar_items[idx]
	var w_id = str(held.get("id", "rock")) if not held.is_empty() else "rock"
	_rebuild_hand_weapon(w_id)
	_refresh_hb_ui(); _sync_preview_character()

func _refresh_hb_ui() -> void:
	for i in range(6):
		var it: Dictionary = hotbar_items[i]
		if it.is_empty(): hb_buttons[i].text = "-"
		else:
			var extra_str = ""
			if it.has("ammo"): extra_str = " [%d]" % int(it.get("ammo", 0))
			elif str(it.get("type", "")) == "raid_c4": extra_str = " x%d" % int(it.get("count", 1))
			hb_buttons[i].text = "%s %s%s" % [_v45_get_item_icon(it), str(it["name"]).substr(0, 6), extra_str]
		hb_buttons[i].add_theme_stylebox_override("normal", _make_rust_box(Color(0.09, 0.10, 0.12, 0.90), Color(0.95, 0.52, 0.20, 1.0) if i == active_hb_slot else Color(0.28, 0.30, 0.33, 0.8), 3))

func _res_count(id: String) -> int:
	for item in bag_items:
		var it: Dictionary = item
		if str(it.get("id", "")) == id: return int(it.get("count", 0))
	return 0

func _add_res(id: String, n: String, cnt: int) -> void:
	for item in bag_items:
		var it: Dictionary = item
		if str(it.get("id", "")) == id: it["count"] = int(it.get("count", 0)) + cnt; return
	bag_items.append({ "id": id, "name": n, "type": "res", "count": cnt })

func _spend_res(id: String, cnt: int) -> void:
	for item in bag_items:
		var it: Dictionary = item
		if str(it.get("id", "")) == id: it["count"] = max(0, int(it.get("count", 0)) - cnt)



# ==============================================================================
# OXIDE SURVIVAL 3D — V11 FULL RESTORE + RPG ROCKETS + SCOPES + UI POLISH
# ==============================================================================

var _v11_ads_active: bool = false
var _v11_scope_idx: int = 0 # 0 = Мушка, 1 = Коллиматор, 2 = 8x Оптика
var _v11_holo_node: Node3D
var _v11_scope8x_node: Node3D
var _v11_crosshair: Control
var _v11_scope8x_vignette: ColorRect
var _v11_ads_btn: Button
var _v11_scope_btn: Button
var _v11_rpg_btn: Button
var _v11_settings_panel: Panel
var _v11_rockets: Array = []

func _apply_reef_audio_volumes() -> void:
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		var mult := clampf(_reef_vol_master / 100.0, 0.0, 1.0)
		if mult <= 0.001:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(mult))

func _apply_reef_view_distance(mode_idx: int) -> void:
	_reef_view_dist_mode = clampi(mode_idx, 0, 2)
	var far_vals := [160.0, 260.0, 440.0]
	var fog_vals := [0.0014, 0.0005, 0.00022]
	if is_instance_valid(fps_cam):
		fps_cam.far = far_vals[_reef_view_dist_mode]
	var we_node := get_node_or_null("WorldEnvironment")
	if we_node and we_node is WorldEnvironment and (we_node as WorldEnvironment).environment != null:
		(we_node as WorldEnvironment).environment.fog_density = fog_vals[_reef_view_dist_mode]

func _apply_reef_shadow_mode(mode_idx: int) -> void:
	_reef_shadow_mode = clampi(mode_idx, 0, 2)
	if not is_instance_valid(sun_light):
		return
	if _reef_shadow_mode == 0:
		sun_light.shadow_enabled = false
	elif _reef_shadow_mode == 1:
		sun_light.shadow_enabled = true
		sun_light.shadow_normal_bias = 0.08
		sun_light.shadow_bias = 0.05
		sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	else:
		sun_light.shadow_enabled = true
		sun_light.shadow_normal_bias = 0.03
		sun_light.shadow_bias = 0.02
		sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS

func _toggle_settings_panel() -> void:
	if is_instance_valid(_reef_shop_panel):
		_reef_shop_panel.visible = false
	if is_instance_valid(_reef_options_panel):
		_reef_options_panel.visible = false
	if is_instance_valid(_reef_inventory_panel):
		_reef_inventory_panel.visible = false

	if is_instance_valid(_v11_settings_panel):
		var was_vis := _v11_settings_panel.visible
		_v11_settings_panel.queue_free()
		_v11_settings_panel = null
		if was_vis:
			return

	var parent_ui: Node = menu_layer if (in_cutscene_menu and is_instance_valid(menu_layer)) else (hud_layer if is_instance_valid(hud_layer) else self)
	var vp_rect := get_viewport().get_visible_rect().size if get_viewport() else Vector2(1280, 720)
	var panel := Panel.new()
	panel.name = "ReefSettingsScreen"
	panel.visible = true
	panel.position = Vector2(0, 0)
	panel.size = vp_rect
	panel.z_index = 105
	panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.05, 0.06, 0.08, 0.96), Color(0.22, 0.25, 0.30, 0.65), 0))
	parent_ui.add_child(panel)
	_v11_settings_panel = panel

	# Верхняя полоса: < НАЗАД | НАСТРОЙКИ | СБРОСИТЬ
	var top_bar := Panel.new()
	top_bar.position = Vector2(0, 0)
	top_bar.size = Vector2(vp_rect.x, 48)
	top_bar.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.08, 0.11, 0.98), Color(0.85, 0.35, 0.14, 0.45), 0))
	panel.add_child(top_bar)

	var back_btn := Button.new()
	back_btn.position = Vector2(18, 8)
	back_btn.size = Vector2(118, 32)
	back_btn.text = "< НАЗАД"
	back_btn.add_theme_font_size_override("font_size", 12)
	back_btn.pressed.connect(func():
		if is_instance_valid(_v11_settings_panel):
			_v11_settings_panel.visible = false
	)
	top_bar.add_child(back_btn)

	var title_lbl := Label.new()
	title_lbl.text = "НАСТРОЙКИ"
	title_lbl.position = Vector2(vp_rect.x * 0.5 - 64, 13)
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", Color(0.98, 0.98, 1.0))
	top_bar.add_child(title_lbl)

	var reset_btn := Button.new()
	reset_btn.position = Vector2(vp_rect.x - 136, 8)
	reset_btn.size = Vector2(118, 32)
	reset_btn.text = "СБРОСИТЬ"
	reset_btn.add_theme_font_size_override("font_size", 12)
	reset_btn.pressed.connect(func():
		_reef_vol_master = 100.0
		_reef_vol_combat = 100.0
		_reef_vol_env = 100.0
		_reef_vol_ui = 100.0
		_reef_vol_voice = 100.0
		_apply_reef_audio_volumes()
		if get_viewport():
			get_viewport().scaling_3d_scale = 0.72
		if is_instance_valid(fps_cam):
			fps_cam.fov = 74.0
		if is_instance_valid(_v11_settings_panel):
			_v11_settings_panel.visible = false
		_toggle_settings_panel()
	)
	top_bar.add_child(reset_btn)

	# Левая колонка категорий: ЗВУК, ГРАФИКА, УПРАВЛЕНИЕ, ИГРА, ОБ ИГРЕ
	var left_col := Panel.new()
	left_col.position = Vector2(18, 62)
	left_col.size = Vector2(188, vp_rect.y - 78)
	left_col.add_theme_stylebox_override("panel", _make_rust_box(Color(0.08, 0.09, 0.12, 0.90), Color(0.25, 0.28, 0.34, 0.55), 4))
	panel.add_child(left_col)

	var right_area := Control.new()
	right_area.position = Vector2(220, 62)
	right_area.size = Vector2(vp_rect.x - 238, vp_rect.y - 78)
	panel.add_child(right_area)

	var tabs: Array = [
		{ "id": "audio", "label": "ЗВУК" },
		{ "id": "graphics", "label": "ГРАФИКА" },
		{ "id": "controls", "label": "УПРАВЛЕНИЕ" },
		{ "id": "game", "label": "ИГРА" },
		{ "id": "about", "label": "ОБ ИГРЕ" },
	]
	for ti in range(tabs.size()):
		var td: Dictionary = tabs[ti]
		var tid := str(td["id"])
		var is_sel := (_reef_settings_tab == tid)
		var row_c := Control.new()
		row_c.position = Vector2(8, 12 + ti * 46)
		row_c.size = Vector2(172, 36)
		left_col.add_child(row_c)
		if is_sel:
			var ind := ColorRect.new()
			ind.color = Color(0.96, 0.34, 0.12, 1.0)
			ind.position = Vector2(0, 4)
			ind.size = Vector2(3, 28)
			row_c.add_child(ind)
		var tb := Button.new()
		tb.position = Vector2(10, 0)
		tb.size = Vector2(160, 36)
		tb.text = str(td["label"])
		tb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tb.add_theme_font_size_override("font_size", 12)
		tb.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0) if is_sel else Color(0.76, 0.79, 0.84))
		tb.pressed.connect(func():
			_reef_settings_tab = tid
			if is_instance_valid(_v11_settings_panel):
				_v11_settings_panel.visible = false
			_toggle_settings_panel()
		)
		row_c.add_child(tb)

	# Контент выбранной вкладки справа
	var w := right_area.size.x
	if _reef_settings_tab == "audio":
		var sec_lbl := Label.new()
		sec_lbl.text = "ГРОМКОСТЬ"
		sec_lbl.position = Vector2(8, 4)
		sec_lbl.add_theme_font_size_override("font_size", 12)
		sec_lbl.add_theme_color_override("font_color", Color(0.95, 0.36, 0.14))
		right_area.add_child(sec_lbl)

		var vol_specs: Array = [
			{ "key": "master", "title": "Общая громкость", "val": _reef_vol_master, "x": 8, "y": 28 },
			{ "key": "combat", "title": "Бой и действия", "val": _reef_vol_combat, "x": w * 0.5 + 6, "y": 28 },
			{ "key": "env", "title": "Окружение", "val": _reef_vol_env, "x": 8, "y": 96 },
			{ "key": "ui", "title": "Интерфейс", "val": _reef_vol_ui, "x": w * 0.5 + 6, "y": 96 },
			{ "key": "voice", "title": "Голос игроков", "val": _reef_vol_voice, "x": 8, "y": 164 },
		]
		var card_w := int(w * 0.5 - 14)
		for vs in vol_specs:
			var card := Panel.new()
			card.position = Vector2(float(vs["x"]), float(vs["y"]))
			card.size = Vector2(card_w, 58)
			card.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.12, 0.15, 0.92), Color(0.26, 0.29, 0.34, 0.55), 3))
			right_area.add_child(card)

			var n_lbl := Label.new()
			n_lbl.text = str(vs["title"])
			n_lbl.position = Vector2(10, 6)
			n_lbl.add_theme_font_size_override("font_size", 11)
			card.add_child(n_lbl)

			var p_lbl := Label.new()
			var init_v := float(vs["val"])
			p_lbl.text = "%d %%" % int(round(init_v))
			p_lbl.position = Vector2(card_w - 52, 6)
			p_lbl.add_theme_font_size_override("font_size", 11)
			card.add_child(p_lbl)

			var sl := HSlider.new()
			sl.min_value = 0.0
			sl.max_value = 100.0
			sl.step = 1.0
			sl.value = init_v
			sl.position = Vector2(10, 30)
			sl.size = Vector2(card_w - 20, 18)
			var vkey := str(vs["key"])
			sl.value_changed.connect(func(new_val: float):
				p_lbl.text = "%d %%" % int(round(new_val))
				if vkey == "master":
					_reef_vol_master = new_val
					_apply_reef_audio_volumes()
				elif vkey == "combat":
					_reef_vol_combat = new_val
				elif vkey == "env":
					_reef_vol_env = new_val
				elif vkey == "ui":
					_reef_vol_ui = new_val
				elif vkey == "voice":
					_reef_vol_voice = new_val
			)
			card.add_child(sl)

		var mus_lbl := Label.new()
		mus_lbl.text = "МУЗЫКА"
		mus_lbl.position = Vector2(8, 232)
		mus_lbl.add_theme_font_size_override("font_size", 12)
		mus_lbl.add_theme_color_override("font_color", Color(0.95, 0.36, 0.14))
		right_area.add_child(mus_lbl)

		for mi in range(2):
			var mcard := Panel.new()
			mcard.position = Vector2(8.0 + float(mi) * (float(card_w) + 12.0), 254)
			mcard.size = Vector2(card_w, 44)
			mcard.add_theme_stylebox_override("panel", _make_rust_box(Color(0.11, 0.12, 0.15, 0.92), Color(0.26, 0.29, 0.34, 0.55), 3))
			right_area.add_child(mcard)
			var ml := Label.new()
			ml.text = "Музыка в меню" if mi == 0 else "Музыка на острове"
			ml.position = Vector2(10, 12)
			ml.add_theme_font_size_override("font_size", 11)
			mcard.add_child(ml)
			var soon := Label.new()
			soon.text = "СКОРО"
			soon.position = Vector2(card_w - 58, 12)
			soon.add_theme_font_size_override("font_size", 10)
			soon.add_theme_color_override("font_color", Color(0.75, 0.78, 0.84))
			mcard.add_child(soon)
	elif _reef_settings_tab == "graphics":
		var res_scales := [0.65, 0.78, 0.90, 1.0]
		var fps_btn := Button.new()
		fps_btn.position = Vector2(8, 8)
		fps_btn.size = Vector2(w - 16, 36)
		var cur_s := get_viewport().scaling_3d_scale if get_viewport() else 0.78
		fps_btn.text = "РАЗРЕШЕНИЕ ЭКРАНА (3D): %.0f%%" % (cur_s * 100.0)
		fps_btn.pressed.connect(func():
			if get_viewport():
				var cur := get_viewport().scaling_3d_scale
				var best_i := 0
				var best_d := 999.0
				for ri in range(res_scales.size()):
					var d := absf(cur - res_scales[ri])
					if d < best_d:
						best_d = d
						best_i = ri
				var ns: float = res_scales[(best_i + 1) % res_scales.size()]
				get_viewport().scaling_3d_scale = ns
				fps_btn.text = "РАЗРЕШЕНИЕ ЭКРАНА (3D): %.0f%%" % (ns * 100.0)
		)
		right_area.add_child(fps_btn)

		var dist_names := ["БЛИЗКАЯ (160м)", "СРЕДНЯЯ (260м)", "ДАЛЬНЯЯ (440м)"]
		var dist_btn := Button.new()
		dist_btn.position = Vector2(8, 50)
		dist_btn.size = Vector2(w - 16, 36)
		dist_btn.text = "ДАЛЬНОСТЬ ПРОРИСОВКИ: %s" % dist_names[_reef_view_dist_mode]
		dist_btn.pressed.connect(func():
			_apply_reef_view_distance((_reef_view_dist_mode + 1) % 3)
			dist_btn.text = "ДАЛЬНОСТЬ ПРОРИСОВКИ: %s" % dist_names[_reef_view_dist_mode]
		)
		right_area.add_child(dist_btn)

		var sh_names := ["НЕТ", "ПЯТНО", "ПОЛНЫЕ"]
		var sh_btn := Button.new()
		sh_btn.position = Vector2(8, 92)
		sh_btn.size = Vector2(w - 16, 36)
		sh_btn.text = "ТЕНИ: %s" % sh_names[_reef_shadow_mode]
		sh_btn.pressed.connect(func():
			_apply_reef_shadow_mode((_reef_shadow_mode + 1) % 3)
			sh_btn.text = "ТЕНИ: %s" % sh_names[_reef_shadow_mode]
		)
		right_area.add_child(sh_btn)

		var fov_btn := Button.new()
		fov_btn.position = Vector2(8, 134)
		fov_btn.size = Vector2(w - 16, 36)
		var cur_fov := fps_cam.fov if is_instance_valid(fps_cam) else 74.0
		fov_btn.text = "УГОЛ ОБЗОРА (FOV): %d" % int(round(cur_fov))
		fov_btn.pressed.connect(func():
			if is_instance_valid(fps_cam):
				var nf := 90.0 if fps_cam.fov < 82.0 else 74.0
				fps_cam.fov = nf
				fov_btn.text = "УГОЛ ОБЗОРА (FOV): %d" % int(round(nf))
		)
		right_area.add_child(fov_btn)
	elif _reef_settings_tab == "controls":
		var edit_btn := Button.new()
		edit_btn.position = Vector2(8, 12)
		edit_btn.size = Vector2(w - 16, 42)
		edit_btn.text = "РЕДАКТИРОВАТЬ КНОПКИ (ФОН ТЁМНЫХ ДЖУНГЛЕЙ)"
		edit_btn.pressed.connect(_open_reef_button_editor)
		right_area.add_child(edit_btn)

		var lay_btn := Button.new()
		lay_btn.position = Vector2(8, 62)
		lay_btn.size = Vector2(w - 16, 40)
		lay_btn.text = "РАСКЛАДКА КНОПОК HUD: ВАРИАНТ %d" % (_v29_hud_layout_idx + 1)
		lay_btn.pressed.connect(func():
			_v29_hud_layout_idx = (_v29_hud_layout_idx + 1) % 3
			lay_btn.text = "РАСКЛАДКА КНОПОК HUD: ВАРИАНТ %d" % (_v29_hud_layout_idx + 1)
		)
		right_area.add_child(lay_btn)
	elif _reef_settings_tab == "game":
		var ads_b := Button.new()
		ads_b.position = Vector2(8, 12)
		ads_b.size = Vector2(w - 16, 40)
		ads_b.text = "РЕЖИМ ПРИЦЕЛА: %s" % ("ВКЛ" if _v11_ads_active else "ВЫКЛ")
		ads_b.pressed.connect(func():
			_v11_toggle_ads()
			ads_b.text = "РЕЖИМ ПРИЦЕЛА: %s" % ("ВКЛ" if _v11_ads_active else "ВЫКЛ")
		)
		right_area.add_child(ads_b)
	else:
		var info_lbl := Label.new()
		info_lbl.text = "DEAD REEF  •  GODOT 4.8  •  GL COMPATIBILITY\nСкин: %s  •  Игрок: %s" % [selected_menu_skin_id, player_nick]
		info_lbl.position = Vector2(12, 16)
		info_lbl.add_theme_font_size_override("font_size", 12)
		right_area.add_child(info_lbl)
var _reef_minimap_box: Panel = null
var _reef_minimap_canvas: Control = null
var _reef_minimap_accum: float = 0.0

func _ensure_reef_minimap_ui() -> void:
	if not is_instance_valid(hud_root):
		return
	if is_instance_valid(_reef_minimap_box):
		return
	var mm_panel := Panel.new()
	mm_panel.name = "TopLeftMiniMap"
	mm_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	mm_panel.position = Vector2(14, 14)
	mm_panel.size = Vector2(138, 138)
	mm_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mm_panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.06, 0.08, 0.11, 0.84), Color(0.88, 0.44, 0.18, 0.85), 6))
	hud_root.add_child(mm_panel)
	_reef_minimap_box = mm_panel

	var canvas := Control.new()
	canvas.position = Vector2(6, 6)
	canvas.size = Vector2(126, 126)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_draw_reef_minimap.bind(canvas))
	mm_panel.add_child(canvas)
	_reef_minimap_canvas = canvas

func _draw_reef_minimap(canvas: Control) -> void:
	if not is_instance_valid(canvas):
		return
	var sz: Vector2 = canvas.size
	var half_w := sz.x * 0.5
	var half_h := sz.y * 0.5
	var center := Vector2(half_w, half_h)
	var world_radius := 180.0

	# Фон океана и круг острова
	canvas.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.06, 0.14, 0.22, 0.92))
	canvas.draw_circle(center, minf(half_w, half_h) * 0.82, Color(0.18, 0.27, 0.16, 0.85))
	canvas.draw_arc(center, minf(half_w, half_h) * 0.82, 0.0, TAU, 28, Color(0.76, 0.66, 0.42, 0.55), 1.5)

	# Безопасная зона (зелёный круг)
	var safe_rel := (SAFE_ZONE_POS / world_radius) * (minf(half_w, half_h) * 0.82)
	var safe_pt := center + safe_rel
	canvas.draw_circle(safe_pt, 4.5, Color(0.22, 0.92, 0.45, 0.9))

	# Грузовое судно / корабль (если активен)
	if is_instance_valid(cargo_ship_node):
		var ship_v2 := Vector2(cargo_ship_node.global_position.x, cargo_ship_node.global_position.z)
		var ship_pt := center + (ship_v2 / world_radius) * (minf(half_w, half_h) * 0.82)
		canvas.draw_circle(ship_pt, 3.8, Color(1.0, 0.35, 0.22, 0.95))

	# Игрок и направление взгляда
	if is_instance_valid(player_body):
		var p_v2 := Vector2(player_body.global_position.x, player_body.global_position.z)
		var p_pt := center + (p_v2 / world_radius) * (minf(half_w, half_h) * 0.82)
		p_pt.x = clampf(p_pt.x, 5.0, sz.x - 5.0)
		p_pt.y = clampf(p_pt.y, 5.0, sz.y - 5.0)

		var yaw := 0.0
		if is_instance_valid(fps_cam):
			yaw = fps_cam.global_rotation.y
		else:
			yaw = player_body.global_rotation.y
		var fwd := Vector2(-sin(yaw), -cos(yaw))
		var tip := p_pt + fwd * 9.0
		var left_pt := p_pt + fwd.rotated(2.35) * 5.0
		var right_pt := p_pt + fwd.rotated(-2.35) * 5.0
		canvas.draw_colored_polygon(PackedVector2Array([tip, left_pt, right_pt]), Color(1.0, 0.84, 0.22, 1.0))

func _update_reef_minimap(delta: float) -> void:
	if not is_instance_valid(hud_root):
		return
	if not is_instance_valid(_reef_minimap_box):
		_ensure_reef_minimap_ui()
	if not is_instance_valid(_reef_minimap_box):
		return
	var show_mm := gameplay_active and not cutscene_active and not is_dead
	_reef_minimap_box.visible = show_mm
	if not show_mm:
		return
	_reef_minimap_accum += delta
	if _reef_minimap_accum < 0.12:
		return
	_reef_minimap_accum = 0.0
	if is_instance_valid(_reef_minimap_canvas):
		_reef_minimap_canvas.queue_redraw()

func _v11_init_extras() -> void:
	if not is_instance_valid(hud_root): return

	# Расширенный прицел
	_v11_crosshair = Control.new()
	_v11_crosshair.set_anchors_preset(Control.PRESET_CENTER)
	_v11_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(_v11_crosshair)

	var dot := ColorRect.new()
	dot.color = Color(1.0, 0.22, 0.14, 0.96)
	dot.size = Vector2(6, 6)
	dot.position = Vector2(-3, -3)
	_v11_crosshair.add_child(dot)

	var bars: Array = [
		Rect2(Vector2(-3, -30), Vector2(6, 18)),
		Rect2(Vector2(-3, 12), Vector2(6, 18)),
		Rect2(Vector2(-30, -3), Vector2(18, 6)),
		Rect2(Vector2(12, -3), Vector2(18, 6)),
		Rect2(Vector2(-24, -24), Vector2(9, 2)),
		Rect2(Vector2(-24, -24), Vector2(2, 9)),
		Rect2(Vector2(15, -24), Vector2(9, 2)),
		Rect2(Vector2(22, -24), Vector2(2, 9)),
		Rect2(Vector2(-24, 22), Vector2(9, 2)),
		Rect2(Vector2(-24, 15), Vector2(2, 9)),
		Rect2(Vector2(15, 22), Vector2(9, 2)),
		Rect2(Vector2(22, 15), Vector2(2, 9)),
	]
	for r in bars:
		var sh := ColorRect.new()
		sh.color = Color(0.0, 0.0, 0.0, 0.78)
		sh.size = r.size + Vector2(2, 2)
		sh.position = r.position - Vector2(1, 1)
		_v11_crosshair.add_child(sh)

		var fg := ColorRect.new()
		fg.color = Color(1.0, 1.0, 1.0, 0.95)
		fg.size = r.size
		fg.position = r.position
		_v11_crosshair.add_child(fg)

	_v11_scope8x_vignette = ColorRect.new()
	_v11_scope8x_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_v11_scope8x_vignette.color = Color(0.0, 0.0, 0.0, 0.0)
	_v11_scope8x_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(_v11_scope8x_vignette)

	# Кнопка прицеливания (иконка прицела)
	_v11_ads_btn = _make_icon_btn("aim", Vector2(0, 0), Vector2(46, 46), Color(0.14, 0.16, 0.20, 0.92), Color(0.95, 0.55, 0.20, 0.90), 8)
	_v11_ads_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_v11_ads_btn.position = Vector2(-176, -186)
	_v11_ads_btn.pressed.connect(_v11_toggle_ads)
	hud_root.add_child(_v11_ads_btn)

	# Кнопка настроек в матче (три полоски)
	var hud_cfg_btn := _make_icon_btn("menu", Vector2(0, 0), Vector2(38, 38), Color(0.14, 0.16, 0.20, 0.92), Color(0.95, 0.55, 0.20, 0.90), 5)
	hud_cfg_btn.pressed.connect(_toggle_settings_panel)
	hud_root.add_child(hud_cfg_btn)

	# Кнопка смены обвеса прицела ("🔭 Мушка / Коллиматор / 8x")

	# Быстрая кнопка запуска ракеты РПГ (создаём безопасно, если ещё не создана)
	if not is_instance_valid(_v11_rpg_btn):
		_v11_rpg_btn = Button.new()
		_v11_rpg_btn.text = "RPG"
		_v11_rpg_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		_v11_rpg_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.24, 0.10, 0.08, 0.94), Color(1.0, 0.42, 0.16, 0.92), 5))
		_v11_rpg_btn.pressed.connect(_v11_fire_rpg_rocket)
		hud_root.add_child(_v11_rpg_btn)
	_v11_rpg_btn.position = Vector2(-446, 10)
	_v11_rpg_btn.size = Vector2(78, 38)

	# Панель настроек прямо из ХУДа / меню
	_v11_settings_panel = Panel.new()
	_v11_settings_panel.visible = false
	_v11_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	_v11_settings_panel.position = Vector2(-190, -135)
	_v11_settings_panel.size = Vector2(380, 270)
	_v11_settings_panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.08, 0.09, 0.11, 0.97), Color(0.92, 0.40, 0.18, 0.95)))
	hud_root.add_child(_v11_settings_panel)

	var st_lbl := Label.new()
	st_lbl.text = "НАСТРОЙКИ ГРАФИКИ И УПРАВЛЕНИЯ"
	st_lbl.position = Vector2(16, 14)
	_v11_settings_panel.add_child(st_lbl)

	var fov_toggle := Button.new()
	fov_toggle.position = Vector2(16, 54)
	fov_toggle.size = Vector2(348, 38)
	fov_toggle.text = "FOV: 74 / 90"
	fov_toggle.pressed.connect(func():
		if is_instance_valid(fps_cam):
			fps_cam.fov = 90.0 if fps_cam.fov < 82.0 else 74.0
	)
	_v11_settings_panel.add_child(fov_toggle)

	var sfx_toggle := Button.new()
	sfx_toggle.position = Vector2(16, 102)
	sfx_toggle.size = Vector2(348, 38)
	sfx_toggle.text = "ЗВУК (SFX): ВКЛ / ВЫКЛ"
	sfx_toggle.pressed.connect(func():
		var bus_idx: int = AudioServer.get_bus_index("Master")
		var now_muted: bool = not AudioServer.is_bus_mute(bus_idx)
		AudioServer.set_bus_mute(bus_idx, now_muted)
		if is_instance_valid(action_feed_lbl):
			action_feed_lbl.text = "SFX: %s" % ("OFF" if now_muted else "ON")
	)
	_v11_settings_panel.add_child(sfx_toggle)

	var close_st := Button.new()
	close_st.position = Vector2(16, 214)
	close_st.size = Vector2(348, 38)
	close_st.text = "✖ ЗАКРЫТЬ"
	close_st.pressed.connect(func(): _v11_settings_panel.visible = false)
	_v11_settings_panel.add_child(close_st)

func _get_weapon_slot_state(item_id: String) -> Dictionary:
	if not _reef_weapon_slots.has(item_id):
		_reef_weapon_slots[item_id] = { "optic": "none", "muzzle": "none", "under": "none" }
	return _reef_weapon_slots[item_id]

func _open_reef_weapon_slots_panel() -> void:
	if is_instance_valid(_reef_weapon_slots_panel):
		_reef_weapon_slots_panel.queue_free()
		_reef_weapon_slots_panel = null

	var held: Dictionary = hotbar_items[active_hb_slot] if (active_hb_slot >= 0 and active_hb_slot < hotbar_items.size()) else {}
	var wid := str(held.get("id", "ak47"))
	if str(held.get("type", "")) != "gun":
		wid = "ak47"

	var st: Dictionary = _get_weapon_slot_state(wid)
	var parent_ui: Node = hud_layer if is_instance_valid(hud_layer) else (menu_layer if is_instance_valid(menu_layer) else self)

	var p := Panel.new()
	p.name = "ReefWeaponSlotsPanel"
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.position = Vector2(-235, -145)
	p.size = Vector2(470, 290)
	p.z_index = 112
	p.add_theme_stylebox_override("panel", _make_rust_box(Color(0.08, 0.10, 0.14, 0.97), Color(0.95, 0.52, 0.18, 0.95), 6))
	parent_ui.add_child(p)
	_reef_weapon_slots_panel = p

	var hdr := Label.new()
	hdr.text = "СЛОТЫ ОРУЖИЯ • %s" % wid.to_upper()
	hdr.position = Vector2(16, 14)
	hdr.add_theme_font_size_override("font_size", 14)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.82, 0.38))
	p.add_child(hdr)

	# Слот 1: Оптика
	var l_opt := Label.new()
	l_opt.text = "1. СЛОТ ОПТИКИ: %s" % str(st.get("optic", "none")).to_upper()
	l_opt.position = Vector2(16, 48)
	l_opt.add_theme_font_size_override("font_size", 11)
	p.add_child(l_opt)

	var b_opt := Button.new()
	b_opt.position = Vector2(240, 42)
	b_opt.size = Vector2(210, 30)
	b_opt.text = "СМЕНИТЬ ОПТИКУ (СТОК/HOLO/8X)"
	b_opt.add_theme_font_size_override("font_size", 10)
	b_opt.pressed.connect(func():
		var order := ["none", "holo", "8x"]
		var idx := order.find(str(st.get("optic", "none")))
		st["optic"] = order[(idx + 1) % order.size()]
		_v11_attach_scopes(wid)
		_open_reef_weapon_slots_panel()
	)
	p.add_child(b_opt)

	# Слот 2: Дуло
	var l_muz := Label.new()
	l_muz.text = "2. СЛОТ ДУЛА: %s" % str(st.get("muzzle", "none")).to_upper()
	l_muz.position = Vector2(16, 92)
	l_muz.add_theme_font_size_override("font_size", 11)
	p.add_child(l_muz)

	var b_muz := Button.new()
	b_muz.position = Vector2(240, 86)
	b_muz.size = Vector2(210, 30)
	b_muz.text = "СМЕНИТЬ ДУЛО (СТОК/ГЛУШИТЕЛЬ/ТОРМОЗ)"
	b_muz.add_theme_font_size_override("font_size", 10)
	b_muz.pressed.connect(func():
		var order := ["none", "suppressor", "brake"]
		var idx := order.find(str(st.get("muzzle", "none")))
		st["muzzle"] = order[(idx + 1) % order.size()]
		_v11_attach_scopes(wid)
		_open_reef_weapon_slots_panel()
	)
	p.add_child(b_muz)

	# Слот 3: Цевьё (Рукоятка / ЛЦУ)
	var l_und := Label.new()
	l_und.text = "3. СЛОТ ЦЕВЬЯ: %s" % str(st.get("under", "none")).to_upper()
	l_und.position = Vector2(16, 136)
	l_und.add_theme_font_size_override("font_size", 11)
	p.add_child(l_und)

	var b_und := Button.new()
	b_und.position = Vector2(240, 130)
	b_und.size = Vector2(210, 30)
	b_und.text = "СМЕНИТЬ ЦЕВЬЁ (СТОК/РУКОЯТКА/ЛАЗЕР)"
	b_und.add_theme_font_size_override("font_size", 10)
	b_und.pressed.connect(func():
		var order := ["none", "grip", "laser"]
		var idx := order.find(str(st.get("under", "none")))
		st["under"] = order[(idx + 1) % order.size()]
		_v11_attach_scopes(wid)
		_open_reef_weapon_slots_panel()
	)
	p.add_child(b_und)

	var close_b := Button.new()
	close_b.position = Vector2(16, 238)
	close_b.size = Vector2(438, 34)
	close_b.text = "ЗАКРЫТЬ"
	close_b.pressed.connect(func():
		if is_instance_valid(_reef_weapon_slots_panel):
			_reef_weapon_slots_panel.visible = false
	)
	p.add_child(close_b)

func _v11_attach_scopes(item_id: String) -> void:
	_v11_holo_node = null
	_v11_scope8x_node = null
	if not is_instance_valid(hand_holder): return
	if item_id in ["ak47", "mp5", "smg", "revolver", "bolt", "semi"]:
		var m_gun: Material = _shared_mats.get("gunmetal", StandardMaterial3D.new())

		_v11_holo_node = Node3D.new()
		_v11_holo_node.name = "HoloSight"
		_v11_holo_node.position = Vector3(0.0, 0.112, -0.22)
		_v11_holo_node.visible = (_v11_ads_active or _v11_scope_idx == 1)

		var m_holo_body := StandardMaterial3D.new()
		m_holo_body.albedo_color = Color(0.16, 0.17, 0.19)
		m_holo_body.metallic = 0.65
		m_holo_body.roughness = 0.42

		var m_holo_pad := StandardMaterial3D.new()
		m_holo_pad.albedo_color = Color(0.32, 0.28, 0.18)
		m_holo_pad.metallic = 0.35
		m_holo_pad.roughness = 0.55

		var h_base := MeshInstance3D.new()
		var h_bm := BoxMesh.new(); h_bm.size = Vector3(0.088, 0.036, 0.105)
		h_base.mesh = h_bm; h_base.position = Vector3(0.0, -0.026, 0.0); h_base.material_override = m_holo_body
		h_base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_v11_holo_node.add_child(h_base)

		var pad_m := BoxMesh.new(); pad_m.size = Vector3(0.024, 0.016, 0.014)
		for px in [-0.024, 0.024]:
			var pad := MeshInstance3D.new()
			pad.mesh = pad_m; pad.position = Vector3(px, -0.028, 0.054); pad.material_override = m_holo_pad
			pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_v11_holo_node.add_child(pad)

		var side_m := BoxMesh.new(); side_m.size = Vector3(0.011, 0.068, 0.092)
		var h_left := MeshInstance3D.new()
		h_left.mesh = side_m; h_left.position = Vector3(-0.040, 0.024, 0.0); h_left.material_override = m_holo_body
		h_left.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_v11_holo_node.add_child(h_left)

		var h_right := MeshInstance3D.new()
		h_right.mesh = side_m; h_right.position = Vector3(0.040, 0.024, 0.0); h_right.material_override = m_holo_body
		h_right.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_v11_holo_node.add_child(h_right)

		var top_m := BoxMesh.new(); top_m.size = Vector3(0.092, 0.011, 0.092)
		var h_top := MeshInstance3D.new()
		h_top.mesh = top_m; h_top.position = Vector3(0.0, 0.062, 0.0); h_top.material_override = m_holo_body
		h_top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_v11_holo_node.add_child(h_top)

		var ret_mat := StandardMaterial3D.new()
		ret_mat.albedo_color = Color(0.22, 1.0, 0.35)
		ret_mat.emission_enabled = true
		ret_mat.emission = Color(0.22, 1.0, 0.35)
		ret_mat.emission_energy_multiplier = 4.2

		var ring_m := TorusMesh.new()
		ring_m.inner_radius = 0.011
		ring_m.outer_radius = 0.0145
		ring_m.rings = 16
		ring_m.ring_segments = 10
		var h_ring := MeshInstance3D.new()
		h_ring.mesh = ring_m; h_ring.rotation.x = PI * 0.5; h_ring.position = Vector3(0.0, 0.026, -0.005); h_ring.material_override = ret_mat
		h_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_v11_holo_node.add_child(h_ring)

		var ret_dot := MeshInstance3D.new()
		var rdm := SphereMesh.new(); rdm.radius = 0.0045; rdm.height = 0.009; rdm.radial_segments = 8; rdm.rings = 5
		ret_dot.mesh = rdm; ret_dot.position = Vector3(0.0, 0.026, -0.005); ret_dot.material_override = ret_mat
		ret_dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_v11_holo_node.add_child(ret_dot)

		if is_instance_valid(active_hand_model):
			active_hand_model.add_child(_v11_holo_node)
		else:
			hand_holder.add_child(_v11_holo_node)

		_v11_scope8x_node = Node3D.new()
		_v11_scope8x_node.name = "Scope8x"
		_v11_scope8x_node.position = Vector3(0.0, 0.12, -0.28)
		_v11_scope8x_node.visible = (_v11_scope_idx == 2)
		var tube := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.032
		tm.bottom_radius = 0.032
		tm.height = 0.25
		tube.mesh = tm
		tube.rotation_degrees.x = 90.0
		tube.material_override = m_gun
		_v11_scope8x_node.add_child(tube)
		if is_instance_valid(active_hand_model):
			active_hand_model.add_child(_v11_scope8x_node)
		else:
			hand_holder.add_child(_v11_scope8x_node)

	if is_instance_valid(active_hand_model):
		var st_s: Dictionary = _get_weapon_slot_state(item_id)
		var m_gun_s: Material = _shared_mats.get("gunmetal", StandardMaterial3D.new())
		var m_wood_s: Material = _shared_mats.get("wood", StandardMaterial3D.new())
		var m_las_s := StandardMaterial3D.new()
		m_las_s.albedo_color = Color(0.12, 1.0, 0.25)
		m_las_s.emission_enabled = true
		m_las_s.emission = Color(0.12, 1.0, 0.25)
		m_las_s.emission_energy_multiplier = 3.5

		var opt_m := str(st_s.get("optic", "none"))
		if opt_m != "none":
			var sc_box := MeshInstance3D.new()
			var sbm := BoxMesh.new()
			sbm.size = Vector3(0.056, 0.048, 0.22 if opt_m == "8x" else 0.09)
			sc_box.mesh = sbm
			sc_box.position = Vector3(0.0, 0.11, -0.18)
			sc_box.material_override = m_gun_s
			sc_box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			active_hand_model.add_child(sc_box)

		var muz_m := str(st_s.get("muzzle", "none"))
		if muz_m != "none":
			var mz_node := MeshInstance3D.new()
			var mzm := CylinderMesh.new()
			mzm.top_radius = 0.028 if muz_m == "suppressor" else 0.032
			mzm.bottom_radius = 0.028 if muz_m == "suppressor" else 0.032
			mzm.height = 0.24 if muz_m == "suppressor" else 0.09
			mzm.radial_segments = 8
			mz_node.mesh = mzm
			mz_node.rotation.x = PI * 0.5
			mz_node.position = Vector3(0.0, 0.015, -0.78 if muz_m == "suppressor" else -0.70)
			mz_node.material_override = m_gun_s
			mz_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			active_hand_model.add_child(mz_node)

		var und_m := str(st_s.get("under", "none"))
		if und_m == "grip":
			var grp := MeshInstance3D.new()
			var gbm := BoxMesh.new()
			gbm.size = Vector3(0.042, 0.11, 0.052)
			grp.mesh = gbm
			grp.position = Vector3(0.0, -0.085, -0.44)
			grp.rotation.x = 0.22
			grp.material_override = m_wood_s
			grp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			active_hand_model.add_child(grp)
		elif und_m == "laser":
			var lsr := MeshInstance3D.new()
			var lbm := BoxMesh.new()
			lbm.size = Vector3(0.032, 0.032, 0.11)
			lsr.mesh = lbm
			lsr.position = Vector3(0.045, 0.015, -0.46)
			lsr.material_override = m_las_s
			lsr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			active_hand_model.add_child(lsr)

func _v11_cycle_scope() -> void:
	_v11_scope_idx = (_v11_scope_idx + 1) % 3
	var names := ["Мушка", "Коллиматор", "8x Оптика"]
	if is_instance_valid(_v11_scope_btn):
		_v11_scope_btn.text = names[_v11_scope_idx]
	if is_instance_valid(_v11_holo_node):
		_v11_holo_node.visible = (_v11_scope_idx == 1)
	if is_instance_valid(_v11_scope8x_node):
		_v11_scope8x_node.visible = (_v11_scope_idx == 2)
	_v11_sync_vignette()

func _v11_toggle_ads() -> void:
	_v11_ads_active = not _v11_ads_active
	if _v11_ads_active and _v11_scope_idx == 0:
		_v11_scope_idx = 1
		if is_instance_valid(_v11_scope_btn):
			_v11_scope_btn.text = "Коллиматор"
	if is_instance_valid(_v11_holo_node):
		_v11_holo_node.visible = (_v11_ads_active and _v11_scope_idx != 2) or (_v11_scope_idx == 1)
	if is_instance_valid(_v11_scope8x_node):
		_v11_scope8x_node.visible = (_v11_scope_idx == 2)
	if is_instance_valid(_v11_ads_btn):
		if _v11_ads_active:
			_v11_ads_btn.modulate = Color(1.0, 0.65, 0.35, 1.0)
		else:
			_v11_ads_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_v11_sync_vignette()

func _v11_sync_vignette() -> void:
	if is_instance_valid(_v11_scope8x_vignette):
		var show_8x: bool = (_v11_ads_active and _v11_scope_idx == 2)
		_v11_scope8x_vignette.color = Color(0.0, 0.0, 0.0, 0.68 if show_8x else 0.0)

func _v11_fire_rpg_rocket() -> void:
	if not is_instance_valid(fps_cam): return
	_play_sfx(0.32, 260.0, 75.0, 0.78, 0.75)
	cam_shake = minf(1.0, cam_shake + 0.55)

	var rocket := Node3D.new()
	var start_pos := fps_cam.global_position - fps_cam.global_transform.basis.z * 1.15 - Vector3(0.0, 0.14, 0.0)
	var dir := -fps_cam.global_transform.basis.z.normalized()
	rocket.global_position = start_pos
	rocket.look_at(start_pos + dir * 10.0, Vector3.UP)
	add_child(rocket)

	var body := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.06
	bm.bottom_radius = 0.07
	bm.height = 0.52
	body.mesh = bm
	body.rotation_degrees.x = 90.0
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.22, 0.28, 0.18)
	body.material_override = bmat
	rocket.add_child(body)

	var flame := MeshInstance3D.new()
	var fm := SphereMesh.new()
	fm.radius = 0.12
	fm.height = 0.24
	flame.mesh = fm
	flame.position = Vector3(0.0, 0.0, 0.34)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(1.0, 0.65, 0.15, 0.95)
	fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fmat.emission_enabled = true
	fmat.emission = Color(1.0, 0.48, 0.08)
	fmat.emission_energy_multiplier = 4.5
	flame.material_override = fmat
	rocket.add_child(flame)

	_v11_rockets.append({ "node": rocket, "vel": dir * 42.0, "life": 3.5 })
	if is_instance_valid(action_feed_lbl):
		action_feed_lbl.text = "RPG ROCKET LAUNCHED!"

func _v11_process_tick(delta: float) -> void:
	_update_reef_minimap(delta)
	if is_instance_valid(fps_cam):
		var target_fov: float = 74.0
		if _v11_ads_active:
			if _v11_scope_idx == 2:
				target_fov = 15.0
			elif _v11_scope_idx == 1:
				target_fov = 44.0
			else:
				target_fov = 54.0
		fps_cam.fov = lerpf(fps_cam.fov, target_fov, minf(1.0, delta * 14.0))

	if is_instance_valid(hand_holder) and not build_mode_active:
		var base_target := Vector3(0.0, -0.14, -0.34) if _v11_ads_active else HAND_BASE_POS
		hand_holder.position = hand_holder.position.lerp(base_target + Vector3(0.0, 0.0, recoil_z), minf(1.0, delta * 16.0))

	if is_instance_valid(_v11_crosshair):
		var spread: float = 0.52 if _v11_ads_active else (1.0 + clampf(cam_shake, 0.0, 1.0) * 0.75)
		_v11_crosshair.scale = _v11_crosshair.scale.lerp(Vector2.ONE * spread, minf(1.0, delta * 16.0))

	for ri in range(_v11_rockets.size() - 1, -1, -1):
		var r_item: Dictionary = _v11_rockets[ri]
		var r_node: Node3D = r_item["node"]
		if not is_instance_valid(r_node):
			_v11_rockets.remove_at(ri)
			continue
		var r_vel: Vector3 = r_item["vel"]
		r_vel.y -= 4.5 * delta
		r_node.global_position += r_vel * delta
		r_item["vel"] = r_vel
		var r_life: float = float(r_item["life"]) - delta
		r_item["life"] = r_life
		var gy: float = get_terrain_height(r_node.global_position.x, r_node.global_position.z)
		if r_node.global_position.y <= gy + 0.15 or r_life <= 0.0:
			_detonate_raid_c4(null, r_node.global_position)
			r_node.queue_free()
			_v11_rockets.remove_at(ri)

# === OXIDE SURVIVAL 3D V12 FULL CONFIG & WORLD TABLES ===

var _v17_armor_slots: Array = []

func _v17_build_armor_slots(parent_panel: Control = null) -> void:
	_v17_armor_slots.clear()
	for i in range(4):
		_v17_armor_slots.append({})
	if is_instance_valid(parent_panel):
		var armor_strip := HBoxContainer.new()
		armor_strip.position = Vector2(10, 192)
		armor_strip.size = Vector2(184, 36)
		armor_strip.add_theme_constant_override("separation", 4)
		parent_panel.add_child(armor_strip)
		for s_idx in range(4):
			var slot_btn := Button.new()
			slot_btn.custom_minimum_size = Vector2(42, 34)
			slot_btn.text = "Б%d" % (s_idx + 1)
			slot_btn.add_theme_font_size_override("font_size", 9)
			armor_strip.add_child(slot_btn)

func _v17_equip_armor_item(item_data: Dictionary, slot_idx: int = -1) -> void:
	if _v17_armor_slots.size() < 4:
		_v17_armor_slots.resize(4)
	var target_slot: int = slot_idx
	if target_slot < 0:
		var aid: String = str(item_data.get("id", "")).to_lower()
		if "helm" in aid or "hat" in aid or "cap" in aid or "head" in aid:
			target_slot = 0
		elif "chest" in aid or "vest" in aid or "jacket" in aid or "plate" in aid:
			target_slot = 1
		elif "pant" in aid or "leg" in aid or "trouser" in aid:
			target_slot = 2
		elif "boot" in aid or "shoe" in aid:
			target_slot = 3
		else:
			target_slot = 0
			for i in range(4):
				if _v17_armor_slots[i].is_empty():
					target_slot = i
					break
	if target_slot < 0 or target_slot >= 4:
		return
	_v17_armor_slots[target_slot] = item_data.duplicate()
	var bonus_arm: float = 0.0
	for it in _v17_armor_slots:
		if it is Dictionary and not it.is_empty():
			bonus_arm += float(it.get("armor_val", 15.0))
	armor_val = clampf(armor_val + bonus_arm * 0.25, 0.0, 100.0)
	if is_instance_valid(action_feed_lbl):
		action_feed_lbl.text = "НАДЕТА БРОНЯ: %s (СЛОТ %d)" % [str(item_data.get("name", "Броня")), target_slot + 1]
	_sync_vitals_ui()

var _v18_death_map_canvas: Control
var _v18_death_killer_lbl: Label
var _v18_death_coords_lbl: Label
var _v18_death_pos_3d: Vector3 = Vector3.ZERO


func _v18_build_death_screen() -> void:
	if not is_instance_valid(hud_root):
		return
	death_panel = Panel.new()
	death_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	death_panel.visible = false
	death_panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.05, 0.04, 0.04, 0.90), Color(0, 0, 0, 0), 0))
	hud_root.add_child(death_panel)

	var top_bar := Panel.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_LEFT)
	top_bar.position = Vector2(14, 10)
	top_bar.size = Vector2(760, 44)
	top_bar.add_theme_stylebox_override("panel", _make_rust_box(Color(0.12, 0.06, 0.05, 0.95), Color(0.88, 0.25, 0.16, 0.9), 3))
	death_panel.add_child(top_bar)

	death_reason_lbl = Label.new()
	death_reason_lbl.text = "YOU DIED"
	death_reason_lbl.position = Vector2(14, 10)
	death_reason_lbl.add_theme_font_size_override("font_size", 18)
	death_reason_lbl.add_theme_color_override("font_color", Color(1.0, 0.34, 0.24))
	top_bar.add_child(death_reason_lbl)

	_v18_death_killer_lbl = Label.new()
	_v18_death_killer_lbl.text = "УБИЛ: ---"
	_v18_death_killer_lbl.position = Vector2(140, 13)
	_v18_death_killer_lbl.add_theme_font_size_override("font_size", 12)
	_v18_death_killer_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.65))
	top_bar.add_child(_v18_death_killer_lbl)

	_v18_death_coords_lbl = Label.new()
	_v18_death_coords_lbl.text = "X: 0 / Z: 0"
	_v18_death_coords_lbl.position = Vector2(470, 13)
	_v18_death_coords_lbl.add_theme_font_size_override("font_size", 12)
	_v18_death_coords_lbl.add_theme_color_override("font_color", Color(0.75, 0.90, 1.0))
	top_bar.add_child(_v18_death_coords_lbl)

	var map_frame := Panel.new()
	map_frame.position = Vector2(14, 62)
	map_frame.size = Vector2(540, 290)
	map_frame.add_theme_stylebox_override("panel", _make_rust_box(Color(0.07, 0.11, 0.14, 0.96), Color(0.65, 0.50, 0.25, 0.85), 3))
	death_panel.add_child(map_frame)

	_v18_death_map_canvas = Control.new()
	_v18_death_map_canvas.position = Vector2(6, 6)
	_v18_death_map_canvas.size = Vector2(528, 278)
	_v18_death_map_canvas.draw.connect(_v18_draw_death_map)
	map_frame.add_child(_v18_death_map_canvas)

	var resp_box := Panel.new()
	resp_box.position = Vector2(564, 62)
	resp_box.size = Vector2(210, 290)
	resp_box.add_theme_stylebox_override("panel", _make_rust_box(Color(0.09, 0.10, 0.12, 0.95), Color(0.65, 0.50, 0.25, 0.85), 3))
	death_panel.add_child(resp_box)

	var r_hdr := Label.new()
	r_hdr.text = "ТОЧКА ВОЗРОЖДЕНИЯ"
	r_hdr.position = Vector2(12, 12)
	r_hdr.add_theme_font_size_override("font_size", 11)
	r_hdr.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45))
	resp_box.add_child(r_hdr)

	var btn_safe := Button.new()
	btn_safe.position = Vector2(12, 46)
	btn_safe.size = Vector2(186, 44)
	btn_safe.text = "SAFE ZONE (ГОРОД)"
	btn_safe.add_theme_font_size_override("font_size", 11)
	btn_safe.pressed.connect(func(): _respawn_player(false))
	resp_box.add_child(btn_safe)

	var btn_bag := Button.new()
	btn_bag.position = Vector2(12, 102)
	btn_bag.size = Vector2(186, 44)
	btn_bag.text = "СПАЛЬНИК"
	btn_bag.add_theme_font_size_override("font_size", 11)
	btn_bag.pressed.connect(func(): _v47_try_respawn_on_bag())
	resp_box.add_child(btn_bag)
	_v47_btn_bag_ref = btn_bag

	var btn_rand := Button.new()
	btn_rand.position = Vector2(12, 158)
	btn_rand.size = Vector2(186, 44)
	btn_rand.text = "СЛУЧАЙНЫЙ ПЛЯЖ"
	btn_rand.add_theme_font_size_override("font_size", 11)
	btn_rand.add_theme_stylebox_override("normal", _make_rust_box(Color(0.22, 0.52, 0.24, 0.95), Color(0.55, 0.90, 0.45, 0.9), 3))
	btn_rand.pressed.connect(func(): _respawn_player(false))
	resp_box.add_child(btn_rand)

func _v18_open_death_screen(killer_name: String, d_pos: Vector3) -> void:
	_v18_death_pos_3d = d_pos
	_v47_refresh_bag_respawn_btn()
	if is_instance_valid(death_reason_lbl):
		death_reason_lbl.text = "YOU DIED"
	if is_instance_valid(_v18_death_killer_lbl):
		var k_clean := killer_name.strip_edges()
		if k_clean == "": k_clean = "Опасность острова"
		_v18_death_killer_lbl.text = "УБИЛ: %s" % k_clean
	if is_instance_valid(_v18_death_coords_lbl):
		_v18_death_coords_lbl.text = "X: %d / Z: %d" % [int(round(d_pos.x)), int(round(d_pos.z))]
	if is_instance_valid(_v18_death_map_canvas):
		_v18_death_map_canvas.queue_redraw()
	if is_instance_valid(death_panel):
		death_panel.visible = true

func _v18_draw_death_map() -> void:
	if not is_instance_valid(_v18_death_map_canvas): return
	var sz := _v18_death_map_canvas.size
	var half_map := MAP_SIZE * 0.5
	var scale_xy := minf(sz.x, sz.y) / MAP_SIZE
	var center_px := sz * 0.5

	_v18_death_map_canvas.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.08, 0.16, 0.22, 1.0))
	_v18_death_map_canvas.draw_circle(center_px, half_map * 0.88 * scale_xy, Color(0.24, 0.36, 0.18, 0.95))

	var dfont: Font = ThemeDB.fallback_font
	for rt in MONUMENTS_RT:
		var rpos: Vector2 = rt.get("pos", Vector2.ZERO)
		var pt := center_px + Vector2(rpos.x, rpos.y) * scale_xy
		var rcol: Color = rt.get("color", Color(0.95, 0.55, 0.2))
		_v18_death_map_canvas.draw_rect(Rect2(pt.x - 5.5, pt.y - 5.5, 11.0, 11.0), Color(0.05, 0.06, 0.08, 0.9))
		_v18_death_map_canvas.draw_rect(Rect2(pt.x - 4.0, pt.y - 4.0, 8.0, 8.0), rcol)
		var rname: String = str(rt.get("name", "РТ"))
		_v18_death_map_canvas.draw_string(dfont, Vector2(pt.x - 24.0, pt.y + 15.0), rname, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.97, 0.90))

	var safe_pt := center_px + SAFE_ZONE_POS * scale_xy
	_v18_death_map_canvas.draw_circle(safe_pt, 6.0, Color(0.20, 0.88, 0.45))

	var dead_pt := center_px + Vector2(_v18_death_pos_3d.x, _v18_death_pos_3d.z) * scale_xy
	_v18_death_map_canvas.draw_circle(dead_pt, 7.0, Color(1.0, 0.22, 0.18))

func _v21_apply_perf_and_visual_boost() -> void:
	var vp := get_viewport()
	if vp:
		vp.scaling_3d_scale = clampf(vp.scaling_3d_scale, 0.60, 0.78)
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		vp.use_debanding = false
	Engine.max_fps = 60
	if is_instance_valid(sun_light):
		sun_light.light_energy = 2.25
		sun_light.shadow_enabled = false


# ==============================================================================
# OXIDE SURVIVAL 3D — V23 MAXIMUM SYSTEMS, ARMOR, RAID FX & GRAPHICS PRESETS
# ==============================================================================

var _v23_graphics_preset: int = 2 # 0 = Эконом (60 FPS), 1 = Баланс, 2 = Максимум (свечение + тени)
var _v23_last_raid_count: int = 0

func _v23_set_graphics_preset(preset_idx: int) -> void:
	_v23_graphics_preset = clampi(preset_idx, 0, 2)
	var vp := get_viewport()
	if vp:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		var we_node := get_node_or_null("WorldEnvironment")
		var env_ref: Environment = (we_node as WorldEnvironment).environment if (we_node and we_node is WorldEnvironment and (we_node as WorldEnvironment).environment != null) else null
		if _v23_graphics_preset == 0:
			vp.scaling_3d_scale = 0.72
			if env_ref != null:
				env_ref.glow_enabled = true
				env_ref.glow_hdr_threshold = 0.92
				env_ref.glow_intensity = 0.78
			if is_instance_valid(sun_light):
				sun_light.shadow_enabled = false
				sun_light.light_energy = 2.05
		elif _v23_graphics_preset == 1:
			vp.scaling_3d_scale = 0.90
			if env_ref != null:
				env_ref.glow_enabled = true
				env_ref.glow_intensity = 0.60
			if is_instance_valid(sun_light):
				sun_light.shadow_enabled = true
				sun_light.light_energy = 2.30
		else:
			vp.scaling_3d_scale = 1.0
			if env_ref != null:
				env_ref.glow_enabled = true
				env_ref.glow_intensity = 0.78
			if is_instance_valid(sun_light):
				sun_light.shadow_enabled = true
				sun_light.light_energy = 2.60
	Engine.max_fps = 60
	if is_instance_valid(action_feed_lbl):
		var names := ["ЭКОНОМ (60 FPS)", "БАЛАНС", "МАКСИМУМ (СВЕТ + ТЕНИ)"]
		action_feed_lbl.text = "ГРАФИКА: %s" % names[_v23_graphics_preset]

func _v23_get_armor_summary() -> Dictionary:
	var total_def: float = 0.0
	var equipped_cnt: int = 0
	for slot_item in _v17_armor_slots:
		if slot_item is Dictionary and not slot_item.is_empty():
			equipped_cnt += 1
			total_def += float(slot_item.get("armor_val", 15.0))
	return {
		"slots": 4,
		"equipped": equipped_cnt,
		"total_defense": minf(85.0, total_def)
	}

func _v23_apply_c4_splash_damage(center_pos: Vector3, base_dmg: int, radius: float) -> int:
	var hit_buildings: int = 0
	for r_node in raid_targets.duplicate():
		if not is_instance_valid(r_node):
			raid_targets.erase(r_node)
			continue
		var dist: float = r_node.global_position.distance_to(center_pos)
		if dist <= radius:
			hit_buildings += 1
			var falloff: float = 1.0 if dist <= 2.4 else maxf(0.35, 1.0 - ((dist - 2.4) / maxf(0.1, radius - 2.4)) * 0.65)
			var dealt: int = int(round(float(base_dmg) * falloff))
			var cur_hp: int = int(r_node.get_meta("hp", 250)) - dealt
			if cur_hp <= 0:
				raid_targets.erase(r_node)
				foundations_list.erase(r_node)
				walls_list.erase(r_node)
				r_node.queue_free()
			else:
				r_node.set_meta("hp", cur_hp)
	_v23_last_raid_count = hit_buildings
	return hit_buildings


# ==============================================================================
# OXIDE SURVIVAL 3D — V24 WEATHER, ATMOSPHERE & SOUND SYNTHESIS SUITE
# ==============================================================================

const V24_WEATHER_PRESETS: Array = [
	{
		"id": "clear_noon",
		"label": "Ясный полдень",
		"sun_energy": 2.25,
		"sun_color": Color(1.0, 0.90, 0.74),
		"fog_color": Color(0.50, 0.58, 0.68),
		"fog_density": 0.0014,
		"glow_intensity": 0.72
	},
	{
		"id": "golden_dusk",
		"label": "Золотой закат",
		"sun_energy": 1.85,
		"sun_color": Color(1.0, 0.62, 0.34),
		"fog_color": Color(0.56, 0.38, 0.32),
		"fog_density": 0.0022,
		"glow_intensity": 0.95
	},
	{
		"id": "rad_storm",
		"label": "Радиационный туман",
		"sun_energy": 1.45,
		"sun_color": Color(0.76, 0.95, 0.68),
		"fog_color": Color(0.28, 0.38, 0.30),
		"fog_density": 0.0034,
		"glow_intensity": 0.85
	},
	{
		"id": "cold_dawn",
		"label": "Холодный рассвет",
		"sun_energy": 1.70,
		"sun_color": Color(0.78, 0.88, 1.0),
		"fog_color": Color(0.42, 0.52, 0.62),
		"fog_density": 0.0020,
		"glow_intensity": 0.68
	}
]

var _v24_weather_idx: int = 0

func _v24_apply_weather_preset(idx: int) -> void:
	_v24_weather_idx = posmod(idx, V24_WEATHER_PRESETS.size())
	var p: Dictionary = V24_WEATHER_PRESETS[_v24_weather_idx]
	if is_instance_valid(sun_light):
		sun_light.light_energy = float(p.get("sun_energy", 2.0))
		sun_light.light_color = p.get("sun_color", Color.WHITE)
		sun_light.shadow_enabled = true
	var we := get_node_or_null("WorldEnvironment")
	if we and we is WorldEnvironment and (we as WorldEnvironment).environment != null:
		var env: Environment = (we as WorldEnvironment).environment
		env.fog_enabled = true
		env.fog_light_color = p.get("fog_color", Color(0.46, 0.52, 0.60))
		env.fog_density = float(p.get("fog_density", 0.0015))
		env.glow_enabled = true
		env.glow_intensity = float(p.get("glow_intensity", 0.72))
	if is_instance_valid(action_feed_lbl):
		action_feed_lbl.text = "ПОГОДА: %s" % str(p.get("label", "Погода"))

func _v24_cycle_weather() -> void:
	_v24_apply_weather_preset(_v24_weather_idx + 1)

func _v24_get_weather_info() -> String:
	var p: Dictionary = V24_WEATHER_PRESETS[_v24_weather_idx]
	return "%s (туман %.4f, свет %.2f)" % [str(p.get("label", "")), float(p.get("fog_density", 0.0)), float(p.get("sun_energy", 0.0))]# [V30_UNDERWATER_LAB_CARGO_OILRIG_00001] UnderwaterLab=Active | CargoShip=Active | OilRig=Active

# ==============================================================================
# OXIDE SURVIVAL 3D — V31 HELICOPTER (COPTER) & FUEL + SEAT + START ENGINE FIX
# ==============================================================================

var _v31_copter_node: Node3D
var _v31_copter_rotor: Node3D
var _v31_copter_vel_y: float = 0.0
var _v31_copter_yaw: float = 0.0

var _v31_train_fuel: float = 0.0
var _v31_train_seated: bool = false
var _v31_train_started: bool = false

var _v31_copter_fuel: float = 0.0
var _v31_copter_seated: bool = false
var _v31_copter_started: bool = false

var _v31_veh_panel: Panel
var _v31_veh_open: bool = false
var _v31_veh_target: String = "train" # "train" или "copter"
var _v31_veh_status_lbl: Label
var _v31_veh_start_btn: Button
var _v31_veh_seat_btn: Button

func _v31_build_copters_and_vehicle_props() -> void:
	var sx := SAFE_ZONE_POS.x
	var sz := SAFE_ZONE_POS.y
	var cx := sx + 9.5
	var cz := sz + 6.5
	var cy := maxf(0.4, get_terrain_height(cx, cz))

	_v31_copter_node = Node3D.new()
	_v31_copter_node.position = Vector3(cx, cy, cz)

	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.22, 0.42, 0.24)
	body_mat.metallic = 0.45
	body_mat.roughness = 0.40

	var tank_mat := StandardMaterial3D.new()
	tank_mat.albedo_color = Color(0.86, 0.26, 0.14)
	tank_mat.metallic = 0.35
	tank_mat.roughness = 0.45

	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.20, 0.55, 0.72, 0.85)
	glass_mat.roughness = 0.15

	var cabin := MeshInstance3D.new()
	var cbm := BoxMesh.new(); cbm.size = Vector3(1.5, 1.3, 2.2)
	cabin.mesh = cbm; cabin.position = Vector3(0.0, 1.25, 0.0); cabin.material_override = body_mat
	_v31_copter_node.add_child(cabin)

	var visor := MeshInstance3D.new()
	var vsm := BoxMesh.new(); vsm.size = Vector3(1.35, 0.75, 0.85)
	visor.mesh = vsm; visor.position = Vector3(0.0, 1.35, -0.95); visor.material_override = glass_mat
	_v31_copter_node.add_child(visor)

	# Топливный бак коптера (справа от кабины)
	var fuel_tank := MeshInstance3D.new()
	var ftm := CylinderMesh.new(); ftm.top_radius = 0.32; ftm.bottom_radius = 0.32; ftm.height = 1.1; ftm.radial_segments = 10
	fuel_tank.mesh = ftm; fuel_tank.rotation.z = PI * 0.5; fuel_tank.position = Vector3(0.95, 1.05, 0.1); fuel_tank.material_override = tank_mat
	_v31_copter_node.add_child(fuel_tank)

	# Хвостовая балка и винт
	var tail := MeshInstance3D.new()
	var tlm := BoxMesh.new(); tlm.size = Vector3(0.36, 0.38, 2.8)
	tail.mesh = tlm; tail.position = Vector3(0.0, 1.35, 2.35); tail.material_override = body_mat
	_v31_copter_node.add_child(tail)

	# Полозья шасси
	var skid_m := BoxMesh.new(); skid_m.size = Vector3(0.14, 0.14, 2.5)
	for side_x in [-0.75, 0.75]:
		var skid := MeshInstance3D.new(); skid.mesh = skid_m; skid.position = Vector3(side_x, 0.12, 0.0); skid.material_override = _shared_mats["gunmetal"]
		_v31_copter_node.add_child(skid)

	# Несущий винт сверху
	_v31_copter_rotor = Node3D.new()
	_v31_copter_rotor.position = Vector3(0.0, 2.02, -0.1)
	var blade_m := BoxMesh.new(); blade_m.size = Vector3(4.2, 0.06, 0.22)
	var b1 := MeshInstance3D.new(); b1.mesh = blade_m; b1.material_override = _shared_mats["gunmetal"]; _v31_copter_rotor.add_child(b1)
	var b2 := MeshInstance3D.new(); b2.mesh = blade_m; b2.rotation.y = PI * 0.5; b2.material_override = _shared_mats["gunmetal"]; _v31_copter_rotor.add_child(b2)
	_v31_copter_node.add_child(_v31_copter_rotor)

	add_child(_v31_copter_node)

	# Топливный бак у поезда
	if is_instance_valid(train_car_node):
		var t_tank := MeshInstance3D.new()
		var ttm := CylinderMesh.new(); ttm.top_radius = 0.42; ttm.bottom_radius = 0.42; ttm.height = 1.6; ttm.radial_segments = 10
		t_tank.mesh = ttm; t_tank.rotation.z = PI * 0.5; t_tank.position = Vector3(1.35, 1.15, 1.5); t_tank.material_override = tank_mat
		train_car_node.add_child(t_tank)

func _recalc_gear_stats() -> void:
	var arm_bonus := 0.0
	if str(_reef_clothing_slots.get("head", "none")) != "none": arm_bonus += 20.0
	if str(_reef_clothing_slots.get("torso", "none")) != "none": arm_bonus += 35.0
	if str(_reef_clothing_slots.get("legs", "none")) != "none": arm_bonus += 20.0
	if _reef_hqm_set_equipped:
		arm_bonus = maxf(arm_bonus, 85.0)
	armor_val = clampf(maxf(armor_val, arm_bonus), 0.0, 100.0)
	_sync_vitals_ui()

func _equip_hqm_set() -> void:
	_reef_hqm_set_equipped = true
	_reef_clothing_slots["head"] = "Маска МВК"
	_reef_clothing_slots["torso"] = "Нагрудник МВК"
	_reef_clothing_slots["legs"] = "Штаны МВК"
	_recalc_gear_stats()
	if is_instance_valid(action_feed_lbl):
		action_feed_lbl.text = "НАДЕТ ПОЛНЫЙ МВК СЕТ (БРОНЯ 85)"
	_open_reef_gear_panel()

func _open_reef_gear_panel() -> void:
	if is_instance_valid(_reef_gear_panel):
		_reef_gear_panel.queue_free()
		_reef_gear_panel = null

	var parent_ui: Node = hud_layer if is_instance_valid(hud_layer) else self
	var p := Panel.new()
	p.name = "ReefBackpackAndClothingPanel"
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.position = Vector2(-240, -155)
	p.size = Vector2(480, 310)
	p.z_index = 114
	p.add_theme_stylebox_override("panel", _make_rust_box(Color(0.08, 0.10, 0.14, 0.97), Color(0.32, 0.78, 0.52, 0.95), 6))
	parent_ui.add_child(p)
	_reef_gear_panel = p

	var bp_names := ["Малый рюкзак (24 слота)", "Туристический (36 слотов)", "Тактический (48 слотов)"]
	var bp_lbl := Label.new()
	bp_lbl.text = "РЮКЗАК: %s" % bp_names[_reef_backpack_tier % bp_names.size()]
	bp_lbl.position = Vector2(16, 16)
	bp_lbl.add_theme_font_size_override("font_size", 12)
	p.add_child(bp_lbl)

	var bp_btn := Button.new()
	bp_btn.position = Vector2(260, 10)
	bp_btn.size = Vector2(204, 32)
	bp_btn.text = "СМЕНИТЬ РЮКЗАК"
	bp_btn.pressed.connect(func():
		_reef_backpack_tier = (_reef_backpack_tier + 1) % bp_names.size()
		_open_reef_gear_panel()
	)
	p.add_child(bp_btn)

	var slots_cfg: Array = [
		{ "key": "head", "title": "ГОЛОВНОЙ УБОР", "opts": ["none", "Каска", "Шапка", "Балаклава"], "y": 64.0 },
		{ "key": "torso", "title": "КУРТКА / БРОНЯ", "opts": ["none", "Куртка", "Бронежилет", "Хазмат"], "y": 114.0 },
		{ "key": "legs", "title": "ШТАНЫ", "opts": ["none", "Джинсы", "Тактические штаны"], "y": 164.0 },
	]
	for sc in slots_cfg:
		var sk := str(sc["key"])
		var stitle := str(sc["title"])
		var opts: Array = sc["opts"]
		var sy := float(sc["y"])
		var cur_v := str(_reef_clothing_slots.get(sk, "none"))
		var disp_v := "Снято" if cur_v == "none" else cur_v

		var slbl := Label.new()
		slbl.text = "%s: %s" % [stitle, disp_v]
		slbl.position = Vector2(16, sy + 6)
		slbl.add_theme_font_size_override("font_size", 11)
		p.add_child(slbl)

		var sbtn := Button.new()
		sbtn.position = Vector2(260, sy)
		sbtn.size = Vector2(204, 32)
		sbtn.text = "НАДЕТЬ / СМЕНИТЬ"
		sbtn.pressed.connect(func():
			var idx := opts.find(cur_v)
			_reef_clothing_slots[sk] = str(opts[(idx + 1) % opts.size()])
			_recalc_gear_stats()
			_open_reef_gear_panel()
		)
		p.add_child(sbtn)

	var hqm_b := Button.new()
	hqm_b.position = Vector2(16, 214)
	hqm_b.size = Vector2(448, 34)
	hqm_b.text = "НАДЕТЬ МВК СЕТ (МАСКА + НАГРУДНИК + ШТАНЫ)"
	hqm_b.pressed.connect(_equip_hqm_set)
	p.add_child(hqm_b)

	var close_b := Button.new()
	close_b.position = Vector2(16, 258)
	close_b.size = Vector2(448, 36)
	close_b.text = "ГОТОВО"
	close_b.pressed.connect(func():
		if is_instance_valid(_reef_gear_panel):
			_reef_gear_panel.visible = false
	)
	p.add_child(close_b)

func _v31_try_interact_vehicles(p_pos: Vector3) -> bool:
	if is_instance_valid(train_car_node) and p_pos.distance_to(train_car_node.global_position) < 5.5:
		_v31_open_vehicle_panel("train")
		return true
	if is_instance_valid(_v31_copter_node) and p_pos.distance_to(_v31_copter_node.global_position) < 5.0:
		_v31_open_vehicle_panel("copter")
		return true
	return false

func _v31_open_vehicle_panel(kind: String) -> void:
	_v31_veh_target = kind
	_v31_veh_open = true
	if is_instance_valid(_v31_veh_panel):
		_v31_veh_panel.visible = true
	_v31_refresh_vehicle_ui()

func _v31_refuel_selected_vehicle() -> void:
	var added: float = 0.0
	for item in bag_items:
		if typeof(item) == TYPE_DICTIONARY and int(item.get("count", 0)) > 0:
			var iid := str(item.get("id", ""))
			if iid == "wood" or iid == "scrap" or iid == "metal_ingot":
				var take: int = mini(int(item["count"]), 25)
				item["count"] = int(item["count"]) - take
				added = float(take) * 2.0
				break
	if added <= 0.0:
		if is_instance_valid(action_feed_lbl):
			action_feed_lbl.text = "НЕТ ТОПЛИВА (НУЖНО ДЕРЕВО/СКРАП/МЕТАЛЛ)"
		return
	if _v31_veh_target == "train":
		_v31_train_fuel = clampf(_v31_train_fuel + added, 0.0, 100.0)
	else:
		_v31_copter_fuel = clampf(_v31_copter_fuel + added, 0.0, 100.0)
	_refresh_hb_ui()
	_v31_refresh_vehicle_ui()

func _v31_toggle_seat_vehicle() -> void:
	if _v31_veh_target == "train":
		_v31_train_seated = not _v31_train_seated
		if not _v31_train_seated:
			_v31_train_started = false
	else:
		_v31_copter_seated = not _v31_copter_seated
		if not _v31_copter_seated:
			_v31_copter_started = false
	_v31_refresh_vehicle_ui()

func _v31_toggle_start_vehicle() -> void:
	if _v31_veh_target == "train":
		if not _v31_train_seated:
			if is_instance_valid(action_feed_lbl): action_feed_lbl.text = "СНАЧАЛА СЯДЬТЕ ЗА РУЛЬ ПОЕЗДА"
			return
		if _v31_train_fuel <= 0.5:
			if is_instance_valid(action_feed_lbl): action_feed_lbl.text = "ПОЛОЖИТЕ ТОПЛИВО В БАК ПОЕЗДА"
			return
		_v31_train_started = not _v31_train_started
	else:
		if not _v31_copter_seated:
			if is_instance_valid(action_feed_lbl): action_feed_lbl.text = "СНАЧАЛА СЯДЬТЕ ЗА РУЛЬ КОПТЕРА"
			return
		if _v31_copter_fuel <= 0.5:
			if is_instance_valid(action_feed_lbl): action_feed_lbl.text = "ПОЛОЖИТЕ ТОПЛИВО В БАК КОПТЕРА"
			return
		_v31_copter_started = not _v31_copter_started
	_v31_refresh_vehicle_ui()

func _v31_refresh_vehicle_ui() -> void:
	if not is_instance_valid(_v31_veh_status_lbl):
		return
	if _v31_veh_target == "train":
		var st := "ЗАПУЩЕН" if _v31_train_started else "ЗАГЛУШЕН"
		var seat := "ЗА РУЛЁМ" if _v31_train_seated else "НЕ ЗА РУЛЁМ"
		_v31_veh_status_lbl.text = "ПОЕЗД | БАК: %.0f%% | %s | %s" % [_v31_train_fuel, seat, st]
		if is_instance_valid(_v31_veh_seat_btn):
			_v31_veh_seat_btn.text = "ВЫЙТИ ИЗ РУЛЯ" if _v31_train_seated else "СЕСТЬ ЗА РУЛЬ"
		if is_instance_valid(_v31_veh_start_btn):
			_v31_veh_start_btn.text = "ЗАГЛУШИТЬ" if _v31_train_started else "ЗАПУСТИТЬ"
	else:
		var st_c := "В ПОЛЁТЕ / ЗАПУЩЕН" if _v31_copter_started else "ЗАГЛУШЕН"
		var seat_c := "ЗА РУЛЁМ" if _v31_copter_seated else "НЕ ЗА РУЛЁМ"
		_v31_veh_status_lbl.text = "КОПТЕР | БАК: %.0f%% | %s | %s" % [_v31_copter_fuel, seat_c, st_c]
		if is_instance_valid(_v31_veh_seat_btn):
			_v31_veh_seat_btn.text = "ВЫЙТИ ИЗ РУЛЯ" if _v31_copter_seated else "СЕСТЬ ЗА РУЛЬ"
		if is_instance_valid(_v31_veh_start_btn):
			_v31_veh_start_btn.text = "ЗАГЛУШИТЬ" if _v31_copter_started else "ЗАПУСТИТЬ"

func _set_copter_flight_pad_visible(show_state: bool) -> void:
	if show:
		if not is_instance_valid(_copter_flight_pad):
			var parent_ui: Node = hud_layer if is_instance_valid(hud_layer) else self
			var p := Panel.new()
			p.name = "ReefCopterFlightPad"
			p.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); p.position = Vector2(16, -284)
			p.size = Vector2(280, 148)
			p.z_index = 108
			p.add_theme_stylebox_override("panel", _make_rust_box(Color(0.06, 0.10, 0.14, 0.86), Color(0.28, 0.78, 0.96, 0.90), 6))

			var b_up := Button.new(); b_up.position = Vector2(10, 10); b_up.size = Vector2(82, 36); b_up.text = "▲ ВВЕРХ"
			b_up.button_down.connect(func(): _copter_thr_up = true)
			b_up.button_up.connect(func(): _copter_thr_up = false)
			p.add_child(b_up)

			var b_dn := Button.new(); b_dn.position = Vector2(10, 52); b_dn.size = Vector2(82, 36); b_dn.text = "▼ ВНИЗ"
			b_dn.button_down.connect(func(): _copter_thr_dn = true)
			b_dn.button_up.connect(func(): _copter_thr_dn = false)
			p.add_child(b_dn)

			var b_fwd := Button.new(); b_fwd.position = Vector2(100, 10); b_fwd.size = Vector2(82, 36); b_fwd.text = "↑ ВПЕРЁД"
			b_fwd.button_down.connect(func(): _copter_mv_fwd = true)
			b_fwd.button_up.connect(func(): _copter_mv_fwd = false)
			p.add_child(b_fwd)

			var b_back := Button.new(); b_back.position = Vector2(100, 52); b_back.size = Vector2(82, 36); b_back.text = "↓ НАЗАД"
			b_back.button_down.connect(func(): _copter_mv_back = true)
			b_back.button_up.connect(func(): _copter_mv_back = false)
			p.add_child(b_back)

			var b_l := Button.new(); b_l.position = Vector2(188, 10); b_l.size = Vector2(40, 78); b_l.text = "↺"
			b_l.button_down.connect(func(): _copter_turn_l = true)
			b_l.button_up.connect(func(): _copter_turn_l = false)
			p.add_child(b_l)

			var b_r := Button.new(); b_r.position = Vector2(232, 10); b_r.size = Vector2(40, 78); b_r.text = "↻"
			b_r.button_down.connect(func(): _copter_turn_r = true)
			b_r.button_up.connect(func(): _copter_turn_r = false)
			p.add_child(b_r)

			var b_exit := Button.new(); b_exit.position = Vector2(10, 96); b_exit.size = Vector2(260, 40); b_exit.text = "ВЫЙТИ ИЗ КОПТЕРА"
			b_exit.pressed.connect(func():
				_v31_copter_seated = false
				_v31_copter_started = false
				_copter_thr_up = false; _copter_thr_dn = false; _copter_mv_fwd = false; _copter_mv_back = false; _copter_turn_l = false; _copter_turn_r = false
				_set_copter_flight_pad_visible(false)
				if is_instance_valid(player_body) and is_instance_valid(_v31_copter_node):
					var gx := _v31_copter_node.global_position.x - 2.2
					var gz := _v31_copter_node.global_position.z
					player_body.global_position = Vector3(gx, maxf(0.5, get_terrain_height(gx, gz) + 0.4), gz)
				_v31_refresh_vehicle_ui()
			)
			p.add_child(b_exit)

			parent_ui.add_child(p)
			_copter_flight_pad = p
		else:
			_copter_flight_pad.visible = true
	else:
		if is_instance_valid(_copter_flight_pad):
			_copter_flight_pad.visible = false

func _v31_process_vehicles(delta: float) -> void:
	# Поезд едет ТОЛЬКО при наличии топлива, посадке за руль и нажатии ЗАПУСТИТЬ
	if is_instance_valid(train_car_node):
		if _v31_train_started and _v31_train_seated and _v31_train_fuel > 0.0:
			_v31_train_fuel = maxf(0.0, _v31_train_fuel - delta * 2.2)
			train_t += delta * 0.25
			var tx_t = 16.0 + cos(train_t) * 36.0
			var tz_t = 16.0 + sin(train_t) * 36.0
			train_car_node.position = Vector3(tx_t, maxf(0.1, get_terrain_height(tx_t, tz_t)), tz_t)
			train_car_node.rotation.y = -train_t + PI * 0.5
			if is_instance_valid(player_body) and _v31_train_seated:
				player_body.global_position = train_car_node.global_position + Vector3(0.0, 1.8, 0.0)
			if _v31_train_fuel <= 0.0:
				_v31_train_started = false
		else:
			if train_car_node.position.y < 0.05:
				var tx0 = 16.0 + cos(train_t) * 36.0
				var tz0 = 16.0 + sin(train_t) * 36.0
				train_car_node.position = Vector3(tx0, maxf(0.1, get_terrain_height(tx0, tz0)), tz0)
				train_car_node.rotation.y = -train_t + PI * 0.5

	# Удобный полёт на коптере с пультом и клавишами
	if is_instance_valid(_v31_copter_node):
		var active_flight := _v31_copter_started and _v31_copter_seated and _v31_copter_fuel > 0.0
		_set_copter_flight_pad_visible(active_flight)
		if active_flight:
			_v31_copter_fuel = maxf(0.0, _v31_copter_fuel - delta * 1.4)
			if is_instance_valid(_v31_copter_rotor):
				_v31_copter_rotor.rotate_y(delta * 32.0)

			var turn_in := 0.0
			if _copter_turn_l or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): turn_in += 1.0
			if _copter_turn_r or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): turn_in -= 1.0
			_v31_copter_yaw += turn_in * delta * 1.65

			var move_in := 0.0
			if _copter_mv_fwd or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): move_in += 1.0
			if _copter_mv_back or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): move_in -= 1.0

			var vert_in := 0.0
			if _copter_thr_up or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_E): vert_in += 1.0
			if _copter_thr_dn or Input.is_key_pressed(KEY_SHIFT) or Input.is_key_pressed(KEY_Q): vert_in -= 1.0

			var fwd := Vector3(-sin(_v31_copter_yaw), 0.0, -cos(_v31_copter_yaw))
			var ground_y := maxf(0.4, get_terrain_height(_v31_copter_node.position.x, _v31_copter_node.position.z))
			var next_pos := _v31_copter_node.position + fwd * (move_in * 14.5 * delta) + Vector3(0.0, vert_in * 9.5 * delta, 0.0)
			next_pos.y = clampf(next_pos.y, ground_y, ground_y + 65.0)
			_v31_copter_node.position = next_pos
			_v31_copter_node.rotation = Vector3(-move_in * 0.10, _v31_copter_yaw, turn_in * 0.12)

			if is_instance_valid(player_body):
				player_body.global_position = _v31_copter_node.global_position + Vector3(0.0, 1.55, 0.0)
				player_body.rotation.y = _v31_copter_yaw

			if _v31_copter_fuel <= 0.0:
				_v31_copter_started = false
				_set_copter_flight_pad_visible(false)
		else:
			var gx_c := _v31_copter_node.position.x
			var gz_c := _v31_copter_node.position.z
			var gy_c := maxf(0.4, get_terrain_height(gx_c, gz_c))
			if _v31_copter_node.position.y > gy_c + 0.05:
				_v31_copter_node.position.y = maxf(gy_c, _v31_copter_node.position.y - 8.5 * delta)
			else:
				_v31_copter_node.position.y = gy_c
			_v31_copter_node.rotation.x = lerpf(_v31_copter_node.rotation.x, 0.0, delta * 6.0)
			_v31_copter_node.rotation.z = lerpf(_v31_copter_node.rotation.z, 0.0, delta * 6.0)
			if is_instance_valid(player_body) and _v31_copter_seated:
				player_body.global_position = _v31_copter_node.global_position + Vector3(0.0, 1.55, 0.0)
func _v31_build_vehicle_hud() -> void:
	if not is_instance_valid(hud_root):
		return
	_v31_veh_panel = Panel.new()
	_v31_veh_panel.set_anchors_preset(Control.PRESET_CENTER)
	_v31_veh_panel.position = Vector2(-195, -105)
	_v31_veh_panel.size = Vector2(390, 195)
	_v31_veh_panel.visible = false
	_v31_veh_panel.add_theme_stylebox_override("panel", _make_rust_box(Color(0.08, 0.10, 0.13, 0.97), Color(0.95, 0.52, 0.20, 0.95), 6))
	hud_root.add_child(_v31_veh_panel)

	var hdr := Label.new()
	hdr.text = "УПРАВЛЕНИЕ ТРАНСПОРТОМ (ПОЕЗД / КОПТЕР)"
	hdr.position = Vector2(14, 10)
	hdr.add_theme_font_size_override("font_size", 12)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.75, 0.35))
	_v31_veh_panel.add_child(hdr)

	_v31_veh_status_lbl = Label.new()
	_v31_veh_status_lbl.text = "БАК: 0% | НЕ ЗА РУЛЁМ | ЗАГЛУШЕН"
	_v31_veh_status_lbl.position = Vector2(14, 38)
	_v31_veh_status_lbl.add_theme_font_size_override("font_size", 11)
	_v31_veh_panel.add_child(_v31_veh_status_lbl)

	var btn_fuel := Button.new()
	btn_fuel.position = Vector2(14, 72)
	btn_fuel.size = Vector2(178, 38)
	btn_fuel.text = "ПОЛОЖИТЬ ТОПЛИВО"
	btn_fuel.add_theme_font_size_override("font_size", 10)
	btn_fuel.pressed.connect(_v31_refuel_selected_vehicle)
	_v31_veh_panel.add_child(btn_fuel)

	_v31_veh_seat_btn = Button.new()
	_v31_veh_seat_btn.position = Vector2(198, 72)
	_v31_veh_seat_btn.size = Vector2(178, 38)
	_v31_veh_seat_btn.text = "СЕСТЬ ЗА РУЛЬ"
	_v31_veh_seat_btn.add_theme_font_size_override("font_size", 10)
	_v31_veh_seat_btn.pressed.connect(_v31_toggle_seat_vehicle)
	_v31_veh_panel.add_child(_v31_veh_seat_btn)

	_v31_veh_start_btn = Button.new()
	_v31_veh_start_btn.position = Vector2(14, 118)
	_v31_veh_start_btn.size = Vector2(256, 42)
	_v31_veh_start_btn.text = "ЗАПУСТИТЬ"
	_v31_veh_start_btn.add_theme_font_size_override("font_size", 12)
	_v31_veh_start_btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.18, 0.56, 0.24, 0.95), Color(0.55, 0.95, 0.45, 0.95), 5))
	_v31_veh_start_btn.pressed.connect(_v31_toggle_start_vehicle)
	_v31_veh_panel.add_child(_v31_veh_start_btn)

	var btn_close := Button.new()
	btn_close.position = Vector2(278, 118)
	btn_close.size = Vector2(98, 42)
	btn_close.text = "ЗАКРЫТЬ"
	btn_close.add_theme_font_size_override("font_size", 10)
	btn_close.pressed.connect(func(): _v31_veh_open = false; _v31_veh_panel.visible = false)
	_v31_veh_panel.add_child(btn_close)# [V32_LOOK_WHILE_HOLDING_BTNS_00001] CameraTurnWhileFiring=Active | TouchLookPriority=Fixed# [V33_WEAPON_SILHOUETTE_HOLO_ADS_00001] ClearGunModel=Active | HoloSightVisibleOnADS=True

# ==============================================================================
# OXIDE SURVIVAL 3D — V34 BUGFIXES (CORPSES, SENS/VEHICLE VARS) & GAMEPLAY POLISH
# ==============================================================================

var _v29_look_sens_mult: float = 1.0
var _v29_hud_layout_idx: int = 0
var _v29_ctrl_open: bool = false

var _v38_falling_bodies: Array = []

func _v27_spawn_bot_corpse(pos: Vector3, title: String, loot: Array) -> void:
	_v38_spawn_fallen_marauder_body(pos, title, loot)

func _v38_spawn_fallen_marauder_body(pos: Vector3, title: String, loot: Array) -> void:
	var gy: float = maxf(0.15, get_terrain_height(pos.x, pos.z))
	var body := StaticBody3D.new()
	body.position = Vector3(pos.x, gy, pos.z)

	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.85, 0.75, 1.15)
	col.shape = bs
	col.position = Vector3(0.0, 0.38, 0.0)
	body.add_child(col)

	# Модель самого мародёра/бота без коробки — ложится на землю при падении
	var rig_data: Dictionary = _build_character_rig(false, {
		"suit": Color(0.55, 0.24, 0.16),
		"armor": Color(0.18, 0.20, 0.24),
		"visor": Color(0.75, 0.20, 0.15)
	})
	var rig_root: Node3D = rig_data.get("root", Node3D.new())
	rig_root.position = Vector3(0.0, 0.45, 0.0)
	rig_root.rotation.x = 0.0
	body.add_child(rig_root)

	var final_title := title if title.begins_with("Мародёр") else ("Мародёр: " + title)
	body.set_meta("type", "container")
	body.set_meta("title", final_title)
	body.set_meta("loot", loot)
	add_child(body)
	loot_containers.append(body)
	_v38_falling_bodies.append({ "rig": rig_root, "target_x": PI * 0.5 })

	if is_instance_valid(action_feed_lbl):
		action_feed_lbl.text = "%s ПАЛ — МОЖНО ОБЛУТАТЬ" % final_title

func _v38_tick_falling_bodies(delta: float) -> void:
	for i in range(_v38_falling_bodies.size() - 1, -1, -1):
		var item: Dictionary = _v38_falling_bodies[i]
		var rig: Node3D = item.get("rig")
		if not is_instance_valid(rig):
			_v38_falling_bodies.remove_at(i)
			continue
		var tgt_x: float = float(item.get("target_x", PI * 0.5))
		rig.rotation.x = move_toward(rig.rotation.x, tgt_x, delta * 4.8)
		rig.position.y = lerpf(rig.position.y, 0.28, minf(1.0, delta * 8.0))
		if absf(rig.rotation.x - tgt_x) < 0.01:
			rig.rotation.x = tgt_x
			_v38_falling_bodies.remove_at(i)# [V35_NO_DUPLICATE_VARS_GODOT48_00001] DuplicateVarsRemoved=True | ParseClean=True# [V36_SHADER_SUN_DIR_GODOT48_00001] SkyUniformConst=Fixed | UnusedVarsWired=True# [V37_ROTATION_Z_WARNINGS_FIXED_00001] RotationZFixed=True | WarningsCleaned=True# [V38_FALLEN_MARAUDER_BODY_LOOT_00001] NoBoxCorpse=True | FallAnim=Active | LootTitle=Marauder

func _v39_spawn_winter_icebergs() -> void:
	var ice_mat := StandardMaterial3D.new()
	ice_mat.albedo_color = Color(0.66, 0.86, 0.96, 0.92)
	ice_mat.roughness = 0.18
	ice_mat.metallic = 0.15
	ice_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var ice_cap_mat := StandardMaterial3D.new()
	ice_cap_mat.albedo_color = Color(0.90, 0.96, 1.0)
	ice_cap_mat.roughness = 0.35

	var berg_spots: Array = [
		Vector2(-135.0, -125.0),
		Vector2(-165.0, -95.0),
		Vector2(-115.0, -155.0),
		Vector2(-185.0, -145.0),
		Vector2(-95.0, -110.0),
		Vector2(-145.0, -65.0),
		Vector2(-75.0, -165.0),
		Vector2(-205.0, -85.0)
	]
	for idx_b in range(berg_spots.size()):
		var bp: Vector2 = berg_spots[idx_b]
		var by: float = maxf(-0.55, get_terrain_height(bp.x, bp.y))
		var berg := StaticBody3D.new()
		berg.position = Vector3(bp.x, by, bp.y)
		berg.rotation.y = float(idx_b) * 0.85

		var sc: float = 1.0 + float(idx_b % 4) * 0.35
		var base_m := CylinderMesh.new()
		base_m.top_radius = 3.2 * sc
		base_m.bottom_radius = 5.4 * sc
		base_m.height = 3.4 * sc
		base_m.radial_segments = 7
		var b_mesh := MeshInstance3D.new()
		b_mesh.mesh = base_m
		b_mesh.position.y = 1.2 * sc
		b_mesh.material_override = ice_mat
		berg.add_child(b_mesh)

		var spire_m := CylinderMesh.new()
		spire_m.top_radius = 0.35 * sc
		spire_m.bottom_radius = 2.1 * sc
		spire_m.height = 4.6 * sc
		spire_m.radial_segments = 6
		var s_mesh := MeshInstance3D.new()
		s_mesh.mesh = spire_m
		s_mesh.position = Vector3(-0.6 * sc, 4.2 * sc, 0.4 * sc)
		s_mesh.rotation = Vector3(0.08, 0.4, -0.12)
		s_mesh.material_override = ice_cap_mat
		berg.add_child(s_mesh)

		var col := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = 4.2 * sc
		cs.height = 4.5 * sc
		col.shape = cs
		col.position.y = 2.1 * sc
		berg.add_child(col)

		add_child(berg)
		world_nodes.append(berg)

func _v40_spawn_jungle_vines_and_desert_cacti() -> void:
	# Лианы в джунглях (свисающие зелёные лозы/лианы и ползучие лозы у стволов и крон)
	var vine_mat := StandardMaterial3D.new()
	vine_mat.albedo_color = Color(0.14, 0.42, 0.10)
	vine_mat.roughness = 0.72

	var vine_cyl := CylinderMesh.new()
	vine_cyl.top_radius = 0.022
	vine_cyl.bottom_radius = 0.014
	vine_cyl.height = 4.6
	vine_cyl.radial_segments = 6

	var vine_mm := MultiMesh.new()
	vine_mm.transform_format = MultiMesh.TRANSFORM_3D
	vine_mm.instance_count = 6000
	vine_mm.mesh = vine_cyl

	var v_idx := 0
	for i in range(13500):
		if v_idx >= 6000: break
		var vx := randf_range(-175.0, 175.0)
		var vz := randf_range(-175.0, 175.0)
		var vh := get_terrain_height(vx, vz)
		var vb := noise_biome.get_noise_2d(vx, vz)
		if vh > 1.0 and vh < 10.0 and not is_on_rust_road(vx, vz) and vb > -0.04 and vb <= 0.22:
			var v_len := randf_range(0.75, 1.45)
			var vt := Transform3D().rotated(Vector3.UP, randf() * TAU).rotated(Vector3.FORWARD, randf_range(-0.14, 0.14)).scaled(Vector3(1.0, v_len, 1.0))
			vt.origin = Vector3(vx, vh + 2.1 * v_len, vz)
			vine_mm.set_instance_transform(v_idx, vt)
			v_idx += 1
	vine_mm.visible_instance_count = v_idx
	var vine_inst := MultiMeshInstance3D.new()
	vine_inst.multimesh = vine_mm
	vine_inst.material_override = vine_mat
	vine_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vine_inst.visibility_range_end = 70.0
	vine_inst.visibility_range_end_margin = 8.0
	add_child(vine_inst)

	# Кактусы в биоме пустыни (ствол + боковые ответвления + коллизия)
	var cactus_mat := StandardMaterial3D.new()
	cactus_mat.albedo_color = Color(0.18, 0.47, 0.16)
	cactus_mat.roughness = 0.76

	var stem_m := CylinderMesh.new()
	stem_m.top_radius = 0.24
	stem_m.bottom_radius = 0.28
	stem_m.height = 2.6
	stem_m.radial_segments = 8

	var arm_m := CylinderMesh.new()
	arm_m.top_radius = 0.16
	arm_m.bottom_radius = 0.18
	arm_m.height = 0.95
	arm_m.radial_segments = 7

	var c_spawned := 0
	for i in range(4800):
		if c_spawned >= 520: break
		var cx := randf_range(-190.0, 190.0)
		var cz := randf_range(-190.0, 190.0)
		var ch := get_terrain_height(cx, cz)
		var cb := noise_biome.get_noise_2d(cx, cz)
		if ch > 0.8 and ch < 10.5 and not is_on_rust_road(cx, cz) and cb < -0.22:
			if Vector2(cx, cz).distance_to(SAFE_ZONE_POS) < SAFE_ZONE_RADIUS + 8.0: continue
			var c_body := StaticBody3D.new()
			c_body.position = Vector3(cx, ch, cz)
			c_body.rotation.y = randf() * TAU
			var c_sc := randf_range(0.75, 1.55)

			var stem := MeshInstance3D.new()
			stem.mesh = stem_m
			stem.scale = Vector3.ONE * c_sc
			stem.position.y = 1.3 * c_sc
			stem.material_override = cactus_mat
			c_body.add_child(stem)

			var arm_l := MeshInstance3D.new()
			arm_l.mesh = arm_m
			arm_l.scale = Vector3.ONE * c_sc
			arm_l.position = Vector3(-0.34 * c_sc, 1.45 * c_sc, 0.0)
			arm_l.rotation.z = 0.35
			arm_l.material_override = cactus_mat
			c_body.add_child(arm_l)

			var arm_r := MeshInstance3D.new()
			arm_r.mesh = arm_m
			arm_r.scale = Vector3.ONE * c_sc
			arm_r.position = Vector3(0.34 * c_sc, 1.75 * c_sc, 0.0)
			arm_r.rotation.z = -0.35
			arm_r.material_override = cactus_mat
			c_body.add_child(arm_r)

			var col := CollisionShape3D.new()
			var cs := CylinderShape3D.new()
			cs.radius = 0.36 * c_sc
			cs.height = 2.6 * c_sc
			col.shape = cs
			col.position.y = 1.3 * c_sc
			c_body.add_child(col)

			c_body.set_meta("type", "wood")
			c_body.set_meta("hp", 55)
			add_child(c_body)
			world_nodes.append(c_body)
			c_spawned += 1# [V41_MAX_FOLIAGE_TREES_DETAILS_00001] Grass24000=True | Bushes3200=True | Ferns3600=True | Vines2400=True | Trees750=True

var _v42_lod_accum: float = 0.0
var _v42_lod_cursor: int = 0

func _v42_optimize_world_lod(delta: float) -> void:
	if not is_instance_valid(player_body) or world_nodes.is_empty():
		return
	_v42_lod_accum += delta
	if _v42_lod_accum < 0.06:
		return
	_v42_lod_accum = 0.0
	var px := player_body.global_position.x
	var pz := player_body.global_position.z
	var cull_r := minf(PROP_CULL_DIST, 72.0)
	var max_dist_sq := cull_r * cull_r
	var detail_dist_sq := 36.0 * 36.0
	var total := world_nodes.size()
	var batch := mini(total, 1100)
	for step_i in range(batch):
		var idx := (_v42_lod_cursor + step_i) % total
		var n: Node = world_nodes[idx]
		if not is_instance_valid(n):
			continue
		if n is Node3D:
			var n3: Node3D = n
			var dx := n3.global_position.x - px
			var dz := n3.global_position.z - pz
			var d_sq := dx * dx + dz * dz
			var should_vis := d_sq <= max_dist_sq
			if n3.visible != should_vis:
				n3.visible = should_vis
			if should_vis and n3.get_child_count() > 2:
				var show_sub := d_sq <= detail_dist_sq
				for ci in range(2, n3.get_child_count()):
					var sub := n3.get_child(ci)
					if sub is Node3D and sub.visible != show_sub:
						sub.visible = show_sub
	_v42_lod_cursor = (_v42_lod_cursor + batch) % total

	var vp := get_viewport()
	if vp:
		if delta > 0.036:
			vp.scaling_3d_scale = maxf(0.62, vp.scaling_3d_scale - 0.03)
		elif delta < 0.019 and vp.scaling_3d_scale < 0.82:
			vp.scaling_3d_scale = minf(0.82, vp.scaling_3d_scale + 0.01)

func _v45_get_item_icon(it: Dictionary) -> String:
	if it.has("icon") and str(it["icon"]) != "":
		return str(it["icon"])
	var iid := str(it.get("id", ""))
	if iid == "rock" or iid == "stone": return "🪨"
	if iid == "hatchet": return "🪓"
	if iid == "pickaxe" or iid == "metal_ore" or iid == "sulfur_ore": return "⛏️"
	if iid == "revolver" or iid == "pistol": return "🔫"
	if iid == "mp5" or iid == "ak47": return "⚔️"
	if iid == "rifle": return "🎯"
	if iid == "shotgun": return "💥"
	if iid == "c4": return "💣"
	if iid == "medkit": return "💉"
	if iid == "bandage": return "🩹"
	if iid == "wood": return "🪵"
	if iid == "metal_ingot": return "🪙"
	if iid == "gunpowder": return "🧪"
	if iid == "scrap": return "⚙️"
	if iid == "item_sleeping_bag" or iid == "sleeping_bag": return "🛏️"
	if iid == "item_furnace" or iid == "furnace": return "🔥"
	if iid == "item_crate" or iid == "crate": return "📦"
	if iid == "item_workbench_l1" or iid == "workbench_l1": return "🛠️"
	if iid == "item_workbench_l2" or iid == "workbench_l2": return "⚙️"
	if iid == "item_workbench_l3" or iid == "workbench_l3": return "🔩"
	var _clr_ic := _reef_get_clear_item_icon(iid)
	if _clr_ic != "": return _clr_ic
	return "🔹"

func _v45_has_crafted_interior(bp: Dictionary) -> bool:
	if not bool(bp.get("requires_craft", false)):
		return true
	var req_craft_id := str(bp.get("craft_id", ""))
	for item in bag_items:
		var it: Dictionary = item
		if str(it.get("id", "")) == req_craft_id and int(it.get("count", 0)) > 0:
			return true
	return false

func _v45_consume_crafted_interior(bp: Dictionary) -> bool:
	if not bool(bp.get("requires_craft", false)):
		return true
	var req_craft_id := str(bp.get("craft_id", ""))
	for i in range(bag_items.size()):
		var it: Dictionary = bag_items[i]
		if str(it.get("id", "")) == req_craft_id and int(it.get("count", 0)) > 0:
			var cur := int(it.get("count", 1))
			if cur > 1:
				it["count"] = cur - 1
			else:
				bag_items.remove_at(i)
			_refresh_inventory_ui()
			_refresh_hb_ui()
			return true
	return false

func _v45_select_radial_cat(cat_id: String, wheel_host: Control, cat_btns: Array) -> void:
	for i in range(cat_btns.size()):
		var btn: Button = cat_btns[i]
		var is_sel := (i == 0 and cat_id == "floor") or (i == 1 and cat_id == "roof") or (i == 2 and cat_id == "stairs") or (i == 3 and cat_id == "interior")
		btn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.66, 0.28, 0.24, 0.98) if is_sel else Color(0.16, 0.18, 0.22, 0.95), Color(0.92, 0.88, 0.82, 0.85), 8))
	if not is_instance_valid(wheel_host):
		return
	for ch in wheel_host.get_children():
		ch.queue_free()
	var matching_indices: Array = []
	for i in range(BUILD_PIECES_DATA.size()):
		var bp: Dictionary = BUILD_PIECES_DATA[i]
		if str(bp.get("cat", "floor")) == cat_id:
			matching_indices.append(i)
	var cnt := matching_indices.size()
	if cnt == 0:
		return
	var radius := 148.0
	for k in range(cnt):
		var pidx: int = int(matching_indices[k])
		var bp: Dictionary = BUILD_PIECES_DATA[pidx]
		var ang := -PI * 0.5 + (float(k) / float(cnt)) * TAU
		var bx := cos(ang) * radius - 42.0
		var by := sin(ang) * radius - 24.0
		var pbtn := Button.new()
		pbtn.position = Vector2(bx, by)
		pbtn.size = Vector2(84, 48)
		pbtn.add_theme_font_size_override("font_size", 10)
		var b_icon := str(bp.get("icon", "🧱"))
		var is_cur := (pidx == build_idx)
		if bool(bp.get("requires_craft", false)):
			var has_it := _v45_has_crafted_interior(bp)
			pbtn.text = "%s %s\n%s" % [b_icon, str(bp["name"]), "В сумке" if has_it else "Скрафти!"]
			pbtn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.66, 0.28, 0.24, 0.98) if is_cur else Color(0.90, 0.88, 0.84, 0.96), Color(0.75, 0.42, 0.36, 0.90), 10))
		else:
			pbtn.text = "%s %s\n(%d)" % [b_icon, str(bp["name"]), int(bp["base_cost"])]
			pbtn.add_theme_stylebox_override("normal", _make_rust_box(Color(0.66, 0.28, 0.24, 0.98) if is_cur else Color(0.90, 0.88, 0.84, 0.96), Color(0.75, 0.42, 0.36, 0.90), 10))
		pbtn.pressed.connect(func():
			var chosen_bp: Dictionary = BUILD_PIECES_DATA[pidx]
			if bool(chosen_bp.get("requires_craft", false)) and not _v45_has_crafted_interior(chosen_bp):
				if is_instance_valid(action_feed_lbl):
					action_feed_lbl.text = "Сначала скрафти: %s!" % str(chosen_bp["name"])
				return
			build_idx = pidx
			var c_lbl := radial_menu.find_child("RadialCenterPieceLbl", true, false) as Label
			var cost_lbl := radial_menu.find_child("RadialCenterCostLbl", true, false) as Label
			if is_instance_valid(c_lbl):
				c_lbl.text = "%s\n%s" % [str(chosen_bp.get("icon", "🧱")), str(chosen_bp["name"])]
			if is_instance_valid(cost_lbl):
				cost_lbl.text = "🪵 %d" % int(chosen_bp.get("base_cost", 4))
			build_mode_active = true
			radial_menu.visible = false
			if is_instance_valid(hand_holder): hand_holder.visible = false
			if is_instance_valid(action_feed_lbl):
				action_feed_lbl.text = "%s %s [%s]" % [str(chosen_bp.get("icon", "")), str(chosen_bp["name"]), BUILD_TIERS[build_tier_idx]["name"]]
		)
		wheel_host.add_child(pbtn)

func _v46_get_weapon_ammo_id(wid: String) -> String:
	match wid:
		"ak47", "rifle": return "ammo_556"
		"revolver", "pistol", "mp5": return "ammo_9mm"
		"shotgun": return "ammo_12g"
		"rpg": return "rocket"
		_: return "ammo_9mm"

func _v46_get_weapon_ammo_label(wid: String) -> String:
	match _v46_get_weapon_ammo_id(wid):
		"ammo_556": return "5.56"
		"ammo_9mm": return "9мм"
		"ammo_12g": return "12к"
		"rocket": return "РАКЕТЫ"
		_: return "ПТ"


func _v47_try_respawn_on_bag() -> void:
	if not _v47_has_placed_bag:
		if is_instance_valid(action_feed_lbl):
			action_feed_lbl.text = "Сначала скрафти и установи спальник!"
		return
	if _v47_bag_cd_timer > 0.0:
		if is_instance_valid(action_feed_lbl):
			action_feed_lbl.text = "КД спальника: %ds" % int(ceil(_v47_bag_cd_timer))
		return
	_respawn_player(true)

func _v47_refresh_bag_respawn_btn() -> void:
	if not is_instance_valid(_v47_btn_bag_ref):
		return
	if not _v47_has_placed_bag:
		_v47_btn_bag_ref.text = "СПАЛЬНИК (НЕ УСТАНОВЛЕН)"
		_v47_btn_bag_ref.disabled = true
	elif _v47_bag_cd_timer > 0.0:
		_v47_btn_bag_ref.text = "СПАЛЬНИК (КД %ds)" % int(ceil(_v47_bag_cd_timer))
		_v47_btn_bag_ref.disabled = true
	else:
		_v47_btn_bag_ref.text = "СПАЛЬНИК (ГОТОВ)"
		_v47_btn_bag_ref.disabled = false
