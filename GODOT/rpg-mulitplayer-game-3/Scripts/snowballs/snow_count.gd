extends CanvasLayer

func _ready() -> void:
	SnowballManager.snow_changed.connect(_snow_changed)
	%Label.text= "Snow: " + str(SnowballManager.get_snow())

func _snow_changed(amount):
	%Label.text= "Snow: " + str(amount)
