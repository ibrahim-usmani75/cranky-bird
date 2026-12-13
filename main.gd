extends Node2D

const PIPE_PAIR = preload("res://scenes/pipe_pair.tscn")
const SPAWN_X = 250   
const min_y = 245     
const max_y = 336     

const tints = [Color(1, 1, 1), Color(1, 0.95, 0.9), Color(1, 0.85, 0.8), Color(1, 0.7, 0.65), Color(1, 0.55, 0.5)]

const DISPLAY_LEVELS = [0, 3, 6, 9, 11]

const GAP_SHRINKS = [0.0, 4.0, 8.0, 12.0, 14.0]

var score := 0

var can_restart := false

const SPEEDS = [150.0, 175.0, 200.0, 230.0, 260.0]
const ANIMS = ["calm", "unbothered", "agitated", "furious", "rage"]
const SPACING = 270.0

var crank_level := 0

func _on_spawn_timer_timeout() -> void:
	var pipe = PIPE_PAIR.instantiate()
	pipe.position = Vector2(SPAWN_X, randf_range(min_y, max_y))
	pipe.speed = SPEEDS[crank_level]
	add_child(pipe)
	pipe.set_gap_shrink(GAP_SHRINKS[crank_level])
	pipe.scored.connect(_on_pipe_scored)
	
func _ready() -> void:
	$player.died.connect(_on_player_died)
	set_crank(0)

func _on_player_died() -> void:
	$HitSound.play()
	$SpawnTimer.stop()
	get_tree().call_group("pipes", "set_process", false)
	$CanvasLayer/GameOverLabel.text = "GAME OVER\nScore: %d\nPress SPACE to restart" % score
	$CanvasLayer/GameOverLabel.visible = true
	await get_tree().create_timer(0.5).timeout
	can_restart = true
	
func _on_pipe_scored() -> void:
	$ScoreSound.play()
	score += 1
	$CanvasLayer/ScoreLabel.text = str(score)

func _process(delta: float) -> void:
	if can_restart and Input.is_action_just_pressed("flap"):
		get_tree().reload_current_scene()
	if $player.dead:
		return
	if Input.is_action_just_pressed("crank_up"):
		$CrankSound.play()
		set_crank(crank_level + 1)
		
func set_crank(level: int) -> void:
	crank_level = clampi(level, 0, SPEEDS.size() - 1)
	var speed = SPEEDS[crank_level]
	$SpawnTimer.wait_time = SPACING / speed
	get_tree().call_group("pipes", "set_speed", speed)
	$player/AnimatedSprite2D.play(ANIMS[crank_level])
	$CanvasLayer/CrankLabel.text = "CRANK: %d" % DISPLAY_LEVELS[crank_level]
	create_tween().tween_property($Background, "modulate", tints[crank_level], 1.0)
