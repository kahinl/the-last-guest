extends Node
## G13 hikâye proplari: sahnelerdeki 10 cm'lik emissive placeholder'lari
## gizler; gunluk, kaset, kus, siringa, kagit ve cizelge icin basit
## prosedurel gor seller ekler. Happy Kitchen'in yer tutucu demligini de
## gercek bir bakir caydanlikla degistirir.
##
## Sahneler agir .tscn'ler oldugu icin burada calisma aninda giydirilir;
## taban sahne dosyalari degismez. Bodrumdaki 6 iz G28 ServiceFloor
## tarafindan zaten giydirildigi icin bu tabloda yoktur.

const PROPS := {
	"woodenBird": "bird1",
	"journal01": "journal",
	"mugs": "hide",
	"newspaper": "newspaper",
	"recipe": "recipe",
	"journal03": "journal",
	"emptyFrame": "hide",
	"medBooks": "hide",
	"journal02": "journal",
	"mirrorLook": "hide",
	"syringeBox": "syringe",
	"journal04": "journal",
	"tape01": "tape",
	"tape02": "tape",
	"bed3": "hide",
	"chains3": "hide",
	"doorInside": "hide",
	"doseChart": "chart",
	"letter3": "letter",
	"journal05": "journal",
	"giftBird": "bird3",
	"heightMarks": "marks",
	"carvingTools": "tools",
	"bird2": "bird2",
}

## Banyodaki iki dugum duvarin arkasina dusuyordu; lavabo tezgahinin
## onune alinir. Mutfaktaki uc dugum de zeminin ~1.8 m altindaydi;
## olculen tezgah yuzeyine (y=4.085) alinir. Room2 kasetleri yatagin
## yaninda havada duruyordu; yatak yuzeyine konur. Room3 evrak/grafik
## masanin icinde kaliyordu; masa ustune (y=1.035) alinir. Attic'teki
## kus/alet 0.45 m havadaydi; zemine indirilir. Hediyekus duvarin
## icindeydi; koridor zeminine alinir.
const POS_FIX := {
	"syringeBox": Vector3(-51.28, 102.86, -47.72),
	"journal04": Vector3(-50.95, 102.86, -47.72),
	"newspaper": Vector3(-3.0, 4.095, 0.95),
	"recipe": Vector3(-2.55, 4.095, 1.0),
	"journal03": Vector3(-2.2, 4.095, 1.2),
	"tape01": Vector3(-2.3, 0.972, 2.3),
	"tape02": Vector3(-1.95, 0.951, 2.3),
	"journal02": Vector3(-0.83, 4.461, 1.59),
	"journal05": Vector3(1.1, 1.037, -1.9),
	"letter3": Vector3(1.05, 1.037, -1.05),
	"doseChart": Vector3(1.55, 1.037, -1.35),
	"bird2": Vector3(2.95, 0.015, -1.6),
	"carvingTools": Vector3(2.5, 0.015, -2.0),
	"giftBird": Vector3(-15.65, 0.02, 2.25),
}

var _last_scene: Node = null
var _mats: Dictionary = {}


func _ready() -> void:
	_init_materials()


func _process(_delta: float) -> void:
	var sc := get_tree().current_scene
	if sc == _last_scene:
		return
	_last_scene = sc
	if sc != null:
		call_deferred("_dress_deferred", sc)


func _dress_deferred(scene: Node) -> void:
	if is_instance_valid(scene) and get_tree().current_scene == scene:
		dress_scene(scene)


func dress_scene(scene: Node) -> void:
	if scene == null or not is_instance_valid(scene):
		return
	if scene.has_meta("story_props_dressed"):
		return
	scene.set_meta("story_props_dressed", true)
	for node_name in PROPS:
		var node := scene.get_node_or_null(node_name) as Node3D
		if node != null:
			if POS_FIX.has(node_name):
				node.position = POS_FIX[node_name]
			_dress_node(node, String(PROPS[node_name]))
	if scene.has_node("syringeBox") and scene.has_node("journal04") and not scene.has_node("StoryPropBathShelf"):
		_dress_bath_shelf(scene)
	var pot := scene.get_node_or_null("teaPUT") as Node3D
	if pot != null:
		_dress_teapot(scene, pot)


func _dress_node(node: Node3D, kind: String) -> void:
	# Dogrudan cocuk MeshInstance3D = 10 cm emissive placeholder.
	for child in node.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false
	if node.has_node("StoryProp"):
		return
	if kind == "hide":
		return
	var g := Node3D.new()
	g.name = "StoryProp"
	node.add_child(g)
	match kind:
		"journal":
			_journal(g)
		"tape":
			_tape(g)
		"bird1":
			_bird(g, 1)
		"bird2":
			_bird(g, 2)
		"bird3":
			_bird(g, 3)
		"syringe":
			_syringe(g)
		"newspaper":
			_paper(g, "newspaper")
		"recipe":
			_paper(g, "recipe")
		"letter":
			_paper(g, "letter")
		"chart":
			_chart(g)
		"marks":
			_marks(g)
		"tools":
			_tools(g)


func _journal(g: Node3D) -> void:
	_add_box(g, Vector3(0.26, 0.02, 0.2), Vector3(0, 0.01, 0), _mats.leather)
	_add_box(g, Vector3(0.245, 0.016, 0.185), Vector3(0.004, 0.028, 0), _mats.paper)
	_add_box(g, Vector3(0.248, 0.003, 0.188), Vector3(0.004, 0.037, 0), _mats.paper_light)
	_add_box(g, Vector3(0.022, 0.004, 0.09), Vector3(0.078, 0.039, 0.018), _mats.red)
	_add_box(g, Vector3(0.1, 0.002, 0.026), Vector3(-0.03, 0.039, -0.045), _mats.ink)


func _tape(g: Node3D) -> void:
	_add_box(g, Vector3(0.11, 0.026, 0.07), Vector3(0, 0.013, 0), _mats.black)
	_add_cyl(g, 0.017, 0.004, Vector3(-0.022, 0.028, 0), _mats.cream)
	_add_cyl(g, 0.017, 0.004, Vector3(0.022, 0.028, 0), _mats.cream)
	_add_box(g, Vector3(0.072, 0.003, 0.034), Vector3(0, 0.029, 0.017), _mats.paper_light)
	_add_box(g, Vector3(0.05, 0.001, 0.008), Vector3(0, 0.031, 0.014), _mats.red)
	_add_box(g, Vector3(0.006, 0.002, 0.05), Vector3(0.045, 0.029, 0), _mats.ink)


func _bird(g: Node3D, variant: int) -> void:
	var wood: StandardMaterial3D = _mats.wood_dark if variant == 3 else _mats.wood
	_add_sphere(g, 0.07, Vector3(0, 0.075, 0), wood, Vector3(1.0, 0.8, 0.85))
	_add_sphere(g, 0.036, Vector3(0.072, 0.115, 0), wood, Vector3(1.0, 0.95, 0.95))
	_add_cyl(g, 0.011, 0.032, Vector3(0.112, 0.112, 0), _mats.wood_dark, Vector3(0, 0, -PI / 2.0), 0.0)
	_add_sphere(g, 0.007, Vector3(0.084, 0.126, 0.027), _mats.black)
	_add_box(g, Vector3(0.06, 0.012, 0.03), Vector3(-0.006, 0.082, 0.057), wood, Vector3(0.12, 0.0, 0.0))
	if variant != 2:
		_add_box(g, Vector3(0.06, 0.012, 0.03), Vector3(-0.006, 0.082, -0.057), wood, Vector3(-0.12, 0.0, 0.0))
	_add_box(g, Vector3(0.052, 0.012, 0.03), Vector3(-0.078, 0.064, 0), wood, Vector3(0.0, 0.0, 0.35))
	_add_cyl(g, 0.005, 0.05, Vector3(-0.008, 0.025, 0.022), _mats.wood_dark)
	_add_cyl(g, 0.005, 0.05, Vector3(-0.008, 0.025, -0.022), _mats.wood_dark)
	if variant == 3:
		g.rotation.y = 0.32
		g.scale = Vector3(1.18, 0.9, 1.1)


func _syringe(g: Node3D) -> void:
	_add_box(g, Vector3(0.34, 0.02, 0.24), Vector3(0, 0.01, 0), _mats.metal)
	_add_box(g, Vector3(0.34, 0.04, 0.012), Vector3(0, 0.03, -0.114), _mats.metal)
	_add_box(g, Vector3(0.34, 0.04, 0.012), Vector3(0, 0.03, 0.114), _mats.metal)
	_add_box(g, Vector3(0.012, 0.04, 0.24), Vector3(-0.164, 0.03, 0), _mats.metal)
	_add_box(g, Vector3(0.012, 0.04, 0.24), Vector3(0.164, 0.03, 0), _mats.metal)
	for x in [-0.09, 0.0, 0.09]:
		_add_cyl(g, 0.012, 0.11, Vector3(x, 0.047, 0.02), _mats.glass, Vector3(0, 0, PI / 2.0))
		_add_cyl(g, 0.003, 0.04, Vector3(x + 0.072, 0.047, 0.02), _mats.metal, Vector3(0, 0, PI / 2.0))
		_add_cyl(g, 0.007, 0.022, Vector3(x - 0.062, 0.047, 0.02), _mats.metal, Vector3(0, 0, PI / 2.0))
		_add_box(g, Vector3(0.006, 0.016, 0.016), Vector3(x - 0.025, 0.052, 0.02), _mats.red)
	_add_box(g, Vector3(0.13, 0.036, 0.075), Vector3(0.09, 0.04, 0.075), _mats.cream)
	_add_box(g, Vector3(0.032, 0.004, 0.052), Vector3(0.09, 0.06, 0.06), _mats.red)
	_add_box(g, Vector3(0.07, 0.001, 0.008), Vector3(0.09, 0.061, 0.09), _mats.ink)


func _paper(g: Node3D, kind: String) -> void:
	var size := Vector3(0.3, 0.004, 0.22)
	var mat: StandardMaterial3D = _mats.paper
	if kind == "recipe":
		size = Vector3(0.16, 0.004, 0.11)
		mat = _mats.paper_light
	elif kind == "letter":
		size = Vector3(0.18, 0.004, 0.12)
		mat = _mats.paper_light
	_add_box(g, size, Vector3(0, 0.002, 0), mat)
	var lines := 3
	for i in lines:
		_add_box(g, Vector3(size.x * 0.58, 0.001, 0.007),
			Vector3(0, 0.005, -size.z * 0.28 + float(i) * size.z * 0.23), _mats.ink)
	if kind == "letter":
		_add_box(g, Vector3(0.026, 0.002, 0.026), Vector3(size.x * 0.3, 0.006, size.z * 0.28), _mats.red)
	elif kind == "newspaper":
		_add_box(g, Vector3(size.x * 0.7, 0.001, 0.014), Vector3(0, 0.005, -size.z * 0.36), _mats.ink)


func _chart(g: Node3D) -> void:
	_add_box(g, Vector3(0.32, 0.4, 0.012), Vector3(0, 0.2, 0), _mats.paper_light)
	_add_box(g, Vector3(0.34, 0.014, 0.014), Vector3(0, 0.4, 0), _mats.wood_dark)
	_add_box(g, Vector3(0.34, 0.014, 0.014), Vector3(0, 0.01, 0), _mats.wood_dark)
	for i in 5:
		_add_box(g, Vector3(0.22, 0.002, 0.008),
			Vector3(0.0, 0.33 - float(i) * 0.06, 0.009), _mats.ink)
	_add_box(g, Vector3(0.07, 0.006, 0.009), Vector3(-0.08, 0.38, 0.009), _mats.red)


func _marks(g: Node3D) -> void:
	for i in 4:
		var w := 0.056 + float(i) * 0.012
		_add_box(g, Vector3(w, 0.006, 0.002), Vector3(0.028, float(i) * 0.09, 0.004), _mats.ink)


func _tools(g: Node3D) -> void:
	_add_box(g, Vector3(0.12, 0.026, 0.08), Vector3(0, 0.013, 0), _mats.wood)
	_add_box(g, Vector3(0.1, 0.006, 0.018), Vector3(0.035, 0.032, 0.014), _mats.metal)
	_add_box(g, Vector3(0.042, 0.013, 0.02), Vector3(-0.036, 0.032, 0.014), _mats.wood_dark)
	_add_cyl(g, 0.007, 0.075, Vector3(0.04, 0.04, -0.024), _mats.metal, Vector3(0, 0, PI / 2.0))
	_add_box(g, Vector3(0.026, 0.02, 0.02), Vector3(-0.06, 0.042, -0.024), _mats.wood_dark)


func _dress_bath_shelf(scene: Node) -> void:
	# Siringa kutusu ve gunluk04'un uzerinde durdugu bagimsiz servis rafi.
	var g := Node3D.new()
	g.name = "StoryPropBathShelf"
	scene.add_child(g)
	g.position = Vector3(-51.13, 102.84, -47.72)
	_add_box(g, Vector3(0.62, 0.03, 0.3), Vector3.ZERO, _mats.wood_dark)
	_add_box(g, Vector3(0.035, 0.03, 0.26), Vector3(0, -0.025, -0.12), _mats.metal)


func _dress_teapot(scene: Node, pot: Node3D) -> void:
	if scene.has_node("StoryPropTeapot"):
		return
	pot.visible = false
	var g := Node3D.new()
	g.name = "StoryPropTeapot"
	scene.add_child(g)
	g.global_position = pot.global_position
	_add_sphere(g, 0.11, Vector3(0, 0.115, 0), _mats.copper, Vector3(1.0, 0.8, 1.0))
	_add_cyl(g, 0.075, 0.02, Vector3(0, 0.01, 0), _mats.copper_dark)
	_add_cyl(g, 0.04, 0.032, Vector3(0, 0.205, 0), _mats.copper)
	_add_sphere(g, 0.055, Vector3(0, 0.232, 0), _mats.copper, Vector3(1.0, 0.45, 1.0))
	_add_sphere(g, 0.018, Vector3(0, 0.262, 0), _mats.copper_dark)
	_add_cyl(g, 0.014, 0.15, Vector3(0.125, 0.145, 0), _mats.copper, Vector3(0, 0, -PI / 3.0), 0.007)
	var handle := _add_torus(g, 0.055, 0.078, Vector3(-0.12, 0.155, 0), _mats.copper)
	handle.rotation = Vector3(PI / 2.0, 0, 0)


func _init_materials() -> void:
	if not _mats.is_empty():
		return
	_mats = {
		"paper": _mat(Color(0.76, 0.69, 0.55), 0.92, 0.0),
		"paper_light": _mat(Color(0.89, 0.84, 0.7), 0.88, 0.0),
		"ink": _mat(Color(0.07, 0.06, 0.05), 0.95, 0.0),
		"leather": _mat(Color(0.23, 0.13, 0.08), 0.8, 0.0),
		"wood": _mat(Color(0.42, 0.27, 0.14), 0.82, 0.0),
		"wood_dark": _mat(Color(0.22, 0.13, 0.075), 0.86, 0.0),
		"metal": _mat(Color(0.55, 0.57, 0.58), 0.34, 0.75),
		"black": _mat(Color(0.055, 0.055, 0.06), 0.62, 0.1),
		"cream": _mat(Color(0.88, 0.86, 0.78), 0.7, 0.0),
		"red": _mat(Color(0.5, 0.07, 0.055), 0.7, 0.0),
		"glass": _mat(Color(0.82, 0.9, 0.86), 0.22, 0.05),
		"copper": _mat(Color(0.63, 0.34, 0.17), 0.28, 0.8),
		"copper_dark": _mat(Color(0.34, 0.17, 0.09), 0.4, 0.7),
	}


func _mat(color: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	return m


func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material,
		rot := Vector3.ZERO, top_radius := -1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.height = height
	mesh.radial_segments = 12
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _add_sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material,
		scale := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.scale = scale
	parent.add_child(mi)
	return mi


func _add_torus(parent: Node3D, inner: float, outer: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 16
	mesh.ring_segments = 8
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi
