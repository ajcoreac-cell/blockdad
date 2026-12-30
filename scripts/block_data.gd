class_name BlockData

enum Type {
	AIR = 0,
	GRASS = 1,
	DIRT = 2,
	STONE = 3,
	DEEPSLATE = 4,
	BEDROCK = 5,
	COAL_ORE = 6,
	IRON_ORE = 7,
	GOLD_ORE = 8,
	DIAMOND_ORE = 9,
	WOOD = 10,
	PLANKS = 11,
	LEAVES = 12,
	WATER = 13,
	COBBLE = 14,
	SAND = 15,
}

static func get_color(block_id: int) -> Color:
	match block_id:
		Type.GRASS: return Color(0.36, 0.62, 0.24)
		Type.DIRT: return Color(0.53, 0.38, 0.26)
		Type.STONE: return Color(0.50, 0.50, 0.50)
		Type.DEEPSLATE: return Color(0.26, 0.26, 0.29)
		Type.BEDROCK: return Color(0.14, 0.14, 0.14)
		Type.COAL_ORE: return Color(0.18, 0.18, 0.18)
		Type.IRON_ORE: return Color(0.78, 0.65, 0.54)
		Type.GOLD_ORE: return Color(0.96, 0.78, 0.10)
		Type.DIAMOND_ORE: return Color(0.17, 0.85, 0.85)
		Type.WOOD: return Color(0.42, 0.31, 0.20)
		Type.PLANKS: return Color(0.72, 0.58, 0.37)
		Type.LEAVES: return Color(0.22, 0.49, 0.15)
		Type.WATER: return Color(0.17, 0.42, 0.69, 0.75)
		Type.COBBLE: return Color(0.42, 0.42, 0.42)
		Type.SAND: return Color(0.87, 0.82, 0.61)
		_: return Color(1.0, 1.0, 1.0)

static func is_solid(block_id: int) -> bool:
	return block_id != Type.AIR and block_id != Type.WATER
