extends TextureProgressBar

@onready var icon_manager = $Icons
@onready var player_icon = $Icons/Player
@onready var enemy_icon = $Icons/Enemy

var pixel: bool = false:
	set(v):
		if v:
			player_icon.texture_filter = TEXTURE_FILTER_NEAREST
			enemy_icon.texture_filter = TEXTURE_FILTER_NEAREST
		else:
			player_icon.texture_filter = TEXTURE_FILTER_PARENT_NODE
			enemy_icon.texture_filter = TEXTURE_FILTER_PARENT_NODE
		
		pixel = v

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.conductor_beat_hit.connect(on_beat)
	Signals.health_changed.connect(health_changed)
	Signals.stats_changed.connect(stats_changed)

func stats_changed(stats: NoahStats) -> void:
	%Performance.text = str("Score: %s • Misses: %d" % [NoahTools.format_number(stats.score_as_int), stats.misses])

func health_changed(v: float, delta: float):
	value = v
	var display_x: float = (value / max_value) * size.x
	display_x = size.x - display_x
	
	icon_manager.position = Vector2(display_x, 10)
	var conditions = [
		[v >= 80, "winning", "losing"],
		[v <= 20, "losing", "winning"],
		[true, "default", "default"]
	]
	
	for condition in conditions:
		if condition[0]:
			if player_icon.sprite_frames:
				if player_icon.sprite_frames.get_animation_names().has(condition[1]):
					player_icon.play(condition[1])
			
			if enemy_icon.sprite_frames:
				if enemy_icon.sprite_frames.get_animation_names().has(condition[2]):
					enemy_icon.play(condition[2])
			
			break


func on_beat(current_beat: int, measure_relative: int):
	var time: float = GameManager.conductor.seconds_per_step * 2 / GameManager.conductor.stream_player.pitch_scale
	
	NoahTools.bop_tween(player_icon, "scale", Vector2(0.8, 0.8), Vector2(0.9, 0.9), time, Tween.TRANS_QUAD)
	NoahTools.bop_tween(enemy_icon, "scale", Vector2(0.8, 0.8), Vector2(0.9, 0.9), time, Tween.TRANS_QUAD)


func set_player_icons(icons: SpriteFrames):
	player_icon.frames = icons


func set_enemy_icons(icons: SpriteFrames):
	enemy_icon.frames = icons


func set_player_color(color: Color):
	tint_progress = color


func set_enemy_color(color: Color):
	tint_under = color
