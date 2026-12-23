# CHANGELOG

## 2026-12-23 (Venu 4 真机佩戴复盘精修：外圈降噪消黑边、去双秒针打架、统一 7×7 极简气象与选款指南)
- `watchface/source/PixelHorizon{Settings,View}.mc` & `watchface/bin/PixelHorizon.prg`：样式 5/6 降噪升级为 **`5 · 冷灰秒环`** / **`6 · 冷灰电量条`**（`3px` `#4A5260` + 12/3/6/9 四向纯黑断口消解物理厚黑边，样式 5 取消右下重复数字秒并升级为正中上提 `134px` 大时间，样式 6 移除右下重复电量文字）；样式 3（`60点阵秒环`）取消下方重复数字秒；样式 1（`居中光环`）上半弧收细柔化为 `3px` 银灰（`#B4BECD`）并去掉 3/9 点棱角横杠改留纯黑断口；全部天气点阵统一收拢为高对比 7×7 极简符号并修正 `drawMiniPixelSprite` 自适应列宽；重编 8 合 1 Release 包（46.4 KB）。
- `preview/index.html` & `docs/screenshots/index-0{1,2,3,4}.png`：完整同步上述 4 项真机精修并重拍全部 4 张高清圆屏截图。
- `rules/{design-principles,active-projects}.md` & `README.md`：沉淀第 5 条硬铁律「外圈低明度退让消解物理黑边 & 单一动态焦点」，在 README 增设「一句话选款指南」与真机实拍复盘思考，合并至 `main` 并推送 `origin/main`。
- 验证：`monkeyc -w -l 2 -r` 零报错零警告编出 46.4 KB 真机包，人工看图核验全部 4 张新截图无重叠、外环自然融黑边且 7×7 弯月利落清晰，`git push origin main` 推送成功。

## 2026-12-23 (升级为 8 合 1 全家桶保留全部经典与新款式、新增 MTP 一键装表脚本并推送 GitHub)
- `watchface/source/PixelHorizon{Settings,Delegate,View}.mc` & `watchface/bin/PixelHorizon.prg`：保留全部经典与新演进款式，升级为 **8 合 1 全家桶**（`1 · 居中光环` / `2 · 同心秒轨` / `3 · 60点阵秒环` / `4 · 全点阵LED` / `5 · 纯白秒环` / `6 · 纯白电量条` / `7 · 河石贴边` / `8 · 极昼双轨`），补齐全部 8 套长按天气/步数热区与 AOD 布局，以 `-w -l 2 -r` 零报错零警告编出 **46.9 KB** Release 真机包。
- `scripts/deploy_mtp.ps1`：新增 Windows USB MTP 自动发现与导入脚本（经 `Shell.Application` 直拷 `PixelHorizon.prg` 至手表 `Internal Storage\GARMIN\APPS\`）。
- `README.md`、`rules/{design-principles,active-projects}.md`：更新首页为 8 合 1 全家桶 4×2 视觉画廊，新增「设计演进与思考实录（为什么这样改）」独立板块完整记录每一项改动的设计逻辑，合并分支至 `main` 并推送 `origin/main`。
- 验证：`monkeyc -w -l 2 -r` 零报错零警告编出 46.9 KB 真机包，`deploy_mtp.ps1` 通过 PowerShell AST 语法校验，`git push origin main` 推送成功（当时未检测到已连接的 Venu 4 MTP 设备，待插线后可直接运行脚本导入）。

## 2026-12-23 (款式 3/4 升级为「整圈纯白大圆环 + 橙红圆点秒针」，真机扩充为 5 合 1)
- `preview/index.html` & `docs/screenshots/{index-03,index-04}.png`：将款式 3 与款式 4 外圈升级为 360° 完整纯白大圆环（`#EEF2F8`）+ 60fps 平滑滚动橙红圆点秒针（带纯黑隔离圈），款式 3 中轴横条同步转为冷静电量进度条避免重复走秒，下双栏移除日落冗余行并刷新两张高清圆屏截图。
- `watchface/source/PixelHorizon{Settings,Delegate,View}.mc` & `watchface/bin/PixelHorizon.prg`：将真机表盘从 4 合 1 扩充为 **5 合 1**，新增第 5 款 **`5 · 纯白秒环`**（`drawStyleWhiteRingSeconds`，完整 360° 亮白大圆环 + 1Hz 硬件秒点 + 光学居中时间与右下数字秒 + 左天气/右步数电量下双栏），补齐样式 5 左下天气/右下步数长按热区，重新编译 Release 包（44.4 KB）。
- 验证：`monkeyc -w -l 2 -r` 零报错零警告编出 44.4 KB 真机包，人工看图核验 `index-03.png` 与 `index-04.png` 外环饱满清晰、下双栏对齐无重叠，于分支 `feature-4in1-redesign-20261223-2008` 完成本地提交。

## 2026-12-23 (居中光环下半电量弧改为两侧对称向 6 点居中收缩)
- `watchface/source/PixelHorizonView.mc`、`watchface/bin/PixelHorizon.prg`、`preview/index.html` & `docs/screenshots/index-01.png`：将样式 1（`drawStyleCenteredHalo`）下半电量弧从单向（左→右）改为以 6 点（`270°`）为中心向左右对称展开/收缩（`270° ± bat%×86°`），确保 1%～100% 任意电量下整表左右重心恒稳不偏斜，低电 `≤20%` 时正底居中亮起橙红预警弧；重编 Release 包（43.5 KB）并刷新 `index-01.png`。
- 验证：`monkeyc -w -l 2 -r` 零报错零警告编出 43.5 KB 真机包，人工看图核验 84% 正常电量与 18% 低电预警两种状态均严格左右对称，于分支 `feature-4in1-redesign-20261223-2008` 完成本地提交。

## 2026-12-23 (居中光环上半弧统一为整条亮白双色环，增强对称与辨识度)
- `watchface/source/PixelHorizonView.mc`、`watchface/bin/PixelHorizon.prg`、`preview/index.html` & `docs/screenshots/index-01.png`：将样式 1（`drawStyleCenteredHalo`）上半天幕弧从按进度截断改为整条贯通亮白弧（`#EEF2F8` + 圆形端点），像素太阳/弯月在其上顺滑东升西落，下半弧保持冷灰电量弧（`≤20%` 橙红预警），形成强烈“上白下灰”对称双色环视觉；重编 Release 包（43.4 KB）并刷新 `index-01.png`。
- 验证：`monkeyc -w -l 2 -r` 零报错零警告编出 43.4 KB 真机包，人工看图核验白天太阳与夜间弯月+低电预警状态均对称清晰，于分支 `feature-4in1-redesign-20261223-2008` 完成本地提交。

## 2026-12-23 (居中光环下半弧升级为 0%–100% 手表电量弧，消除装饰废线)
- `watchface/source/PixelHorizonView.mc` & `watchface/bin/PixelHorizon.prg`：将样式 1（`drawStyleCenteredHalo`）下半圆从纯闭合装饰线升级为 `0%–100%` 手表电量弧（左 184°=0% → 正底 270°=50% → 右 356°=100%，平时低调冷银灰 `#8F9BB0`、电量 `≤20%` 自动加粗并高亮为点缀橙红预警），与上半圈东升西落像素日月弧以左右地平线刻度干净分隔；重编 Release 包（43.5 KB）。
- `preview/index.html`、`docs/screenshots/index-01.png`、`README.md`、`rules/active-projects.md`：同步下半圈电量弧渲染逻辑，刷新 `index-01.png` 与文档说明。
- 验证：`monkeyc -w -l 2 -r` 零报错零警告编出 43.5 KB 真机包，人工看图核验正常电量（84%）与低电预警（18%）两种状态均清晰无重叠，于分支 `feature-4in1-redesign-20261223-2008` 完成本地提交。

## 2026-12-23 (居中光环升级为「上半圈东升西落 · 像素日月巡天」并新增光环天气图自定义开关)
- `watchface/source/PixelHorizonSettings.mc`：手表端原生 `Menu2` 设置菜单新增第 3 项 `光环天气图`（`ph_halo_icon`，默认 `隐藏（推荐）` / 可切换 `显示`）。
- `watchface/source/PixelHorizonView.mc` & `watchface/bin/PixelHorizon.prg`：将样式 1（`drawStyleCenteredHalo`）重构为上半圈东升西落天幕弧（`r=208`，白天 7×7 像素太阳、入夜 7×7 像素弯月从 9 点升至 12 点再落至 3 点，下半圈暗灰闭合），删掉日出/日落倒计时文字并改配居中数字秒，支持按设置开关顶部像素天气图，同时清理未使用的日落格式化辅助函数；重编 Release 包（43.3 KB）。
- `preview/index.html`、`docs/screenshots/index-01.png`、`README.md`、`rules/active-projects.md`：同步上半圈像素日月巡天渲染并在控制栏增加「光环天气图」实时切换按钮，重拍并刷新 [index-01.png] 展板与说明。
- 验证：`monkeyc -w -l 2 -r` 零报错零警告编出 43.3 KB 真机包，人工看图核验白天太阳、夜间弯月与正午开启天气图 3 种状态均清晰无遮挡，于分支 `feature-4in1-redesign-20261223-2008` 完成本地提交。

## 2026-12-23 (新 4 合 1 改版：接入 1-1 居中光环与 3-2 全点阵 LED、1-2 改 60 点阵秒环、提亮同心秒轨底圈)
- `scripts/generate_fonts.py` & `watchface/resources/fonts/{ui_28,ui_24,ui_20}.{fnt,png}`：补齐日出/日落倒计时所需字形 `出落距剩已入明hm` 并重切全部位图字体。
- `watchface/source/PixelHorizon{Settings,Delegate,View}.mc` & `watchface/bin/PixelHorizon.prg`：撤下「河石贴边」「极昼双轨」，重构为新 4 合 1（`1 · 居中光环` 默认 / `2 · 同心秒轨` 提亮整圈灰白刻度 `#5E687A`/`#AAB4C6` 与拖尾色阶消除视觉偏心 / `3 · 60点阵秒环` 将原 1-2 外圈改为 60 颗均匀灰点秒环+8 秒渐变拖尾并保留居中数字秒 / `4 · 全点阵LED` 移植 5×7 LED 矩阵时间、60 秒点阵环与低功耗点阵 AOD），统一 4 款长按顶天气/底步数热区，重新编译 Release 包（42.6 KB）。
- `preview/{index,pixel-soul,bold}.html`、`docs/screenshots/{index-02,pixel-soul-03,bold-02}.png`、`README.md`、`rules/{design-principles,active-projects}.md`：同步更新预览渲染逻辑、重拍 3 张改动样式高清圆屏截图并刷新 README 真机 4 合 1 展板与规则索引。
- 验证：`monkeyc -w -l 2 -r` 零报错零警告编出 42.6 KB 真机包，`capture_screenshots.py` 导出并经人工看图核验改动样式截图无重叠与偏心问题，于分支 `feature-4in1-redesign-20261223-2008` 完成本地提交。

## 2026-12-17 (调整 README 顶部致同行寄语措辞为温和协作风格)
- `README.md`：将顶部面向设计师的寄语替换为温和版（保留方法论开放共享与成品非商用边界），并推送至 `origin/main`。
- 验证：`git status -sb` 确认仅改动 `README.md` 与 `CHANGELOG.md` 且远端推送成功。

## 2026-12-17 (开源公开收口：CC BY-NC-SA 4.0 协议、双语宣言、设计原理置顶与跨平台脚本)
- `LICENSE`：新增 `CC BY-NC-SA 4.0`（署名-非商业性使用-相同方式共享）授权文件，明确保护成品不被商业搬运或直接复用为官方表盘，同时向个人玩家与学习者开放。
- `README.md`：顶部加入用户亲笔中英双语电子表设计宣言与面向设计师的方法论邀请，增设「Google Pixel Watch 设计原理与核心要素」独立板块，并在底部补齐中英双语版权/防商用/品牌非官方与字体侧载免责声明。
- `scripts/build.ps1`、`scripts/generate_fonts.py` & `scripts/capture_screenshots.py`：移除硬编码本地盘符路径，改为基于脚本位置的跨平台相对路径定位，并推送至 `origin/main`。
- 验证：Python 编译检查、PowerShell AST 语法校验及全库文本/路径安全扫描均通过（`TOTAL_PATTERN_HITS=0`），工作区干净。

## 2026-12-17 (真机实拍可阅读性精修：样式 1 弧字防叠放大 & 样式 2 顶部双行放大)
- `scripts/generate_fonts.py` & `watchface/resources/fonts/`：新增 `ui_28`（`Ui28`）抗锯齿中文粗体位图字体，供样式 2 顶部气象免眼镜阅读；其余 5 套字体参数原样不变。
- `watchface/source/PixelHorizonView.mc`：精修样式 1（`1 · 河石贴边` 顶部弧字增至 `36px` 并内收至 `r=195`，拆出独立分隔圆点并改用左右背向对齐消除白色日期与橙色天气接缝重叠，底部弧不动）与样式 2（`2 · 同心秒轨` 顶部改为左 9×7 点阵图标、右上 `28px` 天气温度、右下 `24px` 日期星期两行排布）；样式 3 与样式 4 原封未动。
- `watchface/bin/PixelHorizon.prg` & `README.md`：以 `-w -l 2 -r` 重新编译 Release 真机包（0 Error / 0 Warning），同步更新说明并推送至 `origin/main`。
- 验证：`monkeyc -l 2 -r` 零报错零警告、`git diff` 核验样式 3/4 未改动、远端 `origin/main` 推送成功。

## 2026-12-17 (全量 20 套表盘高清圆屏截图归档 & GitHub 视觉画廊上线)
- `scripts/capture_screenshots.py` & `docs/screenshots/*.png`：新增无头浏览器自动截图脚本，提取全部 4 个预览页共 20 套表盘画布并合成 `480×480` 透明圆角表圈 PNG 截图（全部通过非空白像素校验与人工看图复核）。
- `README.md`：将首页升级为图文并茂的视觉画廊，顶部 4 列横向展示当前真机 `PixelHorizon.prg` 内置 4 套样式，下方分组嵌入全部 20 套原型大图与收录状态标注，并推送至 `origin/main`。
- 验证：经 `read_file` 抽检 4 组代表性 PNG 成片清晰无缺字、`git status` 核验仅包含本次 23 个允许文件（私钥 `keys/` 严格屏蔽），远端 `origin/main` 推送成功。

## 2026-12-17 (找回 48 点阵环升级真机 4 合 1 + 补充中文总览 README 并推上 GitHub)
- `watchface/source/PixelHorizon{Settings,Delegate,View}.mc`：将真机表盘从 3 合 1 升级为 **4 合 1**（`1 · 河石贴边` / `2 · 同心秒轨` / `3 · 48 点阵环` 外圈 `r=220` + 134px 等宽大时间 / `4 · 极昼双轨`），同步更新长按天气/步数热区与 AOD 布局判断。
- `watchface/bin/PixelHorizon.prg`：经 Connect IQ SDK 9.3.1 (`-w -l 2 -r`) 编译产出 **35.4 KB** Release 真机包（0 Error / 0 Warning）。
- `README.md`、`rules/active-projects.md` & GitHub：新增中文总览 `README.md` 标注真机 4 合 1 与全部 20 套预览原型，提交并推送至 `origin/main`（`sakokotaku/garmin-venu4-pixel-horizon`）。
- 验证：`monkeyc -l 2 -r` 零报错零警告、`git status` 确认私钥 `keys/` 与编译中间缓存均未入库、远端 `origin/main` 推送成功。

## 2026-12-16 (初始化 Git 仓库并推送至 GitHub 私有仓库)
- `.gitignore`：新增忽略规则，屏蔽 `keys/` 签名私钥（`*.der` / `*.pem`）及 `watchface/bin/` 下的编译中间缓存，单独放行 `watchface/bin/PixelHorizon.prg` 便于跨平台直拷真机。
- Git & GitHub：初始化本地 `main` 分支，创建并关联私有仓库 `sakokotaku/garmin-venu4-pixel-horizon`，完成工程首次全量提交与推送。
- 验证：`git status --ignored` 核验 `keys/` 与中间缓存零入库，确认远端 `origin/main` 推送成功且工作区干净；未改动源码、资源、规则文档与预览页。

## 2026-12-15 (Venu 4 实机外沿扩幅：根治真机显示过小与数字侧边距虚胖)
- `scripts/generate_fonts.py` & `watchface/resources/fonts/`：改用真实像素包围盒计算 `tabular_digits` 等宽槽位（根治 `1` 与 `:` 之间空洞过宽），并将 5 套字体整体放大（`time_134` 86px、`time_116` 76px、`sec_28` 20px、`ui_24` / `ui_20`）。
- `watchface/source/PixelHorizonView.mc`：将 3 套样式全面外推至 454px 屏幕真实有效边界（`1 · 河石贴边` 弧形文字外扩至 `r=208` + 28px/25px 矢量字体 + 顶部双色天气高亮 + `r=223` 左右微弧揭示真屏边界；`2 · 同心秒轨` 60 刻度外扩至 `r=224`；`3 · 极昼双轨` 放大居中并加宽分割区）。
- `watchface/bin/PixelHorizon.prg`：重新以 `-w -l 2 -r` 编译通过 **34.6 KB** Release 包（0 Error / 0 Warning）并推送至官方 Venu 4 模拟器刷新运行。
- 验证：Python `0–9` 等宽核验 `UNIFORM: True`、`monkeyc -l 2 -r` 零警告、官方模拟器加载无异常；未改动 `AGENTS.md`、`rules/`、`preview/`、`PixelHorizonSettings.mc` 与 `PixelHorizonDelegate.mc`。

## 2026-12-15 (终选 3 合 1 上机：等宽 BMFont 升级 + Venu 4 Release 真机包编译与模拟器运行)
- `scripts/generate_fonts.py` & `watchface/resources/fonts/`：新增 `tabular_digits` 等宽数字槽位算法并重切精简为 5 套字体（`time_118` 81px、`time_104` 71px、`sec_22` 15px 均通过 `0–9` 等宽核验）与 `65×65` 启动图标。
- `watchface/source/PixelHorizon{Settings,Delegate,View}.mc`：按用户拍板落地 Pixel 灵魂 3 合 1（`1 · 河石贴边` 原生 `drawRadialText` 上下圆弧 / `2 · 同心秒轨` 60 格 12 秒彗星拖尾+读数窗 / `3 · 极昼双轨` 62/38 中轴分割），接入自适应长按天气/步数热区与 `<5%` 息屏防烧屏 AOD。
- `watchface/bin/PixelHorizon.prg` & `rules/active-projects.md`：经 Connect IQ SDK 9.3.1 (`-w -l 2 -r`) 编译产出 **33.3 KB** Release 真机包（0 Error / 0 Warning），并加载至官方 Venu 4 (45mm) 模拟器运行；同步更新在途交接状态。
- 验证：Python 字宽校验 `UNIFORM: True`、`monkeyc -l 2 -r` 零报错零警告、`simulator.exe` + `monkeydo` 加载运行无异常；未改动 `AGENTS.md`、`rules/design-principles.md`、`rules/pixel-watch-reference.md` 与 `preview/`。

## 2026-12-15 (Pixel 灵魂实验室收敛为终选 4 套并完成像素级精修)
- `preview/pixel-soul.html`：按用户淘汰意见移除原 04（杂志偏轴）与 05（穹顶满幅），重排为终选 4 套（01 河石贴边 / 02 胶囊切片 / 03 同心秒轨 / 04 极昼双轨）；精修 35mm 冒号圆点半径与 4 级明暗层级、01 圆弧安全半径与居中秒点、02 上移至赤道中心、03 含秒窗整体居中与 12 秒彗星拖尾、04 共用中轴线，并新增不干扰亮屏占比测算的「长按热区预览」开关。
- `rules/active-projects.md`：更新交接进度至终选四合一精修复核阶段。
- 验证：经 Node `--check` 校验 `<script>` 零语法错误，确认已移除淘汰项且仅修改 3 个允许文件；未改动 `rules/design-principles.md`、`AGENTS.md` 与 `watchface/`。

## 2026-12-15 (新增 3 条排版铁律 & Pixel 灵魂概念实验室 6 方案)
- `rules/design-principles.md`：新增第 4 节「视觉可读与排版硬指标」，将「一瞥可读、视觉对齐、等宽数字」正式锁定为不可违背的硬铁律。
- `preview/pixel-soul.html`：新增独立单文件 H5 概念实验室，严格按新铁律与 Pixel Watch 访谈灵魂设计 6 套方案（河石贴边 / 胶囊切片 / 同心秒轨 / 杂志偏轴 / 穹顶满幅 / 极昼双轨），内置逐位等宽槽位 + 矢量光学冒号、实时像素级亮屏占比（OPR）检测及 `11:11 ↔ 22:48` 一键防抖测试。
- `rules/active-projects.md`：更新交接状态至 `preview/pixel-soul.html` 审阅验收阶段。
- 验证：经 Node `--check` 校验 `<script>` 零语法错误，核验 6 套方案代码与文件修改范围（未改动 `AGENTS.md`、`rules/pixel-watch-reference.md`、`preview/index.html`、`preview/bold.html`、`preview/textflow.html` 与 `watchface/`）。

## 2026-12-15 (Pixel 参考文档改写为全中文大白话版并按优先级重排)
- `rules/pixel-watch-reference.md`：按用户反馈清除冗长英文术语与英文原句，改写为全中文大白话版本；将 20 条中文术语按「核心硬指标（一瞥可读/视觉对齐/等宽数字）→ 美学加分项（贴边排布等）→ 底层省电护屏（亮屏占比等）」三档重排。
- 验证：核对仅修改 `rules/pixel-watch-reference.md` 与 `CHANGELOG.md`，未改动 `rules/design-principles.md`、`AGENTS.md`、`preview/` 与 `watchface/`。

## 2026-12-15 (Pixel Watch 设计师访谈语料与表盘术语词典落盘)
- `rules/pixel-watch-reference.md`：新增参考语料与术语对齐文档，沉淀 7 组已核验 YouTube 访谈档案、Wear OS / Material 3 Expressive 硬性设计数据基准（5 秒×150 次、OPR、21 级字阶、原生表盘谱系）、21 条中英表盘设计术语词典及 5 问评审自查表。
- `AGENTS.md` & `rules/active-projects.md`：在领域规则索引登记 `rules/pixel-watch-reference.md`，并同步更新跨天交接进度。
- 验证：核验 `AGENTS.md` 行数（≤150 行）及 4 个变更文件 Markdown 结构完整；未改动 `rules/design-principles.md`、`preview/` 与 `watchface/`。

## 2026-12-14 (Edge-to-Edge 满屏文字流实验室 · 6 个方向)
- `preview/textflow.html`：新增独立单文件 H5 实验预览页，取消外环/图标/边框，以纯文字排版铺满 454×454 圆屏（方向 A 中文自然简报 / B 英文 Pixel 终端简报 / C 满幅巨字墙 / D 英文词钟矩阵 / E 中文方块字矩阵 / F 极客终端日志流），内置弦宽自适应防裁切算法、2 套高对比配色、~35mm 实感、天气/AOD 与模拟时间/分钟滑块，并附各方案 Venu 4 字体内存可行性评估。
- `rules/active-projects.md`：同步登记 `preview/textflow.html` 满屏文字流探索分支及当前待选状态。
- 验证：经 Node 语法校验通过（`TEXTFLOW_SYNTAX_OK 31873`），未修改 `preview/index.html`、`preview/bold.html` 与 `watchface/`；因本机 Chrome 远程调试（`DevToolsActivePort`）未开启，自动化浏览器截屏巡检被阻塞并跳过，待用户本地实看复核。

## 2026-12-14 (反骨实验实验室 · 6 个破局方向)
- `preview/bold.html`：新增独立单文件 H5 实验预览页，打破「外环+居中三段式」定式，提供 6 个反拟物纯电子突破方向（黑白光潮反色切分 / 全屏 5×7 LED 点阵 / 140px 出血巨字 / 偏心日食轨道 / 纯平电子翻页牌 / 半屏 1Hz 动态 1-Bit 像素天幕），内置 2 套高对比配色与 ~35mm 实感切换。
- `rules/active-projects.md`：新增反骨实验探索分支记录，保留四合一 `PixelHorizon.prg` 完整现行构建状态。
- 验证：经 Node 语法校验通过（0 语法错误），未修改 `preview/index.html` 与 `watchface/`；因系统重启后 Chrome 远程调试未开启，自动化浏览器截屏巡检本轮跳过，待用户本地直开复核视觉效果。

## 2026-12-14 (Venu 4 45mm 正式编译通过 & 模拟器运行)
- `scripts/generate_fonts.py` & `watchface/resources/drawables/launcher_icon.png`：按 `venu445mm` 设备规范将图标尺寸调整为 `65×65` 并重新生成全部字体资源。
- `watchface/bin/PixelHorizon.prg`：使用 Connect IQ SDK 9.3.1 以 Release 模式编译产出 36.1 KB 真机包（**0 Error / 0 Warning**），并已通过 `monkeydo` 拉起官方 Venu 4 (45mm) 模拟器运行，日志零异常。
- `rules/active-projects.md`：更新至官方模拟器与真机 `.prg` 验收阶段。

## 2026-12-14 (SDK 9.3.1 预编译清零)
- `keys/developer_key.der`：自动生成 4096-bit RSA 开发者签名密钥（DER 格式）。
- `watchface/manifest.xml` & `watchface/source/PixelHorizonView.mc`：修正权限名为 `ComplicationSubscriber`，并清理全部严格类型检查可空告警；经 Connect IQ SDK 9.3.1 (`-l 2`) 预编译通过（0 Error / 0 代码 Warning），待补装 `venu445mm` 设备包即可出包并跑官方模拟器。
- `rules/active-projects.md`：更新 SDK 9.3.1 到位与 `venu445mm` 设备包补装卡点。

## 2026-12-14 (四合一差异化排版 · 恢复居中光环版)
- `preview/index.html`：恢复用户截图的「款式 1 · 居中垂直对称光环版」（同步修好冒号粘连、缩小为 9×7 无底框像素天气、提亮下半夜环并保留四向微刻度），并与「款式 2 · 48点阵环顶左画右字」「款式 3 · 60秒光条下双栏」「款式 4 · 数字秒下双栏」并列展示。
- `watchface/source/PixelHorizonSettings.mc`、`PixelHorizonView.mc`、`PixelHorizonDelegate.mc`：将真机表盘从 3 合 1 升级为 4 合 1，完整接入 4 套差异化排版、实时日落倒计时与按排版自适应的长按天气/步数跳转区域。
- `scripts/generate_fonts.py` & `watchface/resources/fonts/`：补齐 `剩距已入明hm` 字模并重新生成 6 套 BMFont；同步更新 `rules/design-principles.md` 与 `rules/active-projects.md`，经 Python 生成与 Node 语法检查零报错。

## 2026-12-14 (真机工程落盘)
- `assets/fonts/*` & `scripts/generate_fonts.py`：下载静态 `Outfit` / `JetBrainsMono` TTF，并用 Pillow 生成 6 套抗锯齿 Garmin BMFont（`time_112/118`、`sec_26/17`、`ui_22/18`）与 `launcher_icon.png`。
- `watchface/**` & `scripts/build.ps1`：落盘 Venu 4 (`venu445mm`) 三合一 Connect IQ 表盘完整源码（内置手表端 `Menu2` 切换 A/B/C 样式与橙红/纯白双色、真实天气与日出日落、AMOLED 像素位移防烧屏 AOD 及一键编译脚本）。
- `preview/index.html`、`rules/design-principles.md`、`rules/active-projects.md`：按用户真机醒目反馈收口配色为国际橙红 + 纯粹极简白，并同步进展至待安装 SDK 首次编译阶段。

## 2026-12-14 (Round 5)
- `preview/index.html`：收敛为 Round 5 终极三选一精修稿（精修 A 闭合光环×数字秒 / 精修 B 闭合光环×60秒光条 / 精修 C 48点阵环×数字秒），锁定 04 排版，重构精准零粘连 `HH:MM` 冒号渲染、精简为无底框 9×7 微型像素天气并提亮 24h 外环夜段实现完整 360° 闭合。
- `rules/active-projects.md`：更新在途进度至 Round 5 三选一定稿阶段。
- 验证：经 Node 语法检查与浏览器实机截屏逐像素复核，3 款方案在宽数字（`10:52`）下冒号间距均匀无粘连、下半环清晰闭合、像素天气精致无拥挤、秒数跳动无越界。

## 2026-12-14 (Round 4)
- `preview/index.html`：收敛重构为 Round 4 终选 4 方案（01 光环像素 / 02 24 格 LED 像素环 / 03 48 点阵环 / 04 极致读时双栏），融合 360° 昼夜环与 13×9 像素气象，全系放大并提亮至 Venu 4 真机高可读字号（主时间 112–128px、辅文 ≥20px），新增「真机 ~35mm 腕上实感」等比切换。
- `rules/active-projects.md`：更新在途进度至 Round 4 终选定稿阶段。
- 验证：经 Node 语法检查与浏览器实机核验（放大审稿、~35mm 实感、晴/多云切换、AOD 息屏），4 款终选方案均零报错、无越界与遮挡。

## 2026-12-14 (Round 3)
- `rules/design-principles.md` & `AGENTS.md`：沉淀「彻底反拟物 + 极简 5 项数据 + 横向统一字重」设计铁律并登记至全局规则索引。
- `preview/index.html`：重构为 Round 3 反拟物极端派 6 套方案（纯净昼夜环 / 13×9 像素矩阵气象 / 瑞士左对齐海报 / 包豪斯几何天际线 / 24h LED 刻度带 / 绝对纯字排），新增天气状态切换（晴/多云/小雨/晴夜）。
- `rules/active-projects.md`：同步 Round 3 进度与下一步收敛入口；经 Node 语法检查与浏览器实机巡检（亮屏、晴/多云/小雨切换及 AOD），6 款方案均零报错、无越界与遮挡。

## 2026-12-14 (Round 2)
- `preview/index.html`：按用户审美红线彻底重构为 Round 2（方案 A～F），改用纯黑零泛光、黑白灰 + 唯一点缀色、零旋转与零卡片底框设计，新增模拟小时滑块与 6 种极简配色（含纯黑白灰）。
- `rules/active-projects.md`：沉淀第一轮审美红线并更新当前进度至 Round 2 方案 A～F 选型阶段。
- 验证：经 Node 语法检查与浏览器实机巡检，6 套表盘亮屏/AOD 零报错；顺手精修了方案 B 右下电量条与圆边的留白、方案 D 天气图标与文字的动态居中间距。

## 2026-12-14 (续)
- `preview/index.html`：新增零依赖单文件 H5 交互预览页，以 454×454 圆形 Canvas 呈现 6 套纯数字 Pixel Watch 风格表盘（含 6 套 Material You 配色、亮屏/AOD 防烧屏切换、数据模拟滑块及 1:1 放大弹窗）。
- `rules/active-projects.md`：更新在途进度，补充佳明磁力计指南针省电限制与原生天气能力边界，并将下一步入口切换为收集用户视觉反馈。
- 验证：经 Node 语法校验与本地 HTTP 服务浏览器实测（1280×900），6 款表盘亮屏/AOD/弹窗均零报错，并修复了方案 02 宽数字秒窗间距与方案 03 卡片右侧留白细节。

## 2026-12-14
- `AGENTS.md`：按用户提供的开局规则初始化工作区全局规则与领域规则索引。
- `rules/active-projects.md`：登记在途专项「Garmin Venu 4 (45mm) Pixel Watch 风格表盘」的目标、设备规格、本机环境检测结论与待确认项。
- `CHANGELOG.md`：创建变更日志并记录本轮初始化；经目录与工具链探测确认工作区落地成功，本机已具备 JDK 21/VS Code/Python/Node/Git，待安装 Connect IQ SDK。
