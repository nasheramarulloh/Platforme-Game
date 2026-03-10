extends Area2D

signal coins_collected

func _on_coin_body_entered(body):
	$AnimationPlayer.play("bounce")
	emit_signal("coins_collected")
	set_collision_mask_bit(0,false)
	$SoundCoinCollect.play()

func _on_AnimationPlayer_animation_finished(anim_name):
	queue_free()
