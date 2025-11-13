extends Node

@export var pipe_scene : PackedScene
var game_running : bool
var game_over : bool
var gd_scroll
var bg_scroll
var score
@export var gd_scroll_speed : float = 4
@export var bg_scroll_speed : float = 4
var screen_size : Vector2i
var ground_height 
var pipes : Array
const PIPE_DELAY : int = 100
@export var  PIPE_RANGE : int = 200

func _ready() -> void:
	new_game()
	screen_size = get_window().size
	ground_height = $ground.get_node("Sprite2D").texture.get_height()

func new_game():
	game_running = false
	game_over = false
	score = 0
	$scoreLabel.text = str(score)
	gd_scroll = 0
	bg_scroll = 0
	get_tree().call_group("pipes", "queue_free")
	pipes.clear()
	$bird.reset()
	$"gameover scene".hide()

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
	$pipeTimer.start()

func stop_game():
	$pipeTimer.stop()
	$bird.flying = false
	$"gameover scene".show()
	game_running = false
	game_over = true

func _process(delta: float) -> void:
	if game_running == true:
		gd_scroll += gd_scroll_speed * delta * 240
		bg_scroll += bg_scroll_speed * delta * 240
		if gd_scroll >= screen_size.x:
			gd_scroll = 0
		if bg_scroll >= screen_size.x:
			bg_scroll = 0
		$ground.position.x = -gd_scroll
		$background.position.x = -bg_scroll 
		
		for pipe in pipes:
			pipe.position.x -=gd_scroll_speed * delta * 240 
			
	check_top()
	


func _on_pipe_timer_timeout() -> void:
	generate_pipes()

func generate_pipes(): 
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)

func scored():
	score += 1
	$scoreLabel.text = str(score)

func check_top():
	if $bird.position.y < -10:
		$bird.position.y = -10

func bird_hit():
	$bird.flying = false
	$bird.falling = true
	stop_game()
	
func _on_ground_hit() -> void:
	$bird.falling = false
	stop_game()


func _on_gameover_scene_restart() -> void:
	new_game()
