extends Node3D

@export var wait_timer_changement_stats := 1.0
@export var probability_change_state := 0.5
@export var probability_moove := 0.5
@export var max_changement_temperature := 5
@export var min_changement_temperature := -5
@export var nbr_max_wait_trip_change_state := 3
@export var nbr_max_wait_trip_moovement := 3
@export var step_changement_temperature := 1
@export var time_defrosting_init := 5
@export var time_defrosting := time_defrosting_init

@onready var restaurant :Node3D = $".."
@onready var robot_polar :Node3D = $Polar
@onready var timer_changement_state :Timer = $Polar/Timer_changement_state
@onready var timer_wake_up :Timer = $Polar/Timer_wake_up
@onready var timer_Mouvevement :Timer = $Polar/Timer_Mouvevement
@onready var chambre_froide :Marker3D = $Node3D_Markers/CF
@onready var Local_technique :Marker3D = $Node3D_Markers/LT
@onready var surveillance_room :Marker3D = $Node3D_Markers/SM
@onready var moovement_attack_electric_meter: Array[Marker3D] = [chambre_froide,$Node3D_Markers/Cuisine, $Node3D_Markers/C1, $Node3D_Markers/C2, Local_technique]

var current_marker: Marker3D

enum states {HOT, FREEZE, NEUTRE}
var arraw_states: Array[states] = [states.HOT, states.FREEZE, states.NEUTRE]
var actuel_state: states = states.NEUTRE
var temperature_changement = 0
var trip := 0

signal change_temp(step: int)
signal eletric_meter_is_break()
signal temperature_meter_is_break()

func _ready() -> void:
	moove(chambre_froide)
	
	timer_changement_state.start()
	timer_wake_up.start()
	timer_Mouvevement.stop()


func _on_timer_changement_state_timeout() -> void:
	
	if probability_change_state >= randf() or trip >= nbr_max_wait_trip_change_state:
		actuel_state = arraw_states.pick_random()
		temperature_changement = randi_range(min_changement_temperature,max_changement_temperature)
		trip=0
		change_temperature()
		timer_changement_state.stop()
	else:
		trip+=1

func change_temperature():
	
	while temperature_changement!=0:
		if temperature_changement > 0:
			var step: int = min(step_changement_temperature, temperature_changement)
			change_temp.emit(step)
			temperature_changement-=step
		elif temperature_changement < 0:
			var step: int = max(-step_changement_temperature, temperature_changement)
			change_temp.emit(step)
			temperature_changement+=step
		
		await wait(1)
	
	timer_changement_state.start()

func wait(duration):  
	await get_tree().create_timer(duration, false, false, true).timeout


func _on_timer_wake_up_timeout() -> void:
	if restaurant.degre_celcus_chambre_froide != restaurant.degre_celcus_chambre_froide_init:
		time_defrosting-=1
		if time_defrosting <= 0:
			attack()
	else:
		time_defrosting=time_defrosting_init


func attack():
	trip=0
	temperature_meter_is_break.emit()
	timer_changement_state.stop()
	timer_wake_up.stop()
	timer_Mouvevement.start()

func _on_timer_mouvevement_timeout() -> void:
	
	if probability_moovement():
		next_moove()

func next_moove():
	for i in moovement_attack_electric_meter.size():
		if moovement_attack_electric_meter[i] == Local_technique:
			break_eletric_meter()
		elif moovement_attack_electric_meter[i] == current_marker:
			moove(moovement_attack_electric_meter[i+1])
		await wait(randi_range(4,10))

func break_eletric_meter():
	trip=0
	timer_changement_state.stop()
	timer_wake_up.stop()
	timer_Mouvevement.stop()
	eletric_meter_is_break.emit()
	await wait(randi_range(4,10))
	screamer()

func screamer():
	moove(surveillance_room)

func moove(marker: Marker3D):
	robot_polar.global_position = marker.global_position
	robot_polar.rotation = marker.rotation
	current_marker = marker

func probability_moovement() -> bool:
	if trip < nbr_max_wait_trip_moovement and probability_moove >= randf():
		trip += 1
		return false
	else:
		trip = 0
		return true
