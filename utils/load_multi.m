function X = load_multi()
% LOAD_MULTI  The multi-color memory data (data/multi/).
%   X.sel    table: observer, mode ('multi'/'single'), session, file, trial,
%            n_test, test_id1..3, selected_id, L, j, g (one row per selected
%            color; a trial without any selection has an empty selected_id)
%   X.tests  table: observer, id, L, j, g, category, class ('focal'/'edge')
root = fileparts(fileparts(mfilename('fullpath')));
opts = {'TextType', 'string'};
% the session column holds dates m:d:yy, which readtable would otherwise parse as durations
sess = @(f) detectImportOptions(f, 'TextType', 'string');
o = sess(fullfile(root, 'data', 'multi', 'selections.csv')); o = setvartype(o, 'session', 'string');
X.sel = readtable(fullfile(root, 'data', 'multi', 'selections.csv'), o);
X.tests = readtable(fullfile(root, 'data', 'multi', 'test_colors.csv'), opts{:});
end
