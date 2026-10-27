# Godot 概念速查

跨课程的核心概念，按首次出现的课程排序。遇到忘了的词来这里查。

## 第 01 课引入

**节点（Node）**
Godot 的基本构件。每种节点做一件事：`Sprite2D` 显示图片，`Label` 显示文字，`Timer` 计时。节点有属性（检查器里能看到的）和方法。

**场景（Scene）**
一棵节点树保存成 `.tscn` 文件。场景可以被其他场景实例化，是复用的基本单位。玩家、敌人、子弹、UI 面板都会是独立场景。

**场景树（SceneTree）**
游戏运行时的全局节点树。只有挂在树上的节点才会被驱动（收到 `_process`、接收输入、被渲染）。

**根节点（Root Node）**
一个场景最顶层的节点。脚本通常挂在根节点上，负责协调子节点。

**脚本（Script）**
挂在节点上的 `.gd` 文件。`extends 节点类型` 表示"我是这种节点的扩展"。

**生命周期回调**

| 函数 | 时机 |
|---|---|
| `_ready()` | 节点和所有子节点进入场景树后，一次 |
| `_process(delta)` | 每帧一次 |

**delta**
上一帧到这一帧的秒数。随时间变化的量都要乘 delta，保证不同帧率下速度一致。

**`$NodeName`**
`get_node("NodeName")` 的简写，按名字找子节点。深层路径可以写 `$Parent/Child`。

**`@onready`**
变量在 `_ready` 之前一刻才赋值。用来抓子节点引用，因为脚本创建时子节点还不存在。

**`@export`**
变量暴露到检查器，不改代码就能调。

**静态类型**
`var speed: float = 200.0`、`func _ready() -> void:`。编辑器能更早报错，自动补全更准。

**`res://`**
工程根目录的虚拟路径。`res://scenes/main.tscn` 就是工程文件夹下的 `scenes/main.tscn`。

**渲染器**
「兼容」（gl_compatibility）：OpenGL，兼容性最好，适合 2D 和 Web、手机导出。本课程统一用它。

**运行快捷键**
F5 运行项目（从主场景开始），F6 运行当前编辑的场景。

## 工程文件说明

| 文件 | 作用 | 要不要提交 |
|---|---|---|
| `project.godot` | 工程设置 | 要 |
| `*.tscn` | 场景（文本格式） | 要 |
| `*.gd` | 脚本 | 要 |
| `*.gd.uid` | 脚本的唯一 ID，引擎生成 | 要 |
| `*.import` | 资源导入设置，引擎生成 | 要 |
| `.godot/` | 导入缓存 | 不要，删掉可重建 |

## 第 02 课引入

**信号（Signal）**
节点发出的"我发生了某事"通知。发出方不知道谁在听。连接：`节点.信号.connect(函数)`；发出：`信号.emit(参数)`；声明：`signal name(arg: Type)`。信号名用过去式。

**编辑器连接 vs 代码连接**
编辑器连接记录在 `.tscn` 的 `[connection ...]` 行里，生成的函数名是 `_on_节点名_信号名`。代码连接写在 `_ready` 里。动态创建的节点只能用代码连。

**数据和显示分离**
存数据的节点（如 Counter）不碰 UI，只发信号。UI 节点连信号来更新显示。

**输入映射（InputMap）**
「项目设置 → 输入映射」里把"动作名"绑到按键。代码里只用动作名，如 `"add_score"`。

**轮询 vs 事件**
轮询：`_process` 里 `Input.is_action_pressed()`（按住持续 true）/ `Input.is_action_just_pressed()`（按下那一帧 true）。
事件：`_unhandled_input(event)` 里 `event.is_action_pressed()`。持续输入用轮询，一次性输入用事件。

**`_input` → UI → `_unhandled_input`**
事件按这个顺序传递，UI 处理过的不再往后传。游戏逻辑写 `_unhandled_input`。

**`class_name`**
写在脚本第一行，把脚本注册成全局类型，可用于类型标注和「创建新 Node」对话框。

**按钮焦点与 `ui_accept`**
有焦点的按钮会把空格和回车当成"点击"。游戏里用空格做操作时，把按钮的 Focus Mode 设为 None。

**`_参数名`**
参数名前加下划线，表示有意不使用，编辑器不再警告。

## 第 03 课引入

**Timer 节点**
倒数 `wait_time` 秒后发 `timeout` 信号。`one_shot` 勾上只响一次；`autostart` 勾上进树就开始。`start()` 在倒数中再调会从头数，`start(秒)` 会先把 `wait_time` 改成这个值再开始，不是临时的；`stop()` 停；`time_left` 剩余秒数；`is_stopped()`。

**SceneTreeTimer**
`await get_tree().create_timer(秒).timeout`。一次性延时，不是节点，不能取消、不能重复。只想"等一下"就用它，需要可调可取消用 Timer 节点。

**`await`**
函数在此暂停，等信号发出再往下走，游戏照常运行。调用一个内部有 `await` 的函数，外面也要 `await` 才会等它。

**Tween（补间）**
`create_tween()` 创建；`tween_property(对象, "属性", 终值, 秒)` 让属性平滑变化。默认各步顺序执行。属于创建它的节点，节点释放时自动停。

**缓动 `set_trans()` / `set_ease()`**
`TRANS_*` 选曲线形状（SINE 柔和、BACK 过冲、ELASTIC 弹簧、BOUNCE 弹跳）；`EASE_*` 选方向（OUT 结尾慢，到达用；IN 开头慢，离开用）。UI 反馈默认 EASE_OUT。

**Tween 的串联与并行**
`parallel()` 下一步与上一步同时；`set_parallel(true/false)` 之后全部并行/顺序；`tween_interval(秒)` 空等；`tween_callback(函数)` 到点调函数，传函数本身不加括号；`.from(值)` 指定起点；`"modulate:a"` 只动一个分量。

**Tween 叠加**
同一属性上多个 Tween 同时跑会抖。把 Tween 存变量，新建前 `kill()` 旧的。`is_valid()` 为 false 表示已播完或被杀。往播完的 Tween 上加步骤会报错，每次都要 `create_tween()`。

**`pivot_offset`**
Control 的缩放和旋转中心，默认左上角 (0, 0)。设为 `size / 2.0` 绕中心缩放。Node2D 不需要。

**`modulate`**
节点的整体染色，`Color.WHITE` 等于不染。`modulate.a` 是透明度，0 全透明，1 不透明。

**`const`**
常量，运行时不能改。一个数在多处用到时用常量，改一处就够。

**`pass`**
占位语句，什么都不做。函数体不能为空时先写它。

**行继续符 `\`**
行末写反斜杠，下一行接着这一行，用来拆开太长的链式调用。

## 第 04 课引入

**独立场景与实例化**
会重复出现的东西（地鼠、敌人、子弹）做成独立 `.tscn`，在别的场景里实例化。编辑器里：选中父节点 → 「实例化子场景」（链条图标，Ctrl+Shift+A）。文件里一行 `[node name="Mole1" parent="Holes" instance=ExtResource("2_mole")]`。改原场景，所有实例一起变。代码里动态生成用 `instantiate()`（第 05 课）。

**实例属性覆盖**
在主场景里单独改某个实例的属性，检查器出现还原箭头，该属性写进主场景文件并覆盖原场景的值。其余属性仍跟随原场景。

**类型化数组 `Array[T]`**
`var moles: Array[Mole] = []` 只能装 Mole。`for mole: Mole in 数组` 给循环变量标类型。

**随机**
`randi_range(a, b)` 整数（含两端）；`randf_range(a, b)` 小数；`randf()` 0 到 1，做概率用 `randf() < 0.15`；`数组.pick_random()` 随机挑一个（空数组会报错，先 `is_empty()`）。Godot 4 自动换种子，不用 `randomize()`；要复现用 `seed(n)`。随机挑"合格的"东西：先过滤成新数组再挑，不要挑了再检查重试。

**`enum` 与 `match`**
`enum State { READY, PLAYING, OVER }` 定义一组互斥的命名常量；`var state: State`。`match 值:` 后每个分支写 `State.READY:`，比一串 `if elif` 清楚。同一时刻只能处于一个状态的东西用 enum，别用多个布尔。

**容器（Container）**
`GridContainer`、`VBoxContainer` 等替子节点决定位置和大小。子节点用 `custom_minimum_size` 告诉容器自己至少多大；容器里不要手改子节点 `position`。`columns`、Theme Overrides 里的 `h_separation` / `v_separation` 控制排法。

**容器排版晚于 `_ready`**
容器子节点在 `_ready` 时 `size` 可能还是 0。需要用到大小（比如设 `pivot_offset`）就连 Control 的 `resized` 信号。

**`action_mode`**
Button 默认松开才算点击（Button Release）。要手感快改成 Button Press，按下就发 `pressed`。

**样式覆盖 `StyleBoxFlat`**
默认按钮深灰，`modulate` 只能变暗。`StyleBoxFlat.new()` 设 `bg_color`、`set_corner_radius_all()`，用 `add_theme_stylebox_override("normal", style)` 换底；normal / hover / pressed / disabled 四个状态各换一次。阶段 2 用 Theme 资源统一管。

**格式化多个值**
`"%d，%d" % [a, b]`，多个值放进数组。

**`maxi` / `maxf` / `mini` / `minf` / `clampi` / `clampf`**
整数版和浮点版的取大、取小、夹在范围内。`maxf(0.3, x)` 保证不小于 0.3。
