%S05_ABLATION Remove one ingredient at a time and rescore the test scans.
root = setupPaths(); data = fullfile(root,'data');
cal = calibrateScanner(data); d = defaultConfig(); v = struct('name',{},'cfg',{});
v(1) = struct('name','full method','cfg',d);
c = d; c.gamma = 0;       v(end+1) = struct('name','no concave penalty','cfg',c);
c = d; c.ratio = 1;       v(end+1) = struct('name','isotropic TV','cfg',c);
c = d; c.useBH = false;   v(end+1) = struct('name','no beam-hardening correction','cfg',c);
c = d; c.useDisc = false; v(end+1) = struct('name','no disc constraint','cfg',c);
c = d; c.weight = 1 - d.weight; nm = {'photon-statistics weights','uniform ray weights'};
v(end+1) = struct('name',nm{1 + d.weight},'cfg',c);
c = d; c.fine = false;    v(end+1) = struct('name','coarse grid only','cfg',c);
if ~isequal(d.ratio,1), keep = true(1,7); else, keep = [1 1 0 1 1 1 1] > 0; end
v = v(keep); nV = numel(v);
[s, l] = ndgrid('abc', 1:7); names = compose('%02d%s', l(:), s(:)); n = numel(names);
[ki, vi] = ndgrid(1:n, 1:nV); args = cell(0,7);
for q = 1:n*nV, args(q,:) = {data, names{ki(q)}, [], [], cal, v(vi(q)).cfg, false}; end
R = runTasks('ablation', @scoreTask, args); S = cellfun(@(r) r.mcc, R);
S = reshape(S, 3, 7, nV); P = squeeze(sum(S,1))';
T = [table({v.name}','VariableNames',{'variant'}), array2table(P,'VariableNames',compose('L%d',1:7)), ...
     table(sum(P,2),'VariableNames',{'total'})];
disp(T); writetable(T, fullfile(root,'results','ablation.csv'));
