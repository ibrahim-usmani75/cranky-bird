extends Node2D

var speed := 150.0

signal scored

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("pipes")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.x -= (speed * delta)
	if position.x <= -200:
		queue_free()


func _on_score_zone_body_entered(body: Node2D) -> void:
	scored.emit()

func set_speed(new_speed: float):
	speed = new_speed
	
func set_gap_shrink(amount: float) -> void:
	$TopPipe.position.y += amount / 2.0
	$BottomPipe.position.y -= amount / 2.0	
