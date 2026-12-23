function root = setupPaths()
%SETUPPATHS Add the library to the path and return the repository root.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'src'), fullfile(root,'scripts'), fullfile(root,'tests'));
if ~isfolder(fullfile(root,'results')), mkdir(fullfile(root,'results')); end
if ~isfolder(fullfile(root,'docs','figures')), mkdir(fullfile(root,'docs','figures')); end
end
