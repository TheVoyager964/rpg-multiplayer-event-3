class_name Player
extends CharacterBody3D

const TOKEN_HUD_SCENE: PackedScene = preload("res://UI/token_hud.tscn")
const SNOW_COUNT_SCENE: PackedScene = preload("res://UI/snow_count.tscn")
const Projectile: PackedScene = preload("res://Scenes/Baller/projectile.tscn")

const projectilce_speed = 10.0
const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var gravity:Vector3 = Vector3(0,-12,0)
var SENSITIVITY:float = 1

@export var head: Node3D
@export var cameraHolder: Node3D
@export var camera: Camera3D

@export_group("Interact")
@export var interactRaycast: RayCast3D
@export var interactLabel: Label

var _snow_click_requested: bool = false

func _ready() -> void:
	add_child(TOKEN_HUD_SCENE.instantiate())
	add_child(SNOW_COUNT_SCENE.instantiate())
	interactRaycast.collide_with_areas = true
	interactRaycast.add_exception(self)
	interactLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interactLabel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

# obracanie kamery
func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _can_clean_snow():
		_snow_click_requested = true
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * SENSITIVITY * 0.01)
		cameraHolder.rotate_x(-event.relative.y * SENSITIVITY * 0.01)
		cameraHolder.rotation.x = clamp(cameraHolder.rotation.x, deg_to_rad(-60), deg_to_rad(75))
func make_snowball():
	if SnowballManager.try_make_snowball():
		var projectile_new = Projectile.instantiate()
		%SnowballContainer.add_child(projectile_new)
		
	
	
func shoot_snowball():
	if SnowballManager.try_throw_snowball():
		var projectile_new = %SnowballContainer.get_child(0)
		%SnowballContainer.remove_child(projectile_new)
		get_parent().add_child(projectile_new) 
		projectile_new.global_transform = %SnowballContainer.global_transform
		projectile_new.linear_velocity = projectilce_speed * ( -%SnowballContainer.global_transform.basis.z )
		get_parent().add_child(projectile_new)
		projectile_new.setup(self)
		
	
func _physics_process(delta: float) -> void:
	move(delta)
	checkInteracting(delta)
	#@igorekkedziorek: próbowałem robić śnieżki, nie wyszło :(
	#check_shooting()


func move(delta: float):
	# Add the gravity.
	if not is_on_floor():
		velocity += gravity * delta

	# Handle jump.
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	if Input.is_action_just_pressed("clip"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction = (head.transform.basis * transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	move_and_slide()

func checkInteracting(delta: float):
	var alpha: = 0.0
	var requested_click := _snow_click_requested
	_snow_click_requested = false
	interactRaycast.force_raycast_update()
	var interactCollider := interactRaycast.get_collider()
	if interactCollider is Arcade:
		interactLabel.text = interactCollider.getInteractionText()
		if not interactLabel.text.is_empty():
			alpha = 1.0
		if Input.is_action_just_pressed("interact") and interactCollider.startArcade(self):
			interactLabel.modulate = Color(1, 1, 1, 0)
			alpha = 0.0
	elif interactCollider is SnowPile:
		if requested_click and _can_clean_snow():
			interactCollider.clear_snow()
		interactLabel.text = interactCollider.getInteractionText()
		if not interactLabel.text.is_empty():
			alpha = 1.0
	
	interactLabel.modulate = Color(1, 1, 1, move_toward(
		interactLabel.modulate.a,
		alpha,
		delta / 0.2))

func _can_clean_snow() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	
func check_shooting():
	if Input.is_action_just_pressed("make_snowball"):
		make_snowball()
	elif Input.is_action_just_pressed("shoot"):
		shoot_snowball()
