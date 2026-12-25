%% batch_replace_scr_example.m
% Generic example script showing how to batch-replace SPS Detailed Thyristor blocks
% in any Simulink Discrete model with Discrete_SCR_Tq_v1_SPS or Discrete_SCR_Tq_v2_Physics.
% Usage: set targetModel, variant ('v1_SPS' or 'v2_Physics'), and linkMode ('linked' or 'standalone').

function batch_replace_scr_example(targetModel, variant, linkMode)
    if nargin < 1, error('Please provide targetModel name.'); end
    if nargin < 2, variant = 'v2_Physics'; end
    if nargin < 3, linkMode = 'standalone'; end

    if strcmp(variant, 'v1_SPS')
        libName = 'Discrete_SCR_Tq_Lib_v1_SPS_R2024a';
        blkPath = [libName '/Discrete_SCR_Tq_v1_SPS'];
    else
        libName = 'Discrete_SCR_Tq_Lib_v2_Physics_R2024a';
        blkPath = [libName '/Discrete_SCR_Tq_v2_Physics'];
    end

    load_system(libName);
    load_system(targetModel);

    thys = find_system(targetModel, 'LookUnderMasks', 'all', 'FollowLinks', 'off', ...
        'ReferenceBlock', 'spsDetailedThyristorLib/Detailed Thyristor');
    fprintf('Found %d Detailed Thyristor blocks in %s\n', length(thys), targetModel);

    for k = 1:length(thys)
        oldB   = thys{k};
        parent = get_param(oldB, 'Parent');
        bname  = get_param(oldB, 'Name');
        pos    = get_param(oldB, 'Position');
        orient = get_param(oldB, 'Orientation');

        % Preserve original block parameter expressions
        ronExpr = get_param(oldB, 'Ron');
        lonExpr = get_param(oldB, 'Lon');
        vfExpr  = get_param(oldB, 'Vf');
        ilExpr  = get_param(oldB, 'IL');
        tqExpr  = get_param(oldB, 'Tq');
        icExpr  = get_param(oldB, 'IC');
        rsExpr  = get_param(oldB, 'Rs');
        csExpr  = get_param(oldB, 'Cs');

        replace_block(parent, 'Name', bname, blkPath, 'noprompt');
        newB = [parent '/' bname];
        set_param(newB, 'Position', pos, 'Orientation', orient, ...
            'Ron', ronExpr, 'Lon', lonExpr, 'Vf', vfExpr, 'IL', ilExpr, ...
            'Tq', tqExpr, 'IC', icExpr, 'Rs', rsExpr, 'Cs', csExpr, 'Ts', 'Simparam.Ts');

        if strcmp(variant, 'v2_Physics')
            set_param(newB, 'IH', '0.3', 'Vrev_th', '0.0', 'k_lowVR', '1.3', ...
                'Vrev_full', '50.0', 'dvdt_crit', '500e6', 'Vbo', 'inf');
        end
        if strcmp(linkMode, 'standalone')
            set_param(newB, 'LinkStatus', 'none');
        end

        ph = get_param(newB, 'PortHandles');
        assert(get_param(ph.Inport(1),'Line') ~= -1 && ...
               get_param(ph.LConn(1),'Line')  ~= -1 && ...
               get_param(ph.RConn(1),'Line')  ~= -1, ...
               'Broken port connection on %s', newB);
    end
    fprintf('Replaced %d blocks successfully (%s, %s).\n', length(thys), variant, linkMode);
end
