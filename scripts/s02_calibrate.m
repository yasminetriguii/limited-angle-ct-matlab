%S02_CALIBRATE Beam-hardening curve and disc radius from the solid disc.
root = setupPaths();
cal = calibrateScanner(fullfile(root,'data'));
fprintf('Radius: %.3f mm joint fit, %.3f mm reference segmentation\n', cal.R, cal.referenceR);
fprintf('Thin-object attenuation: %.4f 1/mm\n', cal.muEff);
fprintf('Path-length RMS error: %.2f mm linear, %.2f mm corrected\n', cal.rmsLinear, cal.rmsCorrected);
save(fullfile(root,'results','calibration.mat'), 'cal');
writetable(struct2table(rmfield(cal, {'sample','errorMap','angles','centre','edgeCentre','coef'})), ...
    fullfile(root,'results','calibration.csv'));
