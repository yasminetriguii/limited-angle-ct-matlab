%S08_ROBUSTNESS Photon noise and position of the arc, on the teaching phantoms.
root = setupPaths(); data = fullfile(root,'data');
cal = calibrateScanner(data); cfg = defaultConfig(); P = {'ta','tb','tc','td'};
% extra photon noise on a 50 degree arc: I0 is the count level in air
I0 = [Inf 3e4 1e4 3e3 1e3 300]; [pi_, ni] = ndgrid(1:4, 1:numel(I0)); args = cell(0,7);
for q = 1:numel(pi_)
    z = []; if isfinite(I0(ni(q))), z = [I0(ni(q)) q]; end
    args(q,:) = {data, P{pi_(q)}, [60 50], z, cal, cfg, false};
end
s = cellfun(@(r) r.mcc, runTasks('noise', @scoreTask, args));
N = array2table([I0', reshape(s,4,[])'], 'VariableNames', [{'I0'}, P]); disp(N);
writetable(N, fullfile(root,'results','robustness_noise.csv'));
% the same objects seen from eleven positions of the arc
arcs = [30 50]; st0 = 0:30:300; [pi_, ai, si] = ndgrid(1:4, 1:2, 1:numel(st0)); args = cell(0,7);
for q = 1:numel(pi_), args(q,:) = {data, P{pi_(q)}, [st0(si(q)) arcs(ai(q))], [], cal, cfg, false}; end
a = reshape(cellfun(@(r) r.mcc, runTasks('position', @scoreTask, args)), 4, 2, []); W = table;
for i = 1:2, for j = 1:4, v = squeeze(a(j,i,:)); W = [W; {arcs(i), P{j}, mean(v), min(v), max(v), std(v)}]; end, end %#ok<AGROW>
W.Properties.VariableNames = {'arcDeg','phantom','mean','min','max','std'}; disp(W);
writetable(W, fullfile(root,'results','robustness_start.csv'));
save(fullfile(root,'results','robustness.mat'), 'N','a','arcs','st0','P');
