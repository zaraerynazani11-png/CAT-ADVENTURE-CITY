extends CharacterBody2D

@export var dialogue_lines: Array[String] = [
	"Meow! Welcome to the City!.",
	"I HAVE A QUEST FOR YOU.  <press enter>",
	"FIND ME MY 3 BLUE FISH AND 3 RED FISH. <press enter>",
	"IF YOU SEE A BLUE CAT MAKE SURE TO ATTACK!.<press enter>",
	"PRESS F TO ATTACK IT!.<press enter>",
	"GOOD LUCK!",
	"I SAID GO!"
]

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_area: Area2D = $chat_detection_area
@onready var dialogue_box: PanelContainer = %DialogueBox
@onready var dialogue_label: Label = %DialogueBox/DialogueLabel

var player_in_range: bool = false
var is_chatting: bool = false
var current_line: int = 0

func _ready() -> void:
	if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("idle"):
		animated_sprite.play("idle")
	
	dialogue_box.visible = false
	
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("ui_accept"):
		advance_dialogue()

func advance_dialogue() -> void:
	if not is_chatting:
		is_chatting = true
		current_line = 0
		dialogue_box.visible = true
		show_line()
	else:
		current_line += 1
		if current_line < dialogue_lines.size():
			show_line()
		else:
			end_dialogue()

func show_line() -> void:
	dialogue_label.text = dialogue_lines[current_line]

func end_dialogue() -> void:
	is_chatting = false
	current_line = 0
	dialogue_box.visible = false

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body != self:
		player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and body != self:
		player_in_range = false
		if is_chatting:
			end_dialogue()
