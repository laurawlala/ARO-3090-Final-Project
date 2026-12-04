clc;clear;close all

% TARGET ORBIT VALUES
%%
T_Titan_days = 15.945;
T_Titan_seconds = T_Titan_days * 24 * 3600;
r_p_target = 1222000;   %km
T_target = 10*T_Titan_seconds;

%%
R_Saturn = 60270;       %km     (planet radius)
mu_Saturn = 37931000;   %km^3/s^2
r_Saturn = 1433e6;

a_target = (mu_Saturn * (T_target / (2*pi))^2 )^(1/3);
e_target = 1 - (r_p_target / a_target);

%%
v_inf_arr_vec = [2;3;4];     %km/s               %TEST VALUES, MAKE SURE TO CHANGE THEM!!!!!!!!!!!!!!
v_inf = v_inf_arr_vec(:);    %km/s               %TEST VALUES, MAKE SURE TO CHANGE THEM!!!!!!!!!!!!!!
v_inf_mag = norm(v_inf);   %km/s

%% SATURN CAPTURE VALUES


v_p_hyperbola = sqrt(v_inf_mag^2 + 2*mu_Saturn/r_p_target);

deltaV_capture = v_p_hyperbola - v_p_target;

%% TITAN RAAN AND INCLINATION VALUES
%i_Titan = ...;       % degrees
%RAAN_Titan = ...;    % degrees

[~,~,i_Titan,~,RAAN_Titan,~,~,~] = func_RVtoOE(r_Titan_PCI,v_Titan_PCI,mu_Saturn);

h_hat_Titan = [sind(i_Titan)*sind(RAAN_Titan);-sind(i_Titan)*cosd(RAAN_Titan); cosd(i_Titan) ];

%% RAAN SWEEP
RAANsweep = 0:1:359;
for k = 1:length(RAANsweep)
    Om = RAAN(k);
    A = v_inf(1)*sind(Om) - v_inf(2)*cos(Om);
    B = v_inf(3);

    INCL(k) = atan2d(-B,A);
    if INCL(k) < 0
        INCL(k) = INCL(k) + 180;
    end

    hCap(:,k) = [sind(INCL(k)) * sind(Om); -sind(INCL(k))*cosd(Om); cosd(INCL(k))];

check = dot(hCap(:,k),v_Inf);

    if abs(check) > 1e-8
        warning('Plane condition not satisfied at RAAN %.1f',Om)
    end
end

%% CONVERT FROM LAMBERT VALUES ICRF (SATURN INERTIAL CENTERED REFERENCE FRAME) TO SATURN PCI (PLANET CENTERED INERTIAL)

r_SC_ICRF =                         %INSERT VALUES                              %FIX THIS CODE
v_SC_ICRF =                         %INSERT VALUES                              %FIX THIS CODE

r_rel = r_SC_ICRF - r_planet_ICRF;
v_rel = v_SC_ICRF - v_planet_ICRF;

r_PCI = R_IC*r_rel;
v_PCI = R_IC*v_rel;


%%PLANETARY NORTH POLE ORIENTATION      (used for coordinate transformation matrix)
%these values are for the north-pole directions at J2000 epoch
alpha = 40.5890;    %degrees    (right ascension of the north pole)
beta = 83.5370;     %degrees    (declination of the north pole)

%%
% Second direction lying in the capture plane
t_hat = cross(s_hat,h_hat_capture);
t_hat = t_hat/norm(t_hat);

% Hyperbola shape parameters
a_hyperbola = mu_Saturn/v_inf_mag^2;
e_hyperbola = 1 + r_p_target/a_hyperbola;

A = 1/e_hyperbola;
C = sqrt((r_p_target/a_hyperbola) * (e_hyperbola + 1))/e_hyperbola;

% Perifocal directions
P_hat = A*s_hat + C*t_hat;
Q_hat = C*s_hat - A*t_hat;

% Normalize to remove roundoff error
P_hat = P_hat/norm(P_hat);
Q_hat = Q_hat/norm(Q_hat);

% Plane intersections
intersection = cross(h_hat_capture,h_hat_Titan);
    if norm(intersection) >= 1e-10      %Parallel or identical planes           %FIX THIS CODE
    end

intersection = intersection/norm(intersection);

%%
%Plane change locations
r_hat_1 =  intersection;
r_hat_2 = -intersection;

%%
plane_angle = acosd(abs(dot(h_hat_capture,h_hat_Titan)));

theta_1 = atan2d(dot(r_hat_1,Q_hat),dot(r_hat_1,P_hat));
theta_2 = atan2d(dot(r_hat_2,Q_hat),dot(r_hat_2,P_hat));


r_1 = p_target/(1 + e_target*cosd(theta_1));
r_2 = p_target/(1 + e_target*cosd(theta_2));

v_1 = sqrt(mu_Saturn*(2/r_1 - 1/a_target));
v_2 = sqrt(mu_Saturn*(2/r_2 - 1/a_target));


%%
deltaV_plane_1(k) = 2*v_1*sind(plane_angle/2);

deltaV_plane_2(k) = 2*v_2*sind(plane_angle/2);

deltaV_total_1(k) = deltaV_capture + deltaV_plane_1(k);
deltaV_total_2(k) = deltaV_capture + deltaV_plane_2(k);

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

bestRAAN = RAAN_sweep(bestIndex);
bestInclination = inclination_capture(bestIndex);

%% ROCKET EQUATION

Isp = 300;              %sec
g0 = 9.80665e-3;        %km/s^2
m0 = 1000;              %kg
m_dry = 400;            %kg
m_prop_available = 600; %kg

m_final = m0*exp(-bestDV/(Isp*g0));
propellant_used = m0 - m_final;
propellant_remaining = m_prop_available - propellant_used;

%% PLANE INTERSECTION


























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
