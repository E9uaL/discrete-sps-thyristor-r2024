%% preset_vishay_vs_st180s.m
% Vishay Semiconductors VS-ST180S...VPbF (200 A, 400-1200 V Stud Phase-Control SCR)
% Source: Doc. No. 96112, Rev. 09-Jan-2025
% URL: https://www.vishay.com/docs/96112/vs-st180svpbf.pdf
% Test conditions: TJ = 125 C, ITM = 300 A, tp = 500 us, dI/dt = 20 A/us,
%                  VR = 50 V, dV/dt = 20 V/us, gate 0 V / 100 Ohm.

scr.vendor    = 'Vishay Semiconductors';
scr.part      = 'VS-ST180S...VPbF (200 A Phase-Control SCR)';
scr.Ron       = 1.18e-3;    % r_t1 low-level slope resistance (Ohm), high-level: 1.14 mOhm
scr.Lon       = 1e-6;       % Typical stray/internal loop inductance assumption (H)
scr.Vf        = 1.08;       % V_T(TO)1 low-level threshold voltage (V), high-level: 1.14 V
scr.IL        = 1.0;        % Max latching current spec (A), typical ~0.3 A (25 C/125 C)
scr.IH        = 0.6;        % Max holding current spec (A) -> IL/IH max ratio = 1.67
scr.Tq        = 100e-6;     % Typical circuit-commutated turn-off time tq (s)
scr.Vrev_th   = 0.0;        % Requires reverse bias for active carrier sweep (V)
scr.Vrev_full = 50.0;       % Datasheet VR test voltage (V)
scr.k_lowVR   = 1.3;        % Weak reverse-bias extension factor (Infineon AN2012-01 p.31)
scr.dvdt_crit = 500e6;      % Critical (dV/dt)cr = 500 V/us (V/s)
scr.Vbo       = inf;        % Set to 1200 V or rated VDRM if breakover check desired
scr.Rs        = 1e5;        % Parallel snubber resistance (Ohm)
scr.Cs        = inf;        % Parallel snubber capacitance (F; inf = pure resistive)
