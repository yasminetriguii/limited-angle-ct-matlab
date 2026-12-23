function g = fanGeometry(ct, N)
%FANGEOMETRY Flat-detector fan-beam geometry for one HTC 2022 sinogram.
%   g = FANGEOMETRY(ct) reads the acquisition metadata of a CtData-type struct
%   and returns the geometry on a 512-by-512 grid. g = FANGEOMETRY(ct, N)
%   uses an N-by-N grid that covers the same field of view.
%
%   Lengths are in mm. Pixel centres lie at ((1:N) - (N+1)/2) * g.dx.
if nargin < 2, N = 512; end
p = ct.parameters;
g.N      = N;
g.dso    = p.distanceSourceOrigin;
g.dsd    = p.distanceSourceDetector;
g.nDet   = p.numDetectorsPost;
g.dDet   = p.pixelSizePost;
g.theta  = deg2rad(double(p.angles(:)'));
g.mag    = g.dsd / g.dso;
g.dx     = (g.dDet / g.mag) * 512 / N;
g.s      = ((1:g.nDet) - (g.nDet + 1)/2) * g.dDet;   % detector coordinate
end
