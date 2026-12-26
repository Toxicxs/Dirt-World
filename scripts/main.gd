extends Node3D

const WORLD_SIZE := 240.0
const GROUND_COLOR := Color(0.34, 0.39, 0.25)
const MACHINE_YELLOW := Color(0.82, 0.57, 0.08)

var vehicle: CharacterBody3D
var cabin: Node3D
var boom_pivot: Node3D
var arm_pivot: Node3D
var bucket_pivot: Node3D
var move_speed := 10.0
var cabin_speed := 0.9
var hydraulic_speed := 0.65

func _ready() -> void:
	_setup_input()
	_create_environment()
	_create_ground()
	_create_vehicle()
	_create_camera()
	_create_hud()

func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_forward", KEY_UP)
	_add_key_action("move_back", KEY_DOWN)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("cabin_left", KEY_Q)
	_add_key_action("cabin_right", KEY_E)
	_add_key_action("boom_up", KEY_R)
	_add_key_action("boom_down", KEY_F)
	_add_key_action("arm_up", KEY_T)
	_add_key_action("arm_down", KEY_G)
	_add_key_action("bucket_curl", KEY_Y)
	_add_key_action("bucket_dump", KEY_H)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)

func _create_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.69, 0.78)
	environment.ambient_light_energy = 0.55
	world_env.environment = environment
	add_child(world_env)

func _create_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "TerrainPrototype"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(WORLD_SIZE, WORLD_SIZE)
	mesh.mesh = plane
	var material := StandardMaterial3D.new()
	material.albedo_color = GROUND_COLOR
	material.roughness = 1.0
	mesh.material_override = material
	ground.add_child(mesh)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(WORLD_SIZE, 1.0, WORLD_SIZE)
	collision.shape = shape
	collision.position.y = -0.5
	ground.add_child(collision)
	add_child(ground)

func _create_vehicle() -> void:
	vehicle = CharacterBody3D.new()
	vehicle.name = "StarterExcavator"
	vehicle.position = Vector3(0, 1.0, 0)

	var undercarriage := _make_box("Undercarriage", Vector3(2.35, 0.48, 3.55), Color(0.12, 0.13, 0.12))
	undercarriage.position.y = -0.2
	vehicle.add_child(undercarriage)

	for side in [-1.0, 1.0]:
		var track := _make_box("Track", Vector3(0.48, 0.78, 3.65), Color(0.08, 0.09, 0.085))
		track.position = Vector3(side * 1.25, -0.12, 0.0)
		vehicle.add_child(track)

	cabin = Node3D.new()
	cabin.name = "RotatingCabin"
	cabin.position = Vector3(0, 0.25, 0.25)
	vehicle.add_child(cabin)

	var upper_body := _make_box("UpperBody", Vector3(1.85, 0.55, 2.0), MACHINE_YELLOW)
	upper_body.position.y = 0.25
	cabin.add_child(upper_body)

	var cab_mesh := _make_box("OperatorCab", Vector3(1.35, 1.25, 1.35), Color(0.15, 0.2, 0.19))
	cab_mesh.position = Vector3(0, 1.05, 0.35)
	cabin.add_child(cab_mesh)

	var boom_base := _make_box("BoomBase", Vector3(0.9, 0.65, 0.75), MACHINE_YELLOW)
	boom_base.position = Vector3(0, 0.65, -0.7)
	cabin.add_child(boom_base)

	boom_pivot = Node3D.new()
	boom_pivot.name = "BoomPivot"
	boom_pivot.position = Vector3(0, 0.75, -0.85)
	cabin.add_child(boom_pivot)
	var boom := _make_box("MainBoom", Vector3(0.42, 0.42, 2.15), MACHINE_YELLOW)
	boom.position.z = -1.0
	boom_pivot.add_child(boom)

	arm_pivot = Node3D.new()
	arm_pivot.name = "ArmPivot"
	arm_pivot.position.z = -2.0
	boom_pivot.add_child(arm_pivot)
	var arm := _make_box("DipperArm", Vector3(0.32, 0.32, 1.75), Color(0.91, 0.66, 0.1))
	arm.position.z = -0.82
	arm_pivot.add_child(arm)

	bucket_pivot = Node3D.new()
	bucket_pivot.name = "BucketPivot"
	bucket_pivot.position.z = -1.62
	arm_pivot.add_child(bucket_pivot)
	var bucket := _make_box("Bucket", Vector3(0.78, 0.58, 0.72), Color(0.22, 0.24, 0.23))
	bucket.position = Vector3(0, -0.12, -0.28)
	bucket_pivot.add_child(bucket)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.8, 1.4, 3.8)
	collision.shape = shape
	collision.position.y = -0.05
	vehicle.add_child(collision)
	add_child(vehicle)

func _make_box(part_name: String, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var box := BoxMesh.new()
	box.size = dimensions
	part.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.22
	material.roughness = 0.62
	part.material_override = material
	return part

func _create_camera() -> void:
	var camera_pivot := Node3D.new()
	camera_pivot.position = Vector3(0, 3.0, 0.5)
	vehicle.add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.5, 10.0)
	camera.rotation_degrees = Vector3(-22.0, 0, 0)
	camera.current = true
	camera.fov = 72.0
	camera_pivot.add_child(camera)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(390, 150)
	var label := Label.new()
	label.text = "DIRT WORLD  |  PROTÓTIPO 0.2\nWASD / setas: mover máquina\nQ / E: girar cabine\nR / F: levantar/baixar lança\nT / G: mover braço\nY / H: fechar/abrir caçamba"
	label.add_theme_font_size_override("font_size", 16)
	panel.add_child(label)
	layer.add_child(panel)
	add_child(layer)

func _physics_process(delta: float) -> void:
	if vehicle == null:
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input_dir.x, 0.0, input_dir.y)
	if direction.length() > 1.0:
		direction = direction.normalized()
	vehicle.velocity.x = direction.x * move_speed
	vehicle.velocity.z = direction.z * move_speed
	if not vehicle.is_on_floor():
		vehicle.velocity.y -= 24.0 * delta
	else:
		vehicle.velocity.y = 0.0
	vehicle.move_and_slide()

	if Input.is_action_pressed("cabin_left"):
		cabin.rotate_y(cabin_speed * delta)
	if Input.is_action_pressed("cabin_right"):
		cabin.rotate_y(-cabin_speed * delta)
	if Input.is_action_pressed("boom_up"):
		boom_pivot.rotate_x(hydraulic_speed * delta)
	if Input.is_action_pressed("boom_down"):
		boom_pivot.rotate_x(-hydraulic_speed * delta)
	if Input.is_action_pressed("arm_up"):
		arm_pivot.rotate_x(hydraulic_speed * delta)
	if Input.is_action_pressed("arm_down"):
		arm_pivot.rotate_x(-hydraulic_speed * delta)
	if Input.is_action_pressed("bucket_curl"):
		bucket_pivot.rotate_x(hydraulic_speed * delta)
	if Input.is_action_pressed("bucket_dump"):
		bucket_pivot.rotate_x(-hydraulic_speed * delta)
