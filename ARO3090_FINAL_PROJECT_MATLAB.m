% Launch Date

mu_J = 123712764.1; %km^3/sec^2

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Hohmann Transfer: Earth to Jupiter 
Planet_1 = 'Earth';
Planet_2 = 'Jupiter';

% Fly By Date or Launch date?
yyyy = 2038;
mm = 1;
dd = 1;
TOF = 1388.8;

[V_inf_dep, V_inf_arr] = Lamberts_Interplanetary(Planet_1,Planet_2,yyyy,mm,dd,TOF); % V_inf at Arrival and Departure
V_inf_dep = V_inf_dep;
V_inf_fb1 = V_inf_arr;

% Hohmann Transfer: Jupiter to Saturn 
Planet_2= 'Jupiter';
Planet_3 = 'Saturn';

% Arrival Date
yyyy = 2038;
mm = 1;
dd = 1;
TOF = 1388.8;

[V_inf_dep, V_inf_arr] = Lamberts_Interplanetary(Planet_2,Planet_3,yyyy,mm,dd,TOF); % V_inf at Arrival and Departure
V_inf_fb2 = V_inf_dep;
V_inf_arr = V_inf_arr; % V_inf when s/c arrives at Saturn 


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
V_inf_inc = 1; % incoming hyperbolic excess velocity at Saturn

% Inital Captured Elliptical Orbit 

r = 1222000; % mean orbital radius from Titan Saturn's center (km)
rp = r;  % periapsis of target orbit 

T = 10*((15*86400)+(22*3600)); % capt orbit period
a = ((T*sqrt(mu_J))/(2*pi))^(2/3);  % semi major axis of elliptical capt orbit
e = 1-(rp/a); % eccentricity of elliptical capt orbit
h = sqrt(a*mu_J*(1-(e^2))); % angular momentum of elliptical capt orbit

Vp_ell = (mu_J/h)*sqrt(1+(e^2)+(2*e)); 
Vp_hyp = sqrt((V_inf_arr^2)+(2*mu_J)/rp);
delta_V1 = abs(Vp_ell-Vp_hyp); % delta V to change the orbit to hyp to elliptical


Raan_Titan = 169; % raan of Titan 
i_Titan = 0.34854; % inclination of Titan





























% find h of target orbit

% use raan sweep to find deltaV for each pt 





































%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Rocket Equation

Isp = 300; % sec
m0 = 1000; % wet mass (kg)
g0 = 9.806E-3; % grav accel at sea level (km/sec^2)

%delta_m = m0(1-e^(-delta_Varr/(Isp*g0))); % Rocket Equation for mass of fuel (kg)







