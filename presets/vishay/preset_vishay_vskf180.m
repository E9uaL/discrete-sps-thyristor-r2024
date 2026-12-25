%% preset_vishay_vskf180.m
% Vishay Semiconductors VSK.F180..P Series (180 A Fast / Inverter-Grade SCR)
% Source: Doc. No. 93685, Rev. 19-Jul-2010
% URL: https://media.digikey.com/pdf/Data%20Sheets/Vishay%20Semiconductors/VSKxF180xxP_Series.pdf
% Test conditions for tq: ITM = 750 A, TJ = 125 C, dI/dt = -25 A/us,
%                         VR = 50 V, dV/dt = 400 V/us linear to 80% VDRM.
%   Code K: tq = 20 us max | Code J: tq = 25 us max

scr.vendor    = 'Vishay Semiconductors';
scr.part      = 'VSK.F180..P Series (180 A Fast Inverter-Grade SCR, Code J/K)';
scr.Ron       = 0.90e-3;    % r_t1 low-level slope resistance (Ohm), high-level: 0.71 mOhm
scr.Lon       = 1e-6;       % Loop/device inductance assumption (H)
scr.Vf        = 1.30;       % V_T(TO)1 low-level threshold voltage (V), high-level: 1.38 V
scr.IL        = 1.0;        % Typical latching current @ 25 C (A)
scr.IH        = 0.6;        % Max holding current @ 25 C (A) -> IL/IH = 1.67
scr.Tq        = 25e-6;      % Max tq code J (s); use 20e-6 for code K
scr.trr_ref   = 2e-6;       % Max trr @ 25 C, ITM=350A, -25A/us, VR=50V (s)
scr.Vrev_th   = 0.0;        % Reverse bias threshold (V)
scr.Vrev_full = 50.0;       % Datasheet VR test voltage (V)
scr.k_lowVR   = 1.3;        % Weak reverse-bias extension factor (Infineon AN2012-01 p.31)
scr.dvdt_crit = 1000e6;     % Critical (dV/dt)cr = 1000 V/us (V/s)
scr.Vbo       = inf;        % Optional VDRM/VBO check (V)
scr.Rs        = 1e5;        % Parallel snubber resistance (Ohm)
scr.Cs        = inf;        % Parallel snubber capacitance (F)
