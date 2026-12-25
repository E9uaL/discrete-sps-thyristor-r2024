# STMicroelectronics — AN4608 参数与关断机理说明

- **参考文档**：Application Note **AN4608** — *How to select the right thyristor (SCR) for your application* (Rev 2, January 2024)
- **官方链接**：https://www.st.com/resource/en/application_note/an4608-how-to-select-the-right-thyristor-scr-for-your-application-stmicroelectronics.pdf
- **核心摘录**：
  - **<i>t</i><sub>q</sub> 定义（§3.3, p. 15）**：零电流关断后，重新施加正向阳-阴极电压而不导致误导通前，**必须施加反向（负）电压的最短时间**；典型范围「数微秒至数百微秒」。
  - **<i>t</i><sub>q</sub> 测试序列（Fig. 14）**：通态脉冲 <i>I</i><sub>TM</sub>（持续 <i>t</i><sub>p</sub>）→ 负向 −<i>dI/dt</i><sub>OFF</sub> 过零 → 施加反偏电压 <i>V</i><sub>R</sub>（维持 <i>t</i><sub>r</sub>）→ 以规定 <i>dV</i><sub>D</sub>/<i>dt</i> 重加正压 <i>V</i><sub>D</sub>，不导通即合格。
  - **影响因素**：<i>T</i><sub>j</sub>、<i>I</i><sub>TM</sub>、−<i>dI/dt</i> 越高，<i>V</i><sub>R</sub> 越小，<i>dV</i><sub>D</sub>/<i>dt</i> 越陡，<i>t</i><sub>q</sub> 越长。
  - **<i>dv/dt</i> 误触发（§4.2, p. 20）**：结电容位移电流 <i>i</i> = <i>C</i> · <i>dV/dt</i> 流入门极导致无门极触发。
- **对应预设**：`preset_st_an4608_ref.m`（采用本项目基线值 `Tq=200 us, IL=0.6 A, IH=0.3 A, Vf=0.8 V, Ron=0.4 mOhm, Vrev_th=0 V, dvdt_crit=500 V/us`）。
