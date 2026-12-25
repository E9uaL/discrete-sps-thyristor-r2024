# Dynex Semiconductor — AN5950 相控晶闸管手册规范

- **参考文档**：Application Note **AN5950** — *Understanding i² Phase Control Thyristor Datasheets* (Issue AN5950-2, November 2022)
- **官方链接**：https://www.dynexsemi.com/Portals/0/PDF/DNX_AN5950.pdf?ver=gtbVO_ieZwJDoyk7HCXPwA%3d%3d
- **核心摘录**：
  - **<i>t</i><sub>q</sub> 测试规范（p. 8）**：典型条件 −<i>dI/dt</i> = 1 A/µs，<i>V</i><sub>R</sub> = 200 V；存储电荷在反向恢复与复合双重作用下清除后方恢复正向阻断能力。
  - **存储电荷 <i>Q</i><sub>S</sub>（App. 6, p. 24）**：高 −<i>di/dt</i> 时主要取决于初始 <i>I</i><sub>T</sub>；慢 −<i>di/dt</i> 时主要取决于 −<i>di/dt</i>。
  - **<i>dv/dt</i> 误触发叠加机理（p. 7）**：结漏电流 + <i>C</i> · <i>dv/dt</i> 位移电流 + 门极电流之和超过触发阈值。
- **对应预设**：`preset_dynex_an5950_ref.m`（`Vrev_full = 200 V` 对齐 AN5950 测试基准）。
