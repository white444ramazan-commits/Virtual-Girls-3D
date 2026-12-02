extends Node3D

const MOVE_SPEED := 4.2
const TURN_SPEED := 9.0

var actor: CharacterBody3D
var camera: Camera3D
var move_input := Vector2.ZERO
var held := {"left": false, "right": false, "forward": false, "back": false}
var third_person := true
var wave_time := 0.0
var outfit_index := 0
var shirt_materials: Array[StandardMaterial3D] = []
var pants_materials: Array[StandardMaterial3D] = []
var left_arm: Node3D
var status_label: Label

func _ready() -> void:
	_build_environment()
	_build_villa()
	_build_character()
	_build_camera()
	_build_interface()

func _physics_process(delta: float) -> void:
	var keyboard := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	)
	var touch := Vector2(float(held["right"]) - float(held["left"]), float(held["back"]) - float(held["forward"]))
	var direction_input := (keyboard + touch + move_input).limit_length(1.0)
	var direction := Vector3(direction_input.x, 0.0, direction_input.y)
	if direction.length() > 0.05:
		actor.rotation.y = lerp_angle(actor.rotation.y, atan2(-direction.x, -direction.z), delta * TURN_SPEED)
		actor.velocity.x = direction.x * MOVE_SPEED
		actor.velocity.z = direction.z * MOVE_SPEED
	else:
		actor.velocity.x = move_toward(actor.velocity.x, 0.0, MOVE_SPEED * 5.0 * delta)
		actor.velocity.z = move_toward(actor.velocity.z, 0.0, MOVE_SPEED * 5.0 * delta)
	if actor.is_on_floor():
		actor.velocity.y = -0.1
	else:
		actor.velocity.y -= 18.0 * delta
	actor.move_and_slide()

	if wave_time > 0.0:
		wave_time -= delta
		left_arm.rotation.z = lerp(left_arm.rotation.z, -2.0, delta * 9.0)
	else:
		left_arm.rotation.z = lerp(left_arm.rotation.z, 0.0, delta * 7.0)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _mat(color: Color, roughness := 0.72, metallic := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _box(parent: Node3D, label: String, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)
	if parent == self:
		var static_body := StaticBody3D.new()
		static_body.name = label + " Collider"
		static_body.position = pos
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		static_body.add_child(collision)
		add_child(static_body)
	return instance

func _build_villa() -> void:
	var floor_mat := _mat(Color(0.72, 0.69, 0.62))
	var wall_mat := _mat(Color(0.91, 0.89, 0.82))
	var trim_mat := _mat(Color(0.18, 0.22, 0.25), 0.42)
	var glass_mat := _mat(Color(0.32, 0.65, 0.78, 0.42), 0.18, 0.15)
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_box(self, "Villa floor", Vector3(22, 0.3, 18), Vector3(0, -0.18, 0), floor_mat)
	_box(self, "Rear wall", Vector3(22, 4.2, 0.3), Vector3(0, 1.9, -9), wall_mat)
	_box(self, "Left wall", Vector3(0.3, 4.2, 18), Vector3(-11, 1.9, 0), wall_mat)
	_box(self, "Right wall", Vector3(0.3, 4.2, 18), Vector3(11, 1.9, 0), wall_mat)
	_box(self, "Front beam", Vector3(22, 0.35, 0.35), Vector3(0, 4.05, 9), trim_mat)
	for x in [-8.5, -3.0, 3.0, 8.5]:
		_box(self, "Terrace column", Vector3(0.38, 4.0, 0.38), Vector3(x, 1.85, 8.6), wall_mat)
	_box(self, "Panoramic window", Vector3(7.0, 2.6, 0.08), Vector3(0, 2.0, -8.78), glass_mat)
	_box(self, "Sofa base", Vector3(3.2, 0.45, 1.1), Vector3(-4.0, 0.25, -3.0), trim_mat)
	_box(self, "Sofa back", Vector3(3.2, 1.0, 0.3), Vector3(-4.0, 0.85, -3.45), wall_mat)
	_box(self, "Coffee table", Vector3(2.4, 0.16, 1.1), Vector3(-4.0, 0.65, -0.9), trim_mat)
	_box(self, "Kitchen island", Vector3(4.0, 0.9, 1.2), Vector3(5.5, 0.45, -4.8), wall_mat)
	_box(self, "Pool water", Vector3(5.0, 0.12, 3.0), Vector3(0, -0.02, 12.0), glass_mat)
	_box(self, "Pool deck", Vector3(7.0, 0.18, 4.5), Vector3(0, -0.12, 12.0), floor_mat)

func _sphere(parent: Node3D, label: String, radius: float, height: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _capsule(parent: Node3D, label: String, radius: float, height: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _build_character() -> void:
	actor = CharacterBody3D.new()
	actor.name = "PlayableCharacter"
	actor.position = Vector3(0, 0.12, 2.5)
	add_child(actor)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.72
	collision.shape = shape
	collision.position.y = 0.88
	actor.add_child(collision)

	var skin := _mat(Color(0.91, 0.69, 0.55), 0.85)
	var hair := _mat(Color(0.16, 0.075, 0.045))
	var shirt_a := _mat(Color(0.72, 0.12, 0.22))
	var shirt_b := _mat(Color(0.12, 0.34, 0.62))
	var shirt_c := _mat(Color(0.16, 0.48, 0.34))
	var pants_a := _mat(Color(0.12, 0.15, 0.22))
	var pants_b := _mat(Color(0.75, 0.68, 0.56))
	var pants_c := _mat(Color(0.22, 0.22, 0.25))
	shirt_materials = [shirt_a, shirt_b, shirt_c]
	pants_materials = [pants_a, pants_b, pants_c]

	_capsule(actor, "Body", 0.29, 0.78, Vector3(0, 1.12, 0), shirt_a)
	_sphere(actor, "Head", 0.22, 0.43, Vector3(0, 1.78, 0), skin)
	_sphere(actor, "Hair", 0.235, 0.28, Vector3(0, 1.91, -0.035), hair)
	_capsule(actor, "Left leg", 0.105, 0.76, Vector3(-0.13, 0.47, 0), pants_a)
	_capsule(actor, "Right leg", 0.105, 0.76, Vector3(0.13, 0.47, 0), pants_a)
	_box(actor, "Left shoe", Vector3(0.22, 0.12, 0.34), Vector3(-0.13, 0.1, -0.055), _mat(Color(0.08, 0.09, 0.12)))
	_box(actor, "Right shoe", Vector3(0.22, 0.12, 0.34), Vector3(0.13, 0.1, -0.055), _mat(Color(0.08, 0.09, 0.12)))
	left_arm = Node3D.new()
	left_arm.position = Vector3(-0.34, 1.35, 0)
	actor.add_child(left_arm)
	_capsule(left_arm, "Left arm", 0.085, 0.66, Vector3(0, -0.29, 0), skin)
	var right_arm := Node3D.new()
	right_arm.position = Vector3(0.34, 1.35, 0)
	actor.add_child(right_arm)
	_capsule(right_arm, "Right arm", 0.085, 0.66, Vector3(0, -0.29, 0), skin)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	actor.add_child(camera)
	_update_camera()

func _update_camera() -> void:
	if third_person:
		camera.position = Vector3(0, 2.25, 4.8)
		camera.look_at(Vector3(0, 1.2, 0), Vector3.UP)
	else:
		camera.position = Vector3(0, 1.58, -0.05)
		camera.rotation = Vector3.ZERO

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var title := Label.new()
	title.text = "VIRTUAL GIRLS 3D  •  DEMO"
	title.position = Vector2(24, 18)
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color(1, 1, 1))
	root.add_child(title)

	status_label = Label.new()
	status_label.text = "Вилла • Персонаж 01"
	status_label.position = Vector2(26, 52)
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.add_theme_color_override("font_color", Color(0.88, 0.92, 0.96))
	root.add_child(status_label)

	_add_move_button(root, "◀", "left", Vector2(26, -112))
	_add_move_button(root, "▶", "right", Vector2(196, -112))
	_add_move_button(root, "▲", "forward", Vector2(111, -197))
	_add_move_button(root, "▼", "back", Vector2(111, -27))
	_add_action_button(root, "Камера", Vector2(-178, -190), _toggle_camera)
	_add_action_button(root, "Одежда", Vector2(-178, -112), _next_outfit)
	_add_action_button(root, "Помахать", Vector2(-178, -34), _wave)

func _add_move_button(root: Control, caption: String, direction: String, offset: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(76, 76)
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.position = offset
	button.add_theme_font_size_override("font_size", 26)
	button.button_down.connect(func(): held[direction] = true)
	button.button_up.connect(func(): held[direction] = false)
	root.add_child(button)

func _add_action_button(root: Control, caption: String, offset: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(142, 62)
	button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	button.position = offset
	button.pressed.connect(callback)
	root.add_child(button)

func _toggle_camera() -> void:
	third_person = not third_person
	_update_camera()
	status_label.text = "Камера: " + ("от третьего лица" if third_person else "от первого лица")

func _next_outfit() -> void:
	outfit_index = (outfit_index + 1) % shirt_materials.size()
	var body := actor.get_node_or_null("Body") as MeshInstance3D
	var leg_left := actor.get_node_or_null("Left leg") as MeshInstance3D
	var leg_right := actor.get_node_or_null("Right leg") as MeshInstance3D
	if body:
		body.material_override = shirt_materials[outfit_index]
	if leg_left:
		leg_left.material_override = pants_materials[outfit_index]
	if leg_right:
		leg_right.material_override = pants_materials[outfit_index]
	status_label.text = "Комплект одежды: %d / 3" % (outfit_index + 1)

func _wave() -> void:
	wave_time = 1.2
	status_label.text = "Персонаж приветствует вас"
