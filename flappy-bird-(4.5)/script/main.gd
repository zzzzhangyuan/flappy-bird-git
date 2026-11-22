extends Node

@export var pipe_scene : PackedScene #导出显示场景变量管道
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

func _ready() -> void:              #启动时执行新游戏方法 获取窗口屏幕大小 获取地面材质贴图的高度
	new_game()
	screen_size = get_window().size
	ground_height = $ground.get_node("Sprite2D").texture.get_height()

func new_game():      #新游戏方法 设置游戏运行为假  游戏结束为假 得分为零 得分标签节点的内容获取得分变量
	game_running = false  #地面滚动值为零 背景滚动值为零 获取场景树 找组 管道组 然后执行清除队列方法
	game_over = false      
	score = 0
	$scoreLabel.text = str(score)
	gd_scroll = 0
	bg_scroll = 0
	get_tree().call_group("pipes", "queue_free")
	pipes.clear()        #清除管道数组内容
	$bird.reset()        #鸟的节点执行重置方法
	$"gameover scene".hide()  #游戏结束的ui隐藏

func _input(event: InputEvent) -> void: #输入检测 如果游戏结束是假 那么如果输入事件为动作按下为ui确定
									   #那么如果游戏运行是假的 执行开始游戏方法 否则如果鸟在飞就执行鸟飞
	if game_over == false:
		if event.is_action_pressed("ui_accept"):
			if game_running == false:
				start_game()
			else:
				if $bird.flying == true:
					$bird.flap()

func start_game():  #开始游戏方法 游戏运行设置为真 鸟飞行状态为真 执行鸟飞行方法 管道生成计时器启动
	game_running = true
	$bird.flying = true
	$bird.flap()
	$pipeTimer.start()

func stop_game():  #游戏结束方法 管道计时器结束 鸟飞行为假 游戏结束ui显示 游戏运行为假 游戏结束为真
	$pipeTimer.stop()
	$bird.flying = false
	$"gameover scene".show()
	game_running = false
	game_over = true

func _process(delta: float) -> void:  #每帧处理 如果游戏运行为真 地面背景滚动值+=滚动速度 如果滚动值
									 #超过了屏幕大小的x就重置 节点位置x设为滚动值
									#遍历管道数组里面的管道场景 设置管道场景的x为地面滚动值 检查顶部方法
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
	


func _on_pipe_timer_timeout() -> void:  #信号 管道计时器时间结束信号连接到生成管道的方法
	generate_pipes()

func generate_pipes():                 #生成管道方法 场景实例化管道变量 管道的x位置为屏幕x+一点延迟
									  #管道位置y为屏幕大小y-地面材质高度/2找重点然后+随机范围自设
									  #管道的撞击信号连接到鸟撞击的方法 管道的得分信号连接到得分方法
									  #添加子节点管道 将管道变量添加到管道数组 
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
