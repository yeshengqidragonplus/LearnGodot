# 第 03 课：Timer 与 Tween，让画面活起来

> 阶段 0 · 入门 ｜ 预计用时 60 分钟 ｜ 前置条件：第 02 课

## 本课目标

学完这一课，你能：

- 用 `Timer` 节点做倒计时和"间隔判定"，看懂 `wait_time`、`one_shot`、`autostart`、`start()`、`time_left` 和 `timeout` 信号
- 知道什么时候用 `Timer` 节点，什么时候用一行 `await get_tree().create_timer()`
- 用 `create_tween()` 让任何属性在一段时间内平滑变化，并选对缓动曲线
- 把几段动画串起来或叠起来，在动画结束时调用函数
- 避开两个新手坑：Tween 叠加，以及 Control 节点绕左上角缩放

## 最终效果

10 秒限时点击。连续点击不间断就有连击，每 5 连击额外 +5。按钮按下会弹一下，分数变化时数字跳一下并闪黄。时间到后「时间到！最终分数 N」从上方滑入，停一下，出现「再来一局」，点它或按 R 重开。

![第 03 课运行效果](../../docs/images/03_preview.png)

## 核心概念

### 1. Timer 节点：会倒数的闹钟

`Timer` 是一个普通节点，挂在哪个节点下面都行。它只做一件事：从 `wait_time` 倒数到 0，然后发出 `timeout` 信号。检查器里三个常用开关：Wait Time 倒数几秒；One Shot 勾上响一次就停，不勾响完自动再来一轮；Autostart 勾上进入场景树就自动开始。代码里 `start()` 开始、`stop()` 停下、`time_left` 看还剩几秒。

**正在倒数时再调一次 `start()`，会从头重新数。** 这是本课连击判定的全部秘密：每次加分都让 `ComboTimer` 重新 `start()`，只要你点得够快它永远到不了 0；一旦 0.8 秒没人点，它超时，连击归零。以后的无敌时间、技能冷却、连招判定都是这一招。

**为什么不在 `_process` 里自己累加秒数？** 第 01 课就是那么做的，也没错。但 Timer 的时长能在检查器里调、能随时开始和停止、到点用信号通知，游戏暂停时它也会跟着停。逻辑不会散落在 `_process` 的一堆 `if` 里。

### 2. 只想等一下：`await get_tree().create_timer()`

```gdscript
await get_tree().create_timer(1.0).timeout
print("1 秒过去了")
```

`create_timer()` 创建的不是节点，用完自动销毁。`await` 的意思是"这个函数先暂停，等这个信号来了再往下走"，期间游戏照常运行，不会卡住。一次性延时用它；需要可调、可取消、可重复的计时用 Timer 节点。练习 4 会用到。

### 3. Tween：让属性从 A 平滑变到 B

```gdscript
var tween: Tween = create_tween()
tween.tween_property(add_button, "scale", Vector2(0.9, 0.9), 0.05)
```

这两行的意思：让 `add_button` 的 `scale` 在 0.05 秒内从当前值变到 (0.9, 0.9)，中间每一帧的值 Tween 帮你算。`position`、`rotation_degrees`、`modulate`、`size`，检查器里能看到的数值属性都能这么动。

**为什么不在 `_process` 里手算？** 可以，但你要自己记时间、自己插值、自己判断结束、自己处理被打断。Tween 三行顶三十行，还自带缓动曲线。它属于创建它的节点，节点被释放时自动停，不会出现"节点没了动画还在改它"的错误。

### 4. 缓动：同样 0.3 秒，走法不一样

`tween_property()` 返回一个补间器，可以接着在它上面设曲线：

```gdscript
tween.tween_property(add_button, "scale", Vector2.ONE, 0.25) \
	.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
```

行末的反斜杠 `\` 表示下一行是这一行的继续，只是为了别写得太长。`set_trans()` 选曲线形状，`set_ease()` 选方向：

| 写法 | 感觉 | 用在哪 |
|---|---|---|
| `TRANS_SINE` | 柔和 | 拿不准就用它 |
| `TRANS_BACK` | 冲过头再回来 | 数字跳动 |
| `TRANS_ELASTIC` | 弹簧，来回震几下 | 按钮弹回 |
| `TRANS_BOUNCE` | 球落地那种弹跳 | 掉落物 |
| `EASE_OUT` | 开头快，结尾慢 | 出现、到达。UI 反馈九成用它 |
| `EASE_IN` | 开头慢，结尾快 | 消失、离开 |

还有 QUAD、CUBIC、EXPO 等，都是"越来越急"的不同程度。第 8 步会让你换着试。

### 5. 串起来、叠起来

一个 Tween 可以排很多步，默认一步做完再做下一步。`tween.parallel()` 让下一步和上一步同时跑；`tween.set_parallel(true)` 之后加的步骤全部同时跑，`set_parallel(false)` 改回顺序。`tween_interval(0.4)` 空等 0.4 秒；`tween_callback(函数)` 轮到它时调用函数，传函数本身，不加括号。属性名写成 `"modulate:a"` 只动一个分量；`.from(值)` 指定起点，不写就从当前值开始。本课 `_show_result()` 把这些全用了一遍。

### 6. 两个坑：叠加与缩放中心

**叠加。** 快速点两下，第一下的弹跳还没播完，第二下又创建了一个 Tween，两个同时在改 `scale`，画面就会抖或者卡在半路。解决办法：把 Tween 存进变量，新建之前先把旧的 `kill()`。对已经播完的 Tween 调 `kill()` 不会报错，往它上面继续加步骤才会，所以每次动画都要 `create_tween()` 新建。

**缩放中心。** Control 节点（Label、Button 这些）默认绕自己的左上角缩放，放大时往右下方长，看着像歪了。把 `pivot_offset` 设成 `size / 2.0` 就绕中心了。Node2D 家族没这个问题。

### 7. 为什么要做这些动画？

同样的功能，有反馈和没反馈的手感完全不同。按钮弹一下、数字跳一下、结果滑进来，都是在告诉玩家"你的操作被接收了"。这类东西叫 game feel，成本很低、收益很大。养成习惯：每个玩家操作，至少给一个视觉反馈。

## 动手操作：在编辑器里从零搭建

打开本课工程对照：

```bash
"/e/Tools/Godot_v4.7.2-stable_win64/Godot_v4.7.2-stable_win64.exe" --editor --path lessons/03_timer_and_tween
```

### 第 1 步：新建工程

项目管理器里「创建」，项目名 `my_timer_tween`，渲染器选「兼容」。

### 第 2 步：搭场景

「场景」面板点「2D 场景」，根节点改名 `Main`。按下表添加子节点。注意 `ComboTimer` 要先选中 `Counter` 再按 Ctrl+A，它是 `Counter` 的子节点：

| 节点名 | 类型 | 父节点 | 检查器里要改的属性 |
|---|---|---|---|
| `Counter` | `Node` | Main | 无 |
| `ComboTimer` | `Timer` | **Counter** | Wait Time `0.8`；One Shot 勾上 |
| `RoundTimer` | `Timer` | Main | Wait Time `10`；One Shot 勾上；Autostart 勾上 |
| `ScoreLabel` | `Label` | Main | Text `分数：0`；Font Size `48` |
| `TimeLabel` | `Label` | Main | Text `剩余 10.0 秒`；Font Size `28` |
| `ComboLabel` | `Label` | Main | Text `连击 x0`；Font Size `28` |
| `AddButton` | `Button` | Main | Text `点我 +1`；Font Size `28`；Focus → Mode `None` |
| `ResultLabel` | `Label` | Main | Text `时间到！`；Font Size `36`；点节点名右边的眼睛图标隐藏 |
| `RestartButton` | `Button` | Main | Text `再来一局 (R)`；Font Size `28`；Focus Mode `None`；同样隐藏 |
| `HintLabel` | `Label` | Main | Text `空格或点按钮加分。10 秒内尽量多点，连续点击不间断就有连击，每 5 连击额外 +5。`；Font Size `22` |

隐藏的节点在编辑器里还能选中编辑，只是运行时不显示。位置在检查器「Layout → Transform」里改，参考值：ScoreLabel (24, 24)，TimeLabel (24, 110)，ComboLabel (24, 150)，AddButton (24, 220) 大小 240 × 60，ResultLabel (24, 320) 宽 700，RestartButton (24, 400) 大小 240 × 60，HintLabel 放底部。

Ctrl+S 保存为 `res://scenes/main.tscn`。

### 第 3 步：配置输入映射

「项目 → 项目设置 → 输入映射」，添加 `add_score` 绑定空格，`restart` 绑定 R。做法和第 02 课一样。

### 第 4 步：写 counter.gd

选中 `Counter`，「附加脚本」，路径 `res://scripts/counter.gd`，粘入「代码逐行讲解」里的 `counter.gd` 全文。注意它在 `_ready` 里用代码连接了 `ComboTimer` 的 `timeout`。

### 第 5 步：给 Main 挂脚本

选中 `Main`，「附加脚本」，路径 `res://scripts/main.gd`。先只写 `# ---------- 下面全是动画 ----------` 之前的部分，三个动画函数先各写一行 `pass` 占位（`pass` 的意思是"什么都不做"，函数体不能为空）。`_show_result()` 里暂时直接把 `result_label` 和 `restart_button` 的 `visible` 设为 true。保存。

### 第 6 步：在编辑器里连接 RoundTimer 的信号

1. 选中 `RoundTimer`，右侧切到「节点」标签。
2. 双击 `timeout()`，目标选 `Main`，接收方法保持 `_on_round_timer_timeout`，点「连接」。
3. 编辑器跳到 `main.gd`。如果它生成了一个新的空函数，删掉它，你已经粘进去一个同名的了，只能有一个。

### 第 7 步：运行测试

F5，第一次选主场景 `main.tscn`。依次试：

- 时间从 10.0 往下走。
- 快速点按钮，连击往上涨，第 5、10 下多加 5 分。
- 停 1 秒不点，连击归零，分数不变。
- 10 秒到，按钮变灰，出现「时间到！最终分数 N」和「再来一局」。
- 点「再来一局」或按 R，一切归零重新计时。

这一步能跑通，说明 Timer 和信号都对了。先把逻辑跑对再加动画，两类问题才不会混在一起。

### 第 8 步：加动画，边加边试

把三个 `pass` 函数依次换成「代码逐行讲解」里的完整版，每换一个就 F5 看一次：按钮弹跳、分数跳动、结果滑入。别忘了 `_ready()` 里那两行 `pivot_offset`。

都好了之后做个实验：把 `_bounce_button()` 里的 `TRANS_ELASTIC` 换成 `TRANS_BOUNCE`、`TRANS_BACK`、`TRANS_SINE` 各跑一次，再把 `EASE_OUT` 换成 `EASE_IN` 看看。两分钟的实验比看十遍表格有用。

## 代码逐行讲解

### counter.gd

完整代码在 [scripts/counter.gd](scripts/counter.gd)：

```gdscript
class_name Counter
extends Node

signal score_changed(new_score: int)
signal combo_changed(new_combo: int)

@export var combo_every: int = 5
@export var combo_bonus: int = 5

var score: int = 0:
	set(value):
		score = value
		score_changed.emit(score)

var combo: int = 0:
	set(value):
		combo = value
		combo_changed.emit(combo)

@onready var combo_timer: Timer = $ComboTimer


func _ready() -> void:
	combo_timer.timeout.connect(_on_combo_timer_timeout)


func add(amount: int = 1) -> void:
	combo += 1
	var gained: int = amount
	if combo % combo_every == 0:
		gained += combo_bonus
	score += gained
	combo_timer.start()


func reset() -> void:
	combo_timer.stop()
	combo = 0
	score = 0


func _on_combo_timer_timeout() -> void:
	combo = 0
```

**`signal combo_changed(new_combo: int)`** 和第 02 课的 `score_changed` 一样，`combo` 也用 setter 发信号。Counter 依然只管数据，不碰界面。

**`@onready var combo_timer: Timer = $ComboTimer`** `ComboTimer` 是 `Counter` 的子节点，所以在这里用 `$ComboTimer` 就能拿到。`Main` 完全不知道它的存在，Counter 自己管自己的时间。

**`combo_timer.timeout.connect(_on_combo_timer_timeout)`** 用代码连接 Timer 的 `timeout`。超时就把连击归零。

**`if combo % combo_every == 0`** `%` 是取余数，`combo % 5 == 0` 就是"连击是 5 的倍数"。先把这次一共得多少分算进 `gained`，最后一次性 `score += gained`，这样 `score_changed` 只发一次，Label 只跳一次。

**`combo_timer.start()`** 连击判定的核心：每次加分都让计时器从头数。

**`combo_timer.stop()`** 重置时先停计时器。不停的话，它可能在你清零之后才超时，又把 `combo` 设一次 0。养成习惯：重置状态时把相关的计时器一起停掉。

### main.gd

完整代码在 [scripts/main.gd](scripts/main.gd)，关键段落：

```gdscript
func _process(_delta: float) -> void:
	time_label.text = "剩余 %.1f 秒" % round_timer.time_left
	if Input.is_action_just_pressed("add_score") and not add_button.disabled:
		_on_add_button_pressed()
```
`time_left` 每帧读一次，显示倒计时。空格和按钮走同一个函数，这样键盘也有弹跳动画。`not add_button.disabled` 保证回合结束后空格也无效，和按钮变灰保持一致。

```gdscript
func _on_round_timer_timeout() -> void:
	add_button.disabled = true
	result_label.text = "时间到！最终分数 %d" % counter.score
	_show_result()
```
这是第 6 步在编辑器里连的函数。`disabled = true` 让按钮变灰且不响应点击。

```gdscript
func _start_round() -> void:
	counter.reset()
	result_label.visible = false
	restart_button.visible = false
	add_button.disabled = false
	round_timer.start()
```
重开回合。它同时连在 `RestartButton.pressed` 上，也被 `_unhandled_input` 里的 R 键调用。两个入口，一份逻辑。

```gdscript
func _bounce_button() -> void:
	if button_tween and button_tween.is_valid():
		button_tween.kill()
	button_tween = create_tween()
	button_tween.tween_property(add_button, "scale", Vector2(0.9, 0.9), 0.05)
	button_tween.tween_property(add_button, "scale", Vector2.ONE, 0.25) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
```
前两行是防叠加：上一次的弹跳还没播完就先杀掉。然后两步顺序执行，0.05 秒缩到 90%，再 0.25 秒用弹簧曲线弹回 100%。`Vector2.ONE` 就是 `Vector2(1, 1)`。

```gdscript
	score_tween.parallel().tween_property(score_label, "modulate", Color.WHITE, 0.3) \
		.from(Color.YELLOW)
```
`_punch_score_label()` 的最后一步。`parallel()` 让它和上一步"缩回"同时跑：颜色从黄变回白。`modulate` 是节点的整体染色，`Color.WHITE` 等于不染。`.from(Color.YELLOW)` 指定起点，不写的话起点是当前颜色（白），从白变白等于没动。

```gdscript
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(result_label, "modulate:a", 1.0, 0.4)
	tween.tween_property(result_label, "position:y", RESULT_Y, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.set_parallel(false)
	tween.tween_interval(0.4)
	tween.tween_callback(restart_button.show)
```
`_show_result()` 的主体。淡入和下滑并行 0.4 秒，改回顺序，空等 0.4 秒，最后调 `restart_button.show` 让按钮出现。`RESULT_Y` 是脚本开头用 `const` 声明的常量，文字从它上方 40 像素滑下来。这个 Tween 没存变量，因为一局只会触发一次，不会叠加。

### Timer 和连接在场景文件里长什么样

打开 [scenes/main.tscn](scenes/main.tscn)：

```
[node name="ComboTimer" type="Timer" parent="Counter"]
wait_time = 0.8
one_shot = true
```

`parent="Counter"` 说明它是 `Counter` 的子节点。只有和默认值不同的属性才会写进文件，所以没勾 Autostart 的 `ComboTimer` 没有那一行。最后一行的 `[connection ...]` 是第 6 步在编辑器里连的 `timeout`，和第 02 课的按钮连接是一回事。

## 练习题

1. **改时长，不写代码。** 在检查器里把 `RoundTimer` 的 Wait Time 改成 5，`ComboTimer` 改成 0.4，感受连击变难。记得把 `HintLabel` 的文字也改对。
2. **最后 3 秒变红。** 剩余时间小于 3 秒时 `TimeLabel` 变红，重开后恢复。提示：第 02 课练习 2 用过的 `add_theme_color_override`。
3. **连击越高，窗口越短。** 连击每多 1 次，`ComboTimer` 的等待时间减 0.05 秒，最短 0.3 秒，重开时恢复 0.8。提示：`start()` 开始时会读当前的 `wait_time`。`maxf(a, b)` 返回两个浮点数里大的那个。
4. **开场倒数。** 游戏开始先显示「3」「2」「1」「开始！」各 1 秒，然后才开始计时。提示：取消 `RoundTimer` 的 Autostart，在 `_ready` 里用 `await`，倒数文字借用 `ResultLabel` 显示。
5. **挑战：连击中断抖一下。** 连击从 3 以上掉到 0 时，`ComboLabel` 左右抖动一下。提示：要记住上一次的连击数和 Label 原本的 x 坐标，用 `for` 循环往 Tween 里加四步。

<details>
<summary>参考答案</summary>

**1.** 检查器里改两个 Timer 的 Wait Time，再改 HintLabel 的 Text。这题是让你体会：时长放在节点属性里而不是写死在代码里，调起来有多快。

**2.** `_process` 里加：

```gdscript
	if round_timer.time_left < 3.0 and not round_timer.is_stopped():
		time_label.add_theme_color_override("font_color", Color.RED)
	else:
		time_label.remove_theme_color_override("font_color")
```

加 `not round_timer.is_stopped()` 是因为回合结束后 `time_left` 是 0，也小于 3，不加的话结束后一直是红的。

**3.** `counter.gd` 的 `add()` 里，`combo_timer.start()` 之前加一行；`reset()` 里恢复：

```gdscript
	combo_timer.wait_time = maxf(0.3, 0.8 - combo * 0.05)
	combo_timer.start()
```

```gdscript
func reset() -> void:
	combo_timer.stop()
	combo_timer.wait_time = 0.8
	combo = 0
	score = 0
```

也可以直接写 `combo_timer.start(maxf(0.3, 0.8 - combo * 0.05))`。注意带参数的 `start(秒)` 不是"临时用一次"，它会把 `wait_time` 也改成这个值，所以 `reset()` 里恢复 0.8 那一行照样不能少。

本课工程里用的是更稳一点的写法：不把 0.8 写死，`_ready` 里把检查器中的 Wait Time 记下来，重开时恢复这个值；0.05 和 0.3 也改成 `@export`，能在检查器里调。

```gdscript
@export var combo_window_step: float = 0.05
@export var combo_window_min: float = 0.3
var combo_window_base: float


func _ready() -> void:
	combo_timer.timeout.connect(_on_combo_timer_timeout)
	combo_window_base = combo_timer.wait_time
```

`add()` 里改成 `maxf(combo_window_min, combo_window_base - combo * combo_window_step)`，`reset()` 里改成 `combo_timer.wait_time = combo_window_base`。原因：练习 1 刚让你在检查器里把 ComboTimer 改成 0.4，如果代码里又写死 0.8，第一局是 0.4、重开后变成 0.8，两边打架。规则：同一个数只放在一个地方。

**4.** 取消 `RoundTimer` 的 Autostart。`main.gd` 的 `_ready` 末尾加三行，再加一个函数：

```gdscript
	add_button.disabled = true
	await _play_countdown()
	add_button.disabled = false
	round_timer.start()


func _play_countdown() -> void:
	result_label.visible = true
	for text in ["3", "2", "1", "开始！"]:
		result_label.text = text
		await get_tree().create_timer(1.0).timeout
	result_label.visible = false
```

`_play_countdown()` 里有 `await`，所以调用它的地方也要 `await`，否则 `_ready` 不会等它。用 `tween_callback` 加 `tween_interval` 也能写，有兴趣可以试。

**5.** `main.gd` 里加两个变量，`_ready` 里记下原始 x，改 `_on_counter_combo_changed`，再加一个函数：

```gdscript
var last_combo: int = 0
var combo_label_x: float


func _ready() -> void:
	# 其他不变，末尾加：
	combo_label_x = combo_label.position.x


func _on_counter_combo_changed(new_combo: int) -> void:
	combo_label.text = "连击 x%d" % new_combo
	combo_label.modulate.a = 1.0 if new_combo > 0 else 0.4
	if new_combo == 0 and last_combo >= 3:
		_shake_combo_label()
	last_combo = new_combo


func _shake_combo_label() -> void:
	var tween: Tween = create_tween()
	for offset in [8.0, -8.0, 4.0, 0.0]:
		tween.tween_property(combo_label, "position:x", combo_label_x + offset, 0.04)
```

四步顺序执行：右 8、左 8、右 4、回原位，每步 0.04 秒。抖动是最常用的"坏事发生了"反馈，以后受伤、失败都会用。

</details>

## 常见错误与排查

| 现象 | 原因 | 解决 |
|---|---|---|
| 按钮弹跳时往右下方歪 | Control 默认绕左上角缩放 | `_ready` 里 `add_button.pivot_offset = add_button.size / 2.0` |
| 快速连点时按钮抖动或卡在半大不小 | 多个 Tween 同时改同一个属性 | 把 Tween 存进变量，新建前先 `kill()` |
| 报 `Tween invalid. Either finished, or created outside scene tree` | 往一个已经播完的 Tween 上继续加 `tween_property` | 每次动画都 `create_tween()` 新建一个 |
| 回合永远不结束 | `RoundTimer` 没勾 Autostart，代码里也没 `start()` | 勾上 Autostart |
| 时间到了但什么都没发生 | 第 6 步连接时生成了第二个 `_on_round_timer_timeout`，或者目标选错了节点 | 脚本里只留一个；「节点」面板里确认连接指向 `Main` |
| 报 `Node not found: "ComboTimer"` | 它被加到了 `Main` 下面而不是 `Counter` 下面 | 「场景」面板里把它拖到 `Counter` 下 |
| 「再来一局」和结果文字同时出现，没有等 | `set_parallel(true)` 之后忘了 `set_parallel(false)` | 加回去 |
| 调试时写了一次 `round_timer.start(3)`，之后每一局都只剩 3 秒 | 带参数的 `start(秒)` 会把 `wait_time` 改掉，不是临时的 | 用完把 `wait_time` 改回来，或者只改检查器里的 Wait Time |

## 下一课预告

第 04 课：**阶段小项目「打地鼠」**。目标在随机位置冒出来、限时消失、点中得分，有开始和结束界面。把前三课的节点、信号、输入、Timer、Tween 全部用上，做出第一个能拿给朋友玩的小游戏。
