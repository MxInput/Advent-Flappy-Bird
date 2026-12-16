extends Label

var default_size 
var sized_up := false

const DEC := 4.0

func _ready() -> void:
	default_size = get_theme_font_size("font_size")
	
func _process(delta: float) -> void:
	if (sized_up):
		var current_font_size = get_theme_font_size("font_size")
		var next_font_size = current_font_size - DEC * delta 
		
		if (current_font_size > default_size):
			add_theme_font_size_override("font_size", next_font_size)
		else:
			add_theme_font_size_override("font_size", default_size)
			
