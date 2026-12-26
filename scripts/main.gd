extends Node3D

const WORLD_SIZE := 240.0
const GROUND_COLOR := Color(0.34, 0.39, 0.25)
const VEHICLE_COLOR := Color(0.82, 0.63, 0.12)

var vehicle: CharacterBody3D
var camera_pivot: Node3D
var move_speed := 10.0
var mobile_controls := false

func _ready() -> void:
	_setup_input()
	_create_environment()
	_create_ground()
	_create_vehicle()
	_create_camera()
	_create_hud()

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
	var body_mesh := MeshInstance3D.new()
	var body := BoxMesh.new()
	body.size = Vector3(2.2, 1.0, 3.4)
	body_mesh.mesh = body
	var material := StandardMaterial3D.new()
	material.albedo_color = VEHICLE_COLOR
	material.metallic = 0.25
	material.roughness = 0.55
	body_mesh.material_override = material
	body_mesh.position.y = 0.15
	vehicle.add_child(body_mesh)

	var cab_mesh := MeshInstance3D.new()
	var cab := BoxMesh.new()
	cab.size = Vector3(1.45, 1.0, 1.45)
	cab_mesh.mesh = cab
	var cab_material := StandardMaterial3D.new()
	cab_material.albedo_color = Color(0.16, 0.2, 0.19)
	cab_material.metallic = 0.35
	cab_mesh.material_override = cab_material
	cab_mesh.position = Vector3(0, 1.05, -0.25)
	vehicle.add_child(cab_mesh)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 1.5, 3.4)
	collision.shape = shape
	vehicle.add_child(collision)
	add_child(vehicle)

func _create_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 3.5, 0)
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
	panel.custom_minimum_size = Vector2(300, 72)
	var label := Label.new()
	label.text = "DIRT WORLD  |  PROTÓTIPO 0.1\nWASD / setas: mover máquina"
	label.add_theme_font_size_override("font_size", 18)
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


func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_forward", KEY_UP)
	_add_key_action("move_back", KEY_DOWN)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_RIGHT)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)
