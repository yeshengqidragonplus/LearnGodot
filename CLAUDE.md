# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目定位

这是一个 **Godot 4.7.2 2D 游戏学习项目**，由 Claude 为用户逐课构建。用户是学习者，目标是从零基础到能做出可商用的 2D 游戏。

- 用户用中文交流。所有教程、README、代码注释用中文；代码标识符（变量、函数、节点名、文件名）用英文。
- 用户的 Godot 编辑器界面是中文，教程里提到菜单时用中文名（例如「场景 → 新建场景」「项目 → 项目设置」）。
- 每一课的产出不只是能跑的代码，还要讲清楚"为什么这么做"。默认一次只推进一课，做完等用户学完、确认后再做下一课。
- 用户阅读的是 HTML 版教程（每个 `README.md` 旁边的同名 `README.html`），Markdown 只是源文件。改完任何 `.md` 都必须跑 `python tools/build_html.py` 重新生成。

## Godot 工具

- 引擎目录：`E:\Tools\Godot_v4.7.2-stable_win64\`，版本 `4.7.2.stable.official`。
- 命令行一律用 `Godot_v4.7.2-stable_win64_console.exe`（只有它会把 stdout 输出到终端）。
- 只有打开编辑器 GUI 或让用户试玩时才用不带 `_console` 的 exe，并以后台方式启动。
- 只使用 Godot 4.x API。严禁 3.x 写法，见下方陷阱清单。

## 常用命令

先定义引擎路径变量（二选一）：

```powershell
$GODOT = "E:\Tools\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe"
```

```bash
GODOT="/e/Tools/Godot_v4.7.2-stable_win64/Godot_v4.7.2-stable_win64_console.exe"
```

以下用 bash 写法，PowerShell 把 `"$GODOT"` 换成 `& $GODOT` 即可。`<proj>` 是含 `project.godot` 的目录，例如 `lessons/01_hello_godot`。

```bash
# 导入资源并生成 .godot/ 缓存。新建工程、新增/修改资源后必须先跑一次
"$GODOT" --headless --path <proj> --import

# 无头运行主场景 3 帧做冒烟测试（_ready 里的 print 会输出）
"$GODOT" --headless --path <proj> --quit-after 3

# 运行指定场景而不是主场景
"$GODOT" --headless --path <proj> --quit-after 3 res://scenes/level_1.tscn

# 静态检查单个脚本（解析 + 类型分析），不运行
"$GODOT" --headless --path <proj> --check-only -s res://scripts/player.gd

# 检查工程里所有脚本
(cd <proj> && find . -name '*.gd' -not -path './.godot/*' | sed 's|^\./|res://|') | while read -r f; do
  "$GODOT" --headless --path <proj> --check-only -s "$f" 2>&1 | grep -qE 'SCRIPT ERROR|^ERROR' && echo "FAIL $f"
done

# 打开编辑器（后台，用非 console exe）
"/e/Tools/Godot_v4.7.2-stable_win64/Godot_v4.7.2-stable_win64.exe" --editor --path <proj> &

# 带窗口运行给用户试玩（后台）
"/e/Tools/Godot_v4.7.2-stable_win64/Godot_v4.7.2-stable_win64.exe" --path <proj> &

# 导出（需要工程内有 export_presets.cfg 且已安装导出模板，阶段 5 才会用到）
"$GODOT" --headless --path <proj> --export-release "Windows Desktop" build/game.exe
```

把全部 Markdown 文档转成同目录的 `.html`（改完任何 `.md` 后必须跑；依赖 `pip install markdown pygments`，已安装）：

```bash
python tools/build_html.py
```

**退出码陷阱（已实测）**：脚本解析错误时退出码为 1，但运行时的 `SCRIPT ERROR`（例如对 null 调用方法）退出码仍为 0。验证一课是否能跑，必须 grep 输出里的 `SCRIPT ERROR` 和 `ERROR:`，不能只看退出码。

## 仓库结构

每一课是一个**独立的 Godot 工程**（各自有 `project.godot`）。原因：前期和后期课程的项目设置（Autoload、输入映射、物理层、导出预设）差异很大，独立工程让学习者可以单独打开任意一课，也方便对比两课之间的差异。

```
LearnGodot/
├── CLAUDE.md
├── README.md              # 课程总览 + 进度表，每完成一课更新
├── README.html            # 生成文件，同上
├── docs/                  # 跨课程的中文参考：概念速查、踩坑记录
├── lessons/
│   ├── 01_hello_godot/    # 两位数序号_英文名
│   │   ├── README.md      # 本课教程（见「每课交付标准」）
│   │   ├── README.html    # 由 tools/build_html.py 生成，用户阅读用
│   │   ├── project.godot
│   │   ├── .gitignore     # 内容：.godot/
│   │   ├── scenes/        # .tscn
│   │   ├── scripts/       # .gd，与所属场景同名
│   │   └── assets/        # sprites/ audio/ fonts/
│   └── ...
├── capstone/              # 阶段 5 的商用级完整项目
└── tools/                 # build_html.py 文档转换；以后放校验、导出脚本
```

- `.godot/` 是导入缓存，不要手改、不要提交；删掉它再跑 `--import` 即可重建。
- Godot 4.4+ 会给每个 `.gd` 生成同名 `.gd.uid` 文件，要和脚本一起保留。
- `.tscn` / `.tres` 是文本格式，简单场景可以直接手写（下方有已验证的最小模板），写完后跑 `--import` 让引擎补全 uid。

### 最小工程模板（已在 4.7.2 实测可跑）

`project.godot`：

```ini
; Engine configuration file.
config_version=5

[application]
config/name="Lesson Name"
run/main_scene="res://scenes/main.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")

[rendering]
renderer/rendering_method="gl_compatibility"
```

`scenes/main.tscn`：

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/main.gd" id="1_main"]

[node name="Main" type="Node2D"]
script = ExtResource("1_main")
```

2D 课程统一用 `gl_compatibility` 渲染器，因为它对 Web 和 Android 导出最友好；只有某课需要 Forward+ 特有功能时才切换，并在该课 README 里说明原因。

## 课程路线图

详细课表（每一课的编号、标题、内容、状态）以根目录 `README.md` 为准，课号跨阶段连续编号（01～58），另有不计入主线的选修专题（E1 起）。发布一课后在课表里把标题改成链接、状态改为 ✅，把 👉 下一课 标到下一课上，并更新总览表的进度。路线图是规划，具体课数可以随用户学习情况合并或拆分；中途插课会让未发布的课号顺延，此时要同步修正已发布教程和 `docs/` 里指向后续课号的引用。

| 阶段 | 主题 | 覆盖内容 | 阶段小项目 | 课号 |
|---|---|---|---|---|
| 0 入门 | 引擎基础 | 节点与场景树、GDScript 语法、信号、输入、Timer、Tween | 打地鼠 | 01～04 |
| 1 2D 核心 | 让东西动起来 | Sprite2D、AnimatedSprite2D、CharacterBody2D、Area2D 碰撞、StaticBody2D / RigidBody2D 与物理材质、场景实例化、TileMapLayer 入门、Camera2D / CanvasLayer / Parallax2D | 躲避球（Dodge the Creeps） | 05～12 |
| 2 游戏系统 | 把 demo 变成游戏 | GDScript 进阶、Autoload 单例、平台跳跃物理、TileMap 进阶（地形 / 自定义数据 / 代码读写）、有限状态机、Control UI 与 Theme、UI 进阶、场景切换与过渡、存档（JSON / ConfigFile）、音频总线 | 完整的平台跳跃小游戏 | 13～23 |
| 3 进阶 | 表现力与数据驱动 | 自定义 Resource、对象池、物理层与射线、战斗系统（Hitbox / Hurtbox）、NavigationAgent2D、AnimationPlayer / AnimationTree、Skeleton2D 骨骼动画、粒子与游戏手感、自定义绘制与 SubViewport、Shader、2D 光照、背包与物品系统、程序化生成 | 俯视射击 Roguelite | 24～37 |
| 4 工程化 | 像团队一样开发 | 组件化架构、事件总线、单元测试（GUT）、调试器与 Profiler、编辑器扩展（@tool / EditorPlugin）、本地化、输入重映射与设置菜单、版本控制与项目规范 | 重构阶段 3 的项目 | 38～46 |
| 5 商用 | 移动端适配与发布 | 多分辨率与 UI 适配、刘海屏与安全区、移动端生命周期（切后台 / 返回键 / 低内存）、触屏输入、导出 Windows / Android / Web、自动化构建与 CI、平台服务抽象层（广告、内购、成就的接口 + 桩实现）、HTTPRequest 与在线服务、存档加密、崩溃日志与埋点、发布检查清单 | `capstone/` 可上架 demo | 47～58 |
| 选修 | 按需学 | 多人联机入门（高层多人 API、RPC、同步节点） | 无 | E1 |

## GDScript / Godot 4 约定

### 3.x → 4.x 陷阱清单（生成代码前对照）

| 3.x（禁止） | 4.x（使用） |
|---|---|
| `KinematicBody2D` | `CharacterBody2D`，`move_and_slide()` 无参数，用内置 `velocity` |
| `yield(obj, "signal")` | `await obj.signal`，延时用 `await get_tree().create_timer(1.0).timeout` |
| `connect("pressed", self, "_on_pressed")` | `pressed.connect(_on_pressed)` |
| `export var` / `onready var` / `tool` | `@export var` / `@onready var` / `@tool` |
| `scene.instance()` | `scene.instantiate()` |
| `TileMap` | `TileMapLayer`（4.3 起 TileMap 已弃用） |
| `Tween` 节点 | `create_tween()` |
| `OS.get_ticks_msec()` | `Time.get_ticks_msec()` |
| `rand_range()` / `randi() % n` | `randf_range()` / `randi_range()` |
| `arr.empty()` | `arr.is_empty()` |
| `setget` | 属性的 `set(value):` / `get:` 块 |
| `PoolStringArray` 等 | `PackedStringArray` 等 |
| Control 的 `rect_position` / `rect_size` | `position` / `size` |

### 代码风格

- 全部静态类型：`var speed: float = 200.0`，`func _ready() -> void:`。
- 缩进用 Tab（Godot 默认，混用空格会报错）。
- 命名：文件、函数、变量、信号用 `snake_case`；类和节点用 `PascalCase`；常量用 `UPPER_SNAKE`。信号用过去式：`health_changed`、`died`。
- 一个场景配一个同名脚本：`player.tscn` + `player.gd`。可复用的脚本加 `class_name`。
- 可调参数用 `@export`，不写死数字。深层节点引用用 `%UniqueName`，不写长路径。
- 优先组合（子节点）而不是继承。
- 节点之间通信遵循「向下调用、向上发信号」：父节点直接调子节点方法，子节点通过信号通知父节点。

## 每课交付标准

一课完成的定义：

1. `--import` 和 `--quit-after 3` 的输出里没有 `SCRIPT ERROR` 和 `ERROR:`。
2. 每个 `.gd` 通过 `--check-only`。
3. 本课 `README.md` 包含：学习目标、核心概念讲解（为什么这么设计）、分步骤操作（含编辑器里的操作路径）、练习题和参考答案、常见错误与排查。
4. 根目录 `README.md` 的进度表已更新。
5. 如果本课引入了新的通用概念或踩坑，追加到 `docs/`。
6. 跑 `python tools/build_html.py` 重新生成全部 HTML，`.html` 和 `.md` 一起保留。

## 验证技巧（已实测）

- **截图确认画面**：`"$GODOT" --path <proj> --write-movie <dir>/frame.png --fixed-fps 10 --quit-after 12` 会弹出窗口渲染 12 帧 PNG（Movie Maker 模式），用 Read 工具看最后一帧。需要真实窗口，不能加 `--headless`。预览图存到 `docs/images/NN_preview.png` 并在该课 README 里引用。
- **无头功能测试**：写一个 `extends SceneTree` 的脚本，`_init` 里 `run.call_deferred()`，在 `run` 里 `load("res://scenes/main.tscn").instantiate()` 加到 `root`，用 `Input.parse_input_event()` 模拟按键和鼠标，`await process_frame` 等一帧后断言，最后 `quit(失败数)`。把工程复制到 scratchpad 再把测试脚本放进去跑：`"$GODOT" --headless --path <copy> -s res://test.gd`，不要把测试脚本留在课程工程里。
  - 无头模式窗口只有 64×64，且收不到"鼠标进入窗口"事件。模拟鼠标点击前必须先 `root.size = Vector2i(1152, 648)` 和 `root.notification(Viewport.NOTIFICATION_VP_MOUSE_ENTER)`，再发一个 `InputEventMouseMotion` 到目标位置，否则 Button 收得到事件但不会触发 `pressed`。键盘事件不需要这些处理。
  - 用 `Input.parse_input_event()` 而不是 `root.push_input()`，前者会同时更新 `Input.is_action_just_pressed()` 的状态。
- **验证练习题参考答案**：把答案套进工程副本跑 `--check-only` 和冒烟测试，再写进 README。
