# 第 02 课：信号与输入，点击计数器

> 阶段 0 · 入门 ｜ 预计用时 60 分钟 ｜ 前置条件：第 01 课

## 本课目标

学完这一课，你能：

- 说清楚**信号**是什么，为什么 Godot 用信号而不是让节点互相直接调用
- 用两种方式连接信号：编辑器的「节点」面板，以及代码里的 `.connect()`
- 声明并发出自己的信号
- 理解**输入映射**，会用两种方式读输入：轮询 `Input.is_action_just_pressed()` 和事件 `_unhandled_input()`
- 用 `class_name` 把脚本变成一个类型

## 最终效果

两个按钮、一个分数。点「点我 +1」或按空格加分，点「重置」或按 R 清零。「输出」面板里每次分数变化都会打印一行。

![第 02 课运行效果](../../docs/images/02_preview.png)

## 核心概念

### 1. 信号：节点大喊"我发生了某事"

按钮被点的时候，`Button` 不知道、也不关心谁在意这件事。它只是发出一个叫 `pressed` 的信号。想做出反应的节点自己来**连接**这个信号，连接时指定一个函数，以后信号一发出，这个函数就被调用。

**为什么不直接让按钮调用 Main 的函数？** 那样按钮就得知道 Main 的存在、知道函数叫什么名字。换个场景复用这个按钮，就得改按钮。用信号，按钮永远不变，变的只是"谁来听"。这个思路在设计模式里叫观察者模式，是 Godot 里节点之间沟通的主要方式。

Godot 的内置节点自带大量信号：`Button.pressed`、`Timer.timeout`、`Area2D.body_entered`……后面几乎每一课都在用。

### 2. 连接信号的两种方式

| 方式 | 怎么做 | 适合什么情况 |
|---|---|---|
| 编辑器连接 | 选中节点，「节点」面板里双击信号，选目标节点 | 场景里固定存在的节点：按钮、定时器 |
| 代码连接 | `节点.信号名.connect(函数)` | 运行时动态创建的节点（敌人、子弹），或者想把所有连接集中写在代码里 |

编辑器连接会在场景文件里记一行 `[connection ...]`，并在脚本里生成一个空函数，命名规则是 `_on_节点名_信号名`。本课 `AddButton` 用编辑器连，`ResetButton` 用代码连，故意各用一种，让你对比。

### 3. 自定义信号：Counter 发，Main 听

```gdscript
signal score_changed(new_score: int)   # 声明
score_changed.emit(score)              # 发出
```

本课把分数放在一个单独的 `Counter` 节点里，它只管数据，分数一变就发 `score_changed`。`Main` 连接这个信号，收到后更新 Label。

**为什么不直接在 Main 里存一个 `score` 变量？** 这叫"数据和显示分离"。以后换一套 UI、加音效、加存档，`Counter` 一行不用改，只是多几个节点来听它的信号。现在看起来有点绕，到了阶段 2 做完整游戏时你会感谢这个习惯。

### 4. 输入映射：用"动作"代替"按键"

代码里写的是 `"add_score"`，不是 `KEY_SPACE`。动作和按键的对应关系在「项目设置 → 输入映射」里配置。好处：

- 改键只改项目设置，代码不动。
- 一个动作可以同时绑键盘、手柄、鼠标。
- 以后做"自定义按键"菜单，就是在运行时改输入映射。

### 5. 读输入的两种方式

| 方式 | 写法 | 什么时候被调 | 适合 |
|---|---|---|---|
| 轮询 | `_process` 里 `Input.is_action_just_pressed("x")` | 每帧主动问一次 | 持续性输入：移动、按住加速 |
| 事件 | `_unhandled_input(event)` 里 `event.is_action_pressed("x")` | 有输入才被调 | 一次性输入：跳跃、开菜单、确认 |

轮询还有个兄弟 `Input.is_action_pressed()`：按住期间每帧都返回 true。`just_pressed` 只在按下的那一帧返回 true。移动用前者，跳跃用后者。

### 6. `_input` 还是 `_unhandled_input`？

一个输入事件的旅程是：`_input` → UI 控件 → `_unhandled_input`。UI 处理过的事件（比如点在按钮上的那下鼠标）不会再往后传。

游戏逻辑一律写在 `_unhandled_input`，这样点菜单按钮时不会顺便让角色开枪。`_input` 留给必须抢在 UI 前面的事，比如全局截图快捷键。

### 7. `class_name`

脚本第一行写 `class_name Counter`，这个脚本就成了一个全局类型：别的脚本可以写 `var c: Counter`，「创建新 Node」对话框里也能直接搜到它。

## 动手操作：在编辑器里从零搭建

打开本课工程对照：

```bash
"/e/Tools/Godot_v4.7.2-stable_win64/Godot_v4.7.2-stable_win64.exe" --editor --path lessons/02_signals_and_input
```

### 第 1 步：新建工程

项目管理器里「创建」，项目名 `my_click_counter`，渲染器选「兼容」。

### 第 2 步：搭场景

「场景」面板点「2D 场景」，根节点改名 `Main`。然后依次选中 `Main` 按 Ctrl+A 添加这些子节点：

| 节点名 | 类型 | 检查器里要改的属性 |
|---|---|---|
| `Counter` | `Node` | 无。注意是最基础的 `Node`，不是 `Node2D`，它不需要位置 |
| `ScoreLabel` | `Label` | Text `分数：0`；Theme Overrides → Font Sizes → Font Size `48` |
| `AddButton` | `Button` | Text `点我 +1`；Font Size `28`；**Focus → Mode 设为 `None`**（原因见常见错误第一条） |
| `ResetButton` | `Button` | Text `重置`；Font Size `28`；Focus → Mode `None` |
| `HintLabel` | `Label` | Text `键盘：空格 +1，R 重置。也可以点按钮。`；Font Size `22` |

位置和大小在检查器「Layout → Transform」里改，或者直接在 2D 视口里拖。参考值：ScoreLabel 在 (24, 24)，两个按钮 240 × 60，分别在 (24, 130) 和 (24, 210)，HintLabel 放底部。

Ctrl+S 保存为 `res://scenes/main.tscn`。

### 第 3 步：配置输入映射

1. 「项目 → 项目设置」，切到「输入映射」标签。
2. 顶部的「添加新动作」框输入 `add_score`，点「添加」。
3. 在新出现的 `add_score` 行右侧点「+」，弹出对话框后**按一下空格键**，点「确定」。
4. 同样添加 `reset_score`，绑定 R 键。
5. 关闭项目设置窗口，自动保存。

### 第 4 步：写 counter.gd

选中 `Counter`，点「附加脚本」，路径 `res://scripts/counter.gd`。把「代码逐行讲解」里的 `counter.gd` 全文粘进去，保存。

### 第 5 步：给 Main 挂脚本

选中 `Main`，「附加脚本」，路径 `res://scripts/main.gd`。先只写前面几行（`extends`、三个 `@onready`、`_ready`），保存。

### 第 6 步：在编辑器里连接 AddButton 的信号

1. 选中 `AddButton`。
2. 右侧面板切到「节点」标签（和「检查器」并排）。
3. 「信号」列表里找到 `pressed()`，双击。
4. 弹出「连接信号到方法」对话框。左边树里选 `Main`，下方「接收方法」默认是 `_on_add_button_pressed`，直接点「连接」。
5. 编辑器自动跳到 `main.gd`，并生成了一个空的 `_on_add_button_pressed` 函数。函数左边有个绿色的信号图标。
6. 在函数里写 `counter.add()`。

### 第 7 步：写完 main.gd

把剩下的部分补齐：`_on_reset_button_pressed`、`_on_counter_score_changed`、`_process`、`_unhandled_input`。保存。

### 第 8 步：运行测试

F5，第一次选主场景 `main.tscn`。依次试：

- 鼠标点「点我 +1」几次，分数涨。
- 点「重置」，归零。
- 按空格，涨。按 R，归零。
- 看「输出」面板，每次变化都打印了「分数变成了 N」。

## 代码逐行讲解

### counter.gd

完整代码在 [scripts/counter.gd](scripts/counter.gd)：

```gdscript
class_name Counter
extends Node

signal score_changed(new_score: int)

var score: int = 0


func add(amount: int = 1) -> void:
	score += amount
	score_changed.emit(score)


func reset() -> void:
	score = 0
	score_changed.emit(score)
```

**`class_name Counter`** 放在 `extends` 前面，把脚本注册成全局类型。

**`signal score_changed(new_score: int)`** 声明信号。括号里是它携带的参数，连接到它的函数会收到同样的参数。信号名用过去式，表达"某事已经发生"。

**`func add(amount: int = 1)`** 参数带默认值，所以 `add()` 等于 `add(1)`。练习题里会用 `add(-1)` 和 `add(5)`。

**`score_changed.emit(score)`** 发出信号，把当前分数传出去。注意 `Counter` 里完全没有出现 Label。

### main.gd

完整代码在 [scripts/main.gd](scripts/main.gd)，关键段落：

```gdscript
@onready var counter: Counter = $Counter
```
类型标注直接写 `Counter`，这是 `class_name` 带来的。编辑器据此知道 `counter.add()` 存在，能自动补全。

```gdscript
func _ready() -> void:
	counter.score_changed.connect(_on_counter_score_changed)
	reset_button.pressed.connect(_on_reset_button_pressed)
	_on_counter_score_changed(counter.score)
```
两行 `connect` 是代码连接信号。格式固定：`节点.信号.connect(函数名)`，函数名后面**不加括号**，因为传的是函数本身，不是调用它。最后一行手动刷新一次显示，否则 Label 要等第一次加分才会更新。

```gdscript
func _on_add_button_pressed() -> void:
	counter.add()
```
这个函数是第 6 步编辑器生成的。它和 `AddButton.pressed` 的连接记录在场景文件里，不在脚本里。

```gdscript
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("add_score"):
		counter.add()
```
轮询方式。`_delta` 前面的下划线表示"这个参数我用不到"，编辑器就不会警告"未使用的参数"。

```gdscript
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset_score"):
		counter.reset()
```
事件方式。注意是 `event.is_action_pressed`，不是 `Input.is_action_pressed`，前者问的是"这个事件是不是 reset_score"，后者问的是"此刻 reset_score 有没有被按住"。

### 编辑器连接在场景文件里长什么样

打开 [scenes/main.tscn](scenes/main.tscn)，最后一行：

```
[connection signal="pressed" from="AddButton" to="." method="_on_add_button_pressed"]
```

`from` 是发信号的节点，`to="."` 表示根节点，`method` 是要调用的函数。所以"编辑器连接"本质上也是数据，只是存在场景里而不是脚本里。

## 练习题

1. **减分按钮。** 加一个 `SubButton`，文字「-1」，用**代码**连接，调用 `counter.add(-1)`。
2. **满分变红。** 分数到 10 时 Label 变红并显示「满分！」，重置后恢复。提示：`score_label.add_theme_color_override("font_color", Color.RED)` 变色，`remove_theme_color_override("font_color")` 恢复。
3. **一次加五。** 新建输入动作 `add_five` 绑定数字键 5，按一下加 5。这次用**事件**方式写在 `_unhandled_input` 里。
4. **挑战：点空白处也加分。** 鼠标点在按钮以外的任何地方也 +1，但点按钮时不能重复计数。提示：`_unhandled_input` 里判断 `event is InputEventMouseButton`。做完想一想，为什么点按钮不会重复？
5. **挑战：属性 setter。** 把 `Counter` 的 `score` 改成带 `set` 的属性，让 `add` 和 `reset` 里不再需要手动 `emit`。

<details>
<summary>参考答案</summary>

**1.** 场景里加 `SubButton`，Focus Mode 设 None。脚本：

```gdscript
@onready var sub_button: Button = $SubButton

# _ready 里加一行：
sub_button.pressed.connect(_on_sub_button_pressed)

func _on_sub_button_pressed() -> void:
	counter.add(-1)
```

**2.** 改 `_on_counter_score_changed`：

```gdscript
func _on_counter_score_changed(new_score: int) -> void:
	if new_score >= 10:
		score_label.text = "满分！"
		score_label.add_theme_color_override("font_color", Color.RED)
	else:
		score_label.text = "分数：%d" % new_score
		score_label.remove_theme_color_override("font_color")
```

**3.** 项目设置里加 `add_five` 绑 5。脚本：

```gdscript
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset_score"):
		counter.reset()
	elif event.is_action_pressed("add_five"):
		counter.add(5)
```

**4.** 在 `_unhandled_input` 里加：

```gdscript
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		counter.add()
```

点按钮不会重复，是因为按钮属于 UI，它处理过的鼠标事件不会再传到 `_unhandled_input`。如果你把这段写进 `_input`，就会重复计数，可以试试。

**5.** `counter.gd` 改成：

```gdscript
var score: int = 0:
	set(value):
		score = value
		score_changed.emit(score)


func add(amount: int = 1) -> void:
	score += amount


func reset() -> void:
	score = 0
```

`set(value):` 块在每次给 `score` 赋值时自动执行。注意块里面要写 `score = value`，这里不会递归调用 setter。

</details>

## 常见错误与排查

| 现象 | 原因 | 解决 |
|---|---|---|
| 鼠标点了按钮之后，按一次空格分数加 2 | 刚点过的按钮还持有焦点。对一个有焦点的按钮来说，空格和回车是「确认」（内置动作 `ui_accept`），按钮又发了一次 `pressed` | 按钮的「Focus → Mode」设为 None。本课工程已经这么设了，你可以改回 All 复现这个问题 |
| 点按钮没反应，「输出」里有 `Error calling from signal 'pressed'` 和 `Method not found` | 编辑器连接指向的函数名和脚本里的不一致，通常是改了函数名或拼错 | 「节点」面板里右键那条连接 → 「断开」，重新连；或者把函数名改回去 |
| 运行报 `The InputMap action "add_scroe" doesn't exist` | 动作名拼错，或者没在项目设置里添加 | 对照「项目设置 → 输入映射」，大小写也要一致 |
| 报 `Signal 'pressed' is already connected` | 同一个信号在编辑器里连了一次，代码里又连了一次 | 只留一种 |
| 分数变了但 Label 不更新 | `Counter` 忘了 `emit`，或者 `Main` 忘了 `connect` | 检查 `score_changed.emit(score)` 和 `_ready` 里的 `connect` |
| 按 R 没反应 | 函数名不是正好的 `_unhandled_input`，Godot 靠名字识别回调 | 检查拼写，包括开头的下划线 |

## 下一课预告

第 03 课：**Timer 与 Tween**。给计数器加倒计时和连击判定，按钮按下时弹一下，分数变化时数字跳动。你会学到 `Timer` 节点的 `timeout` 信号，以及 Godot 的动画神器 `create_tween()`。
