function AutoTransformer_GUI()
    % AUTO TRANSFORMER GUI
    % Solution Interface for Problem 2.22 in EE301 Course
    % This script retrieves data from a two-winding transformer and
    % calculates autotransformer performance.
    
    % --- 1. MAIN WINDOW DESIGN CODE ---
    fig = figure('Name', 'Auto-Transformer Analysis Tool', ...
                 'NumberTitle', 'off', ...
                 'Position', [200, 200, 600, 500], ... % x, y, width, height
                 'MenuBar', 'none', ...
                 'ToolBar', 'none', ...
                 'Resize', 'off', ...
                 'Color', [0.95 0.95 0.95]);

    % Title
    uicontrol(fig, 'Style', 'text', 'String', 'Auto-Transformer Conversion Analysis', ...
              'Position', [50, 450, 500, 30], ...
              'FontSize', 14, 'FontWeight', 'bold', ...
              'BackgroundColor', [0.95 0.95 0.95], 'ForegroundColor', [0 0.4 0.8]);

    % --- 2. INPUT PANEL ---
    panelInput = uipanel(fig, 'Title', 'Transformer Parameters', ...
                         'Position', [0.05 0.55 0.4 0.35], ...
                         'FontSize', 10, 'FontWeight', 'bold', ...
                         'BackgroundColor', 'white');

    % Rated Power (kVA)
    uicontrol(panelInput, 'Style', 'text', 'String', 'Rated Power (kVA):', ...
              'Position', [10, 110, 140, 20], 'HorizontalAlignment', 'left', 'BackgroundColor', 'white');
    editS = uicontrol(panelInput, 'Style', 'edit', 'String', '10', ...
                      'Position', [160, 110, 80, 25]);

    % Primary Voltage (V1)
    uicontrol(panelInput, 'Style', 'text', 'String', 'Primary Voltage (V):', ...
              'Position', [10, 80, 140, 20], 'HorizontalAlignment', 'left', 'BackgroundColor', 'white');
    editV1 = uicontrol(panelInput, 'Style', 'edit', 'String', '2300', ...
                       'Position', [160, 80, 80, 25]);

    % Secondary Voltage (V2)
    uicontrol(panelInput, 'Style', 'text', 'String', 'Secondary Voltage (V):', ...
              'Position', [10, 50, 140, 20], 'HorizontalAlignment', 'left', 'BackgroundColor', 'white');
    editV2 = uicontrol(panelInput, 'Style', 'edit', 'String', '230', ...
                       'Position', [160, 50, 80, 25]);

    % Efficiency (eta)
    uicontrol(panelInput, 'Style', 'text', 'String', 'Efficiency (0-1):', ...
              'Position', [10, 20, 140, 20], 'HorizontalAlignment', 'left', 'BackgroundColor', 'white');
    editEta = uicontrol(panelInput, 'Style', 'edit', 'String', '0.97', ...
                        'Position', [160, 20, 80, 25]);

    % --- 3. CALCULATE BUTTON ---
    btnCalc = uicontrol(fig, 'Style', 'pushbutton', 'String', 'CALCULATE', ...
                        'Position', [50, 230, 200, 35], ...
                        'FontSize', 11, 'FontWeight', 'bold', ...
                        'BackgroundColor', [0.2 0.6 1.0], 'ForegroundColor', 'white', ...
                        'Callback', @calculateCallback);

    % --- 4. OUTPUT PANEL ---
    panelOutput = uipanel(fig, 'Title', 'Analysis Results', ...
                          'Position', [0.5 0.55 0.45 0.35], ...
                          'FontSize', 10, 'FontWeight', 'bold', ...
                          'BackgroundColor', 'white');

    % New Power Label
    lblSAuto = uicontrol(panelOutput, 'Style', 'text', 'String', 'New Capacity: - kVA', ...
                         'Position', [10, 100, 200, 20], ...
                         'HorizontalAlignment', 'left', 'FontSize', 10, 'BackgroundColor', 'white');
    
    % Gain Ratio Label
    lblRatio = uicontrol(panelOutput, 'Style', 'text', 'String', 'Power Increase: - times', ...
                         'Position', [10, 70, 200, 20], ...
                         'HorizontalAlignment', 'left', 'FontSize', 10, 'BackgroundColor', 'white', ...
                         'ForegroundColor', [0.8 0 0]);

    % New Efficiency Label
    lblEtaAuto = uicontrol(panelOutput, 'Style', 'text', 'String', 'New Efficiency: -', ...
                           'Position', [10, 40, 200, 20], ...
                           'HorizontalAlignment', 'left', 'FontSize', 10, 'BackgroundColor', 'white', ...
                           'ForegroundColor', [0 0.5 0]);

    % --- 5. VISUALIZATION AREA ---
    ax = axes(fig, 'Position', [0.1 0.1 0.8 0.3]);
    title(ax, 'Power Capacity Comparison');
    ylabel(ax, 'Apparent Power (kVA)');
    grid(ax, 'on');
    
    % --- CALLBACK FUNCTION ---
    function calculateCallback(~, ~)
        % 1. Get Data
        try
            S_2w = str2double(editS.String);
            V1 = str2double(editV1.String);
            V2 = str2double(editV2.String);
            eta_2w = str2double(editEta.String);
            
            % Error Checking
            if isnan(S_2w) || isnan(V1) || isnan(V2) || isnan(eta_2w)
                errordlg('Please enter valid numeric values for all fields.', 'Input Error');
                return;
            end
            if eta_2w <= 0 || eta_2w > 1
                errordlg('Efficiency value must be between 0 and 1.', 'Efficiency Error');
                return;
            end

            % 2. Calculations
            % Loss Calculation (P_loss is considered constant)
            % P_out = S_2w (since PF=1)
            P_loss = S_2w * ((1/eta_2w) - 1);

            % Auto-Transformer Capacity (Assuming maximum gain configuration)
            V_common = max(V1, V2);
            V_series = min(V1, V2);
            gain_factor = 1 + (V_common / V_series);
            S_auto = S_2w * gain_factor;

            % New Efficiency
            P_out_auto = S_auto; % PF=1
            eta_auto = P_out_auto / (P_out_auto + P_loss);

            % 3. Print Results
            lblSAuto.String = sprintf('New Capacity: %.2f kVA', S_auto);
            lblRatio.String = sprintf('Power Increase: %.2f times', gain_factor);
            lblEtaAuto.String = sprintf('New Efficiency: %.4f (%%% .2f)', eta_auto, eta_auto*100);

            % 4. Update Graph
            bar(ax, [1, 2], [S_2w, S_auto], 'FaceColor', [0.2 0.6 1.0]);
            set(ax, 'XTickLabel', {'Two-Winding', 'Auto-Transformer'});
            title(ax, sprintf('Power Increase: %d kVA -> %d kVA', round(S_2w), round(S_auto)));
            grid(ax, 'on');
            
        catch
            errordlg('An error occurred during calculation.', 'Error');
        end
    end
end