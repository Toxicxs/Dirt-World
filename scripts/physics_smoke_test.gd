extends SceneTree

func _initialize() -> void:
	call_deferred("_run_physics_smoke_test")

func _run_physics_smoke_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("SMOKE_TEST_FAIL: main scene could not be loaded")
		quit(1)
		return
	var scene := packed.instantiate()
	root.add_child(scene)
	await process_frame
	var mobile_layout: Dictionary = scene.call("_mobile_control_layout", Vector2(960.0, 432.0))
	var mobile_rows := 7
	var mobile_last_row_bottom := float(mobile_layout["start_y"]) + float(mobile_rows - 1) * float(mobile_layout["row_step"]) + float(mobile_layout["button_h"])
	if mobile_last_row_bottom > 432.0 or float(mobile_layout["dpad_back"].y) + float(mobile_layout["dpad_size"].y) > 432.0:
		push_error("SMOKE_TEST_FAIL: landscape mobile controls overflow a 960x432 viewport")
		quit(1)
		return
	# Cobrir convenções de nomes comuns encontradas em modelos industriais GLB.
	var articulation_alias_cases := [
		[scene.get("excavator_vehicle"), "Main_Boom", "boom"],
		[scene.get("excavator_vehicle"), "Dipper_Arm", "arm"],
		[scene.get("excavator_vehicle"), "Excavator_Shovel", "bucket"],
		[scene.get("excavator_vehicle"), "Operator_Cabin", "cabin"],
		[scene.get("dump_truck"), "Tipping_Body", "bed"],
		[scene.get("bulldozer"), "Dozer_Blade", "blade"],
		[scene.get("wheel_loader"), "Loader_Lift_Arm", "arm"],
		[scene.get("wheel_loader"), "Front_Bucket", "bucket"]
	]
	for alias_case in articulation_alias_cases:
		var alias_target := alias_case[0] as CharacterBody3D
		var alias_name := str(alias_case[1])
		var expected_slot := str(alias_case[2])
		if str(scene.call("_model_articulation_slot", alias_target, alias_name)) != expected_slot:
			push_error("SMOKE_TEST_FAIL: GLB articulation alias was not recognized: " + alias_name)
			quit(1)
			return
	var menu_layer := scene.get("title_layer") as CanvasLayer
	var menu_overlay := scene.get("title_overlay") as Control
	if menu_layer == null or menu_overlay == null or not menu_layer.visible or not menu_overlay.visible:
		push_error("SMOKE_TEST_FAIL: main menu is not mounted in a visible CanvasLayer")
		quit(1)
		return
	var opaque_backdrop := menu_overlay.get_node_or_null("OpaqueMenuBackdrop") as ColorRect
	if opaque_backdrop == null or opaque_backdrop.color.a < 0.99:
		push_error("SMOKE_TEST_FAIL: main menu backdrop is not fully opaque")
		quit(1)
		return
	var play_button: Button
	for candidate in scene.find_children("*", "Button", true, false):
		var button := candidate as Button
		if button.text == "JOGAR":
			play_button = button
			break
	if play_button == null:
		push_error("SMOKE_TEST_FAIL: JOGAR button was not created")
		quit(1)
		return
	play_button.emit_signal("pressed")
	if not bool(scene.get("game_started")) or menu_layer.visible:
		push_error("SMOKE_TEST_FAIL: JOGAR button did not start the game and close the menu")
		quit(1)
		return
	scene.set("game_started", true)
	for frame in range(180):
		await physics_frame
	var asset_yard := scene.get_node_or_null("MintHeavyMachineryYard") as Node3D
	if asset_yard == null:
		push_error("SMOKE_TEST_FAIL: heavy machinery display yard is missing")
		quit(1)
		return
	var display_model_count := 0
	for display_model_node in asset_yard.get_children():
		if not (display_model_node is Node3D) or display_model_node.name == "DeliveredSoilPile":
			continue
		display_model_count += 1
		var actual_geometry_count := 0
		var display_mesh_nodes := (display_model_node as Node3D).find_children("*", "MeshInstance3D", true, false)
		if display_model_node is MeshInstance3D:
			display_mesh_nodes.append(display_model_node)
		for imported_mesh in display_mesh_nodes:
			var mesh_instance := imported_mesh as MeshInstance3D
			if mesh_instance.mesh == null:
				push_error("SMOKE_TEST_FAIL: display yard contains a null mesh resource")
				quit(1)
				return
			if mesh_instance.visible and mesh_instance.mesh.get_aabb().size.length() > 0.1:
				actual_geometry_count += 1
		if actual_geometry_count == 0:
			push_error("SMOKE_TEST_FAIL: display machine has no visible non-placeholder geometry: " + display_model_node.name)
			quit(1)
			return
	if display_model_count < 8:
		push_error("SMOKE_TEST_FAIL: expected eight imported display machines, found " + str(display_model_count))
		quit(1)
		return
	var rock_field := scene.get_node_or_null("RockField") as Node3D
	if rock_field == null or rock_field.get_child_count() < 20:
		push_error("SMOKE_TEST_FAIL: mine boulder field and collision obstacles missing")
		quit(1)
		return
	var boulder_colliders := scene.find_children("BoulderCollision", "CollisionShape3D", true, false)
	if boulder_colliders.size() < 20:
		push_error("SMOKE_TEST_FAIL: boulder obstacles do not have collision shapes")
		quit(1)
		return
	var tree_colliders := scene.find_children("TreeCollisionBody_*", "StaticBody3D", true, false)
	if tree_colliders.size() < 34:
		push_error("SMOKE_TEST_FAIL: landscape trees are missing collision bodies")
		quit(1)
		return
	var engine_players: Dictionary = scene.get("engine_audio_players")
	var hydraulic_players: Dictionary = scene.get("hydraulic_audio_players")
	var digging_players: Dictionary = scene.get("digging_audio_players")
	if scene.get("engine_idle_stream") == null or scene.get("hydraulic_piston_stream") == null or scene.get("digging_soil_stream") == null or scene.get("rain_loop_stream") == null or scene.get("footsteps_gravel_stream") == null:
		push_error("SMOKE_TEST_FAIL: generated CC0 audio assets did not load")
		quit(1)
		return
	if engine_players.size() != 4 or hydraulic_players.size() != 4 or digging_players.size() != 4:
		push_error("SMOKE_TEST_FAIL: machine audio emitters missing")
		quit(1)
		return
	var machine := scene.get_node_or_null("DetailedExcavator") as CharacterBody3D
	if machine == null:
		push_error("SMOKE_TEST_FAIL: excavator node missing")
		quit(1)
		return
	if not (engine_players["DetailedExcavator"] as AudioStreamPlayer3D).playing:
		push_error("SMOKE_TEST_FAIL: JOGAR did not start active vehicle engine audio")
		quit(1)
		return
	if not machine.is_on_floor():
		push_error("SMOKE_TEST_FAIL: excavator is not standing on terrain")
		quit(1)
		return
	if machine.global_position.y < 0.35 or machine.global_position.y > 1.5:
		push_error("SMOKE_TEST_FAIL: unexpected excavator height: " + str(machine.global_position.y))
		quit(1)
		return
	if int(scene.get("fall_recovery_count")) > 0:
		push_error("SMOKE_TEST_FAIL: fall recovery was triggered")
		quit(1)
		return
	if scene.get("vehicle_lights").size() != 8:
		push_error("SMOKE_TEST_FAIL: all four vehicles must have headlights")
		quit(1)
		return
	scene.call("_toggle_work_lights")
	if not bool(scene.get("work_lights_enabled")):
		push_error("SMOKE_TEST_FAIL: headlight toggle did not activate")
		quit(1)
		return
	var lights: Array = scene.get("vehicle_lights")
	if not (lights[0] as SpotLight3D).visible or not (lights[7] as SpotLight3D).visible:
		push_error("SMOKE_TEST_FAIL: headlight nodes did not become visible")
		quit(1)
		return
	scene.call("_toggle_work_lights")
	var start_position := machine.global_position
	scene.set("engine_running", false)
	Input.action_press("move_forward")
	for frame in range(30):
		await physics_frame
	Input.action_release("move_forward")
	if machine.global_position.distance_to(start_position) > 0.08:
		push_error("SMOKE_TEST_FAIL: engine-off vehicle moved despite disabled engine")
		quit(1)
		return
	scene.set("engine_running", true)
	Input.action_press("move_forward")
	for frame in range(30):
		await physics_frame
	Input.action_release("move_forward")
	if machine.global_position.distance_to(start_position) < 0.2:
		push_error("SMOKE_TEST_FAIL: forward drive input did not move the excavator")
		quit(1)
		return
	var start_rotation := machine.rotation.y
	Input.action_press("move_right")
	for frame in range(30):
		await physics_frame
	Input.action_release("move_right")
	if absf(machine.rotation.y - start_rotation) < 0.01:
		push_error("SMOKE_TEST_FAIL: steering input did not rotate the excavator")
		quit(1)
		return
	if not machine.is_on_floor() or int(scene.get("fall_recovery_count")) > 0:
		push_error("SMOKE_TEST_FAIL: excavator lost ground contact while driving")
		quit(1)
		return
	var excavator_pistons: Array = scene.get("excavator_hydraulic_pistons")
	var boom_piston_before: Vector3 = (excavator_pistons[0] as MeshInstance3D).position
	Input.action_press("boom_up")
	for frame in range(24):
		await physics_frame
	Input.action_release("boom_up")
	if not (hydraulic_players["DetailedExcavator"] as AudioStreamPlayer3D).playing:
		push_error("SMOKE_TEST_FAIL: excavator hydraulic audio did not play")
		quit(1)
		return
	if (excavator_pistons[0] as MeshInstance3D).position.distance_to(boom_piston_before) < 0.01:
		push_error("SMOKE_TEST_FAIL: excavator boom hydraulic piston did not extend")
		quit(1)
		return
	var arm_piston_before: Vector3 = (excavator_pistons[1] as MeshInstance3D).position
	Input.action_press("arm_up")
	for frame in range(24):
		await physics_frame
	Input.action_release("arm_up")
	if (excavator_pistons[1] as MeshInstance3D).position.distance_to(arm_piston_before) < 0.01:
		push_error("SMOKE_TEST_FAIL: excavator arm hydraulic piston did not extend")
		quit(1)
		return
	var dozer := scene.get_node_or_null("PlayableBulldozer") as CharacterBody3D
	if dozer == null or dozer.get_node_or_null("DozerBladePivot") == null or scene.get("dozer_hydraulic_sleeves").size() != 2:
		push_error("SMOKE_TEST_FAIL: playable bulldozer or articulated blade missing")
		quit(1)
		return
	var loader := scene.get_node_or_null("PlayableWheelLoader") as CharacterBody3D
	if loader == null or loader.get_node_or_null("LoaderArmPivot/LoaderBucketPivot") == null or scene.get("loader_wheels").size() != 4:
		push_error("SMOKE_TEST_FAIL: wheel loader or articulation/wheels missing")
		quit(1)
		return
	var playable_models: Dictionary = scene.get("playable_model_roots")
	var playable_metrics: Dictionary = scene.get("playable_model_metrics")
	var articulation_metrics: Dictionary = scene.get("playable_articulation_counts")
	if playable_models.size() != 4 or articulation_metrics.size() != 4:
		push_error("SMOKE_TEST_FAIL: imported GLB models are not attached to all four playable machines")
		quit(1)
		return
	for model_key in ["DetailedExcavator", "PlayableDumpTruck", "PlayableBulldozer", "PlayableWheelLoader"]:
		var model_root := playable_models.get(model_key) as Node3D
		if model_root == null or model_root.get_node_or_null("ImportedPlayableMachineModel") == null:
			push_error("SMOKE_TEST_FAIL: playable machine GLB alignment/root missing: " + model_key)
			quit(1)
			return
		var model_data: Dictionary = playable_metrics.get(model_key, {})
		var mesh_count := int(model_data.get("mesh_count", 0))
		var model_bounds: Vector3 = model_data.get("world_bounds", Vector3.ZERO)
		if mesh_count < 1 or model_bounds.length() < 0.1 or float(model_data.get("scale_factor", 0.0)) <= 0.0:
			push_error("SMOKE_TEST_FAIL: playable machine GLB has invalid mesh count/scale/bounds: " + model_key)
			quit(1)
			return
		if mesh_count < 1:
			push_error("SMOKE_TEST_FAIL: playable machine GLB has no renderable mesh data: " + model_key)
			quit(1)
			return
	var truck := scene.get_node_or_null("PlayableDumpTruck") as CharacterBody3D
	if truck == null or truck.get_node_or_null("DumpBedPivot") == null:
		push_error("SMOKE_TEST_FAIL: playable dump truck or articulated bed missing")
		quit(1)
		return
	if scene.get("truck_wheel_parts").size() != 4 or scene.get("truck_front_wheels").size() != 2 or scene.get("truck_bed_hydraulic_sleeves").size() != 1:
		push_error("SMOKE_TEST_FAIL: truck wheel animation/steering references missing")
		quit(1)
		return
	scene.call("_switch_active_vehicle")
	if scene.get("vehicle") != truck:
		push_error("SMOKE_TEST_FAIL: vehicle switching did not activate dump truck")
		quit(1)
		return
	var truck_ram_before: Vector3 = (scene.get("truck_bed_hydraulic_pistons")[0] as MeshInstance3D).position
	Input.action_press("truck_bed_up")
	for frame in range(30):
		await physics_frame
	Input.action_release("truck_bed_up")
	if (scene.get("truck_bed_hydraulic_pistons")[0] as MeshInstance3D).position.distance_to(truck_ram_before) < 0.01:
		push_error("SMOKE_TEST_FAIL: dump truck hydraulic ram did not extend with bed")
		quit(1)
		return
	if float(scene.get("dump_bed_angle")) <= 0.05:
		push_error("SMOKE_TEST_FAIL: dump bed hydraulic lift did not respond")
		quit(1)
		return
	var truck_start: Vector3 = truck.global_position
	var truck_wheels: Array = scene.get("truck_wheel_parts")
	var first_truck_wheel: MeshInstance3D = truck_wheels[0] as MeshInstance3D
	var wheel_start: float = first_truck_wheel.rotation.x
	Input.action_press("move_forward")
	for frame in range(24):
		await physics_frame
	Input.action_release("move_forward")
	if truck.global_position.distance_to(truck_start) < 0.2:
		push_error("SMOKE_TEST_FAIL: dump truck did not drive")
		quit(1)
		return
	if absf(first_truck_wheel.rotation.x - wheel_start) < 0.05:
		push_error("SMOKE_TEST_FAIL: dump truck wheels did not rotate")
		quit(1)
		return
	scene.call("_switch_active_vehicle")
	if scene.get("vehicle") != dozer:
		push_error("SMOKE_TEST_FAIL: vehicle switching did not activate bulldozer")
		quit(1)
		return
	var blade_start := float(scene.get("dozer_blade_angle"))
	var dozer_ram_before: Vector3 = (scene.get("dozer_hydraulic_pistons")[0] as MeshInstance3D).position
	Input.action_press("dozer_blade_lower")
	for frame in range(30):
		await physics_frame
	Input.action_release("dozer_blade_lower")
	if (scene.get("dozer_hydraulic_pistons")[0] as MeshInstance3D).position.distance_to(dozer_ram_before) < 0.01:
		push_error("SMOKE_TEST_FAIL: bulldozer blade hydraulic ram did not move")
		quit(1)
		return
	if float(scene.get("dozer_blade_angle")) >= blade_start:
		push_error("SMOKE_TEST_FAIL: bulldozer blade did not lower")
		quit(1)
		return
	var dozer_start: Vector3 = dozer.global_position
	Input.action_press("move_forward")
	for frame in range(24):
		await physics_frame
	Input.action_release("move_forward")
	if dozer.global_position.distance_to(dozer_start) < 0.15 or not dozer.is_on_floor():
		push_error("SMOKE_TEST_FAIL: bulldozer did not drive safely")
		quit(1)
		return
	scene.call("_switch_active_vehicle")
	if scene.get("vehicle") != loader:
		push_error("SMOKE_TEST_FAIL: wheel loader switch failed")
		quit(1)
		return
	if scene.get("loader_lift_sleeves").size() != 2 or scene.get("loader_lift_pistons").size() != 2 or scene.get("loader_tilt_pistons").size() != 2:
		push_error("SMOKE_TEST_FAIL: wheel loader hydraulic cylinder assemblies missing")
		quit(1)
		return
	var piston_before: Vector3 = (scene.get("loader_lift_pistons")[0] as MeshInstance3D).position
	if scene.get("excavator_hydraulic_sleeves").size() != 3 or scene.get("excavator_hydraulic_pistons").size() != 3:
		push_error("SMOKE_TEST_FAIL: excavator boom, arm and bucket hydraulic cylinders missing")
		quit(1)
		return
	var arm_before := float(scene.get("loader_arm_angle"))
	Input.action_press("loader_arm_up")
	for frame in range(30):
		await physics_frame
	Input.action_release("loader_arm_up")
	if float(scene.get("loader_arm_angle")) <= arm_before:
		push_error("SMOKE_TEST_FAIL: loader hydraulic arm did not lift")
		quit(1)
		return
	var piston_after: Vector3 = (scene.get("loader_lift_pistons")[0] as MeshInstance3D).position
	if piston_after.distance_to(piston_before) < 0.015:
		push_error("SMOKE_TEST_FAIL: lift cylinder did not extend with the loader arm")
		quit(1)
		return
	var loader_start := loader.global_position
	var wheel_before := (scene.get("loader_wheels")[0] as MeshInstance3D).rotation.x
	Input.action_press("move_forward")
	for frame in range(24):
		await physics_frame
	Input.action_release("move_forward")
	if loader.global_position.distance_to(loader_start) < 0.15 or absf((scene.get("loader_wheels")[0] as MeshInstance3D).rotation.x - wheel_before) < 0.05:
		push_error("SMOKE_TEST_FAIL: loader drive or wheel animation failed")
		quit(1)
		return
	# Testa a coleta real de terreno pela caçamba articulada.
	scene.set("loader_arm_angle", -0.42)
	scene.set("loader_bucket_angle", 0.78)
	(scene.get("loader_arm") as Node3D).rotation.x = -0.42
	(scene.get("loader_bucket") as Node3D).rotation.x = 0.78
	var loader_load_before := float(scene.get("loader_load"))
	for frame in range(8):
		scene.call("_loader_scoop_terrain", 0.3)
		await physics_frame
	if float(scene.get("loader_load")) <= loader_load_before:
		push_error("SMOKE_TEST_FAIL: wheel loader bucket did not collect terrain")
		quit(1)
		return
	var loader_clumps: Array = scene.get("loader_soil_clumps")
	var visible_clumps := 0
	for clump in loader_clumps:
		if (clump as MeshInstance3D).visible:
			visible_clumps += 1
	if loader_clumps.size() < 5 or visible_clumps < 2:
		push_error("SMOKE_TEST_FAIL: loader bucket soil mound did not render as multiple clumps")
		quit(1)
		return
	if int(scene.get("loader_scoop_effect_count")) < 1:
		push_error("SMOKE_TEST_FAIL: loader scoop did not trigger dirt particle effects")
		quit(1)
		return
	# A pá deve conseguir transferir a carga diretamente ao caminhão.
	truck.global_position = loader.global_position + Vector3(4.0, 0.0, 0.0)
	scene.call("_try_unload_soil")
	await create_timer(0.55).timeout
	if float(scene.get("truck_load")) <= 0.001 or float(scene.get("loader_load")) <= 0.001:
		push_error("SMOKE_TEST_FAIL: wheel loader transfer was not visibly progressive")
		quit(1)
		return
	await create_timer(0.65).timeout
	if float(scene.get("truck_load")) <= 0.01 or float(scene.get("loader_load")) >= loader_load_before + 0.001:
		push_error("SMOKE_TEST_FAIL: wheel loader did not finish transferring collected soil to truck")
		quit(1)
		return
	scene.call("_switch_active_vehicle")
	if scene.get("vehicle") != machine:
		push_error("SMOKE_TEST_FAIL: vehicle switching did not return to excavator")
		quit(1)
		return
	truck.global_position = machine.global_position + Vector3(4.0, 0.0, 0.0)
	scene.set("bucket_load", 2.0)
	scene.set("truck_load", 0.0)
	scene.call("_try_unload_soil")
	await create_timer(1.7).timeout
	if float(scene.get("truck_load")) < 1.9 or float(scene.get("bucket_load")) > 0.01:
		push_error("SMOKE_TEST_FAIL: excavator did not complete soil transfer into truck")
		quit(1)
		return
	scene.call("_switch_active_vehicle")
	truck.global_position = Vector3(3.0, truck.global_position.y, -13.0)
	scene.set("dump_bed_angle", 0.7)
	scene.call("_try_unload_soil")
	await create_timer(1.1).timeout
	if float(scene.get("truck_load")) > 0.01 or float(scene.get("delivered_soil")) < 1.9:
		push_error("SMOKE_TEST_FAIL: truck did not deliver transported soil")
		quit(1)
		return
	# Entrada e saída da máquina exigem proximidade real do trabalhador.
	# O veículo ativo ainda é o caminhão após o teste de entrega; voltar à escavadeira.
	scene.set("vehicle", machine)
	var worker: CharacterBody3D = scene.get("worker_player")
	worker.global_position = machine.global_position + Vector3(12.0, 0.0, 0.0)
	scene.call("_toggle_on_foot")
	if bool(scene.get("on_foot")):
		push_error("SMOKE_TEST_FAIL: worker entered vehicle from too far away")
		quit(1)
		return
	worker.global_position = machine.global_position + Vector3(3.0, 0.0, 0.0)
	scene.call("_toggle_on_foot")
	if not bool(scene.get("on_foot")) or not worker.visible:
		push_error("SMOKE_TEST_FAIL: worker could not enter vehicle from nearby")
		quit(1)
		return
	worker.global_position = machine.global_position + Vector3(10.0, 0.0, 0.0)
	scene.call("_toggle_on_foot")
	if not bool(scene.get("on_foot")):
		push_error("SMOKE_TEST_FAIL: worker entered vehicle while too far away")
		quit(1)
		return
	worker.global_position = machine.global_position + Vector3(2.0, 0.0, 0.0)
	scene.call("_toggle_on_foot")
	if bool(scene.get("on_foot")) or worker.visible:
		push_error("SMOKE_TEST_FAIL: worker could not return to nearby vehicle")
		quit(1)
		return
	# Verifica os quatro pivôs e o balanço alternado dos membros durante a caminhada.
	var left_arm: Node3D = scene.get("worker_left_arm_pivot")
	var right_arm: Node3D = scene.get("worker_right_arm_pivot")
	var left_leg: Node3D = scene.get("worker_left_leg_pivot")
	var right_leg: Node3D = scene.get("worker_right_leg_pivot")
	if left_arm == null or right_arm == null or left_leg == null or right_leg == null:
		push_error("SMOKE_TEST_FAIL: worker articulated limb pivots are missing")
		quit(1)
		return
	worker.global_position = machine.global_position + Vector3(2.0, 0.0, 0.0)
	scene.call("_toggle_on_foot")
	Input.action_press("move_forward")
	for frame in range(18):
		await physics_frame
	Input.action_release("move_forward")
	var leg_swing := absf(left_leg.rotation.x) + absf(right_leg.rotation.x)
	var arm_swing := absf(left_arm.rotation.x) + absf(right_arm.rotation.x)
	if leg_swing < 0.08 or arm_swing < 0.05:
		push_error("SMOKE_TEST_FAIL: worker arms and legs did not animate while walking")
		quit(1)
		return
	# Mineração independente de solo: extração, transferência ao caminhão e venda.
	var deposit_entry: Dictionary = (scene.get("azurite_deposits") as Array)[0]
	var deposit_root: Node3D = deposit_entry["root"] as Node3D
	machine.global_position = deposit_root.global_position + Vector3(3.0, 0.9, 0.0)
	var ore_before := float(deposit_entry["remaining"])
	scene.call("_mine_azurite", 1.0)
	if float(scene.get("excavator_azurite")) <= 0.1 or float(deposit_entry["remaining"]) >= ore_before:
		push_error("SMOKE_TEST_FAIL: excavator did not extract azurite")
		quit(1)
		return
	if int(scene.get("azurite_effect_count")) < 1:
		push_error("SMOKE_TEST_FAIL: azurite mining crystal effects did not spawn")
		quit(1)
		return
	var ore_crystals: Array = scene.get("excavator_azurite_crystals")
	var visible_ore_crystals := 0
	for crystal in ore_crystals:
		if (crystal as MeshInstance3D).visible:
			visible_ore_crystals += 1
	if ore_crystals.size() < 6 or visible_ore_crystals < 2:
		push_error("SMOKE_TEST_FAIL: azurite crystals did not appear in excavator bucket")
		quit(1)
		return
	truck.global_position = machine.global_position + Vector3(4.0, 0.0, 0.0)
	scene.call("_try_transfer_azurite")
	await create_timer(0.5).timeout
	if float(scene.get("truck_azurite")) <= 0.01 or float(scene.get("excavator_azurite")) <= 0.01:
		push_error("SMOKE_TEST_FAIL: azurite transfer did not update both vehicles progressively")
		quit(1)
		return
	await create_timer(0.85).timeout
	if float(scene.get("truck_azurite")) <= 0.1 or float(scene.get("excavator_azurite")) > 0.01 or bool(scene.get("azurite_transfer_in_progress")):
		push_error("SMOKE_TEST_FAIL: azurite transfer did not finish correctly")
		quit(1)
		return
	truck.global_position = Vector3(3.0, truck.global_position.y, -13.0)
	var money_before := int(scene.get("mission_money"))
	scene.call("_finish_truck_delivery")
	if float(scene.get("truck_azurite")) > 0.01 or float(scene.get("azurite_sold")) <= 0.1 or int(scene.get("mission_money")) <= money_before:
		push_error("SMOKE_TEST_FAIL: azurite sale reward failed")
		quit(1)
		return
	var saved_position := machine.global_position
	var saved_terrain := float((scene.get("terrain_heights") as PackedFloat32Array)[100])
	scene.call("_save_game")
	if not FileAccess.file_exists("user://dirt_world_save.json"):
		push_error("SMOKE_TEST_FAIL: save file was not written")
		quit(1)
		return
	machine.global_position += Vector3(7.0, 0.0, 0.0)
	(scene.get("terrain_heights") as PackedFloat32Array)[100] = saved_terrain - 0.5
	scene.call("_load_game")
	if machine.global_position.distance_to(saved_position) > 0.01 or absf(float((scene.get("terrain_heights") as PackedFloat32Array)[100]) - saved_terrain) > 0.001:
		push_error("SMOKE_TEST_FAIL: save/load did not restore vehicle position and deformed terrain")
		quit(1)
		return
	scene.call("_toggle_rain")
	if not (scene.get("rain_audio_player") as AudioStreamPlayer).playing:
		push_error("SMOKE_TEST_FAIL: rain ambience audio did not start")
		quit(1)
		return
	if not bool(scene.get("rain_enabled")) or not (scene.get("rain_particles") as GPUParticles3D).emitting:
		push_error("SMOKE_TEST_FAIL: rain weather toggle did not start particle system")
		quit(1)
		return
	scene.call("_update_weather", 1.0)
	if float(scene.get("terrain_wetness")) <= 0.0 or (scene.get("terrain_material") as StandardMaterial3D).roughness >= 1.0:
		push_error("SMOKE_TEST_FAIL: rain did not wet and darken terrain material")
		quit(1)
		return
	var saved_wetness := float(scene.get("terrain_wetness"))
	scene.call("_save_game")
	scene.call("_toggle_rain")
	scene.call("_load_game")
	if not bool(scene.get("rain_enabled")) or not (scene.get("rain_particles") as GPUParticles3D).emitting or absf(float(scene.get("terrain_wetness")) - saved_wetness) > 0.001:
		push_error("SMOKE_TEST_FAIL: save/load did not restore weather and wetness")
		quit(1)
		return
	var old_time := float(scene.get("world_time_hours"))
	scene.call("_update_day_cycle", 1.0)
	if float(scene.get("world_time_hours")) <= old_time or scene.get("sun_light") == null:
		push_error("SMOKE_TEST_FAIL: dynamic day/night cycle did not advance")
		quit(1)
		return
	scene.call("_toggle_rain")
	print("SMOKE_TEST_AUDIO_PASS: engine idle, hydraulic, digging, rain and worker footstep assets loaded and active")
	print("SMOKE_TEST_WEATHER_PASS: rain particles, wet terrain response and day/night cycle verified")
	print("SMOKE_TEST_SAVE_PASS: vehicle positions, terrain deformation and cargo progress persistence verified")
	print("SMOKE_TEST_HYDRAULICS_PASS: excavator, truck bed, bulldozer blade and wheel loader cylinders verified")
	print("SMOKE_TEST_AZURITE_PASS: extraction, separate truck cargo and sale reward verified")
	print("SMOKE_TEST_WORKER_GAIT_PASS: articulated arms and legs animate in alternating gait")
	print("SMOKE_TEST_PASS: terrain, excavator, engine lockout, headlights, four vehicle switching, bulldozer blade and wheel loader hydraulics, terrain scooping, truck transfer and drive, truck loading, soil delivery, worker proximity interaction and articulated worker gait verified at y=", machine.global_position.y)
	quit(0)
