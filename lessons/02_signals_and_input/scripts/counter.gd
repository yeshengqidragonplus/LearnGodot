class_name Counter
extends Node
## 计数器：只负责"分数"这个数据，不关心界面怎么显示。
##
## 分数变化时发出 score_changed 信号。谁关心分数，谁来连这个信号。
## Counter 不知道 Label 的存在，这就是"数据和显示分离"。

## 自定义信号。括号里声明它携带的参数，连接到它的函数会收到这个参数。
signal score_changed(new_score: int)

## 当前分数
var score: int = 0


## 加分。amount 有默认值 1，所以 add() 和 add(1) 一样。
func add(amount: int = 1) -> void:
	score += amount
	# emit 就是"发出信号"。括号里的参数会传给所有连接的函数。
	score_changed.emit(score)


## 清零
func reset() -> void:
	score = 0
	score_changed.emit(score)
