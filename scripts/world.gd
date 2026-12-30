class_name World
extends Node3D

@export var render_distance: int = 2 # 5x5 chunks = 80x80 bloques activos alrededor del jugador
var chunks: Dictionary = {}

var surface_noise: FastNoiseLite
var cave_noise: FastNoiseLite
var ore_noise: FastNoiseLite

func _ready() -> void:
	_setup_noise()
	update_chunks(Vector3.ZERO)

func _setup_noise() -> void:
	surface_noise = FastNoiseLite.new()
	surface_noise.seed = 12345
	surface_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	surface_noise.frequency = 0.02

	cave_noise = FastNoiseLite.new()
	cave_noise.seed = 67890
	cave_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	cave_noise.frequency = 0.05

	ore_noise = FastNoiseLite.new()
	ore_noise.seed = 54321
	ore_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	ore_noise.frequency = 0.12

func world_to_chunk(pos: Vector3) -> Vector2i:
	return Vector2i(
		int(floor(pos.x / float(Chunk.SIZE_X))),
		int(floor(pos.z / float(Chunk.SIZE_Z)))
	)

func update_chunks(player_pos: Vector3) -> void:
	var center: Vector2i = world_to_chunk(player_pos)

	for dx in range(-render_distance, render_distance + 1):
		for dz in range(-render_distance, render_distance + 1):
			var c_pos := Vector2i(center.x + dx, center.y + dz)
			if not chunks.has(c_pos):
				_create_chunk(c_pos)

func _create_chunk(c_pos: Vector2i) -> void:
	var chunk := Chunk.new(c_pos)
	add_child(chunk)
	chunk.generate(surface_noise, cave_noise, ore_noise)
	chunk.build_mesh()
	chunks[c_pos] = chunk
