function [u, info, res] = solveLevel(L, g, mask, cfg, gamma, u0)
%SOLVELEVEL Assemble and solve the reconstruction problem on one grid.
%   The data term grows with the number of rays per mm^2, so the weights are
%   scaled by the same density. A setting then keeps its meaning when the arc,
%   the view step, the detector binning or the grid changes.
rays = numel(g.theta) * (0.2/g.dDet);            % full-resolution view equivalents
phi  = mean(g.theta([1 end])) + pi/2;            % central ray direction
lam  = cfg.lambda * rays * g.dx;
A = buildProjector(g, mask); b = L(:);
% photon noise in the log data has variance proportional to exp(attenuation)
w = exp(-cfg.weight*0.033*b); w = sqrt(w/mean(w));
A = spdiags(w, 0, numel(w), numel(w))*A; b = w.*b;
K = diffOperator(mask, phi, lam*sqrt(cfg.ratio), lam/sqrt(cfg.ratio));
opt = struct('gamma', gamma*rays*g.dx^2, 'iters', cfg.iters, 'tol', cfg.tol);
if ~isempty(u0), opt.x0 = u0(mask); end
[x, info] = solveBinaryTV(A, b, K, opt);
u = zeros(g.N); u(mask) = x; res = rms((A*x - b)./w);
end
