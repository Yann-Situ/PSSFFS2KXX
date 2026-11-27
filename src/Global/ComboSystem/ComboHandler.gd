@icon("res ://assets/art/icons/cool-r-16.png")
extends Node
class_name ComboHandler

signal end_combo(final_score : int)
signal combo_element_added(combo_element : ComboElement, count : int)

@export var audio_add_element : AudioStreamPlayer
@export var audio_add_element_base_volume : float = -12.0

var combo_elements : Array[ComboElement] = []
var combo_element_name_counts : Dictionary = {}
var current_score : int = 0 : get = get_current_score
var current_multiplier : float = 0.0 : get = get_current_multiplier
var remaining_time : float = 0.0

func _process(delta : float) -> void :
	if remaining_time > 0.0 :
		remaining_time -= delta
		if remaining_time <= 0.0 :
			_end_combo()

func start_combo(combo_element : ComboElement) -> void :
	_reset_combo()
	add_combo_element(combo_element)

func has_combo_element(combo_element : ComboElement) -> bool :
	return combo_element in combo_elements
	
func has_combo_name(name : String) -> bool :
	for combo_element in combo_elements:
		if combo_element.name == name:
			return true
	return false

func add_combo_element(combo_element : ComboElement) -> void :
	combo_elements.append(combo_element)
	if combo_element_name_counts.has(combo_element.name):
		combo_element_name_counts[combo_element.name] += 1
	else:
		combo_element_name_counts[combo_element.name] = 1
		if audio_add_element: # TODO maybe should be in a dedicated sound node
			audio_add_element.play()
			audio_add_element.volume_db = audio_add_element_base_volume - 60.0/(1.25*abs(current_multiplier)+0.1)
			audio_add_element.pitch_scale = 1.0 + abs(current_multiplier-1.0) * 0.08
	var count = combo_element_name_counts[combo_element.name]
	update_timer(max(1.5+1.5/count, remaining_time+1.5/count))
	combo_element_added.emit(combo_element, count)

func update_timer(time : float) -> void :
	remaining_time = max(remaining_time, time)

func get_current_score() -> int :
	var r : int = 0
	for combo_element in combo_elements:
		r += combo_element.additional_score
	current_score = r
	return current_score
	
func get_current_multiplier() -> float :
	current_multiplier = 1.0*combo_element_name_counts.size()
	return current_multiplier
	
func get_remaining_time() -> float :
	return remaining_time

func _end_combo() -> void :
	end_combo.emit(current_score * current_multiplier)
	_reset_combo()

func _reset_combo() -> void :
	combo_elements.clear()
	combo_element_name_counts.clear()
	current_score = 0
	current_multiplier = 0.0
	remaining_time = 0.0
