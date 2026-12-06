extends CanvasLayer


func _ready() -> void:
	$Panel/Content/RetryButton.pressed.connect(func(): get_tree().reload_current_scene())
