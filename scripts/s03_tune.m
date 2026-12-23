%S03_TUNE Select lambda, ratio and gamma on the teaching phantoms.
%   Sixteen limited-angle problems are cut from the four full teaching scans
%   (phantoms ta-td, arcs 30/30/45/60 degrees, different start angles). The
%   test set of the challenge is not read here.
root = setupPaths(); data = fullfile(root,'data');
cal = calibrateScanner(data);
P = {'ta','tb','tc','td'}; arcs = [30 30 45 60]; starts = [20 200 110 290];
if ~exist('grid','var') || ~isstruct(grid)
    grid = struct('lambda',[0.01 0.03 0.1], 'ratio',[1/3 1 3], 'gamma',{{0, [0.05 0.1], [0.15 0.3]}});
end
[pi_, ai] = ndgrid(1:4, 1:4); nC = numel(pi_);
[li, ri, gi] = ndgrid(1:numel(grid.lambda), 1:numel(grid.ratio), 1:numel(grid.gamma));
nG = numel(li); S = zeros(nC, nG); T = zeros(nC,1);
if isempty(gcp('nocreate')), parpool('Processes', min(nC, feature('numcores'))); end
base = defaultConfig();
parfor c = 1:nC
    t = tic; [ct, G] = loadHTC(data, P{pi_(c)}, 'full');
    ct = limitArc(ct, starts(ai(c)) + 15*pi_(c), arcs(ai(c)));
    S(c,:) = tuneOne(ct, G, cal, base, grid); T(c) = toc(t);
end
m = mean(S,1)'; m30 = mean(S(ai<=2,:),1)'; w = min(S,[],1)';
res = table(grid.lambda(li(:))', grid.ratio(ri(:))', cellfun(@max, grid.gamma(gi(:)))', m, m30, w, ...
    'VariableNames', {'lambda','ratio','gammaMax','meanMCC','meanMCC30','worstMCC'});
if exist('tag','var'), f = ['tuning_' tag]; else, f = 'tuning'; end
writetable(res, fullfile(root,'results',[f '.csv']));
save(fullfile(root,'results',[f '.mat']), 'S', 'res', 'grid', 'T');
disp(sortrows(res, 'meanMCC', 'descend')); fprintf('case time %.0f to %.0f s\n', min(T), max(T));

function s = tuneOne(ct, G, cal, cfg, grid)
[L, g, c, R] = prepareScan(ct, cal, cfg);
[L, g] = coarsenScan(L, g, 2, cfg.viewStep, 256);
mask = discMask(g, c, R);
s = zeros(numel(grid.lambda), numel(grid.ratio), numel(grid.gamma));
for i = 1:numel(grid.lambda)
    for j = 1:numel(grid.ratio)
        cfg.lambda = grid.lambda(i); cfg.ratio = grid.ratio(j);
        u0 = solveLevel(L, g, mask, cfg, 0, []);
        for k = 1:numel(grid.gamma)
            u = u0;
            if any(grid.gamma{k} > 0), u = solveLevel(L, g, mask, cfg, grid.gamma{k}, u0); end
            s(i,j,k) = mccScore(imresize(u, [512 512], 'bilinear') > 0.5, G);
        end
    end
end
s = s(:)';
end
