class_name Counter
extends Node
## 计数器：管"分数"和"连击"两个数据，不碰界面。
##
## 和第 02 课相比多了连击：两次加分的间隔小于 ComboTimer 的等待时间，
## 连击数就加 1；超过这个时间没人加分，ComboTimer 超时，连击归零。
## 连击计时器是 Counter 自己的子节点，Counter 自己管自己的时间，Main 不用操心。

signal score_changed(new_score: int)
signal combo_changed(new_combo: int)

## 连击每满 combo_every 次，额外奖励 combo_bonus 分。两个都能在检查器里调
@export var combo_every: int = 5
@export var combo_bonus: int = 5

## 分数。setter 的写法见第 02 课，每次赋值自动发信号
var score: int = 0:
	set(value):
		score = value
		score_changed.emit(score)

## 当前连击数
var combo: int = 0:
	set(value):
		combo = value
		combo_changed.emit(combo)

## Timer 是普通节点，可以挂在任何节点下面，这里挂在 Counter 下
@onready var combo_timer: Timer = $ComboTimer


func _ready() -> void:
	# 用代码连接 Timer 的 timeout 信号。Timer 倒数到 0 时发这个信号
	combo_timer.timeout.connect(_on_combo_timer_timeout)


## 加分。先算这次一共得多少，再一次性赋值，这样 score_changed 只发一次
func add(amount: int = 1) -> void:
	combo += 1
	var gained: int = amount
	if combo % combo_every == 0:
		gained += combo_bonus
	score += gained
	# 每次加分都重新计时。Timer 正在跑的时候调 start()，会从头开始数
	combo_timer.start()


## 清零。先停计时器，不然它可能在清零之后才超时，又把 combo 设一次 0
func reset() -> void:
	combo_timer.stop()
	combo = 0
	score = 0


func _on_combo_timer_timeout() -> void:
	combo = 0
