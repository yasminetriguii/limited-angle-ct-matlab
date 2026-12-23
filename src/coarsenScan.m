function [L, g] = coarsenScan(L, g, bin, step, N)
%COARSENSCAN Bin detector cells, thin the views and coarsen the image grid.
%   Used for parameter selection and for the first level of the coarse-to-fine
%   solver. L holds linearised path lengths (nDet-by-nViews).
v = 1:step:numel(g.theta);
if v(end) ~= numel(g.theta), v = unique(round(linspace(1, numel(g.theta), numel(v)))); end
L = L(:, v); g.theta = g.theta(v);
nD = g.nDet/bin;
L = reshape(mean(reshape(L, bin, nD, []), 1), nD, []);
g.nDet = nD; g.dDet = g.dDet*bin; g.s = ((1:nD) - (nD + 1)/2)*g.dDet;
g.dx = g.dx*g.N/N; g.N = N;
end
