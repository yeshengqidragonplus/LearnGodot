class_name Mole
extends Button
## 一个洞。平时是空洞，pop_up() 之后变成地鼠：
## 在 UpTimer 到点之前被点中，发 whacked；没被点中，到点自己缩回去，发 escaped。
##
## 地鼠只管自己的状态、计时和动画，不知道分数、回合这些事，那是 Main 的工作。

## 被打中。把自己传出去，Main 想知道是哪只时用得上
signal whacked(mole: Mole)
## 没被打中，到时间自己缩回去了
signal escaped(mole: Mole)

## 空洞和地鼠各用一种颜色染整个按钮
const HOLE_COLOR: Color = Color(0.45, 0.33, 0.22)
const MOLE_COLOR: Color = Color(1.0, 0.78, 0.35)

## 现在是不是冒出来的状态。Main 挑洞时靠它过滤
var is_up: bool = false

## 记住正在跑的动画，新动画开始前先杀掉旧的（第 03 课的防叠加）
var anim_tween: Tween

@onready var up_timer: Timer = $UpTimer


func _ready() -> void:
	pressed.connect(_on_pressed)
	up_timer.timeout.connect(_on_up_timer_timeout)
	# 在 GridContainer 里，大小是容器排版时才定下来的，比 _ready 晚。
	# 所以不能只在这里读一次 size，要等 resized 信号来了再设一次缩放中心
	resized.connect(_on_resized)
	_on_resized()
	_setup_style()
	go_down()


## 冒头。UpTimer 开始倒数，到点还没被打中就自己缩回去
func pop_up() -> void:
	is_up = true
	disabled = false
	text = "地鼠"
	modulate = MOLE_COLOR
	up_timer.start()
	_play_pop()


## 缩回洞里。打中和超时都走这里，重开回合时 Main 也会调它
func go_down() -> void:
	is_up = false
	disabled = true
	text = ""
	modulate = HOLE_COLOR
	up_timer.stop()


func _on_pressed() -> void:
	# disabled 的按钮收不到点击，能进到这里一定是冒头状态。再判断一次是保险
	if not is_up:
		return
	go_down()
	_play_hit()
	whacked.emit(self)


func _on_up_timer_timeout() -> void:
	go_down()
	_play_escape()
	escaped.emit(self)


func _on_resized() -> void:
	pivot_offset = size / 2.0


## 默认按钮是深灰色，modulate 只能把它变得更暗，染不出橙色。
## 换成一块白色圆角底，modulate 才能染出想要的颜色。阶段 2 会学用 Theme 统一管样式
func _setup_style() -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color.WHITE
	style.set_corner_radius_all(12)
	for style_name: String in ["normal", "hover", "pressed", "disabled"]:
		add_theme_stylebox_override(style_name, style)
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		add_theme_color_override(color_name, Color(0.3, 0.15, 0.0))


# ---------- 下面全是动画 ----------

## 每段动画开始前先杀掉上一段，返回一个新的 Tween
func _new_anim() -> Tween:
	if anim_tween and anim_tween.is_valid():
		anim_tween.kill()
	anim_tween = create_tween()
	return anim_tween


## 冒头：从 60% 弹到 100%
func _play_pop() -> void:
	var tween: Tween = _new_anim()
	tween.tween_property(self, "scale", Vector2.ONE, 0.2) \
		.from(Vector2(0.6, 0.6)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## 被打中：闪白，同时从 130% 缩回 100%
func _play_hit() -> void:
	var tween: Tween = _new_anim()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate", HOLE_COLOR, 0.25).from(Color.WHITE)
	tween.tween_property(self, "scale", Vector2.ONE, 0.25).from(Vector2(1.3, 1.3))


## 逃跑：缩一下再回原大小
func _play_escape() -> void:
	var tween: Tween = _new_anim()
	tween.tween_property(self, "scale", Vector2(0.8, 0.8), 0.08)
	tween.tween_property(self, "scale", Vector2.ONE, 0.12)
