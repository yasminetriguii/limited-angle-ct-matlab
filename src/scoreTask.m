function r = scoreTask(data, name, arc, noise, cal, cfg, keep)
%SCORETASK Reconstruct one scan and score it against the reference.
%   arc is [] for the limited scans of the test set, or [start width] to cut an
%   arc from a full scan. noise is [] or [I0 seed] and adds photon noise with I0
%   counts per cell in air. keep = true also returns the images.
if isempty(arc), part = 'limited'; else, part = 'full'; end
[ct, G] = loadHTC(data, name, part);
if ~isempty(arc), ct = limitArc(ct, arc(1), arc(2)); end
if ~isempty(noise)
    st = RandStream('Threefry', 'Seed', noise(2)); m = noise(1)*exp(-ct.sinogram);
    n = max(1, round(m + sqrt(m).*randn(st, size(m))));    % Gaussian limit of Poisson counts
    ct.sinogram = -log(n/noise(1));
end
[BW, o] = reconstructLA(ct, cal, cfg);
r = struct('mcc', mccScore(BW, G), 'seconds', o.time, 'centre', o.centre, 'R', o.R);
if keep, r.x = single(o.x); r.BW = BW; r.G = G; r.info = o; end
end
