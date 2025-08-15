extends Area2D

var speed = 400
var screen_size
var alive = false
onready var life_ui = get_node("/root/Game/health_bar/HBoxContainer")

var lives = 3
var is_invisible = false
var invincibility_timer: Timer

func _ready():
	screen_size = get_viewport_rect().size
	alive = true

	invincibility_timer = Timer.new()
	invincibility_timer.one_shot = true
	invincibility_timer.wait_time = 5.0
	invincibility_timer.connect("timeout", self, "_on_invisibility_timeout")
	add_child(invincibility_timer)

	print("Starting Lives:", lives)

func _process(delta):
	if not alive:
		$AnimatedSprite.stop()
		return

	var velocity = Vector2.ZERO

	if Input.is_action_pressed("move_down"):
		velocity.y += 1
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_right"):
		velocity.x += 1

	if velocity != Vector2.ZERO:
		var direction = velocity.normalized()
		position += direction * speed * delta
		position.x = clamp(position.x, 0, screen_size.x)
		position.y = clamp(position.y, 0, screen_size.y)
		$AnimatedSprite.play()
	else:
		$AnimatedSprite.stop()

	if velocity.x != 0:
		$AnimatedSprite.animation = "walk"
		$AnimatedSprite.flip_h = velocity.x < 0

	if velocity.y != 0:
		$AnimatedSprite.animation = "up"
func _activate_invisibility():
	is_invisible = true
	modulate.a = 0.5
	#$CollisionShape2D.disabled = true
	$CollisionShape2D.set_deferred("disabled", true)
	invincibility_timer.start()
	print("Invisibility activated!")

func _on_invisibility_timeout():
	is_invisible = false
	modulate.a = 1.0
	$CollisionShape2D.disabled = false
	print("Invisibility ended.")

func gain_life():
	lives += 1
	print("Gained a life! Total lives: %d" % lives)

func lose_life():
	if is_invisible:
		return
	lives -= 1
	print("Lost a life! Remaining lives: %d" % lives)
	life_ui.get_child(lives).visible = false
	if lives <= 0:
		die()
	else:
		_activate_invisibility()

func die():
	print("Game Over!")
	alive = false
	$AnimatedSprite.stop()
