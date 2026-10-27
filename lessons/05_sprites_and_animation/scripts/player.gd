extends AnimatedSprite2D

## 每秒移动多少像素。视口只有 384 像素宽，所以数值比上一课小
@export var speed: float = 80.0
## 跳多高（像素）
@export var jump_height: float = 24.0

## 跳跃期间不响应移动，jump 动画播完再回到 idle
var is_jumping: bool = false


func _ready() -> void:
	animation_finished.connect(_on_animation_finished)


func _process(delta: float) -> void:
	if is_jumping:
		return
	if Input.is_action_just_pressed("jump"):
		_jump()
		return
	# 左 -1、右 +1、都没按 0、都按了 0
	var direction: float = Input.get_axis("move_left", "move_right")
	if direction == 0.0:
		play("idle")
		return
	position.x += direction * speed * delta
	position.x = clampf(position.x, 16.0, get_viewport_rect().size.x - 16.0)
	# 图是朝右画的，往左走就水平翻转
	flip_h = direction < 0.0
	play("run")


func _jump() -> void:
	is_jumping = true
	play("jump")
	# 帧动画只负责换图，位置交给 Tween（第 03 课），时长按动画的帧数和速度算出来，两边正好对齐
	var duration: float = sprite_frames.get_frame_count("jump") / sprite_frames.get_animation_speed("jump")
	var tween: Tween = create_tween()
	tween.tween_property(self, "position:y", position.y - jump_height, duration / 2.0) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(self, "position:y", position.y, duration / 2.0) \
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func _on_animation_finished() -> void:
	# 只有不循环的动画会发这个信号，本课只有 jump
	if animation == &"jump":
		is_jumping = false
		play("idle")
