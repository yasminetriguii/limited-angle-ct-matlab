function out = beamHardening(mode, varargin)
%BEAMHARDENING Water-type linearisation of polychromatic projections.
%   coef = BEAMHARDENING('fit', p, L)     p: measured log-attenuation of a
%                                         homogeneous disc, L: known chord (mm)
%   Lhat = BEAMHARDENING('apply', p, coef) equivalent path length in mm
%   The inverse response L = c1*p + c2*p^2 + c3*p^3 + c4*p^4 passes through the
%   origin. A polychromatic beam loses its soft photons first, so mean attenuation
%   falls with depth and L(p) is convex. Non-negative coefficients guarantee this
%   and stop the curve from absorbing errors in the disc radius.
switch mode
    case 'fit'
        [p, L] = varargin{:}; p = p(:); L = L(:);
        M = [p, p.^2, p.^3, p.^4]; [~, T] = qr([M, L], 0);
        out = lsqnonneg(T(1:4,1:4), T(1:4,5));     % same minimiser as the full problem
    case 'apply'
        [p, c] = varargin{:};
        out = p.*(c(1) + p.*(c(2) + p.*(c(3) + p*c(4))));
end
end
