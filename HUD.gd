extends CanvasLayer

var coins = 0
onready var Key = $Key
var hasKey := false

func _ready():
	$Coins.text = String(coins)
	load_hearts()
	Global.hud = self

func _on_coins_collected():
	coins = coins + 1
	_ready()
	if coins == 13:
		get_tree().change_scene("res://YouWin.tscn")

func load_hearts():
	$Heartsfull.rect_size.x = Global.lives * 53
	$HeartsEmpty.rect_size.x = (Global.max_lives - Global.lives) * 53
	$HeartsEmpty.rect_position.x = $Heartsfull.rect_position.x + $Heartsfull.rect_size.x * $HeartsEmpty.rect_scale.x
