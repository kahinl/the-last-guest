extends SceneTree
## Diagnostik: bir sahneyi yukler, kameraya en yakin / kamerayi icine alan
## MeshInstance3D'leri ve global AABB'lerini yazar.
##   godot --path . --script res://tools/aabb_probe.gd -- <scene> [x y z]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 1:
		print("usage: -- <scene> [x y z]")
		quit(2)
		return
	var sc: Node = (load(args[0]) as PackedScene).instantiate()
	root.add_child(sc)
	for i in 3:
		await process_frame
	var pt := Vector3(0, 1.6, 0)
	if args.size() >= 4:
		pt = Vector3(float(args[1]), float(args[2]), float(args[3]))
	var hits: Array = []
	var stack: Array[Node] = [sc]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and n.mesh != null:
			var mi := n as MeshInstance3D
			var bb := mi.global_transform * mi.get_aabb()
			var d := bb.get_center().distance_to(pt)
			var inside := bb.has_point(pt)
			hits.append([inside, d, bb.size.length(), mi.mesh.resource_path + " @ " + str(mi.get_parent().name), bb])
		for c in n.get_children():
			stack.append(c)
	hits.sort_custom(func(a, b): return a[1] < b[1])
	print("AABB pt=", pt)
	for h in hits.slice(0, 40):
		print("%s d=%.2f size=%.1f %s bb=%s" % ["INSIDE" if h[0] else "      ", h[1], h[2], h[3], h[4]])
	quit(0)
