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
- **离线交互预览**：拉取或下载本仓库后，直接用浏览器双击 [`preview/`](preview/) 下的任意 `.html` 即可调节时间、天气、35mm 实感尺寸与息屏模式（无需本地服务器）。

---

## 二、当前真机包内置 4 合 1 实览（`PixelHorizon.prg`）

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

## 三、开发过的全部 20 套表盘图鉴（按 4 个预览页分组）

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

## 四、规则与开发文档索引

- [`rules/design-principles.md`](rules/design-principles.md)：表盘审美与排版硬铁律（彻底反拟物 / 数据减法 / 一瞥可读 / 视觉对齐 / 等宽数字）
- [`rules/pixel-watch-reference.md`](rules/pixel-watch-reference.md)：Google Pixel Watch 设计师访谈精华与全中文设计术语表
- [`rules/active-projects.md`](rules/active-projects.md)：在途专项进度与交接状态
- [`CHANGELOG.md`](CHANGELOG.md)：版本变更流水账
- [`scripts/generate_fonts.py`](scripts/generate_fonts.py)、[`scripts/build.ps1`](scripts/build.ps1) & [`scripts/capture_screenshots.py`](scripts/capture_screenshots.py)：等宽 BMFont 切图、一键编译与自动截图脚本
