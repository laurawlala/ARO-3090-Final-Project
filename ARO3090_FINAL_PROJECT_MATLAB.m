% Launch Date

mu_J = 123712764.1; % grav parameter of Jupiter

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
a = ((T*sqrt(mu_J))/(2*pi))^(2/3);  % semi major axis of elliptical capt orbit
e = 1-(rp/a); % eccentricity of elliptical capt orbit
h = sqrt(a*mu_J*(1-(e^2))); % angular momentum of elliptical capt orbit

Vp_ell = (mu_J/h)*sqrt(1+(e^2)+(2*e)); % s/c velocity wrt to Jupiter on elliptical orbit
Vp_hyp = sqrt((v_inf_arr^2)+(2*mu_J)/rp); % s/c velocity wrt to Jupiter on hyperbolic orbit
delta_V1 = abs(Vp_ell-Vp_hyp); % delta V to change the orbit to hyp to elliptical

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Target Orbit 

Raan_Titan = 169; % raan of Titan 
i_Titan = 0.34854; % inclination of Titan


omega = 0:1:359;
for k = 1:length(omega) % k = 1:360
    omega_new = omega(k); % sweep of RAAN 
    A_omega(k) = (vinf_arr_vec1(1)*sin(omega_new))-(vinf_arr_vec1(2)*cos(omega_new)); % Auxiliary quantity 
    i(k) = atan2d(abs(vinf_arr_vec1(3)),-(sign(vinf_arr_vec1(3))*A_omega(k))); % sweep of target inclinations
end

h_targ = [sind(i)*sind(omega_new); -sind(i)*cosd(omega_new); cosd(i)] % angular momentum based on RAAN sweep
h_Titan = [sind(i_Titan)*sind(Raan_Titan); -sind(i_Titan)*cosd(Raan_Titan); cosd(i_Titan)] % angular momentum of Titan

h_Titan_sc = sqrt((h_Titan(1)^2)+(h_Titan(2)^2)+(h_Titan(3)^2)); % magnitude of h_Titan
h_targ_sc = sqrt((h_targ(1)^2)+(h_targ(2)^2)+(h_targ(3)^2)); % magnitude of h_targ

xi = acosd(abs((h_targ(1)*h_Titan(1))+(h_targ(2)*h_Titan(2))+(h_targ(3)*h_Titan(3)))/(h_Titan_sc*h_targ_sc)) % angle between target and capture orbital planes

%(h_targ(1)*x)+(h_targ(2)*y)+(h_targ(3)*z) = 0;
%(h_Titan(1)*x)+(h_Titan(2)*y)+(h_Titan(3)*z) = 0;






% find h of capt and tar from i and raan
% find where planes interest and TA of each point
% angle squiggle is between two h











% find h of target orbit

% use raan sweep to find deltaV for each pt 





































%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Rocket Equation

Isp = 300; % sec
m0 = 1000; % wet mass (kg)
g0 = 9.806E-3; % grav accel at sea level (km/sec^2)

%delta_m = m0(1-e^(-delta_Varr/(Isp*g0))); % Rocket Equation for mass of fuel (kg)







