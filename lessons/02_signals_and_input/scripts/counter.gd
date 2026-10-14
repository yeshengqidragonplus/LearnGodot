class_name Counter
extends Node
## 计数器：只负责"分数"这个数据，不关心界面怎么显示。
##
## 分数变化时发出 score_changed 信号。谁关心分数，谁来连这个信号。
## Counter 不知道 Label 的存在，这就是"数据和显示分离"。

## 自定义信号。括号里声明它携带的参数，连接到它的函数会收到这个参数。
signal score_changed(new_score: int)

## 当前分数。
##
## 冒号后面缩进写的 set(value): 块叫 setter（赋值函数）。
## 以后不管谁给 score 赋值，不管是 score = 3、score += 1 还是 score = 0，
## Godot 都会自动执行这个块，并把要赋的新值传进来叫 value。
## 好处：发信号这件事只写在这一个地方，add、reset 以及以后新加的任何函数
## 都不可能忘记发信号。
var score: int = 0:
	set(value):
		# 这里的 score 是变量本身，不会再次触发 setter，所以不会无限递归。
		# 如果这一行忘了写，score 就永远改不了，这是 setter 最常见的错误。
		score = value
		score_changed.emit(score)


## 加分。amount 有默认值 1，所以 add() 和 add(1) 一样。
## 这里 score += amount 会自动触发上面的 setter，不用再手动 emit。
func add(amount: int = 1) -> void:
	score += amount


## 清零
func reset() -> void:
	score = 0
