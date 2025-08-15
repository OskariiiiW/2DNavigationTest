extends Control

class_name PauseMenu

func resume():
	self.visible = false
	get_tree().paused = false
	
func pause():
	self.visible = true
	get_tree().paused = true

func _on_resume_pressed():
	resume()

func _on_settings_pressed():
	pass # Replace with function body.

func _on_quit_pressed():
	get_tree().quit()
