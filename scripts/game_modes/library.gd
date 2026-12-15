extends Control

@onready var viewer: HandViewer = %HandViewport

var current_animation_index = -1
var paused = false
var dragging = false
var rotation_speed = 0.01

## ARRANQUE
func _ready():
	viewer.reset_rotation()
	for button in %FirstTabContainer.get_children():
		button.pressed.connect(_on_letter_pressed.bind(button))
	for button in %LastTabContainer.get_children():
		button.pressed.connect(_on_letter_pressed.bind(button))

## BOTONES ABECEDARIO
func _on_letter_pressed(button):
	%HSlider.value = 0
	viewer.reset_rotation()
	var letter = "letra" + button.text
	update_sign(button.text)
	current_animation_index = Global.animation_list.find(letter)
	play_animation(letter)

## REPRODUCIR ANIMACIÓN
func play_animation(animation_name):
	%HSlider.value = 0
	viewer.play(animation_name)

## BOTÓN CAMBIAR MANO
func _on_change_hand_button_pressed() -> void:
	viewer.switch_hand()
	if (current_animation_index != -1):
		play_animation(Global.animation_list[current_animation_index])


## CAMBIOS EN DELTA TIME PARA EL SLIDER
func _process(delta):
	if viewer.player.current_animation != "":
		%HSlider.max_value = viewer.player.current_animation_length * 24
		%HSlider.value = viewer.player.current_animation_position *24

## MOSTRAR GRIDS DE BOTONES
func _on_first_tab_button_pressed() -> void:
	%FirstTabContainer.visible = true
	%LastTabContainer.visible = false
func _on_last_tab_button_pressed() -> void:
	%FirstTabContainer.visible = false
	%LastTabContainer.visible = true

## DETECCIÓN EVENTOS DE MOUSE ROTACIÓN
func _on_hand_viewer_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
	if event is InputEventMouseMotion and dragging:
		viewer.rotate_y(event.relative.x * rotation_speed)

## BOTONES AVANZAR Y RETROCEDER
func _on_next_button_pressed() -> void:
	viewer.reset_rotation()
	%HSlider.value = 0
	current_animation_index = (current_animation_index + 1) % Global.animation_list.size()
	var letter = Global.animation_list[current_animation_index].replace("letra", "")
	update_sign(letter)
	play_animation(Global.animation_list[current_animation_index])


func _on_previous_button_pressed() -> void:
	viewer.reset_rotation()
	%HSlider.value = 0
	current_animation_index -= 1
	if current_animation_index < 0:
		current_animation_index = Global.animation_list.size() - 1
	var letter = Global.animation_list[current_animation_index].replace("letra", "")
	update_sign(letter)
	play_animation(Global.animation_list[current_animation_index])

## BOTÓN VOLVER
func _on_back_button_pressed() -> void:
	Global.go_to("menu")

## MANEJO DEL SLIDER
func _on_h_slider_value_changed(value: float) -> void:
	var fps = 24
	var seconds = value/fps
	viewer.seek(seconds)

## ACTUALIZAR LETRERO ACTUAL
func update_sign(letter):
	%CurrentLetterLabel.text = letter
