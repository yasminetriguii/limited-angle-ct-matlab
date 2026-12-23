%S01_EXPLORE Check geometry and data quality before any modelling.
root = setupPaths(); data = fullfile(root,'data');
ct = loadHTC(data, '07a', 'full');
ct = limitArc(ct, 0, 359.75);                       % 360 repeats the first view
g  = fanGeometry(ct); u = fbpFan(ct.sinogram, g);
r  = load(fullfile(data,'htc2022_07a_recon_fbp.mat')); r = double(r.reconFullFbp);
fprintf('Correlation with the reference reconstruction: %.5f\n', corr2(u, r));
fprintf('Scale ratio (reference is per pixel): %.5f, pixel %.5f mm\n', u(:)\r(:), g.dx);
names = [{'solid_disc','ta','tb','tc','td'}, compose('0%d%s', repmat((1:7)',3,1), repelem('abc',7)')'];
T = table('Size',[numel(names) 7],'VariableTypes',["string",repmat("double",1,6)], ...
    'VariableNames',{'phantom','views','firstAngle','lastAngle','airOffset','airNoise','maxAttenuation'});
for k = 1:numel(names)
    c = loadHTC(data, names{k}, 'limited'); b = c.sinogram; a = c.parameters.angles;
    e = b([1:20 end-19:end],:);
    T(k,:) = {names{k}, numel(a), a(1), a(end), mean(e(:)), std(e(:)), max(b(:))};
end
disp(T); writetable(T, fullfile(root,'results','data_summary.csv'));
