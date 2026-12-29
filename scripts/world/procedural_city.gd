extends Node3D

## Seeded street scenery built from one MultiMeshInstance3D per repeated part type.
## The four active segments follow the player along -Z; decorative meshes do not affect collisions.
@export var player_path: NodePath = NodePath("../Player")
@export var world_seed: int = 426081
@export var segment_length: float = 48.0
@export var active_segments: int = 4

const STREET_WIDTH := 14.0
const SIDEWALK_WIDTH := 3.0
const BUILDING_FRONT_X := STREET_WIDTH * 0.5 + SIDEWALK_WIDTH
const SKY_COLOR := Color(0.34, 0.39, 0.48)
const INSTANCE_CATEGORIES := [
	"building", "window_glass", "window_frame", "ledge", "pipe", "ac_unit",
	"fire_escape", "fire_escape_rail", "lamp_pole", "lamp_head", "cable",
	"vertical_sign", "sign_glyph"
]

var _player: Node3D
var _segments: Dictionary = {}
var _part_nodes: Dictionary = {}
var _part_materials: Dictionary = {}
var _unit_box := BoxMesh.new()
var _last_segment := 2147483647
var _last_stats_time := 0.0


func _ready() -> void:
	_player = get_node_or_null(player_path) as Node3D
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	_setup_environment()
	_setup_part_meshes()
	_refresh_segments(true)


func _process(_delta: float) -> void:
	if is_instance_valid(_player):
		_refresh_segments(false)
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_stats_time > 2.0:
		_last_stats_time = now
		_report_render_stats()


func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = SKY_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.52, 0.57, 0.66)
	environment.ambient_light_energy = 0.7
	environment.fog_enabled = true
	environment.fog_light_color = SKY_COLOR
	environment.fog_density = 0.018
	var world := WorldEnvironment.new()
	world.name = "CityWorldEnvironment"
	world.environment = environment
	add_child(world)


func _setup_part_meshes() -> void:
	_unit_box.size = Vector3.ONE
	var colors := {
		"building": Color(0.48, 0.43, 0.39),
		"window_glass": Color(0.12, 0.22, 0.30),
		"window_frame": Color(0.72, 0.66, 0.57),
		"ledge": Color(0.40, 0.37, 0.35),
		"pipe": Color(0.25, 0.31, 0.34),
		"ac_unit": Color(0.59, 0.62, 0.62),
		"fire_escape": Color(0.23, 0.28, 0.31),
		"fire_escape_rail": Color(0.19, 0.23, 0.26),
		"lamp_pole": Color(0.15, 0.19, 0.23),
		"lamp_head": Color(0.90, 0.75, 0.48),
		"cable": Color(0.10, 0.12, 0.16),
		"vertical_sign": Color(0.16, 0.38, 0.42),
		"sign_glyph": Color(0.91, 0.76, 0.48)
	}
	for category in INSTANCE_CATEGORIES:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color.WHITE
		material.vertex_color_use_as_albedo = true
		material.roughness = 1.0
		_part_materials[category] = material
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = true
		multimesh.mesh = _unit_box
		var instance := MultiMeshInstance3D.new()
		instance.name = "Instances_" + category
		instance.multimesh = multimesh
		instance.material_override = material
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
		_part_nodes[category] = instance
		_part_materials[category] = colors[category]


func _refresh_segments(force: bool) -> void:
	var player_segment := 0
	if is_instance_valid(_player):
		player_segment = int(floor(-_player.global_position.z / segment_length))
	if not force and player_segment == _last_segment:
		return
	_last_segment = player_segment

	var desired: Array[int] = []
	var behind_count := 1
	for offset in range(-behind_count, active_segments - behind_count):
		desired.append(player_segment + offset)
	var desired_set := {}
	for index in desired:
		desired_set[index] = true
	for old_index in _segments.keys():
		if not desired_set.has(old_index):
			var old_root: Node3D = _segments[old_index]["root"]
			old_root.queue_free()
			_segments.erase(old_index)
	for index in desired:
		if not _segments.has(index):
			_segments[index] = _build_segment(index)
	_rebuild_multimeshes()


func _build_segment(index: int) -> Dictionary:
	var root := Node3D.new()
	root.name = "StreetSegment_%d" % index
	add_child(root)
	var center_z := -float(index) * segment_length - segment_length * 0.5
	_add_road_and_floor(root, center_z)

	var rng := RandomNumberGenerator.new()
	rng.seed = abs(world_seed + index * 104729)
	var parts := {}
	for category in INSTANCE_CATEGORIES:
		parts[category] = []

	for side in [-1, 1]:
		for building_index in range(4):
			var width := rng.randf_range(9.0, 13.0)
			var depth := rng.randf_range(7.0, 11.0)
			var floors := rng.randi_range(5, 7)
			var height := float(floors) * 3.25
			var local_z := -6.0 - float(building_index) * 11.5 + rng.randf_range(-1.0, 1.0)
			var building_z := center_z + local_z
			var front_x := float(side) * BUILDING_FRONT_X
			var center_x := float(side) * (BUILDING_FRONT_X + depth * 0.5)
			var building_color := Color.from_hsv(rng.randf_range(0.04, 0.12), rng.randf_range(0.12, 0.27), rng.randf_range(0.38, 0.64))
			_push(parts, "building", _box_transform(Vector3(center_x, height * 0.5, building_z), Vector3(depth, height, width)), building_color)
			_add_building_details(parts, rng, side, front_x, building_z, width, floors)
		_add_vertical_signs(parts, rng, side, center_z, index)
	_add_street_furniture(parts, center_z, index)
	_add_overhead_cables(parts, center_z, rng)

	_segments[index] = {"root": root, "parts": parts}
	return _segments[index]


func _add_building_details(parts: Dictionary, rng: RandomNumberGenerator, side: int, front_x: float, building_z: float, width: float, floors: int) -> void:
	var bays := maxi(4, int(floor(width / 2.5)))
	var bay_width := width / float(bays)
	for floor_index in range(floors):
		var y := 1.95 + float(floor_index) * 3.25
		for bay in range(bays):
			var z := building_z - width * 0.5 + (float(bay) + 0.5) * bay_width
			var pane_scale := Vector3(0.10, 1.30, bay_width * 0.58)
			_push(parts, "window_glass", _box_transform(Vector3(front_x, y, z), pane_scale), Color(0.16, 0.29, 0.38))
			var frame_x := front_x + float(side) * 0.07
			var frame_color := Color(0.72, 0.67, 0.59)
			_push(parts, "window_frame", _box_transform(Vector3(frame_x, y, z - bay_width * 0.32), Vector3(0.12, 1.44, 0.07)), frame_color)
			_push(parts, "window_frame", _box_transform(Vector3(frame_x, y, z + bay_width * 0.32), Vector3(0.12, 1.44, 0.07)), frame_color)
			_push(parts, "window_frame", _box_transform(Vector3(frame_x, y - 0.69, z), Vector3(0.12, 0.07, bay_width * 0.68)), frame_color)
			_push(parts, "window_frame", _box_transform(Vector3(frame_x, y + 0.69, z), Vector3(0.12, 0.07, bay_width * 0.68)), frame_color)
			if floor_index % 2 == 0 and rng.randf() < 0.65:
				_push(parts, "ac_unit", _box_transform(Vector3(front_x + float(side) * 0.5, y - 0.15, z), Vector3(0.65, 0.55, 0.92)), Color(0.56, 0.60, 0.60))
		_push(parts, "ledge", _box_transform(Vector3(front_x + float(side) * 0.18, float(floor_index + 1) * 3.25, building_z), Vector3(0.52, 0.16, width + 0.35)), Color(0.39, 0.36, 0.34))

	var pipe_z := building_z - width * 0.42
	_push(parts, "pipe", _box_transform(Vector3(front_x + float(side) * 0.20, float(floors) * 1.62, pipe_z), Vector3(0.22, float(floors) * 3.3, 0.22)), Color(0.24, 0.29, 0.31))
	for escape_floor in [2, 4]:
		if escape_floor >= floors:
			continue
		var escape_y := float(escape_floor) * 3.1
		_push(parts, "fire_escape", _box_transform(Vector3(front_x + float(side) * 0.95, escape_y, building_z), Vector3(1.75, 0.16, width * 0.64)), Color(0.22, 0.27, 0.30))
		for rail_side in [-1, 1]:
			var rail_z := building_z + float(rail_side) * width * 0.30
			_push(parts, "fire_escape_rail", _box_transform(Vector3(front_x + float(side) * 0.95, escape_y + 0.52, rail_z), Vector3(1.72, 0.10, 0.08)), Color(0.18, 0.23, 0.26))
		for rail_x in [-1, 1]:
			_push(parts, "fire_escape_rail", _box_transform(Vector3(front_x + float(side) * (0.95 + float(rail_x) * 0.82), escape_y + 0.52, building_z), Vector3(0.08, 0.10, width * 0.60)), Color(0.18, 0.23, 0.26))


func _add_street_furniture(parts: Dictionary, center_z: float, index: int) -> void:
	for lamp_index in range(4):
		var z := center_z - 5.0 - float(lamp_index) * 11.5
		for side in [-1, 1]:
			var x := float(side) * (STREET_WIDTH * 0.5 - 1.2)
			_push(parts, "lamp_pole", _box_transform(Vector3(x, 4.2, z), Vector3(0.16, 8.4, 0.16)), Color(0.14, 0.18, 0.21))
			_push(parts, "lamp_head", _box_transform(Vector3(x - float(side) * 0.22, 8.25, z), Vector3(0.7, 0.20, 0.62)), Color(0.92, 0.78, 0.54))


func _add_overhead_cables(parts: Dictionary, center_z: float, rng: RandomNumberGenerator) -> void:
	for cable_index in range(3):
		var z := center_z - 7.0 - float(cable_index) * 15.0
		var sag := rng.randf_range(8.4, 10.2)
		_push(parts, "cable", _box_transform(Vector3(0.0, sag, z), Vector3(STREET_WIDTH + 8.0, 0.035, 0.035)), Color(0.10, 0.12, 0.15))


func _add_vertical_signs(parts: Dictionary, rng: RandomNumberGenerator, side: int, center_z: float, index: int) -> void:
	var sign_z := center_z - 17.0 - float((index + 4) % 3) * 7.0
	var sign_x := float(side) * (BUILDING_FRONT_X + 0.35)
	var sign_y := rng.randf_range(8.0, 14.0)
	_push(parts, "vertical_sign", _box_transform(Vector3(sign_x, sign_y, sign_z), Vector3(0.22, 4.6, 1.05)), Color(0.14, 0.36, 0.42))
	# Abstract bars and dots only; no real words, logos or brands.
	for glyph_index in range(7):
		var y := sign_y - 1.7 + float(glyph_index) * 0.52
		var glyph_width := rng.randf_range(0.18, 0.52)
		_push(parts, "sign_glyph", _box_transform(Vector3(sign_x + float(side) * 0.13, y, sign_z), Vector3(0.05, 0.10, glyph_width)), Color(0.95, 0.77, 0.43))


func _add_road_and_floor(root: Node3D, center_z: float) -> void:
	var road_material := StandardMaterial3D.new()
	road_material.albedo_color = Color(0.19, 0.21, 0.23)
	road_material.roughness = 1.0
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(STREET_WIDTH, 0.06, segment_length + 0.12)
	var road := MeshInstance3D.new()
	road.name = "RoadVisual"
	road.mesh = road_mesh
	road.material_override = road_material
	road.position = Vector3(0.0, 0.025, center_z)
	root.add_child(road)
	for side in [-1, 1]:
		var sidewalk_mesh := BoxMesh.new()
		sidewalk_mesh.size = Vector3(SIDEWALK_WIDTH, 0.20, segment_length + 0.12)
		var sidewalk_material := StandardMaterial3D.new()
		sidewalk_material.albedo_color = Color(0.40, 0.39, 0.37)
		sidewalk_material.roughness = 1.0
		var sidewalk := MeshInstance3D.new()
		sidewalk.name = "Sidewalk"
		sidewalk.mesh = sidewalk_mesh
		sidewalk.material_override = sidewalk_material
		sidewalk.position = Vector3(float(side) * (STREET_WIDTH * 0.5 + SIDEWALK_WIDTH * 0.5), 0.08, center_z)
		root.add_child(sidewalk)

	# Continuous simple walkable footing for recycled street segments; existing arena/player collisions remain intact.
	var ground_body := StaticBody3D.new()
	ground_body.name = "StreetFooting"
	ground_body.position = Vector3(0.0, -0.25, center_z)
	var ground_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(STREET_WIDTH + SIDEWALK_WIDTH * 2.0, 0.5, segment_length + 0.2)
	ground_shape.shape = box
	ground_body.add_child(ground_shape)
	root.add_child(ground_body)


func _box_transform(position: Vector3, scale: Vector3, rotation_y: float = 0.0) -> Transform3D:
	var basis := Basis(Vector3.UP, rotation_y).scaled(scale)
	return Transform3D(basis, position)


func _push(parts: Dictionary, category: String, transform: Transform3D, color: Color) -> void:
	parts[category].append({"transform": transform, "color": color})


func _rebuild_multimeshes() -> void:
	for category in INSTANCE_CATEGORIES:
		var entries: Array[Dictionary] = []
		for segment in _segments.values():
			entries.append_array(segment["parts"][category])
		var instance: MultiMeshInstance3D = _part_nodes[category]
		var multimesh := instance.multimesh
		multimesh.instance_count = entries.size()
		for entry_index in range(entries.size()):
			multimesh.set_instance_transform(entry_index, entries[entry_index]["transform"])
			multimesh.set_instance_color(entry_index, entries[entry_index]["color"])


func _report_render_stats() -> void:
	var total_instances := 0
	for category in INSTANCE_CATEGORIES:
		var part_node: MultiMeshInstance3D = _part_nodes[category]
		if part_node.multimesh != null:
			total_instances += part_node.multimesh.instance_count
	var draw_calls := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	print("Procedural city: %d active MultiMesh instances; renderer draw calls/frame: %d" % [total_instances, draw_calls])
