extends Node2D

signal touched(amount)

var requirement = 1
@onready var label = $RequirementInfo

func _ready() -> void:
	label.text = "Need " + str(requirement) + " gifts"

func _on_score_zone_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		touched.emit(requirement)
