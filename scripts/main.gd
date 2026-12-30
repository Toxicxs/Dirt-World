extends Node3D

const WORLD_SIZE := 240.0
const GROUND_COLOR := Color(0.34, 0.39, 0.25)
const MACHINE_YELLOW := Color(0.82, 0.57, 0.08)

var vehicle: CharacterBody3D
var excavator_vehicle: CharacterBody3D
var dump_truck: CharacterBody3D
var bulldozer: CharacterBody3D
var wheel_loader: CharacterBody3D
var playable_model_roots: Dictionary = {}
var playable_model_metrics: Dictionary = {}
var playable_articulation_counts: Dictionary = {}
var empty_mesh_placeholder: BoxMesh
var loader_arm: Node3D
var loader_bucket: Node3D
var loader_soil: MeshInstance3D
var loader_soil_clumps: Array[MeshInstance3D] = []
var loader_wheels: Array[MeshInstance3D] = []
var loader_lift_sleeves: Array[MeshInstance3D] = []
var loader_lift_pistons: Array[MeshInstance3D] = []
var loader_tilt_sleeves: Array[MeshInstance3D] = []
var loader_tilt_pistons: Array[MeshInstance3D] = []
var loader_arm_angle := 0.0
var loader_bucket_angle := 0.0
var loader_load := 0.0
var loader_scoop_effect_count := 0
var loader_capacity := 5.5
var transfer_source: CharacterBody3D
var transfer_initial_source_load := 0.0
var transfer_initial_truck_load := 0.0
var transfer_amount_total := 0.0
var dozer_blade_pivot: Node3D
var dozer_blade_angle := 0.0
var dozer_track_parts: Array[MeshInstance3D] = []
var dozer_grade_timer := 0.0
var dozer_track_stamp_timer := 0.0
var dump_bed_pivot: Node3D
var dump_bed_angle := 0.0
var truck_load := 0.0
var truck_capacity := 18.0
var azurite_deposits: Array[Dictionary] = []
var azurite_deposit_root: Node3D
var excavator_azurite := 0.0
var excavator_azurite_capacity := 3.0
var truck_azurite := 0.0
var truck_azurite_capacity := 12.0
var azurite_label: Label
var azurite_sold := 0.0
var azurite_sale_price := 420.0
var azurite_effect_cooldown := 0.0
var azurite_effect_count := 0
var truck_azurite_visual: MeshInstance3D
var excavator_azurite_crystals: Array[MeshInstance3D] = []
var azurite_transfer_in_progress := false
var azurite_transfer_initial_excavator := 0.0
var azurite_transfer_initial_truck := 0.0
var azurite_transfer_amount := 0.0
var truck_cargo_visual: MeshInstance3D
var truck_wheel_parts: Array[MeshInstance3D] = []
var truck_front_wheels: Array[MeshInstance3D] = []
var cabin: Node3D
var boom_pivot: Node3D
var arm_pivot: Node3D
var bucket_pivot: Node3D
var move_speed := 10.0
var cabin_speed := 0.9
var hydraulic_speed := 0.65
var camera_pivot: Node3D
var follow_camera: Camera3D
var camera_orbit_speed := 1.35
var camera_zoom_speed := 5.0
var terrain_body: StaticBody3D
var terrain_surface: MeshInstance3D
var terrain_collision: CollisionShape3D
var terrain_material: StandardMaterial3D
var terrain_heights := PackedFloat32Array()
var terrain_resolution := 121
var terrain_step := WORLD_SIZE / float(terrain_resolution - 1)
var terrain_rebuild_timer := 0.0
var excavated_soil := 0.0
var bucket_load := 0.0
var delivered_soil := 0.0
var bucket_capacity := 6.0
var soil_label: Label
var bucket_soil_visual: MeshInstance3D
var boom_rod: MeshInstance3D
var arm_rod: MeshInstance3D
var excavator_hydraulic_sleeves: Array[MeshInstance3D] = []
var excavator_hydraulic_pistons: Array[MeshInstance3D] = []
var truck_bed_hydraulic_sleeves: Array[MeshInstance3D] = []
var truck_bed_hydraulic_pistons: Array[MeshInstance3D] = []
var dozer_hydraulic_sleeves: Array[MeshInstance3D] = []
var dozer_hydraulic_pistons: Array[MeshInstance3D] = []
var delivered_pile: MeshInstance3D
var track_animation_parts: Array[Node3D] = []
var warning_beacon: MeshInstance3D
var animation_clock := 0.0
var unload_in_progress := false
var camera_min_distance := 6.0
var camera_max_distance := 18.0
var fall_recovery_count := 0
var recovery_floor: StaticBody3D
var mission_label: Label
var mission_index := 0
var mission_money := 0
var game_started := false
var title_overlay: Control
var title_layer: CanvasLayer
var menu_content: VBoxContainer
var selected_start_vehicle := "excavator"
var target_fps := 60
var engine_running := true
var work_lights_enabled := false
var vehicle_lights: Array[SpotLight3D] = []
var vehicle_status_label: Label
var operator_root: Node3D
var operator_head: MeshInstance3D
var operator_body: MeshInstance3D
var worker_player: CharacterBody3D
var worker_visual: Node3D
var on_foot := false
var worker_walk_phase := 0.0
var worker_left_arm_pivot: Node3D
var worker_right_arm_pivot: Node3D
var worker_left_leg_pivot: Node3D
var worker_right_leg_pivot: Node3D
var dust_cooldown := 0.0
var dust_material: StandardMaterial3D
var save_status_label: Label
var sun_light: DirectionalLight3D
var world_environment: WorldEnvironment
var rain_particles: GPUParticles3D
var rain_enabled := false
var terrain_wetness := 0.0
var world_time_hours := 9.0
var day_cycle_speed := 0.018
var engine_idle_stream: AudioStreamWAV
var hydraulic_piston_stream: AudioStreamWAV
var digging_soil_stream: AudioStreamWAV
var rain_loop_stream: AudioStreamWAV
var footsteps_gravel_stream: AudioStreamWAV
var engine_audio_players: Dictionary = {}
var hydraulic_audio_players: Dictionary = {}
var digging_audio_players: Dictionary = {}
var rain_audio_player: AudioStreamPlayer
var worker_footsteps_player: AudioStreamPlayer3D
const SAVE_FILE_PATH := "user://dirt_world_save.json"
const WORKER_VEHICLE_INTERACTION_DISTANCE := 4.5
const MISSION_TARGETS := [6.0, 18.0, 36.0]
const MISSION_NAMES := ["Limpeza do terreno", "Abertura da vala", "Preparação da fundação"]
const MISSION_REWARDS := [500, 1200, 2500]

func _ready() -> void:
	_configure_mobile_actions()
	_create_environment()
	_load_audio_assets()
	_create_ground()
	_create_site_props()
	_create_azurite_deposits()
	_create_landscape_details()
	_create_rock_field()
	_create_asset_yard()
	_create_vehicle()
	_create_dump_truck()
	_create_bulldozer()
	_create_wheel_loader()
	_create_camera()
	_create_worker_player()
	_create_hud()
	_create_title_screen()

func _configure_mobile_actions() -> void:
	# Os botões na tela enviam ações virtuais; registrá-las evita ações inexistentes no Android.
	var mobile_actions := [
		"move_left", "move_right", "move_forward", "move_back",
		"cabin_left", "cabin_right", "boom_up", "boom_down",
		"arm_up", "arm_down", "bucket_curl", "bucket_dump",
		"camera_left", "camera_right", "camera_zoom_in", "camera_zoom_out", "dig_ground", "unload_soil", "switch_vehicle", "truck_bed_up", "truck_bed_down", "toggle_engine", "toggle_lights", "dozer_blade_lower", "dozer_blade_raise", "dozer_grade", "loader_arm_up", "loader_arm_down", "loader_bucket_curl", "loader_bucket_dump", "loader_scoop", "toggle_on_foot", "mine_azurite", "save_game", "load_game", "toggle_rain"
	]
	for action_name in mobile_actions:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)

func _create_environment() -> void:
	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun_light.light_energy = 1.15
	sun_light.shadow_enabled = true
	add_child(sun_light)

	world_environment = WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.16, 0.31, 0.52)
	sky_material.sky_horizon_color = Color(0.62, 0.72, 0.82)
	sky_material.ground_bottom_color = Color(0.12, 0.14, 0.12)
	sky_material.ground_horizon_color = Color(0.42, 0.48, 0.42)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.69, 0.78)
	environment.ambient_light_energy = 0.55
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.63, 0.68, 0.70)
	environment.fog_density = 0.0018
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)
	_create_rain_system()

func _load_audio_assets() -> void:
	engine_idle_stream = load("res://assets/audio/engine_idle.wav") as AudioStreamWAV
	hydraulic_piston_stream = load("res://assets/audio/hydraulic_piston.wav") as AudioStreamWAV
	digging_soil_stream = load("res://assets/audio/digging_soil.wav") as AudioStreamWAV
	rain_loop_stream = load("res://assets/audio/rain_loop.wav") as AudioStreamWAV
	footsteps_gravel_stream = load("res://assets/audio/footsteps_gravel.wav") as AudioStreamWAV
	if engine_idle_stream != null:
		engine_idle_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		engine_idle_stream.loop_begin = 0
		engine_idle_stream.loop_end = int(engine_idle_stream.get_length() * engine_idle_stream.mix_rate)
	if rain_loop_stream != null:
		rain_loop_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		rain_loop_stream.loop_begin = 0
		rain_loop_stream.loop_end = int(rain_loop_stream.get_length() * rain_loop_stream.mix_rate)
	rain_audio_player = AudioStreamPlayer.new()
	rain_audio_player.name = "RainAmbienceAudio"
	rain_audio_player.stream = rain_loop_stream
	rain_audio_player.volume_db = -23.0
	add_child(rain_audio_player)

func _create_ground() -> void:
	terrain_body = StaticBody3D.new()
	terrain_body.name = "DeformableConstructionTerrain"
	terrain_surface = MeshInstance3D.new()
	terrain_surface.name = "DiggableReliefSurface"
	terrain_material = StandardMaterial3D.new()
	terrain_material.albedo_color = Color.WHITE
	terrain_material.vertex_color_use_as_albedo = true
	terrain_material.roughness = 1.0
	terrain_surface.material_override = terrain_material
	terrain_body.add_child(terrain_surface)
	terrain_collision = CollisionShape3D.new()
	terrain_collision.name = "DeformableTerrainCollision"
	terrain_body.add_child(terrain_collision)
	terrain_heights.resize(terrain_resolution * terrain_resolution)
	for z in range(terrain_resolution):
		for x in range(terrain_resolution):
			var world_x := -WORLD_SIZE * 0.5 + float(x) * terrain_step
			var world_z := -WORLD_SIZE * 0.5 + float(z) * terrain_step
			terrain_heights[z * terrain_resolution + x] = _terrain_height(world_x, world_z)
	add_child(terrain_body)
	_rebuild_terrain_mesh()
	_create_recovery_floor()

func _rebuild_terrain_mesh() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(terrain_resolution - 1):
		for x in range(terrain_resolution - 1):
			var p00 := _terrain_vertex(x, z)
			var p10 := _terrain_vertex(x + 1, z)
			var p01 := _terrain_vertex(x, z + 1)
			var p11 := _terrain_vertex(x + 1, z + 1)
			_add_colored_terrain_vertex(surface, p00)
			_add_colored_terrain_vertex(surface, p01)
			_add_colored_terrain_vertex(surface, p10)
			_add_colored_terrain_vertex(surface, p10)
			_add_colored_terrain_vertex(surface, p01)
			_add_colored_terrain_vertex(surface, p11)
	surface.generate_normals()
	var generated_mesh := surface.commit()
	terrain_surface.mesh = generated_mesh
	var collision_mesh := generated_mesh.create_trimesh_shape() as ConcavePolygonShape3D
	collision_mesh.backface_collision = true
	terrain_collision.shape = collision_mesh

func _add_colored_terrain_vertex(surface: SurfaceTool, point: Vector3) -> void:
	var variation := sin(point.x * 0.19) * cos(point.z * 0.16) * 0.035
	var height_tint := clampf((point.y + 1.5) * 0.025, -0.04, 0.06)
	var surface_soil := Color(0.40, 0.32, 0.21)
	var deep_strata := Color(0.24, 0.19, 0.15)
	var strata_blend := smoothstep(0.15, 1.0, clampf((-point.y - 0.25) / 2.1, 0.0, 1.0))
	var layered_color := surface_soil.lerp(deep_strata, strata_blend)
	var color := Color(layered_color.r + variation + height_tint, layered_color.g + variation * 0.7 + height_tint, layered_color.b + variation * 0.35 + height_tint * 0.4, 1.0)
	surface.set_color(color)
	surface.add_vertex(point)

func _create_recovery_floor() -> void:
	# Piso de segurança abaixo do mapa para impedir quedas infinitas.
	recovery_floor = StaticBody3D.new()
	recovery_floor.name = "WorldRecoveryFloor"
	recovery_floor.position = Vector3(0.0, -8.0, 0.0)
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(WORLD_SIZE + 40.0, 1.0, WORLD_SIZE + 40.0)
	floor_shape.shape = floor_box
	recovery_floor.add_child(floor_shape)
	add_child(recovery_floor)

func _recover_vehicle_if_fallen() -> void:
	if vehicle.global_position.y < -4.5:
		fall_recovery_count += 1
		if vehicle == dump_truck:
			vehicle.global_position = Vector3(18.0, _terrain_height(18.0, 14.0) + 1.05, 14.0)
		elif vehicle == bulldozer:
			vehicle.global_position = Vector3(-18.0, _terrain_height(-18.0, 10.0) + 0.95, 10.0)
		else:
			vehicle.global_position = Vector3(0.0, _terrain_height(0.0, 0.0) + 0.9, 0.0)
		vehicle.velocity = Vector3.ZERO
		push_warning("Veículo recuperado após perda de contato com o terreno.")

func _terrain_vertex(x: int, z: int) -> Vector3:
	var world_x := -WORLD_SIZE * 0.5 + float(x) * terrain_step
	var world_z := -WORLD_SIZE * 0.5 + float(z) * terrain_step
	return Vector3(world_x, terrain_heights[z * terrain_resolution + x], world_z)

func _dig_terrain(delta: float) -> void:
	terrain_rebuild_timer -= delta
	if not engine_running or terrain_rebuild_timer > 0.0 or not Input.is_action_pressed("dig_ground"):
		return
	if bucket_load >= bucket_capacity:
		return
	# A caçamba precisa estar próxima do solo para remover material.
	var bucket_tip := bucket_pivot.to_global(Vector3(0.0, -0.38, -0.62))
	var local_tip := terrain_body.to_local(bucket_tip)
	if abs(local_tip.x) > WORLD_SIZE * 0.5 - 2.0 or abs(local_tip.z) > WORLD_SIZE * 0.5 - 2.0:
		return
	var grid_x := int(round((local_tip.x + WORLD_SIZE * 0.5) / terrain_step))
	var grid_z := int(round((local_tip.z + WORLD_SIZE * 0.5) / terrain_step))
	grid_x = clampi(grid_x, 1, terrain_resolution - 2)
	grid_z = clampi(grid_z, 1, terrain_resolution - 2)
	var center_index := grid_z * terrain_resolution + grid_x
	var ground_y: float = terrain_heights[center_index]
	if local_tip.y > ground_y + 1.35 or local_tip.y < ground_y - 1.2:
		return
	var removed := 0.0
	var brush_radius := 4.5
	var brush_cells := ceili(brush_radius / terrain_step)
	for z in range(maxi(0, grid_z - brush_cells), mini(terrain_resolution, grid_z + brush_cells + 1)):
		for x in range(maxi(0, grid_x - brush_cells), mini(terrain_resolution, grid_x + brush_cells + 1)):
			var distance := Vector2(float(x - grid_x) * terrain_step, float(z - grid_z) * terrain_step).length()
			if distance > brush_radius:
				continue
			var index := z * terrain_resolution + x
			var falloff := 1.0 - smoothstep(0.0, brush_radius, distance)
			var amount := 0.16 * falloff
			var old_height: float = terrain_heights[index]
			terrain_heights[index] = maxf(-3.5, old_height - amount)
			removed += old_height - terrain_heights[index]
	if removed > 0.001:
		_play_digging_audio(excavator_vehicle)
		# Conversão inicial aproximada para volume de carga, limitada pela caçamba.
		var collected_volume := removed * terrain_step * terrain_step * 0.0016
		var accepted_volume := minf(collected_volume, bucket_capacity - bucket_load)
		bucket_load += accepted_volume
		excavated_soil += accepted_volume
		_refresh_soil_visuals()
		_update_soil_hud()
		_rebuild_terrain_mesh()
		terrain_rebuild_timer = 0.22

func _try_unload_soil() -> void:
	if unload_in_progress:
		return
	if vehicle == excavator_vehicle and bucket_load <= 0.001 and excavator_azurite > 0.001:
		_try_transfer_azurite()
		return
	if vehicle == excavator_vehicle or vehicle == wheel_loader:
		var source_load := bucket_load if vehicle == excavator_vehicle else loader_load
		if source_load <= 0.0:
			return
		var distance_to_truck := Vector2(vehicle.global_position.x - dump_truck.global_position.x, vehicle.global_position.z - dump_truck.global_position.z).length()
		if distance_to_truck > 7.0 or truck_load >= truck_capacity:
			return
		unload_in_progress = true
		transfer_source = vehicle
		transfer_initial_source_load = source_load
		transfer_initial_truck_load = truck_load
		transfer_amount_total = minf(source_load, truck_capacity - truck_load)
		var transfer_tween := create_tween()
		if vehicle == excavator_vehicle:
			transfer_tween.tween_property(bucket_pivot, "rotation:x", bucket_pivot.rotation.x - 0.78, 0.45)
		else:
			transfer_tween.tween_property(loader_bucket, "rotation:x", loader_bucket.rotation.x - 0.82, 0.45)
		transfer_tween.tween_method(Callable(self, "_animate_load_transfer"), 0.0, 1.0, 0.7)
		transfer_tween.tween_callback(_finish_load_truck)
		if vehicle == excavator_vehicle:
			transfer_tween.tween_property(bucket_pivot, "rotation:x", bucket_pivot.rotation.x, 0.4)
		else:
			transfer_tween.tween_property(loader_bucket, "rotation:x", loader_bucket.rotation.x, 0.4)
	else:
		var delivery_point := Vector3(3.0, 0.0, -13.0)
		var distance_to_delivery := Vector2(vehicle.global_position.x - delivery_point.x, vehicle.global_position.z - delivery_point.z).length()
		if (truck_load <= 0.0 and truck_azurite <= 0.0) or distance_to_delivery > 9.0 or dump_bed_angle < 0.45:
			return
		unload_in_progress = true
		var delivery_tween := create_tween()
		delivery_tween.tween_property(dump_bed_pivot, "rotation:x", maxf(dump_bed_angle, 0.72), 0.35)
		delivery_tween.tween_callback(_finish_truck_delivery)
		delivery_tween.tween_property(dump_bed_pivot, "rotation:x", 0.0, 0.5)
		delivery_tween.tween_callback(func():
			dump_bed_angle = 0.0
			unload_in_progress = false
		)

func _animate_load_transfer(progress: float) -> void:
	# A carga sai gradualmente da pá/caçamba e aparece no caminhão durante a animação.
	var moved := transfer_amount_total * clampf(progress, 0.0, 1.0)
	if transfer_source == excavator_vehicle:
		bucket_load = maxf(0.0, transfer_initial_source_load - moved)
	else:
		loader_load = maxf(0.0, transfer_initial_source_load - moved)
	truck_load = minf(truck_capacity, transfer_initial_truck_load + moved)
	_refresh_soil_visuals()
	_update_soil_hud()

func _finish_load_truck() -> void:
	if transfer_source == excavator_vehicle:
		bucket_load = maxf(0.0, transfer_initial_source_load - transfer_amount_total)
	else:
		loader_load = maxf(0.0, transfer_initial_source_load - transfer_amount_total)
	truck_load = minf(truck_capacity, transfer_initial_truck_load + transfer_amount_total)
	unload_in_progress = false
	_refresh_soil_visuals()
	_update_soil_hud()
	transfer_source = null

func _finish_truck_delivery() -> void:
	var delivered_now := truck_load
	_animate_truck_soil_fall()
	delivered_soil += delivered_now
	truck_load = 0.0
	truck_cargo_visual.visible = false
	truck_cargo_visual.scale = Vector3.ONE
	truck_cargo_visual.position.y = 0.72
	if truck_azurite > 0.0:
		azurite_sold += truck_azurite
		mission_money += int(round(truck_azurite * azurite_sale_price))
		truck_azurite = 0.0
		_refresh_azurite_cargo_visuals()
	_update_mission_progress()
	_update_soil_hud()

func _animate_truck_soil_fall() -> void:
	var start_position := dump_bed_pivot.to_global(Vector3(0.0, 0.9, 1.55))
	for i in range(14):
		var clump := MeshInstance3D.new()
		clump.name = "TruckSoilClump"
		var soil_mesh := SphereMesh.new()
		soil_mesh.radius = 0.12 + float(i % 3) * 0.025
		soil_mesh.height = soil_mesh.radius * 1.6
		clump.mesh = soil_mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.30, 0.19, 0.10)
		material.roughness = 1.0
		clump.material_override = material
		add_child(clump)
		clump.global_position = start_position + Vector3(sin(float(i) * 1.9) * 0.5, 0.0, 0.0)
		var landing := Vector3(3.0 + sin(float(i) * 1.3) * 0.9, 0.2, -10.0 + cos(float(i) * 1.5) * 0.7)
		var tween := create_tween()
		tween.tween_property(clump, "global_position", landing, 0.65 + float(i % 4) * 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(clump, "scale", Vector3.ZERO, 0.7)
		tween.tween_callback(clump.queue_free)

func _update_mission_progress() -> void:
	while mission_index < MISSION_TARGETS.size() and delivered_soil >= float(MISSION_TARGETS[mission_index]):
		mission_money += int(MISSION_REWARDS[mission_index])
		mission_index += 1

func _animate_soil_fall() -> void:
	# Pequenos torrões acompanham visualmente a descarga da caçamba até a pilha.
	var start_position := bucket_pivot.to_global(Vector3(0.0, -0.28, -0.48))
	for i in range(10):
		var clump := MeshInstance3D.new()
		clump.name = "FallingSoilClump"
		var soil_mesh := SphereMesh.new()
		soil_mesh.radius = 0.11 + float(i % 3) * 0.025
		soil_mesh.height = soil_mesh.radius * 1.6
		clump.mesh = soil_mesh
		var soil_material := StandardMaterial3D.new()
		soil_material.albedo_color = Color(0.30, 0.19, 0.10)
		soil_material.roughness = 1.0
		clump.material_override = soil_material
		add_child(clump)
		clump.global_position = start_position + Vector3(sin(float(i) * 2.1) * 0.18, 0.0, cos(float(i) * 1.7) * 0.16)
		clump.scale = Vector3.ONE * 0.8
		var landing := Vector3(3.0 + sin(float(i) * 1.9) * 0.65, 0.25, -10.0 + cos(float(i) * 1.4) * 0.55)
		var fall_tween := create_tween()
		fall_tween.tween_property(clump, "global_position", landing, 0.55 + float(i % 4) * 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fall_tween.parallel().tween_property(clump, "scale", Vector3.ZERO, 0.62 + float(i % 4) * 0.07)
		fall_tween.tween_callback(clump.queue_free)

func _refresh_soil_visuals() -> void:
	if bucket_soil_visual != null:
		var fill := clampf(bucket_load / bucket_capacity, 0.0, 1.0)
		bucket_soil_visual.visible = fill > 0.01
		bucket_soil_visual.scale = Vector3(0.72, maxf(0.05, fill), 0.58)
		bucket_soil_visual.position.y = -0.19 + fill * 0.13
	var ore_fill := clampf(excavator_azurite / excavator_azurite_capacity, 0.0, 1.0)
	for i in range(excavator_azurite_crystals.size()):
		var crystal := excavator_azurite_crystals[i]
		crystal.visible = ore_fill > float(i) / float(excavator_azurite_crystals.size()) + 0.015
		crystal.scale = Vector3.ONE * (0.72 + ore_fill * 0.38)
	if loader_soil != null:
		var loader_fill := clampf(loader_load / loader_capacity, 0.0, 1.0)
		for i in range(loader_soil_clumps.size()):
			var clump := loader_soil_clumps[i]
			# A carga começa a formar vários torrões mesmo com a caçamba parcialmente cheia.
			# A malha mais fina produz valores de escavação menores por chamada; os
			# limiares visuais são proporcionais à fração real de capacidade carregada.
			var reveal_threshold := float(i) * 0.012
			clump.visible = loader_fill > reveal_threshold + 0.004
			var mound_scale := 0.62 + loader_fill * 0.52
			clump.scale = Vector3(mound_scale, 0.42 + loader_fill * 0.68, mound_scale * 1.08)
	if delivered_pile != null:
		var pile_fill := clampf(delivered_soil / 30.0, 0.0, 1.0)
		delivered_pile.scale = Vector3(0.4 + pile_fill * 1.4, 0.08 + pile_fill * 0.75, 0.4 + pile_fill * 1.2)

func _update_soil_hud() -> void:
	if azurite_label != null:
		var transfer_status := " | TRANSFERINDO..." if azurite_transfer_in_progress else ""
		azurite_label.text = "AZURITA: ESCAVADEIRA %.1f/%.1f | CAMINHÃO %.1f/%.1f | VENDIDA %.1f m³%s" % [excavator_azurite, excavator_azurite_capacity, truck_azurite, truck_azurite_capacity, azurite_sold, transfer_status]
	if soil_label != null:
		soil_label.text = "ESCAVADEIRA: %.1f / %.1f | PÁ: %.1f / %.1f m³\nCAMINHÃO: %.1f / %.1f m³ | ENTREGUE: %.1f m³" % [bucket_load, bucket_capacity, loader_load, loader_capacity, truck_load, truck_capacity, delivered_soil]
	if mission_label != null:
		if mission_index < MISSION_TARGETS.size():
			var target := float(MISSION_TARGETS[mission_index])
			var previous_target := 0.0 if mission_index == 0 else float(MISSION_TARGETS[mission_index - 1])
			var contract_progress := clampf(delivered_soil - previous_target, 0.0, target - previous_target)
			mission_label.text = "CONTRATO %d/3: %s  |  %.1f / %.1f m³\nPRÊMIO: $%d  |  SALDO: $%d" % [mission_index + 1, MISSION_NAMES[mission_index], contract_progress, target - previous_target, MISSION_REWARDS[mission_index], mission_money]
		else:
			mission_label.text = "TODOS OS CONTRATOS CONCLUÍDOS!  |  SALDO: $%d" % mission_money


func _stamp_dozer_tracks(delta: float) -> void:
	# Esteiras deixam marcas rasas no solo quando o trator se desloca.
	if bulldozer == null or not engine_running:
		return
	var horizontal_speed := Vector2(bulldozer.velocity.x, bulldozer.velocity.z).length()
	if horizontal_speed < 1.0:
		return
	dozer_track_stamp_timer = maxf(0.0, dozer_track_stamp_timer - delta)
	if dozer_track_stamp_timer > 0.0:
		return
	var center := terrain_body.to_local(bulldozer.global_position)
	var grid_x := clampi(int(round((center.x + WORLD_SIZE * 0.5) / terrain_step)), 2, terrain_resolution - 3)
	var grid_z := clampi(int(round((center.z + WORLD_SIZE * 0.5) / terrain_step)), 2, terrain_resolution - 3)
	var changed := false
	var stamp_cells := ceili(3.2 / terrain_step)
	for z in range(maxi(1, grid_z - stamp_cells), mini(terrain_resolution - 1, grid_z + stamp_cells + 1)):
		for x in range(maxi(1, grid_x - stamp_cells), mini(terrain_resolution - 1, grid_x + stamp_cells + 1)):
			var index := z * terrain_resolution + x
			var world_point := terrain_body.to_global(Vector3(-WORLD_SIZE * 0.5 + float(x) * terrain_step, 0.0, -WORLD_SIZE * 0.5 + float(z) * terrain_step))
			var machine_point := bulldozer.to_local(world_point)
			for side in [-1.0, 1.0]:
				var across := (machine_point.x - side * 0.9) / 1.15
				var along := machine_point.z / 2.0
				var distance := Vector2(across, along).length()
				if distance >= 1.0:
					continue
				var falloff := 1.0 - smoothstep(0.0, 1.0, distance)
				var old_height: float = terrain_heights[index]
				var new_height := maxf(-3.5, old_height - 0.075 * falloff)
				if new_height < old_height - 0.0001:
					terrain_heights[index] = new_height
					changed = true
	if changed:
		_rebuild_terrain_mesh()
		dozer_track_stamp_timer = 0.38


func _terrain_height(x: float, z: float) -> float:
	var distance_from_worksite := Vector2(x, z).length()
	var hill_blend := clampf((distance_from_worksite - 28.0) / 52.0, 0.0, 1.0)
	hill_blend = smoothstep(0.0, 1.0, hill_blend)
	var broad_hills := sin(x * 0.047) * 1.15 + cos(z * 0.052) * 0.9
	var small_undulation := sin((x + z) * 0.12) * 0.22 + cos((x - z) * 0.09) * 0.18
	return hill_blend * (broad_hills + small_undulation)

func _create_vehicle() -> void:
	vehicle = CharacterBody3D.new()
	vehicle.name = "DetailedExcavator"
	vehicle.position = Vector3(0, _terrain_height(0.0, 0.0) + 0.9, 0)
	vehicle.floor_snap_length = 0.55
	vehicle.floor_max_angle = deg_to_rad(52.0)
	var chassis := _make_box("SteelUndercarriage", Vector3(2.1, 0.5, 2.8), Color(0.15, 0.16, 0.15))
	chassis.position.y = -0.25
	vehicle.add_child(chassis)

	# Esteiras com rodas, roletes e sapatas individuais.
	for side in [-1.0, 1.0]:
		var track := _make_box("TrackBelt", Vector3(0.55, 0.78, 3.7), Color(0.07, 0.08, 0.075))
		track.position = Vector3(side * 1.2, -0.2, 0)
		vehicle.add_child(track)
		for z in [-1.52, 1.52]:
			var wheel := _make_cylinder("DriveWheel", 0.46, 0.38, Color(0.17, 0.18, 0.17))
			wheel.position = Vector3(side * 1.22, -0.2, z)
			wheel.rotation.z = PI / 2.0
			vehicle.add_child(wheel)
			track_animation_parts.append(wheel)
		for i in range(5):
			var roller := _make_cylinder("TrackRoller", 0.2, 0.4, Color(0.25, 0.26, 0.24))
			roller.position = Vector3(side * 1.24, -0.32, -1.0 + i * 0.5)
			roller.rotation.z = PI / 2.0
			vehicle.add_child(roller)
			track_animation_parts.append(roller)
		for i in range(20):
			var shoe := _make_box("IndividualTrackShoe", Vector3(0.59, 0.11, 0.16), Color(0.11, 0.12, 0.11))
			shoe.position = Vector3(side * 1.21, -0.2 + (0.48 if i % 2 == 0 else -0.48), -1.68 + i * 0.17)
			vehicle.add_child(shoe)

	cabin = Node3D.new()
	cabin.name = "RotatingCabin"
	cabin.position = Vector3(0, 0.15, 0.2)
	vehicle.add_child(cabin)
	var deck := _make_box("UpperDeck", Vector3(2.0, 0.48, 2.7), MACHINE_YELLOW)
	deck.position.y = 0.25
	cabin.add_child(deck)
	var counterweight := _make_box("RearCounterweight", Vector3(1.72, 0.82, 0.92), Color(0.75, 0.49, 0.05))
	counterweight.position = Vector3(0, 0.78, 0.86)
	cabin.add_child(counterweight)
	var engine_cover := _make_box("EngineCover", Vector3(1.48, 0.38, 0.75), Color(0.9, 0.63, 0.08))
	engine_cover.position = Vector3(0, 1.02, 0.92)
	cabin.add_child(engine_cover)
	var exhaust := _make_cylinder("Exhaust", 0.07, 0.42, Color(0.12, 0.13, 0.12))
	exhaust.position = Vector3(-0.52, 1.42, 0.95)
	cabin.add_child(exhaust)

	# Cabine com vidros fumê, colunas, teto, assento e degrau.
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.25, 0.29, 0.5)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.15
	var roof := _make_box("CabRoof", Vector3(1.58, 0.16, 1.58), MACHINE_YELLOW)
	roof.position = Vector3(0, 1.95, -0.38)
	cabin.add_child(roof)
	for x in [-0.68, 0.68]:
		for z in [-1.02, 0.26]:
			var post := _make_box("CabSafetyPillar", Vector3(0.09, 1.28, 0.09), Color(0.17, 0.18, 0.17))
			post.position = Vector3(x, 1.29, z)
			cabin.add_child(post)
	var windshield := _make_box("WindshieldGlass", Vector3(1.22, 1.1, 0.035), Color(0.12, 0.25, 0.29))
	windshield.position = Vector3(0, 1.3, -1.0)
	windshield.material_override = glass
	cabin.add_child(windshield)
	for side in [-1.0, 1.0]:
		var window := _make_box("SideWindowGlass", Vector3(0.035, 1.08, 1.12), Color(0.12, 0.25, 0.29))
		window.position = Vector3(side * 0.67, 1.3, -0.38)
		window.material_override = glass
		cabin.add_child(window)
	var seat := _make_box("OperatorSeat", Vector3(0.52, 0.58, 0.48), Color(0.08, 0.09, 0.08))
	seat.position = Vector3(0, 1.02, -0.12)
	cabin.add_child(seat)
	var step := _make_box("AccessStep", Vector3(0.65, 0.12, 0.3), Color(0.18, 0.19, 0.18))
	step.position = Vector3(0.95, 0.2, -0.45)
	cabin.add_child(step)
	_create_operator_character()

	# Lança articulada, braço, cilindros hidráulicos e caçamba com dentes.
	var boom_base := _make_box("BoomBase", Vector3(0.9, 0.65, 0.75), MACHINE_YELLOW)
	boom_base.position = Vector3(0, 0.7, -0.85)
	cabin.add_child(boom_base)
	boom_pivot = Node3D.new()
	boom_pivot.name = "BoomPivot"
	boom_pivot.position = Vector3(0, 0.82, -0.92)
	cabin.add_child(boom_pivot)
	var boom := _make_box("MainBoom", Vector3(0.52, 0.48, 2.15), MACHINE_YELLOW)
	boom.position.z = -1.02
	boom_pivot.add_child(boom)
	var boom_reinforcement := _make_box("BoomReinforcement", Vector3(0.58, 0.16, 1.45), Color(0.92, 0.67, 0.12))
	boom_reinforcement.position = Vector3(0, 0.25, -0.95)
	boom_pivot.add_child(boom_reinforcement)
	var boom_piston := _make_cylinder("BoomHydraulicCylinder", 0.1, 1.1, Color(0.18, 0.19, 0.18))
	boom_piston.position = Vector3(0.36, -0.12, -0.72)
	boom_piston.rotation.x = PI / 2.0
	boom_pivot.add_child(boom_piston)
	boom_rod = _make_cylinder("BoomChromeRod", 0.045, 0.85, Color(0.76, 0.78, 0.76))
	boom_rod.position = Vector3(0.36, -0.12, -1.3)
	boom_rod.rotation.x = PI / 2.0
	boom_rod.visible = false
	boom_pivot.add_child(boom_rod)

	arm_pivot = Node3D.new()
	arm_pivot.name = "ArmPivot"
	arm_pivot.position.z = -2.0
	boom_pivot.add_child(arm_pivot)
	var arm := _make_box("DipperArm", Vector3(0.36, 0.38, 1.72), Color(0.91, 0.66, 0.1))
	arm.position.z = -0.82
	arm_pivot.add_child(arm)
	var arm_piston := _make_cylinder("ArmHydraulicCylinder", 0.08, 0.86, Color(0.18, 0.19, 0.18))
	arm_piston.position = Vector3(-0.27, 0.13, -0.75)
	arm_piston.rotation.x = PI / 2.0
	arm_pivot.add_child(arm_piston)
	arm_rod = _make_cylinder("ArmChromeRod", 0.04, 0.68, Color(0.76, 0.78, 0.76))
	arm_rod.position = Vector3(-0.27, 0.13, -1.17)
	arm_rod.rotation.x = PI / 2.0
	arm_rod.visible = false
	arm_pivot.add_child(arm_rod)
	bucket_pivot = Node3D.new()
	bucket_pivot.name = "BucketPivot"
	bucket_pivot.position.z = -1.62
	arm_pivot.add_child(bucket_pivot)
	var bucket := _make_box("BucketShell", Vector3(0.86, 0.52, 0.68), Color(0.2, 0.22, 0.21))
	bucket.position = Vector3(0, -0.14, -0.28)
	bucket_pivot.add_child(bucket)
	var cutting_edge := _make_box("BucketCuttingEdge", Vector3(0.92, 0.12, 0.16), Color(0.52, 0.54, 0.51))
	cutting_edge.position = Vector3(0, -0.38, -0.48)
	bucket_pivot.add_child(cutting_edge)
	for i in range(5):
		var tooth := _make_box("BucketTooth", Vector3(0.12, 0.16, 0.24), Color(0.62, 0.63, 0.6))
		tooth.position = Vector3(-0.36 + i * 0.18, -0.43, -0.62)
		bucket_pivot.add_child(tooth)
	bucket_soil_visual = _make_box("VisibleSoilInsideBucket", Vector3(0.72, 0.3, 0.58), Color(0.30, 0.19, 0.10))
	bucket_soil_visual.position = Vector3(0, -0.19, -0.29)
	bucket_soil_visual.visible = false
	bucket_pivot.add_child(bucket_soil_visual)
	# Cristais de azurita soltos dentro da caçamba.
	for i in range(8):
		var crystal := MeshInstance3D.new()
		crystal.name = "ExcavatorAzuriteCrystal_%02d" % i
		var crystal_mesh := PrismMesh.new()
		crystal_mesh.size = Vector3(0.13 + float(i % 3) * 0.035, 0.18 + float(i % 2) * 0.07, 0.12 + float(i % 2) * 0.025)
		crystal.mesh = crystal_mesh
		var crystal_material := StandardMaterial3D.new()
		crystal_material.albedo_color = [Color(0.025, 0.48, 0.68), Color(0.04, 0.72, 0.86), Color(0.08, 0.32, 0.62)][i % 3]
		crystal_material.metallic = 0.55
		crystal_material.roughness = 0.2
		crystal_material.emission_enabled = true
		crystal_material.emission = Color(0.015, 0.18, 0.26)
		crystal_material.emission_energy_multiplier = 0.45
		crystal.material_override = crystal_material
		crystal.position = Vector3(-0.27 + float(i % 4) * 0.18, -0.04 + float(i % 3) * 0.045, -0.42 + float(i / 4) * 0.2)
		crystal.rotation = Vector3(float(i) * 0.31, float(i) * 0.77, float(i) * 0.43)
		crystal.visible = false
		bucket_pivot.add_child(crystal)
		excavator_azurite_crystals.append(crystal)

	_create_excavator_hydraulic_pair(cabin, boom_pivot, Vector3(0.62, 0.25, -0.25), Vector3(0.42, -0.15, -1.15), "Boom")
	_create_excavator_hydraulic_pair(boom_pivot, arm_pivot, Vector3(-0.3, 0.18, -0.45), Vector3(-0.24, 0.12, -1.05), "Arm")
	_create_excavator_hydraulic_pair(arm_pivot, bucket_pivot, Vector3(0.28, 0.08, -0.35), Vector3(0.25, -0.12, -0.42), "Bucket")
	for side in [-1.0, 1.0]:
		var lamp := _make_box("WorkLight", Vector3(0.26, 0.15, 0.12), Color(0.95, 0.96, 0.8))
		lamp.position = Vector3(side * 0.55, 2.05, -0.92)
		cabin.add_child(lamp)
	warning_beacon = _make_cylinder("AmberWarningBeacon", 0.09, 0.18, Color(1.0, 0.48, 0.03))
	warning_beacon.position = Vector3(0.45, 2.13, 0.15)
	cabin.add_child(warning_beacon)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.8, 1.4, 3.8)
	collision.shape = shape
	collision.position.y = -0.05
	vehicle.add_child(collision)
	excavator_vehicle = vehicle
	add_child(vehicle)
	_create_vehicle_lights(vehicle)
	_attach_playable_model(vehicle, "res://assets/mint_machinery/yellow-excavator.glb", 4.2, ["SteelUndercarriage", "UpperDeck", "RearCounterweight", "EngineCover", "Exhaust", "CabRoof", "CabSafetyPillar", "WindshieldGlass", "SideWindowGlass", "BoomBase"])
	_update_excavator_hydraulics()

func _create_vehicle_lights(target: Node3D) -> void:
	for side in [-1.0, 1.0]:
		var headlight := SpotLight3D.new()
		headlight.name = "FunctionalHeadlight"
		headlight.position = Vector3(side * 0.62, 1.42, -1.52)
		headlight.rotation.x = deg_to_rad(-7.0)
		headlight.spot_range = 24.0
		headlight.spot_angle = 38.0
		headlight.light_energy = 2.2
		headlight.shadow_enabled = false
		headlight.visible = work_lights_enabled
		target.add_child(headlight)
		vehicle_lights.append(headlight)
	var engine_player := AudioStreamPlayer3D.new()
	engine_player.name = "EngineIdleAudio"
	engine_player.stream = engine_idle_stream
	engine_player.volume_db = -19.0
	engine_player.max_distance = 58.0
	engine_player.unit_size = 9.0
	target.add_child(engine_player)
	engine_audio_players[target.name] = engine_player
	var hydraulic_player := AudioStreamPlayer3D.new()
	hydraulic_player.name = "HydraulicPistonAudio"
	hydraulic_player.stream = hydraulic_piston_stream
	hydraulic_player.volume_db = -13.0
	hydraulic_player.max_distance = 34.0
	hydraulic_player.unit_size = 7.0
	target.add_child(hydraulic_player)
	hydraulic_audio_players[target.name] = hydraulic_player
	var digging_player := AudioStreamPlayer3D.new()
	digging_player.name = "SoilDiggingAudio"
	digging_player.stream = digging_soil_stream
	digging_player.volume_db = -14.0
	digging_player.max_distance = 32.0
	digging_player.unit_size = 7.0
	target.add_child(digging_player)
	digging_audio_players[target.name] = digging_player

func _update_vehicle_status() -> void:
	if vehicle_status_label != null:
		vehicle_status_label.text = "MOTOR: %s | FARÓIS: %s | %02d:%02d | CHUVA: %s" % ["LIGADO" if engine_running else "DESLIGADO", "LIGADOS" if work_lights_enabled else "DESLIGADOS", int(floor(world_time_hours)), int(floor(fposmod(world_time_hours, 1.0) * 60.0)), "SIM" if rain_enabled else "NÃO"]

func _create_dump_truck() -> void:
	dump_truck = CharacterBody3D.new()
	dump_truck.name = "PlayableDumpTruck"
	dump_truck.position = Vector3(18.0, _terrain_height(18.0, 14.0) + 1.05, 14.0)
	dump_truck.rotation.y = PI
	dump_truck.floor_snap_length = 0.65
	var frame := _make_box("TruckChassis", Vector3(2.25, 0.42, 4.8), Color(0.12, 0.13, 0.13))
	frame.position.y = -0.28
	dump_truck.add_child(frame)
	var cab := _make_box("TruckCab", Vector3(1.9, 1.75, 1.55), Color(0.86, 0.56, 0.06))
	cab.position = Vector3(0, 0.78, -1.28)
	dump_truck.add_child(cab)
	var windshield := _make_box("TruckWindshield", Vector3(1.52, 0.82, 0.045), Color(0.12, 0.24, 0.28))
	windshield.position = Vector3(0, 1.02, -2.07)
	dump_truck.add_child(windshield)
	for side in [-1.0, 1.0]:
		for z in [-1.55, 1.45]:
			var wheel := _make_cylinder("TruckWheel", 0.53, 0.32, Color(0.055, 0.06, 0.06))
			wheel.position = Vector3(side * 1.12, -0.35, z)
			wheel.rotation.z = PI / 2.0
			dump_truck.add_child(wheel)
			truck_wheel_parts.append(wheel)
			if z < 0.0:
				truck_front_wheels.append(wheel)
			var hub := _make_cylinder("TruckWheelHub", 0.22, 0.34, Color(0.48, 0.49, 0.46))
			hub.position = Vector3(side * 1.13, -0.35, z)
			hub.rotation.z = PI / 2.0
			dump_truck.add_child(hub)
	dump_bed_pivot = Node3D.new()
	dump_bed_pivot.name = "DumpBedPivot"
	dump_bed_pivot.position = Vector3(0, 0.18, 0.72)
	dump_truck.add_child(dump_bed_pivot)
	var bed := _make_box("DumpBedFloor", Vector3(1.95, 0.18, 2.75), Color(0.24, 0.25, 0.23))
	bed.position = Vector3(0, 0.5, 0.48)
	dump_bed_pivot.add_child(bed)
	for side in [-1.0, 1.0]:
		var wall := _make_box("DumpBedSide", Vector3(0.14, 0.85, 2.75), Color(0.82, 0.52, 0.055))
		wall.position = Vector3(side * 0.98, 0.9, 0.48)
		dump_bed_pivot.add_child(wall)
	var front_wall := _make_box("DumpBedFront", Vector3(1.95, 0.85, 0.14), Color(0.82, 0.52, 0.055))
	front_wall.position = Vector3(0, 0.9, -0.86)
	dump_bed_pivot.add_child(front_wall)
	var rear_gate := _make_box("DumpBedTailgate", Vector3(1.95, 0.82, 0.14), Color(0.72, 0.45, 0.045))
	rear_gate.position = Vector3(0, 0.88, 1.82)
	dump_bed_pivot.add_child(rear_gate)
	truck_cargo_visual = _make_box("TruckCargoSoil", Vector3(1.65, 0.35, 2.35), Color(0.31, 0.2, 0.11))
	truck_cargo_visual.position = Vector3(0, 0.72, 0.48)
	truck_cargo_visual.visible = false
	dump_bed_pivot.add_child(truck_cargo_visual)
	truck_azurite_visual = _make_box("TruckAzuriteCargo", Vector3(1.5, 0.18, 1.8), Color(0.025, 0.55, 0.78))
	truck_azurite_visual.position = Vector3(0.0, 1.02, 0.0)
	truck_azurite_visual.visible = false
	dump_bed_pivot.add_child(truck_azurite_visual)
	var bed_ram_sleeve := _make_cylinder("DumpBedHydraulicSleeve", 0.16, 1.0, Color(0.20, 0.22, 0.22))
	var bed_ram_piston := _make_cylinder("DumpBedHydraulicChromePiston", 0.075, 1.0, Color(0.78, 0.81, 0.82))
	dump_truck.add_child(bed_ram_sleeve)
	dump_truck.add_child(bed_ram_piston)
	truck_bed_hydraulic_sleeves.append(bed_ram_sleeve)
	truck_bed_hydraulic_pistons.append(bed_ram_piston)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.6, 1.8, 5.1)
	collision.shape = shape
	collision.position.y = 0.05
	dump_truck.add_child(collision)
	add_child(dump_truck)
	_create_vehicle_lights(dump_truck)
	_attach_playable_model(dump_truck, "res://assets/mint_machinery/dump-truck.glb", 5.4, ["TruckChassis", "TruckCab", "TruckWindshield"])
	_update_dump_bed_hydraulics()

func _create_bulldozer() -> void:
	bulldozer = CharacterBody3D.new()
	bulldozer.name = "PlayableBulldozer"
	bulldozer.position = Vector3(-18.0, _terrain_height(-18.0, 10.0) + 0.95, 10.0)
	bulldozer.floor_snap_length = 0.65
	bulldozer.floor_max_angle = deg_to_rad(50.0)
	var chassis := _make_box("DozerMainFrame", Vector3(2.55, 0.62, 3.15), Color(0.12, 0.13, 0.12))
	chassis.position.y = -0.25
	bulldozer.add_child(chassis)
	var hood := _make_box("DozerEngineHood", Vector3(2.05, 1.05, 1.55), Color(0.88, 0.59, 0.07))
	hood.position = Vector3(0.0, 0.62, 0.28)
	bulldozer.add_child(hood)
	var cab := _make_box("DozerCabin", Vector3(1.72, 1.55, 1.55), Color(0.78, 0.52, 0.06))
	cab.position = Vector3(0.0, 1.18, -0.82)
	bulldozer.add_child(cab)
	var glass := _make_box("DozerCabGlass", Vector3(1.42, 0.92, 0.045), Color(0.12, 0.25, 0.29))
	glass.position = Vector3(0.0, 1.32, -1.61)
	bulldozer.add_child(glass)
	for side in [-1.0, 1.0]:
		var belt := _make_box("DozerTrackBelt", Vector3(0.58, 0.9, 3.65), Color(0.065, 0.07, 0.065))
		belt.position = Vector3(side * 1.34, -0.18, 0.0)
		bulldozer.add_child(belt)
		for i in range(5):
			var roller := _make_cylinder("DozerTrackRoller", 0.27, 0.42, Color(0.22, 0.23, 0.21))
			roller.position = Vector3(side * 1.36, -0.32, -1.18 + float(i) * 0.58)
			roller.rotation.z = PI / 2.0
			bulldozer.add_child(roller)
			dozer_track_parts.append(roller)
		for i in range(18):
			var shoe := _make_box("DozerTrackShoe", Vector3(0.62, 0.12, 0.18), Color(0.11, 0.12, 0.11))
			shoe.position = Vector3(side * 1.35, -0.2 + (0.48 if i % 2 == 0 else -0.48), -1.62 + float(i) * 0.19)
			bulldozer.add_child(shoe)
	dozer_blade_pivot = Node3D.new()
	dozer_blade_pivot.name = "DozerBladePivot"
	dozer_blade_pivot.position = Vector3(0.0, -0.08, -1.78)
	bulldozer.add_child(dozer_blade_pivot)
	var blade := _make_box("DozerFrontBlade", Vector3(3.35, 1.0, 0.34), Color(0.36, 0.38, 0.37))
	blade.position = Vector3(0.0, -0.48, -0.18)
	dozer_blade_pivot.add_child(blade)
	var cutting_edge := _make_box("DozerBladeCuttingEdge", Vector3(3.42, 0.14, 0.42), Color(0.16, 0.17, 0.17))
	cutting_edge.position = Vector3(0.0, -0.98, -0.18)
	dozer_blade_pivot.add_child(cutting_edge)
	for side in [-1.0, 1.0]:
		var ram_sleeve := _make_cylinder("DozerBladeHydraulicSleeve", 0.14, 1.0, Color(0.20, 0.22, 0.22))
		var ram_piston := _make_cylinder("DozerBladeChromePiston", 0.07, 1.0, Color(0.78, 0.81, 0.82))
		bulldozer.add_child(ram_sleeve)
		bulldozer.add_child(ram_piston)
		dozer_hydraulic_sleeves.append(ram_sleeve)
		dozer_hydraulic_pistons.append(ram_piston)
		var arm := _make_box("DozerBladePushArm", Vector3(0.18, 0.2, 1.8), Color(0.25, 0.26, 0.24))
		arm.position = Vector3(side * 1.12, -0.25, -1.0)
		arm.rotation.x = -0.12
		bulldozer.add_child(arm)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.0, 2.0, 4.2)
	collision.shape = shape
	bulldozer.add_child(collision)
	add_child(bulldozer)
	_create_vehicle_lights(bulldozer)
	_attach_playable_model(bulldozer, "res://assets/mint_machinery/bulldozer.glb", 4.6, ["DozerMainFrame", "DozerEngineHood", "DozerCabin", "DozerCabGlass"])
	_update_dozer_hydraulics()

func _grade_terrain(delta: float) -> void:
	dozer_grade_timer = maxf(0.0, dozer_grade_timer - delta)
	if dozer_grade_timer > 0.0 or not engine_running:
		return
	if dozer_blade_angle > -0.12 or not Input.is_action_pressed("dozer_grade"):
		return
	var blade_world := dozer_blade_pivot.to_global(Vector3(0.0, -0.9, -0.45))
	var local_blade := terrain_body.to_local(blade_world)
	var grid_x := int(round((local_blade.x + WORLD_SIZE * 0.5) / terrain_step))
	var grid_z := int(round((local_blade.z + WORLD_SIZE * 0.5) / terrain_step))
	grid_x = clampi(grid_x, 1, terrain_resolution - 2)
	grid_z = clampi(grid_z, 1, terrain_resolution - 2)
	var reference_height: float = terrain_heights[grid_z * terrain_resolution + grid_x]
	var changed := false
	var blade_radius := 5.5
	var blade_cells := ceili(blade_radius / terrain_step)
	for z in range(maxi(1, grid_z - blade_cells), mini(terrain_resolution - 1, grid_z + blade_cells + 1)):
		for x in range(maxi(1, grid_x - blade_cells), mini(terrain_resolution - 1, grid_x + blade_cells + 1)):
			var distance := Vector2(float(x - grid_x) * terrain_step, float(z - grid_z) * terrain_step).length()
			if distance > blade_radius:
				continue
			var index := z * terrain_resolution + x
			var old_height: float = terrain_heights[index]
			var target_height := reference_height + 0.04
			if old_height > target_height + 0.015:
				var falloff := 1.0 - smoothstep(0.0, blade_radius, distance)
				terrain_heights[index] = maxf(target_height, old_height - 0.09 * falloff)
				changed = true
	if changed:
		_rebuild_terrain_mesh()
		dozer_grade_timer = 0.3

func _create_wheel_loader() -> void:
	wheel_loader = CharacterBody3D.new()
	wheel_loader.name = "PlayableWheelLoader"
	wheel_loader.position = Vector3(14.0, _terrain_height(14.0, -5.0) + 0.95, -5.0)
	wheel_loader.floor_snap_length = 0.65
	wheel_loader.floor_max_angle = deg_to_rad(48.0)
	var chassis := _make_box("LoaderChassis", Vector3(2.1, 0.6, 3.3), Color(0.14, 0.15, 0.14))
	chassis.position.y = -0.22
	wheel_loader.add_child(chassis)
	var hood := _make_box("LoaderEngineHood", Vector3(1.8, 1.0, 1.25), MACHINE_YELLOW)
	hood.position = Vector3(0.0, 0.55, 0.75)
	wheel_loader.add_child(hood)
	var cab := _make_box("LoaderCabin", Vector3(1.75, 1.65, 1.6), Color(0.82, 0.55, 0.06))
	cab.position = Vector3(0.0, 1.15, -0.4)
	wheel_loader.add_child(cab)
	var glass := _make_box("LoaderWindshield", Vector3(1.45, 1.0, 0.05), Color(0.12, 0.25, 0.29))
	glass.position = Vector3(0.0, 1.3, -1.22)
	wheel_loader.add_child(glass)
	var roof := _make_box("LoaderRoof", Vector3(1.9, 0.16, 1.7), MACHINE_YELLOW)
	roof.position = Vector3(0.0, 2.0, -0.4)
	wheel_loader.add_child(roof)
	for side in [-1.0, 1.0]:
		for z in [-1.05, 1.05]:
			var tire := _make_cylinder("LoaderTire", 0.58, 0.42, Color(0.055, 0.06, 0.055))
			tire.position = Vector3(side * 1.08, -0.28, z)
			tire.rotation.z = PI / 2.0
			wheel_loader.add_child(tire)
			loader_wheels.append(tire)
			var hub := _make_cylinder("LoaderHub", 0.22, 0.44, Color(0.48, 0.49, 0.46))
			hub.position = Vector3(side * 1.09, -0.28, z)
			hub.rotation.z = PI / 2.0
			wheel_loader.add_child(hub)
		var lift := _make_box("LoaderLiftArm", Vector3(0.22, 0.28, 2.2), MACHINE_YELLOW)
		lift.position = Vector3(side * 0.92, 0.35, -1.5)
		wheel_loader.add_child(lift)
		var ram := _make_cylinder("LoaderHydraulicRam", 0.09, 1.0, Color(0.72, 0.74, 0.72))
		ram.position = Vector3(side * 0.82, 0.45, -1.05)
		ram.rotation.x = PI / 2.0
		wheel_loader.add_child(ram)
	loader_arm = Node3D.new()
	loader_arm.name = "LoaderArmPivot"
	loader_arm.position = Vector3(0.0, 0.62, -1.3)
	wheel_loader.add_child(loader_arm)
	loader_bucket = Node3D.new()
	loader_bucket.name = "LoaderBucketPivot"
	loader_bucket.position = Vector3(0.0, 0.0, -2.25)
	loader_arm.add_child(loader_bucket)
	# Cilindros hidráulicos articulados: camisas e hastes acompanham os pivôs.
	for side in [-1.0, 1.0]:
		var lift_sleeve := _make_cylinder("LoaderLiftCylinderSleeve", 0.13, 1.0, Color(0.22, 0.24, 0.24))
		var lift_piston := _make_cylinder("LoaderLiftChromePiston", 0.065, 1.0, Color(0.78, 0.81, 0.82))
		wheel_loader.add_child(lift_sleeve)
		wheel_loader.add_child(lift_piston)
		loader_lift_sleeves.append(lift_sleeve)
		loader_lift_pistons.append(lift_piston)
		var tilt_sleeve := _make_cylinder("LoaderBucketCylinderSleeve", 0.105, 1.0, Color(0.22, 0.24, 0.24))
		var tilt_piston := _make_cylinder("LoaderBucketChromePiston", 0.05, 1.0, Color(0.78, 0.81, 0.82))
		wheel_loader.add_child(tilt_sleeve)
		wheel_loader.add_child(tilt_piston)
		loader_tilt_sleeves.append(tilt_sleeve)
		loader_tilt_pistons.append(tilt_piston)
	var back := _make_box("LoaderBucketBack", Vector3(1.55, 0.72, 0.16), Color(0.34, 0.36, 0.35))
	back.position = Vector3(0.0, -0.28, -0.08)
	loader_bucket.add_child(back)
	var floor := _make_box("LoaderBucketFloor", Vector3(1.62, 0.14, 0.92), Color(0.3, 0.32, 0.31))
	floor.position = Vector3(0.0, -0.62, -0.48)
	loader_bucket.add_child(floor)
	for side in [-1.0, 1.0]:
		var wall := _make_box("LoaderBucketSide", Vector3(0.14, 0.7, 0.88), Color(0.38, 0.4, 0.39))
		wall.position = Vector3(side * 0.78, -0.3, -0.48)
		loader_bucket.add_child(wall)
	for i in range(6):
		var tooth := _make_box("LoaderTooth", Vector3(0.16, 0.12, 0.34), Color(0.16, 0.17, 0.17))
		tooth.position = Vector3(-0.68 + float(i) * 0.27, -0.68, -0.98)
		loader_bucket.add_child(tooth)
	# Torrões individuais dão volume e silhueta mais natural à terra dentro da pá.
	var soil_colors := [Color(0.30, 0.18, 0.09), Color(0.36, 0.22, 0.11), Color(0.27, 0.16, 0.08), Color(0.33, 0.20, 0.10)]
	var soil_positions := [
		Vector3(0.0, -0.39, -0.46),
		Vector3(-0.38, -0.43, -0.55), Vector3(0.36, -0.43, -0.54),
		Vector3(-0.2, -0.40, -0.25), Vector3(0.22, -0.40, -0.27),
		Vector3(-0.48, -0.47, -0.30), Vector3(0.48, -0.47, -0.32)
	]
	for i in range(soil_positions.size()):
		var clump := MeshInstance3D.new()
		clump.name = "LoaderSoilClump_%02d" % i
		var clump_mesh := SphereMesh.new()
		clump_mesh.radius = 0.24 if i == 0 else 0.18
		clump_mesh.height = clump_mesh.radius * 1.45
		clump.mesh = clump_mesh
		var clump_material := StandardMaterial3D.new()
		clump_material.albedo_color = soil_colors[i % soil_colors.size()]
		clump_material.roughness = 1.0
		clump.material_override = clump_material
		clump.position = soil_positions[i]
		clump.scale = Vector3(1.0, 0.65, 1.15)
		clump.visible = false
		loader_bucket.add_child(clump)
		loader_soil_clumps.append(clump)
	loader_soil = loader_soil_clumps[0]
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.7, 2.2, 4.3)
	collision.shape = shape
	collision.position.y = 0.05
	wheel_loader.add_child(collision)
	add_child(wheel_loader)
	_create_vehicle_lights(wheel_loader)
	_attach_playable_model(wheel_loader, "res://assets/mint_machinery/wheel-loader.glb", 4.7, ["LoaderChassis", "LoaderEngineHood", "LoaderCabin", "LoaderWindshield", "LoaderRoof"])

func _create_excavator_hydraulic_pair(parent_node: Node3D, moving_pivot: Node3D, anchor: Vector3, moving_point: Vector3, label: String) -> void:
	var sleeve := _make_cylinder(label + "HydraulicSleeve", 0.115, 1.0, Color(0.20, 0.22, 0.22))
	var piston := _make_cylinder(label + "ChromePiston", 0.058, 1.0, Color(0.78, 0.81, 0.82))
	parent_node.add_child(sleeve)
	parent_node.add_child(piston)
	excavator_hydraulic_sleeves.append(sleeve)
	excavator_hydraulic_pistons.append(piston)
	sleeve.set_meta("anchor", anchor)
	sleeve.set_meta("moving_point", moving_point)
	piston.set_meta("hydraulic_pair", excavator_hydraulic_sleeves.size() - 1)

func _update_excavator_hydraulics() -> void:
	var parents: Array[Node3D] = [cabin, boom_pivot, arm_pivot]
	var pivots: Array[Node3D] = [boom_pivot, arm_pivot, bucket_pivot]
	var anchors: Array[Vector3] = [Vector3(0.62, 0.25, -0.25), Vector3(-0.3, 0.18, -0.45), Vector3(0.28, 0.08, -0.35)]
	var moving_points: Array[Vector3] = [Vector3(0.42, -0.15, -1.15), Vector3(-0.24, 0.12, -1.05), Vector3(0.25, -0.12, -0.42)]
	for i in range(mini(3, excavator_hydraulic_sleeves.size())):
		var parent_node := parents[i]
		var end_point := parent_node.to_local(pivots[i].to_global(moving_points[i]))
		_place_hydraulic_segments(excavator_hydraulic_sleeves[i], excavator_hydraulic_pistons[i], anchors[i], end_point)

func _update_dump_bed_hydraulics() -> void:
	if dump_truck == null or dump_bed_pivot == null or truck_bed_hydraulic_sleeves.is_empty():
		return
	var start_point := Vector3(0.0, 0.12, 0.25)
	var end_point := dump_truck.to_local(dump_bed_pivot.to_global(Vector3(0.0, 0.5, 0.72)))
	_place_hydraulic_segments(truck_bed_hydraulic_sleeves[0], truck_bed_hydraulic_pistons[0], start_point, end_point)

func _update_dozer_hydraulics() -> void:
	if bulldozer == null or dozer_blade_pivot == null:
		return
	for i in range(mini(2, dozer_hydraulic_sleeves.size())):
		var side := -1.0 if i == 0 else 1.0
		var start_point := Vector3(side * 0.82, -0.05, -0.9)
		var end_point := bulldozer.to_local(dozer_blade_pivot.to_global(Vector3(side * 0.95, -0.3, -0.15)))
		_place_hydraulic_segments(dozer_hydraulic_sleeves[i], dozer_hydraulic_pistons[i], start_point, end_point)

func _place_hydraulic_segments(sleeve: MeshInstance3D, piston: MeshInstance3D, start_point: Vector3, end_point: Vector3) -> void:
	var axis := end_point - start_point
	var length := maxf(axis.length(), 0.12)
	var direction := axis / length
	var rotation_to_axis := Quaternion(Vector3.UP, direction)
	# A camisa cobre a parte próxima à base; a haste cromada se estende até a ponta.
	sleeve.position = start_point + direction * (length * 0.275)
	sleeve.quaternion = rotation_to_axis
	sleeve.scale = Vector3.ONE
	sleeve.scale.y = length * 0.55
	piston.position = start_point + direction * (length * 0.775)
	piston.quaternion = rotation_to_axis
	piston.scale = Vector3.ONE
	piston.scale.y = length * 0.45

func _update_loader_hydraulics() -> void:
	if wheel_loader == null or loader_arm == null or loader_bucket == null:
		return
	for i in range(2):
		var side := -1.0 if i == 0 else 1.0
		var lift_start := Vector3(side * 0.84, 0.16, -0.48)
		var lift_end := wheel_loader.to_local(loader_arm.to_global(Vector3(side * 0.78, 0.16, -1.35)))
		_place_hydraulic_segments(loader_lift_sleeves[i], loader_lift_pistons[i], lift_start, lift_end)
		var tilt_start := wheel_loader.to_local(loader_arm.to_global(Vector3(side * 0.72, -0.08, -0.42)))
		var tilt_end := wheel_loader.to_local(loader_bucket.to_global(Vector3(side * 0.58, -0.16, -0.62)))
		_place_hydraulic_segments(loader_tilt_sleeves[i], loader_tilt_pistons[i], tilt_start, tilt_end)

func _loader_scoop_terrain(delta: float) -> void:
	if loader_load >= loader_capacity or loader_arm_angle > -0.02 or loader_bucket_angle < 0.12:
		return
	terrain_rebuild_timer = maxf(0.0, terrain_rebuild_timer - delta)
	if terrain_rebuild_timer > 0.0:
		return
	var lip := terrain_body.to_local(loader_bucket.to_global(Vector3(0.0, -0.66, -0.98)))
	var gx := clampi(int(round((lip.x + WORLD_SIZE * 0.5) / terrain_step)), 1, terrain_resolution - 2)
	var gz := clampi(int(round((lip.z + WORLD_SIZE * 0.5) / terrain_step)), 1, terrain_resolution - 2)
	var ground_y: float = terrain_heights[gz * terrain_resolution + gx]
	if lip.y > ground_y + 1.0 or lip.y < ground_y - 0.8:
		return
	var removed := 0.0
	var brush_radius := 4.8
	var brush_cells := ceili(brush_radius / terrain_step)
	for z in range(maxi(1, gz - brush_cells), mini(terrain_resolution - 1, gz + brush_cells + 1)):
		for x in range(maxi(1, gx - brush_cells), mini(terrain_resolution - 1, gx + brush_cells + 1)):
			var dist := Vector2(float(x - gx) * terrain_step, float(z - gz) * terrain_step).length()
			if dist > brush_radius:
				continue
			var idx := z * terrain_resolution + x
			var old_h: float = terrain_heights[idx]
			var falloff := 1.0 - smoothstep(0.0, brush_radius, dist)
			var new_h := maxf(-3.5, old_h - 0.15 * falloff)
			removed += old_h - new_h
			terrain_heights[idx] = new_h
	if removed > 0.001:
		_play_digging_audio(wheel_loader)
		# Volume retirado = soma das alturas alteradas x área de cada célula.
		# O fator 0.045 mantém a escala de carga compatível com a caçamba e com a malha 2m.
		var amount := minf(removed * terrain_step * terrain_step * 0.045, loader_capacity - loader_load)
		loader_load += amount
		excavated_soil += amount
		_spawn_loader_scoop_dust(loader_bucket.to_global(Vector3(0.0, -0.62, -0.88)))
		loader_soil.visible = loader_load > 0.01
		loader_soil.scale.y = maxf(0.05, loader_load / loader_capacity)
		_refresh_soil_visuals()
		_update_soil_hud()
		_rebuild_terrain_mesh()
		terrain_rebuild_timer = 0.28

func _spawn_loader_scoop_dust(origin: Vector3) -> void:
	# Torrões pequenos saltam da borda quando a lâmina da caçamba corta o solo.
	loader_scoop_effect_count += 1
	for i in range(5):
		var particle := MeshInstance3D.new()
		particle.name = "LoaderScoopDirtParticle"
		var particle_mesh := SphereMesh.new()
		particle_mesh.radius = 0.07 + float(i % 3) * 0.025
		particle_mesh.height = particle_mesh.radius * 1.45
		particle.mesh = particle_mesh
		var particle_material := StandardMaterial3D.new()
		particle_material.albedo_color = [Color(0.28, 0.17, 0.09), Color(0.38, 0.24, 0.12), Color(0.32, 0.20, 0.10)][i % 3]
		particle_material.roughness = 1.0
		particle.material_override = particle_material
		add_child(particle)
		particle.global_position = origin + Vector3((float(i) - 2.0) * 0.13, 0.02, 0.0)
		var spread := Vector3((float(i) - 2.0) * 0.28, 0.35 + float(i % 2) * 0.12, -0.18 - float(i % 3) * 0.08)
		var effect_tween := create_tween()
		effect_tween.tween_property(particle, "global_position", particle.global_position + spread, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		effect_tween.parallel().tween_property(particle, "scale", Vector3.ZERO, 0.46)
		effect_tween.parallel().tween_property(particle, "transparency", 1.0, 0.46)
		effect_tween.tween_callback(particle.queue_free)

func _create_operator_character() -> void:
	operator_root = Node3D.new()
	operator_root.name = "CabinOperator"
	operator_root.position = Vector3(0.0, 0.82, -0.05)
	cabin.add_child(operator_root)
	operator_body = _make_box("OperatorHiVisJacket", Vector3(0.48, 0.68, 0.34), Color(0.92, 0.39, 0.06))
	operator_body.position = Vector3(0.0, 0.0, 0.0)
	operator_root.add_child(operator_body)
	var neck := _make_cylinder("OperatorNeck", 0.09, 0.12, Color(0.63, 0.43, 0.31))
	neck.position.y = 0.39
	operator_root.add_child(neck)
	operator_head = MeshInstance3D.new()
	operator_head.name = "OperatorHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.19
	head_mesh.height = 0.38
	operator_head.mesh = head_mesh
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.68, 0.49, 0.36)
	operator_head.material_override = skin
	operator_head.position = Vector3(0.0, 0.62, -0.015)
	operator_root.add_child(operator_head)
	var hair := _make_box("OperatorHair", Vector3(0.34, 0.10, 0.34), Color(0.055, 0.045, 0.035))
	hair.position = Vector3(0.0, 0.79, -0.015)
	operator_root.add_child(hair)
	for side in [-1.0, 1.0]:
		var arm := _make_box("OperatorArm", Vector3(0.15, 0.48, 0.16), Color(0.88, 0.36, 0.05))
		arm.position = Vector3(side * 0.31, -0.02, -0.12)
		arm.rotation.z = side * -0.28
		operator_root.add_child(arm)
		var glove := _make_box("OperatorGlove", Vector3(0.16, 0.13, 0.16), Color(0.12, 0.13, 0.12))
		glove.position = Vector3(side * 0.37, -0.24, -0.28)
		operator_root.add_child(glove)

func _make_cylinder(part_name: String, radius: float, height: float, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 16
	part.mesh = cylinder
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.42
	material.roughness = 0.48
	part.material_override = material
	return part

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
	camera_pivot = Node3D.new()
	camera_pivot.name = "FollowCameraPivot"
	camera_pivot.position = Vector3(0, 2.7, 0.4)
	vehicle.add_child(camera_pivot)
	follow_camera = Camera3D.new()
	follow_camera.name = "ThirdPersonCamera"
	follow_camera.position = Vector3(0, 6.0, 12.0)
	follow_camera.rotation_degrees = Vector3(-24.0, 0, 0)
	follow_camera.current = true
	follow_camera.fov = 68.0
	camera_pivot.add_child(follow_camera)

func _create_title_screen() -> void:
	# A interface do menu precisa estar em um CanvasLayer próprio, acima do HUD e da câmera 3D.
	title_layer = CanvasLayer.new()
	title_layer.name = "MainMenuCanvas"
	title_layer.layer = 20
	add_child(title_layer)
	title_overlay = Control.new()
	title_overlay.name = "MainMenuOverlay"
	title_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	title_overlay.z_index = 100
	var backdrop := ColorRect.new()
	backdrop.name = "OpaqueMenuBackdrop"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.025, 0.04, 0.035, 1.0)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	title_overlay.add_child(backdrop)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_overlay.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(440, 520)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.075, 0.105, 0.09, 0.99)
	card_style.border_color = Color(0.88, 0.61, 0.12, 1.0)
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(18)
	card_style.content_margin_left = 28.0
	card_style.content_margin_right = 28.0
	card_style.content_margin_top = 24.0
	card_style.content_margin_bottom = 24.0
	card.add_theme_stylebox_override("panel", card_style)
	center.add_child(card)
	menu_content = VBoxContainer.new()
	menu_content.add_theme_constant_override("separation", 11)
	card.add_child(menu_content)
	_show_main_menu()
	title_layer.add_child(title_overlay)

func _clear_menu_content() -> void:
	for child in menu_content.get_children():
		child.queue_free()

func _add_menu_heading(heading: String, description: String) -> void:
	var title := Label.new()
	title.text = heading
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(1.0, 0.72, 0.12))
	menu_content.add_child(title)
	var detail := Label.new()
	detail.text = description
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 14)
	detail.add_theme_color_override("font_color", Color(0.82, 0.87, 0.81))
	menu_content.add_child(detail)

func _add_menu_button(caption: String, callback: Callable, highlighted: bool = false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 48)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color(0.97, 0.97, 0.93))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.48, 0.32, 0.07, 0.98) if highlighted else Color(0.12, 0.17, 0.14, 0.98)
	style.border_color = Color(0.82, 0.59, 0.16, 0.95)
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	button.add_theme_stylebox_override("normal", style)
	var pressed_style := style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.68, 0.46, 0.08, 1.0)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.pressed.connect(callback)
	menu_content.add_child(button)

func _show_main_menu() -> void:
	_clear_menu_content()
	_add_menu_heading("DIRT WORLD", "SIMULADOR DE MÁQUINAS PESADAS\nEscolha uma área para continuar.")
	var selected_name: String = {"excavator":"ESCAVADEIRA", "truck":"CAMINHÃO BASCULANTE", "bulldozer":"TRATOR DE ESTEIRAS", "wheel_loader":"PÁ-CARREGADEIRA"}.get(selected_start_vehicle, "ESCAVADEIRA")
	var selection := Label.new()
	selection.text = "VEÍCULO INICIAL: " + selected_name
	selection.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	selection.add_theme_color_override("font_color", Color(1.0, 0.82, 0.38))
	menu_content.add_child(selection)
	_add_menu_button("JOGAR", Callable(self, "_start_game"), true)
	_add_menu_button("GARAGEM", Callable(self, "_show_garage_menu"))
	_add_menu_button("MAPAS", Callable(self, "_show_map_menu"))
	_add_menu_button("CONFIGURAÇÕES", Callable(self, "_show_settings_menu"))
	var footer := Label.new()
	footer.text = "ANDROID 0.9.30  •  ACESSO ANTECIPADO"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 11)
	footer.add_theme_color_override("font_color", Color(0.58, 0.65, 0.59))
	menu_content.add_child(footer)

func _show_garage_menu() -> void:
	_clear_menu_content()
	_add_menu_heading("GARAGEM", "Selecione com qual máquina deseja iniciar.")
	var excavator_text := "✓ ESCAVADEIRA" if selected_start_vehicle == "excavator" else "ESCAVADEIRA"
	var truck_text := "✓ CAMINHÃO BASCULANTE" if selected_start_vehicle == "truck" else "CAMINHÃO BASCULANTE"
	var dozer_text := "✓ TRATOR DE ESTEIRAS" if selected_start_vehicle == "bulldozer" else "TRATOR DE ESTEIRAS"
	var loader_text := "✓ PÁ-CARREGADEIRA" if selected_start_vehicle == "wheel_loader" else "PÁ-CARREGADEIRA"
	_add_menu_button(excavator_text, Callable(self, "_choose_start_vehicle").bind("excavator"), selected_start_vehicle == "excavator")
	_add_menu_button(truck_text, Callable(self, "_choose_start_vehicle").bind("truck"), selected_start_vehicle == "truck")
	_add_menu_button(dozer_text, Callable(self, "_choose_start_vehicle").bind("bulldozer"), selected_start_vehicle == "bulldozer")
	_add_menu_button(loader_text, Callable(self, "_choose_start_vehicle").bind("wheel_loader"), selected_start_vehicle == "wheel_loader")
	_add_menu_button("VOLTAR", Callable(self, "_show_main_menu"))

func _choose_start_vehicle(vehicle_id: String) -> void:
	selected_start_vehicle = vehicle_id
	_show_garage_menu()

func _show_map_menu() -> void:
	_clear_menu_content()
	_add_menu_heading("SELEÇÃO DE MAPA", "Área disponível nesta versão.")
	_add_menu_button("CANTEIRO PRINCIPAL  •  DISPONÍVEL", Callable(self, "_show_main_menu"), true)
	var future_maps := Label.new()
	future_maps.text = "Novos ambientes, estradas e mapas serão adicionados nas próximas etapas."
	future_maps.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	future_maps.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	future_maps.add_theme_color_override("font_color", Color(0.75, 0.79, 0.73))
	menu_content.add_child(future_maps)
	_add_menu_button("VOLTAR", Callable(self, "_show_main_menu"))

func _show_settings_menu() -> void:
	_clear_menu_content()
	_add_menu_heading("CONFIGURAÇÕES", "Limite de quadros por segundo.")
	_add_menu_button("30 FPS  •  ECONOMIA", Callable(self, "_set_target_fps").bind(30), target_fps == 30)
	_add_menu_button("60 FPS  •  PADRÃO", Callable(self, "_set_target_fps").bind(60), target_fps == 60)
	_add_menu_button("90 FPS  •  DESEMPENHO", Callable(self, "_set_target_fps").bind(90), target_fps == 90)
	var current := Label.new()
	current.text = "LIMITE ATUAL: %d FPS" % target_fps
	current.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	current.add_theme_color_override("font_color", Color(1.0, 0.82, 0.38))
	menu_content.add_child(current)
	_add_menu_button("VOLTAR", Callable(self, "_show_main_menu"))

func _set_target_fps(value: int) -> void:
	target_fps = value
	Engine.max_fps = value
	_show_settings_menu()

func _start_game() -> void:
	if game_started:
		return
	game_started = true
	var target_vehicle: CharacterBody3D = excavator_vehicle
	if selected_start_vehicle == "truck":
		target_vehicle = dump_truck
	elif selected_start_vehicle == "bulldozer":
		target_vehicle = bulldozer
	elif selected_start_vehicle == "wheel_loader":
		target_vehicle = wheel_loader
	for i in range(4):
		if vehicle == target_vehicle:
			break
		_switch_active_vehicle()
	_update_engine_audio()
	if title_layer != null and is_instance_valid(title_layer):
		title_layer.hide()
		title_layer.queue_free()
	print("Dirt World: jogo iniciado pelo menu principal.")

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileControls"
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(310, 122)
	var label := Label.new()
	label.text = "DIRT WORLD  |  ANDROID 0.9.24\nEscavadeira: cave e carregue o caminhão.\nPá-carregadeira: recolha terra e transfira ao caminhão.\nTrator: nivele o terreno; caminhão: transporte."
	label.add_theme_font_size_override("font_size", 14)
	panel.add_child(label)
	root.add_child(panel)
	azurite_label = Label.new()
	azurite_label.position = Vector2(18, 282)
	azurite_label.add_theme_font_size_override("font_size", 13)
	azurite_label.add_theme_color_override("font_color", Color(0.35, 0.92, 1.0))
	root.add_child(azurite_label)
	soil_label = Label.new()
	soil_label.text = "CAÇAMBA: 0.0 / 6.0 m³   |   ENTREGUE: 0.0 m³\nTOTAL ESCAVADO: 0.0 m³"
	soil_label.position = Vector2(18, 150)
	soil_label.add_theme_font_size_override("font_size", 16)
	root.add_child(soil_label)
	mission_label = Label.new()
	mission_label.position = Vector2(18, 198)
	mission_label.add_theme_font_size_override("font_size", 14)
	mission_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.48))
	root.add_child(mission_label)
	_update_soil_hud()
	vehicle_status_label = Label.new()
	vehicle_status_label.position = Vector2(18, 244)
	vehicle_status_label.add_theme_font_size_override("font_size", 13)
	vehicle_status_label.add_theme_color_override("font_color", Color(0.9, 0.94, 0.82))
	root.add_child(vehicle_status_label)
	_update_vehicle_status()
	save_status_label = Label.new()
	save_status_label.position = Vector2(18, 306)
	save_status_label.add_theme_font_size_override("font_size", 12)
	save_status_label.add_theme_color_override("font_color", Color(0.78, 0.9, 0.78))
	root.add_child(save_status_label)
	var viewport_size := get_viewport().get_visible_rect().size
	_add_mobile_button(root, "MOTOR", "toggle_engine", Vector2(16.0, 18.0), Vector2(88.0, 42.0))
	_add_mobile_button(root, "FARÓIS", "toggle_lights", Vector2(110.0, 18.0), Vector2(88.0, 42.0))
	_add_mobile_button(root, "SALVAR", "save_game", Vector2(viewport_size.x - 150.0, 18.0), Vector2(68.0, 42.0))
	_add_mobile_button(root, "CARREGAR", "load_game", Vector2(viewport_size.x - 78.0, 18.0), Vector2(72.0, 42.0))
	_add_mobile_button(root, "TROCAR", "switch_vehicle", Vector2(16.0, 66.0), Vector2(88.0, 42.0))
	_add_mobile_button(root, "A PÉ / MÁQUINA", "toggle_on_foot", Vector2(110.0, 66.0), Vector2(132.0, 42.0))
	_add_mobile_button(root, "CLIMA", "toggle_rain", Vector2(252.0, 66.0), Vector2(78.0, 42.0))
	_add_mobile_button(root, "BASCULAR +", "truck_bed_up", Vector2(viewport_size.x - 118.0, viewport_size.y - 252.0), Vector2(106.0, 42.0))
	_add_mobile_button(root, "BASCULAR -", "truck_bed_down", Vector2(viewport_size.x - 118.0, viewport_size.y - 206.0), Vector2(106.0, 42.0))
	_add_mobile_button(root, "▲", "move_forward", Vector2(92, viewport_size.y - 174), Vector2(58, 50))
	_add_mobile_button(root, "▼", "move_back", Vector2(92, viewport_size.y - 62), Vector2(58, 50))
	_add_mobile_button(root, "◀", "move_left", Vector2(28, viewport_size.y - 118), Vector2(58, 50))
	_add_mobile_button(root, "▶", "move_right", Vector2(156, viewport_size.y - 118), Vector2(58, 50))
	var button_w := clampf((viewport_size.x * 0.48 - 12.0) / 4.0, 44.0, 76.0)
	var button_h := 46.0
	var gap_x := 4.0
	var right_panel_width := button_w * 4.0 + gap_x * 3.0
	var right_x := viewport_size.x - right_panel_width - 12.0
	var start_y := viewport_size.y - 204.0
	var controls := [
		["CAB E", "cabin_right"], ["CAB D", "cabin_left"], ["CAM ◀", "camera_left"], ["CAM ▶", "camera_right"],
		["LANÇA +", "boom_up"], ["LANÇA -", "boom_down"], ["BRAÇO +", "arm_up"], ["BRAÇO -", "arm_down"],
		["FECHAR", "bucket_curl"], ["ABRIR", "bucket_dump"], ["CAVAR", "dig_ground"], ["CARREGAR / DESCARREGAR", "unload_soil"],
		["ZOOM +", "camera_zoom_in"], ["ZOOM -", "camera_zoom_out"],
		["LÂMINA ↓", "dozer_blade_lower"], ["LÂMINA ↑", "dozer_blade_raise"], ["NIVELAR", "dozer_grade"],
		["MINERAR AZURITA", "mine_azurite"],
		["BRAÇO PÁ +", "loader_arm_up"], ["BRAÇO PÁ -", "loader_arm_down"], ["FECHAR PÁ", "loader_bucket_curl"], ["ABRIR PÁ", "loader_bucket_dump"], ["RECOLHER", "loader_scoop"]
	]
	for i in range(controls.size()):
		var row_index := int(i / 4)
		var column_index := i % 4
		var button_pos := Vector2(right_x + column_index * (button_w + gap_x), start_y + row_index * 49.0)
		_add_mobile_button(root, controls[i][0], controls[i][1], button_pos, Vector2(button_w, button_h))
	add_child(layer)

func _add_mobile_button(parent: Control, caption: String, action_name: String, button_position: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.position = button_position
	button.custom_minimum_size = button_size
	button.size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_color_override("font_color", Color(0.96, 0.97, 0.94))
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.10, 0.14, 0.13, 0.92)
	normal_style.border_color = Color(0.75, 0.58, 0.18, 0.95)
	normal_style.set_border_width_all(1)
	normal_style.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", normal_style)
	var pressed_style := StyleBoxFlat.new()
	pressed_style.bg_color = Color(0.42, 0.29, 0.08, 0.98)
	pressed_style.set_corner_radius_all(8)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.modulate = Color(1, 1, 1, 0.98)
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	parent.add_child(button)

func _create_azurite_deposits() -> void:
	azurite_deposit_root = Node3D.new()
	azurite_deposit_root.name = "AzuriteMiningField"
	add_child(azurite_deposit_root)
	var locations := [Vector3(-58.0, 0.0, 42.0), Vector3(-66.0, 0.0, 48.0), Vector3(-52.0, 0.0, 54.0)]
	for i in range(locations.size()):
		var p: Vector3 = locations[i]
		p.y = _terrain_height(p.x, p.z)
		var deposit := Node3D.new()
		deposit.name = "AzuriteDeposit_%02d" % i
		deposit.position = p
		azurite_deposit_root.add_child(deposit)
		for j in range(9):
			var ore := MeshInstance3D.new()
			ore.name = "AzuriteOreFragment"
			var mesh := PrismMesh.new()
			mesh.size = Vector3(0.48 + float((i + j) % 3) * 0.14, 0.62 + float(j % 4) * 0.16, 0.42 + float(j % 2) * 0.12)
			ore.mesh = mesh
			var mat := StandardMaterial3D.new()
			mat.albedo_color = [Color(0.025, 0.42, 0.62), Color(0.04, 0.68, 0.82), Color(0.08, 0.3, 0.55)][j % 3]
			mat.metallic = 0.48
			mat.roughness = 0.24
			mat.emission_enabled = true
			mat.emission = Color(0.015, 0.12, 0.18)
			mat.emission_energy_multiplier = 0.35
			ore.material_override = mat
			ore.position = Vector3(sin(float(j) * 2.2) * 1.15, 0.25 + float(j % 3) * 0.18, cos(float(j) * 1.7) * 1.05)
			ore.scale = Vector3(1.0, 0.7, 0.85)
			deposit.add_child(ore)
		var amount := 18.0 + float(i) * 4.0
		azurite_deposits.append({"root": deposit, "remaining": amount, "capacity": amount})

func _mine_azurite(delta: float) -> void:
	if excavator_azurite >= excavator_azurite_capacity:
		return
	var nearest := -1
	var nearest_distance := 999.0
	for i in range(azurite_deposits.size()):
		var entry: Dictionary = azurite_deposits[i]
		if float(entry["remaining"]) <= 0.01:
			continue
		var deposit := entry["root"] as Node3D
		var distance := Vector2(vehicle.global_position.x - deposit.global_position.x, vehicle.global_position.z - deposit.global_position.z).length()
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = i
	if nearest < 0 or nearest_distance > 8.0:
		return
	var selected: Dictionary = azurite_deposits[nearest]
	var mined := minf(minf(delta * 0.85, float(selected["remaining"])), excavator_azurite_capacity - excavator_azurite)
	excavator_azurite += mined
	_play_digging_audio(excavator_vehicle)
	selected["remaining"] = float(selected["remaining"]) - mined
	var fill := clampf(float(selected["remaining"]) / float(selected["capacity"]), 0.0, 1.0)
	var deposit_root := selected["root"] as Node3D
	deposit_root.scale = Vector3(0.45 + fill * 0.55, 0.35 + fill * 0.65, 0.45 + fill * 0.55)
	for part in deposit_root.get_children():
		if part is MeshInstance3D:
			(part as MeshInstance3D).visible = fill > 0.03
	azurite_effect_cooldown = maxf(0.0, azurite_effect_cooldown - delta)
	if azurite_effect_cooldown <= 0.0:
		_spawn_azurite_mining_effect(deposit_root.global_position + Vector3(0.0, 0.55, 0.0))
		azurite_effect_cooldown = 0.24
	_refresh_azurite_cargo_visuals()
	_update_soil_hud()

func _spawn_azurite_mining_effect(origin: Vector3) -> void:
	# Fragmentos cristalinos saltam do veio quando a caçamba extrai minério.
	for i in range(4):
		var shard := MeshInstance3D.new()
		shard.name = "Az uriteMiningShard"
		var shard_mesh := PrismMesh.new()
		shard_mesh.size = Vector3(0.12 + float(i % 2) * 0.06, 0.18 + float(i % 3) * 0.05, 0.11)
		shard.mesh = shard_mesh
		var shard_material := StandardMaterial3D.new()
		shard_material.albedo_color = [Color(0.03, 0.55, 0.76), Color(0.08, 0.78, 0.9), Color(0.12, 0.35, 0.68)][i % 3]
		shard_material.metallic = 0.5
		shard_material.roughness = 0.22
		shard_material.emission_enabled = true
		shard_material.emission = Color(0.02, 0.28, 0.38)
		shard_material.emission_energy_multiplier = 0.7
		shard.material_override = shard_material
		add_child(shard)
		shard.global_position = origin
		shard.rotation = Vector3(float(i) * 0.7, float(i) * 1.1, float(i) * 0.4)
		var direction := Vector3(sin(float(i) * 2.1) * 0.75, 0.9 + float(i % 2) * 0.35, cos(float(i) * 1.7) * 0.65)
		var tween := create_tween()
		tween.tween_property(shard, "global_position", origin + direction * 0.72, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(shard, "rotation", shard.rotation + Vector3(2.2, 1.7, 2.8), 0.42)
		tween.parallel().tween_property(shard, "scale", Vector3.ZERO, 0.44)
		tween.tween_callback(shard.queue_free)
	azurite_effect_count += 1

func _try_transfer_azurite() -> void:
	if azurite_transfer_in_progress:
		return
	var distance := Vector2(vehicle.global_position.x - dump_truck.global_position.x, vehicle.global_position.z - dump_truck.global_position.z).length()
	if distance > 7.0 or truck_azurite >= truck_azurite_capacity:
		return
	azurite_transfer_amount = minf(excavator_azurite, truck_azurite_capacity - truck_azurite)
	if azurite_transfer_amount <= 0.0:
		return
	azurite_transfer_initial_excavator = excavator_azurite
	azurite_transfer_initial_truck = truck_azurite
	azurite_transfer_in_progress = true
	var transfer_tween := create_tween()
	transfer_tween.tween_method(Callable(self, "_animate_azurite_transfer"), 0.0, 1.0, 1.15)
	transfer_tween.tween_callback(_finish_azurite_transfer)

func _animate_azurite_transfer(progress: float) -> void:
	var moved := azurite_transfer_amount * clampf(progress, 0.0, 1.0)
	excavator_azurite = maxf(0.0, azurite_transfer_initial_excavator - moved)
	truck_azurite = minf(truck_azurite_capacity, azurite_transfer_initial_truck + moved)
	_refresh_azurite_cargo_visuals()
	_update_soil_hud()

func _finish_azurite_transfer() -> void:
	excavator_azurite = maxf(0.0, azurite_transfer_initial_excavator - azurite_transfer_amount)
	truck_azurite = minf(truck_azurite_capacity, azurite_transfer_initial_truck + azurite_transfer_amount)
	azurite_transfer_in_progress = false
	_refresh_azurite_cargo_visuals()
	_update_soil_hud()

func _refresh_azurite_cargo_visuals() -> void:
	var excavator_fill := clampf(excavator_azurite / excavator_azurite_capacity, 0.0, 1.0)
	for i in range(excavator_azurite_crystals.size()):
		var crystal := excavator_azurite_crystals[i]
		crystal.visible = excavator_fill > float(i) / float(excavator_azurite_crystals.size()) + 0.015
		crystal.scale = Vector3.ONE * (0.72 + excavator_fill * 0.38)
	var truck_fill := clampf(truck_azurite / truck_azurite_capacity, 0.0, 1.0)
	truck_azurite_visual.visible = truck_fill > 0.005
	truck_azurite_visual.scale = Vector3(0.75, 0.08 + truck_fill * 0.5, 0.65)

func _create_rock_field() -> void:
	var rock_field := Node3D.new()
	rock_field.name = "RockField"
	add_child(rock_field)
	var rock_colors := [Color(0.34, 0.33, 0.30), Color(0.42, 0.39, 0.34), Color(0.29, 0.30, 0.29), Color(0.48, 0.43, 0.36)]
	for i in range(22):
		var angle := TAU * float(i) / 22.0
		var radius_from_mine := 13.5 + float(i % 4) * 2.0
		var x := -58.0 + cos(angle) * radius_from_mine
		var z := 46.0 + sin(angle) * radius_from_mine
		var rock_radius := 0.55 + float(i % 4) * 0.18
		var body := StaticBody3D.new()
		body.name = "MineBoulder_%02d" % i
		body.position = Vector3(x, _terrain_height(x, z) + rock_radius * 0.72, z)
		var rock := MeshInstance3D.new()
		rock.name = "WeatheredBoulderMesh"
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = rock_radius
		rock_mesh.height = rock_radius * 1.55
		rock.mesh = rock_mesh
		rock.scale = Vector3(1.15 + float(i % 3) * 0.12, 0.72 + float(i % 2) * 0.16, 0.9 + float(i % 4) * 0.06)
		var material := StandardMaterial3D.new()
		material.albedo_color = rock_colors[i % rock_colors.size()]
		material.roughness = 1.0
		material.metallic = 0.02
		rock.material_override = material
		rock.rotation = Vector3(float(i % 5) * 0.08, angle, float(i % 3) * 0.07)
		body.add_child(rock)
		var collision := CollisionShape3D.new()
		collision.name = "BoulderCollision"
		var shape := SphereShape3D.new()
		shape.radius = rock_radius * 0.92
		collision.shape = shape
		body.add_child(collision)
		rock_field.add_child(body)

func _create_site_props() -> void:
	var road_material := Color(0.16, 0.17, 0.16)
	var road_a := _make_box("MainServiceRoad", Vector3(240, 0.07, 8), road_material)
	road_a.position = Vector3(0, 0.025, -22)
	add_child(road_a)
	_add_static_box_collider("MainServiceRoadCollision", Vector3(240, 0.07, 8), Vector3(0, 0.025, -22))
	var road_b := _make_box("CrossServiceRoad", Vector3(8, 0.07, 240), road_material)
	road_b.position = Vector3(21, 0.026, 0)
	add_child(road_b)
	_add_static_box_collider("CrossServiceRoadCollision", Vector3(8, 0.07, 240), Vector3(21, 0.026, 0))
	for i in range(-14, 15):
		var stripe := _make_box("RoadCenterStripe", Vector3(2.0, 0.025, 0.16), Color(0.82, 0.76, 0.48))
		stripe.position = Vector3(float(i) * 4.0, 0.075, -22)
		add_child(stripe)
	for i in range(9):
		var barrier := _make_box("ConcreteSafetyBarrier", Vector3(2.0, 0.8, 0.55), Color(0.66, 0.65, 0.59))
		barrier.position = Vector3(-18.0 + i * 4.5, 0.42, -16.0)
		add_child(barrier)
		_add_static_box_collider("SafetyBarrierCollision", Vector3(2.0, 0.8, 0.55), barrier.position)
	for i in range(12):
		var mound := MeshInstance3D.new()
		mound.name = "EarthMound"
		var mound_mesh := SphereMesh.new()
		mound_mesh.radius = 2.2 + float(i % 3) * 0.6
		mound_mesh.height = 1.4 + float(i % 2) * 0.5
		mound.mesh = mound_mesh
		var dirt := StandardMaterial3D.new()
		dirt.albedo_color = Color(0.32 + float(i % 3) * 0.025, 0.25, 0.16)
		dirt.roughness = 1.0
		mound.material_override = dirt
		mound.position = Vector3(-105.0 + float(i) * 19.0, 0.25, 92.0 if i % 2 == 0 else -92.0)
		mound.scale = Vector3(1.5, 0.55, 1.0)
		add_child(mound)


func _create_landscape_details() -> void:
	# Vegetação baixa e elementos de obra distribuídos na borda do canteiro.
	for i in range(34):
		var angle := TAU * float(i) / 34.0
		var radius := 78.0 + float(i % 4) * 8.0
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		var trunk := _make_cylinder("TreeTrunk", 0.22, 1.7, Color(0.25, 0.17, 0.1))
		trunk.position = Vector3(x, 0.82, z)
		add_child(trunk)
		var tree_collision_body := StaticBody3D.new()
		tree_collision_body.name = "TreeCollisionBody_%02d" % i
		tree_collision_body.position = Vector3(x, 0.82, z)
		var tree_collision := CollisionShape3D.new()
		var tree_shape := CylinderShape3D.new()
		tree_shape.radius = 0.28
		tree_shape.height = 1.75
		tree_collision.shape = tree_shape
		tree_collision_body.add_child(tree_collision)
		add_child(tree_collision_body)
		var crown := MeshInstance3D.new()
		crown.name = "TreeCanopy"
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.25 + float(i % 3) * 0.18
		crown_mesh.height = 2.5 + float(i % 3) * 0.25
		crown.mesh = crown_mesh
		var foliage := StandardMaterial3D.new()
		foliage.albedo_color = [Color(0.16,0.29,0.13), Color(0.21,0.34,0.16), Color(0.28,0.36,0.17)][i % 3]
		foliage.roughness = 1.0
		crown.material_override = foliage
		crown.position = Vector3(x, 2.15, z)
		add_child(crown)
	for i in range(12):
		var cone := _make_cylinder("SafetyCone", 0.22, 0.68, Color(0.95, 0.28, 0.035))
		cone.position = Vector3(-14.0 + float(i) * 2.5, 0.34, -8.0)
		add_child(cone)
		var cone_base := _make_box("SafetyConeBase", Vector3(0.55, 0.08, 0.55), Color(0.12, 0.12, 0.11))
		cone_base.position = Vector3(-14.0 + float(i) * 2.5, 0.04, -8.0)
		add_child(cone_base)
	# Escritório modular e refletores do canteiro.
	var office := _make_box("SiteOffice", Vector3(7.0, 2.8, 4.2), Color(0.72, 0.74, 0.69))
	office.position = Vector3(-24.0, 1.4, -28.0)
	add_child(office)
	var office_roof := _make_box("SiteOfficeRoof", Vector3(7.3, 0.18, 4.5), Color(0.15, 0.2, 0.19))
	office_roof.position = Vector3(-24.0, 2.88, -28.0)
	add_child(office_roof)
	var office_window := _make_box("SiteOfficeWindow", Vector3(2.0, 1.0, 0.06), Color(0.12, 0.27, 0.31))
	office_window.position = Vector3(-24.0, 1.8, -25.87)
	add_child(office_window)
	for x in [-34.0, 34.0]:
		var pole := _make_cylinder("FloodlightPole", 0.12, 8.0, Color(0.18,0.19,0.18))
		pole.position = Vector3(x, 4.0, -30.0)
		add_child(pole)
		var lamp := _make_box("FloodlightHead", Vector3(0.9,0.35,0.5), Color(0.92,0.88,0.68))
		lamp.position = Vector3(x, 8.0, -30.0)
		add_child(lamp)

func _add_static_box_collider(collider_name: String, dimensions: Vector3, world_position: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = collider_name
	body.position = world_position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _spawn_dust_puff() -> void:
	var puff := MeshInstance3D.new()
	puff.name = "GroundDustPuff"
	var puff_mesh := SphereMesh.new()
	puff_mesh.radius = 0.28
	puff_mesh.height = 0.24
	puff.mesh = puff_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.52, 0.43, 0.30, 0.42)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material_override = mat
	add_child(puff)
	var rear := vehicle.global_position + vehicle.global_transform.basis.z * 1.5 + Vector3(0.0, 0.18, 0.0)
	puff.global_position = rear
	var tween := create_tween()
	tween.tween_property(puff, "scale", Vector3(2.4, 1.2, 2.4), 0.65)
	tween.parallel().tween_property(puff, "transparency", 1.0, 0.65)
	tween.tween_callback(puff.queue_free)

func _animate_machinery(delta: float, input_dir: Vector2) -> void:
	animation_clock += delta
	dust_cooldown = maxf(0.0, dust_cooldown - delta)
	if input_dir.length() > 0.2 and dust_cooldown <= 0.0:
		_spawn_dust_puff()
		dust_cooldown = 0.24
	# Rodas e roletes giram conforme o deslocamento da escavadeira.
	var track_rotation := -input_dir.y * move_speed * delta / 0.46
	for part in track_animation_parts:
		part.rotate_x(track_rotation)
	# Vibração discreta da cabine e giroflex intermitente.
	if cabin != null:
		var movement_factor := clampf(input_dir.length(), 0.0, 1.0)
		cabin.rotation.z = sin(animation_clock * 18.0) * 0.006 * movement_factor
	if warning_beacon != null:
		warning_beacon.visible = fposmod(animation_clock, 0.8) < 0.4
	if operator_root != null:
		operator_root.position.y = 0.82 + sin(animation_clock * 2.2) * 0.012 * clampf(input_dir.length(), 0.0, 1.0)
	if operator_head != null:
		operator_head.rotation.y = sin(animation_clock * 0.7) * 0.035

func _toggle_engine() -> void:
	engine_running = not engine_running
	_update_engine_audio()
	_update_vehicle_status()

func _toggle_work_lights() -> void:
	work_lights_enabled = not work_lights_enabled
	for light in vehicle_lights:
		light.visible = work_lights_enabled
	_update_vehicle_status()

func _physics_process(delta: float) -> void:
	if not game_started or vehicle == null:
		return
	if Input.is_action_just_pressed("save_game"):
		_save_game()
	if Input.is_action_just_pressed("load_game"):
		_load_game()
	if Input.is_action_just_pressed("toggle_rain"):
		_toggle_rain()
	if Input.is_action_just_pressed("toggle_on_foot"):
		_toggle_on_foot()
	if on_foot:
		_process_worker_movement(delta)
		return
	if Input.is_action_just_pressed("toggle_engine"):
		_toggle_engine()
	if Input.is_action_just_pressed("toggle_lights"):
		_toggle_work_lights()
	if Input.is_action_just_pressed("switch_vehicle"):
		_switch_active_vehicle()
	_play_active_hydraulic_audio()
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if not engine_running:
		input_dir = Vector2.ZERO
	var forward_input := -input_dir.y
	var active_speed := move_speed if vehicle == excavator_vehicle else (6.5 if vehicle == bulldozer else (7.0 if vehicle == wheel_loader else 8.0))
	active_speed *= lerpf(1.0, 0.84, terrain_wetness)
	if vehicle == excavator_vehicle or vehicle == bulldozer:
		# Direção diferencial das esteiras.
		if absf(input_dir.x) > 0.05:
			var steering_factor := signf(forward_input) if absf(forward_input) > 0.05 else 1.0
			vehicle.rotate_y(-input_dir.x * 1.15 * delta * steering_factor)
	else:
		# Caminhão usa direção dianteira e esterçamento progressivo.
		for wheel in truck_front_wheels:
			wheel.rotation.y = -input_dir.x * 0.42
		if absf(input_dir.x) > 0.05 and absf(forward_input) > 0.02:
			vehicle.rotate_y(-input_dir.x * 0.82 * delta * signf(forward_input))
	var forward_direction := -vehicle.global_transform.basis.z
	vehicle.velocity.x = forward_direction.x * forward_input * active_speed
	vehicle.velocity.z = forward_direction.z * forward_input * active_speed
	if vehicle == bulldozer:
		var dozer_spin := forward_input * active_speed * delta / 0.32
		for part in dozer_track_parts:
			part.rotate_x(dozer_spin)
	if vehicle == dump_truck:
		var wheel_spin := forward_input * active_speed * delta / 0.53
		for wheel in truck_wheel_parts:
			wheel.rotate_x(wheel_spin)
	elif vehicle == wheel_loader:
		var loader_spin := forward_input * active_speed * delta / 0.48
		for wheel in loader_wheels:
			wheel.rotate_x(loader_spin)
	if not vehicle.is_on_floor():
		vehicle.velocity.y -= 24.0 * delta
	else:
		vehicle.velocity.y = 0.0
	vehicle.move_and_slide()
	_recover_vehicle_if_fallen()
	if vehicle == excavator_vehicle:
		_animate_machinery(delta, input_dir)
		_dig_terrain(delta)
		if engine_running and Input.is_action_pressed("mine_azurite"):
			_mine_azurite(delta)
		if engine_running and Input.is_action_just_pressed("unload_soil"):
			_try_unload_soil()
	elif vehicle == wheel_loader:
		if engine_running and Input.is_action_pressed("loader_arm_up"):
			loader_arm_angle = minf(loader_arm_angle + delta * 0.48, 0.62)
		if engine_running and Input.is_action_pressed("loader_arm_down"):
			loader_arm_angle = maxf(loader_arm_angle - delta * 0.48, -0.42)
		if engine_running and Input.is_action_pressed("loader_bucket_curl"):
			loader_bucket_angle = minf(loader_bucket_angle + delta * 0.72, 0.78)
		if engine_running and Input.is_action_pressed("loader_bucket_dump"):
			loader_bucket_angle = maxf(loader_bucket_angle - delta * 0.72, -0.85)
		loader_arm.rotation.x = loader_arm_angle
		loader_bucket.rotation.x = loader_bucket_angle
		_update_loader_hydraulics()
		if engine_running and Input.is_action_pressed("loader_scoop"):
			_loader_scoop_terrain(delta)
		if engine_running and Input.is_action_just_pressed("unload_soil"):
			_try_unload_soil()
		dust_cooldown = maxf(0.0, dust_cooldown - delta)
		if Vector2(vehicle.velocity.x, vehicle.velocity.z).length() > 0.4 and dust_cooldown <= 0.0:
			_spawn_dust_puff()
			dust_cooldown = 0.3
	elif vehicle == dump_truck:
		dust_cooldown = maxf(0.0, dust_cooldown - delta)
		var truck_motion := Vector2(vehicle.velocity.x, vehicle.velocity.z).length()
		if truck_motion > 0.4 and dust_cooldown <= 0.0:
			_spawn_dust_puff()
			dust_cooldown = 0.32
		if Input.is_action_just_pressed("unload_soil"):
			_try_unload_soil()
		if engine_running and Input.is_action_pressed("truck_bed_up"):
			dump_bed_angle = minf(dump_bed_angle + delta * 0.55, 0.72)
		if engine_running and Input.is_action_pressed("truck_bed_down"):
			dump_bed_angle = maxf(dump_bed_angle - delta * 0.55, 0.0)
		if dump_bed_pivot != null:
			dump_bed_pivot.rotation.x = dump_bed_angle
			_update_dump_bed_hydraulics()
	else:
		dust_cooldown = maxf(0.0, dust_cooldown - delta)
		if Vector2(vehicle.velocity.x, vehicle.velocity.z).length() > 0.4 and dust_cooldown <= 0.0:
			_spawn_dust_puff()
			dust_cooldown = 0.3
		if engine_running and Input.is_action_pressed("dozer_blade_lower"):
			dozer_blade_angle = maxf(dozer_blade_angle - delta * 0.55, -0.38)
		if engine_running and Input.is_action_pressed("dozer_blade_raise"):
			dozer_blade_angle = minf(dozer_blade_angle + delta * 0.55, 0.16)
		if dozer_blade_pivot != null:
			dozer_blade_pivot.rotation.x = dozer_blade_angle
		_update_dozer_hydraulics()
		_grade_terrain(delta)
		_stamp_dozer_tracks(delta)

	if engine_running and vehicle == excavator_vehicle and Input.is_action_pressed("cabin_left"):
		cabin.rotate_y(cabin_speed * delta)
	if engine_running and vehicle == excavator_vehicle and Input.is_action_pressed("cabin_right"):
		cabin.rotate_y(-cabin_speed * delta)
	if engine_running and vehicle == excavator_vehicle and Input.is_action_pressed("boom_up"):
		boom_pivot.rotate_x(hydraulic_speed * delta)
	if engine_running and vehicle == excavator_vehicle and Input.is_action_pressed("boom_down"):
		boom_pivot.rotate_x(-hydraulic_speed * delta)
	if engine_running and vehicle == excavator_vehicle and Input.is_action_pressed("arm_up"):
		arm_pivot.rotate_x(hydraulic_speed * delta)
	if engine_running and vehicle == excavator_vehicle and Input.is_action_pressed("arm_down"):
		arm_pivot.rotate_x(-hydraulic_speed * delta)
	# Extensão visual dos cromados acompanha os movimentos dos braços hidráulicos.
	_update_excavator_hydraulics()
	if engine_running and vehicle == excavator_vehicle and Input.is_action_pressed("bucket_curl"):
		bucket_pivot.rotate_x(hydraulic_speed * delta)
	if engine_running and vehicle == excavator_vehicle and Input.is_action_pressed("bucket_dump"):
		bucket_pivot.rotate_x(-hydraulic_speed * delta)
	if Input.is_action_pressed("camera_left"):
		camera_pivot.rotate_y(camera_orbit_speed * delta)
	if Input.is_action_pressed("camera_right"):
		camera_pivot.rotate_y(-camera_orbit_speed * delta)
	if Input.is_action_pressed("camera_zoom_in"):
		follow_camera.position.z = max(camera_min_distance, follow_camera.position.z - camera_zoom_speed * delta)
	if Input.is_action_pressed("camera_zoom_out"):
		follow_camera.position.z = min(camera_max_distance, follow_camera.position.z + camera_zoom_speed * delta)



func _process(delta: float) -> void:
	if not game_started:
		return
	_update_day_cycle(delta)
	_update_weather(delta)

func _update_engine_audio() -> void:
	for vehicle_name in engine_audio_players:
		var player := engine_audio_players[vehicle_name] as AudioStreamPlayer3D
		var should_play := game_started and engine_running and vehicle != null and str(vehicle_name) == vehicle.name
		if should_play:
			if not player.playing:
				player.play()
		elif player.playing:
			player.stop()

func _update_rain_audio() -> void:
	if rain_audio_player == null:
		return
	if rain_enabled:
		if not rain_audio_player.playing:
			rain_audio_player.play()
	elif rain_audio_player.playing:
		rain_audio_player.stop()

func _play_digging_audio(target: Node3D) -> void:
	if target == null or not digging_audio_players.has(target.name):
		return
	var player := digging_audio_players[target.name] as AudioStreamPlayer3D
	if player != null and not player.playing:
		player.play()

func _play_active_hydraulic_audio() -> void:
	if not engine_running or vehicle == null or not hydraulic_audio_players.has(vehicle.name):
		return
	var active := false
	if vehicle == excavator_vehicle:
		active = Input.is_action_pressed("boom_up") or Input.is_action_pressed("boom_down") or Input.is_action_pressed("arm_up") or Input.is_action_pressed("arm_down") or Input.is_action_pressed("bucket_curl") or Input.is_action_pressed("bucket_dump")
	elif vehicle == dump_truck:
		active = Input.is_action_pressed("truck_bed_up") or Input.is_action_pressed("truck_bed_down")
	elif vehicle == bulldozer:
		active = Input.is_action_pressed("dozer_blade_lower") or Input.is_action_pressed("dozer_blade_raise")
	elif vehicle == wheel_loader:
		active = Input.is_action_pressed("loader_arm_up") or Input.is_action_pressed("loader_arm_down") or Input.is_action_pressed("loader_bucket_curl") or Input.is_action_pressed("loader_bucket_dump")
	if active:
		var player := hydraulic_audio_players[vehicle.name] as AudioStreamPlayer3D
		if player != null and not player.playing:
			player.play()

func _create_rain_system() -> void:
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "ConstructionSiteRain"
	rain_particles.amount = 240
	rain_particles.lifetime = 1.35
	rain_particles.emitting = false
	rain_particles.visible = false
	rain_particles.position = Vector3(0.0, 11.0, 0.0)
	rain_particles.visibility_aabb = AABB(Vector3(-125.0, -14.0, -125.0), Vector3(250.0, 30.0, 250.0))
	var rain_process := ParticleProcessMaterial.new()
	rain_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rain_process.emission_box_extents = Vector3(115.0, 2.0, 115.0)
	rain_process.direction = Vector3(0.0, -1.0, 0.0)
	rain_process.spread = 3.0
	rain_process.initial_velocity_min = 17.0
	rain_process.initial_velocity_max = 23.0
	rain_process.gravity = Vector3(0.0, -5.0, 0.0)
	rain_process.scale_min = 0.025
	rain_process.scale_max = 0.04
	rain_particles.process_material = rain_process
	var rain_streak := QuadMesh.new()
	rain_streak.size = Vector2(0.018, 0.42)
	var rain_material := StandardMaterial3D.new()
	rain_material.albedo_color = Color(0.56, 0.72, 0.88, 0.52)
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_streak.material = rain_material
	rain_particles.draw_pass_1 = rain_streak
	add_child(rain_particles)

func _toggle_rain() -> void:
	rain_enabled = not rain_enabled
	if rain_particles != null:
		rain_particles.emitting = rain_enabled
		rain_particles.visible = rain_enabled
	_update_rain_audio()
	_update_vehicle_status()

func _update_weather(delta: float) -> void:
	if rain_enabled:
		terrain_wetness = minf(1.0, terrain_wetness + delta * 0.035)
	else:
		terrain_wetness = maxf(0.0, terrain_wetness - delta * 0.006)
	if terrain_material != null:
		var darkening := terrain_wetness * 0.2
		terrain_material.albedo_color = Color(1.0 - darkening, 1.0 - darkening, 1.0 - darkening)
		terrain_material.roughness = lerpf(1.0, 0.38, terrain_wetness)

func _update_day_cycle(delta: float) -> void:
	world_time_hours = fposmod(world_time_hours + delta * day_cycle_speed, 24.0)
	var sun_height := sin((world_time_hours - 6.0) / 12.0 * PI)
	var daylight := clampf(sun_height, 0.0, 1.0)
	if sun_light != null:
		sun_light.rotation_degrees = Vector3(-12.0 - daylight * 62.0, -32.0, 0.0)
		sun_light.light_energy = lerpf(0.12, 1.2, daylight)
		sun_light.light_color = Color(1.0, 0.72 + daylight * 0.25, 0.55 + daylight * 0.42)
	if world_environment != null and world_environment.environment != null:
		world_environment.environment.ambient_light_energy = lerpf(0.16, 0.68, daylight)
		world_environment.environment.ambient_light_color = Color(0.22, 0.27, 0.42).lerp(Color(0.64, 0.69, 0.72), daylight)
	if vehicle_status_label != null and not on_foot:
		_update_vehicle_status()

func _notification(what: int) -> void:
	if (what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED) and game_started and excavator_vehicle != null:
		_save_game()

func _vector3_to_save_array(value: Vector3) -> Array:
	return [value.x, value.y, value.z]

func _saved_array_to_vector3(value: Variant, fallback: Vector3) -> Vector3:
	if value is Array and value.size() == 3:
		return Vector3(float(value[0]), float(value[1]), float(value[2]))
	return fallback

func _save_game() -> void:
	var heights: Array = []
	for height in terrain_heights:
		heights.append(height)
	var data := {
		"save_version": 1,
		"terrain_resolution": terrain_resolution,
		"terrain_heights": heights,
		"excavator_position": _vector3_to_save_array(excavator_vehicle.global_position),
		"truck_position": _vector3_to_save_array(dump_truck.global_position),
		"bulldozer_position": _vector3_to_save_array(bulldozer.global_position),
		"loader_position": _vector3_to_save_array(wheel_loader.global_position),
		"worker_position": _vector3_to_save_array(worker_player.global_position) if worker_player != null else [2.0, 1.0, 3.0],
		"on_foot": on_foot,
		"rain_enabled": rain_enabled,
		"terrain_wetness": terrain_wetness,
		"world_time_hours": world_time_hours,
		"active_vehicle": vehicle.name if vehicle != null else "DetailedExcavator",
		"bucket_load": bucket_load, "loader_load": loader_load, "truck_load": truck_load,
		"excavator_azurite": excavator_azurite, "truck_azurite": truck_azurite,
		"delivered_soil": delivered_soil, "azurite_sold": azurite_sold,
		"mission_money": mission_money, "mission_index": mission_index
	}
	var file := FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	if file == null:
		if save_status_label != null:
			save_status_label.text = "ERRO AO SALVAR: armazenamento indisponível"
		return
	file.store_string(JSON.stringify(data))
	file.close()
	if save_status_label != null:
		save_status_label.text = "PROGRESSO SALVO NO DISPOSITIVO"

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_FILE_PATH):
		if save_status_label != null:
			save_status_label.text = "NENHUM SALVAMENTO ENCONTRADO"
		return
	var file := FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
	if file == null:
		if save_status_label != null:
			save_status_label.text = "ERRO AO LER SALVAMENTO"
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary or int(parsed.get("save_version", 0)) != 1:
		if save_status_label != null:
			save_status_label.text = "ARQUIVO DE SALVAMENTO INVÁLIDO"
		return
	var data: Dictionary = parsed
	var heights: Array = data.get("terrain_heights", [])
	var saved_resolution := int(data.get("terrain_resolution", 49))
	if heights.size() == terrain_heights.size() and saved_resolution == terrain_resolution:
		for i in range(terrain_heights.size()):
			terrain_heights[i] = float(heights[i])
	elif saved_resolution == 49 and heights.size() == 49 * 49:
		# Migra saves antigos de 49x49 para a nova malha sem perder as escavações.
		for z in range(terrain_resolution):
			for x in range(terrain_resolution):
				var old_x := float(x) * 48.0 / float(terrain_resolution - 1)
				var old_z := float(z) * 48.0 / float(terrain_resolution - 1)
				var x0 := clampi(int(floor(old_x)), 0, 48)
				var z0 := clampi(int(floor(old_z)), 0, 48)
				var x1 := mini(x0 + 1, 48)
				var z1 := mini(z0 + 1, 48)
				var tx := old_x - float(x0)
				var tz := old_z - float(z0)
				var h00 := float(heights[z0 * 49 + x0])
				var h10 := float(heights[z0 * 49 + x1])
				var h01 := float(heights[z1 * 49 + x0])
				var h11 := float(heights[z1 * 49 + x1])
				var top := lerpf(h00, h10, tx)
				var bottom := lerpf(h01, h11, tx)
				terrain_heights[z * terrain_resolution + x] = lerpf(top, bottom, tz)
	else:
		if save_status_label != null:
			save_status_label.text = "SALVAMENTO INCOMPATÍVEL COM ESTE MAPA"
		return
	_rebuild_terrain_mesh()
	excavator_vehicle.global_position = _saved_array_to_vector3(data.get("excavator_position"), excavator_vehicle.global_position)
	dump_truck.global_position = _saved_array_to_vector3(data.get("truck_position"), dump_truck.global_position)
	bulldozer.global_position = _saved_array_to_vector3(data.get("bulldozer_position"), bulldozer.global_position)
	wheel_loader.global_position = _saved_array_to_vector3(data.get("loader_position"), wheel_loader.global_position)
	bucket_load = clampf(float(data.get("bucket_load", 0.0)), 0.0, bucket_capacity)
	loader_load = clampf(float(data.get("loader_load", 0.0)), 0.0, loader_capacity)
	truck_load = clampf(float(data.get("truck_load", 0.0)), 0.0, truck_capacity)
	excavator_azurite = clampf(float(data.get("excavator_azurite", 0.0)), 0.0, excavator_azurite_capacity)
	truck_azurite = clampf(float(data.get("truck_azurite", 0.0)), 0.0, truck_azurite_capacity)
	delivered_soil = maxf(0.0, float(data.get("delivered_soil", 0.0)))
	azurite_sold = maxf(0.0, float(data.get("azurite_sold", 0.0)))
	mission_money = maxi(0, int(data.get("mission_money", 0)))
	mission_index = clampi(int(data.get("mission_index", 0)), 0, MISSION_TARGETS.size())
	rain_enabled = bool(data.get("rain_enabled", false))
	terrain_wetness = clampf(float(data.get("terrain_wetness", 0.0)), 0.0, 1.0)
	world_time_hours = fposmod(float(data.get("world_time_hours", 9.0)), 24.0)
	if rain_particles != null:
		rain_particles.emitting = rain_enabled
		rain_particles.visible = rain_enabled
	_update_rain_audio()
	_update_weather(0.0)
	_update_day_cycle(0.0)
	var active_name := str(data.get("active_vehicle", "DetailedExcavator"))
	if active_name == "PlayableDumpTruck":
		vehicle = dump_truck
	elif active_name == "PlayableBulldozer":
		vehicle = bulldozer
	elif active_name == "PlayableWheelLoader":
		vehicle = wheel_loader
	else:
		vehicle = excavator_vehicle
	if worker_player != null:
		worker_player.global_position = _saved_array_to_vector3(data.get("worker_position"), worker_player.global_position)
		on_foot = bool(data.get("on_foot", false))
		worker_player.visible = on_foot
		_reparent_camera_to(worker_player if on_foot else vehicle)
	_update_engine_audio()
	_refresh_soil_visuals()
	_refresh_azurite_cargo_visuals()
	_update_soil_hud()
	if save_status_label != null:
		save_status_label.text = "PROGRESSO CARREGADO COM SUCESSO"

func _create_worker_player() -> void:
	worker_player = CharacterBody3D.new()
	worker_player.name = "PlayableConstructionWorker"
	worker_player.position = Vector3(2.0, 1.0, 3.0)
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.72
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.88
	worker_player.add_child(collision)
	worker_visual = Node3D.new()
	worker_visual.name = "WorkerBody"
	worker_player.add_child(worker_visual)
	_build_worker_model(worker_visual)
	add_child(worker_player)
	worker_player.visible = false
	worker_footsteps_player = AudioStreamPlayer3D.new()
	worker_footsteps_player.name = "WorkerGravelFootstepsAudio"
	worker_footsteps_player.stream = footsteps_gravel_stream
	worker_footsteps_player.volume_db = -12.0
	worker_footsteps_player.max_distance = 22.0
	worker_footsteps_player.unit_size = 5.0
	worker_player.add_child(worker_footsteps_player)

func _build_worker_model(parent: Node3D) -> void:
	var skin := Color(0.55, 0.34, 0.23)
	var orange := Color(1.0, 0.30, 0.035)
	var yellow := Color(0.96, 0.78, 0.12)
	var navy := Color(0.10, 0.16, 0.22)
	var dark := Color(0.045, 0.055, 0.06)
	var head := MeshInstance3D.new()
	head.name = "WorkerHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.145
	head_mesh.height = 0.30
	head.mesh = head_mesh
	head.position = Vector3(0, 1.56, -0.015)
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = skin
	skin_mat.roughness = 0.82
	head.material_override = skin_mat
	parent.add_child(head)
	var hair := _make_box("WorkerHair", Vector3(0.27, 0.095, 0.27), dark)
	hair.position = Vector3(0, 1.68, 0.015)
	parent.add_child(hair)
	var face := _make_box("WorkerFace", Vector3(0.11, 0.045, 0.018), Color(0.20, 0.12, 0.10))
	face.position = Vector3(0, 1.56, -0.151)
	parent.add_child(face)
	var neck := _make_cylinder("WorkerNeck", 0.075, 0.12, skin)
	neck.position.y = 1.39
	parent.add_child(neck)
	var torso := _make_box("WorkerWorkShirt", Vector3(0.48, 0.58, 0.27), orange)
	torso.position.y = 1.05
	parent.add_child(torso)
	var vest := _make_box("WorkerReflectiveVest", Vector3(0.50, 0.48, 0.285), yellow)
	vest.position = Vector3(0, 1.08, -0.012)
	parent.add_child(vest)
	for side in [-1.0, 1.0]:
		var stripe := _make_box("ReflectiveVestStripe", Vector3(0.055, 0.43, 0.012), Color(0.88, 0.94, 0.88))
		stripe.position = Vector3(side * 0.145, 1.08, -0.161)
		parent.add_child(stripe)
		var arm_pivot := Node3D.new()
		arm_pivot.name = "WorkerLeftArmPivot" if side < 0.0 else "WorkerRightArmPivot"
		arm_pivot.position = Vector3(side * 0.32, 1.27, 0.0)
		parent.add_child(arm_pivot)
		var sleeve := _make_box("WorkerSleeve", Vector3(0.16, 0.34, 0.18), orange)
		sleeve.position = Vector3(0.0, -0.17, 0.0)
		arm_pivot.add_child(sleeve)
		var forearm := _make_box("WorkerForearm", Vector3(0.125, 0.27, 0.14), orange)
		forearm.position = Vector3(0.0, -0.45, -0.015)
		arm_pivot.add_child(forearm)
		var glove := _make_box("WorkerGlove", Vector3(0.14, 0.12, 0.14), dark)
		glove.position = Vector3(0.0, -0.64, -0.025)
		arm_pivot.add_child(glove)
		if side < 0.0:
			worker_left_arm_pivot = arm_pivot
		else:
			worker_right_arm_pivot = arm_pivot
		var leg_pivot := Node3D.new()
		leg_pivot.name = "WorkerLeftLegPivot" if side < 0.0 else "WorkerRightLegPivot"
		leg_pivot.position = Vector3(side * 0.13, 0.75, 0.0)
		parent.add_child(leg_pivot)
		var leg := _make_box("WorkerTrouserLeg", Vector3(0.19, 0.53, 0.22), navy)
		leg.position = Vector3(0.0, -0.26, 0.015)
		leg_pivot.add_child(leg)
		var boot := _make_box("WorkerSafetyBoot", Vector3(0.20, 0.15, 0.32), dark)
		boot.position = Vector3(0.0, -0.63, -0.055)
		leg_pivot.add_child(boot)
		if side < 0.0:
			worker_left_leg_pivot = leg_pivot
		else:
			worker_right_leg_pivot = leg_pivot
	var belt := _make_box("WorkerUtilityBelt", Vector3(0.43, 0.075, 0.29), dark)
	belt.position.y = 0.75
	parent.add_child(belt)

func _toggle_on_foot() -> void:
	if worker_player == null or vehicle == null:
		return
	if not on_foot:
		var distance_to_machine := Vector2(worker_player.global_position.x - vehicle.global_position.x, worker_player.global_position.z - vehicle.global_position.z).length()
		if distance_to_machine > WORKER_VEHICLE_INTERACTION_DISTANCE:
			vehicle_status_label.text = "APROXIME-SE DA MÁQUINA PARA ENTRAR"
			mission_label.text = "INTERAÇÃO: chegue a %.1f m da máquina para operá-la." % WORKER_VEHICLE_INTERACTION_DISTANCE
			return
		on_foot = true
		worker_player.global_rotation.y = vehicle.global_rotation.y
		worker_player.visible = true
		vehicle.velocity = Vector3.ZERO
		vehicle_status_label.text = "MODO A PÉ | trabalhador"
		mission_label.text = "TRABALHADOR: aproxime-se da máquina para entrar."
		_reparent_camera_to(worker_player)
	else:
		var distance_to_machine := Vector2(worker_player.global_position.x - vehicle.global_position.x, worker_player.global_position.z - vehicle.global_position.z).length()
		if distance_to_machine > WORKER_VEHICLE_INTERACTION_DISTANCE:
			vehicle_status_label.text = "APROXIME-SE DA MÁQUINA PARA ENTRAR"
			mission_label.text = "INTERAÇÃO: volte para perto da máquina antes de entrar."
			return
		on_foot = false
		worker_player.visible = false
		vehicle.global_position = worker_player.global_position - vehicle.global_transform.basis.x * 2.2
		vehicle.global_position.y = maxf(vehicle.global_position.y, 0.8)
		vehicle.velocity = Vector3.ZERO
		vehicle_status_label.text = "MODO MÁQUINA | " + vehicle.name
		_reparent_camera_to(vehicle)

func _reparent_camera_to(target: Node3D) -> void:
	if camera_pivot == null or target == null:
		return
	var old_parent := camera_pivot.get_parent()
	if old_parent != null:
		old_parent.remove_child(camera_pivot)
	target.add_child(camera_pivot)
	camera_pivot.position = Vector3(0, 2.7, 0.4)
	camera_pivot.rotation = Vector3.ZERO

func _process_worker_movement(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var forward := -camera_pivot.global_transform.basis.z
	var right := camera_pivot.global_transform.basis.x
	forward.y = 0.0
	right.y = 0.0
	var move_dir := (right * direction.x + forward * -direction.y).normalized()
	worker_player.velocity.x = move_dir.x * 4.4
	worker_player.velocity.z = move_dir.z * 4.4
	if not worker_player.is_on_floor():
		worker_player.velocity.y -= 22.0 * delta
	else:
		worker_player.velocity.y = 0.0
	if move_dir.length() > 0.08:
		worker_player.rotation.y = atan2(-move_dir.x, -move_dir.z)
		worker_walk_phase += delta * 8.0
		worker_visual.position.y = absf(sin(worker_walk_phase * 2.0)) * 0.045
		worker_visual.rotation.z = sin(worker_walk_phase) * 0.035
	else:
		worker_visual.position.y = move_toward(worker_visual.position.y, 0.0, delta * 0.2)
		worker_visual.rotation.z = move_toward(worker_visual.rotation.z, 0.0, delta * 0.2)
	var gait := sin(worker_walk_phase) * 0.58 if move_dir.length() > 0.08 else 0.0
	if worker_left_leg_pivot != null:
		worker_left_leg_pivot.rotation.x = move_toward(worker_left_leg_pivot.rotation.x, gait, delta * 9.0)
	if worker_right_leg_pivot != null:
		worker_right_leg_pivot.rotation.x = move_toward(worker_right_leg_pivot.rotation.x, -gait, delta * 9.0)
	if worker_left_arm_pivot != null:
		worker_left_arm_pivot.rotation.x = move_toward(worker_left_arm_pivot.rotation.x, -gait * 0.78, delta * 9.0)
	if worker_right_arm_pivot != null:
		worker_right_arm_pivot.rotation.x = move_toward(worker_right_arm_pivot.rotation.x, gait * 0.78, delta * 9.0)
	worker_player.move_and_slide()
	if move_dir.length() > 0.08 and worker_footsteps_player != null and not worker_footsteps_player.playing:
		worker_footsteps_player.play()
	var machine_distance := Vector2(worker_player.global_position.x - vehicle.global_position.x, worker_player.global_position.z - vehicle.global_position.z).length()
	if machine_distance <= WORKER_VEHICLE_INTERACTION_DISTANCE:
		vehicle_status_label.text = "PERTO DA MÁQUINA | toque A PÉ / MÁQUINA para entrar"
	else:
		vehicle_status_label.text = "A PÉ | distância da máquina: %.1f m" % machine_distance

func _switch_active_vehicle() -> void:
	if vehicle == excavator_vehicle:
		vehicle = dump_truck
		mission_label.text = "VEÍCULO: CAMINHÃO BASCULANTE\nUse BASCULAR + / - para levantar a caçamba"
	elif vehicle == dump_truck:
		vehicle = bulldozer
		mission_label.text = "VEÍCULO: TRATOR DE ESTEIRAS\nAbaixe a lâmina e mantenha NIVELAR pressionado"
	elif vehicle == bulldozer:
		vehicle = wheel_loader
		mission_label.text = "VEÍCULO: PÁ-CARREGADEIRA\nUse braço hidráulico, caçamba e RECOLHER"
	else:
		vehicle = excavator_vehicle
		mission_label.text = "VEÍCULO: ESCAVADEIRA\nUse lança, braço, caçamba e CAVAR"
	if camera_pivot != null:
		var old_parent := camera_pivot.get_parent()
		if old_parent != null:
			old_parent.remove_child(camera_pivot)
		vehicle.add_child(camera_pivot)
		camera_pivot.position = Vector3(0, 2.7, 0.4)
		camera_pivot.rotation = Vector3.ZERO
	_update_engine_audio()


func _clean_empty_model_mesh_nodes(model_root: Node3D) -> bool:
	if empty_mesh_placeholder == null:
		empty_mesh_placeholder = BoxMesh.new()
		empty_mesh_placeholder.size = Vector3(0.001, 0.001, 0.001)
	if model_root is MeshInstance3D:
		var root_mesh := model_root as MeshInstance3D
		if root_mesh.mesh == null:
			# Não ocultar o nó raiz: em GLBs ele pode ser pai das malhas reais.
			root_mesh.mesh = empty_mesh_placeholder
			root_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mesh_nodes := model_root.find_children("*", "MeshInstance3D", true, false)
	for mesh_node in mesh_nodes:
		var mesh_instance := mesh_node as MeshInstance3D
		if mesh_instance.mesh == null:
			# O placeholder minúsculo mantém a hierarquia sem esconder os filhos.
			mesh_instance.mesh = empty_mesh_placeholder
			mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return true

func _attach_playable_model(target: CharacterBody3D, model_path: String, target_length: float, hide_procedural_parts: Array) -> void:
	# Modelo importado visual; colisão e mecanismos articulados continuam no veículo.
	if not ResourceLoader.exists(model_path):
		push_warning("Modelo jogável ausente: " + model_path)
		return
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_warning("Não foi possível carregar modelo jogável: " + model_path)
		return
	var imported_scene := packed.instantiate() as Node3D
	if imported_scene == null:
		push_warning("Modelo jogável não é Node3D: " + model_path)
		return
	if not _clean_empty_model_mesh_nodes(imported_scene):
		imported_scene.free()
		push_warning("Modelo jogável sem malhas renderizáveis: " + model_path)
		return
	var bounds := _measure_model_bounds(imported_scene, imported_scene, Transform3D.IDENTITY)
	if bounds.size.length() < 0.01:
		imported_scene.free()
		push_warning("Modelo jogável sem malhas: " + model_path)
		return
	var horizontal_length := maxf(bounds.size.x, bounds.size.z)
	if horizontal_length < 0.01 or target_length <= 0.0:
		imported_scene.free()
		push_warning("Dimensões inválidas no modelo jogável: " + model_path)
		return
	var mesh_nodes := imported_scene.find_children("*", "MeshInstance3D", true, false)
	if imported_scene is MeshInstance3D:
		mesh_nodes.append(imported_scene)
	var visible_mesh_count := 0
	for mesh_node in mesh_nodes:
		var mesh_instance := mesh_node as MeshInstance3D
		if mesh_instance.mesh == null or mesh_instance.mesh == empty_mesh_placeholder:
			continue
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mesh_instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mesh_instance.layers = 1
		visible_mesh_count += 1
	if visible_mesh_count == 0:
		imported_scene.free()
		push_warning("GLB sem malhas renderizáveis: " + model_path)
		return
	var factor := target_length / horizontal_length
	var alignment := Node3D.new()
	alignment.name = "ImportedModelAlignment"
	target.add_child(alignment)
	alignment.position = Vector3.ZERO
	imported_scene.name = "ImportedPlayableMachineModel"
	alignment.add_child(imported_scene)
	imported_scene.position = Vector3(-bounds.get_center().x * factor, -bounds.position.y * factor, -bounds.get_center().z * factor)
	imported_scene.scale = Vector3.ONE * factor
	var routed_parts := _route_imported_model_articulations(target, imported_scene)
	playable_articulation_counts[target.name] = routed_parts
	for part_name in hide_procedural_parts:
		if target == excavator_vehicle and int(routed_parts.get("cabin", 0)) == 0 and str(part_name) in ["UpperDeck", "RearCounterweight", "EngineCover", "Exhaust", "CabRoof", "CabSafetyPillar", "WindshieldGlass", "SideWindowGlass"]:
			continue
		var old_part := target.find_child(str(part_name), true, false)
		if old_part is VisualInstance3D:
			(old_part as VisualInstance3D).visible = false
	playable_model_roots[target.name] = alignment
	playable_model_metrics[target.name] = {
		"path": model_path,
		"mesh_count": visible_mesh_count,
		"source_bounds": bounds.size,
		"world_bounds": bounds.size * factor,
		"scale_factor": factor
	}
	if visible_mesh_count < 3:
		push_warning("Modelo jogável possui poucas malhas: " + model_path + " (" + str(visible_mesh_count) + ")")

func _model_articulation_slot(target: CharacterBody3D, node_name: String) -> String:
	var key := node_name.to_lower().replace("_", "").replace("-", "")
	if target == excavator_vehicle:
		if key.contains("bucket"): return "bucket"
		if key.contains("stick") or key.contains("dipper") or key.contains("arm"): return "arm"
		if key.contains("boom"): return "boom"
		if key.contains("cab") or key.contains("upper"): return "cabin"
	elif target == dump_truck:
		if key.contains("dumpbed") or key.contains("dumpbody") or key.contains("bed"): return "bed"
	elif target == bulldozer:
		if key.contains("blade"): return "blade"
	elif target == wheel_loader:
		if key.contains("bucket"): return "bucket"
		if key.contains("loaderarm") or key.contains("liftarm") or key.contains("boom"): return "arm"
	return ""

func _route_imported_model_articulations(target: CharacterBody3D, model_root: Node3D) -> Dictionary:
	var destinations: Dictionary = {}
	var counts := {"cabin": 0, "boom": 0, "arm": 0, "bucket": 0, "bed": 0, "blade": 0}
	if target == excavator_vehicle:
		destinations = {"cabin": cabin, "boom": boom_pivot, "arm": arm_pivot, "bucket": bucket_pivot}
	elif target == dump_truck:
		destinations = {"bed": dump_bed_pivot}
	elif target == bulldozer:
		destinations = {"blade": dozer_blade_pivot}
	elif target == wheel_loader:
		destinations = {"arm": loader_arm, "bucket": loader_bucket}
	var candidates := model_root.find_children("*", "Node3D", true, false)
	for candidate in candidates:
		if candidate == model_root or candidate is Skeleton3D:
			continue
		var slot := _model_articulation_slot(target, candidate.name)
		if slot.is_empty() or not destinations.has(slot):
			continue
		var mesh_count := 0
		if candidate is MeshInstance3D:
			var candidate_mesh := candidate as MeshInstance3D
			if candidate_mesh.mesh != null and candidate_mesh.mesh != empty_mesh_placeholder:
				mesh_count += 1
		for candidate_mesh_node in candidate.find_children("*", "MeshInstance3D", true, false):
			var candidate_mesh_instance := candidate_mesh_node as MeshInstance3D
			if candidate_mesh_instance.mesh != null and candidate_mesh_instance.mesh != empty_mesh_placeholder:
				mesh_count += 1
		if mesh_count <= 0:
			continue
		var ancestor := candidate.get_parent()
		var already_grouped := false
		while ancestor != null and ancestor != model_root:
			if _model_articulation_slot(target, ancestor.name) == slot:
				already_grouped = true
				break
			ancestor = ancestor.get_parent()
		if already_grouped:
			continue
		var destination := destinations[slot] as Node3D
		if destination == null:
			continue
		candidate.reparent(destination, true)
		counts[slot] = int(counts[slot]) + 1
	return counts

func _measure_model_bounds(root_node: Node3D, current: Node, parent_transform: Transform3D) -> AABB:
	var result := AABB()
	var has_bounds := false
	var current_transform := parent_transform
	if current is Node3D:
		current_transform = parent_transform * (current as Node3D).transform
	if current is MeshInstance3D:
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh != null and mesh_instance.mesh != empty_mesh_placeholder:
			var local_bounds := mesh_instance.mesh.get_aabb()
			for corner_index in range(8):
				var corner := local_bounds.position + Vector3(
					local_bounds.size.x if (corner_index & 1) != 0 else 0.0,
					local_bounds.size.y if (corner_index & 2) != 0 else 0.0,
					local_bounds.size.z if (corner_index & 4) != 0 else 0.0
				)
				var point := current_transform * corner
				if not has_bounds:
					result = AABB(point, Vector3.ZERO)
					has_bounds = true
				else:
					result = result.expand(point)
	for child in current.get_children():
		if child is Node:
			var child_bounds := _measure_model_bounds(root_node, child, current_transform)
			if child_bounds.size.length() > 0.0:
				if not has_bounds:
					result = child_bounds
					has_bounds = true
				else:
					result = result.merge(child_bounds)
	return result

func _create_asset_yard() -> void:
	# Modelos GLB CC0 baixados no workflow antes da importação do Godot.
	var yard := Node3D.new()
	yard.name = "MintHeavyMachineryYard"
	add_child(yard)

	var machines: Array[Dictionary] = [
		{"path": "res://assets/mint_machinery/yellow-excavator.glb", "position": Vector3(-8.0, 0.0, -10.0), "scale": 2.0, "rotation": 0.0},
		{"path": "res://assets/mint_machinery/bulldozer.glb", "position": Vector3(-3.0, 0.0, -13.0), "scale": 1.8, "rotation": 0.35},
		{"path": "res://assets/mint_machinery/dump-truck.glb", "position": Vector3(3.0, 0.0, -13.0), "scale": 1.8, "rotation": -0.25},
		{"path": "res://assets/mint_machinery/wheel-loader.glb", "position": Vector3(9.0, 0.0, -10.0), "scale": 1.9, "rotation": -0.55},
		{"path": "res://assets/mint_machinery/backhoe-loader.glb", "position": Vector3(-12.0, 0.0, -3.0), "scale": 1.8, "rotation": 0.9},
		{"path": "res://assets/mint_machinery/bucket-wheel-excavator.glb", "position": Vector3(12.0, 0.0, -3.0), "scale": 1.4, "rotation": -0.8},
		{"path": "res://assets/mint_machinery/concrete-mixer-truck.glb", "position": Vector3(-7.0, 0.0, 5.0), "scale": 1.8, "rotation": 2.4},
		{"path": "res://assets/mint_machinery/crawler-crane.glb", "position": Vector3(7.0, 0.0, 5.0), "scale": 1.5, "rotation": -2.4}
	]

	for item in machines:
		var model_path: String = item["path"]
		if not ResourceLoader.exists(model_path):
			push_warning("Modelo 3D não encontrado: " + model_path)
			continue
		var packed_model := load(model_path) as PackedScene
		if packed_model == null:
			push_warning("Modelo 3D não encontrado: " + model_path)
			continue
		var model := packed_model.instantiate() as Node3D
		if model == null:
			push_warning("Não foi possível instanciar: " + model_path)
			continue
		if not _clean_empty_model_mesh_nodes(model):
			model.free()
			push_warning("Modelo de exposição sem malhas renderizáveis: " + model_path)
			continue
		model.position = item["position"]
		model.scale = Vector3.ONE * float(item["scale"])
		model.rotation.y = float(item["rotation"])
		yard.add_child(model)
	# Pilha visível que cresce conforme a terra é entregue no ponto do caminhão.
	delivered_pile = _make_box("DeliveredSoilPile", Vector3(1.0, 0.2, 1.0), Color(0.30, 0.19, 0.10))
	delivered_pile.position = Vector3(3.0, 0.12, -10.0)
	delivered_pile.scale = Vector3(0.4, 0.08, 0.4)
	yard.add_child(delivered_pile)
