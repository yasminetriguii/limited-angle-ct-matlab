function L = discChords(g, c, R)
%DISCCHORDS Exact intersection length (mm) of every ray with a disc.
nV = numel(g.theta); L = zeros(g.nDet, nV);
for k = 1:nV
    [S, D] = rayEndpoints(g, k);
    d = D - S; d = d ./ sqrt(sum(d.^2,2));
    e = c - S; dist = d(:,1)*e(2) - d(:,2)*e(1);
    L(:,k) = 2*sqrt(max(0, R^2 - dist.^2));
end
end
