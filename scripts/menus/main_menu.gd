extends Control


var muted = false
var sound_icon = preload("res://assets/ui/SoundOn.png")
var muted_icon = preload("res://assets/ui/SoundOff.png")

func _ready() -> void:
	update_sound_icon()
	pass

func _on_library_button_pressed() -> void:
	Global.go_to("library")


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_play_button_pressed() -> void:
	Global.go_to("time_attack")


func _on_sound_button_pressed() -> void:
	AudioManager.toggle_music()
	update_sound_icon()

func update_sound_icon():
	if (AudioManager.muted):
		%TextureButton.texture_normal = muted_icon
	else:
		%TextureButton.texture_normal = sound_icon
