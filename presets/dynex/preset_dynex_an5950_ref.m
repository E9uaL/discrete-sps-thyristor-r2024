%% preset_dynex_an5950_ref.m
% Dynex Semiconductor AN5950 Reference Configuration
% Source: Application Note AN5950 (Issue AN5950-2, November 2022)
%   "Understanding i^2 Phase Control Thyristor Datasheets"
% URL: https://www.dynexsemi.com/Portals/0/PDF/DNX_AN5950.pdf?ver=gtbVO_ieZwJDoyk7HCXPwA%3d%3d
% Note: AN5950 specifies tq test conditions using -dI/dt = 1 A/us and VR = 200 V
%       for high-power phase-control thyristors; Qs measured over first 150 us.

scr.vendor    = 'Dynex Semiconductor (AN5950)';
scr.part      = 'High-Power Phase-Control SCR (AN5950 Test Convention)';
scr.Ron       = 0.40e-3;    % forced-commutation bench baseline Ron (Ohm)
scr.Lon       = 1e-6;       % forced-commutation bench baseline Lon (H)
scr.Vf        = 0.80;       % forced-commutation bench baseline Vf (V)
scr.IL        = 0.60;       % forced-commutation bench baseline IL (A)
scr.IH        = 0.30;       % Conservative IH = 0.5 * IL (A)
scr.Tq        = 200e-6;     % forced-commutation bench baseline Tq (s)
scr.Vrev_th   = 0.0;        % Reverse bias threshold (V)
scr.Vrev_full = 200.0;      % AN5950 p.8 VR test condition (V)
scr.k_lowVR   = 1.3;        % Low reverse-bias penalty factor (Infineon AN2012-01 p.31)
scr.dvdt_crit = 500e6;      % Typical (dv/dt)cr (V/s)
scr.Vbo       = inf;        % Optional VBO check (V)
scr.Rs        = 1e5;        % Parallel snubber resistance (Ohm)
scr.Cs        = inf;        % Parallel snubber capacitance (F)
