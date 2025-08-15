extends TileMapLayer

@export var sibling_layers : Array[TileMapLayer]

#func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
#	if coords in props_layer.get_used_cells_by_id(0):
#		return true
#	#if coords in foliage_layer.get_used_cells_by_id(0): # collision layer has no effect
#	#	return true										# will always disable navigation
#	return false

#func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData) -> void:
#	if coords in props_layer.get_used_cells_by_id(0):
#		tile_data.set_navigation_polygon(0, null)
#	#if coords in foliage_layer.get_used_cells_by_id(0):
#	#	tile_data.set_navigation_polygon(0, null)

func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return _is_used_by_sibling(coords)

func _is_used_by_sibling(coords: Vector2i) -> bool:
	for sib in sibling_layers:
		if coords in sib.get_used_cells():
				var is_obstacle = sib.get_cell_tile_data(coords).get_custom_data("is_obstacle")
				if is_obstacle:
					return true
	return false

func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData) -> void:
	if _is_used_by_sibling(coords):
		tile_data.set_navigation_polygon(0, null)
