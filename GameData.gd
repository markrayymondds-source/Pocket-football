extends Node

const SAVE_PATH := "user://fc_mobile_save.json"

const TEAMS := [
	{"name": "Kampala Lions", "primary": Color(0.1, 0.3, 0.9), "secondary": Color.WHITE, "rating": 80},
	{"name": "Nile City", "primary": Color(0.85, 0.1, 0.1), "secondary": Color.BLACK, "rating": 78},
	{"name": "Lake United", "primary": Color(0.0, 0.7, 0.7), "secondary": Color(0.4, 0.1, 0.5), "rating": 76},
	{"name": "Savanna FC", "primary": Color(1.0, 0.5, 0.0), "secondary": Color(0.1, 0.1, 0.3), "rating": 74},
]

const BACK := [Vector2(-34, -24), Vector2(-36, -8), Vector2(-36, 8), Vector2(-34, 24)]
const BACK_POS := ["LB", "CB", "CB", "RB"]
const FORMATIONS := {
	"4-3-3": {
		"pos": ["CM", "CM", "CM", "LW", "ST", "RW"],
		"xy": [Vector2(-20, 0), Vector2(-12, -14), Vector2(-12, 14), Vector2(-4, -24), Vector2(-1, 0), Vector2(-4, 24)],
	},
	"4-4-2": {
		"pos": ["LM", "CM", "CM", "RM", "ST", "ST"],
		"xy": [Vector2(-14, -24), Vector2(-18, -8), Vector2(-18, 8), Vector2(-14, 24), Vector2(-2, -8), Vector2(-2, 8)],
	},
	"4-2-3-1": {
		"pos": ["CDM", "CDM", "LAM", "CAM", "ST", "RAM"],
		"xy": [Vector2(-22, -9), Vector2(-22, 9), Vector2(-10, -20), Vector2(-11, 0), Vector2(-1, 0), Vector2(-10, 20)],
	},
}

var home_index := 0
var away_index := 1
var home_kit := 0
var half_seconds := 180.0
var formation := "4-3-3"
var roster: Array[PlayerStats] = []
var coins := 5000
var reserves: Array[PlayerStats] = []

func _ready() -> void:
	_build_default_roster()
	load_data()

func _build_default_roster() -> void:
	var data := [
		["Okello", "GK", 55, 30, 70, 50, 80],
		["Mugisha", "LB", 82, 55, 74, 75, 77],
		["Ssali", "CB", 70, 45, 68, 62, 80],
		["Ouma", "CB", 68, 42, 66, 60, 78],
		["Kato", "RB", 84, 58, 75, 76, 78],
		["Wasswa", "CM", 72, 66, 82, 78, 81],
		["Opio", "CM", 76, 70, 84, 80, 82],
		["Lwanga", "CM", 74, 72, 80, 79, 79],
		["Ssebo", "LW", 90, 76, 75, 85, 82],
		["Akena", "ST", 85, 87, 70, 80, 85],
		["Byaru", "RW", 89, 75, 76, 84, 81],
	]
	roster.clear()
	for d in data:
		var s := PlayerStats.new()
		s.player_name = d[0]
		s.position = d[1]
		s.pace = d[2]
		s.shooting = d[3]
		s.passing = d[4]
		s.dribbling = d[5]
		s.rating = d[6]
		roster.append(s)

func save_data() -> void:
	var players := []
	for s in roster:
		players.append({
			"name": s.player_name,
			"position": s.position,
			"rating": s.rating,
			"pace": s.pace,
			"shooting": s.shooting,
			"passing": s.passing,
			"dribbling": s.dribbling,
		})
	var reserve_list := []
	for s in reserves:
		reserve_list.append({
			"name": s.player_name,
			"position": s.position,
			"rating": s.rating,
			"pace": s.pace,
			"shooting": s.shooting,
			"passing": s.passing,
			"dribbling": s.dribbling,
		})
	var payload := {
		"home_index": home_index,
		"away_index": away_index,
		"home_kit": home_kit,
		"formation": formation,
		"half_seconds": half_seconds,
		"coins": coins,
		"players": players,
		"reserves": reserve_list,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(payload))

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var data = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	home_index = int(data.get("home_index", home_index))
	away_index = int(data.get("away_index", away_index))
	home_kit = int(data.get("home_kit", home_kit))
	formation = str(data.get("formation", formation))
	half_seconds = float(data.get("half_seconds", half_seconds))
	coins = int(data.get("coins", coins))
	var players = data.get("players", [])
	if players is Array and players.size() >= 11:
		for i in 11:
			var p: Dictionary = players[i]
			var s := roster[i]
			s.player_name = str(p.get("name", s.player_name))
			s.position = str(p.get("position", s.position))
			for key in ["rating", "pace", "shooting", "passing", "dribbling"]:
				s.set(key, clampi(int(p.get(key, s.get(key))), 1, 99))
	var reserve_list = data.get("reserves", [])
	if reserve_list is Array:
		reserves.clear()
		for p in reserve_list:
			var s := PlayerStats.new()
			s.player_name = str(p.get("name", "Player"))
			s.position = str(p.get("position", "CM"))
			s.rating = clampi(int(p.get("rating", 70)), 1, 99)
			s.pace = clampi(int(p.get("pace", 70)), 1, 99)
			s.shooting = clampi(int(p.get("shooting", 70)), 1, 99)
			s.passing = clampi(int(p.get("passing", 70)), 1, 99)
			s.dribbling = clampi(int(p.get("dribbling", 70)), 1, 99)
			reserves.append(s)

func team(side: int) -> Dictionary:
	return TEAMS[home_index if side == 0 else away_index]

func color(side: int) -> Color:
	var home: Color = team(0).primary if home_kit == 0 else team(0).secondary
	if side == 0:
		return home
	return team(1).secondary if home.is_equal_approx(team(1).primary) else team(1).primary

func shape(side: int, i: int) -> Vector2:
	if i < 4:
		return BACK[i]
	return FORMATIONS[formation if side == 0 else "4-3-3"].xy[i - 4]

func slot_names() -> Array:
	return ["GK"] + BACK_POS + FORMATIONS[formation].pos

func make_stats(rating: int) -> PlayerStats:
	var s := PlayerStats.new()
	s.rating = rating
	s.pace = rating
	s.shooting = rating
	s.passing = rating
	s.dribbling = rating
	return s

func keeper_stats(side: int) -> PlayerStats:
	if side == 1:
		var away := make_stats(team(1).rating)
		away.position = "GK"
		return away
	return roster[0]
