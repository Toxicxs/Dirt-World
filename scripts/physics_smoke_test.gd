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
	scene.set("game_started", true)
	for frame in range(180):
		await physics_frame
	var machine := scene.get_node_or_null("DetailedExcavator") as CharacterBody3D
	if machine == null:
		push_error("SMOKE_TEST_FAIL: excavator node missing")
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
	var start_position := machine.global_position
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
	var truck := scene.get_node_or_null("PlayableDumpTruck") as CharacterBody3D
	if truck == null or truck.get_node_or_null("DumpBedPivot") == null:
		push_error("SMOKE_TEST_FAIL: playable dump truck or articulated bed missing")
		quit(1)
		return
	scene.call("_switch_active_vehicle")
	if scene.get("vehicle") != truck:
		push_error("SMOKE_TEST_FAIL: vehicle switching did not activate dump truck")
		quit(1)
		return
	Input.action_press("truck_bed_up")
	for frame in range(30):
		await physics_frame
	Input.action_release("truck_bed_up")
	if float(scene.get("dump_bed_angle")) <= 0.05:
		push_error("SMOKE_TEST_FAIL: dump bed hydraulic lift did not respond")
		quit(1)
		return
	scene.call("_switch_active_vehicle")
	if scene.get("vehicle") != machine:
		push_error("SMOKE_TEST_FAIL: vehicle switching did not return to excavator")
		quit(1)
		return
	print("SMOKE_TEST_PASS: terrain, excavator drive, vehicle switching and dump bed lift verified at y=", machine.global_position.y)
	quit(0)
