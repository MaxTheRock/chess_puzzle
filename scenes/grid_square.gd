extends Control

@onready var id_label = $PanelContainer/Label
var place = 0
var id = ""
var colour = "light"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func assign_place(place_name):
	place = place_name
	if place % 8 == 0:
		var num_for_id = place / 8
		id = "8" + str(num_for_id)
	elif place % 8 == 7:
		var num_for_id = place / 8 + 1
		id = "7" + str(num_for_id)
	elif place % 8 == 6:
		var num_for_id = place / 8 + 1
		id = "6" + str(num_for_id)
	elif place % 8 == 5:
		var num_for_id = place / 8 + 1
		id = "5" + str(num_for_id)
	elif place % 8 == 4:
		var num_for_id = place / 8 + 1
		id = "4" + str(num_for_id)
	elif place % 8 == 3:
		var num_for_id = place / 8 + 1
		id = "3" + str(num_for_id)
	elif place % 8 == 2:
		var num_for_id = place / 8 + 1
		id = "2" + str(num_for_id)
	elif place % 8 == 1:
		var num_for_id = place / 8 + 1
		id = "1" + str(num_for_id)
	else:
		id = str(place)
	
	var style := StyleBoxFlat.new()
	if (int(id[0]) % 2 == 1) and (int(id[1]) % 2 == 0):
		colour = "dark"
		style.bg_color = Color("454444ff")
	elif (int(id[0]) % 2 == 0) and (int(id[1]) % 2 == 1):
		colour = "dark"
		style.bg_color = Color("454444ff")
	else:
		style.bg_color = Color("acababff")
		
	#id_label.text = id
	$PanelContainer.add_theme_stylebox_override("panel", style)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
