extends SceneTree

var failures: Array[String] = []

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn") as PackedScene
	_check(scene != null, "Main scene should load")
	if scene == null:
		_finish()
		return

	var main: Node = scene.instantiate()
	root.add_child(main)

	var player: Node2D = main.get_node_or_null("Player") as Node2D
	var coins: Node = main.get_node_or_null("Coins")
	var score_label: Label = main.get_node_or_null("HUD/ScoreLabel") as Label

	_check(player != null, "Player node should exist")
	_check(coins != null, "Coins node should exist")
	_check(score_label != null, "ScoreLabel node should exist")

	if player == null or coins == null or score_label == null:
		main.queue_free()
		_finish()
		return

	_check(coins.get_child_count() == 5, "There should be five coins")
	_check(score_label.text == "Score: 0 / 5", "Initial HUD should show zero score")

	var first_coin: Area2D = coins.get_child(0) as Area2D
	main._on_coin_body_entered(player, first_coin)
	_check(score_label.text == "Score: 1 / 5", "Collecting one coin should increment score")
	_check(first_coin.visible == false, "Collected coin should be hidden")
	_check(first_coin.get_meta("collected", false) == true, "Collected coin should be marked")

	main._on_coin_body_entered(player, first_coin)
	_check(score_label.text == "Score: 1 / 5", "Collected coin should not score twice")

	for index in range(1, coins.get_child_count()):
		main._on_coin_body_entered(player, coins.get_child(index))

	_check(score_label.text == "You win - press R to restart", "All coins should trigger win text")

	main.reset_game()
	_check(score_label.text == "Score: 0 / 5", "Reset should restore score text")
	_check(player.global_position == Vector2(400.0, 300.0), "Reset should restore player start")

	for coin in coins.get_children():
		_check(coin.visible == true, "Reset should show every coin")
		_check(coin.monitoring == true, "Reset should monitor every coin")
		_check(coin.get_meta("collected", false) == false, "Reset should clear collected metadata")

	main.queue_free()
	_finish()

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		printerr("FAIL: " + message)

func _finish() -> void:
	if failures.is_empty():
		print("gameplay_smoke_test: PASS")
		quit(0)
	else:
		printerr("gameplay_smoke_test: FAIL (%d)" % failures.size())
		quit(1)
