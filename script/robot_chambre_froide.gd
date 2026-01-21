extends Node3D

@export var wait_timer_changement_stats := 1.0
@export var probability_change_state := 0.5
@export var max_changement_temperature := 5
@export var min_changement_temperature := 2
@export var nbr_max_wait_trip_change_state := 3
@export var step_changement_temperature := 1

enum states {HOT, FREEZE, NEUTRE}
var arraw_states: Array[states] = [states.HOT, states.FREEZE, states.NEUTRE]
var actuel_state: states = states.NEUTRE
var temperature_changement = 0
var trip := 0

signal change_temp(step: int)

func _ready() -> void:
	$Timer_changement_state.start()


func _on_timer_changement_state_timeout() -> void:
	
	if probability_change_state >= randf() or trip >= nbr_max_wait_trip_change_state:
		actuel_state = arraw_states.pick_random()
		temperature_changement = randi_range(min_changement_temperature,max_changement_temperature)
		trip=0
		change_temperature()
		$Timer_changement_state.stop()
	else:
		trip+=1

func change_temperature():
	
	while temperature_changement!=0:
		print(temperature_changement)
		if temperature_changement > 0:
			var step: int = min(step_changement_temperature, temperature_changement)
			change_temp.emit(step)
			temperature_changement-=step
		elif temperature_changement < 0:
			var step: int = max(step_changement_temperature, temperature_changement)
			change_temp.emit(step)
			temperature_changement+=step
		
	$Timer_changement_state.start()
