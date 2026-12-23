function [x, info] = solveBinaryTV(A, b, K, opt)
%SOLVEBINARYTV Box-constrained TV with an optional concave binary penalty.
%   Minimises over x in [0,1]^n
%
%       1/2 ||A x - b||^2 + sum_i ||(K x)_i||_2 + gamma * sum_i x_i (1 - x_i)
%
%   by the primal-dual hybrid gradient method with diagonal step sizes
%   (Pock & Chambolle 2011). The concave term is handled by difference-of-convex
%   linearisation: each outer pass replaces gamma*x.*(1-x) by its tangent
%   gamma*(1-2*xk).*x and re-solves the convex problem from a warm start.
%
%   opt.gamma   row vector of penalties, one outer pass each (default 0)
%   opt.iters   iterations per pass, scalar or vector (default 400)
%   opt.x0      starting image (default 0.5)
%   opt.tol     stop a pass once the relative change over 25 steps is below tol
[m, n] = size(A); nk = size(K,1)/2;
gam   = getf(opt,'gamma',0); it = getf(opt,'iters',400);
tol   = getf(opt,'tol',1e-4);
x     = getf(opt,'x0',0.5*ones(n,1));
if isscalar(it), it = repmat(it, size(gam)); end
sA  = 1 ./ max(full(sum(abs(A),2)), 1e-6);
sK  = 1 ./ max(full(sum(abs(K),2)), 1e-6);
sK  = min(sK(1:nk), sK(nk+1:end));               % one step per gradient vector
tau = 1 ./ max(full(sum(abs(A),1))' + full(sum(abs(K),1))', 1e-6);
rho = getf(opt,'rho',1); sA = sA*rho; sK = sK*rho; tau = tau/rho;
p = zeros(m,1); q = zeros(2*nk,1); xb = x; obj = []; tot = 0;
for j = 1:numel(gam)
    c = gam(j) * (1 - 2*x); if gam(j) == 0, c = 0; end
    xold = x;
    for i = 1:it(j)
        p = (p + sA .* (A*xb - b)) ./ (1 + sA);
        q = q + [sK; sK] .* (K*xb);
        s = max(1, sqrt(q(1:nk).^2 + q(nk+1:end).^2));
        q = q ./ [s; s];
        xn = min(1, max(0, x - tau .* (A'*p + K'*q + c)));
        xb = 2*xn - x; x = xn; tot = tot + 1;
        if mod(i,25) == 0
            Kx = K*x; r = A*x - b;
            obj(end+1,:) = [tot, 0.5*(r'*r) + sum(sqrt(Kx(1:nk).^2 + Kx(nk+1:end).^2)) ...
                            + gam(j)*sum(x.*(1-x)), j]; %#ok<AGROW>
            if norm(x - xold) < tol*norm(x), break, end
            xold = x;
        end
    end
end
info.objective = obj; info.iterations = tot;
end
function v = getf(s, f, d)
if isfield(s,f), v = s.(f); else, v = d; end
end
