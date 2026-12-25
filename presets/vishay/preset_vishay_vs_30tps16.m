%% preset_vishay_vs_30tps16.m
% Vishay Semiconductors VS-30TPS16-M3 (30 A, 1600 V High-Voltage Phase-Control SCR)
% Source: Doc. No. 94387, Rev. 26-Feb-2019
% URL: https://www.vishay.com/docs/94387/vs-30tps16-m3.pdf
% Note: trr = 4 us typ (TJ = 125 C) is enveloped inside tq in discrete time-equiv modeling.

scr.vendor    = 'Vishay Semiconductors';
scr.part      = 'VS-30TPS16-M3 (30 A, 1600 V SCR)';
scr.Ron       = 12e-3;      % r_t slope resistance (Ohm)
scr.Lon       = 1e-6;       % Loop/device inductance assumption (H)
scr.Vf        = 1.0;        % V_T(TO) threshold voltage (V)
scr.IL        = 0.20;       % Max latching current spec @ 25 C (A)
scr.IH        = 0.15;       % Max holding current spec @ 25 C (A) -> IL/IH = 1.33
scr.Tq        = 110e-6;     % Typical turn-off time tq @ TJ = 125 C (s)
scr.trr_ref   = 4e-6;       % Reference reverse recovery time trr @ 125 C (s)
scr.Vrev_th   = 0.0;        % Reverse bias threshold (V)
scr.Vrev_full = 50.0;       % Reference reverse bias voltage (V)
scr.k_lowVR   = 1.3;        % Weak reverse-bias extension factor (Infineon AN2012-01 p.31)
scr.dvdt_crit = 500e6;      % Critical (dV/dt)cr = 500 V/us (V/s)
scr.Vbo       = inf;        % Optional VDRM/VBO check (V)
scr.Rs        = 1e5;        % Parallel snubber resistance (Ohm)
scr.Cs        = inf;        % Parallel snubber capacitance (F)
