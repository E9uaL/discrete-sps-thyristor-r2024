%% preset_littelfuse_an1002_6a.m
% Littelfuse AN1002 Reference (Teccor 6 A SCR IL/IH Ratio Benchmark)
% Source: Application Note AN1002 (2008)
%   "Gating, Latching, and Holding of SCRs and Triacs"
% URL: https://www.littelfuse.com/assetdocs/gating-latching-and-holding-of-scrs-and-triacs-application-note?assetguid=0a78b99f-fe06-4a32-b2aa-4d45f60ca536
% Note: AN1002 specifically quantifies IL/IGT = 3.2 and IH/IGT = 2.6 for a 6 A SCR
%       at 25 C (ratio IL/IH = 1.23). Applied here scaled to forced-commutation bench IL = 0.60 A.

scr.vendor    = 'Littelfuse (Teccor AN1002)';
scr.part      = 'AN1002 6 A SCR IL/IH Ratio Reference (scaled to IL=0.6 A)';
scr.Ron       = 0.40e-3;    % forced-commutation bench baseline Ron (Ohm)
scr.Lon       = 1e-6;       % forced-commutation bench baseline Lon (H)
scr.Vf        = 0.80;       % forced-commutation bench baseline Vf (V)
scr.IL        = 0.60;       % Latching ("pick-up") current (A)
scr.IH        = 0.60 / (3.2/2.6); % Holding ("drop-out") current ~0.488 A (IL/IH = 1.23)
scr.Tq        = 200e-6;     % forced-commutation bench baseline Tq (s)
scr.Vrev_th   = 0.0;        % Reverse bias threshold (V)
scr.Vrev_full = 50.0;       % Reference reverse bias (V)
scr.k_lowVR   = 1.3;        % Low reverse-bias factor
scr.dvdt_crit = 500e6;      % Typical (dv/dt)cr (V/s)
scr.Vbo       = inf;        % Disabled by default
scr.Rs        = 1e5;        % Parallel snubber resistance (Ohm)
scr.Cs        = inf;        % Parallel snubber capacitance (F)
