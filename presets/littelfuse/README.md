# Littelfuse (Teccor) — AN1002 擎住与维持电流机理

- **参考文档**：Application Note **AN1002** — *Gating, Latching, and Holding of SCRs and Triacs* (2008)
- **官方链接**：https://www.littelfuse.com/assetdocs/gating-latching-and-holding-of-scrs-and-triacs-application-note?assetguid=0a78b99f-fe06-4a32-b2aa-4d45f60ca536
- **核心摘录**：
  - **<i>I</i><sub>L</sub>（pick-up / 吸合阈值）**：门极触发后、门极撤销瞬间维持导通所需的最小阳极电流；若门极撤除前 <i>i</i><sub>A</sub> &lt; <i>I</i><sub>L</sub>，SCR 立即关断（Fig. AN1002.5）。
  - **<i>I</i><sub>H</sub>（drop-out / 释放阈值）**：已擎住导通后维持导通所需的最小阳极电流；低于 <i>I</i><sub>H</sub> 即退出导通（Fig. AN1002.6）。
  - **典型实测比值（25 °C）**：1 A 灵敏型 SCR <i>I</i><sub>L</sub>/<i>I</i><sub>H</sub> ≈ 1.0；6 A SCR <i>I</i><sub>L</sub>/<i>I</i><sub>GT</sub> = 3.2、<i>I</i><sub>H</sub>/<i>I</i><sub>GT</sub> = 2.6（<i>I</i><sub>L</sub>/<i>I</i><sub>H</sub> ≈ 1.23）。
- **对应预设**：`preset_littelfuse_an1002_6a.m`。
