extends CharacterBody2D

const Gravity = 500
const FlapStrength = -200
const MaxDownSpeed = 400

signal died

var dead := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	velocity.y += Gravity * delta
	velocity.y = min(MaxDownSpeed, velocity.y)
	
	if Input.is_action_just_pressed("flap"):
		velocity.y = FlapStrength
		$FlapSound.play()
	move_and_slide()
	if get_slide_collision_count() > 0:
		die()

func die() -> void:
	if dead:
		return
	dead = true
	died.emit()
	set_physics_process(false)
