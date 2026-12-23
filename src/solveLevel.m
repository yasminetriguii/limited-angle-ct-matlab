function [u, info, res] = solveLevel(L, g, mask, cfg, gamma, u0)
%SOLVELEVEL Assemble and solve the reconstruction problem on one grid.
%   The data term grows with the number of rays per mm^2, so the weights are
%   scaled by the same density. A setting then keeps its meaning when the arc,
%   the view step, the detector binning or the grid changes.
rays = numel(g.theta) * (0.2/g.dDet);            % full-resolution view equivalents
phi  = mean(g.theta([1 end])) + pi/2;            % central ray direction
lam  = cfg.lambda * rays * g.dx;
A = buildProjector(g, mask);
K = diffOperator(mask, phi, lam*sqrt(cfg.ratio), lam/sqrt(cfg.ratio));
opt = struct('gamma', gamma*rays*g.dx^2, 'iters', cfg.iters, 'tol', cfg.tol);
if ~isempty(u0), opt.x0 = u0(mask); end
[x, info] = solveBinaryTV(A, L(:), K, opt);
u = zeros(g.N); u(mask) = x; res = rms(A*x - L(:));
end
