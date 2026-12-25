%% test_sps_switch_topo2.m - Test finite-Rs IdealSwitch + Diode + Lon topologies in Discrete TBE SPID=on
try
    workdir = fileparts(fileparts(mfilename('fullpath')));
    cd(workdir);
    load_system('sps_lib');
    load_system('simulink');
    Ts = 1e-7;

    % Test cases:
    % 1: IdealSwitch(Rs=5e4) + Diode(Rs=5e4) [total 1e5] + L=1e-6
    % 2: IdealSwitch(Rs=5e4) + Diode(Rs=5e4) + (L=1e-6 || Rd=1e3)
    % 3: IdealSwitch(Rs=5e4) + Diode(Rs=5e4) [Lon=0 B-lite]
    % 4: DetailedThyristor(Lon=0, Rs=1e5) + L=1e-6
    % 5: DetailedThyristor(Lon=0, Rs=1e5) [B-lite]
    % Also test chopping 0.3 A (unlatched turn-off) with a 0.3 A test pulse!

    descs = { ...
        'IdealSwitch(Rs=50k) + Diode(Rs=50k) + L(1uH)', ...
        'IdealSwitch(Rs=50k) + Diode(Rs=50k) + (L(1uH)||Rd(1k))', ...
        'IdealSwitch(Rs=50k) + Diode(Rs=50k) [Lon=0]', ...
        'DetailedThyristor(Lon=0,Rs=100k) + L(1uH)', ...
        'DetailedThyristor(Lon=0,Rs=100k) [Lon=0]', ...
        'IdealSwitch(Rs=50k) + Diode(Rs=50k) + (L(1uH)||Rd(100))'};

    for mode = 1:6
        for chop = 0:1 % 0=normal sine natural off, 1=chop at 0.3A
            if chop == 1 && (mode == 4 || mode == 5)
                continue; % built-in thyristor cannot chop positive current
            end
            mdl = sprintf('tmp_t2_m%d_c%d', mode, chop);
            if bdIsLoaded(mdl), close_system(mdl, 0); end
            new_system(mdl);
            set_param(mdl, 'SolverType', 'Fixed-step', 'Solver', 'FixedStepDiscrete', ...
                'FixedStep', num2str(Ts), 'StopTime', '2e-3');
            add_block('sps_lib/powergui', [mdl '/powergui'], 'Position', [20 20 120 60], ...
                'SimulationMode', 'Discrete', 'SampleTime', num2str(Ts), ...
                'SolverType', 'Tustin/Backward Euler (TBE)', 'SPID', 'on', ...
                'DisableSnubberDevices', 'off', 'DisableRonSwitches', 'off', 'DisableVfSwitches', 'off');

            if chop == 0
                add_block('sps_lib/Sources/AC Voltage Source', [mdl '/Vs'], 'Position', [40 160 70 210], ...
                    'Amplitude', '100', 'Phase', '0', 'Frequency', '500');
                add_block('sps_lib/Passives/Series RLC Branch', [mdl '/Rload'], 'Position', [440 150 500 180], ...
                    'BranchType', 'RL', 'Resistance', '10', 'Inductance', '10e-6');
                add_block('simulink/Sources/Pulse Generator', [mdl '/G'], 'Position', [100 80 130 110], ...
                    'PulseType', 'Time based', 'Period', '2e-3', 'PulseWidth', '15', 'PhaseDelay', '1e-4', 'Amplitude', '1');
            else
                % DC 10V / 33 ohm -> ~0.28 A (< IL=0.6 A), chop gate off at 0.3 ms!
                add_block('sps_lib/Sources/DC Voltage Source', [mdl '/Vs'], 'Position', [40 160 70 210], ...
                    'Amplitude', '10');
                add_block('sps_lib/Passives/Series RLC Branch', [mdl '/Rload'], 'Position', [440 150 500 180], ...
                    'BranchType', 'RL', 'Resistance', '33', 'Inductance', '10e-6');
                add_block('simulink/Sources/Pulse Generator', [mdl '/G'], 'Position', [100 80 130 110], ...
                    'PulseType', 'Time based', 'Period', '2e-3', 'PulseWidth', '10', 'PhaseDelay', '1e-4', 'Amplitude', '1');
            end
            add_block('sps_lib/Utilities/Ground', [mdl '/Gnd'], 'Position', [45 270 65 290]);
            add_block('sps_lib/Sensors and Measurements/Current Measurement', [mdl '/CM'], 'Position', [380 145 405 170]);
            add_block('sps_lib/Sensors and Measurements/Voltage Measurement', [mdl '/VM'], 'Position', [225 275 250 300]);
            add_block('simulink/Sinks/To Workspace', [mdl '/Iout'], 'Position', [460 80 510 100], 'VariableName', 'i_sw', 'SaveFormat', 'Array');
            add_block('simulink/Sinks/To Workspace', [mdl '/Vout'], 'Position', [460 275 510 295], 'VariableName', 'v_sw', 'SaveFormat', 'Array');
            add_line(mdl, 'CM/1', 'Iout/1');
            add_line(mdl, 'VM/1', 'Vout/1');

            if mode == 4 || mode == 5
                add_block('sps_lib/Power Electronics/Detailed Thyristor', [mdl '/TH'], 'Position', [180 140 230 175], ...
                    'Ron', '0.4e-3', 'Lon', '0', 'Vf', '0.8', 'IL', '0', 'Tq', '0', 'IC', '0', 'Rs', '1e5', 'Cs', 'inf', 'Measurements', 'off');
                add_line(mdl, 'G/1', 'TH/1');
                add_line(mdl, 'Vs/RConn1', 'TH/LConn1');
                add_line(mdl, 'Vs/RConn1', 'VM/LConn1');
                if mode == 4
                    add_block('sps_lib/Passives/Series RLC Branch', [mdl '/Lon'], 'Position', [290 145 330 175], ...
                        'BranchType', 'L', 'Inductance', '1e-6');
                    add_line(mdl, 'TH/RConn1', 'Lon/LConn1');
                    add_line(mdl, 'Lon/RConn1', 'CM/LConn1');
                else
                    add_line(mdl, 'TH/RConn1', 'CM/LConn1');
                end
            else
                add_block('sps_lib/Power Electronics/Ideal Switch', [mdl '/SW'], 'Position', [150 140 195 175], ...
                    'Ron', '1e-6', 'Lon', '0', 'IC', '0', 'Rs', '5e4', 'Cs', 'inf', 'Measurements', 'off');
                add_block('sps_lib/Power Electronics/Diode', [mdl '/D'], 'Position', [220 140 265 175], ...
                    'Ron', '0.4e-3', 'Lon', '0', 'Vf', '0.8', 'IC', '0', 'Rs', '5e4', 'Cs', 'inf', 'Measurements', 'off');
                add_line(mdl, 'G/1', 'SW/1');
                add_line(mdl, 'Vs/RConn1', 'SW/LConn1');
                add_line(mdl, 'Vs/RConn1', 'VM/LConn1');
                add_line(mdl, 'SW/RConn1', 'D/LConn1');
                if mode == 1
                    add_block('sps_lib/Passives/Series RLC Branch', [mdl '/Lon'], 'Position', [295 145 335 175], ...
                        'BranchType', 'L', 'Inductance', '1e-6');
                    add_line(mdl, 'D/RConn1', 'Lon/LConn1');
                    add_line(mdl, 'Lon/RConn1', 'CM/LConn1');
                elseif mode == 2 || mode == 6
                    rd = '1000'; if mode == 6, rd = '100'; end
                    add_block('sps_lib/Passives/Series RLC Branch', [mdl '/Lon'], 'Position', [295 145 335 175], ...
                        'BranchType', 'L', 'Inductance', '1e-6');
                    add_block('sps_lib/Passives/Series RLC Branch', [mdl '/Rd'], 'Position', [295 190 335 210], ...
                        'BranchType', 'R', 'Resistance', rd);
                    add_line(mdl, 'D/RConn1', 'Lon/LConn1');
                    add_line(mdl, 'D/RConn1', 'Rd/LConn1');
                    add_line(mdl, 'Lon/RConn1', 'CM/LConn1');
                    add_line(mdl, 'Rd/RConn1', 'CM/LConn1');
                else
                    add_line(mdl, 'D/RConn1', 'CM/LConn1');
                end
            end
            add_line(mdl, 'CM/LConn1', 'VM/LConn2');
            add_line(mdl, 'CM/RConn1', 'Rload/LConn1');
            add_line(mdl, 'Rload/RConn1', 'Vs/LConn1');
            add_line(mdl, 'Vs/LConn1', 'Gnd/LConn1');

            tag = 'NORM'; if chop == 1, tag = 'CHOP_0.28A'; end
            try
                t0 = tic;
                so = sim(mdl, 'ReturnWorkspaceOutputs', 'on');
                i_sw = so.get('i_sw'); v_sw = so.get('v_sw');
                fprintf('PASS [M%d %s] %.2fs | %s | I=[%.4f, %.4f] A | V=[%.2f, %.2f] V | endI=%.3e\n', ...
                    mode, tag, toc(t0), descs{mode}, min(i_sw), max(i_sw), min(v_sw), max(v_sw), i_sw(end));
            catch ME
                fprintf('FAIL [M%d %s] %s | %s\n', mode, tag, descs{mode}, strrep(ME.message, newline, ' '));
            end
            close_system(mdl, 0);
        end
    end
    close_system('sps_lib', 0);
    fprintf('=== TEST_SPS_SWITCH_TOPO2 DONE ===\n');
catch ME
    fprintf(2, 'ERROR: %s\n', getReport(ME, 'extended'));
    exit(1);
end
