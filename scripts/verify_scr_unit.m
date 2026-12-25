%% verify_scr_unit.m
% Comprehensive single-SCR verification comparing:
%   1) Continuous SPS Detailed Thyristor (reference benchmark)
%   2) Discrete_SCR_Tq_v1_SPS (powergui = Discrete, Ts = 1e-7)
%   3) Discrete_SCR_Tq_v2_Physics (powergui = Discrete, Ts = 1e-7)
% Generates PASS/FAIL assertions and comparison waveform PNG.

try
    workdir = fileparts(fileparts(mfilename('fullpath')));
    libDir  = fullfile(workdir, 'libs');
    resDir  = fullfile(workdir, 'results');
    addpath(workdir); addpath(libDir);
    if ~exist(resDir, 'dir'), mkdir(resDir); end
    cd(workdir);

    load_system('sps_lib');
    load_system('simulink');
    load_system('Discrete_SCR_Tq_Lib_v1_SPS');
    load_system('Discrete_SCR_Tq_Lib_v2_Physics');

    Ts = 1e-7;
    assignin('base', 'Simparam', struct('Ts', Ts));

    fid = fopen(fullfile(resDir, 'unit_test_summary.txt'), 'w');
    fprintf(fid, '=== SINGLE-SCR UNIT VERIFICATION SUMMARY ===\n\n');
    allPass = true;

    %% ---- TEST 1: Conduction (Vf, Ron, Lon) ----
    % 50V DC, R=5 ohm, L=10uH, g=1 on [50us, 150us], StopTime=400us
    t1_c = run_unit('cont', 'dc_cond', 400e-6, Ts, [0 50e-6 50.1e-6 150e-6 150.1e-6 400e-6], [0 0 1 1 0 0], ...
        [0 400e-6], [50 50], 5, 10e-6);
    t1_1 = run_unit('v1',   'dc_cond', 400e-6, Ts, [0 50e-6 50.1e-6 150e-6 150.1e-6 400e-6], [0 0 1 1 0 0], ...
        [0 400e-6], [50 50], 5, 10e-6);
    t1_2 = run_unit('v2',   'dc_cond', 400e-6, Ts, [0 50e-6 50.1e-6 150e-6 150.1e-6 400e-6], [0 0 1 1 0 0], ...
        [0 400e-6], [50 50], 5, 10e-6);

    i_end_c = t1_c.i(end); i_end_1 = t1_1.i(end); i_end_2 = t1_2.i(end);
    p1 = (abs(i_end_1 - i_end_c)/i_end_c < 0.01) && (abs(i_end_2 - i_end_c)/i_end_c < 0.01);
    allPass = allPass && p1;
    msg = sprintf('[TEST 1 - Conduction & Latch] %s | Cont=%.4f A, v1=%.4f A, v2=%.4f A (diff v1=%.3f%%, v2=%.3f%%)\n', ...
        pf(p1), i_end_c, i_end_1, i_end_2, 100*(i_end_1-i_end_c)/i_end_c, 100*(i_end_2-i_end_c)/i_end_c);
    fprintf('%s', msg); fprintf(fid, '%s', msg);

    %% ---- TEST 2a: Latching Failure (i_ak < IL=0.6 A when gate drops) ----
    % 10V DC, R=33 ohm (~0.28 A < 0.6 A), g=1 on [50us, 150us], StopTime=350us
    t2a_c = run_unit('cont', 'unlatch', 350e-6, Ts, [0 50e-6 50.1e-6 150e-6 150.1e-6 350e-6], [0 0 1 1 0 0], ...
        [0 350e-6], [10 10], 33, 10e-6);
    t2a_1 = run_unit('v1',   'unlatch', 350e-6, Ts, [0 50e-6 50.1e-6 150e-6 150.1e-6 350e-6], [0 0 1 1 0 0], ...
        [0 350e-6], [10 10], 33, 10e-6);
    t2a_2 = run_unit('v2',   'unlatch', 350e-6, Ts, [0 50e-6 50.1e-6 150e-6 150.1e-6 350e-6], [0 0 1 1 0 0], ...
        [0 350e-6], [10 10], 33, 10e-6);

    p2a = (max(t2a_1.i) > 0.2) && (t2a_1.i(end) < 0.01) && (max(t2a_2.i) > 0.2) && (t2a_2.i(end) < 0.01);
    allPass = allPass && p2a;
    msg = sprintf('[TEST 2a - Unlatched (<IL=0.6A) Immediate Turn-Off] %s | Cont end=%.4f A, v1 pk=%.3f end=%.4e A, v2 pk=%.3f end=%.4e A\n', ...
        pf(p2a), t2a_c.i(end), max(t2a_1.i), t2a_1.i(end), max(t2a_2.i), t2a_2.i(end));
    fprintf('%s', msg); fprintf(fid, '%s', msg);

    %% ---- TEST 2b: v2 Holding Current IH=0.3 A (between IH and IL stays ON, below IH drops out) ----
    vt2b = [0 200e-6 200.1e-6 350e-6 350.1e-6 380e-6 380.1e-6 500e-6];
    vv2b = [50 50 5.3 5.3 3.0 3.0 0.0 0.0]; % 4.9A -> 0.45A (hold!) -> 0.22A (<IH drop!) -> 0V (prevent chattering)
    t2b_2 = run_unit('v2', 'hold', 500e-6, Ts, [0 50e-6 50.1e-6 120e-6 120.1e-6 500e-6], [0 0 1 1 0 0], ...
        vt2b, vv2b, 10, 10e-6);
    i_mid = t2b_2.i(find(t2b_2.t >= 320e-6, 1));
    st_drop = t2b_2.state(find(t2b_2.t >= 370e-6, 1));
    i_end_2b = t2b_2.i(end);
    p2b = (i_mid > 0.35) && (st_drop == 3 || st_drop == 4 || st_drop == 0) && (i_end_2b < 0.01);
    allPass = allPass && p2b;
    msg = sprintf('[TEST 2b - v2 Holding Current IH=0.3A] %s | @320us (0.45A>IH)=%.4f A, @370us state=%g, @500us=%.4e A\n', ...
        pf(p2b), i_mid, st_drop, i_end_2b);
    fprintf('%s', msg); fprintf(fid, '%s', msg);

    %% ---- TEST 3: < Tq Forced Re-Conduction (100us reverse bias < 200us Tq) ----
    vt3 = [0 150e-6 150.1e-6 250e-6 250.1e-6 450e-6];
    vv3 = [50 50 -50 -50 50 50];
    gt3 = [0 50e-6 50.1e-6 120e-6 120.1e-6 450e-6];
    gv3 = [0 0 1 1 0 0];
    t3_c = run_unit('cont', 'tq_short', 450e-6, Ts, gt3, gv3, vt3, vv3, 5, 10e-6);
    t3_1 = run_unit('v1',   'tq_short', 450e-6, Ts, gt3, gv3, vt3, vv3, 5, 10e-6);
    t3_2 = run_unit('v2',   'tq_short', 450e-6, Ts, gt3, gv3, vt3, vv3, 5, 10e-6);

    rc_c = max(t3_c.i(t3_c.t > 280e-6));
    rc_1 = max(t3_1.i(t3_1.t > 280e-6));
    rc_2 = max(t3_2.i(t3_2.t > 280e-6));
    % Diagnostic for Cont SPS in TEST 3 (report exact SPS behavior without hiding it)
    p3 = (rc_1 > 5) && (rc_2 > 5) && (t3_1.recond(end) >= 1) && (t3_2.recond(end) >= 1);
    allPass = allPass && p3;
    msg = sprintf('[TEST 3 - <Tq (100us<200us) Re-Conduction] %s | Cont pk=%.3f A (note: R2024b Cont Detailed Thyristor), v1 pk=%.3f A (cnt=%g), v2 pk=%.3f A (cnt=%g)\n', ...
        pf(p3), rc_c, rc_1, t3_1.recond(end), rc_2, t3_2.recond(end));
    fprintf('%s', msg); fprintf(fid, '%s', msg);
    fprintf(fid, '  (diag) t3_c: @140us=%.3fA, @200us=%.3fA, @260us=%.3fA, @300us=%.3fA\n', ...
        t3_c.i(find(t3_c.t>=140e-6,1)), t3_c.i(find(t3_c.t>=200e-6,1)), ...
        t3_c.i(find(t3_c.t>=260e-6,1)), t3_c.i(find(t3_c.t>=300e-6,1)));

    %% ---- TEST 4: >= Tq Safe Blocking (250us reverse bias > 200us Tq) ----
    vt4 = [0 150e-6 150.1e-6 400e-6 400.1e-6 550e-6];
    vv4 = [50 50 -50 -50 50 50];
    gt4 = [0 50e-6 50.1e-6 120e-6 120.1e-6 550e-6];
    gv4 = [0 0 1 1 0 0];
    t4_c = run_unit('cont', 'tq_safe', 550e-6, Ts, gt4, gv4, vt4, vv4, 5, 10e-6);
    t4_1 = run_unit('v1',   'tq_safe', 550e-6, Ts, gt4, gv4, vt4, vv4, 5, 10e-6);
    t4_2 = run_unit('v2',   'tq_safe', 550e-6, Ts, gt4, gv4, vt4, vv4, 5, 10e-6);

    sb_c = max(abs(t4_c.i(t4_c.t > 430e-6)));
    sb_1 = max(abs(t4_1.i(t4_1.t > 430e-6)));
    sb_2 = max(abs(t4_2.i(t4_2.t > 430e-6)));
    p4 = (sb_c < 0.05) && (sb_1 < 0.05) && (sb_2 < 0.05) && (t4_1.recond(end) == 0) && (t4_2.recond(end) == 0);
    allPass = allPass && p4;
    msg = sprintf('[TEST 4 - >=Tq (250us>200us) Safe Blocking] %s | Cont max=%.3e A, v1 max=%.3e A (cnt=%g), v2 max=%.3e A (cnt=%g)\n', ...
        pf(p4), sb_c, sb_1, t4_1.recond(end), sb_2, t4_2.recond(end));
    fprintf('%s', msg); fprintf(fid, '%s', msg);

    %% ---- TEST 5a: 0V Hold-Off (v1 blocks like SPS, v2 pauses & re-conducts) ----
    vt5a = [0 150e-6 150.1e-6 410e-6 410.1e-6 560e-6];
    vv5a = [50 50 0 0 50 50];
    gt5a = [0 50e-6 50.1e-6 120e-6 120.1e-6 560e-6];
    gv5a = [0 0 1 1 0 0];
    t5a_1 = run_unit('v1', 'zero_v', 560e-6, Ts, gt5a, gv5a, vt5a, vv5a, 5, 10e-6);
    t5a_2 = run_unit('v2', 'zero_v', 560e-6, Ts, gt5a, gv5a, vt5a, vv5a, 5, 10e-6);
    z_1 = max(abs(t5a_1.i(t5a_1.t > 440e-6)));
    z_2 = max(t5a_2.i(t5a_2.t > 440e-6));
    p5a = (z_1 < 0.05) && (z_2 > 5);
    allPass = allPass && p5a;
    msg = sprintf('[TEST 5a - 0V Hold-Off Differentiation] %s | v1 (SPS)=%.3e A [BLOCK], v2 (Phys)=%.3f A [RECOND]\n', ...
        pf(p5a), z_1, z_2);
    fprintf('%s', msg); fprintf(fid, '%s', msg);

    %% ---- TEST 5b: Weak -2V Anti-Parallel Bias (220us: v1 blocks, v2 re-conducts since 1.3*200=260us) ----
    vt5b = [0 150e-6 150.1e-6 380e-6 380.1e-6 530e-6];
    vv5b = [50 50 -2 -2 50 50];
    gt5b = [0 50e-6 50.1e-6 120e-6 120.1e-6 530e-6];
    gv5b = [0 0 1 1 0 0];
    t5b_1 = run_unit('v1', 'weak_vr', 530e-6, Ts, gt5b, gv5b, vt5b, vv5b, 5, 10e-6);
    t5b_2 = run_unit('v2', 'weak_vr', 530e-6, Ts, gt5b, gv5b, vt5b, vv5b, 5, 10e-6);
    w_1 = max(abs(t5b_1.i(t5b_1.t > 410e-6)));
    w_2 = max(t5b_2.i(t5b_2.t > 410e-6));
    p5b = (w_1 < 0.05) && (w_2 > 5);
    allPass = allPass && p5b;
    msg = sprintf('[TEST 5b - Weak -2V (220us, Tq_eff=260us)] %s | v1 (SPS)=%.3e A [BLOCK], v2 (Phys)=%.3f A [RECOND]\n', ...
        pf(p5b), w_1, w_2);
    fprintf('%s', msg); fprintf(fid, '%s', msg);

    %% ---- TEST 5c: Weak -2V Long Hold-Off (290us > 260us: v2 blocks!) ----
    vt5c = [0 150e-6 150.1e-6 450e-6 450.1e-6 600e-6];
    vv5c = [50 50 -2 -2 50 50];
    gt5c = [0 50e-6 50.1e-6 120e-6 120.1e-6 600e-6];
    gv5c = [0 0 1 1 0 0];
    t5c_2 = run_unit('v2', 'weak_vr_ok', 600e-6, Ts, gt5c, gv5c, vt5c, vv5c, 5, 10e-6);
    w_2c = max(abs(t5c_2.i(t5c_2.t > 480e-6)));
    p5c = (w_2c < 0.05);
    allPass = allPass && p5c;
    msg = sprintf('[TEST 5c - Weak -2V (290us > 260us)] %s | v2 (Phys)=%.3e A [BLOCK]\n', pf(p5c), w_2c);
    fprintf('%s', msg); fprintf(fid, '%s', msg);

    fprintf(fid, '\nOVERALL UNIT TEST: %s\n', pf(allPass));
    fclose(fid);
    fprintf('\n=== OVERALL UNIT TEST: %s ===\n', pf(allPass));

    %% ---- PLOT COMPARISON FIGURE ----
    fig = figure('Visible', 'off', 'Position', [100 100 1200 850], 'Color', 'w');

    subplot(3,2,1);
    plot(t3_c.t*1e6, t3_c.i, 'k-', 'LineWidth', 1.4); hold on;
    plot(t3_1.t*1e6, t3_1.i, 'b--', 'LineWidth', 1.2);
    plot(t3_2.t*1e6, t3_2.i, 'r:', 'LineWidth', 1.4);
    grid on; ylabel('I_{ak} (A)'); title('TEST 3: <T_q (100 \mus < 200 \mus) Forced Re-Conduction');
    legend('Cont SPS','v1 (SPS)','v2 (Phys)','Location','best');

    subplot(3,2,2);
    plot(t4_c.t*1e6, t4_c.i, 'k-', 'LineWidth', 1.4); hold on;
    plot(t4_1.t*1e6, t4_1.i, 'b--', 'LineWidth', 1.2);
    plot(t4_2.t*1e6, t4_2.i, 'r:', 'LineWidth', 1.4);
    grid on; ylabel('I_{ak} (A)'); title('TEST 4: \geq T_q (250 \mus > 200 \mus) Safe Blocking');
    legend('Cont SPS','v1 (SPS)','v2 (Phys)','Location','best');

    subplot(3,2,3);
    plot(t2a_1.t*1e6, t2a_1.i, 'b-', 'LineWidth', 1.3); hold on;
    plot(t2a_2.t*1e6, t2a_2.i, 'r--', 'LineWidth', 1.3);
    grid on; ylabel('I_{ak} (A)'); title('TEST 2a: Unlatched (<I_L=0.6 A) Gate-Off');
    legend('v1 (SPS)','v2 (Phys)','Location','best');

    subplot(3,2,4);
    plot(t2b_2.t*1e6, t2b_2.i, 'r-', 'LineWidth', 1.3);
    grid on; ylabel('I_{ak} (A)'); title('TEST 2b: v2 Holding Current (I_H=0.3 A)');
    yline(0.6, '--k', 'I_L=0.6A'); yline(0.3, ':b', 'I_H=0.3A');

    subplot(3,2,5);
    plot(t5a_1.t*1e6, t5a_1.i, 'b-', 'LineWidth', 1.3); hold on;
    plot(t5a_2.t*1e6, t5a_2.i, 'r--', 'LineWidth', 1.3);
    grid on; xlabel('Time (\mus)'); ylabel('I_{ak} (A)'); title('TEST 5a: 0 V Hold-Off (v1 Blocks, v2 Re-Conducts)');
    legend('v1 (SPS)','v2 (Phys)','Location','best');

    subplot(3,2,6);
    plot(t5b_1.t*1e6, t5b_1.i, 'b-', 'LineWidth', 1.3); hold on;
    plot(t5b_2.t*1e6, t5b_2.i, 'r--', 'LineWidth', 1.3);
    plot(t5c_2.t*1e6, t5c_2.i, 'g-.', 'LineWidth', 1.2);
    grid on; xlabel('Time (\mus)'); ylabel('I_{ak} (A)'); title('TEST 5b/c: Weak -2 V (k_{lowVR}=1.3, T_{q,eff}=260 \mus)');
    legend('v1 220\mus','v2 220\mus','v2 290\mus','Location','best');

    exportgraphics(fig, fullfile(resDir, 'unit_test_waveforms.png'), 'Resolution', 150);
    close(fig);
    fprintf('Saved unit_test_waveforms.png\n');

    close_system('Discrete_SCR_Tq_Lib_v1_SPS', 0);
    close_system('Discrete_SCR_Tq_Lib_v2_Physics', 0);
    close_system('sps_lib', 0);
    fprintf('=== VERIFY_SCR_UNIT DONE ===\n');
    if ~allPass, exit(2); end
catch ME
    fprintf(2, 'ERROR: %s\n', getReport(ME, 'extended'));
    exit(1);
end

%% ========================================================================
function s = pf(b)
    if b, s = 'PASS'; else, s = 'FAIL'; end
end

function res = run_unit(kind, tag, stopT, Ts, gt, gv, vt, vv, Rload, Lload)
    mdl = sprintf('tmp_ut_%s_%s', kind, tag);
    if bdIsLoaded(mdl), close_system(mdl, 0); end
    new_system(mdl);

    if strcmp(kind, 'cont')
        set_param(mdl, 'SolverType', 'Variable-step', 'Solver', 'ode23tb', ...
            'MaxStep', '1e-7', 'RelTol', '1e-5', 'StopTime', num2str(stopT, '%.10g'));
        add_block('sps_lib/powergui', [mdl '/powergui'], 'Position', [20 20 120 60], ...
            'SimulationMode', 'Continuous');
    else
        set_param(mdl, 'SolverType', 'Fixed-step', 'Solver', 'FixedStepDiscrete', ...
            'FixedStep', num2str(Ts, '%.10g'), 'StopTime', num2str(stopT, '%.10g'));
        add_block('sps_lib/powergui', [mdl '/powergui'], 'Position', [20 20 120 60], ...
            'SimulationMode', 'Discrete', 'SampleTime', num2str(Ts, '%.10g'), ...
            'SolverType', 'Tustin/Backward Euler (TBE)', 'SPID', 'on', ...
            'DisableSnubberDevices', 'off', 'DisableRonSwitches', 'off', 'DisableVfSwitches', 'off');
    end

    % Controlled Voltage Source driven by Repeating Sequence Interpolated
    add_block('simulink/Sources/From Workspace', [mdl '/Vsrc_sig'], 'Position', [20 140 80 160], ...
        'VariableName', 'v_prof', 'Interpolate', 'on', 'OutputAfterFinalValue', 'Holding final value');
    add_block('sps_lib/Sources/Controlled Voltage Source', [mdl '/Vs'], 'Position', [100 160 135 205]);
    add_block('sps_lib/Utilities/Ground', [mdl '/Gnd'], 'Position', [105 260 125 280]);

    add_block('simulink/Sources/From Workspace', [mdl '/G_sig'], 'Position', [120 90 180 110], ...
        'VariableName', 'g_prof', 'Interpolate', 'off', 'OutputAfterFinalValue', 'Holding final value');

    if strcmp(kind, 'cont')
        add_block('sps_lib/Power Electronics/Detailed Thyristor', [mdl '/DUT'], 'Position', [220 145 275 190], ...
            'Ron', '0.4e-3', 'Lon', '1e-6', 'Vf', '0.8', 'IL', '0.6', 'Tq', '200e-6', ...
            'IC', '0', 'Rs', '1e5', 'Cs', 'inf', 'Measurements', 'on');
    elseif strcmp(kind, 'v1')
        add_block('Discrete_SCR_Tq_Lib_v1_SPS/Discrete_SCR_Tq_v1_SPS', [mdl '/DUT'], 'Position', [220 145 290 195], ...
            'Ron', '0.4e-3', 'Lon', '1e-6', 'Vf', '0.8', 'IL', '0.6', 'Tq', '200e-6', ...
            'IC', '0', 'Rs', '1e5', 'Cs', 'inf', 'Ts', num2str(Ts, '%.10g'));
    else
        add_block('Discrete_SCR_Tq_Lib_v2_Physics/Discrete_SCR_Tq_v2_Physics', [mdl '/DUT'], 'Position', [220 145 290 195], ...
            'Ron', '0.4e-3', 'Lon', '1e-6', 'Vf', '0.8', 'IL', '0.6', 'IH', '0.3', 'Tq', '200e-6', ...
            'Vrev_th', '0.0', 'k_lowVR', '1.3', 'Vrev_full', '50.0', 'dvdt_crit', '500e6', 'Vbo', 'inf', ...
            'IC', '0', 'Rs', '1e5', 'Cs', 'inf', 'Ts', num2str(Ts, '%.10g'));
    end

    add_block('sps_lib/Sensors and Measurements/Current Measurement', [mdl '/CM'], 'Position', [330 155 355 180]);
    add_block('sps_lib/Passives/Series RLC Branch', [mdl '/Load'], 'Position', [390 155 445 185], ...
        'BranchType', 'RL', 'Resistance', num2str(Rload), 'Inductance', num2str(Lload));

    add_block('simulink/Sinks/To Workspace', [mdl '/OutI'], 'Position', [420 80 470 100], 'VariableName', 'i_out', 'SaveFormat', 'Array');
    add_block('simulink/Sinks/To Workspace', [mdl '/OutT'], 'Position', [420 35 470 55], 'VariableName', 't_out', 'SaveFormat', 'Array');
    add_block('simulink/Sources/Clock', [mdl '/Clk'], 'Position', [360 35 380 55]);
    add_block('simulink/Sinks/To Workspace', [mdl '/OutM'], 'Position', [350 235 400 255], 'VariableName', 'm_out', 'SaveFormat', 'Array');

    add_line(mdl, 'Vsrc_sig/1', 'Vs/1');
    add_line(mdl, 'G_sig/1', 'DUT/1');
    add_line(mdl, 'Vs/RConn1', 'DUT/LConn1');
    add_line(mdl, 'DUT/RConn1', 'CM/LConn1');
    add_line(mdl, 'CM/RConn1', 'Load/LConn1');
    add_line(mdl, 'Load/RConn1', 'Vs/LConn1');
    add_line(mdl, 'Vs/LConn1', 'Gnd/LConn1');
    add_line(mdl, 'CM/1', 'OutI/1');
    add_line(mdl, 'Clk/1', 'OutT/1');
    add_line(mdl, 'DUT/1', 'OutM/1');

    assignin('base', 'v_prof', [vt(:), vv(:)]);
    assignin('base', 'g_prof', [gt(:), gv(:)]);

    so = sim(mdl, 'ReturnWorkspaceOutputs', 'on');
    res.t = so.get('t_out');
    res.i = so.get('i_out');
    m_out = so.get('m_out');
    if strcmp(kind, 'cont')
        res.recond = zeros(size(res.t));
    else
        res.state  = m_out(:, 3);
        res.tqprog = m_out(:, 4);
        res.recond = m_out(:, 5);
    end
    close_system(mdl, 0);
end
