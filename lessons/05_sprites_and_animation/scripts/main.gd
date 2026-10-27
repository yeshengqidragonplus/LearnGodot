extends Node2D

@onready var hint_label: Label = $HintLabel


func _ready() -> void:
	_update_hint()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_filter"):
		# 根节点的过滤默认是「继承父节点」，它上面没有别的节点了，所以继承的是项目设置（本课设成了 Nearest）。
		# 改成 Linear 之后，所有同样写着「继承」的子节点一起变，这就是过滤设置的继承链。
		if texture_filter == TEXTURE_FILTER_PARENT_NODE:
			texture_filter = TEXTURE_FILTER_LINEAR
		else:
			texture_filter = TEXTURE_FILTER_PARENT_NODE
		_update_hint()


func _update_hint() -> void:
	var filter_name: String = "Nearest 清晰" if texture_filter == TEXTURE_FILTER_PARENT_NODE else "Linear 模糊"
	hint_label.text = "方向键 / A D 移动   空格 跳   F 切换过滤（当前 %s）" % filter_name
