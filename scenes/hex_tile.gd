extends Area3D
class_name HexTile

signal tile_clicked(tile: HexTile)

enum TileType { EMPTY, BATTLE, EVENT, SHOP, BOSS }

const HEX_SIZE := 1.0
const PRISM_HEIGHT := 0.35
const FOG_HEIGHT := 0.55

var coord: Vector2i = Vector2i.ZERO
var tile_type: int = TileType.EMPTY
var visited: bool = false
var revealed: bool = false
var hoverable: bool = false

var _mesh: MeshInstance3D
var _fog: MeshInstance3D
var _icon_label: Label3D
var _name_label: Label3D
var _material: StandardMaterial3D
var _fog_material: StandardMaterial3D
var _hover_tween: Tween


func setup(p_coord: Vector2i, p_tile_type: int) -> void:
	coord = p_coord
	tile_type = p_tile_type
	if is_node_ready():
		_build_visuals()
		_refresh_visuals()


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	input_ray_pickable = true
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(HEX_SIZE * 1.7, PRISM_HEIGHT + 0.2, HEX_SIZE * 1.55)
	shape.shape = box
	shape.position.y = PRISM_HEIGHT * 0.5
	add_child(shape)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)
	if _mesh == null:
		_build_visuals()
		_refresh_visuals()


func _build_visuals() -> void:
	if _mesh != null:
		return
	_material = StandardMaterial3D.new()
	_material.albedo_color = Color(0.55, 0.5, 0.42)
	_material.roughness = 0.9
	var hex_mesh := CylinderMesh.new()
	hex_mesh.top_radius = HEX_SIZE
	hex_mesh.bottom_radius = HEX_SIZE
	hex_mesh.height = PRISM_HEIGHT
	hex_mesh.radial_segments = 6
	hex_mesh.rings = 1
	_mesh = MeshInstance3D.new()
	_mesh.mesh = hex_mesh
	_mesh.material_override = _material
	_mesh.position.y = PRISM_HEIGHT * 0.5
	# CylinderMesh first vertex sits on +Z; 30 deg puts vertices on
	# +X/+60/+120..., giving flat top/bottom edges for the axial layout.
	_mesh.rotation_degrees.y = 30.0
	add_child(_mesh)

	_fog_material = StandardMaterial3D.new()
	_fog_material.albedo_color = Color(0.08, 0.09, 0.12, 0.88)
	_fog_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fog_material.roughness = 1.0
	var fog_mesh := CylinderMesh.new()
	fog_mesh.top_radius = HEX_SIZE
	fog_mesh.bottom_radius = HEX_SIZE
	fog_mesh.height = FOG_HEIGHT
	fog_mesh.radial_segments = 6
	fog_mesh.rings = 1
	_fog = MeshInstance3D.new()
	_fog.mesh = fog_mesh
	_fog.material_override = _fog_material
	_fog.position.y = FOG_HEIGHT * 0.5 + PRISM_HEIGHT * 0.5
	_fog.rotation_degrees.y = 30.0
	add_child(_fog)

	_icon_label = _make_label(42, Color.WHITE)
	_icon_label.position.y = PRISM_HEIGHT + 0.85
	add_child(_icon_label)
	_name_label = _make_label(16, Color(0.95, 0.9, 0.75))
	_name_label.position.y = PRISM_HEIGHT + 0.45
	add_child(_name_label)


func _make_label(font_size: int, color: Color) -> Label3D:
	var label := Label3D.new()
	label.font_size = font_size
	label.modulate = color
	label.outline_size = 8
	label.outline_modulate = Color.BLACK
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.008
	return label


func _refresh_visuals() -> void:
	_fog.visible = not revealed
	var colors := {
		TileType.EMPTY: Color(0.55, 0.5, 0.42),
		TileType.BATTLE: Color(0.62, 0.38, 0.32),
		TileType.EVENT: Color(0.45, 0.5, 0.62),
		TileType.SHOP: Color(0.48, 0.58, 0.38),
		TileType.BOSS: Color(0.5, 0.32, 0.55),
	}
	_material.albedo_color = colors.get(tile_type, Color(0.55, 0.5, 0.42))
	var icons := {
		TileType.EMPTY: "",
		TileType.BATTLE: "X",
		TileType.EVENT: "?",
		TileType.SHOP: "$",
		TileType.BOSS: "*",
	}
	var names := {
		TileType.EMPTY: "",
		TileType.BATTLE: "Battle",
		TileType.EVENT: "Event",
		TileType.SHOP: "Shop",
		TileType.BOSS: "Boss",
	}
	_icon_label.text = icons.get(tile_type, "")
	_name_label.text = names.get(tile_type, "")
	_icon_label.visible = revealed and tile_type != TileType.EMPTY
	_name_label.visible = revealed and tile_type != TileType.EMPTY


func set_revealed(value: bool) -> void:
	revealed = value
	_refresh_visuals()


func set_hoverable(value: bool) -> void:
	hoverable = value
	if not value and _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	_mesh.position.y = PRISM_HEIGHT * 0.5
	_material.albedo_color = _base_color()


func _base_color() -> Color:
	match tile_type:
		TileType.BATTLE:
			return Color(0.62, 0.38, 0.32)
		TileType.EVENT:
			return Color(0.45, 0.5, 0.62)
		TileType.SHOP:
			return Color(0.48, 0.58, 0.38)
		TileType.BOSS:
			return Color(0.5, 0.32, 0.55)
	return Color(0.55, 0.5, 0.42)


func _on_mouse_entered() -> void:
	if not hoverable or not revealed:
		return
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.tween_property(_mesh, "position:y", PRISM_HEIGHT * 0.5 + 0.12, 0.12)
	_material.albedo_color = Color(0.85, 0.75, 0.55)


func _on_mouse_exited() -> void:
	if not hoverable:
		return
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.tween_property(_mesh, "position:y", PRISM_HEIGHT * 0.5, 0.12)
	_material.albedo_color = _base_color()


func _on_input_event(_camera: Node, event: InputEvent, _shape_idx: int) -> void:
	if not hoverable or not revealed:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		tile_clicked.emit(self)
