extends "res://tests/test_case.gd"

const MenuScene := preload("res://scenes/menu/main_menu.tscn")
const MenuScript := preload("res://scripts/menu/main_menu.gd")


func _open() -> Control:
	var tree := Engine.get_main_loop() as SceneTree
	var m: Control = MenuScene.instantiate()
	tree.root.add_child(m)
	await tree.process_frame
	return m


func test_menu_has_background_image_and_gradient() -> void:
	var m = await _open()
	assert_true(m.background is TextureRect, "el fondo no es una imagen")
	assert_true(m.background.texture != null and m.background.texture.resource_path.ends_with("fondo_menu.jpg"))
	assert_true(m.shade is TextureRect and m.shade.texture is GradientTexture2D, "falta el degradado")
	m.free()


func test_continue_says_where_you_are() -> void:
	var data := {"player_name": "Nacho", "clock": {"day": 7}, "system_id": "encrucijada", "location": "space"}
	assert_eq(MenuScript.continue_detail(data), "Nacho · día 7 · en Encrucijada")
	data["location"] = "base"
	assert_eq(MenuScript.continue_detail(data), "Nacho · día 7 · en tu base")


func test_quality_is_three_buttons() -> void:
	var before := MeshKit.quality()
	var m = await _open()
	assert_eq(m.quality_buttons.size(), 3)
	assert_eq(m.quality_buttons[1].text, "Media")
	m.quality_buttons[1].pressed.emit()
	assert_eq(MeshKit.quality(), 1)
	assert_eq(m.selected_quality(), 1)
	m.quality_buttons[2].pressed.emit()
	assert_eq(MeshKit.quality(), 2)
	MeshKit.set_quality(before)
	m.free()
