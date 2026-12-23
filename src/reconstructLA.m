function [BW, out] = reconstructLA(ct, cal, cfg)
%RECONSTRUCTLA Limited-angle reconstruction of a binary disc phantom.
%   [BW, out] = RECONSTRUCTLA(ct, cal, cfg) returns the segmented material map
%   on a 512-by-512 grid. out.x is the relaxed solution in [0, 1].
%
%   The convex problem and the concave continuation are solved on a 256 grid
%   with binned data. The result starts a short solve at full resolution.
t0 = tic;
[L, g, c, R, out.disc] = prepareScan(ct, cal, cfg);
[Lc, gc] = coarsenScan(L, g, 2, cfg.viewStep, 256);
[u, out.coarse] = solveLevel(Lc, gc, support(gc), cfg, cfg.gamma, []);
out.timeCoarse = toc(t0);
u = min(1, max(0, imresize(u, [512 512], 'bilinear')));
if cfg.fine
    [Lf, gf] = coarsenScan(L, g, 1, cfg.viewStep, 512);
    f = cfg; f.iters = cfg.fineIters;
    [u, out.info, out.residual] = solveLevel(Lf, gf, support(gf), f, cfg.gamma(end), u);
end
out.x = u; out.centre = c; out.R = R; out.phi = mean(g.theta) + pi/2;
BW = u > 0.5; out.time = toc(t0);
    function m = support(h)
        if cfg.useDisc, m = discMask(h, c, R);
        else,           m = discMask(h, [0 0], 0.5*h.N*h.dx); end
    end
end
