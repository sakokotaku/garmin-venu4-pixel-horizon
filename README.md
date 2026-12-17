# Pixel Horizon · Garmin Venu 4 (45mm) 纯电子表盘

> 为 **Garmin Venu 4 (45mm, 454×454 圆形 AMOLED)** 打造的 Google Pixel Watch / Material 3 风格原生感纯电子表盘。  
> 彻底反拟物（零指针、零写实贴图、纯黑底色省电护屏），严格执行 **一瞥可读 / 视觉对齐 / 等宽数字** 排版铁律。

---

## 一、快速使用（远程另一台电脑直取直装）

- **真机安装包直链**：[`watchface/bin/PixelHorizon.prg`](watchface/bin/PixelHorizon.prg)（Release 编译包，0 Error / 0 Warning）
- **手表安装方法**：
  1. 用数据线将 Garmin Venu 4 连上电脑，下载或拷贝 [`watchface/bin/PixelHorizon.prg`](watchface/bin/PixelHorizon.prg)。
  2. 粘贴到手表存储目录 `Internal Storage\GARMIN\APPS\` 下，安全弹出即可佩戴。
  3. **手表端切换样式与配色**：长按表盘 → `自定义 (Customize)` → `设置 (Settings)`，可离线一键切换 **4 套表盘样式** 与 **2 套高对比配色**（国际橙红 `#FF5A26` / 纯粹极简白 `#FFFFFF`）。
- **离线看所有原型**：在另一台电脑拉取或下载本仓库后，直接用浏览器双击打开 [`preview/`](preview/) 下的任意 `.html` 文件即可交互预览（无需服务器）。

---

## 二、当前真机包内置 4 合 1 样式标注（`PixelHorizon.prg`）

> 本次已将早期开发的「48 点阵环」重新接回真机工程，升级为完整 **4 合 1**：

| 手表菜单编号 | 样式名称 | 视觉特征与交互热区 | 对应源码 / 来源 |
| :--- | :--- | :--- | :--- |
| **1（默认）** | **河石贴边** | Venu 4 原生矢量弧形文字外扩至 `r=208`（顶部双色日期+天气 / 底部电量+步数）、左右 `r=223` 微弧托边、`134px` 等宽大时间 + 居中秒点。<br>长按顶部弧跳转天气，长按底部弧跳转步数。 | `PixelHorizonView.mc`<br>（`drawStylePebbleArc`） |
| **2** | **同心秒轨** | 外圈 `r=224` 60 格电子刻度 + **12 秒渐隐彗星秒针拖尾**、顶部 9×7 点阵天气与日期、`116px` 等宽时间配右侧圆角秒数读数窗。<br>长按顶部跳转天气，长按底部跳转步数。 | `PixelHorizonView.mc`<br>（`drawStyleConcentricTrack`） |
| **3（已回归）** | **48 点阵环** | **沿表盘最外圈 `r=220` 一圈 48 颗昼夜点阵圆点**（白昼亮白大点 / 黑夜暗灰小点 / 当前时刻亮橙红大圆点）+ 顶部左图右字气象日期 + `134px` 居中大时间 + 底部居中秒点与电量步数。<br>长按顶部跳转天气，长按底部跳转步数。 | `PixelHorizonView.mc`<br>（`drawStyleDotRing48`） |
| **4** | **极昼双轨** | `62/38` 黄金十字细线分区：上半区日期 + `134px` 居中时间 + 居中秒点，下半区左天气、右电量步数。<br>长按左下角跳转天气，长按右下角跳转步数。 | `PixelHorizonView.mc`<br>（`drawStyleDaylightSplit`） |

---

## 三、开发过的全部 20 套表盘原型总目录（全标注）

本项目共探索并保留了 **4 个交互式 HTML 预览页（共 20 套表盘设计）**，另一台电脑拉取仓库后直接用浏览器打开对应 `.html` 即可对照实看：

### 1. [`preview/index.html`](preview/index.html) — 第一代定稿四合一（4 套）
- **款式 1 · 居中光环 × 像素气象**：闭合 24h 昼夜平滑圆环 + 全居中垂直对称排版 — *已归档保留在预览页*
- **款式 2 · 48 点阵环 × 顶拼气象 + 数字秒** — **✅ 已重新合入当前真机包（样式 3）**
- **款式 3 · 闭合光环 × 60 秒光条**：闭合昼夜环 + 60 秒进度光条 + 下双栏 — *已归档保留在预览页*
- **款式 4 · 闭合光环 × 数字秒下双栏**：闭合昼夜环 + 数字秒 + 下双栏 — *已归档保留在预览页*

### 2. [`preview/pixel-soul.html`](preview/pixel-soul.html) — Pixel 灵魂终选实验室（4 套）
- **01 · 河石贴边** — **✅ 已进当前真机包（样式 1）**
- **02 · 胶囊切片**：Material 3 实心橙色反色天气胶囊 — *已按审稿意见淘汰，未上真机*
- **03 · 同心秒轨** — **✅ 已进当前真机包（样式 2）**
- **04 · 极昼双轨** — **✅ 已进当前真机包（样式 4）**

### 3. [`preview/bold.html`](preview/bold.html) — 反骨实验实验室（6 套纯电子破局原型）
- **01 · 昼夜切分屏（Horizon Flood）**：黑白光潮反色切分
- **02 · 全点阵 LED（Giant Matrix）**：全屏 5×7 复古 LED 点阵
- **03 · 贴边巨构（Edge-Bleed）**：140px 出血巨字
- **04 · 偏心日食环（Eclipse Orbit）**：偏心非对称轨道构图
- **05 · 电子翻页牌（Flat Split-Flap）**：纯平电子翻页时钟
- **06 · 半屏像素天幕（1-Bit Sky）**：半屏 1Hz 动态 1-Bit 像素天空
- *注：以上 6 套均为创意探索原型，暂未编译进真机包。*

### 4. [`preview/textflow.html`](preview/textflow.html) — 满屏文字流实验室（6 套纯文字原型）
- **A · 中文自然简报流（Edge Prose）** / **B · 英文简报（Pixel Terminal Prose）**
- **C · 满幅巨字墙（Type Wall）** / **D · 英文词钟流（Word Matrix EN）**
- **E · 方块字矩阵（Hanzi Matrix）** / **F · 终端日志流（Terminal Stream）**
- *注：以上 6 套为弦宽自适应纯文字探索原型，暂未编译进真机包。*

---

## 四、规则与开发文档索引

- [`rules/design-principles.md`](rules/design-principles.md)：表盘审美与排版硬铁律（彻底反拟物 / 数据减法 / 一瞥可读 / 视觉对齐 / 等宽数字）
- [`rules/pixel-watch-reference.md`](rules/pixel-watch-reference.md)：Google Pixel Watch 设计师访谈精华与全中文设计术语表
- [`rules/active-projects.md`](rules/active-projects.md)：在途专项进度与交接状态
- [`CHANGELOG.md`](CHANGELOG.md)：版本变更流水账
- [`scripts/generate_fonts.py`](scripts/generate_fonts.py) & [`scripts/build.ps1`](scripts/build.ps1)：等宽 BMFont 切图脚本与一键编译脚本
