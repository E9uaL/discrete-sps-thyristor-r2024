# Discrete SPS Thyristor (SCR) Library for MATLAB R2024a/R2024b

面向 Simulink Specialized Power Systems（SPS）`powergui = Discrete`（`TBE`, `SPID = on`）模式的**可控关断时间（<i>t</i><sub>q</sub>）与擎住/维持电流（<i>I</i><sub>L</sub> / <i>I</i><sub>H</sub>）离散晶闸管封装库**，包含两个独立版本、多厂商数据手册参数预设、自动化验证脚本与 12 管反并联晶闸管强制换流验证结果。

> **为什么需要本项目**：在 SPS `Discrete` 模式下，无论将步长缩至多小（如 `1e-7` / `1e-8` / `1e-9`），底层都会强制将内置 `Detailed Thyristor` 的 `Lon` 置为 `0`，从而直接屏蔽 `Latching current (IL)` 与 `Turn-off time (Tq)` 特性，导致强制换流仿真的关断判断严重失真。

---

## 目录结构

```text
discrete-sps-thyristor-r2024/
├── models/
│   ├── v1_sps_aligned/        # 版本 1：严格对齐连续域 SPS Detailed Thyristor（R2024a）
│   └── v2_vendor_physics/     # 版本 2：基于厂商手册与文献物理特性的离散 SCR（R2024a）
├── presets/                   # 按厂商独立区分的参数预设与手册数据摘录
│   ├── stmicroelectronics/    # ST AN4608 参考预设
│   ├── infineon/              # Infineon AN2012-01 & T2481N28TOF 预设
│   ├── vishay/                # Vishay VS-ST180S / VS-30TPS16 / VSK.F180..P 预设
│   ├── littelfuse/            # Littelfuse AN1002 IL/IH 比值参考预设
│   └── dynex/                 # Dynex AN5950 测试条件参考预设
├── scripts/                   # 全流程可复现 MATLAB 脚本（构建、测试、替换、分析）
└── docs/
    ├── SCR_v2_Physics_References_and_Modeling.md  # 文献来源与建模映射说明
    ├── diagrams/              # 代码渲染 SVG->2x PNG 技术架构图与状态机图
    └── verification/          # 单管断言报告、forced-commutation bench 深度分析与对比波形图
```

---

## 两个离散 SCR 版本对比

| 特性 | `v1_SPS`（对齐连续域 SPS） | `v2_Physics`（厂商手册物理版） |
| :--- | :--- | :--- |
| 库文件 | `models/v1_sps_aligned/Discrete_SCR_Tq_Lib_v1_SPS_R2024a.slx` | `models/v2_vendor_physics/Discrete_SCR_Tq_Lib_v2_Physics_R2024a.slx` |
| 主回路拓扑 | `Ideal Switch + Diode(Ron, Vf) + Lon + 并联 Rs/Cs`（隐式求解） | 同左（均通过 SPS `SPID='on'` 稳定性测试） |
| `Lon`（内部电感） | 保留（默认 `1e-6 H`，`Lon<=0` 自动退化） | 保留（默认 `1e-6 H`） |
| `Vf` 独立配置 | 支持（可逐支路/逐管设置表达式） | 支持（可逐支路/逐管设置表达式） |
| `IL` vs `IH` | 仅 `IL`（未达 `IL` 撤门极立刻关断；自然过零关断） | 区分 `IL`（擎住）与 `IH < IL`（维持） |
| `Tq` 恢复判据 | `v_ak <= Vf` 连续保持满 `Tq`（含 `0 V` / 弱反偏） | 要求真实反偏 `v_ak < -Vrev_th`；`0 V` 暂停恢复；弱反偏按 `k_lowVR=1.3` 平滑线性延长 |
| 误重导通判据 | `< Tq` 内出现 `v_ak > Vf` 强制重导通（无门极） | `< Tq` 内 `v_ak > Vf` + 临界 `(dv/dt)cr` + 可选 `Vbo` |
| `m` 观测端口 | `[i_ak; v_ak; state; tq_prog; recond_cnt]`（0=OFF,1=ON,2=TQ_WAIT） | `[i_ak; v_ak; state; tq_prog; recond_cnt]`（0=OFF,1=UNLATCH,2=LATCH,3=TQ_WAIT,4=RECOND） |

---

## 核心验证结论摘要

### 1. 单管 8 项断言验证（`docs/verification/unit_test_summary.txt`）
- **总体结果**：`PASS`（8/8 全部通过）
- **导通稳态精度**：`Cont = 9.8392 A`、`v1 = 9.8392 A`、`v2 = 9.8392 A`（误差 **`-0.000%`**）
- **擎住与维持**：`v1/v2` 在 `< IL = 0.6 A` 撤门极后均立刻关断至 `1.05e-4 A`；`v2` 在 `0.45 A`（`> IH=0.3 A`）保持导通，低于 `IH` 后退出
- **关断恢复与差异**：`< Tq`（`100 µs`）均强制重导通，`>= Tq`（`250 µs`）均安全阻断；`0 V` 保持与弱 `-2 V` 反偏（`220 µs` / `290 µs`）精确体现 `v1` 与 `v2` 的物理差异

### 2. 12 管强制换流测试台验证（`StopTime = 0.12 s, Ts = 1e-7 s`）

| 模型版本 | 仿真耗时 | 进入换流态 (S4) | 支路 1 关断确认 (S5) | 支路 2 关断确认 (S5) | 支路 1 最后重导通/恢复 | 关断确认安全裕度 | 确认后 5 ms 最大 `\|i_scr\|` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Baseline（原离散 `Detailed Thyristor`, `Lon=0`）** | `61.64 s` | `0.100160 s` | `0.108000 s` | `0.108440 s` | `0.100185 s`（假性瞬断） | 假性 `7.82 ms` | `0.003 A` |
| **`v1_SPS`（离散 `Lon+Il+Tq`）** | `70.85 s` | `0.100160 s` | **`0.113440 s`** | **`0.113320 s`** | `0.106348 s`（重导通 `14~46` 次/管） | **`7.09 ms`** | `0.003 A` |
| **`v2_Physics`（离散 `Lon+Il+IH+Tq+k_lowVR+dv/dt`）** | `69.24 s` | `0.100160 s` | **`0.116760 s`** | **`0.116520 s`** | `0.110025 s`（重导通 `20~179` 次/管） | **`6.74 ms`** | `0.006 A` |

> **核心发现**：原离散模型因 `Lon=0` 完全掩盖了强制换流初期长达 **6~10 ms、峰值 ~108 A** 的 `< Tq` 高频连续重导通振荡；新模块以仅 **+12%~15%** 的计算开销完整还原了物理特性。两版中 `turn_off_detector` 均未发生提前误判，且进入阻断态后均稳定保持关断（另观察到双支路间存在 `0.12~0.44 ms` 异步差）。

---

## 快速使用

1. **导入模型**：仓库内交付的两套可复用离散 SCR 库均已通过 `Simulink.exportToVersion(..., 'R2024a')` 导出为 **R2024a 兼容格式**：
   - `models/v1_sps_aligned/Discrete_SCR_Tq_Lib_v1_SPS_R2024a.slx`
   - `models/v2_vendor_physics/Discrete_SCR_Tq_Lib_v2_Physics_R2024a.slx`
   - 使用 `scripts/batch_replace_scr_example.m` 可将任意自有离散模型中的 `Detailed Thyristor` 批量替换为本库模块（支持 `linked` 库链接或 `standalone` 解链嵌入两种模式）。
2. **切换厂商预设**：在 MATLAB 中运行任意预设脚本（例如 `run('presets/vishay/preset_vishay_vs_st180s.m')`），将结构体 `scr.*` 字段对应填入 Mask 参数即可。
3. **重跑验证脚本**：参考 `scripts/` 下 `build_discrete_scr_libs.m` → `verify_scr_unit.m` → `batch_replace_scr_example.m`。
