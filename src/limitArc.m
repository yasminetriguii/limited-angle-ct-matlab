function ct = limitArc(ct, startDeg, arcDeg)
%LIMITARC Keep the views with startDeg <= angle <= startDeg + arcDeg.
a = ct.parameters.angles;
assert(startDeg >= a(1) - 1e-9 && startDeg + arcDeg <= a(end) + 1e-9, ...
    'Arc %g to %g deg leaves the measured range.', startDeg, startDeg + arcDeg);
k = a >= startDeg - 1e-9 & a <= startDeg + arcDeg + 1e-9;
ct.sinogram = ct.sinogram(:, k);
ct.parameters.angles = a(k);
end
