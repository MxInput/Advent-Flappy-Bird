extends Node

const icicles_scene = preload("res://scenes/icicles.tscn")

const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 500.0
const GAP_Y_MAX = 720.0

var next_icicle_x = 900.0
var icicle_list = []

var score = 0 #NEW
var game_over = false #NEW
var can_restart = false #NEW

@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = $UI/ScoreLabel #NEW
@onready var message_label = $UI/MessageLabel #NEW
@onready var hs_label = $UI/HSLabel #NEW

func _ready() -> void: #NEW
	if (Stats.high_score != null):
		hs_label.text = str(Stats.high_score)
		
	player.died.connect(_on_player_died)
	#whenever the player emits "died", run the function at the bottom of this script

func _process(_delta: float) -> void:
	borders.position.x = player.position.x

	#hide the "press space" message as soon as santa takes off (NEW)
	if player.started and not game_over:
		message_label.hide()

	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

	#press space to try again once we've crashed (NEW)
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored) #NEW
	# connect each pair's "scored" signal to our function below, just like we did with the coins!
	add_child(icicles)
	icicle_list.append(icicles)

func _on_scored() -> void: #NEW
	score_label.add_theme_font_size_override("font_size", 80)
	score_label.sized_up = true
	score += 1
	score_label.text = str(score)

func _on_player_died() -> void: #NEW
	if (Stats.high_score == null || Stats.high_score < score):
		Stats.high_score = score
		hs_label.text = "NEW HIGH SCORE"
		
	game_over = true
	message_label.text = "oh no, the bird's journey has ended early :<\npress space to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	#"await" pauses this function for half a second so you can't instantly restart
	#by accident while you're still spamming the jump button
	can_restart = true
