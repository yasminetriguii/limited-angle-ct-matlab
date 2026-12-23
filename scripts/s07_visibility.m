%S07_VISIBILITY Boundary error against the orientation of the edge.
%   Microlocal analysis of the X-ray transform says that an edge is stably
%   recovered only if some measured ray is tangent to it. With central-ray angle
%   theta + 90 deg this means that the edge normal lies in the measured theta
%   range, widened by the half fan angle. The test compares that prediction with
%   the distance from each true hole boundary pixel to the reconstructed one.
root = setupPaths(); data = fullfile(root,'data');
R = load(fullfile(root,'results','benchmark.mat')); D = [];
for k = 1:numel(R.names)
    ct = loadHTC(data, R.names{k}, 'limited'); g = fanGeometry(ct);
    G = R.Gt{k}; holes = imfill(G,'holes') & ~G;
    [gx, gy] = gradient(imgaussfilt(double(holes), 2));
    e = bwperim(holes); nrm = mod(atan2d(-gy(e), gx(e)), 180);     % y points up
    d = bwdist(bwperim(~R.B{k} & imfill(G,'holes'))); d = d(e)*g.dx;
    half = atand(35/g.dso); lo = rad2deg(min(g.theta)) - half; hi = rad2deg(max(g.theta)) + half;
    mid = (lo+hi)/2; off = abs(mod(nrm - mid + 90, 180) - 90) - (hi-lo)/2;
    D = [D; repmat(100-10*str2double(R.names{k}(2)), nnz(e), 1), max(off,0), double(d)]; %#ok<AGROW>
end
edges = [0 1e-9 10 20 30 40 50 60 75]; bin = discretize(D(:,2), edges);
T = table(edges(1:end-1)', edges(2:end)', accumarray(bin(~isnan(bin)),1,[8 1]), ...
    accumarray(bin(~isnan(bin)), D(~isnan(bin),3), [8 1], @median), ...
    accumarray(bin(~isnan(bin)), D(~isnan(bin),3) <= 0.5, [8 1], @mean), ...
    'VariableNames', {'fromDeg','toDeg','pixels','medianErrorMm','fractionWithinHalfMm'});
disp(T); writetable(T, fullfile(root,'results','visibility.csv'));
save(fullfile(root,'results','visibility.mat'), 'D', 'T');
