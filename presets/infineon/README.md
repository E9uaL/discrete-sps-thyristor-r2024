# Infineon Technologies — AN2012-01 与 T2481N28TOF 参数摘录

- **参考文档**：
  1. Technical Information **AN2012-01** — *Bipolar Semiconductors* (04/2012)：https://www.infineon.com/assets/row/public/documents/24/42/infineon-an20012-01-bipolar-technical-information-applicationnotes-en.pdf
  2. Datasheet **T2481N28TOF** (Rev. 3.1, 2022-05-09, 2720 A / 2800 V 盘式相控晶闸管)：https://www.infineon.com/assets/row/public/documents/24/49/infineon-t2481n28tof-vt-datasheet-en.pdf
- **原始手册关键参数（T2481N28TOF）**：
  - 通态分段线性：<i>V</i><sub>(TO)</sub> ≤ 0.90 V，<i>r</i><sub>T</sub> ≤ 0.148 mΩ（<i>T</i><sub>vj</sub> = 125 °C）
  - 维持/擎住电流：<i>I</i><sub>H</sub> ≤ 300 mA，<i>I</i><sub>L</sub> ≤ 1500 mA（25 °C，<i>I</i><sub>L</sub>/<i>I</i><sub>H</sub> = 5.0）
  - 关断恢复时间：<i>t</i><sub>q</sub> = 400 µs typ（<i>T</i><sub>vj</sub> = 125 °C, <i>i</i><sub>TM</sub> = <i>I</i><sub>TAVM</sub>, <i>v</i><sub>RM</sub> = 100 V, <i>v</i><sub>DM</sub> = 0.67 <i>V</i><sub>DRM</sub>, <i>dv</i><sub>D</sub>/<i>dt</i> = 20 V/µs, −<i>di</i><sub>T</sub>/<i>dt</i> = 10 A/µs）
  - 临界上升率：(<i>dv/dt</i>)<sub>cr</sub> = 1000 V/µs
- **AN2012-01 核心模型公式**：
  - **反并联低反压效应（p. 31）**：当反并联二极管钳位使反压仅约 `1–2 V` 时，<i>t</i><sub>q</sub> 典型延长 **约 30%** → 本项目 `v2_Physics` 的 `k_lowVR = 1.3` 平滑线性插值即直接来源于此。
  - **反向恢复近似（p. 29）**：<i>I</i><sub>RM</sub> ≈ (1 … 1.3) · √(<i>Q</i><sub>r</sub> · (−<i>di/dt</i>))，<i>t</i><sub>rr</sub> ≈ 2 <i>Q</i><sub>r</sub> / <i>I</i><sub>RM</sub>。
- **对应预设**：`preset_infineon_t2481n28tof.m`。
