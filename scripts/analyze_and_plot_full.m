%% analyze_and_plot_full.m
% Deep analysis of forced_comm_verify_data.mat + full 99..120 ms visualization
try
    workdir = fileparts(fileparts(mfilename('fullpath')));
    resDir  = fullfile(workdir, 'results');
    load(fullfile(resDir, 'forced_comm_verify_data.mat'));

    fid = fopen(fullfile(resDir, 'forced_comm_deep_analysis.txt'), 'w');
    fprintf(fid, '=== FORCED COMMUTATION DEEP ANALYSIS ===\n');

    for c = {resBase, resV1, resV2}
        r = c{1};
        t = r.t;
        i4_1 = find(r.m1_v == 4, 1, 'first'); i5_1 = find(r.m1_v == 5, 1, 'first');
        i4_2 = find(r.m2_v == 4, 1, 'first'); i5_2 = find(r.m2_v == 5, 1, 'first');
        t4_1 = r.m1_t(i4_1); t5_1 = r.m1_t(i5_1);
        t4_2 = r.m2_t(i4_2); t5_2 = r.m2_t(i5_2);

        fprintf(fid, '\n------------------------------------------------------------\n');
        fprintf(fid, 'MODEL: %s (StopTime=%.3f s, SimTime=%.2f s)\n', r.label, t(end), r.elapsed);
        fprintf(fid, '  Branch1: S4=%.6f s -> S5=%.6f s (dur=%.3f ms)\n', t4_1, t5_1, (t5_1-t4_1)*1e3);
        fprintf(fid, '  Branch2: S4=%.6f s -> S5=%.6f s (dur=%.3f ms)\n', t4_2, t5_2, (t5_2-t4_2)*1e3);
        fprintf(fid, '  Branch1 vs Branch2 S5 delta: %.3f ms\n', (t5_1 - t5_2)*1e3);

        ms4 = (t >= min(t4_1, t4_2)) & (t < max(t5_1, t5_2));
        ma5_1 = (t >= t5_1);
        ma5_2 = (t >= t5_2);
        fprintf(fid, '  Peak |i_scr| during S4: Branch1=[%.2f %.2f %.2f] A | Branch2=[%.2f %.2f %.2f] A\n', ...
            max(abs(r.iscr1(ms4,:))), max(abs(r.iscr2(ms4,:))));
        fprintf(fid, '  Peak |i_scr| after own S5: Branch1=[%.4f %.4f %.4f] A | Branch2=[%.4f %.4f %.4f] A\n', ...
            max(abs(r.iscr1(ma5_1,:))), max(abs(r.iscr2(ma5_2,:))));

        % Last time |i_scr| > 0.6 A during S4 (per phase)
        ts4 = t(ms4);
        for cab = 1:2
            if cab == 1, isc = r.iscr1(ms4,:); t5 = t5_1; vsc = r.vscr1;
            else,        isc = r.iscr2(ms4,:); t5 = t5_2; vsc = r.vscr2; end
            last_str = '';
            for p = 1:3
                ix = find(abs(isc(:,p)) > 0.6, 1, 'last');
                if isempty(ix)
                    last_str = [last_str sprintf('P%d=NONE ', p)]; %#ok<AGROW>
                else
                    last_str = [last_str sprintf('P%d=%.6fs(%.2fms before S5) ', p, ts4(ix), (t5-ts4(ix))*1e3)]; %#ok<AGROW>
                end
            end
            fprintf(fid, '  Branch%d last |i_scr|>0.6A: %s\n', cab, last_str);
            % Check turnoff_ready duration & max value
            if cab == 1, rdy = squeeze(r.rdy1); tqc = norm_n3(r.tqcnt1, length(t)); phr = norm_n3(r.phrdy1, length(t)); vrv = norm_n3(r.vrev1, length(t));
            else,        rdy = squeeze(r.rdy2); tqc = norm_n3(r.tqcnt2, length(t)); phr = norm_n3(r.phrdy2, length(t)); vrv = norm_n3(r.vrev2, length(t)); end
            ir = find(rdy > 0.5);
            if ~isempty(ir)
                fprintf(fid, '  Branch%d turnoff_ready==1: first=%.6fs, last=%.6fs, samples=%d\n', cab, t(ir(1)), t(ir(end)), length(ir));
            end
            i_bef = find(t >= t5 - 40e-6, 1, 'first');
            fprintf(fid, '  Branch%d @(t5-40us): phrdy=[%g %g %g], tqcnt=[%g %g %g], vrev=[%.1f %.1f %.1f]V\n', ...
                cab, phr(i_bef,:), tqc(i_bef,:), vrv(i_bef,:));
        end

        % SyncAND info
        isy = find(r.ms_sync > 0.5);
        fprintf(fid, '  sync_and_signal==1 samples: %d\n', length(isy));

        % Per-SCR state analysis for v1/v2
        if ~isempty(r.scr_states{1,1})
            fprintf(fid, '  Per-SCR Branch1 analysis (sampled at 1us):\n');
            for j = 1:6
                st = r.scr_states{1,j};
                s4_st = st(ms4);
                a5_st = st(ma5_1);
                if strcmp(r.label, 'v1_SPS')
                    n_rec = sum((s4_st(1:end-1)==2) & (s4_st(2:end)==1));
                    ion_last = find(s4_st == 1, 1, 'last');
                    n_on_a5 = sum(a5_st == 1);
                    n_tq_a5 = sum(a5_st == 2);
                else
                    n_rec = sum((s4_st(1:end-1)~=4) & (s4_st(2:end)==4));
                    ion_last = find((s4_st==1)|(s4_st==2)|(s4_st==4), 1, 'last');
                    n_on_a5 = sum((a5_st==1)|(a5_st==2)|(a5_st==4));
                    n_tq_a5 = sum(a5_st == 3);
                end
                t_last = -1; if ~isempty(ion_last), t_last = ts4(ion_last); end
                % First time SCR entered permanent OFF (state==0) near end of S4
                i_not0 = find(st(t < t5_1) ~= 0, 1, 'last');
                t_recov_done = -1; if ~isempty(i_not0), t_recov_done = t(i_not0); end
                fprintf(fid, '    SCR%d: recond_S4=%4d | last_ON=%.6fs | last_notOFF=%.6fs (margin=%.3fms) | afterS5 ON=%d TQ=%d\n', ...
                    j, n_rec, t_last, t_recov_done, (t5_1-t_recov_done)*1e3, n_on_a5, n_tq_a5);
            end
        end
    end
    fclose(fid);
    type(fullfile(resDir, 'forced_comm_deep_analysis.txt'));

    %% ---- Full-Window Comparison Figure (99 .. 120 ms) ----
    t_lo = 0.099; t_hi = 0.120;
    fig = figure('Visible', 'off', 'Position', [40 40 1400 980], 'Color', 'w');

    % Row 1: Branch1 i_scr (full 99..120ms)
    subplot(4,3,1); plot_w(resBase.t, resBase.iscr1, t_lo, t_hi); title('Baseline: Branch1 i_{SCR} (A)'); ylabel('Current (A)');
    subplot(4,3,2); plot_w(resV1.t,   resV1.iscr1,   t_lo, t_hi); title('v1 (SPS): Branch1 i_{SCR} (A)');
    subplot(4,3,3); plot_w(resV2.t,   resV2.iscr1,   t_lo, t_hi); title('v2 (Phys): Branch1 i_{SCR} (A)');

    % Row 2: Branch1 v_scr (full 99..120ms)
    subplot(4,3,4); plot_w(resBase.t, resBase.vscr1, t_lo, t_hi); title('Baseline: Branch1 v_{SCR} (V)'); ylabel('Voltage (V)');
    subplot(4,3,5); plot_w(resV1.t,   resV1.vscr1,   t_lo, t_hi); title('v1 (SPS): Branch1 v_{SCR} (V)');
    subplot(4,3,6); plot_w(resV2.t,   resV2.vscr1,   t_lo, t_hi); title('v2 (Phys): Branch1 v_{SCR} (V)');

    % Row 3: Branch1 tq_cnt_abc (0..6 ticks)
    subplot(4,3,7); plot_w(resBase.t, norm_n3(resBase.tqcnt1, length(resBase.t)), t_lo, t_hi); title('Baseline: Branch1 tq\_cnt (ticks)'); ylabel('Ticks (40\mus)'); ylim([-0.5 7]);
    subplot(4,3,8); plot_w(resV1.t,   norm_n3(resV1.tqcnt1,   length(resV1.t)),   t_lo, t_hi); title('v1 (SPS): Branch1 tq\_cnt (ticks)'); ylim([-0.5 7]);
    subplot(4,3,9); plot_w(resV2.t,   norm_n3(resV2.tqcnt1,   length(resV2.t)),   t_lo, t_hi); title('v2 (Phys): Branch1 tq\_cnt (ticks)'); ylim([-0.5 7]);

    % Row 4: Mode1, Mode2 & Zoomed S4->S5 transition markers
    subplot(4,3,10); plot_modes(resBase, t_lo, t_hi); title('Baseline: Mode1 & Mode2'); ylabel('State');
    subplot(4,3,11); plot_modes(resV1,   t_lo, t_hi); title('v1 (SPS): Mode1 & Mode2');
    subplot(4,3,12); plot_modes(resV2,   t_lo, t_hi); title('v2 (Phys): Mode1 & Mode2');

    exportgraphics(fig, fullfile(resDir, 'forced_comm_fullwindow.png'), 'Resolution', 150);
    close(fig);

    %% ---- Zoomed Final Turn-off Window for v1 & v2 ----
    fig2 = figure('Visible', 'off', 'Position', [40 40 1300 720], 'Color', 'w');
    subplot(2,2,1); plot_w(resV1.t, resV1.iscr1, 0.111, 0.115); xline(0.11344, 'k--', 'S5=113.44ms'); title('v1 (SPS) Zoom: Branch1 i_{SCR} (111-115 ms)'); ylabel('A');
    subplot(2,2,2); plot_w(resV1.t, resV1.vscr1, 0.111, 0.115); xline(0.11344, 'k--', 'S5=113.44ms'); title('v1 (SPS) Zoom: Branch1 v_{SCR} (111-115 ms)'); ylabel('V');
    subplot(2,2,3); plot_w(resV2.t, resV2.iscr1, 0.114, 0.118); xline(0.11676, 'k--', 'S5=116.76ms'); title('v2 (Phys) Zoom: Branch1 i_{SCR} (114-118 ms)'); xlabel('Time (ms)'); ylabel('A');
    subplot(2,2,4); plot_w(resV2.t, resV2.vscr1, 0.114, 0.118); xline(0.11676, 'k--', 'S5=116.76ms'); title('v2 (Phys) Zoom: Branch1 v_{SCR} (114-118 ms)'); xlabel('Time (ms)'); ylabel('V');
    exportgraphics(fig2, fullfile(resDir, 'forced_comm_turnoff_zoom.png'), 'Resolution', 150);
    close(fig2);

    fprintf('=== ANALYZE_AND_PLOT_FULL DONE ===\n');
catch ME
    fprintf(2, 'ERROR: %s\n', getReport(ME, 'extended'));
    exit(1);
end

function y = norm_n3(x, N)
    x = squeeze(x);
    if size(x,1) ~= N && size(x,2) == N
        y = x.';
    else
        y = x;
    end
end

function plot_w(t, y, tlo, thi)
    m = (t >= tlo) & (t <= thi);
    plot(t(m)*1e3, y(m,:), 'LineWidth', 1.0);
    xlim([tlo thi]*1e3); grid on;
end

function plot_modes(r, tlo, thi)
    stairs(r.m1_t*1e3, r.m1_v, 'b-', 'LineWidth', 1.4); hold on;
    stairs(r.m2_t*1e3, r.m2_v, 'r--', 'LineWidth', 1.2);
    xlim([tlo thi]*1e3); ylim([1.5 5.5]); grid on;
    xlabel('Time (ms)');
    legend('Branch1 Mode','Branch2 Mode','Location','southeast');
end
