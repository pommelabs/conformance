extends Control

var count := 0

@onready var label: Label = $VBox/Label


func _on_button_pressed() -> void:
	count += 1
	label.text = "Tapped %d times" % count
