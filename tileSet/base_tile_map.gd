extends TileMapLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for cell in get_used_cells():
		var data = get_cell_tile_data(cell)
		if data:
			var label = data.get_custom_data("tile_label")
			if label:
				print(cell, " : ", label)
	pass # Replace with function body.
