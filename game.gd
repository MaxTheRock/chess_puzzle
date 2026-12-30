extends Control

const grid_square = preload("res://scenes/grid_square.tscn")

@onready var grid_container = $GridContainer

var current_selected = [0, "none", [], "light"]
var last_selected = [0, "none", [], "light"]

# [from, to, piece, colour]
var current_move = [0, 0, "none", "light"]
var last_move = [0, 0, "none", "light"]

var white_captured_points = 0
var black_captured_points = 0

func _ready() -> void:
	for i in range(64):
		var square = grid_square.instantiate()
		grid_container.add_child(square)
		square.legal_move_change.connect(apply_legal_move_ui)
		square.deselect_all.connect(deselect_all_squares)
		square.check_legal.connect(legal_checker)
		square.square_pressed.connect(update_selection)
		square.assign_place(i+1)


func _process(delta: float) -> void:
	pass

func apply_legal_move_ui(object):
	if object.piece == "pawn":
		for square in grid_container.get_children():
			if int(square.id) == int(object.id) - object.direction and square.piece != "none":
				object.legal_moves.erase(int(object.id) - 2 * object.direction)
	for square in grid_container.get_children():
		for move in object.legal_moves.duplicate():
			if int(square.id) == int(move) and square.piece != "none":
				object.legal_moves.erase(move)
		
		# capturing move
		if object.piece == "pawn" and square.piece != "none" and square.piece_colour != object.piece_colour:
			var id = int(object.id)
			var captures = [id - 11, id + 9]  # white
			if object.piece_colour == "dark":
				captures = [id + 11, id - 9]  # black
			if int(square.id) in captures:
				object.legal_moves.append(int(square.id))
			# en passant black
			if int(square.id) == (id - 10) and current_move[0]-2 == current_move[1] and object.piece_colour == "dark" and current_move[1] == int(square.id) and current_move[2] == "pawn":
				object.legal_moves.append(int(object.id)-9)
				object.en_passant = [true, "left"]
			if int(square.id) == (id + 10) and current_move[0]-2 == current_move[1] and object.piece_colour == "dark" and current_move[1] == int(square.id) and current_move[2] == "pawn":
				object.legal_moves.append(int(object.id)+11)
				object.en_passant = [true, "right"]
			# white (theres probs an easier way but im not that skilled for it)
			if int(square.id) == (id + 10) and current_move[0]+2 == current_move[1] and object.piece_colour == "light" and current_move[1] == int(square.id) and current_move[2] == "pawn":
				object.legal_moves.append(int(object.id)+9)
				object.en_passant = [true, "right"]
			if int(square.id) == (id - 10) and current_move[0]+2 == current_move[1] and object.piece_colour == "light" and current_move[1] == int(square.id) and current_move[2] == "pawn":
				object.legal_moves.append(int(object.id)-11)
				object.en_passant = [true, "left"]
	for square in grid_container.get_children():
		if int(square.id) in object.legal_moves:
			square.legal_ui("legal_move")
		else:
			square.legal_ui("none")
		if int(square.id) != int(object.id):
			square.deselect()
			
func deselect_all_squares():
	for square in grid_container.get_children():
		square.deselect()
		square.legal_ui("none")
		square.legal_moves = []

func legal_checker():
	if current_selected[0] in last_selected[2]:
		# legal
		last_move = current_move
		current_move = [last_selected[0], current_selected[0], last_selected[1], last_selected[3]]
		
		for square in grid_container.get_children():
			if int(square.id) == current_selected[0]:
				square.change_piece(last_selected[1], last_selected[3])
				square.first_move = false
			if int(square.id) == last_selected[0]:
				square.change_piece("none")
			if square.en_passant[0] and int(square.id) == last_selected[0] and current_selected[1] == "none" and abs(current_selected[0] - last_selected[0]) >= 9:
				for square2 in grid_container.get_children():
					if square.en_passant[1] == "right" and int(square.id) + 10 == int(square2.id) or square.en_passant[1] == "left" and int(square.id) - 10 == int(square2.id):
						square2.change_piece("none")
				
				square.en_passant = [false, "left"]
		deselect_all_squares()

func update_selection(square):
	last_selected = current_selected
	current_selected = [int(square.id), square.piece, square.legal_moves, square.piece_colour]
