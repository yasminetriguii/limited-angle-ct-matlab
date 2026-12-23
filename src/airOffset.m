function b = airOffset(b)
%AIROFFSET Remove the residual log-attenuation measured in air.
%   The flat-field correction leaves an offset of about 0.013. It is estimated
%   per view from the 20 outermost detector cells on each side.
b = b - median(b([1:20, end-19:end], :), 1);
end
