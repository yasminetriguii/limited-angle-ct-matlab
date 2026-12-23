function u = fbpFan(b, g, filt)
%FBPFAN Filtered backprojection for a flat-detector fan beam.
%   u = FBPFAN(b, g) reconstructs attenuation in 1/mm from b (nDet-by-nViews).
%   u = FBPFAN(b, g, filt) selects 'ramlak' (default) or 'hann'. The 1/2 factor
%   assumes a full 2*pi scan; on a short arc the result shows the streaks and
%   missing edges caused by the absent views.
if nargin < 3, filt = 'ramlak'; end
nV = numel(g.theta); nD = g.nDet;
sv = g.s(:) / g.mag;  ds = g.dDet / g.mag;       % detector scaled to isocentre
p  = b .* (g.dso ./ sqrt(g.dso^2 + sv.^2));
L  = 2^nextpow2(2*nD);
n  = [0:L/2-1, -L/2:-1];                        % band-limited ramp, eq. (61) in Kak & Slaney
hr = zeros(1, L); hr(1) = 1/(4*ds^2);
od = mod(n,2) ~= 0; hr(od) = -1 ./ (pi*n(od)*ds).^2;
H  = real(fft(hr)).';
if strcmp(filt,'hann'), H = H .* (0.5 + 0.5*cos(2*pi*(0:L-1).'/L)); end
P  = real(ifft(fft(p, L) .* H)) * ds;
P  = P(1:nD, :);
x = ((1:g.N) - (g.N+1)/2) * g.dx; [X, Y] = meshgrid(x, -x);
u = zeros(g.N);
if nV > 1, dth = abs(g.theta(2) - g.theta(1)); else, dth = 1; end
for k = 1:nV
    c = cos(g.theta(k)); s = sin(g.theta(k));
    U = (g.dso - X*s + Y*c) / g.dso;            % depth from source / dso
    t = (X*c + Y*s) ./ U;
    u = u + interp1(sv, P(:,k), t, 'linear', 0) ./ U.^2;
end
u = u * dth / 2;
end
