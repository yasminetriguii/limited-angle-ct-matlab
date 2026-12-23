function K = diffOperator(mask, phi, wAlong, wAcross)
%DIFFOPERATOR Weighted finite differences aligned with the beam direction.
%   K stacks two sparse operators on the pixels of mask: the derivative along
%   the unit vector at angle phi scaled by wAlong, and the derivative across it
%   scaled by wAcross. Differences that would leave the mask are set to zero, so
%   the known rim of the disc carries no penalty.
N = size(mask,1); n = nnz(mask);
col = zeros(N); col(mask) = 1:n;
[r, c] = find(mask); id = (1:n)';
R = zeros(n,1); U = R;
R(c < N) = col(r(c<N) + c(c<N)*N);              % neighbour at +x
U(r > 1) = col(r(r>1) - 1 + (c(r>1)-1)*N);      % neighbour at +y (row above)
Dx = fwd(R); Dy = fwd(U);
K = [wAlong *( cos(phi)*Dx + sin(phi)*Dy); ...
     wAcross*(-sin(phi)*Dx + cos(phi)*Dy)];
    function D = fwd(nb)
        ok = nb > 0;                            % one-sided at the rim: zero slope
        D = sparse([id(ok); id(ok)], [nb(ok); id(ok)], ...
                   [ones(nnz(ok),1); -ones(nnz(ok),1)], n, n);
    end
end
