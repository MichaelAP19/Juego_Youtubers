extends CanvasLayer

signal control_changed(control: StringName, pressed: bool)

@onready var _buttons: Dictionary = {
	&"left": $Buttons/LeftGroup/Left,
	&"right": $Buttons/LeftGroup/Right,
	&"run": $Buttons/LeftGroup/Run,
	&"jump": $Buttons/LeftGroup/Jump,
	&"attack": $Buttons/ActionGroup/Attack,
	&"throw": $Buttons/ActionGroup/Throw,
	&"slide": $Buttons/ActionGroup/Slide
}

func _ready() -> void:
	if not DisplayServer.is_touchscreen_available():
		hide()
		return
	for control in _buttons:
		var button := _buttons[control] as TouchScreenButton
		button.pressed.connect(_emit_control.bind(control, true))
		button.released.connect(_emit_control.bind(control, false))


func _emit_control(control: StringName, pressed: bool) -> void:
	control_changed.emit(control, pressed)
