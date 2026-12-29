extends Control

const grid_square = preload("res://scenes/grid_square.tscn")

@onready var grid_container = $GridContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(64):
		var square = grid_square.instantiate()
		grid_container.add_child(square)
		square.assign_place(i+1)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
