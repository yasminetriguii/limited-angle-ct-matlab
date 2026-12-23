function A = buildProjector(g, mask)
%BUILDPROJECTOR Sparse fan-beam system matrix (Joseph's method).
%   A = BUILDPROJECTOR(g, mask) maps the pixels selected by the logical N-by-N
%   mask to nDet*numel(theta) line integrals ordered detector-first. Each ray is
%   sampled once per row or column along its driving axis, with linear
%   interpolation across it, so every row of A is a quadrature rule in mm.
N = g.N; dx = g.dx; h = (N + 1)/2;
nV = numel(g.theta); nD = g.nDet;
if nargin < 2 || isempty(mask), mask = true(N); end
col = zeros(N); col(mask) = 1:nnz(mask);
I = cell(nV,1); J = I; V = I;
q = (1:N) - h;                                  % driving-axis samples, pixels
for k = 1:nV
    [S, D] = rayEndpoints(g, k);
    d = D - S; len = sqrt(sum(d.^2, 2));
    S = S/dx;  d = d/dx;
    steep = abs(d(:,2)) >= abs(d(:,1));         % ray runs mainly along y
    r = zeros(nD, N); w = zeros(nD, 1);
    t = (q - S(2)) ./ d(steep,2);
    r(steep,:)  = S(1) + t .* d(steep,1) + h;
    w(steep)    = len(steep) ./ abs(d(steep,2));
    t = (q - S(1)) ./ d(~steep,1);
    r(~steep,:) = S(2) + t .* d(~steep,2) + h;
    w(~steep)   = len(~steep) ./ abs(d(~steep,1));
    f0 = floor(r); a = r - f0;
    ii = cell(2,1); jj = ii; vv = ii;
    for m = 0:1
        f  = f0 + m;
        wt = (m*a + (1-m)*(1-a)) .* w;
        ok = f >= 1 & f <= N & wt > 0;
        [iD, iQ] = find(ok);
        fk = f(ok); st = steep(iD);
        % rows count downwards while y points upwards
        row = N + 1 - (iQ.*st + fk.*~st);
        clm = fk.*st + iQ.*~st;
        jp  = col(row + (clm-1)*N);
        in  = jp > 0;
        wk  = wt(ok);
        ii{m+1} = iD(in) + (k-1)*nD; jj{m+1} = jp(in); vv{m+1} = wk(in);
    end
    I{k} = vertcat(ii{:}); J{k} = vertcat(jj{:}); V{k} = vertcat(vv{:});
end
A = sparse(vertcat(I{:}), vertcat(J{:}), vertcat(V{:}), nD*nV, nnz(mask));
end
