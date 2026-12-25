# 厂商 SCR 数据手册参数预设总表

本目录按厂商独立存放经过核验的应用笔记 / 数据手册参数预设脚本（`.m`）与说明文档，可直接配合 `models/v2_vendor_physics/Discrete_SCR_Tq_Lib_v2_Physics_R2024a.slx` 使用。

| 厂商目录 | 预设脚本 | 器件 / 文献 | <i>V</i><sub>T(TO)</sub> (V) | <i>r</i><sub>T</sub> (mΩ) | <i>I</i><sub>L</sub> (A) | <i>I</i><sub>H</sub> (A) | <i>t</i><sub>q</sub> (µs) | <i>V</i><sub>R</sub> 测试 (V) | (<i>dv/dt</i>)<sub>cr</sub> (V/µs) |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `stmicroelectronics/` | `preset_st_an4608_ref.m` | ST AN4608 + 基线参数 | 0.80 | 0.40 | 0.60 | 0.30 | 200 | 50 | 500 |
| `infineon/` | `preset_infineon_t2481n28tof.m` | T2481N28TOF (2720 A, 2800 V) | 0.90 | 0.148 | 1.50 | 0.30 | 400 | 100 | 1000 |
| `vishay/` | `preset_vishay_vs_st180s.m` | VS-ST180S...VPbF (200 A) | 1.08 | 1.18 | 1.00 | 0.60 | 100 | 50 | 500 |
| `vishay/` | `preset_vishay_vs_30tps16.m` | VS-30TPS16-M3 (30 A, 1600 V) | 1.00 | 12.0 | 0.20 | 0.15 | 110 | 50 | 500 |
| `vishay/` | `preset_vishay_vskf180.m` | VSK.F180..P (180 A Fast SCR) | 1.30 | 0.90 | 1.00 | 0.60 | 20–25 | 50 | 1000 |
| `littelfuse/` | `preset_littelfuse_an1002_6a.m` | AN1002 6 A SCR <i>I</i><sub>L</sub>/<i>I</i><sub>H</sub> 比值 | 0.80 | 0.40 | 0.60 | 0.488 | 200 | 50 | 500 |
| `dynex/` | `preset_dynex_an5950_ref.m` | AN5950 测试规范参考 | 0.80 | 0.40 | 0.60 | 0.30 | 200 | 200 | 500 |

> **数据说明**：表内 Vishay / Infineon / Littelfuse 参数均直接摘录自官方 Datasheet / Application Note；ST AN4608 与 Dynex AN5950 属通用选型与手册解读指南，其预设结合了本项目基线参数与其推荐测试条件（如 Dynex <i>V</i><sub>R</sub> = 200 V）。
