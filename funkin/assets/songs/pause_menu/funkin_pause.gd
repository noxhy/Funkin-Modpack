extends Node

## Dictionary of pages of options
var pages: Dictionary[StringName, Array] = {
	&"default": [&"Resume", &"Options", &"Restart", &"Change Difficulty", &"Exit"],
	&"charting": [&"Resume", &"Options", &"Restart", &"Return to editor"],
	&"difficulties": [&'Back']
}

## Scene to enter when exiting
var exit_scene: String = 'uid://c3lux2ajoe1g6' # default is chart editor

## The current loaded page from [member pages]
var cur_page: Array = []

## The current index within [member cur_page]
var cur_selected: int = 0

var option_nodes: Array[Node] = []
var current_credit: int = -1
var changing_difficulty: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if GameManager.current_song:
		if GameManager.current_song.difficulties.is_empty():
			pages.get(&"default").erase(&"Change Difficulty")
		
		for difficulty in GameManager.current_song.difficulties:
			pages.difficulties.append(difficulty)
	else:
		pages.get(&"default").erase(&"Change Difficulty")
	
	match GameManager.play_mode:
		GameManager.PLAY_MODE.CHARTING:
			load_page(&"charting")
		_:
			load_page(&"default")
	
	%"Song Name".text = GameManager.current_song.title
	_on_timer_timeout()
	match GameManager.play_mode:
		GameManager.PLAY_MODE.PLAYLIST:
			%"Other Info".text = str(GameManager.week_deaths, " Blue Balls")
			exit_scene = 'uid://lh8hi5dk1sja'
		
		_:
			%"Other Info".text = str(GameManager.deaths, " Blue Balls")
			exit_scene = 'uid://gbra80y44814'
	
	change_selection(cur_selected)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta) -> void:
	var axis = NoahTools.get_input_axis_just_pressed(&"menu_down", &"menu_up")
	
	if axis:
		change_selection(cur_selected - axis)
	if Input.is_action_just_pressed(&"menu_cancel") or Input.is_action_just_pressed(&"menu_accept"):
		select_option(cur_selected)

func load_page(page: String):
	for node in option_nodes:
		node.queue_free()
	
	option_nodes.clear()
	cur_page = pages.get(page)
	
	for i in cur_page:
		var menu_option_instance = load("uid://55odtbd2v2ql").instantiate()
		
		menu_option_instance.position.x = -640 + 45
		menu_option_instance.position.y = 0
		menu_option_instance.text = i.to_upper()
		
		$UI.add_child(menu_option_instance)
		menu_option_instance.label.forced_anim_suffix = &" bold"
		option_nodes.append(menu_option_instance)
		menu_option_instance.add_to_group(&"options")

## Changes selection directly to a given key
func change_selection(i: int):
	SoundManager.scroll.play()
	
	cur_selected = wrapi(i, 0, cur_page.size())
	
	var index = -cur_selected
	
	var tween = create_tween()
	tween.set_parallel(true)
	for j in option_nodes:
		tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var node_position = Vector2(45 + (25 * index), 360 + index * 175)
		tween.tween_property(j, "position", node_position, 0.25)
		j.modulate = Color(0.5, 0.5, 0.5)
		index += 1
	
	option_nodes[cur_selected].modulate = Color(1, 1, 1)

func select_option(i: int):
	var option = cur_page[i]
	
	match option.to_lower():
		&"resume": resume()
		&"options": open_options_menu()
		&"restart": restart()
		&"exit": exit_menu()
		&"return to editor": open_chart_editor()
		
		&"change difficulty":
			load_page(&"difficulties")
			change_selection(0)
			changing_difficulty = true
		
		&"back":
			load_page(&"default")
			change_selection(0)
			changing_difficulty = false
		_:
			if changing_difficulty:
				change_difficulty(option)

func resume() -> void:
	get_tree().paused = false
	Signals.unpaused.emit()
	queue_free()

func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func open_options_menu() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	Global.change_scene_to(Constants.OPTIONS_MENU_SCENE)

func exit_menu() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	GameManager.reset_stats()
	Global.change_scene_to(exit_scene)

func open_chart_editor() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	GameManager.reset_stats()
	Global.change_scene_to(Constants.CHART_EDITOR_SCENE)

func change_difficulty(difficulty: String):
	GameManager.difficulty = difficulty
	GameManager.deaths = 0
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_timer_timeout() -> void:
	current_credit += 1
	var tween: Tween = create_tween()
	tween.tween_property(%Credits, "self_modulate:a", 0.0, 0.5)
	tween.tween_property(%Credits, "self_modulate:a", 1.0, 0.5).set_delay(0.5)
	await get_tree().create_timer(0.5).timeout
	if current_credit % 2 == 0:
		%Credits.text = str("Artist: ", GameManager.current_song.artist)
	else:
		%Credits.text = str("Charter: ", GameManager.current_song.charter)
