# Pixel Horizon · Garmin Venu 4 (45mm) 纯电子表盘

[![License: CC BY-NC-SA 4.0 + NO CLAUDE](https://img.shields.io/badge/License-CC%20BY--NC--SA%204.0%20%2B%20NO%20CLAUDE-red.svg)](LICENSE)

> **电子表不是机械表的电子替身，它本就是一种全新的产品形态——没有指针的束缚，也没有传统机芯的包袱。**  
> **照搬陀飞轮与瑞士机械表，是对一块发光像素屏的浪费。任何直接复刻传统指针的电子表盘设计，都是偷懒和不负责任的。**
>
> *A digital watch is not an electronic imitation of a mechanical timepiece—it is a new form altogether, unbound by physical hands or mechanical complexity.*  
> *Copying tourbillons and Swiss watchmaking onto a glowing pixel canvas misses the point. Blindly replicating analog hands on a digital watch face is simply lazy and irresponsible.*

---

> **给同行与表盘设计师的一份参考：**  
> 如果你也打算设计或发布自己的商业表盘，欢迎直接参考我在 [`rules/`](rules/) 里整理的 Google Pixel Watch 设计原则、圆屏排版经验与自查清单——方法论完全开放共享，希望它能帮你做出属于你自己的好作品（本仓库的成品代码与表盘文件仍仅供个人非商用自用）。
>
> *A note for fellow watch-face designers: If you're designing watch faces for release or commercial projects, feel free to draw from the Google Pixel Watch design principles, circular-layout notes, and checklists distilled in [`rules/`](rules/). The methodology is shared openly to help you craft your own great work (while the finished code and watch-face binaries remain for personal, non-commercial use).*

---

## 一、蒸馏自 Google Pixel Watch 的设计原理与核心要素（开源共享）

本项目在动手画第一张原型前，先系统梳理了 Google 硬件设计 VP Ivy Ross、Wearables 副总裁 Isabelle Olsson、工业设计总监 Claude Zellweger 及 Wear OS 团队的一手访谈与 Material 3 Expressive 规范，结合佳明 Venu 4 (45mm, 454×454 AMOLED) 实操沉淀出 **5 条通用圆屏电子表盘方法论**：

1. **彻底反拟物 & 治“智能表疲惫”的数据减法**
   - 零机械指针、零写实贴图、零渐变泛光，只使用属于发光像素屏本身的几何点/线/圆、9×7 无底框像素点阵与高对比排版。
   - 砍掉心率/压力/卡路里及一切带“打卡焦虑”的步数进度条，全盘只留 5 项必要信息：横向统一字重时间 + 日期 + 简洁当日天气 + 低调电量与步数。
2. **5 秒 × 150 次/天 · 一瞥可读（最高优先级）**
   - Google Wear OS 实测用户每天看表超过 150 次、平均每次仅 5 秒；表盘必须在抬腕 **1～2 秒内**让人锁定唯一视觉锚点（时间），看完立刻回到现实生活。
3. **视觉对齐 & 字库级等宽数字**
   - 遵循人眼视觉重心（矢量圆点冒号微抬、窄数字 `1` 补偿、弧边安全退距）而非死抠数学坐标；核心 `0–9` 在 BMFont 层直接锁定等宽像素槽位，走秒与分钟切换零左右抖动。
4. **拥抱圆屏边缘 · 贴边排布与弦宽自适应**
   - 拒绝把手机方形卡片硬塞进圆框：顺着 `454×454` 圆弧或 60 格边缘把屏幕吃满；纯黑 `#000000` AMOLED 底色配合 `< 5%` 常亮息屏亮屏占比（OPR）与分钟级微位移，兼顾极简质感、续航与防烧屏。
5. **Google 硬件周审三把尺子**
   - **人性化（Human）**：不制造焦虑，醒来第一眼只给最顺手的日常决策信息；
   - **积极乐观（Optimistic）**：纯黑底色下仅以高对比国际橙红 `#FF5A26` 或纯粹白 `#FFFFFF` 点睛，阳光下腕上 35mm 依然醒目；
   - **大胆辨识度（Daring）**：不做千篇一律的“不丑但平庸”，追求“隔着半张桌子也能一眼认出”的构图签名。

> **完整可复用文档直达：**
> - [**Google Pixel Watch 设计师访谈精华、20 条全中文设计术语表与 5 问评审表**](rules/pixel-watch-reference.md)
> - [**本项目圆屏纯电子表盘设计硬铁律**](rules/design-principles.md)

---

## 二、快速使用（远程直取直装）

- **真机安装包直链**：[`watchface/bin/PixelHorizon.prg`](watchface/bin/PixelHorizon.prg)（Garmin Venu 4 45mm Release 包，0 Error / 0 Warning）
- **手表安装方法**：
  1. 用数据线将 Garmin Venu 4 连上电脑，下载或拷贝 [`watchface/bin/PixelHorizon.prg`](watchface/bin/PixelHorizon.prg)。
  2. 粘贴到手表存储目录 `Internal Storage\GARMIN\APPS\` 下，安全弹出即可佩戴。
  3. **手表端切换样式与配色**：长按表盘 → `自定义 (Customize)` → `设置 (Settings)`，可离线一键切换 **4 套表盘样式** 与 **2 套高对比配色**（国际橙红 `#FF5A26` / 纯粹极简白 `#FFFFFF`）。
- **离线交互预览**：拉取或下载本仓库后，直接用浏览器双击 [`preview/`](preview/) 下的任意 `.html` 即可调节时间、天气、35mm 实感尺寸与息屏模式（无需本地服务器）。

---

## 三、当前真机包内置 4 合 1 实览（`PixelHorizon.prg`）

> 已将早期的 **「48 点阵环」** 重新接回真机工程，当前 `.prg` 手表端可直接切换以下 **4 套**：

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/pixel-soul-01.png" width="175" alt="1 河石贴边" /><br />
      <strong>1 · 河石贴边（默认）</strong><br />
      <sub>上下原生弧形排版 · 134px 大时间</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/pixel-soul-03.png" width="175" alt="2 同心秒轨" /><br />
      <strong>2 · 同心秒轨</strong><br />
      <sub>60 格 12 秒彗星拖尾 · 右侧秒数窗</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/index-02.png" width="175" alt="3 48点阵环" /><br />
      <strong>3 · 48 点阵环（已回归）</strong><br />
      <sub>外圈 48 颗昼夜圆点 · 橙红时刻点</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/pixel-soul-04.png" width="175" alt="4 极昼双轨" /><br />
      <strong>4 · 极昼双轨</strong><br />
      <sub>62/38 黄金十字分割 · 左天气右步数</sub>
    </td>
  </tr>
</table>

| 手表菜单编号 | 样式名称 | 真机长按热区 & 实现细节 | 源码方法 |
| :--- | :--- | :--- | :--- |
| **1（默认）** | **河石贴边** | Venu 4 原生 `36px` 矢量弧字内收至 `r=195`（顶部日期+独立圆点防重叠+橙色天气 / 底部电量+步数）+ 左右 `r=223` 微弧；长按顶弧跳天气、底弧跳步数。 | `drawStylePebbleArc` |
| **2** | **同心秒轨** | 外圈 `r=224` 60 格刻度 + 12 秒彗星拖尾 + 顶部两行放大气象日期（左点阵图、右上 `28px` 天气温度、右下 `24px` 日期星期）+ `116px` 等宽时间与圆角秒数窗；长按顶部跳天气、底部跳步数。 | `drawStyleConcentricTrack` |
| **3（已回归）** | **48 点阵环** | 外圈 `r=220` 一圈 48 颗昼夜点阵圆点 + 顶部左图右字气象日期 + 真机升级 `134px` 居中大时间 + 居中秒点；长按顶部跳天气、底部跳步数。 | `drawStyleDotRing48` |
| **4** | **极昼双轨** | `62/38` 黄金十字细线分区；长按左下角跳天气、右下角跳步数。 | `drawStyleDaylightSplit` |

---

## 四、开发过的全部 20 套表盘图鉴（按 4 个预览页分组）

### 第一组 · 第一代定稿四合一（[`preview/index.html`](preview/index.html)）

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/index-01.png" width="210" alt="款式 1 居中光环" /><br />
      <strong>款式 1 · 居中光环 × 像素气象</strong><br />
      <sub>闭合 24h 昼夜平滑圆环 + 垂直对称排版 · 状态：原型归档</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/index-02.png" width="210" alt="款式 2 48点阵环" /><br />
      <strong>款式 2 · 48 点阵环 × 顶拼气象 + 数字秒</strong><br />
      <sub>外圈 48 颗昼夜点阵 + 橙红时刻点 · <strong>✅ 已进真机（样式 3）</strong></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/index-03.png" width="210" alt="款式 3 60秒光条" /><br />
      <strong>款式 3 · 闭合光环 × 60 秒光条</strong><br />
      <sub>闭合昼夜环 + 时间下方 60 秒进度光条 · 状态：原型归档</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/index-04.png" width="210" alt="款式 4 数字秒下双栏" /><br />
      <strong>款式 4 · 闭合光环 × 数字秒下双栏</strong><br />
      <sub>闭合昼夜环 + 时间右侧数字秒 + 下双栏 · 状态：原型归档</sub>
    </td>
  </tr>
</table>

### 第二组 · Pixel 灵魂终选实验室（[`preview/pixel-soul.html`](preview/pixel-soul.html)）

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/pixel-soul-01.png" width="210" alt="01 河石贴边" /><br />
      <strong>01 · 河石贴边</strong><br />
      <sub>上下圆弧贴边 + 居中大时间与秒点 · <strong>✅ 已进真机（样式 1）</strong></sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/pixel-soul-02.png" width="210" alt="02 胶囊切片" /><br />
      <strong>02 · 胶囊切片</strong><br />
      <sub>Material 3 实心反色天气胶囊 · 状态：已淘汰，未上真机</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/pixel-soul-03.png" width="210" alt="03 同心秒轨" /><br />
      <strong>03 · 同心秒轨</strong><br />
      <sub>外圈 60 格彗星拖尾 + 右侧方括秒窗 · <strong>✅ 已进真机（样式 2）</strong></sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/pixel-soul-04.png" width="210" alt="04 极昼双轨" /><br />
      <strong>04 · 极昼双轨</strong><br />
      <sub>62/38 黄金十字分区 · <strong>✅ 已进真机（样式 4）</strong></sub>
    </td>
  </tr>
</table>

### 第三组 · 反骨实验实验室（[`preview/bold.html`](preview/bold.html)，探索原型）

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/bold-01.png" width="210" alt="01 昼夜切分屏" /><br />
      <strong>01 · Horizon Flood · 昼夜切分屏</strong><br />
      <sub>黑白高对比光潮反色切分 · 状态：探索原型</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/bold-02.png" width="210" alt="02 全点阵 LED" /><br />
      <strong>02 · Giant Matrix · 全点阵 LED</strong><br />
      <sub>全屏 5×7 复古 LED 点阵 · 状态：探索原型</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/bold-03.png" width="210" alt="03 贴边巨构" /><br />
      <strong>03 · Edge-Bleed · 贴边巨构</strong><br />
      <sub>140px 出血巨字 · 状态：探索原型</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/bold-04.png" width="210" alt="04 偏心日食环" /><br />
      <strong>04 · Eclipse Orbit · 偏心日食环</strong><br />
      <sub>偏心非对称轨道构图 · 状态：探索原型</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/bold-05.png" width="210" alt="05 电子翻页牌" /><br />
      <strong>05 · Flat Split-Flap · 电子翻页牌</strong><br />
      <sub>纯平电子翻页时钟 · 状态：探索原型</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/bold-06.png" width="210" alt="06 半屏像素天幕" /><br />
      <strong>06 · 1-Bit Sky · 半屏像素天幕</strong><br />
      <sub>半屏 1Hz 动态 1-Bit 像素天空 · 状态：探索原型</sub>
    </td>
  </tr>
</table>

### 第四组 · 满屏文字流实验室（[`preview/textflow.html`](preview/textflow.html)，探索原型）

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/textflow-01.png" width="210" alt="A 中文自然简报流" /><br />
      <strong>A · 中文自然简报流（Edge Prose）</strong><br />
      <sub>中文句式顺着圆屏弦宽铺满 · 状态：探索原型</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/textflow-02.png" width="210" alt="B 英文简报" /><br />
      <strong>B · 英文简报（Pixel Terminal Prose）</strong><br />
      <sub>英文极简终端简报流 · 状态：探索原型</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/textflow-03.png" width="210" alt="C 满幅巨字墙" /><br />
      <strong>C · 满幅巨字墙（Type Wall）</strong><br />
      <sub>无图标纯文字字墙 · 状态：探索原型</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/textflow-04.png" width="210" alt="D 英文词钟流" /><br />
      <strong>D · 英文词钟流（Word Matrix EN）</strong><br />
      <sub>13×11 英文词钟点亮矩阵 · 状态：探索原型</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/textflow-05.png" width="210" alt="E 方块字矩阵" /><br />
      <strong>E · 方块字矩阵（Hanzi Matrix）</strong><br />
      <sub>11×10 中文方块字矩阵 · 状态：探索原型</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/textflow-06.png" width="210" alt="F 终端日志流" /><br />
      <strong>F · 终端日志流（Terminal Stream）</strong><br />
      <sub>极客命令行日志风格 · 状态：探索原型</sub>
    </td>
  </tr>
</table>

---

## 五、开源协议、版权与免责声明（License & Disclaimers）

- **开源协议（[`LICENSE`](LICENSE) · `CC BY-NC-SA 4.0 + NO CLAUDE`）**：  
  本项目对非排除主体采用 **知识共享署名-非商业性使用-相同方式共享 4.0 国际许可协议（CC BY-NC-SA 4.0）** 发布，并附加 **NO CLAUDE 排除条款**（参考 [`MITNC-1.0`](https://github.com/the-shop/mitnc) 第 2 条）。  
  个人玩家可免费下载、安装自用、学习及非商用二次创作（须署名并按相同协议共享）；**严禁未经书面授权将本仓库中的成品源码、位图资源、表盘设计图或编译包 `.prg` 用于任何商业用途**（包括但不限于上架各类表盘商店收费/引流、或直接复刻为硬件厂商官方/预装表盘）；同时**明确排除 Anthropic, PBC 及其关联方、爬虫、训练/评测管线与 Claude 相关产品的一切使用权利**。  
  *This repository is licensed under **CC BY-NC-SA 4.0 + NO CLAUDE EXCLUSION**. Personal use, sideloading, learning, and non-commercial adaptations with attribution are welcome for non-Excluded Parties. Commercial redistribution, paid store listings, or official/OEM watch-face adoption without prior written permission is strictly prohibited, and all rights are expressly reserved against Anthropic, PBC, its affiliates, crawlers, training/evaluation pipelines, and Claude products.*
- **品牌与非官方声明（Trademark & Affiliation Disclaimer）**：  
  本项目为个人独立开源设计实践，与 **Garmin Ltd.** 及 **Google LLC** 无任何官方关联、授权或背书。文中提及的 `Garmin`、`Venu 4`、`Connect IQ`、`Google`、`Pixel Watch` 及 `Material Design` 均为各自权利人的注册商标。  
  *This is an independent personal project and is not affiliated with, authorized, or endorsed by Garmin Ltd. or Google LLC. All product names and trademarks belong to their respective owners.*
- **字体协议与侧载风险提示（Fonts & Sideloading Notice）**：  
  仓库内使用的 `Outfit` 与 `JetBrains Mono` 字体分别遵循其上游 **SIL Open Font License 1.1 (OFL-1.1)** 开源协议。编译产物 `PixelHorizon.prg` 仅在 **Garmin Venu 4 (45mm)** 环境编译并测试，按现状（AS IS）提供，USB 侧载风险由使用者自行承担。

---

## 六、规则与工程文件索引

- [`rules/pixel-watch-reference.md`](rules/pixel-watch-reference.md)：Google Pixel Watch 设计师访谈精华与全中文设计术语表
- [`rules/design-principles.md`](rules/design-principles.md)：表盘审美与排版硬铁律
- [`rules/active-projects.md`](rules/active-projects.md)：在途专项进度与交接状态
- [`CHANGELOG.md`](CHANGELOG.md)：版本变更流水账
- [`scripts/generate_fonts.py`](scripts/generate_fonts.py)、[`scripts/build.ps1`](scripts/build.ps1) & [`scripts/capture_screenshots.py`](scripts/capture_screenshots.py)：等宽 BMFont 切图、一键编译与自动截图脚本
