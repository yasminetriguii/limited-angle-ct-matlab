%S03B_CONVERGENCE Is the iteration budget large enough on the hardest cases?
%   Six of the lowest-scoring teaching problems are solved
%   with 400, 1500 and 4000 iterations per pass and an inactive stopping rule.
root = setupPaths(); data = fullfile(root,'data'); cal = calibrateScanner(data);
cases = {'tb',50,30; 'tb',230,30; 'tc',65,30; 'tc',245,30; 'tc',155,45; 'td',170,45};
its = [400 1500 4000]; args = {};
for i = 1:size(cases,1), for j = 1:numel(its) %#ok<ALIGN>
    c = defaultConfig(); c.iters = its(j); c.tol = 1e-6;
    args(end+1,:) = [{data}, cases(i,:), {cal, c, c.ratio, {0, c.gamma(2:end)}}]; %#ok<SAGROW>
end, end
R = cell2mat(runTasks('convergence', @tuneTask, args));
T = table(compose('%s, %d deg from %d', string(cases(:,1)), cell2mat(cases(:,3)), cell2mat(cases(:,2))), ...
    reshape(R(:,1),3,[])', reshape(R(:,2),3,[])', 'VariableNames', {'problem','convex','binary'});
T = splitvars(T, {'convex','binary'}, 'NewVariableNames', {compose('convex%d',its), compose('binary%d',its)});
disp(T); writetable(T, fullfile(root,'results','convergence.csv'));
