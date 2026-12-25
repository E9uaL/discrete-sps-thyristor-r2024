# 离散 SCR 器件物理版模型（`Discrete_SCR_Tq_v2_Physics`）参考文献与建模说明

本文档说明 `Discrete_SCR_Tq_v2_Physics` 版本在设计 SCR 导通、擎住、维持与关断恢复特性时所依据的**权威厂商应用笔记、数据手册与器件理论资料**，以及这些物理特性是如何转换为可在 Simulink SPS `powergui = Discrete`（`TBE`, `SPID = on`）下稳定运行的离散状态机逻辑的。

---

## 一、核心参考资料清单

| 编号 | 厂商 / 机构 | 文档名称与编号 | 关键引用内容 | 参考链接 |
| :---: | :--- | :--- | :--- | :--- |
| [1] | **STMicroelectronics** | Application Note **AN4608** — *How to select the right thyristor (SCR) for your application* (Rev 2, 2024-01) | <i>t</i><sub>q</sub> 定义与测试序列（Fig. 14）、反偏电压 <i>V</i><sub>R</sub> 必要性、<i>T</i><sub>j</sub> 与 <i>dv/dt</i> 对 <i>t</i><sub>q</sub> 的影响、<i>C</i> · <i>dv/dt</i> 位移电流误触发机理 | [ST AN4608](https://www.st.com/resource/en/application_note/an4608-how-to-select-the-right-thyristor-scr-for-your-application-stmicroelectronics.pdf) |
| [2] | **Infineon Technologies** | Technical Information **AN2012-01** — *Bipolar Semiconductors* (04/2012) | 关断恢复时间 <i>t</i><sub>q</sub> 严格定义（§3.4.2.4, p. 30）、**反并联二极管低反压工况下 <i>t</i><sub>q</sub> 增加约 30%（p. 31）**、反向恢复 <i>Q</i><sub>r</sub> / <i>I</i><sub>RM</sub> / <i>t</i><sub>rr</sub> 估算公式（§3.4.2, pp. 27–30）、通态分段线性模型 <i>V</i><sub>T(TO)</sub> + <i>r</i><sub>T</sub> <i>i</i><sub>T</sub>、(<i>dv/dt</i>)<sub>cr</sub> 与 <i>V</i><sub>(BO)0</sub> | [Infineon AN2012-01](https://www.infineon.com/assets/row/public/documents/24/42/infineon-an20012-01-bipolar-technical-information-applicationnotes-en.pdf) |
| [3] | **Littelfuse (Teccor)** | Application Note **AN1002** — *Gating, Latching, and Holding of SCRs and Triacs* (2008) | 擎住电流 <i>I</i><sub>L</sub>（「吸合」阈值）与维持电流 <i>I</i><sub>H</sub>（「释放」阈值）严格区分及 <i>I</i><sub>L</sub> &gt; <i>I</i><sub>H</sub> 规律、门极脉冲在 <i>i</i><sub>A</sub> &lt; <i>I</i><sub>L</sub> 时撤除导致未擎住关断（Fig. AN1002.5）、<i>i</i><sub>A</sub> &lt; <i>I</i><sub>H</sub> 时自然退出导通（Fig. AN1002.6） | [Littelfuse AN1002](https://www.littelfuse.com/assetdocs/gating-latching-and-holding-of-scrs-and-triacs-application-note?assetguid=0a78b99f-fe06-4a32-b2aa-4d45f60ca536) |
| [4] | **Dynex Semiconductor** | Application Note **AN5950** — *Understanding i² Phase Control Thyristor Datasheets* (Issue AN5950-2, 2022-11) | 关断时间 <i>t</i><sub>q</sub> 载流子抽取与复合机理、反向恢复电荷 <i>Q</i><sub>S</sub> 对 −<i>di/dt</i> 与 <i>I</i><sub>T</sub> 的依赖（App. 5–6）、<i>dv/dt</i> 误触发叠加机制（漏电流 + <i>C</i> · <i>dv/dt</i> + 门极电流） | [Dynex AN5950](https://www.dynexsemi.com/Portals/0/PDF/DNX_AN5950.pdf?ver=gtbVO_ieZwJDoyk7HCXPwA%3d%3d) |
| [5] | **Vishay Semiconductors** | Datasheet **VS-ST180S...VPbF** (Doc. 96112, 2025-01, 200 A 相控晶闸管) | 典型规格：<i>t</i><sub>q</sub> = 100 µs（<i>I</i><sub>TM</sub>=300 A, <i>V</i><sub>R</sub>=50 V, <i>dI/dt</i>=20 A/µs, <i>dV/dt</i>=20 V/µs, <i>T</i><sub>J</sub>=125 °C）、<i>I</i><sub>H</sub> ≤ 600 mA、<i>I</i><sub>L</sub> ≤ 1000 mA（<i>I</i><sub>L</sub>/<i>I</i><sub>H</sub> ≈ 1.67）、(<i>dv/dt</i>)<sub>cr</sub> = 500 V/µs、<i>V</i><sub>T(TO)</sub> = 1.08 V、<i>r</i><sub>T</sub> = 1.18 mΩ | [Vishay VS-ST180S](https://www.vishay.com/docs/96112/vs-st180svpbf.pdf) |
| [6] | **Vishay Semiconductors** | Datasheet **VS-30TPS16-M3** (Doc. 94387, 2019-02, 30 A 1600 V SCR) | 典型规格：<i>t</i><sub>q</sub> = 110 µs、<i>t</i><sub>rr</sub> = 4 µs、<i>I</i><sub>H</sub> ≤ 150 mA、<i>I</i><sub>L</sub> ≤ 200 mA（<i>I</i><sub>L</sub>/<i>I</i><sub>H</sub> ≈ 1.33）、(<i>dv/dt</i>)<sub>cr</sub> = 500 V/µs | [Vishay VS-30TPS16](https://www.vishay.com/docs/94387/vs-30tps16-m3.pdf) |
| [7] | **Vishay Semiconductors** | Datasheet **VSK.F180..P Series** (Doc. 93685, 2010-07, 180 A 快速逆变 SCR) | 快速换流 SCR 对照：<i>t</i><sub>q</sub> = 20–25 µs（<i>V</i><sub>R</sub>=50 V, <i>dI/dt</i>=−25 A/µs, <i>dV/dt</i>=400 V/µs）、<i>t</i><sub>rr</sub> = 2 µs、(<i>dv/dt</i>)<sub>cr</sub> = 1000 V/µs | [Vishay VSK.F180](https://media.digikey.com/pdf/Data%20Sheets/Vishay%20Semiconductors/VSKxF180xxP_Series.pdf) |
| [8] | **Infineon Technologies** | Datasheet **T2481N28TOF** (Rev 3.1, 2022-05, 2720 A 2800 V 盘式晶闸管) | 大功率相控 SCR 对照：<i>t</i><sub>q</sub> = 400 µs（<i>v</i><sub>RM</sub>=100 V, <i>v</i><sub>DM</sub>=0.67 <i>V</i><sub>DRM</sub>, <i>dv</i><sub>D</sub>/<i>dt</i>=20 V/µs, −<i>di</i><sub>T</sub>/<i>dt</i>=10 A/µs）、<i>I</i><sub>H</sub> ≤ 300 mA、<i>I</i><sub>L</sub> ≤ 1500 mA | [Infineon T2481N28TOF](https://www.infineon.com/assets/row/public/documents/24/49/infineon-t2481n28tof-vt-datasheet-en.pdf) |

---

## 二、物理特性 → 离散模型逻辑映射表

| SCR 物理特性 | 文献依据 | 转换为 `Discrete_SCR_Tq_v2_Physics` 的模型实现 | 与 `v1_SPS`（对齐连续 SPS）的核心区别 |
| :--- | :--- | :--- | :--- |
| **通态压降模型** <i>v</i><sub>T</sub> = <i>V</i><sub>T(TO)</sub> + <i>r</i><sub>T</sub> <i>i</i><sub>T</sub> + <i>L</i><sub>on</sub> (<i>di</i><sub>T</sub>/<i>dt</i>) | [2] §3.1.10, [5]–[8] | 物理主回路采用 SPS 隐式求解的 `Ideal Switch` + `Diode (Vf, Ron)` + `Series RLC Branch (Lon)`；`Vf` 支持逐管/逐支路独立配置 | 完全一致，均保留 `Lon`（离散 `TBE` 下实测稳定） |
| **阻断吸收支路** <i>R</i><sub>s</sub>, <i>C</i><sub>s</sub> | [1] §3.3, 原 SPS 模型 | 在 `a-k` 间显式并联 `Series RLC Branch (RC)`，`Cs = inf` 时自动退化为纯阻 <i>R</i><sub>s</sub>；内部开关/二极管各并 20 <i>R</i><sub>s</sub> 仅用于满足 SPS `SPID='on'` 无开路电流源约束 | 完全一致 |
| **擎住电流 <i>I</i><sub>L</sub>** | [3] Fig. AN1002.5, [2] §3.1.6 | 触发后进入 `ON_UNLATCH (1)`；仅当 <i>i</i><sub>ak</sub> ≥ <i>I</i><sub>L</sub> 才转入 `ON_LATCH (2)`；若门极撤除（`g <= 0`）时仍处于 `ON_UNLATCH`（<i>i</i><sub>ak</sub> &lt; <i>I</i><sub>L</sub>），**立即关断**返回 `OFF (0)` | `v1` 与 `v2` 均实现未达 <i>I</i><sub>L</sub> 撤门极即关断 |
| **维持电流 <i>I</i><sub>H</sub> (<i>I</i><sub>H</sub> &lt; <i>I</i><sub>L</sub>)** | [3] Fig. AN1002.6, [5]–[8] | 独立参数 `IH`（默认 `0.3 A`，即 `0.5 * IL`，符合 Vishay/Infineon 区间）。已擎住状态 `ON_LATCH (2)` 下，只有当 <i>i</i><sub>ak</sub> &lt; <i>I</i><sub>H</sub> 才退出导通进入 `TQ_WAIT (3)` | **`v1` 不区分 <i>I</i><sub>H</sub>，仅在 <i>i</i><sub>ak</sub> ≤ 0 附近关断** |
| **关断恢复时间 <i>t</i><sub>q</sub> 与反偏要求** | [1] §3.3, [2] §3.4.2.4, [4] p. 8 | 进入 `TQ_WAIT (3)` 后以归一化进度 `tq_prog`（`0 -> 1`）积分恢复进度：<br>• **<i>v</i><sub>ak</sub> ≤ −<i>V</i><sub>rev,full</sub>**（默认 `50 V`，对齐 Vishay [5][7]）：以额定速率 `rate = 1.0` 累加（`Tq` 秒完成）；<br>• **−<i>V</i><sub>rev,full</sub> &lt; <i>v</i><sub>ak</sub> &lt; −<i>V</i><sub>rev,th</sub>**（弱反偏，如反并联二极管导通压降 `~ -0.8~-2 V`）：按 [2] p. 31 结论**采用平滑线性插值**：`k_eff = k_lowVR - (k_lowVR - 1) * (-v_ak - Vrev_th)/(Vrev_full - Vrev_th)`（弱反偏时 `≈ 1.3×`，`-50 V` 处平滑收敛至 `1.0×`，消除阶跃跳变），`rate = 1 / k_eff`；<br>• **−<i>V</i><sub>rev,th</sub> ≤ <i>v</i><sub>ak</sub> ≤ <i>V</i><sub>f</sub>**（零压或微弱正压）：**`rate = 0`，恢复暂停**（不累加进度） | **`v1` 严格对齐 SPS 连续版：只要 <i>v</i><sub>ak</sub> ≤ <i>V</i><sub>f</sub>（含 `0 V` 与弱反偏）均按 1× `Tq` 计时** |
| **未满 <i>t</i><sub>q</sub> 重导通** | [1] §3.3, [2] §3.4.2.4 | 在 `TQ_WAIT (3)` 期间且 `tq_prog < 1.0` 时，只要出现 <i>v</i><sub>ak</sub> &gt; <i>V</i><sub>f</sub>（即使门极 `g = 0`），立即跳转 `ON_RECOND (4)` 强制重导通，`recond_cnt` 计数器加 1 | 一致，但 `v2` 因零压暂停与弱反偏 `1.3×` 系数更严格 |
| **临界电压上升率 (<i>dv/dt</i>)<sub>cr</sub>** | [1] §4.2, [2] §3.4.1.2.4, [4] p. 7, [5]–[7] | 对 <i>v</i><sub>ak</sub> 做离散一阶低通滤波（τ = 2 µs）以抑制离散开关单拍跳变伪噪声，当处于 `OFF` 或 `TQ_WAIT` 且 <i>v</i><sub>ak</sub> &gt; <i>V</i><sub>f</sub> 同时 <i>dv</i><sub>filt</sub>/<i>dt</i> &gt; (<i>dv/dt</i>)<sub>cr</sub>（默认 `500 V/µs`，对应 [5][6]）时，触发无门极重导通 | `v1` 不含 (<i>dv/dt</i>)<sub>cr</sub> 判据 |
| **正向转折电压 <i>V</i><sub>(BO)0</sub>** | [2] §3.1.4 | 可选参数 `Vbo`（默认 `inf` 关闭），当 <i>v</i><sub>ak</sub> ≥ <i>V</i><sub>bo</sub> 时触发无门极转折导通 | `v1` 不含 <i>V</i><sub>(BO)0</sub> |

---

## 三、离散建模中的工程取舍说明

1. **关于反向恢复尖峰（<i>t</i><sub>rr</sub> / <i>I</i><sub>RM</sub> / <i>Q</i><sub>r</sub>）**：
   - 在真实器件中，过零后会先出现一段由反向恢复电荷 <i>Q</i><sub>r</sub> 决定的负向电流尖峰（Infineon AN2012-01 给出近似关系 <i>I</i><sub>RM</sub> ≈ (1 … 1.3) · √(<i>Q</i><sub>r</sub> · (−<i>di/dt</i>)) 与 <i>t</i><sub>rr</sub> ≈ 2 <i>Q</i><sub>r</sub> / <i>I</i><sub>RM</sub>）。
   - 在系统级 SPS 离散仿真（<i>T</i><sub>s</sub> = 100 ns）中，若用显式受控电流源强行注入负向 <i>I</i><sub>RM</sub> 脉冲，会与并联 <i>R</i><sub>s</sub> = 100 kΩ 吸收支路产生严重刚性冲突（稳定性判据 <i>R</i><sub>s</sub> <i>T</i><sub>s</sub> / <i>L</i><sub>on</sub> ≪ 1 严重违背）。
   - 因此本模型采用**物理保守的时间等效法**：将 <i>t</i><sub>rr</sub> 计入 <i>t</i><sub>q</sub> 恢复等待区间（<i>t</i><sub>rr</sub> ⊂ <i>t</i><sub>q</sub>），在 <i>t</i><sub>q</sub> 未完成前严禁承受正压，并结合弱反偏 `1.3×` 延长系数反映反并联工况下电荷清除变慢的效应。该取舍兼顾了**换流判据验证精度**与**12 管全系统离散仿真稳定性**。
2. **关于 `dv/dt` 滤波时间常数 τ = 2 µs**：
   - 纯差分 (<i>v</i><sub>k</sub> − <i>v</i><sub>k−1</sub>)/<i>T</i><sub>s</sub> 在 <i>T</i><sub>s</sub> = 100 ns 下对 100 V 阶跃会算出 1000 V/µs 的数值假尖峰；引入 τ = 2 µs 的一阶离散滤波可滤除单拍数值毛刺，同时对真实陡前沿保持敏感。
3. **关于 `Unit Delay`（<i>z</i><sup>−1</sup>）破除代数环**：
   - 控制支路在 `CM`（<i>i</i><sub>ak</sub>）与 `VM`（<i>v</i><sub>ak</sub>）进入状态机前插入 1 拍 `Unit Delay`（100 ns），完全消除代数环；该延迟仅为 <i>T</i><sub>q</sub> = 200 µs 的 1/2000、控制周期 40 µs 的 1/400，对换流过程影响可忽略。
