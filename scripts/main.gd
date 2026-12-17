extends Node

const icicles_scene = preload("res://scenes/icicles.tscn")
const gift_scene = preload("res://scenes/gift.tscn")
const chimney_scene = preload("res://scenes/chymney.tscn")

const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0

const CHIMNEY_CHANCE = 0.08

const GIFT_CHANCE = 0.35   # chance per gap between icicles
const GIFT_Y_MIN = 180.0
const GIFT_Y_MAX = 460.0

var next_icicle_x = 900.0
var icicle_list = []

var score = 0 #NEW
var game_over = false #NEW
var can_restart = false #NEW
var gifts = 0
var spawned_gifts = 0


@onready var gift_label = $UI/GiftLabel
@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = $UI/ScoreLabel #NEW
@onready var message_label = $UI/MessageLabel #NEW

func _ready() -> void: #NEW
	player.died.connect(_on_player_died)
	#whenever the player emits "died", run the function at the bottom of this script


func _process(delta: float) -> void:
	borders.position.x = player.position.x

	#hide the "press space" message as soon as santa takes off (NEW)
	if player.started and not game_over:
		message_label.hide()

	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		if randf() < CHIMNEY_CHANCE and spawned_gifts > 0:
			spawn_chimney(next_icicle_x)
		else:
			spawn_icicles(next_icicle_x)
		if randf() < GIFT_CHANCE:
			spawn_gift(next_icicle_x + SPACING / 2.0)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

	#press space to try again once we've crashed (NEW)
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()


func _collect_gift() -> void:
	gifts += 1
	gift_label.text = "Gifts: " +str(gifts)
	

func spawn_gift(x: float) -> void:
	var gift = gift_scene.instantiate()
	gift.position = Vector2(x, randf_range(GIFT_Y_MIN, GIFT_Y_MAX))
	gift.collected.connect(_collect_gift)
	add_child(gift)
	spawned_gifts += 1

func spawn_chimney(x: float) -> void:
	var chimney = chimney_scene.instantiate()
	chimney.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	chimney.requirement = randi_range(1, mini(spawned_gifts, 3))
	spawned_gifts -= chimney.requirement # these are now "reserved"
	chimney.touched.connect(_on_touched)
	add_child(chimney) # _ready() runs here and sets the text
	icicle_list.append(chimney)

func _on_touched(amount: int) -> void:
	if gifts < amount:
		player.die()
		return
	gifts -= amount
	gift_label.text = "Gifts: " + str(gifts)
	
	
func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored) #NEW
	# connect each pair's "scored" signal to our function below, just like we did with the coins!
	add_child(icicles)
	icicle_list.append(icicles)

func _on_scored() -> void: #NEW
	score += 1
	score_label.text = str(score)

func _on_player_died() -> void: #NEW
	game_over = true
	message_label.text = "oh no, the reindeer are not impressed :(\npress space to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	#"await" pauses this function for half a second so you can't instantly restart
	#by accident while you're still spamming the jump button
	can_restart = true
