extends KinematicBody2D

enum States { AIR = 1, FLOOR, LADDER, WALL, FROZEN }
var state = States.AIR
var velocity = Vector2(0, 0)
var coins = 0
var direction = 1
var last_jump_direction = 0
var on_ladder := false
var hurt := 0
const SPEED = 210
const RUNSPEED = 400
const GRAVITY = 35
const JUMPFORCE = -1100
const FIREBALL = preload("res://Fireball.tscn")

func _physics_process(delta):
	print(on_ladder)
	match state:
		States.AIR:
			if is_on_floor() and velocity.y == 0:
				last_jump_direction = 0
				state = States.FLOOR
				continue
			elif is_near_wall():
				state = States.WALL
				continue
			elif should_climb_ladder():
				state = States.LADDER
				continue
			$Sprite.play("air")
			if Input.is_action_pressed("rigth"):
				velocity.x = lerp(velocity.x, SPEED, 0.1) if velocity.x < SPEED else lerp(velocity.x, SPEED, 0.03)
				$Sprite.play("walk")
				$Sprite.flip_h = false
			elif Input.is_action_pressed("left"):
				velocity.x = lerp(velocity.x, -SPEED, 0.1) if velocity.x > -SPEED else lerp(velocity.x, -SPEED, 0.03)
				$Sprite.play("walk")
				$Sprite.flip_h = true
			else:
				velocity.x = lerp(velocity.x, 0, 0.2)
			set_direction()
			move_and_fall(false)
			fire()

		States.FLOOR:
			if !is_on_floor():
				state = States.AIR
				continue
			elif should_climb_ladder():
				state = States.LADDER
				continue
			if Input.is_action_pressed("rigth"):
				if Input.is_action_pressed("run"):
					velocity.x = lerp(velocity.x, RUNSPEED, 0.1)
					$Sprite.set_speed_scale(1.8)
				else:
					velocity.x = lerp(velocity.x, SPEED, 0.1)
					$Sprite.set_speed_scale(1.0)
				$Sprite.play("walk")
				$Sprite.flip_h = false
			elif Input.is_action_pressed("left"):
				if Input.is_action_pressed("run"):
					velocity.x = lerp(velocity.x, -RUNSPEED, 0.1)
					$Sprite.set_speed_scale(1.8)
				else:
					velocity.x = lerp(velocity.x, -SPEED, 0.1)
					$Sprite.set_speed_scale(1.0)
				$Sprite.play("walk")
				$Sprite.flip_h = true
			else:
				$Sprite.play("idle")
				velocity.x = lerp(velocity.x, 0, 0.2)

			if Input.is_action_just_pressed("jump"):
				velocity.y = JUMPFORCE
				$SoundJump.play()
				state = States.AIR
			set_direction()
			move_and_fall(false)
			fire()
		States.WALL:
			if is_on_floor():
				last_jump_direction = 0
				state = States.FLOOR
				continue
			elif not is_near_wall():
				state = States.AIR
				continue
			$Sprite.play("wall")
			
			if direction != last_jump_direction and Input.is_action_pressed("jump") and ((Input.is_action_pressed("left") and direction == 1) or (Input.is_action_pressed("rigth") and direction == -1)):
				last_jump_direction = direction
				velocity.x = 450 * -direction
				velocity.y = JUMPFORCE * 0.7
				$SoundJump.play()
				state = States.AIR
			
			move_and_fall(true)
			
		States.LADDER:
			if not on_ladder:
				state = States.AIR
				continue
			elif is_on_floor() and Input.is_action_pressed("down") and velocity.y == 0:
				state = States.FLOOR
				Input.is_action_pressed("down")
				Input.is_action_pressed("up")
				continue
			elif Input.is_action_pressed("jump"):
				Input.is_action_pressed("down")
				Input.is_action_pressed("up")
				velocity.y = JUMPFORCE * 0.7
				state = States.AIR
				continue
			
				
			if Input.is_action_pressed("down") or Input.is_action_pressed("up") or Input.is_action_pressed("left") or Input.is_action_pressed("rigth"):
				$Sprite.play("climb")
			else:
				$Sprite.stop()
				
			if Input.is_action_pressed("up"):
				velocity.y = -SPEED
			if Input.is_action_pressed("down"):
				velocity.y = SPEED
			else:
				velocity.y = lerp(velocity.y,0,0.3)
				
			if Input.is_action_pressed("left"):
				velocity.x = -SPEED/6
			if Input.is_action_pressed("rigth"):
				velocity.x = SPEED/6
			else:
				velocity.x = lerp(velocity.y,0,0.3)
				
			velocity = move_and_slide(velocity,Vector2.UP)
			
		States.FROZEN:
			pass
			
			
func should_climb_ladder() -> bool:
	if on_ladder and (Input.is_action_pressed("up") or Input.is_action_pressed("down")):
		return true
	else:
		return false
	
	
func set_direction():
	direction = 1 if not $Sprite.flip_h else -1
	$Wallchecker.rotation_degrees = 90 * -direction
	
func is_near_wall():
	return $Wallchecker.is_colliding() and $Wallchecker.get_collider().is_in_group("one_way")

func fire():
	if Input.is_action_just_pressed("fire") and not is_near_wall() and hurt == 0:
		var f = FIREBALL.instance()
		f.direction = direction
		get_parent().add_child(f)
		f.position.y = position.y
		f.position.x = position.x + 30 * direction

func move_and_fall(slow_fall: bool):
	velocity.y = velocity.y + GRAVITY
	
	if slow_fall:
		velocity.y = clamp(velocity.y,JUMPFORCE,200)
	velocity = move_and_slide(velocity, Vector2.UP)

func _on_fallzone_body_entered(body):
	Global.lose_life()
	if Global.lives >= 1:
		get_tree().reload_current_scene()

func bounce():
	velocity.y = JUMPFORCE * 0.7

func ouch(enemyposx):
	Global.lose_life()
	
	velocity.y = JUMPFORCE * 0.5

	if position.x < enemyposx:
		velocity.x = -800
	elif position.x > enemyposx:  # Change '<' to '>'
		velocity.x = 800

	Input.action_release("left")
	Input.action_release("rigth")  # Change 'rigth' to 'right' for consistency

	set_modulate(Color(10, 10, 10, 0.9))
	set_collision_layer_bit(0,false)
	hurt = 20
	$Timer.start()

func _on_Timer_timeout():
	hurt -= 1
	if hurt == 0:
		$Timer.stop()
		set_collision_layer_bit(0,true)
		set_modulate(Color(1,1,1,1))
	else:
		set_modulate(Color(10, 10, 10, 0.9) if hurt % 2 == 0 else Color(1,0.3,0.3,0.7))


func _on_LadderChecker_body_entered(body):
	on_ladder = true


func _on_LadderChecker_body_exited(body):
	on_ladder = false
