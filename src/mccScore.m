function s = mccScore(I, G)
%MCCSCORE Matthews correlation coefficient, the HTC 2022 score.
I = logical(I(:)); G = logical(G(:));
TP = sum(I & G); FP = sum(I & ~G); FN = sum(~I & G); TN = sum(~I & ~G);
d = sqrt((TP+FP)*(TP+FN)*(TN+FP)*(TN+FN));
if d == 0, s = 0; else, s = (TP*TN - FP*FN)/d; end
end
