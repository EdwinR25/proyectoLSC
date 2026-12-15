extends Control

@onready var viewer: HandViewer = %HandViewport
@onready var line_edit = %LineEdit
@onready var time_bar = %ProgressBar
@onready var score_label = %ScoreLabel
@onready var combo_label = %ComboLabel

var session := GameSession.new()
var current_animation = ""
var animation_version = 0
var score_default_scale

## INICIO DE PANTALLA
func _ready() -> void:
	set_process(false)
	session.letter_changed.connect(_on_letter_changed)
	session.answer_correct.connect(_on_answer_correct)
	session.answer_wrong.connect(_on_answer_wrong)
	session.score_changed.connect(_on_score_changed)
	session.combo_changed.connect(_on_combo_changed)
	session.time_changed.connect(_on_time_changed)
	session.game_over.connect(_on_game_over)
	score_default_scale = score_label.scale
	show_menu()

## MENÚ DE ENTRADA AL JUEGO
func show_menu():
	%GameStartPanel.visible = true
	%BackgroundMenus.visible = true
	%GameOverPanel.visible = false

## INICIO DE JUEGO
func start_game():
	AudioManager.stop_music()
	score_label.text = ""
	line_edit.clear()
	%BackgroundMenus.visible = false
	%GameStartPanel.visible = false
	line_edit.grab_focus()
	line_edit.context_menu_enabled = false
	line_edit.deselect()
	var letters := Global.animation_list.map(func(a): return a.replace("letra", ""))
	session.start(letters)
	set_process(true)

## ACTUALIZACIÓN EN BASE AL DELTA TIME
func _process(delta: float) -> void:
	if not line_edit.has_focus(): line_edit.grab_focus()
	session.tick(delta)

## RANDOMIZACIÓN DE LETRAS A ANIMAR
func _on_letter_changed(letter: String) -> void:
	current_animation = "letra" + letter
	animation_version += 1
	viewer.player.speed_scale = session.get_animation_speed()
	time_bar.max_value = session.max_time
	_play_animation_loop(animation_version)

## ANIMACIÓN EN LOOP DE LA MANO
func _play_animation_loop(version: int) -> void:
	while version == animation_version:
		viewer.play(current_animation)
		var duration = viewer.player.current_animation_length
		if duration <= 0:
			await get_tree().create_timer(0.1).timeout
			continue
		await get_tree().create_timer(duration).timeout
		if version != animation_version:
			return
		await get_tree().create_timer(0.5).timeout


## FINALIZACIÓN DE JUEGO
func _on_game_over(final_score: int) -> void:
	set_process(false)
	animation_version += 1
	viewer.stop()
	line_edit.editable = false
	%GameOverScoreLabel.text = str(final_score)
	%BackgroundMenus.visible = true
	%GameOverPanel.visible = true

## RETORNO VISUAL DE RESPUESTA DEL USUARIO
func _on_line_edit_text_changed(new_text: String) -> void:
	if (new_text == ""): return
	var input_letter = new_text.to_upper()
	line_edit.text = input_letter
	session.submit(input_letter)
	clear_input()

## VALIDACIÓN DE RESPUESTA DEL USUARIO
func _on_answer_correct(points: int, multiplier: float) -> void:
	flash_feedback(Color.GOLDENROD if session.combo >= 40 else Color.GREEN)
	if session.combo >= 3: AudioManager.play_sfx("combo_up")
	AudioManager.play_sfx("correct")
	animate_score()

func _on_answer_wrong() -> void:
	flash_feedback(Color.RED)
	AudioManager.play_sfx("wrong")

## INTERFAZ DEL PUNTAJE
func _on_score_changed(new_score: int) -> void:
	score_label.text = str(new_score)

## LIMPIEZA DEL LINE_EDIT
func clear_input():
	await get_tree().create_timer(0.2).timeout
	line_edit.clear()

## ANIMACIÓN PARPADEO RETROALIMENTACIÓN
func flash_feedback(color):
	var start_color = color
	start_color.a = 0.3
	%FeedbackFlash.color = start_color
	var tween = create_tween()
	tween.tween_property(%FeedbackFlash, "color:a", 0.0, 0.3)

## ANIMACIÓN DEL PUNTAJE
func animate_score():
	score_label.scale = Vector2(1.3,1.3)
	var tween = create_tween()
	tween.tween_property(score_label, "scale", score_default_scale, 0.15)

## INTERFAZ DEL COMBO
func _on_combo_changed(combo: int, multiplier: float) -> void:
	combo_label.visible = combo > 2
	combo_label.text = "x" + String.num(multiplier)

## CONTROL COLOR DEL TIMER
func _on_time_changed(current: float, maximun: float) -> void:
	time_bar.value = current
	time_UI()

func time_UI():
	var percent = session.current_time/session.max_time
	var color = Color.RED.lerp(Color.GREEN, percent)
	time_bar.modulate = color

## BOTONES DE MENÚ SALIR
func _on_exit_button_pressed() -> void:
	Global.go_to("menu")
	AudioManager.play_music("menu")
func _on_retry_button_pressed() -> void:
	%GameOverPanel.visible = false
	line_edit.editable = true
	start_game()

## BOTONES MENÚ INICIO
func _on_change_hand_button_pressed() -> void:
	viewer.switch_hand()
func _on_back_button_pressed() -> void:
	Global.go_to("menu")
func _on_start_button_pressed() -> void:
	start_game()
