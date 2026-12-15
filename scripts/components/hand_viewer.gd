class_name HandViewer
extends SubViewportContainer

const HAND_REALISTIC := "Hand"
const HAND_CARTOON := "CartoonHand"

@onready var pivot: Node3D = %Pivot

var player: AnimationPlayer
var active_hand_name: String
var _pivot_default: Vector3

func _ready() -> void:
	_pivot_default = pivot.rotation
	_show_hand(Global.active_hand)

func _show_hand(hand_name: String) -> void:
	for n in [HAND_REALISTIC, HAND_CARTOON]:
		pivot.get_node(n).visible = (n == hand_name)
	active_hand_name = hand_name
	player = pivot.get_node(hand_name).get_node("AnimationPlayer")
	Global.active_hand = hand_name

func switch_hand() -> void:
	_show_hand(HAND_CARTOON if active_hand_name == HAND_REALISTIC else HAND_REALISTIC)

func play(anim: String) -> void:
	player.play(anim)

func stop() -> void:
	player.stop()

func seek(seconds: float) -> void:
	player.seek(seconds, true)

func reset_rotation() -> void:
	pivot.rotation = _pivot_default

func rotate_y(amount: float) -> void:
	pivot.rotation.y += amount
