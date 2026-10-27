extends Node2D
## 第 04 课：打地鼠。
##
## Main 管回合：什么时候开始、什么时候结束、随机让哪只地鼠冒头、记分、切换界面。
## 每只地鼠自己管自己的冒头、缩回、计时和动画（见 mole.gd）。

## 游戏的三个状态。用 enum 而不是几个布尔值，因为同一时刻只会处于其中一个
enum State { READY, PLAYING, OVER }

var state: State = State.READY

## 分数。setter 里顺手刷新 Label，和第 02 课 Counter 的 score 一个套路
var score: int = 0:
	set(value):
		score = value
		score_label.text = "得分：%d" % score

## 漏掉的地鼠数，结束时显示
var misses: int = 0

## 所有洞。Array[Mole] 是"只能装 Mole 的数组"，放别的进去会报错
var moles: Array[Mole] = []

@onready var spawn_timer: Timer = $SpawnTimer
@onready var round_timer: Timer = $RoundTimer
@onready var holes: GridContainer = $Holes
@onready var score_label: Label = $ScoreLabel
@onready var time_label: Label = $TimeLabel
@onready var message_label: Label = $MessageLabel
@onready var start_button: Button = $StartButton


func _ready() -> void:
	# Holes 下面的 9 个子节点都是 mole.tscn 的实例。逐个收进数组并连信号
	for mole: Mole in holes.get_children():
		moles.append(mole)
		mole.whacked.connect(_on_mole_whacked)
		mole.escaped.connect(_on_mole_escaped)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	round_timer.timeout.connect(_on_round_timer_timeout)
	start_button.pressed.connect(_start_round)
	_set_state(State.READY)


func _process(_delta: float) -> void:
	if state == State.PLAYING:
		time_label.text = "剩余 %.1f 秒" % round_timer.time_left


func _unhandled_input(event: InputEvent) -> void:
	# 空格只在没开始和已结束时有效，和按钮走同一份逻辑
	if event.is_action_pressed("start") and state != State.PLAYING:
		_start_round()


func _start_round() -> void:
	score = 0
	misses = 0
	for mole in moles:
		mole.go_down()
	round_timer.start()
	spawn_timer.start()
	_set_state(State.PLAYING)


## SpawnTimer 没勾 One Shot，每隔 wait_time 秒响一次，每次随机挑一个空洞让地鼠冒头
func _on_spawn_timer_timeout() -> void:
	var idle_moles: Array[Mole] = []
	for mole in moles:
		if not mole.is_up:
			idle_moles.append(mole)
	# 所有洞都有地鼠时跳过这一轮。pick_random() 在空数组上会报错
	if idle_moles.is_empty():
		return
	var mole: Mole = idle_moles.pick_random()
	mole.pop_up()


func _on_mole_whacked(_mole: Mole) -> void:
	score += 1


func _on_mole_escaped(_mole: Mole) -> void:
	misses += 1


func _on_round_timer_timeout() -> void:
	# 先停出怪计时器，再把还露头的地鼠全部收回去，最后才切界面
	spawn_timer.stop()
	for mole in moles:
		mole.go_down()
	_set_state(State.OVER)


## 所有"界面长什么样"的改动集中在这一个函数里，切状态时不会漏掉某个 Label
func _set_state(new_state: State) -> void:
	state = new_state
	match state:
		State.READY:
			time_label.text = "剩余 %.1f 秒" % round_timer.wait_time
			message_label.text = "地鼠冒出来就点它。点「开始」或按空格"
			start_button.text = "开始 (空格)"
			start_button.visible = true
		State.PLAYING:
			message_label.text = ""
			start_button.visible = false
		State.OVER:
			time_label.text = "剩余 0.0 秒"
			message_label.text = "时间到！得分 %d，漏掉 %d 只" % [score, misses]
			start_button.text = "再来一局 (空格)"
			start_button.visible = true
