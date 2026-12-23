%S03_TUNE Select the regularisation on the teaching phantoms.
%   Sixteen limited-angle problems are cut from the four full teaching scans
%   (phantoms ta-td; arcs of 30, 30, 45 and 60 degrees at different positions).
%   The test set of the challenge is not read here.
root = setupPaths(); data = fullfile(root,'data');
cal = calibrateScanner(data); base = defaultConfig(); base.ratio = 1; base.gamma = [0 0.1 0.2];
P = {'ta','tb','tc','td'}; arcs = [30 30 45 60]; starts = [20 200 110 230];
lambda = [0.015 0.03 0.06]; ratio = [0.1 0.33 1]; weight = [0 1];
gamma = {0, [0.05 0.1], [0.1 0.2]};
[pi_, ai, li, hi] = ndgrid(1:4, 1:4, 1:numel(lambda), 1:numel(weight)); args = {};
for q = 1:numel(pi_)
    c = base; c.lambda = lambda(li(q)); c.weight = weight(hi(q));
    args(q,:) = {data, P{pi_(q)}, starts(ai(q)) + 15*pi_(q), arcs(ai(q)), cal, c, ratio, gamma}; %#ok<SAGROW>
end
R = runTasks('tuning', @tuneTask, args);
S = zeros(16, numel(lambda), numel(weight), numel(ratio), numel(gamma));
for q = 1:numel(pi_), S(pi_(q)+4*(ai(q)-1), li(q), hi(q), :, :) = R{q}; end
[l, h, r, k] = ndgrid(lambda, weight, ratio, cellfun(@max, gamma)); F = reshape(S, 16, []);
res = table(l(:), r(:), k(:), h(:), mean(F)', mean(F(1:8,:))', min(F)', 'VariableNames', ...
    {'lambda','ratio','gammaMax','weight','meanMCC','meanMCC30','worstMCC'});
writetable(res, fullfile(root,'results','tuning.csv'));
o = sortrows(res, 'meanMCC', 'descend'); disp(o(1:20,:));
% selection rule: near-ties are decided on the hardest arcs
ok = find(res.meanMCC > max(res.meanMCC) - 0.001); [~, j] = max(res.meanMCC30(ok)); b = ok(j);
fprintf('Selected: lambda %.3g, ratio %.2g, gamma %.2g, weight %d\n', res{b,1:4});
d = defaultConfig();
assert(max(abs([d.lambda d.ratio d.gamma(end) d.weight] - res{b,1:4})) < 1e-9, 'defaultConfig differs from the selection');
disp(array2table(reshape(F(:,b),4,4), 'RowNames', P, 'VariableNames', {'arc30a','arc30b','arc45','arc60'}));
