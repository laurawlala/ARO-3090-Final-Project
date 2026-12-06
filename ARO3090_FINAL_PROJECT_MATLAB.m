% Launch Date

mu_J = 123712764.1; % grav parameter of Jupiter
mu_Sa = 3.7931E7; % grav parameter of Saturn

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Hohmann Transfer: Earth to Jupiter 
Planet_1 = 'Earth';
Planet_2 = 'Jupiter';

% Fly By Date or Launch date?
yyyy = 2038;
mm = 10;
dd = 27;
TOF = 665; % days

[vinf_dep_vec, vinf_arr_vec] = Interplanetary_Lambert_Transfer(Planet_1,Planet_2,yyyy,mm,dd,TOF); % V_inf at Arrival and Departure
vinf_dep_vec = vinf_dep_vec; % V_inf when s/c leaves Earth
V_inf_fb1 = vinf_arr_vec; % V_inf when s/c arrives at Jupiter to begin flyby

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Hohmann Transfer: Jupiter to Saturn 
Planet_2= 'Jupiter';
Planet_3 = 'Saturn';

% Arrival Date T Jupiter
yyyy = 2040;
mm = 8;
dd = 23;
TOF = 2150; % days

[vinf_dep_vec, vinf_arr_vec] = Interplanetary_Lambert_Transfer(Planet_2,Planet_3,yyyy,mm,dd,TOF); % V_inf at Arrival and Departure
V_inf_fb2 = vinf_dep_vec; % V_inf when s/c departs Jupiter to complete flyby
R_IC = icrf2pci(40.589,83.537); % changing from ICRF to PCI coordinates
vinf_arr_vec1 = R_IC*vinf_arr_vec; % V_inf when s/c arrives at Saturn; 
v_inf_arr = sqrt((vinf_arr_vec1(1)^2)+(vinf_arr_vec1(2)^2)+(vinf_arr_vec1(3)^2)); % scalar value of V_inf at arrival

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Capture Orbit Geometry 

r = 1222000; % mean orbital radius from Titan Saturn's center (km)
rp = r;  % periapsis of target orbit 
T = 10*((15*86400)+(22*3600)); % capt orbit period
a = ((T*sqrt(mu_Sa))/(2*pi))^(2/3);  % semi major axis of elliptical capt orbit
e = 1-(rp/a); % eccentricity of elliptical capt orbit
h = sqrt(a*mu_Sa*(1-(e^2))) % angular momentum of elliptical capt orbit

Vp_ell = (mu_J/h)*sqrt(1+(e^2)+(2*e)); % s/c velocity wrt to Jupiter on elliptical orbit
Vp_hyp = sqrt((v_inf_arr^2)+(2*mu_J)/rp); % s/c velocity wrt to Jupiter on hyperbolic orbit
delta_V1 = abs(Vp_ell-Vp_hyp); % delta V to change the orbit to hyp to elliptical

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Target Orbit 

Raan_Titan = 169; % raan of Titan 
i_Titan = 0.34854; % inclination of Titan



RAAN = 0:1:359;
L = length(RAAN);
for k = 1:L % k = 0:360
    RAAN_new = RAAN(k); % sweep of RAAN 
    A_RAAN(k) = (vinf_arr_vec1(1)*sin(RAAN_new))-(vinf_arr_vec1(2)*cos(RAAN_new)); % Auxiliary quantity
    i(k) = atan2d(abs(vinf_arr_vec1(3)),-(sign(vinf_arr_vec1(3))*A_RAAN(k))); % sweep of target inclinations
end

h_targ = [sind(i)*sind(RAAN_new); -sind(i)*cosd(RAAN_new); cosd(i)]; % angular momentum based on RAAN sweep
h_Titan = [sind(i_Titan)*sind(Raan_Titan); -sind(i_Titan)*cosd(Raan_Titan); cosd(i_Titan)]; % angular momentum of Titan

h_Titan_sc = sqrt((h_Titan(1)^2)+(h_Titan(2)^2)+(h_Titan(3)^2)); % magnitude of h_Titan
h_targ_sc = sqrt((h_targ(1)^2)+(h_targ(2)^2)+(h_targ(3)^2)); % magnitude of h_targ

xi = zeros(size(RAAN));
for k = 1:L % k = 0:360
    xi(k) = atan2d(norm(cross(h_targ(:,k),h_Titan)),abs(dot(h_targ(:,k),h_Titan))); % ah
end 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
e_hyp = 1+(rp*v_inf_arr^2)/mu_Sa % hyperbolic eccentricity

theta_inf = acosd(-1/e_hyp); % positive true anomaly pf exit asymptote

w = theta_inf-asind(vinf_arr_vec1(3)./(v_inf_arr*sind(i))); % argument of periapsis

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% create a 1x360 array to fit the data for the theta, r, and v values

theta_1 = zeros(size(RAAN));
theta_2 = zeros(size(RAAN));

r_PCI_1 = zeros(3,L);
r_PCI_2 = zeros(3,L);

v_PCI_1 = zeros(3,L);
v_PCI_2 = zeros(3,L);

for k = 1:L
    A = h_Titan(1)*cosd(RAAN(k)) ...
      + h_Titan(2)*sind(RAAN(k));

    B = -h_Titan(1)*sind(RAAN(k))*cosd(i(k)) ...
        + h_Titan(2)*cosd(RAAN(k))*cosd(i(k)) ...
        + h_Titan(3)*sind(i(k));

    % Two intersection true anomalies

    theta_1(k) = mod(atan2d(-A,B)-w(k),360);

    theta_2(k) = mod(theta_1(k)+180,360);

p =  h^2/mu_Sa;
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
        cosd(RAAN(k))*cosd(w(k)) - sind(RAAN(k))*sind(w(k))*cosd(i(k)), ...
        -cosd(RAAN(k))*sind(w(k)) - sind(RAAN(k))*cosd(w(k))*cosd(i(k)), ...
        sind(RAAN(k))*sind(i(k)); ...
        sind(RAAN(k))*cosd(w(k)) + cosd(RAAN(k))*sind(w(k))*cosd(i(k)), ...
        -sind(RAAN(k))*sind(w(k)) + cosd(RAAN(k))*cosd(w(k))*cosd(i(k)), ...
        -cosd(RAAN(k))*sind(i(k)); ...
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

v_desired_1 = zeros(3,L);
v_desired_2 = zeros(3,L);

delta_V2_1 = zeros(size(RAAN));
delta_V2_2 = zeros(size(RAAN));

for k = 1:L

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

best_RAAN = RAAN(best_index);

best_inclination = i(best_index);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 11. Verify Intersection Points

check_1 = h_Titan.'*r_PCI_1;

check_2 = h_Titan.'*r_PCI_2;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 13. Lower Apoapsis of Target Orbit in Titan's Orbital Plane

% Desired final apoapsis radius (km)
% CHANGE THIS VALUE to your desired apoapsis
r_apoapsis_desired = 1500000; 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Determine the selected intersection and velocity after plane change

if best_intersection == 1

    r0_vec = r_PCI_1(:,best_index);
    v0_vec = v_desired_1(:,best_index);

else

    r0_vec = r_PCI_2(:,best_index);
    v0_vec = v_desired_2(:,best_index);

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Orbital Elements After Plane Change

% Angular momentum vector
h_target_vec = cross(r0_vec,v0_vec);

h_target = norm(h_target_vec);

% Specific orbital energy
energy_target = (norm(v0_vec)^2)/2 - mu_Sa/norm(r0_vec);

% Semi-major axis
a_target = -mu_Sa/(2*energy_target);

% Eccentricity vector
e_target_vec = cross(v0_vec,h_target_vec)/mu_Sa ...
               - r0_vec/norm(r0_vec);

% Eccentricity
e_target = norm(e_target_vec);

% Periapsis and apoapsis radii
rp_target = a_target*(1-e_target);

ra_target = a_target*(1+e_target);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Velocity at Current Apoapsis

% Vis-viva equation
V_apo_current = sqrt(mu_Sa*(2/ra_target - 1/a_target));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Desired Final Orbit

% Semi-major axis of final orbit
a_final = (rp_target+r_apoapsis_desired)/2;

% Final eccentricity
e_final = (r_apoapsis_desired-rp_target) ...
          /(r_apoapsis_desired+rp_target);

% Velocity at desired apoapsis
V_apo_final = sqrt(mu_Sa*(2/r_apoapsis_desired - 1/a_final));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Apoapsis Lowering Delta-V

if r_apoapsis_desired <= rp_target

    error('Desired apoapsis must be greater than the periapsis.');

elseif r_apoapsis_desired >= ra_target

    error('Desired apoapsis must be smaller than current apoapsis.');

else

    delta_V3 = abs(V_apo_current-V_apo_final);

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Display Results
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
fprintf('\n');
fprintf('============================================\n');
fprintf('          APOAPSIS LOWERING RESULTS         \n');
fprintf('============================================\n');

fprintf('Target orbit semi-major axis: %.4f km\n',a_target);

fprintf('Target orbit eccentricity:    %.6f\n',e_target);

fprintf('Target orbit periapsis:       %.4f km\n',rp_target);

fprintf('Current apoapsis:             %.4f km\n',ra_target);

fprintf('Desired apoapsis:             %.4f km\n',r_apoapsis_desired);

fprintf('\n');

fprintf('Current apoapsis velocity:    %.6f km/s\n',V_apo_current);

fprintf('Final apoapsis velocity:      %.6f km/s\n',V_apo_final);

fprintf('Apoapsis lowering delta-V:    %.6f km/s\n',delta_V3);

fprintf('\n');
fprintf('============================================\n');
fprintf('              TOTAL DELTA-V                 \n');
fprintf('============================================\n');

fprintf('Initial capture maneuver:     %.6f km/s\n',delta_V1);

fprintf('Plane change maneuver:        %.6f km/s\n',min_dV);

fprintf('Apoapsis lowering maneuver:   %.6f km/s\n',delta_V3);

fprintf('Total delta-V:                %.6f km/s\n', ...
        delta_V1+min_dV+delta_V3);

fprintf('============================================\n');































%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Rocket Equation

Isp = 300; % sec
m0 = 1000; % wet mass (kg)
g0 = 9.806E-3; % grav accel at sea level (km/sec^2)

delta_m = m0*(1-e^(5.05/(Isp*g0))) % Rocket Equation for mass of fuel (kg)

m = 1000-delta_m




