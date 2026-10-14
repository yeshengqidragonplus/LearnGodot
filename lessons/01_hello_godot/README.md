# 第 01 课：Hello Godot，节点、场景与第一个脚本

> 阶段 0 · 入门 ｜ 预计用时 40 分钟 ｜ 前置条件：已安装 Godot 4.7.2

## 本课目标

学完这一课，你能：

- 说清楚 Godot 里**节点、场景、场景树**三者的关系
- 在编辑器里新建场景、添加节点、调属性、挂脚本、运行
- 理解 `_ready()` 和 `_process(delta)` 什么时候被调用，`delta` 是什么
- 写出第一个带静态类型的 GDScript，并用 `$` 引用子节点

## 最终效果

运行后，窗口左上角显示「Hello Godot!」和已运行的秒数，窗口中央一个蓝色三角图标匀速旋转。

![第 01 课运行效果](../../docs/images/01_preview.png)

## 核心概念

### 1. 节点（Node）：Godot 的乐高积木

Godot 里所有东西都是节点。一张图是 `Sprite2D` 节点，一段文字是 `Label` 节点，一个倒计时是 `Timer` 节点。每种节点只做一件事，带着自己的属性（位置、贴图、文字……）和行为。

### 2. 场景（Scene）：节点组成的树

把节点按父子关系组装起来，保存成 `.tscn` 文件，就是一个场景。本课的场景长这样：

```
Main (Node2D)        ← 根节点，代表"整体"，脚本挂在这里
├── Icon (Sprite2D)  ← 显示图片
└── Label (Label)    ← 显示文字
```

子节点跟着父节点动：父节点移动、旋转、缩放，子节点一起变。

**为什么这么设计？** 这叫"组合优于继承"。复杂的东西由简单节点拼出来，而不是写一个巨大的类。好处有两个：

- 一个场景可以被别的场景反复实例化。以后玩家、子弹、敌人都会是独立场景。
- 美术和策划可以在编辑器里拼节点、调参数，不用碰代码。

### 3. 场景树（SceneTree）：运行时的那棵大树

按 F5 运行游戏时，Godot 把主场景挂到一棵全局的树上，这棵树就是场景树。节点只有在树里才会被"驱动"：每帧收到 `_process`、接收输入、被画到屏幕上。节点不在树里就像没插电。

### 4. 脚本（Script）：给节点加行为

脚本是挂在节点上的 `.gd` 文件。第一行 `extends Node2D` 的意思是：这个脚本"就是"一个 Node2D，自动拥有 Node2D 的所有属性和方法（`position`、`rotation_degrees` 等），你在它的基础上扩展。

### 5. 生命周期回调

Godot 在固定时机自动调用这些函数，你不需要自己调它们：

| 函数 | 什么时候被调 | 典型用途 |
|---|---|---|
| `_ready()` | 节点和它所有子节点都进入场景树之后，只调一次 | 初始化、抓取子节点引用 |
| `_process(delta)` | 每一帧调一次 | 动画、计时、需要随帧更新的逻辑 |

`delta` 是上一帧到这一帧过去了多少秒（60 帧时大约 0.0167）。**所有随时间变化的量都要乘 delta**，否则帧率高的电脑上东西动得更快。这是游戏开发第一条铁律，后面每一课都会用到。

## 动手操作：在编辑器里从零搭建

建议先自己照着做一遍，做完再打开本课工程对照。两种打开本课工程的方式：

- 项目管理器里点「导入」，选 `lessons/01_hello_godot/project.godot`。
- 或者在终端执行（用不带 `_console` 的 exe）：

```bash
"/e/Tools/Godot_v4.7.2-stable_win64/Godot_v4.7.2-stable_win64.exe" --editor --path lessons/01_hello_godot
```

### 第 1 步：新建工程

1. 双击 `E:\Tools\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64.exe`，进入项目管理器。
2. 点「创建」。项目名填 `my_hello_godot`，选一个空文件夹，渲染器选「兼容」，点「创建并编辑」。

> 为什么选「兼容」渲染器？它对 Web 和手机导出最友好，2D 游戏功能足够。整个课程都用它。

### 第 2 步：新建场景和根节点

1. 左侧「场景」面板里点「2D 场景」按钮，会创建一个名叫 `Node2D` 的根节点。
2. 双击它，改名为 `Main`。
3. 按 Ctrl+S 保存。在保存对话框里先新建 `scenes` 文件夹，文件名填 `main.tscn`。

### 第 3 步：添加子节点

1. 选中 `Main`，按 Ctrl+A（或点「场景」面板左上角的「+」），打开「创建新 Node」对话框。
2. 搜索框输入 `Sprite2D`，双击它。把新节点改名为 `Icon`。
3. 再选中 `Main`，Ctrl+A，搜索 `Label`，双击创建，名字保持 `Label`。

> 注意每次都要先选中 `Main` 再按 Ctrl+A，否则新节点会变成 `Icon` 的子节点。

### 第 4 步：设置属性

1. 把图片放进工程：在 Windows 资源管理器里，把本课的 `assets/sprites/icon.svg` 连同文件夹复制到你的工程目录。切回 Godot，它会自动导入，「文件系统」面板里能看到。
2. 选中 `Icon`，在右侧「检查器」里找到 `Texture`，把「文件系统」里的 `icon.svg` 拖进去。
3. 选中 `Label`，「检查器」里 `Text` 填 `Hello Godot!`。往下展开「Theme Overrides → Font Sizes」，把 `Font Size` 设为 32。
4. 在中间的 2D 视口里把 Label 拖到左上角。

### 第 5 步：挂脚本

1. 选中 `Main`，点「场景」面板上方的「附加脚本」图标（一个卷轴加绿色加号）。
2. 路径改成 `res://scripts/main.gd`，点「创建」。
3. 把下面「代码逐行讲解」里的完整代码替换进去，Ctrl+S 保存。

### 第 6 步：运行

1. 按 F5。第一次运行会弹出「选择主场景」，选 `scenes/main.tscn`。
2. 看到图标在转、秒数在跳，底部「输出」面板里有一行 `Hello Godot! 场景已就绪`。

> F5 是运行整个项目（从主场景开始），F6 是运行当前正在编辑的场景。以后调试单个场景时 F6 很常用。

## 代码逐行讲解

完整代码在 [scripts/main.gd](scripts/main.gd)：

```gdscript
extends Node2D

@export var rotate_speed_degrees: float = 90.0
var elapsed_seconds: float = 0.0

@onready var icon: Sprite2D = $Icon
@onready var label: Label = $Label


func _ready() -> void:
	print("Hello Godot! 场景已就绪")
	icon.position = get_viewport_rect().size / 2.0


func _process(delta: float) -> void:
	elapsed_seconds += delta
	icon.rotation_degrees += rotate_speed_degrees * delta
	label.text = "Hello Godot!\n已运行 %.1f 秒" % elapsed_seconds
```

逐段解释：

**`extends Node2D`**
脚本挂在 `Main` 上，`Main` 是 Node2D，所以这里写 Node2D。写错类型编辑器会报错。

**`@export var rotate_speed_degrees: float = 90.0`**
`var` 声明变量，`: float` 是类型标注，`= 90.0` 是初始值。前面的 `@export` 让这个变量出现在「检查器」里，不改代码就能调。整个课程都坚持写类型，编辑器能更早报错，也有更好的自动补全。

**`@onready var icon: Sprite2D = $Icon`**
`$Icon` 是 `get_node("Icon")` 的简写，按名字找子节点。
`@onready` 的意思是"等到 `_ready` 之前一刻再赋值"。脚本刚被创建时子节点还不存在，如果写成普通的 `var icon = $Icon` 会拿到 `null`。这是新手最常踩的坑之一。

**`func _ready() -> void:`**
`-> void` 表示这个函数没有返回值。函数体必须用 **Tab** 缩进。

**`icon.position = get_viewport_rect().size / 2.0`**
`get_viewport_rect().size` 是窗口大小（默认 1152 × 648），除以 2 就是中心点。这样不管窗口多大，图标都在正中间。

**`elapsed_seconds += delta`**
每帧把这一帧的时长累加进去，就得到了总运行时间。

**`icon.rotation_degrees += rotate_speed_degrees * delta`**
每秒转 90 度，这一帧过了 `delta` 秒，所以这一帧转 `90 * delta` 度。不乘 delta 的话，144 帧的电脑会比 60 帧的转快 2.4 倍。

**`"已运行 %.1f 秒" % elapsed_seconds`**
`%` 是字符串格式化，`%.1f` 表示保留 1 位小数的浮点数。`\n` 是换行。

## 练习题

做完每题按 F5 看效果。参考答案在最后，先自己试。

1. **反向旋转。** 不改代码，只在「检查器」里让图标反着转。
2. **上下浮动。** 让图标在旋转的同时上下浮动，像在呼吸。提示：`sin()` 函数的值在 -1 和 1 之间来回变化。
3. **第二个图标。** 再加一个 `Sprite2D`，叫 `Icon2`，放在左边四分之一处，以两倍速度旋转。
4. **挑战：整秒显示。** 让 Label 只显示整数秒（如「已运行 3 秒」），不要小数。

<details>
<summary>参考答案</summary>

**1.** 选中 `Main`，检查器里把 `Rotate Speed Degrees` 改成 `-90`。这就是 `@export` 的价值：调参不碰代码。

**2.** 在 `_ready` 里记住初始位置，在 `_process` 里用 sin 偏移：

```gdscript
var base_position: Vector2

func _ready() -> void:
	print("Hello Godot! 场景已就绪")
	base_position = get_viewport_rect().size / 2.0
	icon.position = base_position

func _process(delta: float) -> void:
	elapsed_seconds += delta
	icon.rotation_degrees += rotate_speed_degrees * delta
	# sin 的输入是弧度，乘 2.0 让它浮动快一点；乘 30.0 是浮动幅度（像素）
	icon.position.y = base_position.y + sin(elapsed_seconds * 2.0) * 30.0
	label.text = "Hello Godot!\n已运行 %.1f 秒" % elapsed_seconds
```

**3.** 在「场景」面板里选中 `Icon`，Ctrl+D 复制一份，改名 `Icon2`。脚本里加：

```gdscript
@onready var icon2: Sprite2D = $Icon2

# _ready 里：
icon2.position = get_viewport_rect().size * Vector2(0.25, 0.5)

# _process 里：
icon2.rotation_degrees += rotate_speed_degrees * 2.0 * delta
```

`Vector2(0.25, 0.5)` 和窗口尺寸相乘，得到"横向四分之一、纵向一半"的位置。

**4.** 把格式串改成整数：

```gdscript
label.text = "Hello Godot!\n已运行 %d 秒" % int(elapsed_seconds)
```

`%d` 表示整数，`int()` 把浮点数截断成整数。

</details>

## 常见错误与排查

| 现象 | 原因 | 解决 |
|---|---|---|
| 报错 `Used space character for indentation instead of tab` | 缩进混用了空格和 Tab | 编辑器里「编辑 → 缩进 → 将缩进转换为制表符」，以后缩进只按 Tab |
| 报错 `Node not found: "Icon"` | `$Icon` 找不到名字叫 Icon 的子节点 | 检查「场景」面板里节点名的大小写，以及它是不是 `Main` 的直接子节点 |
| 报错 `Invalid access to property or key 'position' on a base object of type 'Nil'` | 变量是 `null`，通常是忘了 `@onready` | 在 `var icon = $Icon` 前面加 `@onready` |
| 按 F5 什么都没有 | 没设主场景，或场景没保存 | Ctrl+S 保存场景；「项目 → 项目设置 → 应用 → 运行 → 主场景」选 `main.tscn` |
| 图标不在中间 | 窗口大小和默认值不同 | 代码用了 `get_viewport_rect().size`，不应该出现这个问题；检查 `Icon` 的 `position` 有没有被父节点偏移 |
| 「输出」面板刷屏 | 在 `_process` 里写了 `print` | `_process` 每秒调 60 次，调试打印放 `_ready` 里，或者用 Label 显示 |
| 浮动或移动写成 `position.y += sin(...) * 10`，帧率越高动得越夸张 | 每帧累加了一个没乘 delta 的量，位置变成了"积分"，而且碰巧有界才没飞走 | 改成赋值：`position.y = base_y + sin(elapsed_seconds * 2.0) * 30.0`，让位置只取决于时间 |
| 场景文件里出现 `SubResource("CompressedTexture2D_...")`，指向 `.godot/imported/` | 复制粘贴了 Texture 属性，场景引用了导入缓存而不是源图片 | 从「文件系统」把图片重新拖到 Texture 上；要复制节点请用 Ctrl+D |

## 下一课预告

第 02 课：**信号与输入**。你会做一个点击计数器：用 `Button` 节点、学会 Godot 最重要的通信机制「信号」，以及如何响应键盘和鼠标。
