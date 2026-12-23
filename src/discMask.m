function m = discMask(g, c, R)
%DISCMASK Pixels whose centre lies inside a disc given in mm.
x = ((1:g.N) - (g.N+1)/2) * g.dx; [X, Y] = meshgrid(x, -x);
m = (X - c(1)).^2 + (Y - c(2)).^2 <= R^2;
end
