extends Node

var game_running : bool
var game_over : bool
var scroll
var score
@export var scroll_speed : int = 4
var screen_size : Vector2i
var ground_height : int
var pipe : Array
const PIPE_DELAY : int = 100
const  PIPE_RANGE : int = 200

func _ready() -> void:
	new_game()
	screen_size = get_window().size
func new_game():
	game_running = false
	game_over = false
	score = 0
	scroll = 0
	$bird.reset()

func _input(event: InputEvent) -> void:
	if game_over == false:
		if event.is_action_pressed("ui_accept"):
			if game_running == false:
				start_game()
			else:
				if $bird.flying == true:
					$bird.flap()

func start_game():
	game_running = true
	$bird.flying = true
	$bird.flap()


func _process(delta: float) -> void:
	if game_running == true:
		scroll += scroll_speed
		if scroll >= screen_size.x:
			scroll = 0
		$ground.position.x = -scroll
		#$background.position.x = -scroll 
	
