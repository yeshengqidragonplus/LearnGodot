extends Sprite2D

## 每秒换几帧。AnimatedSprite2D 里的「速度」就是这个数
@export var fps: float = 10.0

## 距离上次换帧过了多久
var elapsed: float = 0.0


func _process(delta: float) -> void:
	elapsed += delta
	var frame_time: float = 1.0 / fps
	if elapsed >= frame_time:
		elapsed -= frame_time
		# hframes * vframes 是总帧数，取余让最后一帧之后回到第 0 帧
		frame = (frame + 1) % (hframes * vframes)
