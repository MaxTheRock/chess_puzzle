extends Control

@onready var id_label = $PanelContainer/Label
@onready var sprite = $PanelContainer/piece
@onready var legal_sprite = $PanelContainer/legal_pointer
var place = 0
var id = ""
var colour = "light"
var piece = "none"
var piece_colour = "light"
var selected = false
var legal_moves = []
var first_move = true
var direction = 1
var en_passant = [false, "left"]

signal square_pressed(square)
signal legal_move_change(new_moves)
signal deselect_all
signal check_legal

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	legal_ui("none")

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
	
	if str(id)[1] == "7":
		piece = "pawn"
	elif str(id) == "58":
		piece = "king"
	else:
		piece = "none"
	
	if str(id)[1] == "2":
		piece = "pawn"
		piece_colour = "dark"
	elif str(id) == "51":
		piece = "king"
		piece_colour = "dark"
	
	if piece_colour == "dark" and piece != "none":
		sprite.play("dark_" + piece)
	else:
		sprite.play(piece)
	# comment this when not testing
	#id_label.text = id
	$PanelContainer.add_theme_stylebox_override("panel", style)

func show_legal_moves():
	if piece_colour == "dark":
		direction = -1
	else:
		direction = 1
	if piece == "pawn":
		if first_move:
			legal_moves.append(int(id)-(2*direction))
			legal_moves.append(int(id)-(1*direction))
		else:
			legal_moves.append(int(id)-(1*direction))
	elif piece == "king":
		legal_moves.append(int(id)+10)
		legal_moves.append(int(id)-10)
		legal_moves.append(int(id)-11)
		legal_moves.append(int(id)-1)
		legal_moves.append(int(id)+9)
		legal_moves.append(int(id)+11)
		legal_moves.append(int(id)+1)
		legal_moves.append(int(id)-9)
	else:
		deselect_all.emit()
	
	if piece == "pawn" or piece == "king":
		legal_move_change.emit(self)
	
	check_legal.emit()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_button_pressed() -> void:
	legal_moves = []
	selected = true
	square_pressed.emit(self)
	show_legal_moves()
	var style := StyleBoxFlat.new()
	if colour == "light":
		style.bg_color = Color("b1af76ff")
	else:
		style.bg_color = Color("494621ff")
	
	$PanelContainer.add_theme_stylebox_override("panel", style)

func deselect():
	selected = false
	var style := StyleBoxFlat.new()
	if colour == "light":
		style.bg_color = Color("acababff")
	else:
		style.bg_color = Color("454444ff")
	
	$PanelContainer.add_theme_stylebox_override("panel", style)

func legal_ui(type):
	legal_sprite.play(type)

func change_piece(new, new_colour = "light"):
	piece = new
	piece_colour = new_colour
	if piece_colour == "dark" and piece != "none":
		sprite.play("dark_" + piece)
	else:
		direction = 1
		sprite.play(piece)

func get_threats():
	var here = int(id)
	var dir = -1 if piece_colour == "dark" else 1
	if piece == "pawn":
		return [here - 10 - dir, here + 10 - dir]
	if piece == "king":
		return [here - 11, here - 10, here - 9, here - 1, here + 1, here + 9, here + 10, here + 11]
	return []
