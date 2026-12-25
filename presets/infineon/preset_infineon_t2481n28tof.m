%% preset_infineon_t2481n28tof.m
% Infineon Technologies T2481N28TOF (2720 A, 2800 V Disc Phase-Control Thyristor)
% Sources:
%   Datasheet Rev. 3.1 (2022-05-09):
%     https://www.infineon.com/assets/row/public/documents/24/49/infineon-t2481n28tof-vt-datasheet-en.pdf
%   Technical Information AN2012-01 (04/2012):
%     https://www.infineon.com/assets/row/public/documents/24/42/infineon-an20012-01-bipolar-technical-information-applicationnotes-en.pdf
% Test conditions for tq: Tvj = 125 C, iTM = ITAVM, vRM = 100 V,
%                         vDM = 0.67*VDRM, dvD/dt = 20 V/us, -diT/dt = 10 A/us.

scr.vendor    = 'Infineon Technologies';
scr.part      = 'T2481N28TOF (2720 A, 2800 V Disc SCR)';
scr.Ron       = 0.148e-3;   % r_T max slope resistance @ 125 C (Ohm)
scr.Lon       = 1e-6;       % Loop/device inductance assumption (H)
scr.Vf        = 0.90;       % V_(TO) max threshold voltage @ 125 C (V)
scr.IL        = 1.50;       % Max latching current @ 25 C (A)
scr.IH        = 0.30;       % Max holding current @ 25 C (A) -> IL/IH max ratio = 5.0
scr.Tq        = 400e-6;     % Typical turn-off time tq @ 125 C (s)
scr.Vrev_th   = 0.0;        % Reverse bias threshold (V)
scr.Vrev_full = 100.0;      % Datasheet vRM test voltage (V)
scr.k_lowVR   = 1.3;        % AN2012-01 p.31: anti-parallel diode low VR increases tq ~30%
scr.dvdt_crit = 1000e6;     % Critical (dv/dt)cr = 1000 V/us (V/s)
scr.Vbo       = inf;        % Optional VDRM/VBO check (V)
scr.Rs        = 1e5;        % Parallel snubber resistance (Ohm)
scr.Cs        = inf;        % Parallel snubber capacitance (F)
