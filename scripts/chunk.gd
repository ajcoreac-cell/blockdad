class_name Chunk
extends StaticBody3D

const SIZE_X: int = 16
const SIZE_Z: int = 16
const MIN_Y: int = -64
const MAX_Y: int = 48
const HEIGHT: int = MAX_Y - MIN_Y + 1 # 113 bloques de altura total

var chunk_pos: Vector2i
var blocks: PackedByteArray
var mesh_instance: MeshInstance3D

# Definición de las 6 caras de un cubo (orden horario para normales correctas)
const FACES = [
	# +Y (Arriba)
	{ "dir": Vector3i(0, 1, 0), "verts": [Vector3(0,1,0), Vector3(1,1,0), Vector3(1,1,1), Vector3(0,1,1)] },
	# -Y (Abajo)
	{ "dir": Vector3i(0, -1, 0), "verts": [Vector3(0,0,1), Vector3(1,0,1), Vector3(1,0,0), Vector3(0,0,0)] },
	# +X (Derecha)
	{ "dir": Vector3i(1, 0, 0), "verts": [Vector3(1,0,0), Vector3(1,0,1), Vector3(1,1,1), Vector3(1,1,0)] },
	# -X (Izquierda)
	{ "dir": Vector3i(-1, 0, 0), "verts": [Vector3(0,0,1), Vector3(0,0,0), Vector3(0,1,0), Vector3(0,1,1)] },
	# +Z (Frente)
	{ "dir": Vector3i(0, 0, 1), "verts": [Vector3(1,0,1), Vector3(0,0,1), Vector3(0,1,1), Vector3(1,1,1)] },
	# -Z (Atrás)
	{ "dir": Vector3i(0, 0, -1), "verts": [Vector3(0,0,0), Vector3(1,0,0), Vector3(1,1,0), Vector3(1,1,0) * Vector3(1,1,1) + Vector3(0,0,0)] },
]

func _init(c_pos: Vector2i) -> void:
	chunk_pos = c_pos
	position = Vector3(chunk_pos.x * SIZE_X, 0, chunk_pos.y * SIZE_Z)
	blocks.resize(SIZE_X * HEIGHT * SIZE_Z)
	blocks.fill(BlockData.Type.AIR)

func _idx(x: int, y: int, z: int) -> int:
	return (y - MIN_Y) * SIZE_X * SIZE_Z + z * SIZE_X + x

func get_block(x: int, y: int, z: int) -> int:
	if x < 0 or x >= SIZE_X or z < 0 or z >= SIZE_Z or y < MIN_Y or y > MAX_Y:
		return BlockData.Type.AIR
	return blocks[_idx(x, y, z)]

func set_block(x: int, y: int, z: int, block_id: int) -> void:
	if x < 0 or x >= SIZE_X or z < 0 or z >= SIZE_Z or y < MIN_Y or y > MAX_Y:
		return
	blocks[_idx(x, y, z)] = block_id

func generate(surface_noise: FastNoiseLite, cave_noise: FastNoiseLite, ore_noise: FastNoiseLite) -> void:
	var wx_base: int = chunk_pos.x * SIZE_X
	var wz_base: int = chunk_pos.y * SIZE_Z

	for x in range(SIZE_X):
		for z in range(SIZE_Z):
			var wx: int = wx_base + x
			var wz: int = wz_base + z

			# Superficie alrededor de Y = 8 a Y = 22
			var n: float = surface_noise.get_noise_2d(wx, wz)
			var top_y: int = clampi(int(round(12.0 + n * 10.0)), 4, 30)

			# Bedrock indestructible en Y = -64
			set_block(x, MIN_Y, z, BlockData.Type.BEDROCK)

			for y in range(MIN_Y + 1, top_y + 1):
				# Cuevas 3D por debajo de top_y - 3
				if y < top_y - 3 and y > MIN_Y + 2:
					var c_val: float = cave_noise.get_noise_3d(wx, y, wz)
					if c_val > 0.48:
						continue

				if y == top_y:
					set_block(x, y, z, BlockData.Type.GRASS)
				elif y >= top_y - 3:
					set_block(x, y, z, BlockData.Type.DIRT)
				else:
					# Piedra arriba de Y = 0, pizarra profunda (deepslate) abajo
					var base_rock: int = BlockData.Type.STONE if y >= 0 else BlockData.Type.DEEPSLATE
					var ore_val: float = ore_noise.get_noise_3d(wx, y, wz)

					if y <= -20 and ore_val > 0.72:
						set_block(x, y, z, BlockData.Type.DIAMOND_ORE)
					elif y <= 5 and ore_val > 0.65:
						set_block(x, y, z, BlockData.Type.GOLD_ORE)
					elif ore_val > 0.58:
						set_block(x, y, z, BlockData.Type.IRON_ORE)
					elif y >= -15 and ore_val < -0.56:
						set_block(x, y, z, BlockData.Type.COAL_ORE)
					else:
						set_block(x, y, z, base_rock)

func build_mesh() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.9
	st.set_material(mat)

	var f_dirs: Array = [
		Vector3i(0, 1, 0),  # +Y
		Vector3i(0, -1, 0), # -Y
		Vector3i(1, 0, 0),  # +X
		Vector3i(-1, 0, 0), # -X
		Vector3i(0, 0, 1),  # +Z
		Vector3i(0, 0, -1), # -Z
	]

	var f_verts: Array = [
		[Vector3(0,1,0), Vector3(1,1,0), Vector3(1,1,1), Vector3(0,1,1)],
		[Vector3(0,0,1), Vector3(1,0,1), Vector3(1,0,0), Vector3(0,0,0)],
		[Vector3(1,0,0), Vector3(1,0,1), Vector3(1,1,1), Vector3(1,1,0)],
		[Vector3(0,0,1), Vector3(0,0,0), Vector3(0,1,0), Vector3(0,1,1)],
		[Vector3(1,0,1), Vector3(0,0,1), Vector3(0,1,1), Vector3(1,1,1)],
		[Vector3(0,0,0), Vector3(1,0,0), Vector3(1,1,0), Vector3(0,1,0)],
	]

	for y in range(MIN_Y, MAX_Y + 1):
		for z in range(SIZE_Z):
			for x in range(SIZE_X):
				var b_id: int = get_block(x, y, z)
				if b_id == BlockData.Type.AIR:
					continue

				var base_color: Color = BlockData.get_color(b_id)
				var offset := Vector3(x, y, z)

				for f in range(6):
					var d: Vector3i = f_dirs[f]
					var neighbor: int = get_block(x + d.x, y + d.y, z + d.z)
					if neighbor != BlockData.Type.AIR:
						continue

					# Sombreado direccional suave por cara (da profundidad instantánea)
					var shade: float = 1.0
					if f == 1: shade = 0.55
					elif f == 2 or f == 3: shade = 0.80
					elif f == 4 or f == 5: shade = 0.88

					st.set_color(base_color * shade)
					var v: Array = f_verts[f]
					st.add_vertex(offset + v[0])
					st.add_vertex(offset + v[1])
					st.add_vertex(offset + v[2])
					st.add_vertex(offset + v[0])
					st.add_vertex(offset + v[2])
					st.add_vertex(offset + v[3])

	st.generate_normals()
	var arr_mesh: ArrayMesh = st.commit()

	if mesh_instance == null:
		mesh_instance = MeshInstance3D.new()
		add_child(mesh_instance)
	mesh_instance.mesh = arr_mesh

	# Limpiar colisión anterior si existe y crear la nueva
	for child in get_children():
		if child is CollisionShape3D:
			child.queue_free()

	if arr_mesh.get_surface_count() > 0:
		var shape_owner := CollisionShape3D.new()
		shape_owner.shape = arr_mesh.create_trimesh_shape()
		add_child(shape_owner)
