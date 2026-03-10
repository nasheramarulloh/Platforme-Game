extends Area2D

export(NodePath) onready var target = get_node(target)
export(NodePath) onready var hud = get_node(hud)
var isOverDoor:= false
var islocked := true
var player
var teleportState:= 0
onready var sprite = $AnimatedSprite

func _on_Door_body_entered(body):
	isOverDoor = true
	player = body

func _on_Door_body_exited(body):
	isOverDoor = false


func _on_NearDoor_body_entered(body):
	if hud.hasKey and islocked:
		$AnimatedSprite.play("closed")
		islocked = false
		$SoundUnlock.play()
	
func _physics_process(delta):
	if isOverDoor and hud.hasKey and Input.is_action_just_pressed("up"):
		$AnimatedSprite.play("open")
		player.state = player.States.FROZEN
		player.set_collision_layer_bit(0,false)
		target.islocked = false
		teleportState = 0
		$TimerTeleport.start()
		
	elif isOverDoor and Input.is_action_just_pressed("up"):
		$SoundLocked.play()


func _on_TimerTeleport_timeout():
	match teleportState:
		0:
			player.visible = false
			$SoundTeleport.play()
			pass
		1:
			player.position = target.position
			player.get_node("Camera2D").reset_smoothing()
			pass
		2:
			target.sprite.play("open")
			pass
		3:
			player.visible = true
			player.state = player.States.FLOOR
			player.set_collision_layer_bit(0,true)
			pass
		4:
			sprite.play("closed")
			target.sprite.play("closed")
			$TimerTeleport.stop()
	teleportState += 1
