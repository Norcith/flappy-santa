extends Area2D

signal collected

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# delete the gift once it leaves the screen
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		collected.emit()
		queue_free()
