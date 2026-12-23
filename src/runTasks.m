function R = runTasks(tag, fn, args)
%RUNTASKS Evaluate fn on a list of argument sets in parallel, with resume.
%   R = RUNTASKS(tag, fn, args) returns R{i} = fn(args{i,:}). Each result is
%   saved to results/cache_<tag>.mat as it arrives. If the session ends early,
%   the next call with identical arguments computes only what is missing.
root = fileparts(fileparts(mfilename('fullpath')));
file = fullfile(root, 'results', ['cache_' tag '.mat']);
n = size(args,1); R = cell(n,1); name = func2str(fn);
if isfile(file)
    old = load(file);
    if isequal(old.args, args) && strcmp(old.name, name), R = old.R; end
end
todo = find(cellfun(@isempty, R))';
fprintf('%s: %d of %d tasks to run\n', tag, numel(todo), n);
if isempty(todo), return, end
pool = gcp('nocreate'); if isempty(pool), pool = parpool('Threads'); end
t0 = tic; f(1:numel(todo)) = parallel.FevalFuture;
for j = 1:numel(todo), f(j) = parfeval(pool, fn, 1, args{todo(j),:}); end
stop = onCleanup(@() cancel(f));
for j = 1:numel(todo)
    [k, v] = fetchNext(f); R{todo(k)} = v;
    save(file, 'R', 'args', 'name', '-v7');
    if mod(j, max(1, round(numel(todo)/12))) == 0 || j == numel(todo)
        fprintf('  %3d/%d done, %.0f s\n', j, numel(todo), toc(t0));
    end
end
end
