function results = flyby_gui_v3(v_inf_in_ICRF, v_inf_out_ICRF, planet_name, min_alt_km)

% ARO 3090 Student 1 - Planetary Flyby.

    % Default test values if launched with no arguments
    if nargin < 1 || isempty(v_inf_in_ICRF)
        v_inf_in_ICRF = [5.2000; 2.8000; 1.0583];
    end
    if nargin < 2 || isempty(v_inf_out_ICRF)
        v_inf_out_ICRF = [3.1000; 5.0000; 1.1790];
    end
    if nargin < 3 || isempty(planet_name)
        planet_name = 'Jupiter';
    end
    if nargin < 4 || isempty(min_alt_km)
        min_alt_km = 10000;
    end

    results = compute_flyby_core(planet_name, v_inf_in_ICRF, v_inf_out_ICRF, min_alt_km);

    % --- Color (Blue, Teal, Purple, Orange + Clean Slate/White) ---
    cBg      = [0.95 0.96 0.98];
    cCard    = [1.00 1.00 1.00];
    cHeader  = [0.11 0.19 0.35]; % Deep Navy-Blue
    cBlue    = [0.12 0.45 0.78]; % Primary Blue
    cTeal    = [0.05 0.58 0.56]; % Teal accent
    cPurple  = [0.45 0.25 0.68]; % Purple accent
    cOrange  = [0.90 0.45 0.10]; % Orange highlight
    cPassBg  = [0.85 0.96 0.91];
    cPassFg  = [0.04 0.45 0.26];
    cFailBg  = [0.99 0.88 0.88];
    cFailFg  = [0.75 0.12 0.15];

    % --- Main Window ---
    fig = figure('Name', 'ARO 3090 | Student 1 - Planetary Flyby Analyzer', ...
                 'NumberTitle', 'off', ...
                 'Position', [100, 70, 1220, 720], ...
                 'MenuBar', 'none', ...
                 'ToolBar', 'figure', ...
                 'Color', cBg, ...
                 'Resize', 'on');

    % --- Top Banner ---
    pBanner = uipanel('Parent', fig, 'BorderType', 'none', ...
                      'BackgroundColor', cHeader, ...
                      'Position', [0.00, 0.92, 1.00, 0.08]);

    uicontrol('Parent', pBanner, 'Style', 'text', ...
              'String', 'ARO 3090 ORBITAL MECHANICS  |  PLANETARY FLYBY ANALYZER (ICRF -> PCI)', ...
              'FontName', 'Times New Roman', 'FontSize', 14, 'FontWeight', 'bold', ...
              'ForegroundColor', [1 1 1], 'BackgroundColor', cHeader, ...
              'HorizontalAlignment', 'left', 'Units', 'normalized', ...
              'Position', [0.02, 0.18, 0.75, 0.62]);

    lblStatusBadge = uicontrol('Parent', pBanner, 'Style', 'text', ...
                               'String', 'STATUS: FEASIBLE', ...
                               'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold', ...
                               'ForegroundColor', cPassFg, 'BackgroundColor', cPassBg, ...
                               'Units', 'normalized', 'Position', [0.80, 0.20, 0.18, 0.60]);

    % --- Left Column Top: Input Card ---
    pIn = uipanel('Parent', fig, 'Title', '  1. Flyby Parameters & ICRF Inputs  ', ...
                  'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold', ...
                  'ForegroundColor', cHeader, 'BackgroundColor', cCard, ...
                  'Position', [0.015, 0.52, 0.36, 0.38]);

    planetList = {'Jupiter', 'Venus', 'Earth', 'Mars', 'Saturn', 'Mercury'};
    initIdx = find(strcmpi(planetList, planet_name), 1);
    if isempty(initIdx), initIdx = 1; end

    uicontrol('Parent', pIn, 'Style', 'text', 'String', 'Flyby Planet:', ...
              'FontName', 'Times New Roman', 'FontSize', 10.5, 'FontWeight', 'bold', ...
              'HorizontalAlignment', 'left', 'BackgroundColor', cCard, ...
              'Units', 'normalized', 'Position', [0.04, 0.81, 0.35, 0.11]);

    ddPlanet = uicontrol('Parent', pIn, 'Style', 'popupmenu', ...
                         'String', planetList, 'Value', initIdx, ...
                         'FontName', 'Times New Roman', 'FontSize', 10.5, ...
                         'Units', 'normalized', 'Position', [0.40, 0.82, 0.56, 0.11], ...
                         'Callback', @onPlanetChange);

    % Axis column headers
    cols = {'Vx [km/s]', 'Vy [km/s]', 'Vz [km/s]'};
    for c = 1:3
        uicontrol('Parent', pIn, 'Style', 'text', 'String', cols{c}, ...
                  'FontName', 'Times New Roman', 'FontSize', 9.5, 'FontWeight', 'bold', ...
                  'ForegroundColor', cBlue, 'BackgroundColor', cCard, ...
                  'Units', 'normalized', 'Position', [0.33 + (c-1)*0.21, 0.67, 0.19, 0.09]);
    end

    % v_inf_in row
    uicontrol('Parent', pIn, 'Style', 'text', 'String', 'v_inf,in (ICRF):', ...
              'FontName', 'Times New Roman', 'FontSize', 10, 'FontWeight', 'bold', ...
              'HorizontalAlignment', 'left', 'BackgroundColor', cCard, ...
              'Units', 'normalized', 'Position', [0.04, 0.54, 0.28, 0.10]);
    edInX = uicontrol('Parent', pIn, 'Style', 'edit', 'String', num2str(v_inf_in_ICRF(1), '%.4f'), ...
                      'FontName', 'Times New Roman', 'FontSize', 10, ...
                      'Units', 'normalized', 'Position', [0.33, 0.55, 0.19, 0.10]);
    edInY = uicontrol('Parent', pIn, 'Style', 'edit', 'String', num2str(v_inf_in_ICRF(2), '%.4f'), ...
                      'FontName', 'Times New Roman', 'FontSize', 10, ...
                      'Units', 'normalized', 'Position', [0.54, 0.55, 0.19, 0.10]);
    edInZ = uicontrol('Parent', pIn, 'Style', 'edit', 'String', num2str(v_inf_in_ICRF(3), '%.4f'), ...
                      'FontName', 'Times New Roman', 'FontSize', 10, ...
                      'Units', 'normalized', 'Position', [0.75, 0.55, 0.19, 0.10]);

    % v_inf_out row
    uicontrol('Parent', pIn, 'Style', 'text', 'String', 'v_inf,out (ICRF):', ...
              'FontName', 'Times New Roman', 'FontSize', 10, 'FontWeight', 'bold', ...
              'HorizontalAlignment', 'left', 'BackgroundColor', cCard, ...
              'Units', 'normalized', 'Position', [0.04, 0.40, 0.28, 0.10]);
    edOutX = uicontrol('Parent', pIn, 'Style', 'edit', 'String', num2str(v_inf_out_ICRF(1), '%.4f'), ...
                       'FontName', 'Times New Roman', 'FontSize', 10, ...
                       'Units', 'normalized', 'Position', [0.33, 0.41, 0.19, 0.10]);
    edOutY = uicontrol('Parent', pIn, 'Style', 'edit', 'String', num2str(v_inf_out_ICRF(2), '%.4f'), ...
                       'FontName', 'Times New Roman', 'FontSize', 10, ...
                       'Units', 'normalized', 'Position', [0.54, 0.41, 0.19, 0.10]);
    edOutZ = uicontrol('Parent', pIn, 'Style', 'edit', 'String', num2str(v_inf_out_ICRF(3), '%.4f'), ...
                       'FontName', 'Times New Roman', 'FontSize', 10, ...
                       'Units', 'normalized', 'Position', [0.75, 0.41, 0.19, 0.10]);

    % Min altitude row
    uicontrol('Parent', pIn, 'Style', 'text', 'String', 'Min Safe Altitude [km]:', ...
              'FontName', 'Times New Roman', 'FontSize', 10, 'FontWeight', 'bold', ...
              'HorizontalAlignment', 'left', 'BackgroundColor', cCard, ...
              'Units', 'normalized', 'Position', [0.04, 0.25, 0.46, 0.10]);
    edMinAlt = uicontrol('Parent', pIn, 'Style', 'edit', 'String', num2str(min_alt_km), ...
                         'FontName', 'Times New Roman', 'FontSize', 10, ...
                         'Units', 'normalized', 'Position', [0.54, 0.26, 0.40, 0.10]);

    % Action Buttons
    uicontrol('Parent', pIn, 'Style', 'pushbutton', 'String', 'Calculate & Update Plot', ...
              'FontName', 'Times New Roman', 'FontSize', 10.5, 'FontWeight', 'bold', ...
              'BackgroundColor', cBlue, 'ForegroundColor', [1 1 1], ...
              'Units', 'normalized', 'Position', [0.04, 0.05, 0.56, 0.14], ...
              'Callback', @onCalculate);

    uicontrol('Parent', pIn, 'Style', 'pushbutton', 'String', 'Random Valid Test', ...
              'FontName', 'Times New Roman', 'FontSize', 10, 'FontWeight', 'bold', ...
              'BackgroundColor', cTeal, 'ForegroundColor', [1 1 1], ...
              'Units', 'normalized', 'Position', [0.62, 0.05, 0.34, 0.14], ...
              'Callback', @onGenerateTest);

    % --- Left Column Bottom: Structured Data Table (Deliverable 3.2c) ---
    pOut = uipanel('Parent', fig, 'Title', '  2. Flyby Orbital Elements & Feasibility (PCI Frame)  ', ...
                   'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold', ...
                   'ForegroundColor', cHeader, 'BackgroundColor', cCard, ...
                   'Position', [0.015, 0.02, 0.36, 0.48]);

    tblResults = uitable('Parent', pOut, ...
                         'ColumnName', {'Parameter', 'Value', 'Units'}, ...
                         'ColumnWidth', {185, 145, 70}, ...
                         'RowName', [], ...
                         'FontName', 'Times New Roman', 'FontSize', 10, ...
                         'Units', 'normalized', 'Position', [0.03, 0.14, 0.94, 0.83]);

    uicontrol('Parent', pOut, 'Style', 'pushbutton', 'String', 'Export Results & Figure (.png / .csv)', ...
              'FontName', 'Times New Roman', 'FontSize', 10, 'FontWeight', 'bold', ...
              'BackgroundColor', cPurple, 'ForegroundColor', [1 1 1], ...
              'Units', 'normalized', 'Position', [0.03, 0.02, 0.94, 0.10], ...
              'Callback', @onExport);

    % --- Right Column: High-Quality 3D Geometry Plot ---
    pPlot = uipanel('Parent', fig, 'Title', '  3. 3D Planetary Flyby Geometry Plot (PCI Equatorial Frame)  ', ...
                    'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold', ...
                    'ForegroundColor', cHeader, 'BackgroundColor', cCard, ...
                    'Position', [0.39, 0.02, 0.595, 0.88]);

    ax = axes('Parent', pPlot, 'Position', [0.10, 0.11, 0.84, 0.81], ...
              'FontName', 'Times New Roman', 'FontSize', 10.5);

    % Populate UI immediately
    updateUI(results);

    %% --- Callbacks ---
    function onPlanetChange(~, ~)
        planets = get(ddPlanet, 'String');
        pName = planets{get(ddPlanet, 'Value')};
        if strcmpi(pName, 'Jupiter')
            set(edMinAlt, 'String', '10000');
        else
            set(edMinAlt, 'String', '500');
        end
        onCalculate();
    end

    function onGenerateTest(~, ~)
        % Generates two arbitrary equal-magnitude vectors (||v_inf|| = 6.0 km/s)
        v_mag = 6.0;
        u1 = randn(3,1); u1 = u1 / norm(u1);
        axis_rot = randn(3,1); axis_rot = axis_rot - dot(axis_rot, u1)*u1;
        axis_rot = axis_rot / norm(axis_rot);
        turn_rad = deg2rad(25 + 40*rand()); % 25 to 65 deg turn
        u2 = u1*cos(turn_rad) + cross(axis_rot, u1)*sin(turn_rad);

        v1 = v_mag * u1;
        v2 = v_mag * u2;
        set(edInX, 'String', num2str(v1(1), '%.4f'));
        set(edInY, 'String', num2str(v1(2), '%.4f'));
        set(edInZ, 'String', num2str(v1(3), '%.4f'));
        set(edOutX, 'String', num2str(v2(1), '%.4f'));
        set(edOutY, 'String', num2str(v2(2), '%.4f'));
        set(edOutZ, 'String', num2str(v2(3), '%.4f'));
        onCalculate();
    end

    function onCalculate(~, ~)
        try
            planets = get(ddPlanet, 'String');
            pName = planets{get(ddPlanet, 'Value')};
            v_in_ICRF = [str2double(get(edInX, 'String')); ...
                         str2double(get(edInY, 'String')); ...
                         str2double(get(edInZ, 'String'))];
            v_out_ICRF = [str2double(get(edOutX, 'String')); ...
                          str2double(get(edOutY, 'String')); ...
                          str2double(get(edOutZ, 'String'))];
            z_min = str2double(get(edMinAlt, 'String'));

            if any(isnan([v_in_ICRF; v_out_ICRF; z_min]))
                errordlg('Please enter valid numeric values in all fields.', 'Input Error');
                return;
            end

            results = compute_flyby_core(pName, v_in_ICRF, v_out_ICRF, z_min);
            updateUI(results);
        catch ME
            errordlg(ME.message, 'Calculation Error');
        end
    end

    function onExport(~, ~)
        baseName = sprintf('%s_Flyby_Deliverable32c', results.Planet);
        % Save high-DPI PNG of the 3D flyby plot
        fTemp = figure('Visible', 'off', 'Position', [100 100 900 680], 'Color', 'w');
        axTemp = axes('Parent', fTemp, 'FontName', 'Times New Roman', 'FontSize', 11);
        plot_flyby_3d(axTemp, results, cBlue, cTeal, cPurple, cOrange);
        print(fTemp, [baseName '.png'], '-dpng', '-r300');
        close(fTemp);

        % Save CSV table of orbital elements & parameters
        data = get(tblResults, 'Data');
        T = cell2table(data, 'VariableNames', {'Parameter', 'Value', 'Units'});
        writetable(T, [baseName '.csv']);

        msgbox(sprintf('Exported:\n1) %s.png (300 DPI plot)\n2) %s.csv (Parameter table)', ...
               baseName, baseName), 'Export Complete');
    end

    function updateUI(res)
        if res.Feasible
            set(lblStatusBadge, 'String', 'STATUS: FEASIBLE', ...
                'BackgroundColor', cPassBg, 'ForegroundColor', cPassFg);
        else
            set(lblStatusBadge, 'String', 'STATUS: INFEASIBLE', ...
                'BackgroundColor', cFailBg, 'ForegroundColor', cFailFg);
        end

        speedStr = 'PASS'; if ~res.Speed_Matched, speedStr = 'FAIL (>0.05 km/s)'; end
        altStr   = 'PASS'; if ~res.Altitude_Safe, altStr = 'FAIL (z_p < z_min)'; end

        tableData = {
            'Flyby Planet',               res.Planet,                                  '-';
            'Turning Angle (delta)',      sprintf('%.3f', res.Turning_Angle_deg),      'deg';
            'Mean v_inf',                 sprintf('%.4f', res.v_inf_mean_kms),         'km/s';
            '|v_inf,out - v_inf,in|',     sprintf('%.4f (%s)', res.v_inf_diff_kms, speedStr), 'km/s';
            'Gravity-Assist Delta-V',     sprintf('%.4f', res.DeltaV_eq_kms),          'km/s';
            'Semi-Major Axis (a)',        sprintf('%.2f', res.a_km),                   'km';
            'Eccentricity (e)',           sprintf('%.4f', res.e),                      '-';
            'Inclination (i, PCI)',       sprintf('%.3f', res.i_deg),                  'deg';
            'RAAN (Omega, PCI)',          sprintf('%.3f', res.RAAN_deg),               'deg';
            'Arg. of Periapsis (w, PCI)', sprintf('%.3f', res.ARGP_deg),               'deg';
            'Asymptote True Anom.',       sprintf('%.3f', res.nu_inf_deg),             'deg';
            'Periapsis Radius (r_p)',     sprintf('%.2f', res.r_p_km),                 'km';
            'Min Altitude (z_p)',         sprintf('%.2f (%s)', res.z_p_km, altStr),    'km';
            'Periapsis Speed (v_p)',      sprintf('%.4f', res.v_p_kms),                'km/s';
            'v_inf,in (PCI)',             sprintf('[%.3f, %.3f, %.3f]', res.v_inf_in_PCI),  'km/s';
            'v_inf,out (PCI)',            sprintf('[%.3f, %.3f, %.3f]', res.v_inf_out_PCI), 'km/s';
        };
        set(tblResults, 'Data', tableData);

        plot_flyby_3d(ax, res, cBlue, cTeal, cPurple, cOrange);
    end
end

%% Flyby Geometry Calculations
function results = compute_flyby_core(planet_name, v_inf_in_ICRF, v_inf_out_ICRF, min_alt_km)
    planet = get_planet_data(planet_name);

    % ICRF to PCI Transformation (J2000 pole angles)
    R_IC  = icrf2pci(planet.alpha, planet.delta);
    v_in  = R_IC * v_inf_in_ICRF(:);
    v_out = R_IC * v_inf_out_ICRF(:);

    v_in_mag   = norm(v_in);
    v_out_mag  = norm(v_out);
    v_inf_diff = abs(v_out_mag - v_in_mag);
    v_inf      = 0.5 * (v_in_mag + v_out_mag);

    % Turning angle
    cos_delta  = max(-1, min(1, dot(v_in, v_out) / (v_in_mag * v_out_mag)));
    delta_rad  = acos(cos_delta);
    delta_deg  = rad2deg(delta_rad);

    % Hyperbolic orbital elements (a, e, r_p, z_p)
    e          = 1 / sin(delta_rad / 2);
    a          = -planet.mu / (v_inf^2);
    r_p        = abs(a) * (e - 1);
    z_p        = r_p - planet.R;
    v_p        = sqrt(v_inf^2 + 2 * planet.mu / r_p);
    delta_v_eq = norm(v_out - v_in);
    nu_inf_deg = rad2deg(acos(-1 / e));

    % 3D Orientation in PCI Frame (i, RAAN, ARGP)
    h_vec = cross(v_in, v_out);
    if norm(h_vec) < 1e-12
        error('v_inf_in and v_inf_out are collinear; flyby plane is undefined.');
    end
    h_hat   = h_vec / norm(h_vec);
    inc_deg = rad2deg(acos(max(-1, min(1, h_hat(3)))));

    n_vec = cross([0; 0; 1], h_hat);
    if norm(n_vec) < 1e-10
        n_hat    = [1; 0; 0];
        RAAN_deg = 0;
    else
        n_hat    = n_vec / norm(n_vec);
        RAAN_deg = rad2deg(mod(atan2(n_hat(2), n_hat(1)), 2*pi));
    end

    e_vec = (v_out / v_out_mag) - (v_in / v_in_mag);
    e_hat = e_vec / norm(e_vec);
    if norm(n_vec) < 1e-10
        ARGP_deg = rad2deg(mod(atan2(e_hat(2), e_hat(1)), 2*pi));
    else
        ARGP_deg = rad2deg(mod(atan2(dot(cross(n_hat, e_hat), h_hat), dot(n_hat, e_hat)), 2*pi));
    end

    % Physical Feasibility Verification
    speed_ok = (v_inf_diff <= 0.05);
    alt_ok   = (z_p >= min_alt_km);
    feasible = speed_ok && alt_ok;

    results = struct( ...
        'Planet',            planet.name, ...
        'R_planet',          planet.R, ...
        'v_inf_in_PCI',      v_in, ...
        'v_inf_out_PCI',     v_out, ...
        'v_inf_mean_kms',    v_inf, ...
        'v_inf_diff_kms',    v_inf_diff, ...
        'Turning_Angle_deg', delta_deg, ...
        'DeltaV_eq_kms',     delta_v_eq, ...
        'a_km',              a, ...
        'e',                 e, ...
        'i_deg',             inc_deg, ...
        'RAAN_deg',          RAAN_deg, ...
        'ARGP_deg',          ARGP_deg, ...
        'nu_inf_deg',        nu_inf_deg, ...
        'r_p_km',            r_p, ...
        'z_p_km',            z_p, ...
        'v_p_kms',           v_p, ...
        'e_hat',             e_hat, ...
        'h_hat',             h_hat, ...
        'Speed_Matched',     speed_ok, ...
        'Altitude_Safe',     alt_ok, ...
        'Feasible',          feasible);
end

%% 3D visual
function plot_flyby_3d(ax, res, cBlue, cTeal, cPurple, cOrange)
    cla(ax);
    hold(ax, 'on');
    grid(ax, 'on');
    box(ax, 'on');
    axis(ax, 'equal');

    p_hat = res.e_hat;
    w_hat = res.h_hat;
    q_hat = cross(w_hat, p_hat);

    % Hyperbolic arc
    nu_inf = acos(-1 / res.e);
    nu_max = 0.82 * nu_inf;
    nu     = linspace(-nu_max, nu_max, 500);
    p_semi = abs(res.a_km) * (res.e^2 - 1);
    r_mag  = p_semi ./ (1 + res.e * cos(nu));
    r_pts  = (r_mag .* cos(nu)) .* p_hat + (r_mag .* sin(nu)) .* q_hat;

    scale = max(norm(r_pts(:,1)), 2.5 * res.R_planet);

    % Draw PCI Equatorial Reference Plane (subtle translucent disc)
    theta_disc = linspace(0, 2*pi, 80);
    r_disc = 0.95 * scale;
    fill3(ax, r_disc*cos(theta_disc), r_disc*sin(theta_disc), zeros(size(theta_disc)), ...
          [0.85 0.90 0.96], 'FaceAlpha', 0.25, 'EdgeColor', [0.65 0.72 0.82], 'LineStyle', ':');

    % Draw Planet Sphere (scaled visually if r_p >> R_planet)
    [sx, sy, sz] = sphere(36);
    R_draw = max(res.R_planet, 0.065 * scale);
    surf(ax, sx * R_draw, sy * R_draw, sz * R_draw, ...
         'FaceColor', cOrange, 'EdgeColor', 'none', 'FaceAlpha', 0.92);
    light('Parent', ax, 'Position', [1 1 1]);
    lighting(ax, 'gouraud');

    % Hyperbolic Trajectory Curve
    plot3(ax, r_pts(1,:), r_pts(2,:), r_pts(3,:), '-', 'Color', cBlue, 'LineWidth', 2.6);

    % Periapsis Marker & Radius Vector
    r_p_vec = res.r_p_km * p_hat;
    plot3(ax, [0 r_p_vec(1)], [0 r_p_vec(2)], [0 r_p_vec(3)], '--', 'Color', cOrange, 'LineWidth', 1.4);
    plot3(ax, r_p_vec(1), r_p_vec(2), r_p_vec(3), 'o', 'MarkerSize', 8, ...
          'MarkerFaceColor', cOrange, 'MarkerEdgeColor', 'k');

    % Incoming & Outgoing Asymptote Vectors
    u_in  = res.v_inf_in_PCI / norm(res.v_inf_in_PCI);
    u_out = res.v_inf_out_PCI / norm(res.v_inf_out_PCI);

    quiver3(ax, -0.85*scale*u_in(1), -0.85*scale*u_in(2), -0.85*scale*u_in(3), ...
            0.55*scale*u_in(1), 0.55*scale*u_in(2), 0.55*scale*u_in(3), 0, ...
            'Color', cTeal, 'LineWidth', 2.2, 'MaxHeadSize', 0.45);

    quiver3(ax, 0.30*scale*u_out(1), 0.30*scale*u_out(2), 0.30*scale*u_out(3), ...
            0.55*scale*u_out(1), 0.55*scale*u_out(2), 0.55*scale*u_out(3), 0, ...
            'Color', cPurple, 'LineWidth', 2.2, 'MaxHeadSize', 0.45);

    xlabel(ax, 'X_{PCI} [km]', 'FontName', 'Times New Roman', 'FontWeight', 'bold');
    ylabel(ax, 'Y_{PCI} [km]', 'FontName', 'Times New Roman', 'FontWeight', 'bold');
    zlabel(ax, 'Z_{PCI} [km]', 'FontName', 'Times New Roman', 'FontWeight', 'bold');
    title(ax, sprintf('%s Flyby Geometry (\\delta = %.2f^\\circ, e = %.2f, z_p = %.0f km)', ...
          res.Planet, res.Turning_Angle_deg, res.e, res.z_p_km), ...
          'FontName', 'Times New Roman', 'FontSize', 12, 'FontWeight', 'bold');

    legend(ax, {'PCI Equatorial Plane', [res.Planet ' (visual scale)'], ...
                'Hyperbolic Trajectory', 'Periapsis Line', 'Periapsis (r_p)', ...
                'Incoming v_{\infty,in}', 'Outgoing v_{\infty,out}'}, ...
           'FontName', 'Times New Roman', 'FontSize', 9, 'Location', 'northeast');

    view(ax, 38, 24);
    hold(ax, 'off');
end

%% --- J2000 Planetary Constants ---
function p = get_planet_data(name)
    switch lower(strtrim(name))
        case 'mercury'
            p = struct('name','Mercury', 'mu',2.2032e4,     'R',2439.7, 'alpha',281.0103, 'delta',61.4155);
        case 'venus'
            p = struct('name','Venus',   'mu',3.24859e5,    'R',6051.8, 'alpha',272.7600, 'delta',67.1600);
        case 'earth'
            p = struct('name','Earth',   'mu',3.9860044e5,  'R',6378.1, 'alpha',0.0000,   'delta',90.0000);
        case 'mars'
            p = struct('name','Mars',    'mu',4.282837e4,   'R',3396.2, 'alpha',317.6809, 'delta',52.8864);
        case 'jupiter'
            p = struct('name','Jupiter', 'mu',1.26686534e8, 'R',71492,  'alpha',268.0572, 'delta',64.4958);
        case 'saturn'
            p = struct('name','Saturn',  'mu',3.7931187e7,  'R',60268,  'alpha',40.5890,  'delta',83.5370);
        otherwise
            error('Unknown planet "%s".', name);
    end
end

function R_IC = icrf2pci(alpha, delta)
    z = [cosd(delta)*cosd(alpha); cosd(delta)*sind(alpha); sind(delta)];
    x = cross([0; 0; 1], z);
    if norm(x) < 1e-10
        x = [1; 0; 0];
    else
        x = x / norm(x);
    end
    y = cross(z, x);
    R_IC = [x.'; y.'; z.'];
end
