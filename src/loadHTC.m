function [ct, G] = loadHTC(root, name, part)
%LOADHTC Load a sinogram and its reference segmentation from HTC 2022.
%   [ct, G] = LOADHTC(root, 'ta', 'full')       teaching phantom ta
%   [ct, G] = LOADHTC(root, '07b', 'limited')   test phantom 07b, limited arc
%   ct.sinogram is returned detector-first (nDet-by-nViews).
if isstrprop(name(1), 'digit')
    s = load(fullfile(root, sprintf('htc2022_%s_%s.mat', name, part)));
    r = load(fullfile(root, sprintf('htc2022_%s_recon_fbp_seg.mat', name)));
else
    d = fullfile(root, 'htc2022_teaching_data');
    s = load(fullfile(d, sprintf('htc2022_%s_full.mat', name)));
    r = load(fullfile(d, sprintf('htc2022_%s_full_recon_fbp_seg.mat', name)));
end
f = fieldnames(s); ct = s.(f{1});
ct.sinogram = double(ct.sinogram)';
f = fieldnames(r); G = logical(r.(f{1}));
end
