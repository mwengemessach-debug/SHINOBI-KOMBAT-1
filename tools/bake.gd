extends SceneTree
func _initialize():
	var noise=FastNoiseLite.new()
	noise.seed=494
	noise.frequency=0.045
	noise.fractal_octaves=5
	var img=noise.get_image(256,64)
	var span=Terrain3DUtil.get_min_max(img)
	var grid=VoxelBuffer.new()
	grid.create(256,64,3)
	var vertices=PackedVector3Array()
	for z in 3:
		for x in 256:
			var h=roundi(remap(img.get_pixel(x,z*20).r,span.x,span.y,6,62))
			for y in h:grid.set_voxel(1,x,y,z)
	grid.compress_uniform_channels()
	for z in 3:
		for x in 256:
			var y=63
			while y>0 and grid.get_voxel(x,y,z)==0:y-=1
			vertices.append(Vector3((x-128)*24,y*12-285-z*90,-4200+z*910))
	var mesh=ArrayMesh.new()
	for z in 3:
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for x in 255:
			var a=vertices[z*256+x]
			var b=vertices[z*256+x+1]
			var c=Vector3(a.x,-990,a.z+410)
			var d=Vector3(b.x,-990,b.z+410)
			for p in [a,b,c,c,b,d]:st.add_vertex(p)
		st.generate_normals()
		st.index()
		st.optimize_indices_for_cache()
		var mat=StandardMaterial3D.new()
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.albedo_color=Color(['c46558','733751','392442'][z])
		st.set_material(mat)
		st.commit(mesh)
	var result=ResourceSaver.save(mesh,'res://ridge.res')
	print('BAKED RIDGE ',span,' surfaces ',mesh.get_surface_count())
	quit(result)
