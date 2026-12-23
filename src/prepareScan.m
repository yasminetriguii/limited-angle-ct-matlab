function [L, g, c, R, info] = prepareScan(ct, cal, cfg)
%PREPARESCAN From raw log data to path lengths, geometry and fitted disc.
g = fanGeometry(ct, 512);
b = airOffset(ct.sinogram);
if cfg.useBH, L = beamHardening('apply', b, cal.coef);
else,         L = b * cal.linear; end
[c, R, info] = fitDiscFromSinogram(L, g, cal.R, cfg.wR);
end
