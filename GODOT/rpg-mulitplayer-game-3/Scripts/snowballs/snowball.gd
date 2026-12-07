extends RigidBody3D
class_name Snowball
var speed: float = 15.0
var player_dir: Vector3
var held: bool = true:
	set(new_val):
		held = new_val
		sleeping = held
	get:
		return held
func _on_ready():
	sleeping = true

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if held:
		linear_velocity = Vector3(0,0,0)
		gravity_scale = 0
func _process(delta: float) -> void:
	if !held:
		var dir = 1
		global_position += dir*speed*delta 
	

func _shoot(lookingat: Vector3):
	held = false
	#linear_velocity = speed * lookingat
	gravity_scale = 1


func _on_body_entered(body: Node) -> void:
	if !held:
		print("collided")
		queue_free()
