extends CharacterBody2D

const SPEED = 250.0
const JUMP_VELOCITY = -350.0

@export var max_health: int = 9
@export var attack_range: float = 150.0
@export var attack_damage: int = 1
@export var knockback_force: Vector2 = Vector2(280.0, -220.0)

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var health: int = max_health
var is_attacking: bool = false
var is_hurt: bool = false

func _ready() -> void:
	add_to_group("player")
	health = max_health

func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Skip movement controls briefly while bouncing back from a hit
	if is_hurt:
		move_and_slide()
		return

	# Jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Attack (F key or "attack" action)
	if (Input.is_action_just_pressed("attack") or Input.is_physical_key_pressed(KEY_F)) and not is_attacking:
		perform_attack()

	# Horizontal movement
	var direction := Input.get_axis("ui_left", "ui_right")
	
	if direction > 0:
		animated_sprite_2d.flip_h = false
	elif direction < 0:
		animated_sprite_2d.flip_h = true
	
	if not is_attacking:
		if direction:
			animated_sprite_2d.play("RUN")
			velocity.x = direction * SPEED
		else:
			animated_sprite_2d.play("IDLE")
			velocity.x = move_toward(velocity.x, 0, SPEED)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

func perform_attack() -> void:
	is_attacking = true
	
	if animated_sprite_2d.sprite_frames.has_animation("ATTACK"):
		animated_sprite_2d.play("ATTACK")
		
	for enemy in get_tree().get_nodes_in_group("enemy"):
		var dist = global_position.distance_to(enemy.global_position)
		if dist <= attack_range and enemy.has_method("take_damage"):
			enemy.take_damage(attack_damage)
				
	await get_tree().create_timer(0.35).timeout
	is_attacking = false

func take_damage(amount: int = 1, attacker_pos: Vector2 = Vector2.ZERO) -> void:
	if is_hurt:
		return
		
	health -= amount
	print("Player HP left: ", health)
	
	if health <= 0:
		get_tree().change_scene_to_file("res://SCENE/game_over.tscn")
		return
		
	# Bounce player away from the enemy
	is_hurt = true
	var push_dir = sign(global_position.x - attacker_pos.x)
	if push_dir == 0:
		push_dir = -1
	velocity = Vector2(push_dir * knockback_force.x, knockback_force.y)
	
	# Brief red flash feedback
	modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(0.25).timeout
	modulate = Color(1, 1, 1)
	is_hurt = false
