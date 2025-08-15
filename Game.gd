extends Node2D

var enemy_scene = preload("res://Enemy.tscn")
var power_up_scene = preload("res://invisibility.tscn")
onready var shake_cam = $ShakeCam 
var score = 0
var screen_size
var is_paused := false
var shake_amount = 0.0
var shake_decay = 0.90

func _ready():
	randomize()
	screen_size = get_viewport().size
	reset_player_position()
	get_node("Music").play()
	$CanvasLayer/Panel.visible
	get_node("CanvasLayer/HighScore").text = "High Score: " + str(Global.high_score)
	get_node("CanvasLayer/HighScore").visible = true
	var initial_volume = get_node("CanvasLayer/Panel/HSlider").value / 1.5
	var db = linear2db(clamp(initial_volume, 0.001, 1.5))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), db)
func reset_player_position():
	var pos = Vector2(screen_size.x / 2, screen_size.y / 2)
	get_node("Player").position = pos

func _on_Player_body_entered(_body):
	var player = get_node("Player")
	if player.is_invisible or not player.alive:
		return
	shake_amount = 15
	player.lose_life()

	var lives_label = get_node("CanvasLayer/lives")
	lives_label.text = "Remaining Lives: %d" % player.lives
	lives_label.visible = true
	
	get_node("CanvasLayer/playerhit2").visible = true

	yield(get_tree().create_timer(1), "timeout")
	get_node("CanvasLayer/playerhit2").visible = false
	get_node("CanvasLayer/lives").visible = false
	
	if player.lives == 0:
		get_node("CanvasLayer/playerhit").visible = true
		get_node("Death").play()
		get_node("Music").stop()

		if score > Global.high_score:
			Global.high_score = score
			print("New session high score:", Global.high_score)
			$CanvasLayer/newHighScore.text = "New High Score: " + str(Global.high_score)
			$CanvasLayer/newHighScore.visible = true
			$CanvasLayer/Score.visible = false
		yield(get_tree().create_timer(2.6), "timeout")

		get_node("CanvasLayer/HighScore").text = "High Score: " + str(Global.high_score)
		get_node("CanvasLayer/HighScore").visible = true

		get_tree().reload_current_scene()
		get_tree().paused = false # to prevent pausing the game, if pause is clicked and then restart if dead

	else:
		get_node("CanvasLayer/playerhit").visible = false
		get_node("Death").play()

func _on_Timer_timeout():
	var enemy = enemy_scene.instance()
	var enemy_spawn_location = get_node("EnemyPath/EnemySpawnLocation")
	enemy_spawn_location.offset = randi()

	var direction = enemy_spawn_location.rotation + PI / 2
	enemy.position = enemy_spawn_location.position
	direction += rand_range(-PI / 4, PI / 4)
	enemy.rotation = direction

	var velocity = Vector2(rand_range(150, 250), 0)
	enemy.linear_velocity = velocity.rotated(direction)

	get_node("Enemys").add_child(enemy)
	get_node("Timer").wait_time *= 1.00

func _on_Start_pressed():
	
	get_node("CanvasLayer/Start").visible = false
	get_node("CanvasLayer/Button").visible = false
	get_node("CanvasLayer/playerhit").visible = false
	get_node("health_bar").visible = true
	for child in get_node("Enemys").get_children():
		child.queue_free()

	get_node("CanvasLayer/HighScore").visible = false
	get_node("CanvasLayer/Score").visible = false
	get_node("CanvasLayer/Dodge2").visible = true
	get_node("CanvasLayer/Dodge").visible = false

	yield(get_tree().create_timer(2), "timeout")
	get_node("CanvasLayer/Dodge2").visible = false
	get_node("CanvasLayer/Dodge").visible = false

	get_node("CanvasLayer/Score").visible = true
	score = 0
	get_node("CanvasLayer/Score").text = "0"
	get_node("ScoreTimer").start()

	get_node("Player").alive = true
	get_node("Player").lives = 3
	get_node("Timer").wait_time = 0.5
	get_node("Timer").start()

	get_node("CanvasLayer/HighScore").text = "High Score: " + str(Global.high_score)
	get_node("CanvasLayer/HighScore").visible = false

func _spawn_invisibility_powerup():
	var powerup = power_up_scene.instance()
	powerup.position = Vector2(rand_range(0, screen_size.x), rand_range(0, screen_size.y))
	add_child(powerup)
	powerup.connect("picked_up", get_node("Player"), "_activate_invisibility")
	print("Power-up spawned")

func _on_ScoreTimer_timeout():
	score += 1
	get_node("CanvasLayer/Score").text = str(score)

	if randi() % 10 == 0:
		_spawn_invisibility_powerup()

func _on_Button_pressed():
	get_tree().change_scene("res://Control.tscn")

func _on_Menu_pressed():
	var music = get_node("Music")
	if music.playing:
		music.stop()
	else:
		music.play()

func _on_Button4_pressed():
	get_node("CanvasLayer/Panel/ConfirmationDialog").visible = true

func _on_ConfirmationDialog_confirmed():
	get_tree().quit()

func _on_buttonExit_pressed():
	$CanvasLayer/Panel.visible = false

func _on_Button3_pressed():
	get_tree().reload_current_scene()
	get_tree().paused = not is_paused

func _on_HSlider_value_changed(value):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear2db(value))

func toggle_pause():
	is_paused = not is_paused
	get_tree().paused = is_paused
	$CanvasLayer/Panel.visible = is_paused

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and event.scancode == KEY_ESCAPE:
		toggle_pause()

func _on_Button2_pressed():
	$CanvasLayer/Panel.visible = true

func _on_resume_pressed():
	toggle_pause()

func _process(delta):
	if shake_amount > 0:
		var offset = Vector2(rand_range(-shake_amount, shake_amount), rand_range(-shake_amount, shake_amount))
		shake_cam.offset = offset
		shake_amount *= shake_decay
	else:
		shake_cam.offset = Vector2.ZERO
