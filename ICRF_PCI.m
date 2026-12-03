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