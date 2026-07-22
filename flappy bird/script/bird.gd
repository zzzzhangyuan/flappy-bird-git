extends CharacterBody2D
@export var GRAVITY = 800              #重力
const MAX_VEL = 600 #最大速度
@export var flapstr = -500          #扇动翅膀的力度
var birdalive : bool = false     #鸟是否活着 
var flying = false
var falling = false


func _ready():
	reset()
	
func reset():
	birdalive = false
	flying = false
	falling = false
	set_rotation(0)
	position = Vector2(140,160)
	velocity = Vector2.ZERO

func _physics_process(delta):
	if flying or falling == true:
		velocity.y += GRAVITY * delta
		if velocity.y > MAX_VEL:
			velocity.y = MAX_VEL
		if flying:
			set_rotation(deg_to_rad(velocity.y*0.05))
			$AnimatedSprite2D.play()
		elif falling:
			set_rotation(PI/2)
			$AnimatedSprite2D.stop()
		move_and_collide(velocity * delta)
	else:
		$AnimatedSprite2D.stop()
	
		
 
# 向上拍打翅膀产生上升速度。
func flap():
	velocity.y = flapstr

#wtf

  

 
