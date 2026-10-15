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

## 课程进度

### 阶段 0：入门（引擎基础）

| 课 | 标题 | 内容 | 状态 |
|---|---|---|---|
| 01 | [Hello Godot：节点、场景与第一个脚本](lessons/01_hello_godot/README.md) | 节点、场景树、`_ready` / `_process`、delta、`$` 引用、`@export` | ✅ 已发布 |
| 02 | [信号与输入：点击计数器](lessons/02_signals_and_input/README.md) | `Button`、信号连接、`Input`、输入映射 | ✅ 已发布 |
| 03 | [Timer 与 Tween：让画面活起来](lessons/03_timer_and_tween/README.md) | `Timer`、`await create_timer()`、`create_tween()`、缓动曲线、串联与并行、`pivot_offset` | ✅ 已发布 |
| 04 | 阶段小项目：打地鼠 | 随机位置、限时目标、开始/结束界面，综合前三课 | ⬜ 未开始 |

### 后续阶段

| 阶段 | 主题 | 阶段小项目 | 状态 |
|---|---|---|---|
| 1 | 2D 核心：精灵、物理体、碰撞、瓦片地图、相机 | 躲避球 | ⬜ 未开始 |
| 2 | 游戏系统：单例、状态机、UI、存档、音频 | 平台跳跃 | ⬜ 未开始 |
| 3 | 进阶：Resource、对象池、Shader、粒子、导航 | 俯视射击 Roguelite | ⬜ 未开始 |
| 4 | 工程化：架构、测试、性能、本地化 | 重构阶段 3 | ⬜ 未开始 |
| 5 | 商用：多平台导出、平台服务、发布 | `capstone/` 可上架 demo | ⬜ 未开始 |

## 目录说明

- `lessons/` 每课一个独立工程
- `docs/` 跨课程的参考资料：[概念速查](docs/concepts.md)
- `tools/build_html.py` 把所有 Markdown 转成同目录的 HTML，改完文档跑一次
- `capstone/` 阶段 5 的完整项目（尚未开始）
- `CLAUDE.md` 给 Claude Code 的项目约定

## 环境

- Godot 4.7.2 stable，路径 `E:\Tools\Godot_v4.7.2-stable_win64\`
- 渲染器统一用「兼容」（gl_compatibility）
