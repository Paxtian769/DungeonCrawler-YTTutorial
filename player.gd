extends Area3D

@export var move_distance: float = 3.0
@export var move_speed: float = 0.4
@export var turn_speed: float = 0.2

@onready var forward_ray: RayCast3D = $ForwardRay
@onready var backward_ray: RayCast3D = $BackwardRay
@onready var left_ray: RayCast3D = $LeftRay
@onready var right_ray: RayCast3D = $RightRay
@onready var camera: Camera3D = $CanvasLayer/SubViewportContainer/SubViewport/Camera3D
@onready var compass_label: Label = $CanvasLayer/HBoxContainer/CompassLabel

var target_position: Vector3
var is_moving: bool

func _ready() -> void:
	camera.global_transform = global_transform
	camera.global_position.y = 2.5
	target_position = global_position
	is_moving = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if not is_moving:
		if Input.is_action_just_pressed("move_forward"):
			move_forward()
		elif Input.is_action_just_pressed("move_backward"):
			move_backward()
		elif Input.is_action_just_pressed("move_left"):
			strafe_left()
		elif Input.is_action_just_pressed("move_right"):
			strafe_right()
		elif Input.is_action_just_pressed("turn_left"):
			turn_left()
		elif Input.is_action_just_pressed("turn_right"):
			turn_right()
	else:
		camera.global_transform = global_transform
		camera.global_position.y = 2.5

func _physics_process(_delta: float) -> void:
	if is_moving:
		if not global_position == target_position:
			global_position = lerp(global_position, target_position, move_speed)
			if global_position.distance_to(target_position) < 0.1:
				global_position = target_position
				is_moving = false

func strafe_left() -> void:
	if not left_ray.is_colliding():
		is_moving = true
		target_position = global_position - (global_transform.basis.x * move_distance)

func strafe_right() -> void:
	if not right_ray.is_colliding():
		is_moving = true
		target_position = global_position + (global_transform.basis.x * move_distance)

func move_forward() -> void:
	if not forward_ray.is_colliding():
		is_moving = true
		target_position = global_position - (global_transform.basis.z * move_distance)

func move_backward() -> void:
	if not backward_ray.is_colliding():
		is_moving = true
		target_position = global_position + (global_transform.basis.z * move_distance)

func turn_left() -> void:
	is_moving = true
	var target_rotation_y = rotation.y + (PI/2)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUART)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation:y", target_rotation_y, turn_speed)
	tween.finished.connect(func(): is_moving = false)
	update_compass("LEFT")

func turn_right() -> void:
	is_moving = true
	var target_rotation_y = rotation.y - (PI/2)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUART)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation:y", target_rotation_y, turn_speed)
	tween.finished.connect(func(): is_moving = false)
	update_compass("RIGHT")

func update_compass(direction: String) -> void:
	if direction == "RIGHT":
		if compass_label.text == "North":
			compass_label.text = "East"
		elif compass_label.text == "East":
			compass_label.text = "South"
		elif compass_label.text == "South":
			compass_label.text = "West"
		else:
			compass_label.text = "North"
	elif direction == "LEFT":
		if compass_label.text == "North":
			compass_label.text = "West"
		elif compass_label.text == "East":
			compass_label.text = "North"
		elif compass_label.text == "South":
			compass_label.text = "East"
		else:
			compass_label.text = "South"
		
