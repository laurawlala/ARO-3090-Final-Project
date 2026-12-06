e_hyp = 1 + (rp*v_inf_arr^2)/mu_Sa; % hyperbolic eccentricity

theta_inf = acosd(-1/e_hyp); % True anomaly of hyperbolic exit asymptote

w = theta_inf - asind(vinf_arr_vec1(3)./(v_inf_arr*sind(i))); % Argument of periapsis

theta_1 = zeros(size(omega));
theta_2 = zeros(size(omega));

for k = 1:length(omega)
    A = h_Titan(1)*cosd(omega(k))+h_Titan(2)*sind(omega(k));
    B = -h_Titan(1)*sind(omega(k))*cosd(i(k))+h_Titan(2)*cosd(omega(k))*cosd(i(k))+h_Titan(3)*sind(i(k));
    theta_1(k) = mod(atan2d(-A,B)-w(k),360);
    theta_2(k) = mod(theta_1(k)+180,360);
end

r_PF1 = (h^2/mu_Sa)/(1+(e*cos(theta_1(k)))); % position vector in perifocal reference frame
r_PF2 = (h^2/mu_Sa)/(1+(e*cos(theta_2(k))));
r_PCI1 = r_PF1*[cos(omega).*cos(w+theta_1(k))-sin(omega).*sin(w+theta_1(k)).*cos(i), sin(omega).*cos(w+theta_1(k))+cos(omega).*sin(w+theta_1(k)).*cos(i), sin(w+theta_1(k)).*sin(i)]; % position vector in PCI reference frame
r_PCI2 = r_PF2*[cos(omega).*cos(w+theta_2(k))-sin(omega).*sin(w+theta_2(k)).*cos(i), sin(omega).*cos(w+theta_2(k))+cos(omega).*sin(w+theta_2(k)).*cos(i), sin(w+theta_2(k)).*sin(i)]; % position vector in PCI reference frame
