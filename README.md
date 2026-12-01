# LearnGodot：从零到商用的 Godot 4 2D 游戏课程

用 Godot 4.7.2 逐课学习 2D 游戏开发。每一课是一个独立的 Godot 工程，可以单独打开、运行、对照。

## 怎么学

1. 用浏览器打开某一课的 `README.html`（双击即可，`README.md` 是它的源文件），先看「核心概念」。
2. 按「动手操作」在编辑器里自己搭一遍。
3. 打开该课的工程对照，运行，做练习题。
4. 学完告诉 Claude，进入下一课。

打开某一课的工程（以第 01 课为例）：

```bash
"/e/Tools/Godot_v4.7.2-stable_win64/Godot_v4.7.2-stable_win64.exe" --editor --path lessons/01_hello_godot
```

或者在 Godot 项目管理器里点「导入」，选该课的 `project.godot`。

## 课程总览

全程 6 个阶段、58 课，另有 1 个选修专题，课号跨阶段连续编号。每个阶段先学几个零件，最后用一个阶段小项目把它们拼起来；阶段 3 做出来的 Roguelite 会在阶段 4 被重构成团队级代码，阶段 5 再把它打包成可上架的成品。课数是规划，学习过程中可以合并或拆分。

| 阶段 | 主题 | 课号 | 阶段小项目 | 进度 |
|---|---|---|---|---|
| [0 入门](#stage-0) | 引擎基础 | 01～04 | 打地鼠 | 4 / 4 ✅ |
| [1 2D 核心](#stage-1) | 让东西动起来 | 05～12 | 躲避球（Dodge the Creeps） | 1 / 8 |
| [2 游戏系统](#stage-2) | 把 demo 变成游戏 | 13～23 | 平台跳跃小游戏 | 0 / 11 |
| [3 进阶](#stage-3) | 表现力与数据驱动 | 24～37 | 俯视射击 Roguelite | 0 / 14 |
| [4 工程化](#stage-4) | 像团队一样开发 | 38～46 | 重构阶段 3 的 Roguelite | 0 / 9 |
| [5 商用](#stage-5) | 移动端适配与发布 | 47～58 | `capstone/` 可上架 demo | 0 / 12 |
| [选修](#stage-x) | 按需学的专题 | E1 | 无 | 0 / 1 |

状态说明：✅ 已发布（标题可点击进入教程）· 👉 下一课 · ⬜ 未开始（发布后补上链接）。

## 课程表

### 阶段 0：入门（引擎基础） {#stage-0}

| 课 | 标题 | 内容 | 状态 |
|---|---|---|---|
| 01 | [Hello Godot：节点、场景与第一个脚本](lessons/01_hello_godot/README.md) | 节点、场景树、`_ready` / `_process`、delta、`$` 引用、`@export` | ✅ 已发布 |
| 02 | [信号与输入：点击计数器](lessons/02_signals_and_input/README.md) | `Button`、信号连接、`Input`、输入映射 | ✅ 已发布 |
| 03 | [Timer 与 Tween：让画面活起来](lessons/03_timer_and_tween/README.md) | `Timer`、`await create_timer()`、`create_tween()`、缓动曲线、串联与并行、`pivot_offset` | ✅ 已发布 |
| 04 | [阶段小项目：打地鼠](lessons/04_whack_a_mole/README.md) | 独立场景与实例化、带参数的信号、随机、`enum` 状态、`GridContainer`，综合前三课 | ✅ 已发布 |

### 阶段 1：2D 核心（让东西动起来） {#stage-1}

| 课 | 标题 | 内容 | 状态 |
|---|---|---|---|
| 05 | [Sprite2D 与 AnimatedSprite2D：精灵与帧动画](lessons/05_sprites_and_animation/README.md) | 导入图片与纹理过滤（像素风）、精灵表切分、`SpriteFrames`、播放与切换动画、`flip_h` 翻转、`z_index` 层级 | ✅ 已发布 |
| 06 | CharacterBody2D：键盘控制角色 | `velocity`、`move_and_slide()`、`Input.get_vector()`、归一化与速度、`clamp` 限制在屏幕内、按移动方向切换动画 | 👉 下一课 |
| 07 | Area2D 与碰撞检测 | `CollisionShape2D`、`body_entered` / `area_entered`、碰撞层与遮罩入门、分组（group）、`queue_free()` | ⬜ 未开始 |
| 08 | 物理体全家福：StaticBody2D 与 RigidBody2D | `StaticBody2D` / `RigidBody2D` / `AnimatableBody2D` 各管什么、质量与重力缩放、力与冲量、物理材质（摩擦 / 弹性）、`contact_monitor` 碰撞回调、四种物理体怎么选 | ⬜ 未开始 |
| 09 | 场景实例化与生成器 | `PackedScene` 与 `preload`、Timer 驱动生成敌人、`Path2D` / `PathFollow2D` 随机出生点、`VisibleOnScreenNotifier2D` 出屏回收、向上发信号 | ⬜ 未开始 |
| 10 | TileMapLayer 入门：用瓦片画关卡 | `TileSet` 与图集切分、在 `TileMapLayer` 上画关卡（画笔 / 矩形 / 油漆桶）、给瓦片加物理碰撞、多图层（背景 / 地面 / 装饰）、瓦片与角色的遮挡关系 | ⬜ 未开始 |
| 11 | Camera2D、CanvasLayer 与 Parallax2D | `Camera2D` 跟随、`limit` 边界、位置平滑与拖拽边距、缩放、`CanvasLayer` 让 HUD 不跟着相机走、`Parallax2D` 视差背景 | ⬜ 未开始 |
| 12 | 阶段小项目：躲避球 | 玩家、`RigidBody2D` 敌人生成、HUD 计分、开始 / 结束流程、`AudioStreamPlayer` 音乐与音效，综合第 05～11 课 | ⬜ 未开始 |

### 阶段 2：游戏系统（把 demo 变成游戏） {#stage-2}

| 课 | 标题 | 内容 | 状态 |
|---|---|---|---|
| 13 | GDScript 进阶 | 类与继承、`class_name` 与内部类、静态函数与静态变量、`Callable` 与 lambda、`await` 协程、类型化数组 / 字典、`@export_range` / `@export_group` 等导出注解、`@tool` 初识 | ⬜ 未开始 |
| 14 | Autoload 单例与全局状态 | 在项目设置里注册 Autoload、`GameManager` 管理分数与生命、跨场景数据、什么该放单例什么不该 | ⬜ 未开始 |
| 15 | 平台跳跃物理 | 重力、跳跃、`is_on_floor()`、土狼时间、跳跃缓冲、可变跳跃高度、单向平台、移动平台 | ⬜ 未开始 |
| 16 | TileMap 进阶：地形、自定义数据与代码读写 | 地形（Terrain）自动拼接、瓦片自定义数据层（伤害 / 地面材质）、动画瓦片、单向平台瓦片、场景集合瓦片（把场景当瓦片刷）、代码读写瓦片（`set_cell` / `get_cell_tile_data` / `local_to_map`）、可破坏地形 | ⬜ 未开始 |
| 17 | 有限状态机 | 从 `enum` 状态机到状态节点模式、玩家 idle / run / jump / fall / hurt、敌人巡逻 / 追击、状态切换与动画联动 | ⬜ 未开始 |
| 18 | Control UI 与 Theme | 锚点与容器布局（`VBox` / `HBox` / `Margin` / `Grid`）、`Label` / `ProgressBar` / `TextureRect`、`Theme` 与样式覆盖、HUD、暂停菜单与 `process_mode` | ⬜ 未开始 |
| 19 | UI 进阶：商业级界面的常用零件 | 九宫格（`NinePatchRect` / `StyleBoxTexture`）、`RichTextLabel` 与 BBCode、`ScrollContainer` 与长列表、焦点与手柄导航、弹窗栈管理、拖放（`_get_drag_data`）、字体导入与中文字体、UI 动效 | ⬜ 未开始 |
| 20 | 场景切换与过渡 | `change_scene_to_packed()`、关卡管理器、淡入淡出过渡、后台加载（`load_threaded_request`）与加载画面、跨场景保留 UI 层 | ⬜ 未开始 |
| 21 | 存档系统 | `FileAccess` 写 JSON 存档、`ConfigFile` 存设置、`user://` 路径、存档槽、存档版本迁移、不要直接存 Node 引用 | ⬜ 未开始 |
| 22 | 音频系统 | `AudioStreamPlayer` / `2D`、音频总线与效果器、dB 与线性音量换算、音效随机变调、音乐循环与淡入淡出、音效管理器、`AudioStreamRandomizer` | ⬜ 未开始 |
| 23 | 阶段小项目：平台跳跃小游戏 | 多关卡、收集品、敌人、生命与检查点、暂停与设置菜单、存档，综合第 13～22 课 | ⬜ 未开始 |

### 阶段 3：进阶（表现力与数据驱动） {#stage-3}

| 课 | 标题 | 内容 | 状态 |
|---|---|---|---|
| 24 | 自定义 Resource 与数据驱动 | `class_name` + `extends Resource`、用 `.tres` 配置武器 / 敌人 / 关卡、`@export` 数组、策划改数值不改代码、Resource 共享陷阱与 `duplicate()`、从 CSV / JSON 导入配置表 | ⬜ 未开始 |
| 25 | 对象池 | 为什么频繁 `instantiate` / `queue_free` 会卡、通用对象池、子弹与特效复用、回收时机与状态重置 | ⬜ 未开始 |
| 26 | 物理层、射线与 ShapeCast | 物理层命名与规划、`RayCast2D` / `ShapeCast2D`、`PhysicsDirectSpaceState2D` 手动射线、视线检测、子弹穿透与反弹 | ⬜ 未开始 |
| 27 | 战斗系统基础：Hitbox 与 Hurtbox | `Hitbox` / `Hurtbox` 双 `Area2D` 模式、伤害数据（`Resource`）、生命值与死亡流程、无敌帧、击退、伤害飘字、敌我阵营与物理层配合 | ⬜ 未开始 |
| 28 | NavigationAgent2D 寻路 | `NavigationRegion2D` 烘焙、`NavigationAgent2D` 跟随路径、避障、动态障碍、寻路与状态机结合 | ⬜ 未开始 |
| 29 | AnimationPlayer 与 AnimationTree | 关键帧动画、动画驱动属性与方法调用、`AnimationTree` 状态机与 BlendSpace、攻击帧判定、动画事件 | ⬜ 未开始 |
| 30 | 骨骼动画 Skeleton2D | `Skeleton2D` / `Bone2D`、`Polygon2D` 网格与蒙皮权重、切片动画（cutout）、IK 入门、和帧动画怎么选、第三方骨骼方案（Spine）的取舍 | ⬜ 未开始 |
| 31 | 粒子与游戏手感 | `GPUParticles2D` / `CPUParticles2D`、爆炸与拖尾、屏幕震动、顿帧（hit stop）、受击闪白与击退，让打击感"对味" | ⬜ 未开始 |
| 32 | 自定义绘制与 SubViewport | `_draw()` 与 `queue_redraw()`、画线 / 圆 / 多边形、`Line2D` 拖尾与激光、`Polygon2D`、`SubViewport` 渲染到纹理、小地图、调试可视化 | ⬜ 未开始 |
| 33 | Shader 入门 | `canvas_item` 着色器、`uniform` 参数、受击闪白、溶解、描边、全屏后处理、`ShaderMaterial` 共享陷阱 | ⬜ 未开始 |
| 34 | 2D 光照与阴影 | `PointLight2D` / `DirectionalLight2D`、`LightOccluder2D`、`CanvasModulate` 昼夜、法线贴图、光照性能注意 | ⬜ 未开始 |
| 35 | 背包与物品系统 | 物品 `Resource` 定义、背包数据与 UI 分离、格子与堆叠、拖放换位、拾取与使用、装备影响属性、与存档联动 | ⬜ 未开始 |
| 36 | 程序化生成与 Roguelite 循环 | 房间模板随机拼接、种子与可复现随机、掉落表与权重随机、局内升级、一局的开始 / 结束流程、用代码铺 `TileMapLayer`（`set_cells_terrain_connect`） | ⬜ 未开始 |
| 37 | 阶段小项目：俯视射击 Roguelite | 随机房间、多种武器与敌人、寻路、粒子与光照、局内成长，综合第 24～36 课 | ⬜ 未开始 |

### 阶段 4：工程化（像团队一样开发） {#stage-4}

| 课 | 标题 | 内容 | 状态 |
|---|---|---|---|
| 38 | 组件化架构 | `HealthComponent` / `HitboxComponent` / `HurtboxComponent`、组合优于继承、可复用组件的接口设计 | ⬜ 未开始 |
| 39 | 事件总线与解耦 | 全局信号总线、观察者模式、避免硬引用与长路径 `get_node`、什么时候用总线什么时候直连 | ⬜ 未开始 |
| 40 | 单元测试 GUT | 安装 GUT、测试纯逻辑与场景、模拟输入、用测试复现并修 bug、命令行跑测试 | ⬜ 未开始 |
| 41 | 调试器与性能分析 | 断点与远程场景树、Profiler / Monitor、draw calls 与纹理图集、常见性能陷阱（`_process` 滥用、字符串拼接、物理层过多）、`WorkerThreadPool` 多线程 | ⬜ 未开始 |
| 42 | 编辑器扩展：@tool 与 EditorPlugin | `@tool` 脚本、`EditorPlugin` 与自定义停靠面板、自定义检查器、`EditorScript` 批处理、AssetLib 与第三方插件的评估和升级 | ⬜ 未开始 |
| 43 | 本地化 | `TranslationServer`、CSV / PO 翻译表、`tr()` 与占位符、中英文字体回退、运行时切换语言、文本长度适配 | ⬜ 未开始 |
| 44 | 输入重映射与设置菜单 | `InputMap` 运行时改键、手柄支持与震动、键位冲突处理、设置菜单（画面 / 音量 / 按键）与持久化 | ⬜ 未开始 |
| 45 | 版本控制与项目规范 | Git 对 Godot 的注意事项、`.gitignore`、`.tscn` 冲突处理、Git LFS 管资源、目录与命名规范、Code Review 清单 | ⬜ 未开始 |
| 46 | 阶段小项目：重构 Roguelite | 用组件化、事件总线、测试重构第 37 课，加入本地化与设置菜单 | ⬜ 未开始 |

### 阶段 5：商用（移动端适配与发布） {#stage-5}

| 课 | 标题 | 内容 | 状态 |
|---|---|---|---|
| 47 | 多分辨率与 UI 适配 | 视口拉伸模式（`canvas_items` / `viewport`）、宽高比（`keep` / `expand`）、锚点适配任意比例、横竖屏切换、UI 缩放因子、用多种分辨率测试 | ⬜ 未开始 |
| 48 | 刘海屏与安全区 | `DisplayServer.get_display_safe_area()` / `get_display_cutouts()`、封装 SafeArea 容器把 UI 挤进安全区、Android 沉浸模式与状态栏、iOS 底部 Home 指示条、桌面端模拟安全区测试 | ⬜ 未开始 |
| 49 | 移动端生命周期 | 切后台 / 回前台（`NOTIFICATION_APPLICATION_PAUSED` / `RESUMED` / `FOCUS_IN` / `FOCUS_OUT`）、自动暂停与自动存档、来电打断、Android 返回键（`WM_GO_BACK_REQUEST`）、低内存警告（`OS_MEMORY_WARNING`）、低功耗模式、桌面端关闭请求 | ⬜ 未开始 |
| 50 | 触屏输入 | `TouchScreenButton`、虚拟摇杆、多点触控与手势、触摸模拟鼠标的项目设置、点击穿透与 UI 优先级、手感调优 | ⬜ 未开始 |
| 51 | 导出 Windows / Android / Web | 导出模板、Android SDK / JDK / 签名 keystore、图标与启动画面、Web 导出与 SharedArrayBuffer、包体裁剪、`export_presets.cfg` | ⬜ 未开始 |
| 52 | 自动化构建与 CI | 命令行导出、导出预设与签名密钥的安全存放、GitHub Actions 自动出包、版本号自动递增、构建产物归档 | ⬜ 未开始 |
| 53 | 平台服务抽象层 | 广告 / 内购 / 成就 / 排行榜的接口设计、桌面桩实现、Android 插件机制（v2）、运行时按平台注入实现、测试模式 | ⬜ 未开始 |
| 54 | HTTPRequest 与在线服务 | `HTTPRequest` 节点、JSON 请求与解析、超时 / 重试 / 离线降级、远程配置、排行榜接口、请求签名与基本防刷 | ⬜ 未开始 |
| 55 | 存档加密与云存档 | `FileAccess.open_encrypted_with_pass()`、校验与防篡改、密钥管理、云存档同步思路与冲突处理 | ⬜ 未开始 |
| 56 | 崩溃日志与埋点分析 | 统一日志系统、日志文件轮转、捕获错误与堆栈、远程调试（`adb logcat`）、错误上报接口、埋点事件抽象 | ⬜ 未开始 |
| 57 | 发布检查清单与上架 | 版本号与构建号、图标与商店素材、隐私政策与权限声明、性能预算、QA 清单、灰度与热修思路 | ⬜ 未开始 |
| 58 | Capstone：可上架的完整 demo | 从 `capstone/` 搭起：集成全部系统，走完发布清单，产出 Windows / Android / Web 三端包 | ⬜ 未开始 |

### 选修专题（按需学，不计入主线进度） {#stage-x}

主线做单机 2D 游戏用不到，但 Godot 里分量不小的模块放在这里。想学的时候告诉 Claude，可以插在任意两课之间。

| 课 | 标题 | 内容 | 状态 |
|---|---|---|---|
| E1 | 多人联机入门 | 高层多人 API（`MultiplayerAPI` / ENet）、`@rpc`、`MultiplayerSpawner` / `MultiplayerSynchronizer`、主机权威、大厅与断线处理 | ⬜ 未开始 |

## 目录说明

- `lessons/` 每课一个独立工程
- `docs/` 跨课程的参考资料：[概念速查](docs/concepts.md)
- `tools/build_html.py` 把所有 Markdown 转成同目录的 HTML，改完文档跑一次
- `capstone/` 阶段 5 的完整项目（尚未开始）
- `CLAUDE.md` 给 Claude Code 的项目约定

## 环境

- Godot 4.7.2 stable，路径 `E:\Tools\Godot_v4.7.2-stable_win64\`
- 渲染器统一用「兼容」（gl_compatibility）
