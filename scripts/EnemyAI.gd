extends RefCounted


static func choose(distance):
	return (2 if distance > 0 else 1) if abs(distance) > 128 else [4, 5, 5, 6, 7].pick_random()


static var limits = Vector2(50, 1230)
static var baked = false


static func walk(x, face, dt):
	if not baked:
		baked = true
		var nav = NavigationMesh.new()
		var source = NavigationMeshSourceGeometryData3D.new()
		source.add_faces(
			PackedVector3Array(
				[
					Vector3(-6, 0, -1),
					Vector3(6, 0, -1),
					Vector3(-6, 0, 1),
					Vector3(-6, 0, 1),
					Vector3(6, 0, -1),
					Vector3(6, 0, 1)
				]
			),
			Transform3D.IDENTITY
		)
		nav.cell_size = 0.1
		nav.cell_height = 0.1
		nav.agent_height = 1.8
		nav.agent_radius = 0.25
		nav.agent_max_climb = 0.2
		NavigationServer3D.bake_from_source_geometry_data(nav, source)
		var vertices = nav.get_vertices()
		if vertices.size() > 0:
			limits = Vector2(640, 640)
			for vertex in vertices:
				limits.x = minf(limits.x, 640 + vertex.x * 100)
				limits.y = maxf(limits.y, 640 + vertex.x * 100)
		print("Arena navigation vertices ", vertices.size(), " limits ", limits)
	return clampf(x + face * dt * 215, limits.x, limits.y)
