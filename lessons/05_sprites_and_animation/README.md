# 第 05 课：Sprite2D 与 AnimatedSprite2D：精灵与帧动画

> 阶段 1 · 2D 核心 ｜ 预计用时 75 分钟 ｜ 前置条件：第 01 到 04 课

## 本课目标

学完这一课，你能：

- 把图片导入 Godot，知道 `.import` 文件是什么、为什么不能删
- 给工程做**像素风三件套**设置：小视口、整体放大、Nearest 过滤，并解释默认设置为什么会糊
- 用 `Sprite2D` 显示一张图、切一张**精灵表**、用 Region + Repeat 平铺地面
- 用 `AnimatedSprite2D` + `SpriteFrames` 做出 idle / run / jump 三套帧动画，在代码里切换它们
- 用 `flip_h` 翻转朝向，用树序和 `z_index` 决定谁挡住谁
- 让帧动画和第 03 课的 Tween 配合：一个换图，一个挪位置

## 最终效果

一块 384×216 的像素世界被放大 3 倍显示。小人默认待机（呼吸、眨眼），按方向键或 A / D 奔跑并自动转身，按空格跳一下。两枚金币在转，地面是一张 16×16 的小图平铺出来的。走到灌木后面会被挡住，走到树前面会挡住树。按 F 在 Nearest 和 Linear 两种过滤之间切换，立刻看到"清晰"和"糊"的区别。

![第 05 课运行效果](../../docs/images/05_preview.png)

## 核心概念

### 1. 图片怎么进 Godot

把 PNG 拖进「文件系统」面板（或者直接复制进工程文件夹），Godot 就会**导入**它：把图片转成显卡喜欢的内部格式，存进 `.godot/imported/`，并在 PNG 旁边生成一个同名的 `.import` 文件记录导入参数。

- 你在代码和场景里引用的永远是 `res://assets/sprites/hero_sheet.png` 这个原始路径，Godot 自己去找导入后的版本。
- `.import` 文件要和 PNG 一起保留、一起提交；`.godot/` 文件夹不用提交，删了会自动重建（这就是第 01 课 `.gitignore` 里那一行的原因）。
- 导入后的图片类型是 `Texture2D`（纹理）。`Sprite2D` 的 `texture` 属性、`AnimatedSprite2D` 里的每一帧，装的都是它。

### 2. 像素风三件套：为什么默认设置会糊

一张 32×32 的像素画直接放到 1152×648 的窗口里，只有指甲盖大。要放大，而且要放得**清晰**，需要三个设置配合：

| 设置 | 位置 | 本课的值 | 作用 |
|---|---|---|---|
| 视口大小 | 显示 → 窗口 → 视口宽度 / 高度 | 384 × 216 | 游戏世界的"画布"只有这么大，所有坐标都按它算 |
| 窗口覆盖 + 拉伸模式 | 显示 → 窗口 → 窗口宽度 / 高度覆盖、拉伸 → 模式 `canvas_items`、宽高比 `keep` | 1152 × 648 | 窗口实际开 3 倍大，画布整体放大填满；窗口比例不对时留黑边而不是拉变形 |
| 默认纹理过滤 | 渲染 → 纹理 → 画布纹理 → 默认纹理过滤 | Nearest | 放大时**不插值**，一个像素放大成一个 3×3 的色块 |

第三项最关键。Godot 默认是 **Linear（线性）过滤**：放大时在相邻像素之间取平均色过渡，照片这样处理很自然，像素画这样处理就糊成一团。**Nearest（最近邻）**不做平均，直接复制颜色，所以像素边缘锐利。本课按 F 可以来回切，自己看区别。

过滤设置是一条**继承链**：每个 2D 节点（`CanvasItem`）都有一个「纹理 → 过滤」属性，默认值是「继承父节点」；一路往上继承到场景根节点，根节点再往上就是项目设置里的默认值。所以：

- 整个工程都是像素风：改项目设置，一处搞定。
- 只有某张图要清晰：只改那个节点。
- 本课 `main.gd` 改的是根节点 `Main` 的过滤，所有写着「继承」的子节点跟着一起变。

视口大小、拉伸模式背后还有"适配不同屏幕比例"的学问，那是第 37 课的内容，现在只要照着设就行。

### 3. 精灵表：一张图装多帧

把一个角色的所有动作帧排在一张图里，叫**精灵表**（sprite sheet）。本课的 `hero_sheet.png` 是 192×96，6 列 × 3 行，每格 32×32：第一行待机 4 帧，第二行奔跑 6 帧，第三行跳跃 3 帧。

为什么不每帧一个文件？显卡切换纹理有开销，一张大图比几十张小图快；美术改一个角色也只用管一个文件。

`Sprite2D` 自己就能切精灵表：「动画 → 水平帧数（Hframes）」填 6，「垂直帧数（Vframes）」填 1，它就把图均分成 6 格，`frame` 属性决定显示第几格（从 0 数，从左到右、从上到下）。本课的金币就是这样做的：每隔 0.1 秒把 `frame` 加 1，到头回 0，它就转起来了。这就是帧动画的全部原理：**定时换图**。

`Sprite2D` 还有个「区域（Region）」功能：只显示纹理的一个矩形。它有个妙用：把「纹理 → 重复（Repeat）」打开，再把区域设得比纹理大，纹理就会**平铺**填满这个区域。本课的地面是一张 16×16 的瓦片，区域设成 384×16，就铺满了整行。以后画大地图用 `TileMapLayer`（第 09 课），铺一条地面或一片背景，这招最省事。

### 4. AnimatedSprite2D：把"定时换图"封装好

金币那种手写 `_process` 换帧的方式，动作一多就乱了：待机、奔跑、跳跃各自几帧、各自多快、哪个循环哪个不循环。`AnimatedSprite2D` 就是专门管这些的节点，它的数据存在一个叫 `SpriteFrames` 的**资源**里。

一个 `SpriteFrames` 里有多个**动画**，每个动画有：名字、一串帧（每帧一张 `Texture2D`）、速度（FPS，每秒几帧）、是否循环。从精灵表里切出来的帧是 `AtlasTexture`：记着"用哪张大图的哪个矩形"，不复制像素。

代码里常用的：

| 成员 | 作用 |
|---|---|
| `play("run")` | 播放某个动画。**正在播同一个动画时再调用不会重头开始**，所以可以每帧都调 |
| `stop()` / `pause()` | 停下（回到第 0 帧）/ 暂停在当前帧 |
| `animation` | 当前动画名（`StringName` 类型，比较时写 `&"jump"`） |
| `frame` | 当前第几帧，可读可写 |
| `speed_scale` | 速度倍率，2.0 就是所有动画快一倍（练习 4） |
| `autoplay` | 场景一加载就播哪个，在「精灵帧」面板里勾 |
| `sprite_frames.get_frame_count("jump")` / `get_animation_speed("jump")` | 问资源"这个动画几帧、几 FPS"，本课用它算跳跃时长 |

三个信号：

- `animation_finished`：**不循环**的动画播到最后一帧之后发。循环动画永远不会发，这是本课最常见的坑（练习 1 会故意踩一次）。
- `frame_changed`：每换一帧发一次，配合 `frame` 可以做"脚落地那一帧播脚步声"（练习 2）。
- `animation_changed`：`animation` 被改成另一个动画时发。

**和 Tween 的分工**：第 03 课的 Tween 是"把一个数值从 A 平滑变到 B"，适合位置、缩放、透明度；帧动画是"按顺序换图"，适合角色动作。两者经常配合，本课的跳跃就是：`AnimatedSprite2D` 播蹲下 → 腾空 → 落地三帧，Tween 同时把 `position.y` 抬起来再放下去，时长按动画的帧数 ÷ FPS 算出来，两边正好对齐。

### 5. 翻转：`flip_h` 还是 `scale.x = -1`

精灵朝右画，往左走要翻过来，有两种办法：

- `flip_h = true`：只把**这张图**水平镜像。节点本身的坐标系不变。
- `scale.x = -1`：把**整个节点连同所有子节点**镜像。

现在两者看起来一样。到第 07 课角色有了碰撞形状、第 08 课手里有了发射点之后，`scale.x = -1` 会把它们一起翻过去（有时正是你要的，比如枪口要跟着转），`flip_h` 则不会。本课先用 `flip_h`，因为我们只想翻图。

### 6. 谁在前、谁在后

2D 没有"深度"，画面是**一层层画上去**的，后画的盖住先画的。顺序规则：

1. **树序**：场景树里越靠下的节点越后画，所以在上面。本课 `Player` 排在 `Tree` 后面，走过去就挡住树。
2. **`z_index`**：「排序 → Z 索引」。数字大的后画。本课 `Bush` 在树序里排在 `Player` **前面**，但 Z 索引设成 1，所以它永远盖在小人上面。树序只在 Z 索引相同的节点之间比。
3. **Y 排序**（`y_sort_enabled`）：俯视角游戏里"站得越靠下越靠前"的规则，父节点打开后，子节点按 `position.y` 排序。练习 5 会做。

### 7. 几个小知识点

- **`Input.get_axis("move_left", "move_right")`**：两个动作合成一个数：左 -1、右 +1、都没按 0、都按了 0。比写两个 `if` 干净。四个方向的版本是 `Input.get_vector()`（练习 5，第 06 课正式用）。
- **`clampf(x, 16.0, get_viewport_rect().size.x - 16.0)`**：把 x 夹在范围内，角色不会跑出画面。`get_viewport_rect().size` 是视口大小（本课是 384×216），比写死数字好，以后改视口不用改代码。
- **`&"jump"`**：`StringName` 字面量。动画名、信号名、动作名这类"内部名字"Godot 用 `StringName` 存，比较起来比普通字符串快。写 `"jump"` 也能用（会自动转换），写 `&"jump"` 更准确、更快。
- **`"position:y"`**：Tween 的属性路径可以用冒号深入到子属性，只动 y 不碰 x。
- **`centered` 与 `offset`**：`Sprite2D` / `AnimatedSprite2D` 默认以图片中心为节点原点。`offset` 可以把图相对原点挪开，练习 5 用它把原点挪到脚底。

## 动手操作：在编辑器里从零搭建

本课的素材在工程的 `assets/sprites/` 里，共 5 张 PNG：`hero_sheet.png`（角色精灵表）、`coin_sheet.png`（金币 6 帧）、`tree.png`、`bush.png`、`ground.png`。自己搭的时候把整个文件夹复制过去就行。

### 第 1 步：新建工程并做像素风设置

1. 项目管理器 → 「创建」，名称 `05 Sprites And Animation`，渲染器选「兼容」。
2. 「项目 → 项目设置 → 常规」，先打开右上角的「高级设置」开关（窗口覆盖是高级选项，不开看不到）。
3. 「显示 → 窗口」：视口宽度 `384`、视口高度 `216`；窗口宽度覆盖 `1152`、窗口高度覆盖 `648`；「拉伸 → 模式」选 `canvas_items`，「宽高比」选 `keep`。
4. 「渲染 → 纹理 → 画布纹理 → 默认纹理过滤」选 `Nearest`。
5. 「渲染 → 环境 → 默认清除颜色」挑个淡蓝色当天空（本课是 `#8fc7ed`）。

### 第 2 步：导入素材

把 `assets` 文件夹整个拖进左下角的「文件系统」面板（或者用资源管理器复制进工程目录再切回 Godot）。等一两秒，每张 PNG 旁边会出现同名的 `.import` 文件。点一下 `hero_sheet.png`，右上角「导入」面板能看到导入参数，本课全部保持默认。

### 第 3 步：地面

1. 「场景 → 新建场景」，根节点选「2D 场景」（Node2D），改名 `Main`，保存为 `scenes/main.tscn`。
2. 添加子节点 `Sprite2D`，改名 `Ground`。把 `ground.png` 从「文件系统」拖到检查器的「Texture（纹理）」槽里。
3. 「区域（Region）→ 启用」打勾，「矩形」填 x `0`、y `0`、w `384`、h `16`。这时图会被拉成一长条还是只显示一格？先别管，下一步解决。
4. 往下翻到「CanvasItem → 纹理（Texture）→ 重复（Repeat）」，选「启用」。现在 16×16 的瓦片在 384×16 的区域里铺了 24 遍。
5. 「Transform → 位置」填 `(192, 208)`：中心在画面底部正中。

### 第 4 步：树和灌木

1. 再加两个 `Sprite2D`：`Tree` 用 `tree.png`，位置 `(262, 176)`；`Bush` 用 `bush.png`，位置 `(176, 192)`。
2. 选中 `Bush`，「CanvasItem → 排序（Ordering）→ Z 索引」填 `1`。
3. 场景树里的顺序从上到下应该是 `Ground`、`Tree`、`Bush`。顺序错了拖一下。

### 第 5 步：金币场景（Sprite2D 切精灵表）

1. 「场景 → 新建场景」，根节点选「其他节点」→ `Sprite2D`，改名 `Coin`。
2. Texture 槽拖入 `coin_sheet.png`。此时显示的是整条 6 帧。
3. 「动画（Animation）→ 水平帧数（Hframes）」填 `6`，图立刻只剩第一帧。拖动「帧（Frame）」滑块从 0 到 5，看它转一圈。
4. 挂脚本 `scripts/coin.gd`（内容在下一节），保存场景为 `scenes/coin.tscn`。
5. 回到 `main.tscn`，选中 `Main`，点「实例化子场景」（链条图标，Ctrl+Shift+A）选 `coin.tscn`，放两枚：`Coin` 在 `(120, 156)`，`Coin2` 在 `(300, 148)`。给 `Coin2` 的「帧」填 `3`，两枚就不同步了（这是第 04 课讲的实例属性覆盖）。

### 第 6 步：玩家场景（AnimatedSprite2D）

1. 「场景 → 新建场景」，根节点选 `AnimatedSprite2D`，改名 `Player`。
2. 检查器里「Sprite Frames（精灵帧）」槽点下拉 → 「新建 SpriteFrames」，再点一下新建出来的资源，底部会弹出「精灵帧」面板。
3. 面板左侧的动画列表里已经有一个 `default`，双击改名为 `idle`。
4. 面板右侧工具栏点「从精灵表添加帧」（网格图标，名称以悬停提示为准），选 `hero_sheet.png`。弹出的对话框里把「水平」设 `6`、「垂直」设 `3`，图被切成 18 格。依次点第一行的前 4 格（选中会高亮），点右下角「添加 4 帧」。
5. 把 `idle` 的「速度」设为 `6` FPS，「循环」保持打开。
6. 点「添加动画」（左上角 + 号），命名 `run`，同样从精灵表添加第二行 6 格，速度 `10`，循环开。
7. 再添加 `jump`，第三行 3 格，速度 `8`，**循环关掉**（点一下循环按钮让它灭）。
8. 选回 `idle`，点「加载时自动播放」按钮，让场景一进来就播待机。检查器里「Animation」会显示 `idle`。
9. 挂脚本 `scripts/player.gd`，保存为 `scenes/player.tscn`。

### 第 7 步：输入映射

「项目 → 项目设置 → 输入映射」，添加四个动作并绑定按键：

| 动作 | 按键 |
|---|---|
| `move_left` | ←、A |
| `move_right` | →、D |
| `jump` | 空格 |
| `toggle_filter` | F |

### 第 8 步：组装主场景

1. 回到 `main.tscn`，实例化 `player.tscn`，位置 `(80, 185)`（32×32 的图中心在 185，脚底正好踩在 200 的草地上）。
2. 添加 `Label`，改名 `HintLabel`，位置 `(6, 4)`，「Theme Overrides → Font Sizes → Font Size」填 `11`，文字随便写（脚本会覆盖）。
3. 给 `Main` 挂脚本 `scripts/main.gd`。
4. 最终树序：`Ground`、`Tree`、`Bush`、`Coin`、`Coin2`、`Player`、`HintLabel`。
5. 「项目 → 项目设置 → 应用 → 运行 → 主场景」确认是 `main.tscn`，F5 运行。

### 第 9 步：试一试

- 按住 → 走到树前面：小人挡住树（树序）。再走到灌木处：小人被灌木挡住（Z 索引）。
- 按 F：所有东西一起变糊；再按 F 变回来。这就是过滤的继承链。
- 把 `Player` 的「纹理 → 过滤」单独改成 `Nearest`，再按 F：只有小人保持清晰。试完改回「继承父节点」。

## 代码逐行讲解

### coin.gd

```gdscript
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
```

把每帧的 `delta` 攒起来，攒够 `1 / fps` 秒就换一帧并扣掉这段时间（不是清零，这样多出来的零头不会丢）。`(frame + 1) % 6` 在 0 到 5 之间循环。这十几行就是帧动画的本质，`AnimatedSprite2D` 内部干的是同一件事，只是多管了"多个动画、各自参数"。

### player.gd

```gdscript
extends AnimatedSprite2D

## 每秒移动多少像素。视口只有 384 像素宽，所以数值比上一课小
@export var speed: float = 80.0
## 跳多高（像素）
@export var jump_height: float = 24.0

## 跳跃期间不响应移动，jump 动画播完再回到 idle
var is_jumping: bool = false


func _ready() -> void:
	animation_finished.connect(_on_animation_finished)
```

脚本直接挂在 `AnimatedSprite2D` 上，所以 `play()`、`flip_h`、`animation` 都是自己的成员，不用 `$` 引用。`animation_finished` 只有不循环的 `jump` 会发。

```gdscript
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
```

顺序很重要：跳跃中什么都不管；按了跳就起跳并返回；没按方向就待机并返回；剩下的才是移动。每种情况都 `return`，比一堆 `if elif` 嵌套好读。

`play("idle")` 和 `play("run")` 每帧都在调。前面说过，同名动画正在播时 `play()` 不会重头开始，所以这样写是安全的。另一种常见写法是先判断 `if animation != &"run": play("run")`，效果相同，看个人习惯。

移动用的是 `position.x +=`，这是最朴素的移动方式。下一课换成 `CharacterBody2D`，它会处理碰撞和推挤。

```gdscript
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
```

`jump` 有 3 帧、8 FPS，所以 `duration` 是 0.375 秒。Tween 前一半往上（`EASE_OUT`，先快后慢，像真的起跳），后一半往下（`EASE_IN`，先慢后快，像真的落地）。两个 `tween_property` 默认串联，第 03 课讲过。

注意第二个 `tween_property` 的目标 `position.y` 是在**创建 Tween 时**读的，那时还在地面，所以落回来的就是起跳前的高度。

```gdscript
func _on_animation_finished() -> void:
	# 只有不循环的动画会发这个信号，本课只有 jump
	if animation == &"jump":
		is_jumping = false
		play("idle")
```

跳完解锁，回到待机。如果 `jump` 不小心勾了循环，这个信号永远不来，小人就永远锁在跳跃里。

### main.gd

```gdscript
extends Node2D

@onready var hint_label: Label = $HintLabel


func _ready() -> void:
	_update_hint()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_filter"):
		if texture_filter == TEXTURE_FILTER_PARENT_NODE:
			texture_filter = TEXTURE_FILTER_LINEAR
		else:
			texture_filter = TEXTURE_FILTER_PARENT_NODE
		_update_hint()


func _update_hint() -> void:
	var filter_name: String = "Nearest 清晰" if texture_filter == TEXTURE_FILTER_PARENT_NODE else "Linear 模糊"
	hint_label.text = "方向键 / A D 移动   空格 跳   F 切换过滤（当前 %s）" % filter_name
```

`texture_filter` 是每个 2D 节点都有的属性，`TEXTURE_FILTER_PARENT_NODE` 是「继承父节点」。`Main` 是根节点，它继承的就是项目设置里的 Nearest。切成 `TEXTURE_FILTER_LINEAR` 后，所有子节点因为也是「继承」，一起变糊。按键是一次性输入，所以用第 02 课讲的事件方式写在 `_unhandled_input` 里。

### 场景文件里的 SpriteFrames

打开 `player.tscn` 看一眼，编辑器替你写的东西大概长这样（节选）：

```
[sub_resource type="AtlasTexture" id="AtlasTexture_run_0"]
atlas = ExtResource("1_sheet")
region = Rect2(0, 32, 32, 32)

[sub_resource type="SpriteFrames" id="SpriteFrames_hero"]
animations = [{
"frames": [{
"duration": 1.0,
"texture": SubResource("AtlasTexture_run_0")
}, ...],
"loop": true,
"name": &"run",
"speed": 10.0
}, ...]
```

每一帧是一个 `AtlasTexture`：引用整张精灵表 + 一个 32×32 的矩形。`run` 的第 0 帧矩形在 `(0, 32)`，正是精灵表第二行第一格。`duration` 是单帧时长倍率，默认 1，把某一帧设成 2 它就停留两倍时间，不用复制帧。

## 练习题

1. **改参数，不写代码。** 在「精灵帧」面板里：把 `run` 的速度改成 16，看小人跑得更急；把 `idle` 的循环关掉，看它眨一次眼就定住；把 `jump` 的循环**打开**，运行后按一次空格。观察发生了什么，解释原因，然后全部改回去。
2. **脚步时机。** 奔跑动画的第 0 帧和第 3 帧是脚落地的瞬间。连接 `frame_changed` 信号，在这两帧打印 `step`。以后换成播脚步声或冒尘土就是同一个位置。提示：回调里要同时判断 `animation` 和 `frame`。
3. **金币改用 Timer。** 把 `coin.gd` 里手写的计时换成一个 `Timer` 子节点（第 03 课），`fps` 仍然可以在检查器里调。想一想两种写法各有什么好处。
4. **Shift 冲刺。** 新建动作 `sprint` 绑定 Shift。按住时移动速度和动画速度都变成 2 倍。提示：`speed_scale`；停下和起跳时记得复位。
5. **挑战：Y 排序。** 让小人能上下走（新动作 `move_up` / `move_down`，用 `Input.get_vector()`），并且"站得越靠下越靠前"：走到灌木上方被灌木挡住，走到灌木下方挡住灌木，树也一样。提示：`Main` 打开 Y 排序；Y 排序比的是节点的 `position.y`，所以要用 `offset` 把每个精灵的原点挪到**脚底**；跳跃不能再改 `position.y`，改 `offset.y`。做完把 `Bush` 的 Z 索引去掉。

<details>
<summary>参考答案</summary>

**1.** `run` 改 16 FPS：同样 6 帧，一圈从 0.6 秒缩到 0.375 秒，步频变快但移动速度没变，看起来像"原地小碎步"，所以动画速度和移动速度要配套调（练习 4 就是这么做的）。`idle` 关循环：播到第 3 帧（闭眼）停住，`animation_finished` 发了但没人处理。`jump` 开循环：按空格后小人一直蹲 → 跳 → 落反复播，再也不响应按键，因为 `animation_finished` 只有不循环的动画才发，`is_jumping` 永远回不了 `false`。

**2.** `player.gd`：

```gdscript
func _ready() -> void:
	animation_finished.connect(_on_animation_finished)
	frame_changed.connect(_on_frame_changed)


func _on_frame_changed() -> void:
	if animation == &"run" and frame in [0, 3]:
		print("step ", frame)
```

`frame in [0, 3]` 是"frame 等于 0 或 3"的简写。不判断 `animation` 的话，待机动画的第 0 帧和第 3 帧也会打印。

**3.** `coin.tscn` 里给 `Coin` 加一个 `Timer` 子节点，改名 `FrameTimer`（Wait Time、Autostart 都不用在检查器里设，脚本会管）。`coin.gd` 整个换成：

```gdscript
extends Sprite2D

## 每秒换几帧
@export var fps: float = 10.0

@onready var frame_timer: Timer = $FrameTimer


func _ready() -> void:
	frame_timer.wait_time = 1.0 / fps
	frame_timer.timeout.connect(_on_frame_timer_timeout)
	frame_timer.start()


func _on_frame_timer_timeout() -> void:
	frame = (frame + 1) % (hframes * vframes)
```

Timer 版不用自己攒时间，逻辑一眼看懂，暂停游戏（以后的 `get_tree().paused`）时 Timer 会自动停。手写版不需要额外节点，想做"越转越快"之类的变速时只改一个变量。两种都对，小东西用手写，复杂的交给节点。

**4.** 「输入映射」添加 `sprint` 绑定 Shift。`player.gd` 的 `_process` 改成：

```gdscript
	var direction: float = Input.get_axis("move_left", "move_right")
	if direction == 0.0:
		speed_scale = 1.0
		play("idle")
		return
	var sprinting: bool = Input.is_action_pressed("sprint")
	speed_scale = 2.0 if sprinting else 1.0
	position.x += direction * speed * speed_scale * delta
	position.x = clampf(position.x, 16.0, get_viewport_rect().size.x - 16.0)
	flip_h = direction < 0.0
	play("run")
```

`_jump()` 开头加一行 `speed_scale = 1.0`，不然冲刺中起跳，动画快一倍而 Tween 时长没变，落地和动画就对不上。`speed_scale` 同时当了移动倍率用，所以"腿动多快"和"人走多快"永远配套，这正是练习 1 发现的问题的解法。

**5.** 分四处改。

「输入映射」添加 `move_up`（↑、W）和 `move_down`（↓、S）。

`main.tscn`：选中 `Main`，「排序 → 启用 Y 排序」打勾。然后把三个精灵的原点挪到脚底：`Tree` 的「偏移 → 偏移」填 `(0, -24)`，位置改成 `(262, 200)`；`Bush` 偏移 `(0, -8)`，位置 `(176, 200)`，Z 索引改回 `0`；`Player` 偏移 `(0, -14)`，位置 `(80, 199)`。规律是：偏移 = 负的"脚底到图中心的距离"，位置 y = 脚底所在的 y。这样三个节点的 `position.y` 都是"脚在哪"，比起来才公平。

`player.gd` 的移动部分：

```gdscript
	# 四个方向合成一个向量，斜着走时长度也是 1，不会更快
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction == Vector2.ZERO:
		play("idle")
		return
	position += direction * speed * delta
	position.x = clampf(position.x, 16.0, get_viewport_rect().size.x - 16.0)
	position.y = clampf(position.y, 150.0, 199.0)
	# 只在有左右分量时才改朝向，纯上下走保持原来的朝向
	if direction.x != 0.0:
		flip_h = direction.x < 0.0
	play("run")
```

`_jump()` 里的两个 `tween_property` 改成动 `offset:y`：

```gdscript
	var ground_offset: float = offset.y
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset:y", ground_offset - jump_height, duration / 2.0) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(self, "offset:y", ground_offset, duration / 2.0) \
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
```

为什么跳跃要改动 `offset`：开了 Y 排序后 `position.y` 就是"前后关系"，跳起来时 `position.y` 变小会让小人突然排到灌木后面去。`offset` 只挪图不挪原点，排序不受影响。这是俯视角游戏的通用做法：**节点站在脚底，图往上画**。

</details>

## 常见错误与排查

| 现象 | 原因 | 解决 |
|---|---|---|
| 所有图都糊 | 默认纹理过滤还是 Linear | 「渲染 → 纹理 → 画布纹理 → 默认纹理过滤」改 Nearest；只有一个节点糊就看它的「纹理 → 过滤」 |
| 运行后窗口很小，画面只占一角 | 没设窗口覆盖，或拉伸模式还是 `disabled` | 打开「高级设置」填窗口覆盖；拉伸模式选 `canvas_items` |
| 整张精灵表显示出来了 | `Sprite2D` 的 Hframes 没设；或 `AnimatedSprite2D` 用「添加帧（从文件）」把整图加成一帧 | 填 Hframes；用「从精灵表添加帧」 |
| 小人按一次空格后就锁死 | `jump` 勾了循环，`animation_finished` 不会发 | 「精灵帧」面板里把 `jump` 的循环关掉 |
| 小人不动画，一直第一帧 | 没勾「加载时自动播放」且脚本没 `play()`；或 `animation_finished` 回调把它 `stop()` 了 | 勾自动播放，对照 `player.gd` |
| 报 `Animation 'run' doesn't exist` | 动画名拼写或大小写不一致 | 面板里的名字和代码里的字符串逐字对照 |
| 奔跑动画只停在第一帧 | 每帧调了 `play("run")` 之前先调了 `stop()`，或者用 `frame = 0` 重置 | 去掉多余的 `stop()` / `frame = 0` |
| 往左走图不翻 | 忘了 `flip_h`；或用 `scale.x = -1` 翻转导致位置也跟着变 | 用 `flip_h = direction < 0.0` |
| 地面只显示一格 | 「重复」没启用，或「区域」没启用 | 两个都要开 |
| 小人在灌木后面却盖住了灌木 | `Bush` 的 Z 索引没设，或者被拖到了 `Player` 下面而你以为靠树序 | Z 索引填 1 |
| 报 `Node not found: "HintLabel"` | 节点名不一致，或 Label 没放在 `Main` 直接下面 | 对照场景树，`$HintLabel` 是相对于脚本所在节点的路径 |
| `.import` 文件报错、图片是红叉 | PNG 放在工程文件夹外面，或者文件被移动后 `.import` 没跟着走 | 把 PNG 复制进工程；移动文件在 Godot 的「文件系统」面板里拖，别在资源管理器里挪 |
| 精灵表切出来的帧边缘有相邻帧的杂色 | 过滤是 Linear 时会把相邻像素混进来 | 改 Nearest；真要用 Linear，精灵表每格之间留 1 像素透明间隔 |
| 按 F 没反应 | 输入映射里动作名不是 `toggle_filter` | 检查拼写 |

## 下一课预告

第 06 课：**CharacterBody2D：键盘控制角色**。把本课的 `Player` 包进 `CharacterBody2D`，用 `velocity` 和 `move_and_slide()` 移动，`Input.get_vector()` 读四个方向，碰到边界会停下而不是穿过去。`AnimatedSprite2D` 变成它的子节点，动画切换逻辑原样搬过去。
