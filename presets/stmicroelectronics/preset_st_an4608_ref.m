%% preset_st_an4608_ref.m
% STMicroelectronics AN4608 Reference Conservative Configuration
% Source: Application Note AN4608 (Rev 2, January 2024)
%   "How to select the right thyristor (SCR) for your application"
% URL: https://www.st.com/resource/en/application_note/an4608-how-to-select-the-right-thyristor-scr-for-your-application-stmicroelectronics.pdf
% Note: AN4608 is a selection guide ("tq ranges from a few us to hundreds of us");
%       values below align with the forced-commutation bench project's baseline parameters (Tq=200 us, IL=0.6 A, Vf=0.8 V).

scr.vendor    = 'STMicroelectronics (AN4608 Guide + forced-commutation bench Baseline)';
scr.part      = 'Generic Phase-Control SCR (AN4608 Guidelines)';
scr.Ron       = 0.40e-3;    % forced-commutation bench baseline Ron (Ohm)
scr.Lon       = 1e-6;       % forced-commutation bench baseline Lon (H)
scr.Vf        = 0.80;       % forced-commutation bench baseline Vf (V)
scr.IL        = 0.60;       % forced-commutation bench baseline IL (A)
scr.IH        = 0.30;       % Conservative IH = 0.5 * IL (A)
scr.Tq        = 200e-6;     % forced-commutation bench baseline Tq (s)
scr.Vrev_th   = 0.0;        % AN4608 §3.3: negative voltage required after zero-current crossing (V)
scr.Vrev_full = 50.0;       % Nominal reverse bias for full sweep rate (V)
scr.k_lowVR   = 1.3;        % Low reverse-bias penalty factor (Infineon AN2012-01 p.31)
scr.dvdt_crit = 500e6;      % Typical phase-control (dv/dt)cr = 500 V/us (V/s)
scr.Vbo       = inf;        % Optional VBO check (V)
scr.Rs        = 1e5;        % Parallel snubber resistance (Ohm)
scr.Cs        = inf;        % Parallel snubber capacitance (F)
