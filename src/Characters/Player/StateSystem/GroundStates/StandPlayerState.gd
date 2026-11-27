extends PlayerMovementState

@export var slide_speed_thresh : float = 200.0

@export_group("States")
@export var belong_state : State
@export var action_state : State
@export var jump_state : State
@export var fall_state : State
@export var slide_state : State
@export var crouch_state : State

var _perform_halfturn_temp = false

func _ready():
	animation_variations = [["idle"], ["walk"], ["stand_stop"], ["halfturn"]]

func branch() -> State:
	if logic.belong_ing:
		return belong_state
	if logic.action.can:
		return action_state

	if logic.jump.can and !logic.jump_press_timer.is_stopped():
		#logic.floor.ing = false # TEMPORARY solution to avoid infinite recursion
		return jump_state
	if !logic.floor.ing:
		if !logic.ray_handler.is_above_floor():
			return fall_state
		else :
			#print("--- stand above floor")
			pass

	if logic.side.ing and logic.crouch.can and logic.down.pressed and \
			abs(movement.velocity.x) > slide_speed_thresh:
		return slide_state

	if logic.crouch.ing or (logic.crouch.can and logic.down.pressed):
		return crouch_state
	return self

func animation_process() -> void:
	if _perform_halfturn_temp :
		_perform_halfturn_temp = false
		set_variation(3) # ["turn"]
		player.effect_handler.dust_start()
		play_animation(true, true) # with priority
	elif logic.side.ing :
		if (logic.direction_pressed.x == 0):
			set_variation(2) # ["standstop"]
		else :
			set_variation(1) # ["walk"]
		play_animation(true) # with priority
	else:
		set_variation(0) # ["idle"]
		play_animation(false) # without priority


func _on_status_logic_direction_sprite_changed() -> void:
	_perform_halfturn_temp = true
