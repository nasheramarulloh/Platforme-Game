extends StaticBody2D

var onButton := false
signal buttonPushed

func _on_TopChecker_body_entered(body):
	onButton = true

func _on_TopChecker_body_exited(body):
	onButton = false

func _physics_process(delta):
	if onButton and Input.is_action_just_pressed("down"):
		$AnimatedSprite.play("down")
		$AudioStreamPlayer.play()
		onButton = false
		$TopChecker.set_collision_mask_bit(0,false)
		$CollisionShapeTop.position.y = -25.6
		$CollisionShapeTop.shape.radius = 3.26
		$CollisionShapeTop.shape.height = 31.4
		emit_signal("buttonPushed")
