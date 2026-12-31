extends Node3D

# BlueStorm: original cartoon-commando crowd runner prototype.
# Characters use procedural meshes so the prototype has no paid asset dependency.

const START_BLUE := 24
const START_RED := 60
const TRACK_LENGTH := 112.0
const LANES := [-3.2, 0.0, 3.2]

var blue_team: Array[Node3D] = []
var red_team: Array[Node3D] = []
var gates: Array[Node3D] = []
var lane := 1
var blue_count := START_BLUE
var red_count := START_RED
var travel := 0.0
var finished := false
var battling := false
var battle_elapsed := 0.0
var battle_tick := 0.0
var shot_tick := 0.0
var projectiles: Array[Node3D] = []
var touch_origin := Vector2.ZERO

@onready var header: Label = $HUD/Header
@onready var hint: Label = $HUD/Hint
@onready var result_label: Label = $HUD/Result
@onready var restart_button: Button = $HUD/Restart
@onready var left_button: Button = $HUD/Controls/Left
@onready var right_button: Button = $HUD/Controls/Right

func _ready() -> void:
	_build_world()
	_spawn_teams()
	_build_gates()
	left_button.pressed.connect(func(): _move_lane(-1))
	right_button.pressed.connect(func(): _move_lane(1))
	restart_button.pressed.connect(func(): get_tree().reload_current_scene())
	restart_button.hide()
	result_label.text = ""
	_update_hud()

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.018, 0.035, 0.09)
	sky_mat.sky_horizon_color = Color(0.16, 0.20, 0.25)
	sky_mat.ground_bottom_color = Color(0.025, 0.035, 0.045)
	sky_mat.ground_horizon_color = Color(0.10, 0.13, 0.16)
	sky.sky_material = sky_mat
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.1
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.018
	env.volumetric_fog_albedo = Color(0.48, 0.57, 0.68)
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.92
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 18, 22)
	camera.rotation_degrees = Vector3(-39, 0, 0)
	camera.current = true
	camera.fov = 56
	add_child(camera)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(17, 155)
	ground.mesh = plane
	ground.position = Vector3(0, -0.12, -52)
	var wet_material := StandardMaterial3D.new()
	wet_material.albedo_color = Color(0.12, 0.16, 0.20)
	wet_material.metallic = 0.24
	wet_material.roughness = 0.2
	wet_material.clearcoat_enabled = true
	wet_material.clearcoat = 0.7
	ground.material_override = wet_material
	add_child(ground)

	for x in [-8.5, 8.5]:
		var rail := MeshInstance3D.new()
		var rail_mesh := BoxMesh.new()
		rail_mesh.size = Vector3(0.35, 1.7, 155)
		rail.mesh = rail_mesh
		rail.position = Vector3(x, 0.75, -52)
		var rail_mat := StandardMaterial3D.new()
		rail_mat.albedo_color = Color(0.045, 0.075, 0.10)
		rail_mat.metallic = 0.6
		rail.material_override = rail_mat
		add_child(rail)

	# Low-cost rain streak particles for the mobile renderer.
	var rain := GPUParticles3D.new()
	rain.position = Vector3(0, 11, -42)
	rain.amount = 750
	rain.lifetime = 1.35
	rain.emitting = true
	rain.visibility_aabb = AABB(Vector3(-11, -12, -75), Vector3(22, 25, 90))
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.1, -1, 0.03)
	process.spread = 7.0
	process.initial_velocity_min = 16.0
	process.initial_velocity_max = 22.0
	process.gravity = Vector3(0, -9.8, 0)
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(9, 2, 68)
	rain.process_material = process
	var streak := QuadMesh.new()
	streak.size = Vector2(0.018, 0.28)
	var streak_mat := StandardMaterial3D.new()
	streak_mat.albedo_color = Color(0.55, 0.72, 0.9, 0.65)
	streak_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	streak.material = streak_mat
	rain.draw_pass_1 = streak
	add_child(rain)

func _make_commando(is_blue: bool, index: int) -> Node3D:
	var root := Node3D.new()
	var team := Color(0.035, 0.25, 0.95) if is_blue else Color(0.88, 0.045, 0.035)
	var dark := Color(0.012, 0.06, 0.25) if is_blue else Color(0.30, 0.012, 0.018)
	var body_mat := _mat(team, 0.12, 0.34)
	var dark_mat := _mat(dark, 0.22, 0.3)
	var skin_mat := _mat(Color(0.78, 0.56, 0.42), 0.0, 0.8)
	var visor_mat := _mat(Color(0.025, 0.10, 0.15), 0.6, 0.16)

	_add_capsule(root, 0.22, 0.72, Vector3(0, 0.72, 0), body_mat)
	_add_sphere(root, 0.205, Vector3(0, 1.22, -0.015), skin_mat)
	_add_sphere(root, 0.235, Vector3(0, 1.37, 0), body_mat, Vector3(1, 0.55, 1))
	_add_box(root, Vector3(0.29, 0.105, 0.07), Vector3(0, 1.245, -0.19), visor_mat)
	for side in [-1.0, 1.0]:
		_add_capsule(root, 0.083, 0.42, Vector3(side * 0.245, 0.77, -0.02), body_mat, Vector3(0, 0, side * -0.35))
		_add_capsule(root, 0.095, 0.38, Vector3(side * 0.115, 0.25, 0.02), dark_mat)
	_add_box(root, Vector3(0.29, 0.4, 0.17), Vector3(0, 0.79, 0.22), dark_mat)
	_add_box(root, Vector3(0.11, 0.11, 0.43), Vector3(0.02, 0.89, -0.31), dark_mat)
	root.set_meta("team_blue", is_blue)
	root.set_meta("unit_index", index)
	return root

func _mat(color: Color, metal: float, rough: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metal
	material.roughness = rough
	return material

func _add_capsule(parent: Node3D, radius: float, height: float, pos: Vector3, material: Material, rot := Vector3.ZERO) -> void:
	var node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.rotation = rot
	node.material_override = material
	parent.add_child(node)

func _add_sphere(parent: Node3D, radius: float, pos: Vector3, material: Material, scale := Vector3.ONE) -> void:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	node.mesh = mesh
	node.position = pos
	node.scale = scale
	node.material_override = material
	parent.add_child(node)

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	parent.add_child(node)

func _spawn_teams() -> void:
	for i in range(START_BLUE):
		var unit := _make_commando(true, i)
		add_child(unit)
		blue_team.append(unit)
	_layout_blue()
	for i in range(START_RED):
		var unit := _make_commando(false, i)
		add_child(unit)
		red_team.append(unit)
	_layout_red()

func _layout_blue() -> void:
	for i in range(blue_team.size()):
		var row := int(i / 8)
		var col := i % 8
		blue_team[i].position = Vector3((col - 3.5) * 0.58, 0, 5.0 + row * 0.62)

func _layout_red() -> void:
	for i in range(red_team.size()):
		var row := int(i / 10)
		var col := i % 10
		red_team[i].position = Vector3((col - 4.5) * 0.58, 0, -TRACK_LENGTH - row * 0.62)

func _build_gates() -> void:
	_add_gate(-3.2, -22.0, 2)
	_add_gate(3.2, -38.0, 3)
	_add_gate(0.0, -54.0, 5)
	_add_gate(-3.2, -71.0, 4)
	_add_gate(3.2, -87.0, 2)

func _add_gate(x: float, z: float, multiplier: int) -> void:
	var gate := Node3D.new()
	gate.position = Vector3(x, 0, z)
	var steel := _mat(Color(0.32, 0.4, 0.48), 0.7, 0.26)
	for side in [-1.0, 1.0]:
		_add_box(gate, Vector3(0.18, 2.7, 0.2), Vector3(side * 1.4, 1.35, 0), steel)
	var banner := MeshInstance3D.new()
	var banner_mesh := BoxMesh.new()
	banner_mesh.size = Vector3(2.75, 0.85, 0.12)
	banner.mesh = banner_mesh
	banner.position.y = 2.25
	var banner_mat := _mat(Color(0.04, 0.35, 0.98), 0.18, 0.28)
	banner_mat.emission_enabled = true
	banner_mat.emission = Color(0.02, 0.18, 0.8)
	banner.material_override = banner_mat
	gate.add_child(banner)
	var text3d := Label3D.new()
	text3d.text = "x" + str(multiplier)
	text3d.font_size = 96
	text3d.pixel_size = 0.012
	text3d.position.y = 2.22
	text3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	gate.add_child(text3d)
	gate.set_meta("multiplier", multiplier)
	gate.set_meta("used", false)
	add_child(gate)
	gates.append(gate)

func _move_lane(direction: int) -> void:
	if finished:
		return
	lane = clampi(lane + direction, 0, 2)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_origin = event.position
		else:
			var dx := event.position.x - touch_origin.x
			if absf(dx) > 45.0:
				_move_lane(1 if dx > 0 else -1)

func _process(delta: float) -> void:
	if finished:
		return
	if battling:
		_process_battle(delta)
		return
	travel += delta * 8.0
	for i in range(blue_team.size()):
		var unit := blue_team[i]
		var col := i % 7
		var row := int(i / 7)
		var target_x := LANES[lane] + (float(col) - 3.0) * 0.43
		unit.position.x = lerpf(unit.position.x, target_x, delta * 3.5)
		unit.position.z = 4.0 + row * 0.55 + sin(travel * 2.5 + i) * 0.045
		unit.rotation.y = sin(travel * 1.8 + i) * 0.045

	for gate in gates:
		gate.position.z += delta * 8.0
		if not gate.get_meta("used") and gate.position.z > 3.0:
			gate.set_meta("used", true)
			if absf(gate.position.x - LANES[lane]) < 1.65:
				_apply_multiplier(int(gate.get_meta("multiplier")))
			else:
				_remove_blue(2)

	if travel >= TRACK_LENGTH:
		_start_battle()
	_update_hud()

func _apply_multiplier(multiplier: int) -> void:
	var add_count := mini(blue_team.size() * (multiplier - 1), 160)
	for i in range(add_count):
		var unit := _make_commando(true, blue_team.size())
		add_child(unit)
		blue_team.append(unit)
	blue_count = blue_team.size()
	_layout_blue()

func _remove_blue(amount: int) -> void:
	for i in range(mini(amount, blue_team.size())):
		var unit := blue_team.pop_back()
		unit.queue_free()
	blue_count = blue_team.size()
	_layout_blue()

func _start_battle() -> void:
	battling = true
	battle_elapsed = 0.0
	battle_tick = 0.0
	shot_tick = 0.0
	hint.text = "FINAL CLASH! YOUR COMMANDOS ARE FIGHTING"
	left_button.disabled = true
	right_button.disabled = true
	# Bring the two armies together for the final encounter.
	for unit in blue_team:
		unit.position.z = lerpf(unit.position.z, -2.0, 0.35)
	for unit in red_team:
		unit.position.z = lerpf(unit.position.z, 2.0, 0.35)

func _process_battle(delta: float) -> void:
	battle_elapsed += delta
	shot_tick += delta
	# Both armies advance, aim and exchange visible projectile fire.
	for unit in blue_team:
		unit.position.z = move_toward(unit.position.z, -1.0, delta * 1.8)
		unit.rotation.y = sin(battle_elapsed * 8.0 + int(unit.get_meta("unit_index"))) * 0.12
	for unit in red_team:
		unit.position.z = move_toward(unit.position.z, 1.0, delta * 1.8)
		unit.rotation.y = PI + sin(battle_elapsed * 8.0 + int(unit.get_meta("unit_index"))) * 0.12
	if shot_tick >= 0.32:
		shot_tick = 0.0
		_fire_volley(blue_team, red_team, true)
		_fire_volley(red_team, blue_team, false)
	_process_projectiles(delta)
	_update_hud()
	if battle_elapsed >= 18.0 or blue_team.is_empty() or red_team.is_empty():
		_finish_battle()

func _fire_volley(shooters: Array[Node3D], targets: Array[Node3D], blue_shots: bool) -> void:
	if shooters.is_empty() or targets.is_empty():
		return
	var shot_count := mini(3, shooters.size())
	for i in range(shot_count):
		var shooter := shooters[(i * 7 + int(battle_elapsed * 10.0)) % shooters.size()]
		var target := targets[(i * 5 + int(battle_elapsed * 7.0)) % targets.size()]
		var projectile := MeshInstance3D.new()
		var orb := SphereMesh.new()
		orb.radius = 0.075
		orb.height = 0.15
		projectile.mesh = orb
		projectile.material_override = _mat(Color(0.2, 0.85, 1.0) if blue_shots else Color(1.0, 0.25, 0.08), 0.25, 0.18)
		projectile.position = shooter.position + Vector3(0, 0.9, -0.35 if blue_shots else 0.35)
		projectile.set_meta("target", target)
		projectile.set_meta("blue_shot", blue_shots)
		add_child(projectile)
		projectiles.append(projectile)

func _process_projectiles(delta: float) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var projectile := projectiles[i]
		if not is_instance_valid(projectile):
			projectiles.remove_at(i)
			continue
		var target = projectile.get_meta("target")
		if not is_instance_valid(target):
			projectile.queue_free()
			projectiles.remove_at(i)
			continue
		var destination: Vector3 = target.position + Vector3(0, 0.85, 0)
		projectile.position = projectile.position.move_toward(destination, delta * 24.0)
		if projectile.position.distance_to(destination) < 0.32:
			var blue_shot: bool = projectile.get_meta("blue_shot")
			if blue_shot and red_team.has(target):
				red_team.erase(target)
				target.queue_free()
			elif not blue_shot and blue_team.has(target):
				blue_team.erase(target)
				target.queue_free()
			projectile.queue_free()
			projectiles.remove_at(i)

func _finish_battle() -> void:
	battling = false
	finished = true
	var won := blue_team.size() > red_team.size()
	result_label.text = "VICTORY!  %d LEFT" % blue_team.size() if won else "DEFEAT!  %d LEFT" % red_team.size()
	result_label.modulate = Color(0.35, 1.0, 0.55) if won else Color(1.0, 0.3, 0.25)
	hint.text = "BLUE ARMY WON THE FINAL CLASH" if won else "TRY A DIFFERENT GATE ROUTE"
	restart_button.show()

func _update_hud() -> void:
	header.text = "BLUESTORM   •   BLUE %d   VS   RED %d" % [blue_team.size(), red_team.size()]
