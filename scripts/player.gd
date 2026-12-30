class_name Player
extends CharacterBody3D

@export var speed: float = 6.0
@export var jump_velocity: float = 7.5
@export var look_sensitivity: float = 0.005

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera: Camera3D
var world: World
var last_chunk := Vector2i(9999, 9999)

func _ready() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.6, 0)
	camera.far = 140.0
	add_child(camera)

	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.75
	col.shape = capsule
	col.position = Vector3(0, 0.875, 0)
	add_child(col)

	# Buscar el nodo World hermano
	world = get_parent().get_node_or_null("World")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		rotate_y(-event.relative.x * look_sensitivity)
		camera.rotate_x(-event.relative.y * look_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -deg_to_rad(85), deg_to_rad(85))
	elif event is InputEventMouseMotion and Input.get_mouse_button_mask() & MOUSE_BUTTON_MASK_LEFT:
		rotate_y(-event.relative.x * look_sensitivity)
		camera.rotate_x(-event.relative.y * look_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -deg_to_rad(85), deg_to_rad(85))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction != Vector3.ZERO:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

	if world != null:
		var c_pos: Vector2i = world.world_to_chunk(global_position)
		if c_pos != last_chunk:
			last_chunk = c_pos
			world.update_chunks(global_position)
