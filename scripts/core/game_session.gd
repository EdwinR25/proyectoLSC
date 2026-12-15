class_name GameSession
extends RefCounted

signal letter_changed(letter: String)
signal answer_correct(points: int, multiplier: float)
signal answer_wrong()
signal score_changed(score: int)
signal combo_changed(combo: int, multiplier: float)
signal time_changed(current: float, maximun: float)
signal game_over(final_score: int)

const START_TIME := 5.0
const MIN_TIME := 2.0

var score := 0
var combo := 0
var total_correct := 0
var max_time := START_TIME
var current_time := START_TIME
var current_letter := ""
var running := false

var _letters: Array = []

func start(letters: Array) -> void:
	_letters = letters
	score = 0
	combo = 0
	total_correct = 0
	max_time = START_TIME
	current_time = max_time
	current_letter = ""
	running = true
	score_changed.emit(score)
	combo_changed.emit(combo, get_multiplier())
	_next_letter()

func tick(delta: float) -> void:
	if not running: return
	current_time -= delta
	time_changed.emit(maxf(current_time, 0.0), max_time)
	if current_time <= 0.0:
		running = false
		game_over.emit(score)

func submit(letter: String) -> void:
	if not running: return
	if letter == current_letter:
		combo += 1
		total_correct += 1
		var multiplier := get_multiplier()
		var points := int(round((current_time/max_time) * 100) * multiplier)
		score += points
		answer_correct.emit(points, multiplier)
		score_changed.emit(score)
		combo_changed.emit(combo, multiplier)
		_increase_difficulty()
		current_time = max_time
		_next_letter()
	else:
		combo = 0
		answer_wrong.emit()
		combo_changed.emit(combo, get_multiplier())

func get_multiplier() -> float:
	if combo >= 40: return 3.0
	if combo >= 20: return 2.5
	if combo >= 10: return 2.0
	if combo >= 6: return 1.5
	if combo >= 3: return 1.2
	return 1.0

func get_animation_speed() -> float:
	return clampf(START_TIME/max_time, 1.0, 1.8)

func _increase_difficulty() -> void:
	if total_correct % 5 == 0:
		max_time = maxf(max_time - 0.25, MIN_TIME)

func _next_letter() -> void:
	var new_letter: String = current_letter
	while new_letter == current_letter:
		new_letter = _letters.pick_random()
	current_letter = new_letter
	letter_changed.emit(current_letter)
