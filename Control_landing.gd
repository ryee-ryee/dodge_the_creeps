extends Control

func _ready():
	var aboutPanel = get_node("Panel")
	var btn = get_node("Quit_btn")
	var btn2 = get_node("Start_btn")
	var btn3 = get_node("Button")
	var menuPanel = get_node("Panel2")
	var theme = Theme.new()

	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color8(135, 206, 235)
	normal_style.corner_radius_top_left = 40
	normal_style.corner_radius_top_right = 40
	normal_style.corner_radius_bottom_left = 40
	normal_style.corner_radius_bottom_right = 40
	normal_style.border_color = Color8(0, 0, 0)
	normal_style.shadow_color = Color(0, 0, 0, 0.3)
	normal_style.shadow_size = 10
	normal_style.shadow_offset = Vector2(4, 4)
	normal_style.set_border_width_all(8)
	normal_style.border_color = Color.white
	var hover_style = normal_style.duplicate()
	hover_style.bg_color = Color8(100, 200, 255)

	var pressed_style = normal_style.duplicate()
	pressed_style.bg_color = Color8(30, 144, 255)

	var focus_style = normal_style.duplicate()
	focus_style.bg_color = Color8(180, 220, 250)

	theme.set_stylebox("normal", "Button", normal_style)
	theme.set_stylebox("hover", "Button", hover_style)
	theme.set_stylebox("pressed", "Button", pressed_style)
	theme.set_stylebox("focus", "Button", focus_style)

	btn.theme = theme
	btn2.theme = theme

	var theme2 = Theme.new()

	var btn3_normal = StyleBoxFlat.new()
	btn3_normal.bg_color = Color8(150, 0, 0)
	btn3_normal.corner_radius_top_left = 50
	btn3_normal.corner_radius_top_right = 50
	btn3_normal.corner_radius_bottom_left = 50
	btn3_normal.corner_radius_bottom_right = 50
	btn3_normal.shadow_color = Color(0, 0, 0, 0.4)
	btn3_normal.shadow_size = 12
	btn3_normal.shadow_offset = Vector2(3, 3)
	btn3_normal.border_color = Color8(255, 105, 180)

	var btn3_hover = btn3_normal.duplicate()
	btn3_hover.bg_color = Color8(255, 0, 0)

	var btn3_pressed = btn3_normal.duplicate()
	btn3_pressed.bg_color = Color8(255, 105, 180)

	var btn3_focus = btn3_normal.duplicate()
	btn3_focus.bg_color = Color8(255, 200, 210)

	theme2.set_stylebox("normal", "Button", btn3_normal)
	theme2.set_stylebox("hover", "Button", btn3_hover)
	theme2.set_stylebox("pressed", "Button", btn3_pressed)
	theme2.set_stylebox("focus", "Button", btn3_focus)

	btn3.theme = theme2
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color8(245, 245, 245)
	panel_style.corner_radius_top_left = 20
	panel_style.corner_radius_top_right = 20
	panel_style.corner_radius_bottom_left = 20
	panel_style.corner_radius_bottom_right = 20
	panel_style.border_color = Color8(0, 0, 0)
	panel_style.shadow_color = Color(0, 0, 0, 0.2)
	panel_style.shadow_size = 8
	panel_style.shadow_offset = Vector2(3, 3)
	panel_style.bg_color = Color(0.3, 0.3, 0.3, 0.8)
	
	aboutPanel.add_stylebox_override("panel", panel_style)
	
	var panel2_style = StyleBoxFlat.new()
	panel2_style.bg_color = Color8(245, 245, 245)
	panel2_style.shadow_color = Color(0, 0, 0, 0.2)
	panel2_style.shadow_size = 8
	panel2_style.shadow_offset = Vector2(3, 3)
	panel2_style.bg_color = Color(0.3, 0.3, 0.3, 0.8)
	panel2_style.border_width_right = 8
	panel2_style.border_color = Color.black
	menuPanel.add_stylebox_override("panel", panel2_style)

func _on_Quit_btn_pressed():
	get_node("ExitDialog").visible = true


func _on_ExitDialog_confirmed():
	get_tree().quit()


func _on_Start_btn_pressed():
	get_tree().change_scene("res://Game.tscn")

func _on_Button_pressed():
	$Panel.visible = true
	$Panel.modulate.a = 0
	
	var tween = Tween.new()
	add_child(tween)
	tween.interpolate_property(
		$Panel, "modulate:a",
		0.0, 1.0, 0.5, Tween.TRANS_SINE, Tween.EASE_IN_OUT
	)
	tween.start()

func _on_Close_btn_pressed():
	$Panel.visible = false


func _on_Button2_pressed():
	$Panel2.visible = true


func _on_exit_pressed():
	$Panel2.visible = false
