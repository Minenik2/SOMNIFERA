extends Node3D
class_name ExploreMap

signal encounter_started(tile: HexTile)
signal event_started(tile: HexTile)
signal shop_opened(tile: HexTile)
signal boss_encountered(tile: HexTile)
signal tile_entered(tile: HexTile)

@export var board_radius: int = 4
@export var hex_size: float = 1.0
@export var reveal_radius: int = 2
@export var start_coord: Vector2i = Vector2i.ZERO

var tiles: Dictionary = {}
var player_coord: Vector2i = Vector2i.ZERO
var is_moving: bool = false

var _player_marker: Node3D
var _move_tween: Tween
var _hovered_tile: HexTile

const CAMERA_OFFSET := Vector3(0.0, 8.0, 10.0)
const SMOKE_SHADER := preload("res://shaders/smoke_background.gdshader")


static func hex_distance(a: Vector2i, b: Vector2i) -> int:
	var dq: int = a.x - b.x
	var dr: int = a.y - b.y
	var ds: int = -dq - dr
	return maxi(maxi(absi(dq), absi(dr)), absi(ds))


static func axial_to_world(coord: Vector2i, size: float) -> Vector3:
	return Vector3(size * 1.5 * coord.x, 0.0, size * sqrt(3.0) * (coord.y + coord.x * 0.5))


func _ready() -> void:
	player_coord = start_coord
	_build_map_plane()
	_generate_board()
	_build_player_marker()
	_reveal_around(player_coord)
	_update_hoverable()
	_position_camera()


# The .tscn transform alone is easy to get subtly wrong, so aim the
# camera in code from a fixed offset, always centred on the player.
func _position_camera() -> void:
	_focus_camera_on(axial_to_world(player_coord, hex_size))


func _focus_camera_on(center: Vector3) -> void:
	var camera := get_node_or_null("Camera3D") as Camera3D
	if camera == null:
		return
	camera.look_at_from_position(center + CAMERA_OFFSET, center, Vector3.UP)
	camera.current = true


func _build_map_plane() -> void:
	# Ground plane under the hex prisms (y = -0.05, below their y = 0 base),
	# so the smoke shader is physically below the hexagons, not over them.
	var plane := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	var board_size: float = hex_size * (3.0 * board_radius + 3.0)
	mesh.size = Vector2(board_size, board_size)
	plane.mesh = mesh
	var smoke := ShaderMaterial.new()
	smoke.shader = SMOKE_SHADER
	plane.material_override = smoke
	plane.position.y = -0.05
	add_child(plane)


func _generate_board() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var all_coords: Array[Vector2i] = []
	var special: Array[Vector2i] = []
	for q in range(-board_radius, board_radius + 1):
		for r in range(-board_radius, board_radius + 1):
			var s: int = -q - r
			if maxi(maxi(absi(q), absi(r)), absi(s)) > board_radius:
				continue
			var coord := Vector2i(q, r)
			all_coords.append(coord)
			if coord != start_coord and hex_distance(coord, start_coord) >= 2:
				special.append(coord)

	var boss_coord := Vector2i(board_radius, -board_radius)
	special.erase(boss_coord)

	var counts := {HexTile.TileType.BATTLE: 6, HexTile.TileType.EVENT: 3, HexTile.TileType.SHOP: 2}
	for tile_type in counts.keys():
		for i in range(int(counts[tile_type])):
			if special.is_empty():
				break
			var coord: Vector2i = special[rng.randi_range(0, special.size() - 1)]
			special.erase(coord)
			_create_tile(coord, int(tile_type))

	_create_tile(start_coord, HexTile.TileType.EMPTY)
	_create_tile(boss_coord, HexTile.TileType.BOSS)

	for coord in all_coords:
		if not tiles.has(coord):
			_create_tile(coord, HexTile.TileType.EMPTY)


func _create_tile(coord: Vector2i, tile_type: int) -> void:
	var tile := HexTile.new()
	tile.position = axial_to_world(coord, hex_size)
	add_child(tile)
	tile.setup(coord, tile_type)
	tile.tile_clicked.connect(_on_tile_clicked)
	tiles[coord] = tile


func _build_player_marker() -> void:
	_player_marker = Node3D.new()
	_player_marker.name = "PlayerMarker"
	add_child(_player_marker)

	var pin := MeshInstance3D.new()
	var pin_mesh := CylinderMesh.new()
	pin_mesh.top_radius = 0.08
	pin_mesh.bottom_radius = 0.28
	pin_mesh.height = 0.7
	pin_mesh.radial_segments = 12
	pin.mesh = pin_mesh
	pin.position.y = 0.7
	var pin_mat := StandardMaterial3D.new()
	pin_mat.albedo_color = Color(0.9, 0.25, 0.2)
	pin.material_override = pin_mat
	_player_marker.add_child(pin)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.3
	head_mesh.height = 0.6
	head_mesh.radial_segments = 16
	head_mesh.rings = 8
	head.mesh = head_mesh
	head.position.y = 1.2
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.95, 0.35, 0.3)
	head.material_override = head_mat
	_player_marker.add_child(head)

	_player_marker.position = axial_to_world(player_coord, hex_size)


func _on_tile_clicked(tile: HexTile) -> void:
	if is_moving:
		return
	if hex_distance(tile.coord, player_coord) != 1:
		return
	_move_to(tile)


# Fallback picking: Area3D.input_event can be unreliable, so also raycast
# from the camera on click / hover. This is what actually moves the player.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var tile := _pick_tile(event.position)
		if tile != null:
			_on_tile_clicked(tile)
	elif event is InputEventMouseMotion:
		var tile := _pick_tile(event.position)
		if _hovered_tile != tile:
			if _hovered_tile != null:
				_hovered_tile.set_highlighted(false)
			_hovered_tile = tile
			if _hovered_tile != null:
				_hovered_tile.set_highlighted(true)


func _pick_tile(screen_position: Vector2) -> HexTile:
	var camera := get_node_or_null("Camera3D") as Camera3D
	if camera == null:
		return null
	var from: Vector3 = camera.project_ray_origin(screen_position)
	var to: Vector3 = from + camera.project_ray_normal(screen_position) * 100.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.has("collider") and hit.collider is HexTile:
		var tile: HexTile = hit.collider
		if tile.hoverable and tile.revealed:
			return tile
	return null


func _move_to(tile: HexTile) -> void:
	is_moving = true
	if _hovered_tile != null:
		_hovered_tile.set_highlighted(false)
		_hovered_tile = null
	_update_hoverable()
	var target: Vector3 = tile.position
	if _move_tween != null and _move_tween.is_valid():
		_move_tween.kill()
	_move_tween = create_tween()
	_move_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_move_tween.tween_property(_player_marker, "position", target, 0.45)
	var camera := get_node_or_null("Camera3D") as Camera3D
	if camera != null:
		# Same duration / easing, so the camera stays centred throughout.
		_move_tween.parallel().tween_property(camera, "position", target + CAMERA_OFFSET, 0.45)
	_move_tween.tween_callback(_arrive.bind(tile))


func _arrive(tile: HexTile) -> void:
	player_coord = tile.coord
	_focus_camera_on(tile.position)
	tile.visited = true
	_reveal_around(player_coord)
	is_moving = false
	_update_hoverable()
	tile_entered.emit(tile)
	match tile.tile_type:
		HexTile.TileType.BATTLE:
			encounter_started.emit(tile)
		HexTile.TileType.EVENT:
			event_started.emit(tile)
		HexTile.TileType.SHOP:
			shop_opened.emit(tile)
		HexTile.TileType.BOSS:
			boss_encountered.emit(tile)


func _reveal_around(center: Vector2i) -> void:
	for coord in tiles.keys():
		var tile: HexTile = tiles[coord]
		if hex_distance(coord, center) <= reveal_radius:
			tile.set_revealed(true)


func _update_hoverable() -> void:
	for coord in tiles.keys():
		var tile: HexTile = tiles[coord]
		tile.set_hoverable(not is_moving and tile.revealed and hex_distance(coord, player_coord) == 1)
