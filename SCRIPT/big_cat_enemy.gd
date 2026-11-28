extends CharacterBody2D

enum State { SIT, IDLE, ATTACK, DYING }

@export var speed: float = 120.0
@export var health: int = 4
@export var dialogue_text: String = "Hey! Stay back!"
@export var chat_range: float = 150.0
@export var attack_range: float = 130.0
@export var attack_damage: int = 1

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var dialogue_box: Control = $Dialoguebox
@onready var dialogue_label: Label = $Dialoguebox/DialogueLabel

var current_state: State = State.SIT
var player: Node2D = null
var can_attack: bool = true
var interact_pressed: bool = false

func _ready() -> void:
	add_to_group("enemy")
	dialogue_box.hide()
	dialogue_label.text = dialogue_text
	anim.play("sit")

func _physics_process(delta: float) -> void:
	if current_state == State.DYING:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if player == null:
		player = get_tree().get_first_node_in_group("player")
		move_and_slide()
		return

	var distance = global_position.distance_to(player.global_position)

	# 1. Sitting & Chatting State
	if current_state == State.SIT:
		velocity.x = 0
		if distance <= chat_range:
			var e_down = Input.is_action_just_pressed("interact") or Input.is_physical_key_pressed(KEY_E)
			if e_down and not interact_pressed:
				dialogue_box.visible = !dialogue_box.visible
			interact_pressed = e_down
		else:
			dialogue_box.hide()
			interact_pressed = false
		move_and_slide()
		return

	# 2. Provoked: Chase & Attack State
	anim.flip_h = player.global_position.x < global_position.x

	if distance <= attack_range:
		velocity.x = 0
		if can_attack and current_state != State.ATTACK:
			start_attack()
	elif current_state != State.ATTACK:
		current_state = State.IDLE
		anim.play("idle")
		var direction = sign(player.global_position.x - global_position.x)
		velocity.x = direction * speed
	if not is_inside_tree():
		return
	move_and_slide()

func start_attack() -> void:
	current_state = State.ATTACK
	can_attack = false
	anim.play("attack")
	
	if player and is_instance_valid(player) and player.has_method("take_damage"):
		player.take_damage(attack_damage, global_position)
		
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.5).timeout
	if not is_inside_tree() or current_state == State.DYING:
		return
	current_state = State.IDLE
		
	await get_tree().create_timer(0.7).timeout
	if is_inside_tree():
		can_attack = true

func take_damage(amount: int = 1) -> void:
	if current_state == State.DYING:
		return
		
	if current_state == State.SIT:
		dialogue_box.hide()
		current_state = State.IDLE
		
	health -= amount
	print("Enemy HP left: ", health)
	if health <= 0:
		die()
	else:
		modulate = Color(1, 0.4, 0.4)
		await get_tree().create_timer(0.15).timeout
		if is_instance_valid(self):
			modulate = Color(1, 1, 1)

func die() -> void:
	current_state = State.DYING
	dialogue_box.hide()
	queue_free()
