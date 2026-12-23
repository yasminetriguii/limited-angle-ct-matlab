%S06_ILLPOSEDNESS Singular values of the projector against the angular range.
root = setupPaths(); arcs = [30 50 70 90 180 360]; N = 64;
p = struct('distanceSourceOrigin',410.66,'distanceSourceDetector',553.74, ...
           'numDetectorsPost',140,'pixelSizePost',0.8,'angles',0);
S = zeros(N^2, numel(arcs)); V30 = [];
for k = 1:numel(arcs)
    ct.parameters = p; ct.parameters.angles = linspace(0, arcs(k), 121);
    if arcs(k) == 360, ct.parameters.angles(end) = []; end
    g = fanGeometry(ct, 512); [~, g] = coarsenScan(zeros(g.nDet, numel(g.theta)), g, 1, 1, N);
    g.dx = 0.1483*512/N; m = discMask(g, [0 0], 35);
    A = full(buildProjector(g, m)) / sqrt(numel(g.theta));
    if arcs(k) == 30
        [~, s, V] = svd(A, 'econ'); s = diag(s); V30 = V; m30 = m;
    else
        s = svd(A);
    end
    S(1:numel(s),k) = s;
end
n = nnz(m30); S = S(1:n,:); S = S ./ max(S);
level = 1e-2; eff = sum(S > level);
T = table(arcs', eff', eff'/n, S(round(n/2),:)', 'VariableNames', ...
    {'arcDeg','modesAbove1pct','fraction','medianSingularValue'});
disp(T); writetable(T, fullfile(root,'results','illposedness.csv'));
save(fullfile(root,'results','illposedness.mat'), 'S','arcs','V30','m30','n');
