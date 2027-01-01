extends Control

const grid_square = preload("res://scenes/grid_square.tscn")

@onready var grid_container = $GridContainer
@onready var winner_label = $PanelContainer/VBoxContainer/win_name

var current_selected = [0, "none", [], "light"]
var last_selected = [0, "none", [], "light"]

# [from, to, piece, colour]
var current_move = [0, 0, "none", "light"]
var last_move = [0, 0, "none", "light"]

var turn = "light"
var check = "none"

var winner = "none"

var light_control = []
var dark_control = []

var white_captured_points = 0
var black_captured_points = 0

var debug = false

func _ready() -> void:
	for i in range(64):
		var square = grid_square.instantiate()
		grid_container.add_child(square)
		square.legal_move_change.connect(apply_legal_move_ui)
		square.deselect_all.connect(deselect_all_squares)
		square.check_legal.connect(legal_checker)
		square.square_pressed.connect(update_selection)
		square.assign_place(i+1)
	update_attackers_defenders()


func _process(delta: float) -> void:
	if current_move[2] != "none" and current_move[3] == "light":
		turn = "dark"
		ai_move()
	elif current_move[2] != "none" and current_move[3] == "dark":
		turn = "light"

func apply_legal_move_ui(object):
	if object.piece == "pawn":
		var one_ahead = int(object.id) - object.direction
		var two_ahead = int(object.id) - 2 * object.direction
		for square in grid_container.get_children():
			if square.piece == "none":
				continue
			if int(square.id) == one_ahead:
				object.legal_moves.erase(one_ahead)
				object.legal_moves.erase(two_ahead)
			elif int(square.id) == two_ahead:
				object.legal_moves.erase(two_ahead)
	elif object.piece == "king" and object.piece_colour == "light":
		for move in object.legal_moves.duplicate():
			if move in dark_control:
				object.legal_moves.erase(move)
	elif object.piece == "king" and object.piece_colour == "dark":
		for move in object.legal_moves.duplicate():
			if move in light_control:
				object.legal_moves.erase(move)
	for square in grid_container.get_children():
		for move in object.legal_moves.duplicate():
			if int(square.id) == int(move) and square.piece != "none" and object.piece == "pawn" and square.piece_colour == object.piece_colour:
				object.legal_moves.erase(move)
			elif int(square.id) == int(move) and square.piece != "none" and object.piece == "king" and square.piece_colour == object.piece_colour:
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
	if object.piece_colour != turn:
		object.legal_moves.clear()
	var old_current = current_selected
	var old_last = last_selected
	for move in object.legal_moves.duplicate():
		var target_piece = "none"
		for square in grid_container.get_children():
			if int(square.id) == move:
				target_piece = square.piece
		
		last_selected = [int(object.id), object.piece, object.legal_moves, object.piece_colour]
		current_selected = [move, target_piece, [], object.piece_colour]
		if not legal_checker("test"):
			object.legal_moves.erase(move)
	current_selected = old_current
	last_selected = old_last

	for square in grid_container.get_children():
		if int(square.id) in object.legal_moves:
			square.legal_ui("legal_move")
		else:
			square.legal_ui("none")
		if square.piece != "none" and int(square.id) in object.legal_moves:
			square.legal_ui("legal_capture")
		if int(square.id) != int(object.id):
			square.deselect()
	
			
func deselect_all_squares():
	for square in grid_container.get_children():
		square.deselect()
		square.legal_ui("none")
		square.legal_moves = []

func legal_checker(type="normal"):
	if current_selected[0] in last_selected[2] and last_selected[3] == turn and type == "normal" and legal_checker("test"):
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
		update_attackers_defenders()
		deselect_all_squares()
		
	elif current_selected[0] in last_selected[2] and last_selected[3] == turn and type == "test":
		var current_selected_test = current_selected
		var last_selected_test = last_selected
		var test_container = grid_container.get_children()
		
		var saved = []
		for square in test_container:
			saved.append([square.piece, square.piece_colour])
		
		for square in test_container:
			if int(square.id) == current_selected_test[0]:
				square.change_piece(last_selected_test[1], last_selected_test[3])
			if int(square.id) == last_selected_test[0]:
				square.change_piece("none")
			if square.en_passant[0] and int(square.id) == last_selected_test[0] and current_selected_test[1] == "none" and abs(current_selected_test[0] - last_selected_test[0]) >= 9:
				for square2 in grid_container.get_children():
					if square.en_passant[1] == "right" and int(square.id) + 10 == int(square2.id) or square.en_passant[1] == "left" and int(square.id) - 10 == int(square2.id):
						square2.change_piece("none")
		
		var mover = last_selected_test[3]
		var controls = update_attackers_defenders("test", test_container)
		var dark_con = controls[1] if mover == "light" else []
		var light_con = controls[0] if mover == "dark" else []
		var safe = check_check(test_container, dark_con, light_con, true) != mover
		
		for i in test_container.size():
			test_container[i].change_piece(saved[i][0], saved[i][1])
		update_attackers_defenders()
		return safe
func update_selection(square):
	last_selected = current_selected
	current_selected = [int(square.id), square.piece, square.legal_moves, square.piece_colour]

func update_attackers_defenders(type="normal", container=grid_container.get_children()):
	check = "none"
	var squares = {}
	for square in container:
		light_control.clear()
		dark_control.clear()
		squares[int(square.id)] = square

	for square in container:
		for target in square.get_threats():
			if not squares.has(target):
				continue
			if square.piece_colour == "light":
				light_control.append(target)
			else:
				dark_control.append(target)
	if type == "normal":
		check_check(container, dark_control, light_control)
	else:
		return [light_control, dark_control]
	
func check_check(container, dark_con, light_con, test=false): # cooked name ik
	for square in container:
		if square.piece == "king" and square.piece_colour == "light" and int(square.id) in dark_con:
			check = "light"
		elif square.piece == "king" and square.piece_colour == "dark" and int(square.id) in light_con:
			check = "dark"
	if test:
		return check

func ai_move():
	var all_legal = []
	for square in grid_container.get_children():
		if square.piece != "none" and square.piece_colour == "dark":
			square.legal_moves.clear()
			square.show_legal_moves()
			for move in square.legal_moves.duplicate():
				if int(move) >= 11 and int(move) <= 88 and int(move) % 10 >= 1 and int(move) % 10 <= 8:
					all_legal.append(move)
	if len(all_legal) > 0:
		while true:
			var square = grid_container.get_children().pick_random()
			if square.piece == "none" or square.piece_colour == "light":
				continue
			square.legal_moves.clear()
			square.show_legal_moves()
			if len(square.legal_moves) == 0:
				continue
			var move_choice = square.legal_moves.pick_random()
			if not (int(move_choice) >= 11 and int(move_choice) <= 88 and int(move_choice) % 10 >= 1 and int(move_choice) % 10 <= 8):
				continue
			var target_piece = "none"
			for square2 in grid_container.get_children():
				if int(square2.id) == move_choice:
					target_piece = square2.piece
			current_selected = [move_choice, target_piece, [], "dark"]
			last_selected = [int(square.id), square.piece, square.legal_moves, "dark"]
			
			legal_checker()
			turn = "light"
			check_white_lost()
			
			break 
	elif check == "dark":
		winner = "white"
		winner_label.text = winner
	else:
		winner = "stalemate"
		winner_label.text = winner

func check_white_lost():
	var total_moves = 0
	for square in grid_container.get_children():
		if square.piece != "none" and square.piece_colour == "light":
			square.legal_moves.clear()
			square.show_legal_moves()
			total_moves += len(square.legal_moves)
	deselect_all_squares()

	if total_moves == 0:
		winner = "dark" if check == "light" else "stalemate"
		winner_label.text = winner
