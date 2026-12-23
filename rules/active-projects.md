# 在途专项 (Active Projects)

## 专项：Garmin Venu 4 (45mm) Pixel Watch 风格表盘

- **目标**：为 Garmin Venu 4 (45mm, 1.4 英寸圆形 AMOLED, 454×454 px) 设计并制作一款 Google Pixel Watch / Material You 风格的原生感电子表盘，最终产出可直接在真机安装的 `.prg` 文件（或 `.iq` 包）。
- **用户约束**：非编程背景，全程由 AI 负责代码、字体切图、编译脚本与排坑；优先采用「先可视化预览定稿，再编译上机」的零代码体验流程。
- **已完成**：
  - 确认设备型号与屏幕参数：Venu 4 45mm（454×454 圆形 AMOLED，Connect IQ API Level 6.0+）。
  - 检测本机工具链：已具备 JDK 21、VS Code、Git、Python、Node.js；尚未安装 Garmin Connect IQ SDK。
  - 核实佳明平台能力边界：系统原生支持天气/温差/风向/日出日落（`Toybox.Weather`），但表盘常驻磁力计指南针受固件省电策略限制不可持续旋转，需以风向+太阳方位环等真机可行方案替代。
  - 初始化工作区治理文件：`AGENTS.md`、`CHANGELOG.md`、`rules/active-projects.md`。
  - 完成两轮深度拷问并与用户达成完整审美共识，沉淀至 `rules/design-principles.md` 并登记到 `AGENTS.md`：彻底反拟物（零指针、零写实图、零拟物贴图）、只留 5 项核心信息（横向统一字重时间 + 日期 + 简洁天气 + 极低调电量与步数）、接受纯电子原生像素点阵或抽象几何表达。
  - 根据 Round 4 反馈精准修复 4 处细节（改用左右对齐+几何圆点彻底根治冒号与宽数字粘连、将像素天气精简为无底格 9×7 微型点阵、提亮 24h 外环下半夜圈使 360° 完整闭合、围绕用户认可的 04 排版优雅融入不冲突的实时秒数）。
  - 按用户指正恢复「居中垂直对称光环版（截图款）」并扩展为 **4 套差异化排版全集**（1 居中光环垂直对称 / 2 48点阵环顶左画右字+数字秒 / 3 闭合光环+60秒光条下双栏 / 4 闭合光环+数字秒下双栏），同步更新 `preview/index.html`、`scripts/generate_fonts.py`（补齐 `剩距已入明hm` 字符并重切 BMFont）、`PixelHorizonSettings.mc`、`PixelHorizonView.mc` 与 `rules/design-principles.md`。
  - 已完成整套 Venu 4 (45mm) Connect IQ 三合一工程 `watchface/`：
    - 离线下载 `Outfit-Bold` / `Outfit-Medium` / `JetBrainsMono-SemiBold` 字体，通过 `scripts/generate_fonts.py` 生成 6 套 8-bit 抗锯齿 BMFont（`.fnt` + `.png`）及 60×60 `launcher_icon.png`。
    - 完整编写 Monkey C 源码：`PixelHorizonApp.mc`、`PixelHorizonSettings.mc`（手表端原生 `Menu2` 设置菜单，支持离线 `.prg` 直接切换 A/B/C 三样式与橙红/纯白两配色）、`PixelHorizonDelegate.mc`（长按天气/步数跳转原生详情）、`PixelHorizonView.mc`（真实 `Toybox.Weather` 50+ 天气码映射 9×7 像素点阵、真实日出日落驱动 360° 昼夜环、AMOLED `<5%` 像素位移防烧屏 AOD）。
    - 编写一键编译与模拟器脚本 `scripts/build.ps1`（自动发现 SDK、自动生成 4096-bit 签名密钥并编译 `PixelHorizon.prg`）。
  - 已检测到本机安装 **Connect IQ SDK 9.3.1**，并自动生成 4096-bit 签名密钥 `keys/developer_key.der`。
  - 修复 `manifest.xml` 权限名（`Complications` → `ComplicationSubscriber`）与 `PixelHorizonView.mc` 严格类型警告，经 SDK 9.3.1 `-l 2` 预编译校验通过（**0 Error / 0 代码 Warning**，全部 6 套自定义位图字体编译无误）。
  - 调整 `scripts/generate_fonts.py` 将 `launcher_icon.png` 精准适配为 Venu 4 45mm 原生规格 `65×65`，重新生成全部 6 套抗锯齿 BMFont 与图标。
  - 成功编译 Venu 4 45mm Release 真机包 `watchface/bin/PixelHorizon.prg`（**36.1 KB，0 Error / 0 Warning**），并已加载至 Garmin 官方 Venu 4 (45mm) 模拟器运行（零启动崩溃/异常）。
  - 针对「不丑但太中规中矩」反馈，新增独立实验探索页 `preview/bold.html`（6 套彻底打破居中三段式的纯电子破局方向：01 黑白光潮反色切分 / 02 全屏 5×7 LED 点阵 / 03 出血巨字 / 04 偏心日食环 / 05 纯平电子翻页牌 / 06 半屏 1Hz 1-Bit 像素天幕），保留原有 `preview/index.html` 与 `watchface/` 四合一成品原封不动；Node 语法检查通过。
  - 按用户「Edge-to-Edge 满屏文字流」新方向，新增独立实验探索页 `preview/textflow.html`（6 套纯文字铺满圆屏方向：A 中文自然简报 / B 英文 Pixel 终端简报 / C 满幅巨字墙 / D 13×11 英文词钟矩阵 / E 11×10 中文方块字矩阵 / F 极客终端日志流），内置弦宽防裁切缩放与 Venu 4 真机字体内存评估；Node 语法检查通过。
  - 收集并精读 10 组 Google Pixel Watch / Wear OS 设计师访谈字幕与官方文档，沉淀参考语料与 21 条中英表盘设计术语词典至 `rules/pixel-watch-reference.md`，并在 `AGENTS.md` 登记索引。
  - 将「一瞥可读、视觉对齐、等宽数字」正式写入 `rules/design-principles.md` 第 4 节作为硬铁律，并新建独立预览页 `preview/pixel-soul.html`；经用户筛选最终拍板「1 河石贴边 / 2 同心秒轨 / 3 极昼双轨」3 合 1 方案。
  - 升级 `scripts/generate_fonts.py` 为时间与秒数 BMFont 锁定等宽数字槽位（`time_118` 81px、`time_104` 71px、`sec_22` 15px）并精简更新 `fonts.xml`（5 套字体）；改写 `PixelHorizonSettings.mc`（3 合 1 菜单与 12 秒彗星拖尾色阶）、`PixelHorizonDelegate.mc`（匹配 3 套布局的长按天气/步数热区）与 `PixelHorizonView.mc`（`1 · 河石贴边` 使用 Venu 4 原生 `NotoSansSCMedium` + `drawRadialText` 弧形排版、`2 · 同心秒轨` 60 格彗星秒轨+读数窗、`3 · 极昼双轨` 62/38 中轴对称分割）。
  - 使用 Connect IQ SDK 9.3.1 以 `-w -l 2 -r` 编译通过 **33.3 KB** Release 真机包 `watchface/bin/PixelHorizon.prg`（**0 Error / 0 Warning**），并已推送至官方 Garmin Venu 4 (45mm) 模拟器运行。
  - 按用户找回「48 点阵环」的需求，将 `watchface/` 升级恢复为 **4 合 1**（`1 · 河石贴边` / `2 · 同心秒轨` / `3 · 48 点阵环` 外圈 `r=220` + 134px 等宽大时间 / `4 · 极昼双轨`），重新以 `-w -l 2 -r` 编译通过 **35.4 KB** Release 真机包 `watchface/bin/PixelHorizon.prg`；同时新建中文总览 `README.md` 标注真机 4 合 1 与全部 20 套开发原型目录，同步推送至 GitHub 私有仓库 `sakokotaku/garmin-venu4-pixel-horizon`。
  - 2026-12-23 在新分支 `feature-4in1-redesign-20261223-2008` 上完成新 4 合 1 重构与精修：撤下「河石贴边」与「极昼双轨」，将 **1 · 居中光环（默认）** 升级为上半圈东升西落「像素日月巡天」（白天 7×7 像素太阳 / 夜晚 7×7 像素弯月从左地平线升顶再落向右地平线，删掉日落文字改配居中数字秒，并在手表端设置菜单新增「光环天气图：隐藏（推荐）/ 显示」自定义项）；**2 · 同心秒轨** 提亮整圈基础刻度（`#5E687A` / `#AAB4C6`）与拖尾色阶消除视觉偏心；**3 · 60点阵秒环** 将原 1-2 外圈改为 60 颗均匀灰点秒环+8 秒渐变拖尾并保留居中数字秒；**4 · 全点阵LED** 完整移植 3-2；以 `-w -l 2 -r` 零报错零警告编出 **43.3 KB** Release 包 `PixelHorizon.prg`，同步更新 `preview/{index,pixel-soul,bold}.html`、`docs/screenshots/*.png` 与 `README.md`。
- **当前卡点 / 待用户验收**：
  1. 新改动已提交在本地分支 `feature-4in1-redesign-20261223-2008` 上，待用户验收并确认是否合并回 `main` 及推送远端 `origin/main`。
- **下次第一步入口**：如确认满意则合并 `feature-4in1-redesign-20261223-2008` 至 `main` 并推送，随后将 `watchface/bin/PixelHorizon.prg` 拷入 Venu 4 真机实测。
