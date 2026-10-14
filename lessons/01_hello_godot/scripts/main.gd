extends Node2D
## 第 01 课：节点、场景与第一个脚本
##
## 这个脚本挂在根节点 Main 上。它做三件事：
## 1. 游戏开始时在输出面板打印一句话
## 2. 让子节点 Icon 匀速旋转
## 3. 让子节点 Label 显示已运行的秒数

## 图标每秒旋转多少度。加了 @export 之后，这个值会出现在检查器里，
## 不改代码也能调。负数就是反向旋转。
@export var rotate_speed_degrees: float = 90.0

## 游戏已经运行了多少秒，每帧累加
var elapsed_seconds: float = 0.0

## @onready 表示"等场景树准备好之后再赋值"。
## 如果写成普通的 var icon = $Icon，脚本刚创建时子节点还不存在，会拿到 null。
## $Icon 是 get_node("Icon") 的简写，按节点名找子节点。
@onready var icon: Sprite2D = $Icon
@onready var label: Label = $Label

@onready var icon2: Sprite2D = $Icon2

var base_y:float=0.0
## 节点和它所有子节点都进入场景树后，Godot 自动调用一次。
## 适合做初始化。
func _ready() -> void:
	print("Hello Godot! 场景已就绪")
	# 把图标放到窗口正中央。get_viewport_rect().size 是窗口大小，除以 2 就是中心点
	icon.position = get_viewport_rect().size / 2.0
	base_y=icon.position.y
	
	icon2.position=get_viewport_rect().size * Vector2(0.25, 0.5)
	
## 每一帧 Godot 都会调用一次。delta 是距离上一帧过了多少秒。
## 所有随时间变化的量都要乘 delta，这样不管电脑跑 30 帧还是 144 帧，速度都一样。
func _process(delta: float) -> void:
	elapsed_seconds += delta
	icon.rotation_degrees += rotate_speed_degrees * delta
	icon.position.y = base_y + sin(icon.rotation_degrees*0.1) * 20.0
	
	icon2.rotation_degrees += rotate_speed_degrees * delta * 2.0
	
	# "%df" 表示保留 1 位小数；"\n" 是换行
	label.text = "Hello Godot!\n已运行 %d 秒" % elapsed_seconds
