extends Node

@onready var music := {"menu": $MusicMenu}
@onready var _sfx := {
	"combo_up": $ComboUp,
	"correct": $CorrectEvent,
	"wrong": $WrongEvent
}

var muted := false
var actived_music := "menu"

func play_sfx(id: String) -> void:
	if _sfx.has(id) and !muted:
		_sfx[id].play()

func play_music(id: String) -> void:
	if music.has(id):
		if actived_music != id and music.has(actived_music):
			music[actived_music].stop()
		actived_music = id
		music[actived_music].volume_db = -80 if muted else -15
		if !music[actived_music].playing:
			music[actived_music].play()

func stop_music() -> void:
	if music.has(actived_music):
		music[actived_music].stop()

func toggle_music():
	muted = !muted
	var bus_idx := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus_idx, muted)
