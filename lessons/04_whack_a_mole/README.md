# 第 04 课：阶段小项目「打地鼠」

> 阶段 0 · 入门 ｜ 预计用时 90 分钟 ｜ 前置条件：第 01 到 03 课

## 本课目标

学完这一课，你能：

- 把一个会重复出现的东西做成**独立场景**，在另一个场景里实例化多份，改一处全部生效
- 让多个实例通过**带参数的信号**向上通知，由父节点统一处理
- 用 `randi_range()`、`randf()` 和 `pick_random()` 做随机，并避开"随机到不该选的东西"
- 用 `enum` 和 `match` 管理「准备 / 进行中 / 结束」三个状态，把界面切换集中到一个函数里
- 认识第一个容器节点 `GridContainer`，知道"容器排版比 `_ready` 晚"意味着什么
- 把前三课的节点、信号、输入、Timer、Tween 全部用上，做出第一个能拿给朋友玩的小游戏

## 最终效果

3×3 共 9 个洞。点「开始」或按空格后，每 0.8 秒随机一个空洞冒出地鼠，1.2 秒内点中得 1 分，否则它自己缩回去，算漏掉。30 秒后显示「时间到！得分 N，漏掉 M 只」和「再来一局」。地鼠冒头会弹一下，打中闪白缩回，逃跑缩一下。

![第 04 课运行效果](../../docs/images/04_preview.png)

## 核心概念

### 1. 独立场景：9 个一样的东西只做一次

9 个洞长得一样、行为一样。如果在主场景里复制 9 个 Button 再各挂一遍脚本，以后想改地鼠的颜色、停留时间、动画，就要改 9 遍。Godot 的做法：把地鼠做成一个独立场景 `mole.tscn`（根节点 Button + 一个 Timer + 脚本），然后在主场景里**实例化**它 9 次。实例和原场景是"链接"关系：改 `mole.tscn`，9 个实例一起变。

在 `.tscn` 文件里，一个实例只占一行：

```
[node name="Mole1" parent="Holes" instance=ExtResource("2_mole")]
```

它不记录按钮的大小、Timer 的时长、脚本，这些都在 `mole.tscn` 里。只有当你在主场景里单独改了某个实例的某个属性（检查器里会出现一个还原箭头），那个属性才会写进这一行下面，覆盖原场景的值。

这是 Godot 最核心的复用机制。以后玩家、敌人、子弹、道具、UI 面板全都是独立场景。本课在编辑器里手动实例化，第 05 课开始会在代码里用 `instantiate()` 动态生成。

### 2. 谁管什么：地鼠管自己，Main 管全局

`mole.gd` 只知道三件事：我现在是洞还是地鼠、什么时候该自己缩回去、冒头和被打时怎么动。它不知道分数、不知道回合、不知道其他 8 个洞的存在。`main.gd` 管回合开始结束、每隔多久让谁冒头、记分、切界面。

两边靠信号连起来，还是第 02 课的"向下调用、向上发信号"：Main 调 `mole.pop_up()` 和 `mole.go_down()`；地鼠发 `whacked` 和 `escaped`。信号把自己传出去 `signal whacked(mole: Mole)`，9 个实例连到 Main 的同一个函数，Main 想知道是哪只时直接用参数。

这样分的好处：地鼠场景可以单独打开、单独运行测试；换成别的玩法（打气球、切水果），Main 几乎不用改。

### 3. 随机

| 写法 | 结果 |
|---|---|
| `randi_range(1, 6)` | 1 到 6 的整数，两头都包含 |
| `randf_range(0.5, 2.0)` | 0.5 到 2.0 的小数 |
| `randf()` | 0 到 1 的小数，常用来做概率：`randf() < 0.15` 就是 15% |
| `数组.pick_random()` | 从数组里随机挑一个 |

Godot 4 启动时自动换随机种子，不用再写 `randomize()`。想让每次运行都一样（复现 bug）就在开头写 `seed(12345)`。

本课的随机有个讲究：**先过滤，再随机**。先把所有"空洞"收进一个新数组，再从里面 `pick_random()`。不要随机挑一个洞、发现它有地鼠就再挑：洞都满的时候会无限循环。先过滤，空了就跳过这一轮，永远不会卡死。

### 4. 状态：enum 和 match

游戏有三个阶段：还没开始、进行中、已结束。用 `enum State { READY, PLAYING, OVER }` 定义，`var state: State` 记录。为什么不用 `is_playing`、`is_over` 两个布尔？两个布尔有四种组合，其中"又在玩又结束了"是不该存在的；enum 保证同一时刻只有一个值。

```gdscript
match state:
	State.READY:
		start_button.text = "开始 (空格)"
	State.PLAYING:
		start_button.visible = false
```

`match` 是 GDScript 的多分支判断，比一串 `if elif` 清楚。本课把所有"界面长什么样"的改动都放进 `_set_state()`，切状态时调一次，就不会出现"忘了把按钮藏起来"这种漏。这是阶段 2 要学的状态机的雏形。

### 5. GridContainer：第一个容器

`Holes` 是一个 `GridContainer`，9 个地鼠是它的子节点。容器的工作是**替子节点决定位置和大小**：你只告诉它 3 列、间距 16，它自动排成 3×3。所以在容器里**不要手动改子节点的 `position`**，改了下一帧就被排回去。子节点想要多大，用 `custom_minimum_size` 告诉容器。

一个重要的时间点：容器排版发生在 `_ready` **之后**。所以 `mole.gd` 不能像第 03 课那样只在 `_ready` 里读一次 `size` 来设 `pivot_offset`，那时 `size` 还是 0。办法是连接 Control 的 `resized` 信号，每次大小变了就重设缩放中心。

阶段 2 会系统学各种容器（VBox、HBox、Margin、Center）和 Theme。现在只用 GridContainer 这一个。

### 6. 几个小知识点

- **`Array[Mole]`** 类型化数组，只能装 Mole。编辑器补全更准，放错东西立刻报错。`for mole: Mole in 数组` 给循环变量也标类型。
- **`action_mode`** Button 默认松开鼠标才算点击。打地鼠要手感，把它改成 Button Press，按下就算。
- **样式覆盖** 默认按钮是深灰色，`modulate` 只能把它变得更暗，染不出橙色。本课在代码里给按钮换一块白色圆角底（`StyleBoxFlat`），`modulate` 才能染出任何颜色。
- **`"%d，%d" % [a, b]`** 格式化多个值时把它们放进数组。
- **`maxi(a, b)` / `maxf(a, b)`** 整数版和浮点版的"取大"，练习里会用。

### 7. 开始和结束界面为什么重要

一打开就开始计时，玩家还没反应过来就输了；结束了没有结果和「再来一局」，玩家不知道自己玩得怎么样，也懒得再玩一次。「准备 → 玩 → 结算 → 再来」是所有游戏的基本循环。本课第一次把这个循环完整做出来，以后每个项目都有它。

## 动手操作：在编辑器里从零搭建

打开本课工程对照：

```bash
"/e/Tools/Godot_v4.7.2-stable_win64/Godot_v4.7.2-stable_win64.exe" --editor --path lessons/04_whack_a_mole
```

### 第 1 步：新建工程

项目管理器里「创建」，项目名 `my_whack_a_mole`，渲染器选「兼容」。

### 第 2 步：搭地鼠场景

1. 「场景 → 新建场景」，「场景」面板点「其他节点」，搜 `Button`，创建，根节点改名 `Mole`。
2. 检查器里改：Layout → Custom Minimum Size `160 × 110`；Focus → Mode `None`；Disabled 勾上；Action Mode 选 `Button Press`；Theme Overrides → Font Sizes → Font Size `28`。
3. 选中 `Mole`，Ctrl+A 添加子节点 `Timer`，改名 `UpTimer`，Wait Time `1.2`，One Shot 勾上。
4. Ctrl+S 保存为 `res://scenes/mole.tscn`。
5. 选中 `Mole`，「附加脚本」，路径 `res://scripts/mole.gd`，粘入「代码逐行讲解」里的 `mole.gd` 全文。

F6 单独运行这个场景：一块棕色圆角，这是洞的状态，因为 `_ready` 里调了 `go_down()`。

### 第 3 步：搭主场景

「场景 → 新建场景」，「2D 场景」，根节点改名 `Main`。按下表添加子节点：

| 节点名 | 类型 | 检查器里要改的属性 |
|---|---|---|
| `SpawnTimer` | `Timer` | Wait Time `0.8`；One Shot **不勾**；Autostart 不勾 |
| `RoundTimer` | `Timer` | Wait Time `30`；One Shot 勾上；Autostart 不勾 |
| `TitleLabel` | `Label` | Text `打地鼠`；Font Size `44`；Horizontal Alignment `Center` |
| `ScoreLabel` | `Label` | Text `得分：0`；Font Size `28` |
| `TimeLabel` | `Label` | Text `剩余 30.0 秒`；Font Size `28`；Horizontal Alignment `Right` |
| `Holes` | `GridContainer` | Columns `3`；Theme Overrides → Constants → H Separation `16`、V Separation `16` |
| `MessageLabel` | `Label` | Text `地鼠冒出来就点它。点「开始」或按空格`；Font Size `26`；Horizontal Alignment `Center` |
| `StartButton` | `Button` | Text `开始 (空格)`；Font Size `26`；Focus Mode `None` |

`SpawnTimer` 不勾 One Shot，所以它会每 0.8 秒响一次，一直响到被 `stop()`。位置在 Layout → Transform 里改，参考值：TitleLabel (0, 16) 宽 1152；ScoreLabel (24, 84) 宽 300；TimeLabel (828, 84) 宽 300；Holes (320, 140) 大小 512 × 362；MessageLabel (0, 516) 宽 1152；StartButton (456, 566) 大小 240 × 56。

Ctrl+S 保存为 `res://scenes/main.tscn`。

### 第 4 步：实例化 9 个地鼠

1. 选中 `Holes`。
2. 点「场景」面板顶部的链条图标「实例化子场景」（快捷键 Ctrl+Shift+A），选 `mole.tscn`。`Holes` 下面出现一个 `Mole`。
3. 选中这个 `Mole`，Ctrl+D 复制，重复 8 次，得到 `Mole2` 到 `Mole9`（第一个可以改名 `Mole1`，不改也行）。
4. 看 2D 视图：GridContainer 已经把它们排成 3×3，你一个位置都没填。

实例节点名字右边有一个小图标，点它直接打开 `mole.tscn`。试试改 `UpTimer` 的时长保存，回到主场景，9 个一起变。

### 第 5 步：配置输入映射

「项目 → 项目设置 → 输入映射」，添加 `start`，绑定空格。

### 第 6 步：给 Main 挂脚本

选中 `Main`，「附加脚本」，路径 `res://scripts/main.gd`，粘入全文。

### 第 7 步：运行测试

F5，第一次选主场景 `main.tscn`。依次试：

- 开局 9 个棕色洞，没有地鼠；时间显示 30.0，有「开始」按钮。
- 点「开始」或按空格：按钮消失，时间开始走，每 0.8 秒随机冒一只橙色地鼠，冒头时弹一下。
- 点中地鼠：闪白缩回，得分 +1。点空洞：没反应。
- 不管它：1.2 秒后自己缩回去。
- 30 秒到：所有地鼠缩回，显示「时间到！得分 N，漏掉 M 只」和「再来一局」。
- 点「再来一局」或按空格：归零重开。进行中按空格没反应。

### 第 8 步：调手感

现在你有了一个能玩的游戏，花 10 分钟当设计师：

- `mole.tscn` 里 `UpTimer` 改 0.8 秒，9 个洞全变难。
- `main.tscn` 里 `SpawnTimer` 改 0.4 秒，地鼠多得打不过来。
- `_play_pop()` 里把 `TRANS_BACK` 换成 `TRANS_ELASTIC`，看看哪个更像"冒出来"。

每改一个就 F5 玩一局。手感是调出来的，不是算出来的。

## 代码逐行讲解

### mole.gd

完整代码在 [scripts/mole.gd](scripts/mole.gd)：

```gdscript
class_name Mole
extends Button

signal whacked(mole: Mole)
signal escaped(mole: Mole)

const HOLE_COLOR: Color = Color(0.45, 0.33, 0.22)
const MOLE_COLOR: Color = Color(1.0, 0.78, 0.35)

var is_up: bool = false
var anim_tween: Tween

@onready var up_timer: Timer = $UpTimer


func _ready() -> void:
	pressed.connect(_on_pressed)
	up_timer.timeout.connect(_on_up_timer_timeout)
	resized.connect(_on_resized)
	_on_resized()
	_setup_style()
	go_down()


func pop_up() -> void:
	is_up = true
	disabled = false
	text = "地鼠"
	modulate = MOLE_COLOR
	up_timer.start()
	_play_pop()


func go_down() -> void:
	is_up = false
	disabled = true
	text = ""
	modulate = HOLE_COLOR
	up_timer.stop()


func _on_pressed() -> void:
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


func _setup_style() -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color.WHITE
	style.set_corner_radius_all(12)
	for style_name: String in ["normal", "hover", "pressed", "disabled"]:
		add_theme_stylebox_override(style_name, style)
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		add_theme_color_override(color_name, Color(0.3, 0.15, 0.0))


func _new_anim() -> Tween:
	if anim_tween and anim_tween.is_valid():
		anim_tween.kill()
	anim_tween = create_tween()
	return anim_tween


func _play_pop() -> void:
	var tween: Tween = _new_anim()
	tween.tween_property(self, "scale", Vector2.ONE, 0.2) \
		.from(Vector2(0.6, 0.6)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _play_hit() -> void:
	var tween: Tween = _new_anim()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate", HOLE_COLOR, 0.25).from(Color.WHITE)
	tween.tween_property(self, "scale", Vector2.ONE, 0.25).from(Vector2(1.3, 1.3))


func _play_escape() -> void:
	var tween: Tween = _new_anim()
	tween.tween_property(self, "scale", Vector2(0.8, 0.8), 0.08)
	tween.tween_property(self, "scale", Vector2.ONE, 0.12)
```

**`class_name Mole` / `extends Button`** 地鼠本身就是一个按钮，点击、禁用、样式都是现成的。注册成全局类 `Mole` 之后，Main 才能写 `Array[Mole]` 和 `mole: Mole`。

**`signal whacked(mole: Mole)`** 两个信号都把自己传出去。9 个实例连到 Main 的同一个函数，Main 靠参数区分是哪只。

**`var is_up`** 给 Main 挑洞时过滤用。`disabled` 也能表示这个状态，但读一个专门的布尔比"反过来理解 disabled"清楚。

**`pressed.connect(_on_pressed)`** 连接自己的信号，不用 `$` 也不用前缀。

**`resized.connect(_on_resized)` 加 `_on_resized()`** 先手动调一次，再连信号。容器排版时 `size` 变了会再调一次，缩放中心就跟上了。

**`pop_up()` / `go_down()`** 状态的全部改动集中在这两个函数里：文字、颜色、能不能点、计时器。不会出现"文字变了颜色没变"。`disabled` 同时控制外观和能不能点，一个属性两件事。

**`if not is_up: return`** disabled 的按钮本来就收不到点击，这一句是保险。防御性的一行换来"状态乱了也不会多记分"。

**`_setup_style()`** 新建一个 `StyleBoxFlat`，白底、圆角 12，覆盖按钮四个状态的样式；文字颜色换成深棕。`add_theme_stylebox_override` 和第 02 课的 `add_theme_color_override` 是一家。

**`_new_anim()`** 第 03 课的防叠加包成了一个函数，三段动画共用。`_play_hit()` 里 `go_down()` 已经把 `modulate` 设成了棕色，所以要 `.from(Color.WHITE)` 指定从白色开始。

### main.gd

完整代码在 [scripts/main.gd](scripts/main.gd)，关键段落：

```gdscript
enum State { READY, PLAYING, OVER }

var state: State = State.READY
var moles: Array[Mole] = []
```
三个状态，一个类型化数组。`moles` 在 `_ready` 里填。

```gdscript
for mole: Mole in holes.get_children():
	moles.append(mole)
	mole.whacked.connect(_on_mole_whacked)
	mole.escaped.connect(_on_mole_escaped)
```
Main 不需要知道有几个洞。`get_children()` 拿到 `Holes` 的所有子节点，逐个收进数组、连信号。以后加到 16 个洞，这段代码一个字不改。

```gdscript
var score: int = 0:
	set(value):
		score = value
		score_label.text = "得分：%d" % score
```
第 02 课 Counter 的套路：赋值自动刷新显示。这次 Main 自己存分数，没有单独的 Counter，因为这个游戏的数据只有两个数，拆出去反而绕。什么时候该拆，看第 02 课的"数据和显示分离"：数据多了、或者有别的节点也要用它，就拆。

```gdscript
func _on_spawn_timer_timeout() -> void:
	var idle_moles: Array[Mole] = []
	for mole in moles:
		if not mole.is_up:
			idle_moles.append(mole)
	if idle_moles.is_empty():
		return
	var mole: Mole = idle_moles.pick_random()
	mole.pop_up()
```
先过滤再随机。`SpawnTimer` 每 0.8 秒调一次这个函数。

```gdscript
func _on_round_timer_timeout() -> void:
	spawn_timer.stop()
	for mole in moles:
		mole.go_down()
	_set_state(State.OVER)
```
顺序有讲究：先停出怪计时器，否则它可能在结束之后又冒一只；再把露头的地鼠收回去（直接 `go_down()`，不发 `escaped`，不算漏掉）；最后切界面。

```gdscript
func _set_state(new_state: State) -> void:
	state = new_state
	match state:
		State.READY:
			time_label.text = "剩余 %.1f 秒" % round_timer.wait_time
			...
```
READY 状态的时间文字从 `RoundTimer` 的 `wait_time` 读，所以检查器里改时长，开局显示自动跟着变，不用改两处。

```gdscript
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("start") and state != State.PLAYING:
		_start_round()
```
空格和按钮共用 `_start_round()`。`state != State.PLAYING` 同时覆盖了 READY 和 OVER 两种情况。

### 场景文件里的实例

打开 [scenes/main.tscn](scenes/main.tscn)：

```
[ext_resource type="PackedScene" path="res://scenes/mole.tscn" id="2_mole"]

[node name="Holes" type="GridContainer" parent="."]
...
columns = 3

[node name="Mole1" parent="Holes" instance=ExtResource("2_mole")]
[node name="Mole2" parent="Holes" instance=ExtResource("2_mole")]
```

`mole.tscn` 作为 `PackedScene` 类型的外部资源被引用，每个实例一行 `instance=ExtResource(...)`，没有 `type=`，因为类型由原场景决定。

## 练习题

1. **改参数，不写代码。** `mole.tscn` 里把 `UpTimer` 的 Wait Time 改成 0.8，`main.tscn` 里把 `SpawnTimer` 改成 0.5、`RoundTimer` 改成 20。运行：9 个洞一起变快，开局的「剩余 20.0 秒」也自动对了。想一想为什么 `TimeLabel` 不用手改。
2. **漏掉扣分。** 地鼠逃走时扣 1 分，但分数最低是 0。提示：`maxi(a, b)`。
3. **越打越快。** 每打中一只，`SpawnTimer` 的等待时间减 0.03 秒，最短 0.3 秒；重开回合恢复原值。提示：第 03 课练习 3 的套路，原值在 `_ready` 里从检查器读；没勾 One Shot 的 Timer 改了 `wait_time`，下一轮生效。
4. **连击。** 连续打中不漏，连击 +1；漏掉一只，连击归零；连击达到 3 以上时每次打中 +2 分。进行中用 `MessageLabel` 显示「连击 xN」，漏掉时清空。
5. **挑战：金色地鼠。** 每次冒头有 15% 的概率是金鼠：文字「金鼠」、金黄色、停留时间减半、打中 +3 分。提示：概率用 `randf()`；给 Mole 加一个 `points` 变量，冒头时决定值几分，Main 加分时读它；`up_timer.start(秒)` 会改掉 `wait_time`（第 03 课的坑），所以原始停留时间要在 `_ready` 里记下来。

<details>
<summary>参考答案</summary>

**1.** 三个 Timer 各改一处。`TimeLabel` 不用改，因为 `_set_state(State.READY)` 里的文字是从 `round_timer.wait_time` 读的：同一个数只放一个地方，另一处就永远不会对不上。

**2.** `main.gd`：

```gdscript
func _on_mole_escaped(_mole: Mole) -> void:
	misses += 1
	score = maxi(0, score - 1)
```

`maxi` 是整数版的"取大"，`maxi(0, -1)` 得 0。分数是 `int`，所以用 `maxi` 不用 `maxf`。

**3.** `main.gd` 加一个变量，改三个函数：

```gdscript
## SpawnTimer 在检查器里设的原始间隔，重开时恢复
var spawn_base: float


func _ready() -> void:
	# 其他不变，末尾加：
	spawn_base = spawn_timer.wait_time


func _start_round() -> void:
	# round_timer.start() 之前加：
	spawn_timer.wait_time = spawn_base


func _on_mole_whacked(_mole: Mole) -> void:
	score += 1
	spawn_timer.wait_time = maxf(0.3, spawn_timer.wait_time - 0.03)
```

没勾 One Shot 的 Timer 每轮响完会用**当时的** `wait_time` 开始下一轮，所以中途改它不会打断正在数的这一轮，下一轮才变短。打 17 只之后到达最短 0.3 秒。

**4.** `main.gd`：

```gdscript
var combo: int = 0


func _start_round() -> void:
	# 末尾加：
	combo = 0


func _on_mole_whacked(_mole: Mole) -> void:
	combo += 1
	score += 2 if combo >= 3 else 1
	message_label.text = "连击 x%d" % combo


func _on_mole_escaped(_mole: Mole) -> void:
	misses += 1
	combo = 0
	message_label.text = ""
```

`2 if combo >= 3 else 1` 是第 03 课见过的三元写法。这里不需要第 03 课的 ComboTimer，因为"漏掉"本身就是连击中断的信号，地鼠逃走时 `escaped` 会来。

**5.** `mole.gd` 加一个常量、三个变量，改 `_ready` 和 `pop_up`：

```gdscript
const GOLD_COLOR: Color = Color(1.0, 0.9, 0.2)

## 每次冒头是金鼠的概率
@export var golden_chance: float = 0.15

## 这只打中值几分，冒头时决定
var points: int = 1
## UpTimer 在检查器里设的停留时间。start(秒) 会改掉 wait_time，所以要记住原始值
var base_up_time: float


func _ready() -> void:
	# 其他不变，末尾加：
	base_up_time = up_timer.wait_time


func pop_up() -> void:
	var golden: bool = randf() < golden_chance
	is_up = true
	disabled = false
	points = 3 if golden else 1
	text = "金鼠" if golden else "地鼠"
	modulate = GOLD_COLOR if golden else MOLE_COLOR
	up_timer.start(base_up_time * 0.5 if golden else base_up_time)
	_play_pop()
```

`main.gd` 只改一个函数，参数名去掉下划线，因为现在用到它了：

```gdscript
func _on_mole_whacked(mole: Mole) -> void:
	score += mole.points
```

是不是金鼠由地鼠自己决定，Main 只问"你值几分"。这就是第 2 节说的分工：以后加银鼠、炸弹鼠，Main 还是这一行。`golden_chance` 是 `@export`，在 `mole.tscn` 的检查器里能调。

</details>

## 常见错误与排查

| 现象 | 原因 | 解决 |
|---|---|---|
| 地鼠冒头时往右下方放大 | `pivot_offset` 还是 (0, 0)：只在 `_ready` 里设了一次，那时容器还没排版，`size` 是 0 | 连接 `resized` 信号，在回调里设 `pivot_offset = size / 2.0` |
| 9 个地鼠挤在左上角一坨 | 它们不是 `Holes` 的子节点，或者 `Holes` 不是 GridContainer | 「场景」面板里拖到 `Holes` 下面 |
| 报 `Trying to assign value of type 'Label' to a variable of type 'Mole'` | `Holes` 下面混进了别的节点 | `Holes` 下面只放 `mole.tscn` 的实例 |
| 点地鼠没反应 | `pop_up()` 里没把 `disabled` 改回 false；或 `pressed` 没连 | 对照 `mole.gd` |
| 一直没地鼠冒出来 | `SpawnTimer` 勾了 One Shot，只响一次；或 `_start_round()` 里没 `start()` | 取消 One Shot |
| 报 `Can't take value from empty array` | 洞都满了还调 `pick_random()` | 先 `is_empty()` 判断 |
| 时间到了地鼠还在，还能点 | 结束时没把地鼠收回去 | `_on_round_timer_timeout()` 里遍历 `go_down()` |
| 改了 `mole.tscn`，主场景里某一个没变 | 那个实例的这个属性被单独改过，检查器里有还原箭头 | 点还原箭头 |
| 空格没反应 | 输入映射里动作名不是 `start`；或在进行中按的 | 检查拼写；进行中按空格本来就无效 |
| 地鼠颜色是深灰的 | `_setup_style()` 没调，默认样式染不亮 | `_ready` 里调它 |

## 下一课预告

阶段 0 到此结束。第 05 课进入阶段 1：**Sprite2D 与 AnimatedSprite2D**。导入像素图、给工程做像素风设置、切精灵表、播放帧动画，做出一个会跑会跳会转身的小人。之后几课会一步步做出阶段 1 的小项目「躲避球」。
