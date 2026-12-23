function [S, D] = rayEndpoints(g, k)
%RAYENDPOINTS Source and detector-cell positions for view k.
%   S is 1-by-2, D is nDet-by-2, both in the (x, y) image frame, y upwards.
c = cos(g.theta(k)); s = sin(g.theta(k));
S = g.dso * [s, -c];
D = (g.dsd - g.dso) * [-s, c] + g.s(:) * [c, s];
end
