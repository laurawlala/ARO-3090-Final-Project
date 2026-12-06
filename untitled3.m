
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ARO 3090 FINAL PROJECT
% Saturn Capture Orbit and Titan Orbital Plane Change
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clc;
clear;
close all;

%% 1. Gravitational Parameters

mu_J = 123712764.1;       % Jupiter (km^3/s^2)
mu_Sa = 3.7931E7;         % Saturn (km^3/s^2)


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 2. Hohmann Transfer: Earth to Jupiter

Planet_1 = 'Earth';
Planet_2 = 'Jupiter';

yyyy = 2038;
mm = 10;
dd = 27;
TOF = 665;                % days

[vinf_dep_vec, vinf_arr_vec] = ...
    Interplanetary_Lambert_Transfer(Planet_1,Planet_2,yyyy,mm,dd,TOF);

V_inf_fb1 = vinf_arr_vec;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 3. Hohmann Transfer: Jupiter to Saturn

Planet_2 = 'Jupiter';
Planet_3 = 'Saturn';

yyyy = 2040;
mm = 8;
dd = 23;
TOF = 2150;               % days

[vinf_dep_vec, vinf_arr_vec] = ...
    Interplanetary_Lambert_Transfer(Planet_2,Planet_3,yyyy,mm,dd,TOF);

V_inf_fb2 = vinf_dep_vec;

% Transform incoming V-infinity from ICRF to PCI

R_IC = icrf2pci(40.589,83.537);

vinf_arr_vec1 = R_IC*vinf_arr_vec;

% Magnitude of incoming V-infinity

v_inf_arr = norm(vinf_arr_vec1);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 4. Capture Orbit Geometry

r = 1222000;              % Mean orbital radius of Titan (km)
rp = r;                   % Capture orbit periapsis (km)

T = 10*((15*86400)+(22*3600));   % Capture orbit period (s)

a = ((T*sqrt(mu_Sa))/(2*pi))^(2/3);

e = 1-(rp/a);

h = sqrt(a*mu_Sa*(1-e^2));

% Velocity at capture orbit periapsis

Vp_ell = (mu_Sa/h)*sqrt(1+e)^1;

% Hyperbolic velocity at periapsis

Vp_hyp = sqrt(v_inf_arr^2+(2*mu_Sa/rp));

% First maneuver delta-V: Hyperbolic to elliptical

delta_V1 = abs(Vp_ell-Vp_hyp);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 5. Target Orbit Geometry

Raan_Titan = 169;         % Titan RAAN (degrees)
i_Titan = 0.34854;        % Titan inclination (degrees)

% Sweep through possible RAAN values

omega = 0:1:359;

N = length(omega);

A_omega = zeros(size(omega));
i = zeros(size(omega));

for k = 1:N

    A_omega(k) = (vinf_arr_vec1(1)*sind(omega(k))) ...
               -(vinf_arr_vec1(2)*cosd(omega(k)));

    i(k) = atan2d(abs(vinf_arr_vec1(3)), ...
         -(sign(vinf_arr_vec1(3))*A_omega(k)));

end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 6. Angular Momentum Vectors

% Angular momentum vector for each candidate orbital plane

h_targ = [sind(i).*sind(omega);
         -sind(i).*cosd(omega);
          cosd(i)];

% Titan angular momentum vector

h_Titan = [sind(i_Titan)*sind(Raan_Titan);
          -sind(i_Titan)*cosd(Raan_Titan);
           cosd(i_Titan)];

% Angle between orbital planes

xi = zeros(size(omega));

for k = 1:N

    xi(k) = atan2d(norm(cross(h_targ(:,k),h_Titan)), ...
                    abs(dot(h_targ(:,k),h_Titan)))

end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 7. Hyperbolic Orbit Geometry

e_hyp = 1+(rp*v_inf_arr^2)/mu_Sa;

theta_inf = acosd(-1/e_hyp);

% Argument of periapsis for each candidate RAAN

w = theta_inf-asind(vinf_arr_vec1(3)./(v_inf_arr*sind(i)));


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 8. Capture Orbit / Target Plane Intersections

theta_1 = zeros(size(omega));
theta_2 = zeros(size(omega));

r_PCI_1 = zeros(3,N);
r_PCI_2 = zeros(3,N);

v_PCI_1 = zeros(3,N);
v_PCI_2 = zeros(3,N);

% Semilatus rectum of capture orbit

p = h^2/mu_Sa;

for k = 1:N

    % Intersection coefficients

    A = h_Titan(1)*cosd(omega(k)) ...
      + h_Titan(2)*sind(omega(k));

    B = -h_Titan(1)*sind(omega(k))*cosd(i(k)) ...
        + h_Titan(2)*cosd(omega(k))*cosd(i(k)) ...
        + h_Titan(3)*sind(i(k));

    % Two intersection true anomalies

    theta_1(k) = mod(atan2d(-A,B)-w(k),360);

    theta_2(k) = mod(theta_1(k)+180,360);


    % Position magnitudes

    r1 = p/(1+e*cosd(theta_1(k)));

    r2 = p/(1+e*cosd(theta_2(k)));


    % Position vectors in perifocal coordinates

    r_PF_1 = r1*[cosd(theta_1(k)); sind(theta_1(k)); 0];

    r_PF_2 = r2*[cosd(theta_2(k)); sind(theta_2(k)); 0];


    % Velocity vectors in perifocal coordinates

    v_PF_1 = (mu_Sa/h)* ...
        [-sind(theta_1(k)); e+cosd(theta_1(k)); 0];

    v_PF_2 = (mu_Sa/h)* ...
        [-sind(theta_2(k)); e+cosd(theta_2(k)); 0];


    % Transformation matrix: PF to PCI


    Q = [ ...
        cosd(omega(k))*cosd(w(k)) - sind(omega(k))*sind(w(k))*cosd(i(k)), ...
        -cosd(omega(k))*sind(w(k)) - sind(omega(k))*cosd(w(k))*cosd(i(k)), ...
        sind(omega(k))*sind(i(k)); ...
        sind(omega(k))*cosd(w(k)) + cosd(omega(k))*sind(w(k))*cosd(i(k)), ...
        -sind(omega(k))*sind(w(k)) + cosd(omega(k))*cosd(w(k))*cosd(i(k)), ...
        -cosd(omega(k))*sind(i(k)); ...
        sind(w(k))*sind(i(k)), ...
        cosd(w(k))*sind(i(k)), ...
        cosd(i(k)) ...
        ];
   


    % Position vectors in PCI coordinates

    r_PCI_1(:,k) = Q*r_PF_1;

    r_PCI_2(:,k) = Q*r_PF_2;


    % Velocity vectors in PCI coordinates

    v_PCI_1(:,k) = Q*v_PF_1;

    v_PCI_2(:,k) = Q*v_PF_2;

end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 9. Desired Velocity Vectors in Titan's Orbital Plane

v_desired_1 = zeros(3,N);
v_desired_2 = zeros(3,N);

delta_V2_1 = zeros(size(omega));
delta_V2_2 = zeros(size(omega));

for k = 1:N

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Intersection 1

    r1 = norm(r_PCI_1(:,k));

    % Preserve capture orbit speed

    V1 = sqrt(mu_Sa*(2/r1-1/a));

    % Desired velocity direction in Titan's plane

    v_dir1 = cross(h_Titan,r_PCI_1(:,k));

    v_dir1 = v_dir1/norm(v_dir1);

    % Desired velocity vector

    v_desired_1(:,k) = V1*v_dir1;

    % Delta-V at intersection 1

    delta_V2_1(k) = norm(v_desired_1(:,k)-v_PCI_1(:,k));


    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Intersection 2

    r2 = norm(r_PCI_2(:,k));

    % Preserve capture orbit speed

    V2 = sqrt(mu_Sa*(2/r2-1/a));

    % Desired velocity direction in Titan's plane

    v_dir2 = cross(h_Titan,r_PCI_2(:,k));

    v_dir2 = v_dir2/norm(v_dir2);

    % Desired velocity vector

    v_desired_2(:,k) = V2*v_dir2;

    % Delta-V at intersection 2

    delta_V2_2(k) = norm(v_desired_2(:,k)-v_PCI_2(:,k));

end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 10. Find Minimum Plane Change Delta-V

[min_dV1,index1] = min(delta_V2_1);

[min_dV2,index2] = min(delta_V2_2);

if min_dV1 < min_dV2

    min_dV = min_dV1;

    best_index = index1;

    best_intersection = 1;

else

    min_dV = min_dV2;

    best_index = index2;

    best_intersection = 2;

end

best_RAAN = omega(best_index);

best_inclination = i(best_index);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 11. Verify Intersection Points

check_1 = h_Titan.'*r_PCI_1;

check_2 = h_Titan.'*r_PCI_2;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 12. Display Results

fprintf('\n');
fprintf('============================================\n');
fprintf('         SATURN CAPTURE ORBIT RESULTS       \n');
fprintf('============================================\n');

fprintf('Incoming V-infinity:       %.4f km/s\n',v_inf_arr);

fprintf('Capture orbit SMA:         %.4f km\n',a);

fprintf('Capture orbit eccentricity: %.6f\n',e);

fprintf('Capture orbit angular momentum: %.4f km^2/s\n',h);

fprintf('Hyperbolic periapsis velocity: %.4f km/s\n',Vp_hyp);

fprintf('Elliptical periapsis velocity: %.4f km/s\n',Vp_ell);

fprintf('First maneuver delta-V:    %.4f km/s\n',delta_V1);

fprintf('\n');
fprintf('============================================\n');
fprintf('          PLANE CHANGE RESULTS              \n');
fprintf('============================================\n');

fprintf('Minimum plane change delta-V: %.6f km/s\n',min_dV);

fprintf('Optimal RAAN:              %.2f deg\n',best_RAAN);

fprintf('Optimal inclination:       %.4f deg\n',best_inclination);

fprintf('Intersection selected:    %d\n',best_intersection);

fprintf('Intersection true anomaly: %.4f deg\n', ...
    theta_1(best_index)*(best_intersection==1) + ...
    theta_2(best_index)*(best_intersection==2));

fprintf('Angle between planes:      %.4f deg\n',xi(best_index));

fprintf('\n');
fprintf('============================================\n');
fprintf('             TOTAL DELTA-V                  \n');
fprintf('============================================\n');

fprintf('First maneuver:            %.6f km/s\n',delta_V1);

fprintf('Second maneuver:           %.6f km/s\n',min_dV);

fprintf('Total delta-V:              %.6f km/s\n',delta_V1+min_dV);

fprintf('============================================\n');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 13. Plot Plane Change Delta-V

figure;

plot(omega,delta_V2_1,'LineWidth',1.5);

hold on;

plot(omega,delta_V2_2,'LineWidth',1.5);

plot(best_RAAN,min_dV,'ko','MarkerFaceColor','r');

xlabel('RAAN (degrees)');

ylabel('Plane Change Delta-V (km/s)');

title('Plane Change Delta-V vs RAAN');

legend('Intersection 1','Intersection 2','Minimum Delta-V');

grid on;
