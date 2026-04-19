extends CharacterBody3D


@export var kill_y := -10.0
@export var max_health := 100.0
var health: float
var spawn_position: Vector3


@export var speed := 6.0
@export var run_speed := 10.0
@export var jump_force := 5.5
@export var gravity := 12.0


@export var coyote_time := 0.15
@export var jump_buffer_time := 0.15
@export var fast_fall_multiplier := 2.2
@export var low_jump_multiplier := 2.0


@export var mouse_sensitivity := 0.002


@export var punch_damage := 20.0
@export var punch_cooldown := 0.15 
@export var punch_distance := -0.4 # Mantive seu valor original

var esq_parado = Rect2(0, 0, 250, 150)   
var esq_soco   = Rect2(250, 0, 250, 150) 

var dir_parado = Rect2(0, 0, 250, 150)   
var dir_soco   = Rect2(250, 0, 250, 150) 

@onready var hitbox_col = $HitBox/CollisionShape3D
@onready var camera = $Camera3D
@onready var p_esq = $Camera3D/Punho_Dir 
@onready var p_dir = $Camera3D/Punho_Esq 


@onready var health_bar = get_node_or_null("../CanvasLayer/ProgressBar") 

var vez_da_esquerda := true
var can_punch := true
var is_blocking := false 
var jump_count := 0
const MAX_JUMPS := 2
var pitch := 0.0


var coyote_timer := 0.0
var jump_buffer_timer := 0.0

func _ready():
	spawn_position = global_position
	health = max_health
	hitbox_col.disabled = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	p_esq.region_rect = esq_parado
	p_dir.region_rect = dir_parado
	
	atualizar_ui_vida()

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, deg_to_rad(-85), deg_to_rad(85))
		camera.rotation.x = pitch

	
	if not is_blocking:
		if Input.is_action_just_pressed("melee") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
			try_punch()

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time


func take_damage(amount: float):
	if is_blocking:
		
		
		return 
	
	health -= amount
	atualizar_ui_vida()
	
	if health <= 0:
		respawn()

func atualizar_ui_vida():
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = health

func try_punch():
	if not can_punch:
		return

	can_punch = false
	hitbox_col.disabled = false
	
	var tween = create_tween().set_parallel(true)
	
	if vez_da_esquerda:
		p_esq.region_rect = esq_soco
		tween.tween_property(p_esq, "position:z", p_esq.position.z + punch_distance, 0.08)
		await get_tree().create_timer(0.1).timeout
		var tween_back = create_tween()
		p_esq.region_rect = esq_parado
		tween_back.tween_property(p_esq, "position:z", p_esq.position.z - punch_distance, 0.1)
	else:
		p_dir.region_rect = dir_soco
		tween.tween_property(p_dir, "position:z", p_dir.position.z + punch_distance, 0.08)
		await get_tree().create_timer(0.1).timeout
		var tween_back = create_tween()
		p_dir.region_rect = dir_parado
		tween_back.tween_property(p_dir, "position:z", p_dir.position.z - punch_distance, 0.1)

	hitbox_col.disabled = true
	vez_da_esquerda = !vez_da_esquerda
	
	await get_tree().create_timer(punch_cooldown).timeout
	can_punch = true

func _on_hit_box_body_entered(body):
	if body.has_method("take_damage") and body != self:
		body.take_damage(punch_damage)

func _physics_process(delta):
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		is_blocking = true
	else:
		is_blocking = false

	
	var input_dir = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	).normalized()

	var move_vec = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var current_speed = run_speed if Input.is_action_pressed("run") else speed

	velocity.x = move_vec.x * current_speed
	velocity.z = move_vec.z * current_speed

	if is_on_floor():
		coyote_timer = coyote_time
		jump_count = 0
	else:
		coyote_timer -= delta

	if jump_buffer_timer > 0:
		jump_buffer_timer -= delta

	if jump_buffer_timer > 0 and (coyote_timer > 0 or jump_count < MAX_JUMPS):
		velocity.y = jump_force
		jump_count += 1
		jump_buffer_timer = 0
		coyote_timer = 0

	if velocity.y < 0:
		velocity.y -= gravity * fast_fall_multiplier * delta
	elif velocity.y > 0 and not Input.is_action_pressed("jump"):
		velocity.y -= gravity * low_jump_multiplier * delta
	else:
		velocity.y -= gravity * delta

	if global_position.y < kill_y:
		respawn()

	move_and_slide()

func respawn():
	health = max_health
	atualizar_ui_vida()
	global_position = spawn_position
	velocity = Vector3.ZERO
	jump_count = 0
