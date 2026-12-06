clc
clear
close all

%% TARGET ORBIT

T_Titan_days = 15.945;
T_Titan_seconds = T_Titan_days*24*3600;

mu_Saturn = 37931000;       % km^3/s^2
R_Saturn = 60270;           % km

r_p_target = 1222000;       % km from Saturn center
T_target = 10*T_Titan_seconds;

a_target = ...
    (mu_Saturn*(T_target/(2*pi))^2)^(1/3);

e_target = 1 - r_p_target/a_target;

p_target = a_target*(1-e_target^2);

v_p_target = sqrt(mu_Saturn* ...
    (2/r_p_target - 1/a_target));

%% SATURN ARRIVAL VECTOR

% This must be the Saturn-arrival v-infinity vector.
% It must be in Saturn PCI coordinates.
v_inf_arr_vec = [1.6578; 2.1452; 0.0375];
v_inf = v_inf_arr_vec(:);

v_inf_mag = norm(v_inf);
s_hat = v_inf/v_inf_mag;

%% TITAN TARGET PLANE

RAAN_Titan = 169;       % deg
i_Titan = 0.34854;      % deg, assuming this value is in degrees

h_hat_Titan = [ ...
    sind(i_Titan)*sind(RAAN_Titan);
   -sind(i_Titan)*cosd(RAAN_Titan);
    cosd(i_Titan) ];

%% FIRST MANEUVER: SATURN CAPTURE

v_p_hyperbola = sqrt( ...
    v_inf_mag^2 + 2*mu_Saturn/r_p_target);

deltaV_capture = v_p_hyperbola - v_p_target;

%% HYPERBOLA CONSTANTS

a_hyperbola = mu_Saturn/v_inf_mag^2;
e_hyperbola = 1 + r_p_target/a_hyperbola;

A_hyperbola = 1/e_hyperbola;

C_hyperbola = sqrt( ...
    (r_p_target/a_hyperbola)*(e_hyperbola+1) ) ...
    /e_hyperbola;

%% RAAN SWEEP

RAANsweep = 0:1:359;
N = length(RAANsweep);

INCL = nan(1,N);
plane_angle = nan(1,N);

deltaV_plane_1 = nan(1,N);
deltaV_plane_2 = nan(1,N);

deltaV_total_1 = nan(1,N);
deltaV_total_2 = nan(1,N);

for k = 1:N

    Om = RAANsweep(k);

    % Solve for inclination that makes the incoming asymptote
    % lie in the capture orbital plane
    d = s_hat(1)*sind(Om) ...
        - s_hat(2)*cosd(Om);

    INCL(k) = atan2d( ...
        abs(s_hat(3)), ...
        -sign(s_hat(3))*d);

    % Capture-plane normal
    h_hat_capture = [ ...
        sind(INCL(k))*sind(Om);
       -sind(INCL(k))*cosd(Om);
        cosd(INCL(k)) ];

    % Verify that v-infinity lies in the capture plane
    plane_check = dot(h_hat_capture,s_hat);

    if abs(plane_check) > 1e-8
        warning('Plane check failed at RAAN %.1f deg',Om)
    end

    % Construct the remaining perifocal directions
    t_hat = cross(s_hat,h_hat_capture);
    t_hat = t_hat/norm(t_hat);

    P_hat = A_hyperbola*s_hat ...
        + C_hyperbola*t_hat;

    Q_hat = C_hyperbola*s_hat ...
        - A_hyperbola*t_hat;

    P_hat = P_hat/norm(P_hat);
    Q_hat = Q_hat/norm(Q_hat);

    % Angle between capture plane and Titan plane
    plane_angle(k) = acosd(abs( ...
        dot(h_hat_capture,h_hat_Titan)));

    % Line of intersection between the two planes
    intersection = cross( ...
        h_hat_capture,h_hat_Titan);

    if norm(intersection) < 1e-10
        continue
    end

    intersection = intersection/norm(intersection);

    % Two possible maneuver locations
    r_hat_1 = intersection;
    r_hat_2 = -intersection;

    % True anomalies on the capture ellipse
    theta_1 = atan2d( ...
        dot(r_hat_1,Q_hat), ...
        dot(r_hat_1,P_hat));

    theta_2 = atan2d( ...
        dot(r_hat_2,Q_hat), ...
        dot(r_hat_2,P_hat));

    % Radius at each node
    r_1 = p_target/(1 + e_target*cosd(theta_1));
    r_2 = p_target/(1 + e_target*cosd(theta_2));

    % Capture-orbit speeds at the two nodes
    v_1 = sqrt(mu_Saturn*(2/r_1 - 1/a_target));
    v_2 = sqrt(mu_Saturn*(2/r_2 - 1/a_target));

    % Plane-change maneuvers
    deltaV_plane_1(k) = ...
        2*v_1*sind(plane_angle(k)/2);

    deltaV_plane_2(k) = ...
        2*v_2*sind(plane_angle(k)/2);

    % Total delta-V
    deltaV_total_1(k) = ...
        deltaV_capture + deltaV_plane_1(k);

    deltaV_total_2(k) = ...
        deltaV_capture + deltaV_plane_2(k);

end
%%
[bestDV1,index1] = min(deltaV_total_1);
[bestDV2,index2] = min(deltaV_total_2);

if bestDV1 < bestDV2

    bestDV = bestDV1;
    bestIndex = index1;
    bestNode = 1;

else

    bestDV = bestDV2;
    bestIndex = index2;
    bestNode = 2;

end

bestRAAN = RAANsweep(bestIndex);
bestInclination = INCL(bestIndex);

fprintf('\nBEST SATURN ARRIVAL SOLUTION\n')
fprintf('Best RAAN = %.3f deg\n',bestRAAN)
fprintf('Capture inclination = %.3f deg\n',bestInclination)
fprintf('Best node = %d\n',bestNode)
fprintf('Capture delta-V = %.3f km/s\n',deltaV_capture)
fprintf('Total delta-V = %.3f km/s\n',bestDV)

%% PROPULSION CHECK

Isp = 300;                  % s
g0 = 9.80665e-3;            % km/s^2

m0 = 1000;                  % kg
m_dry = 400;                % kg
m_prop_available = 600;     % kg

m_final = m0*exp( ...
    -bestDV/(Isp*g0));

propellant_used = m0 - m_final;
propellant_remaining = ...
    m_prop_available - propellant_used;

fprintf('\nPROPULSION CHECK\n')
fprintf('Final mass = %.3f kg\n',m_final)
fprintf('Propellant used = %.3f kg\n',propellant_used)
fprintf('Propellant remaining = %.3f kg\n', ...
    propellant_remaining)

if m_final >= m_dry
    fprintf('Propellant requirement is satisfied.\n')
else
    fprintf('Propellant requirement is NOT satisfied.\n')
end
%%
%alpha = 40.5890;       % deg
%delta = 83.5370;       % deg

%R_IC = icrf2pci(alpha,delta);

%%
v_inf_arr_vec1 = [ ...
    1.6578;
    2.1452;
   -0.0375 ];      % km/s, Saturn PCI

v_inf = v_inf_arr_vec1;
v_inf_mag = norm(v_inf);
s_hat = v_inf/v_inf_mag;

%%
function R_IC = icrf2pci(alpha,delta)
% ICRF to Planet-Centered Inertial (PCI)
%
% alpha: Right ascension of planetary north pole [deg]
% delta: Declination of planetary north pole [deg]
%
% R_IC: Direction cosine matrix, ICRF -> PCI

% Planetary north pole in ICRF coordinates
z = [cosd(delta)*cosd(alpha);
    cosd(delta)*sind(alpha);
    sind(delta)];

% ICRF north pole
k = [0; 0; 1];

% PCI X-axis: ascending node of planetary equator
x = cross(k,z);

    if norm(x) < 1e-10
    % Coincident equatorial planes (e.g., Earth at J2000)
    x = [1; 0; 0];
    else
    x = x/norm(x);
    end

% Complete right-handed frame
y = cross(z,x);

% Coordinate transformation matrix
R_IC = [x.'; y.'; z.'];
end