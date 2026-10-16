extends Node2D
## 第 03 课：Timer 与 Tween
##
## Main 还是"协调者"：把计时器、计数器、按钮、文字串起来，
## 并负责所有动画效果。数据仍然在 Counter 里，Main 不存分数。

## 结果文字最终停在的 y 坐标。动画从它上方 40 像素滑下来
const RESULT_Y: float = 320.0

@onready var counter: Counter = $Counter
@onready var round_timer: Timer = $RoundTimer
@onready var score_label: Label = $ScoreLabel
@onready var time_label: Label = $TimeLabel
@onready var combo_label: Label = $ComboLabel
@onready var add_button: Button = $AddButton
@onready var result_label: Label = $ResultLabel
@onready var restart_button: Button = $RestartButton

## 记住正在跑的 Tween。下次要动同一个属性时先把旧的杀掉，否则两个 Tween 会打架
var score_tween: Tween
var button_tween: Tween

## 练习 5：上一次的连击数，用来判断"是不是从高连击掉到 0"
var last_combo: int = 0
## 练习 5：ComboLabel 原本的 x 坐标，抖完要回到这里
var combo_label_x: float


func _ready() -> void:
	counter.score_changed.connect(_on_counter_score_changed)
	counter.combo_changed.connect(_on_counter_combo_changed)
	add_button.pressed.connect(_on_add_button_pressed)
	restart_button.pressed.connect(_start_round)
	# Control 节点默认绕左上角缩放。把缩放中心挪到按钮正中间，弹的时候才不会歪
	add_button.pivot_offset = add_button.size / 2.0
	# 分数文字靠左对齐，所以只把 y 挪到中间，x 留在左边，放大时向右长
	score_label.pivot_offset = Vector2(0.0, score_label.size.y / 2.0)
	combo_label_x = combo_label.position.x
	# 开局刷新一次显示
	_on_counter_score_changed(counter.score)
	_on_counter_combo_changed(counter.combo)
	# 练习 4：先倒数，倒数期间不能加分，数完才开始计时。
	# RoundTimer 的 Autostart 已经取消，否则它会在倒数的时候就开始跑
	add_button.disabled = true
	await _play_countdown()
	add_button.disabled = false
	round_timer.start()


func _process(_delta: float) -> void:
	# time_left 是 Timer 还剩多少秒，每帧读一次刷新显示
	time_label.text = "剩余 %.1f 秒" % round_timer.time_left
	# 练习 2：最后 3 秒变红。回合结束后 time_left 是 0，也小于 3，
	# 所以要再加一个"计时器还在跑"的条件，不然结束后一直是红的
	if round_timer.time_left < 3.0 and not round_timer.is_stopped():
		time_label.add_theme_color_override("font_color", Color.RED)
	else:
		time_label.remove_theme_color_override("font_color")
	if Input.is_action_just_pressed("add_score") and not add_button.disabled:
		_on_add_button_pressed()


func _unhandled_input(event: InputEvent) -> void:
	# 只有回合结束、按钮显示出来之后，R 键才有效
	if event.is_action_pressed("restart") and restart_button.visible:
		_start_round()


func _on_add_button_pressed() -> void:
	counter.add()
	_bounce_button()


## RoundTimer 的 timeout 信号是在编辑器「节点」面板里连过来的，见 main.tscn 最后一行
func _on_round_timer_timeout() -> void:
	add_button.disabled = true
	result_label.text = "时间到！最终分数 %d" % counter.score
	_show_result()


func _start_round() -> void:
	counter.reset()
	result_label.visible = false
	restart_button.visible = false
	add_button.disabled = false
	round_timer.start()


func _on_counter_score_changed(new_score: int) -> void:
	score_label.text = "分数：%d" % new_score
	_punch_score_label()


func _on_counter_combo_changed(new_combo: int) -> void:
	combo_label.text = "连击 x%d" % new_combo
	# 没连击时把文字调暗。modulate 是整体染色，a 是透明度，0.4 就是 40% 不透明
	combo_label.modulate.a = 1.0 if new_combo > 0 else 0.4
	# 练习 5：连击从 3 以上掉到 0，抖一下。要先判断再更新 last_combo，顺序不能反
	if new_combo == 0 and last_combo >= 3:
		_shake_combo_label()
	last_combo = new_combo


## 练习 4：借用 ResultLabel 依次显示 3、2、1、开始！，每个停 1 秒。
## 函数里有 await，调用它的地方也要 await，否则 _ready 不会等它数完
func _play_countdown() -> void:
	result_label.visible = true
	for text: String in ["3", "2", "1", "开始！"]:
		result_label.text = text
		await get_tree().create_timer(1.0).timeout
	result_label.visible = false


# ---------- 下面全是动画 ----------

## 按钮按下时先缩小一点，再像弹簧一样弹回原大小
func _bounce_button() -> void:
	# 上一次的弹跳如果还没播完，先杀掉，不然会叠加
	if button_tween and button_tween.is_valid():
		button_tween.kill()
	button_tween = create_tween()
	# 第 1 步：0.05 秒内缩到 90%
	button_tween.tween_property(add_button, "scale", Vector2(0.9, 0.9), 0.05)
	# 第 2 步：0.25 秒内弹回 100%。tween_property 返回一个补间器对象，
	# 可以继续在它上面设置曲线。行末的反斜杠表示下一行是这一行的继续
	button_tween.tween_property(add_button, "scale", Vector2.ONE, 0.25) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## 分数变化时数字放大再缩回，同时闪一下黄色
func _punch_score_label() -> void:
	if score_tween and score_tween.is_valid():
		score_tween.kill()
	score_tween = create_tween()
	score_tween.tween_property(score_label, "scale", Vector2(1.25, 1.25), 0.06)
	score_tween.tween_property(score_label, "scale", Vector2.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# parallel() 让这一条和上一条同时跑：缩回的同时颜色从黄变回白。
	# from() 指定起点，不写的话起点就是属性当前的值
	score_tween.parallel().tween_property(score_label, "modulate", Color.WHITE, 0.3) \
		.from(Color.YELLOW)


## 结果文字从上方淡入滑下，停一下，再显示「再来一局」按钮
func _show_result() -> void:
	result_label.visible = true
	result_label.modulate.a = 0.0
	result_label.position.y = RESULT_Y - 40.0
	var tween: Tween = create_tween()
	# set_parallel(true) 之后添加的步骤全部同时跑
	tween.set_parallel(true)
	# "modulate:a" 这种带冒号的写法表示只动属性的一个分量
	tween.tween_property(result_label, "modulate:a", 1.0, 0.4)
	tween.tween_property(result_label, "position:y", RESULT_Y, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# 改回顺序执行：下面两步要等上面的跑完
	tween.set_parallel(false)
	tween.tween_interval(0.4)
	# tween_callback 在轮到它时调用一个函数。restart_button.show 是函数本身，不加括号
	tween.tween_callback(restart_button.show)


## 练习 5：连击中断时 ComboLabel 左右抖一下。
## 四步顺序执行：右 8、左 8、右 4、回原位，每步 0.04 秒。抖动是最常用的"坏事发生了"反馈
func _shake_combo_label() -> void:
	var tween: Tween = create_tween()
	for offset: float in [8.0, -8.0, 4.0, 0.0]:
		tween.tween_property(combo_label, "position:x", combo_label_x + offset, 0.04)
