# Vishay Semiconductors — 三款典型 SCR 手册原始参数摘录

| 参数 | VS-ST180S...VPbF (Doc. 96112) | VS-30TPS16-M3 (Doc. 94387) | VSK.F180..P Series (Doc. 93685) |
| :--- | :---: | :---: | :---: |
| 类别 / 额定 | 200 A, 400–1200 V 相控 | 30 A, 1600 V 高压相控 | 180 A, 800/1200 V 快速逆变 |
| <i>V</i><sub>T(TO)</sub> / <i>r</i><sub>T</sub> (125 °C) | `1.08 V` / `1.18 mΩ` (低档) | `1.0 V` / `12 mΩ` | `1.30 V` / `0.90 mΩ` (低档) |
| <i>I</i><sub>L</sub> / <i>I</i><sub>H</sub> (比值) | `≤1.0 A` / `≤0.6 A` (`1.67`) | `≤0.20 A` / `≤0.15 A` (`1.33`) | `~1.0 A` / `≤0.6 A` (`1.67`) |
| <i>t</i><sub>q</sub> | `100 µs` typ | `110 µs` typ | `20 µs` (K) / `25 µs` (J) max |
| <i>t</i><sub>q</sub> 测试条件 | `ITM=300A, VR=50V, dI/dt=20A/µs, dV/dt=20V/µs` | `TJ=125°C` | `ITM=750A, VR=50V, dI/dt=-25A/µs, dV/dt=400V/µs` |
| <i>t</i><sub>rr</sub> | — | `4 µs` typ (`125°C`) | `2 µs` max (`25°C`) |
| (<i>dV/dt</i>)<sub>cr</sub> | `500 V/µs` | `500 V/µs` | `1000 V/µs` |

- **官方文档链接**：
  - [VS-ST180S...VPbF](https://www.vishay.com/docs/96112/vs-st180svpbf.pdf)
  - [VS-30TPS16-M3](https://www.vishay.com/docs/94387/vs-30tps16-m3.pdf)
  - [VSK.F180..P Series](https://media.digikey.com/pdf/Data%20Sheets/Vishay%20Semiconductors/VSKxF180xxP_Series.pdf)
- **对应预设**：`preset_vishay_vs_st180s.m`、`preset_vishay_vs_30tps16.m`、`preset_vishay_vskf180.m`。
