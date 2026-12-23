function BW = segmentOtsu(u)
%SEGMENTOTSU Reference segmentation used by the HTC 2022 organisers.
%   Negative values are clipped, Otsu's global threshold is applied and the
%   result is closed with a disc of radius 3 pixels.
u = max(u, 0); u = u / max(u(:));
BW = imclose(u > graythresh(u), strel('disk', 3, 0));
end
