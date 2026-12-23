function [c, R, info] = fitDiscFromSinogram(b, g, R0, w)
%FITDISCFROMSINOGRAM Centre and radius of a disc from its shadow edges.
%   Every ray tangent to a disc with centre c and radius R satisfies
%   n'*c -/+ R = n'*S, where n is the ray normal and S the source. The two edges
%   of the shadow in each view give two such equations that are linear in (c, R),
%   so the disc follows from a small least-squares problem and no reconstruction
%   is needed. R0 and w add the soft prior sqrt(w)*(R - R0) = 0, which matters
%   on short arcs where c and R trade off along the beam.
%
%   Edge positions are refined to sub-pixel accuracy: near a tangent the chord
%   is 2*sqrt(2*R*d), so b.^2 is linear in the detector coordinate and its zero
%   crossing is extrapolated from a short fit.
nV = numel(g.theta); M = zeros(2*nV,3); y = zeros(2*nV,1);
lo = 0.12*max(b(:)); hi = 0.40*max(b(:));
for k = 1:nV
    [S, D] = rayEndpoints(g, k); v = b(:,k).^2; e = zeros(1,2);
    in = find(b(:,k) > hi); ends = [in(1), in(end)];
    for side = 1:2
        if side == 1, idx = ends(1)-12:ends(1);  else, idx = ends(2):ends(2)+12; end
        idx = idx(idx >= 1 & idx <= g.nDet);
        idx = idx(b(idx,k) > lo & b(idx,k) < 1.3*hi);
        P = [g.s(idx)', ones(numel(idx),1)] \ v(idx);
        e(side) = -P(2)/P(1);
        dc = D(1,:) + (e(side) - g.s(1))/g.dDet * (D(2,:) - D(1,:));
        t = (dc - S)/norm(dc - S); n = [t(2), -t(1)];     % points towards +s
        sg = 3 - 2*side;                                  % +1 left edge, -1 right edge
        M(2*k-2+side,:) = [n, -sg]; y(2*k-2+side) = n*S';
    end
end
M2 = [M; 0 0 sqrt(w)]; y2 = [y; sqrt(w)*R0];
keep = true(size(y2));
for pass = 1:3
    z = M2(keep,:) \ y2(keep); r = M2*z - y2;
    s = 1.4826*median(abs(r(1:end-1))) + 1e-6;
    keep = abs(r) < 4*s; keep(end) = true;
end
c = z(1:2)'; R = z(3);
info.rms = sqrt(mean(r(keep).^2)); info.cond = cond(M); info.used = nnz(keep) - 1;
end
