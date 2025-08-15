extends Area2D

signal picked_up

export var duration := 5.0  # optional

func _ready():
	connect("body_entered", self, "_on_invisibility_body_entered")

func _on_invisibility_body_entered(body):
	print("Entered by: ", body.name)
	if body.has_method("_activate_invisibility"):
		print("Player has invisibility method")
		emit_signal("picked_up")
		queue_free()

