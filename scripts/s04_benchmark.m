%S04_BENCHMARK Score the fixed configuration on the 21 challenge scans.
%   Settings come from defaultConfig and are not changed after this point.
root = setupPaths(); data = fullfile(root,'data');
cal = calibrateScanner(data); cfg = defaultConfig();
[s, l] = ndgrid('abc', 1:7); names = compose('%02d%s', l(:), s(:)); n = numel(names);
e = cell(n,1); args = [repmat({data},n,1), names, e, e, repmat({cal, cfg, true},n,1)];
R = runTasks('benchmark', @scoreTask, args); R = [R{:}];
ours = [R.mcc]'; secs = [R.seconds]'; X = {R.x}'; B = {R.BW}'; Gt = {R.G}';
fbpOrg = zeros(n,1); fbpOwn = fbpOrg; dErr = fbpOrg;
for k = 1:n
    f = load(fullfile(data, sprintf('htc2022_%s_recon_fbp_seg_limited.mat', names{k}))); fn = fieldnames(f);
    fbpOrg(k) = mccScore(f.(fn{1}), Gt{k});
    ct = loadHTC(data, names{k}, 'limited');
    fbpOwn(k) = mccScore(segmentOtsu(fbpFan(airOffset(ct.sinogram), fanGeometry(ct))), Gt{k});
    [~, ~, c] = prepareScan(loadHTC(data, names{k}, 'full'), cal, cfg);
    dErr(k) = norm(c - R(k).centre);
end
level = l(:); arc = 100 - 10*level;
T = table(string(names), level, arc, fbpOrg, fbpOwn, ours, dErr, secs, 'VariableNames', ...
    {'phantom','level','arcDeg','fbpOrganisers','fbpOwn','proposed','discCentreErrorMm','seconds'});
disp(T); writetable(T, fullfile(root,'results','benchmark.csv'));
L = groupsummary(T, {'level','arcDeg'}, 'sum', {'fbpOrganisers','fbpOwn','proposed'}); disp(L);
writetable(L, fullfile(root,'results','benchmark_levels.csv'));
save(fullfile(root,'results','benchmark.mat'), 'T','L','X','B','Gt','cfg','names');
