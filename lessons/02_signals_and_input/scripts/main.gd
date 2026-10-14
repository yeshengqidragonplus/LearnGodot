extends Node2D
## 第 02 课：信号与输入
##
## Main 负责"协调"：把按钮、键盘、计数器、文字显示串起来。
## 它自己不存分数，分数在子节点 Counter 里。

## Counter 是 counter.gd 里用 class_name 声明的类型，可以直接当类型标注用
@onready var counter: Counter = $Counter
@onready var score_label: Label = $ScoreLabel
@onready var reset_button: Button = $ResetButton
@onready var sub_button: Button = $SubButton

func _ready() -> void:
	# 连接信号的方式二：用代码连。
	# 格式：节点.信号名.connect(要调用的函数)
	counter.score_changed.connect(_on_counter_score_changed)
	reset_button.pressed.connect(_on_reset_button_pressed)
	sub_button.pressed.connect(_on_sub_button_pressed)
	# 开局先刷新一次显示，不然 Label 要等第一次加分才会更新
	_on_counter_score_changed(counter.score)


## 连接信号的方式一：AddButton 的 pressed 信号是在编辑器的「节点」面板里连到这里的。
## 场景文件 main.tscn 最后一行记录了这个连接。
## 函数名前面的绿色图标就是编辑器在提示"这个函数被信号连着"。
func _on_add_button_pressed() -> void:
	counter.add()
		
func _on_sub_button_pressed() -> void:
	counter.add(-1)

func _on_reset_button_pressed() -> void:
	counter.reset()


## Counter 每次发出 score_changed，这个函数就被调用一次，参数就是 emit 时传的分数
func _on_counter_score_changed(new_score: int) -> void:
	
	if new_score >= 10:
		score_label.text = "满分！"
		score_label.add_theme_color_override("font_color", Color.RED)
	else:
		score_label.text = "分数：%d" % new_score
		score_label.remove_theme_color_override("font_color")
		
	print("分数变成了 ", new_score)


## 输入方式 A：轮询。每帧问一句"这一帧刚按下 add_score 吗"。
## "add_score" 是在「项目设置 → 输入映射」里定义的动作名，当前绑定的是空格键。
## 参数名前加下划线表示"我知道有这个参数但这里用不到"，编辑器就不会警告。
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("add_score"):
		counter.add()


## 输入方式 B：事件。有输入发生时 Godot 主动把事件送过来，没输入就不调用。
## 用 _unhandled_input 而不是 _input：UI 控件先处理，它们没"吃掉"的事件才会到这里。
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("add_five"):
		counter.add(5)
	if event.is_action_pressed("reset_score"):
		counter.reset()
	if event is InputEventMouseButton && event.pressed && event.button_index == MOUSE_BUTTON_LEFT:
		counter.add()
