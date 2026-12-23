function ct = limitArc(ct, startDeg, arcDeg)
%LIMITARC Keep the views with startDeg <= angle <= startDeg + arcDeg.
a = ct.parameters.angles;
k = a >= startDeg - 1e-9 & a <= startDeg + arcDeg + 1e-9;
ct.sinogram = ct.sinogram(:, k);
ct.parameters.angles = a(k);
end
