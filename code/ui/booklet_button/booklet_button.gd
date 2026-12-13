extends TextureButton

@onready var starting_position: Vector2 = self.global_position
var button_hidden: bool = false:
	set(value):
		print(str(starting_position))
		if value == self.button_hidden:
			return
		
		var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC)
		var destination: float = starting_position.y
		destination -= int(not button_hidden) * 1.1 * self.size.y
		tween.tween_property(self, "global_position:y", destination, 0.5)
		if value:
			await tween.finished
		self.visible = not value
		button_hidden = value


func hide_button() -> void:
	self.button_hidden = true
	
func show_button() -> void:
	self.button_hidden = false
