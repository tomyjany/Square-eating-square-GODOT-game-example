extends Node2D

const TOTAL_COINS := 5

var score := 0
var won := false

@onready var player := $Player
@onready var coins := $Coins
@onready var score_label := $HUD/ScoreLabel

func _ready() -> void:
	for coin in coins.get_children():
		coin.set_meta("collected", false)
		coin.body_entered.connect(_on_coin_body_entered.bind(coin))
	_update_hud()

func _unhandled_input(event: InputEvent) -> void:
	if won and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		reset_game()

func _on_coin_body_entered(body: Node, coin: Area2D) -> void:
	if body != player:
		return
	if coin.get_meta("collected", false):
		return

	coin.set_meta("collected", true)
	coin.visible = false
	coin.set_deferred("monitoring", false)
	score += 1

	if score >= TOTAL_COINS:
		won = true

	_update_hud()

func reset_game() -> void:
	score = 0
	won = false
	player.reset_to_start()

	for coin in coins.get_children():
		coin.set_meta("collected", false)
		coin.visible = true
		coin.monitoring = true

	_update_hud()

func _update_hud() -> void:
	if won:
		score_label.text = "You win - press R to restart"
	else:
		score_label.text = "Score: %d / %d" % [score, TOTAL_COINS]
