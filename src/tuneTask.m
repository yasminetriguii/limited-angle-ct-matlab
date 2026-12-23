function s = tuneTask(data, name, start, arc, cal, cfg, ratio, gamma)
%TUNETASK Score one teaching problem over penalty ratios and gamma schedules.
[ct, G] = loadHTC(data, name, 'full'); ct = limitArc(ct, start, arc);
[L, g, c, R] = prepareScan(ct, cal, cfg);
[L, g] = coarsenScan(L, g, 2, cfg.viewStep, 256); mask = discMask(g, c, R);
s = zeros(numel(ratio), numel(gamma));
for j = 1:numel(ratio)
    cfg.ratio = ratio(j); u0 = solveLevel(L, g, mask, cfg, 0, []);
    for k = 1:numel(gamma)
        u = u0;
        if any(gamma{k} > 0), u = solveLevel(L, g, mask, cfg, gamma{k}, u0); end
        s(j,k) = mccScore(imresize(u, [512 512], 'bilinear') > 0.5, G);
    end
end
end
