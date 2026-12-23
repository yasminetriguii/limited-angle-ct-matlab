function cfg = defaultConfig()
%DEFAULTCONFIG Reconstruction settings, selected on the teaching phantoms only.
%   Rule used in s03_tune: among settings within 0.001 of the best mean MCC,
%   take the one with the highest mean on the 30 degree arcs.
cfg.lambda    = 0.03;          % TV weight per view and per mm
cfg.ratio     = 0.33;          % penalty along the beam / across the beam
cfg.gamma     = [0 0.05 0.1];  % concave penalty per view and per mm^2
cfg.weight    = 1;             % 1: weight rays by photon statistics, 0: uniform
cfg.iters     = 400;           % PDHG iterations per pass, coarse grid
cfg.tol       = 1e-4;          % relative change that ends a pass
cfg.viewStep  = 2;             % use every second view (1 degree spacing)
cfg.fine      = true;          % refine at full resolution
cfg.fineIters = 200;
cfg.useDisc   = true;          % restrict unknowns to the fitted disc
cfg.useBH     = true;          % linearise the detector response
cfg.wR        = 100;           % weight of the radius prior in the disc fit
end
