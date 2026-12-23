function cal = calibrateScanner(root)
%CALIBRATESCANNER Beam-hardening curve and disc geometry from the solid disc.
%   Disc and response curve are estimated jointly by variable projection. For a
%   trial disc (centre, radius) the chords are known and the optimal polynomial
%   is a linear least-squares problem, so only three nonlinear unknowns remain.
%   Alternating the two fits instead diverges: a radius error is absorbed by the
%   curve, which then moves the detected edge further out.
[ct, G] = loadHTC(root, 'solid_disc', 'full');
ct.sinogram = ct.sinogram(:, 1:8:end); ct.parameters.angles = ct.parameters.angles(1:8:end);
g  = fanGeometry(ct); b = airOffset(ct.sinogram);
[c0, R0] = fitDiscFromSinogram(b, g, 35, 0);
in = b > 0.15;                                  % away from the blurred rim
z  = fminsearch(@(z) misfit(z), [c0, R0], optimset('TolX', 1e-5, 'TolFun', 1e-8));
[cal.rmsCorrected, L, cal.coef] = misfit(z);
Lh = beamHardening('apply', b, cal.coef);
cal.centre = z(1:2); cal.R = z(3);
cal.muEff  = 1/cal.coef(1);                     % 1/mm, thin-object limit
cal.linear = b(in) \ L(in);
cal.rmsLinear = rms(b(in)*cal.linear - L(in));
[cal.edgeCentre, cal.edgeR] = fitDiscFromSinogram(Lh, g, 35, 0);
i = find(in); i = i(1:23:end); cal.sample = [L(i), b(i), Lh(i)];
cal.errorMap = Lh - L; cal.angles = ct.parameters.angles;
cal.referenceR = sqrt(nnz(imfill(G, 'holes'))*g.dx^2/pi);
    function [e, L, coef] = misfit(z)
        L = discChords(g, z(1:2), z(3));
        coef = beamHardening('fit', b(in), L(in));
        e = rms(beamHardening('apply', b(in), coef) - L(in));
    end
end
