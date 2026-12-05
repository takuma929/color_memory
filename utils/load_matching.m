function M = load_matching()
% LOAD_MATCHING  The CRT memory-matching data (data/matching/).
%   M.match   table: observer, test_set, session, trial, test_id, test_L, test_j,
%             test_g, match_id, match_L, match_j, match_g
%   M.naming  table: observer, session, id, L, j, g, category (the 1355 CRT colors)
%   M.focal   table: observer, category, id, L, j, g
%   M.stim    table of the 1355 CRT colors: id, L, j, g, x, y, Y, R, G, B
%   M.rgb     1355 x 3 sRGB rendering in [0, 1]
root = fileparts(fileparts(mfilename('fullpath')));
opts = {'TextType', 'string'};
% the session column holds dates m:d:yy, which readtable would otherwise parse as durations
sess = @(f) detectImportOptions(f, 'TextType', 'string');
o = sess(fullfile(root, 'data', 'matching', 'matching.csv')); o = setvartype(o, 'session', 'string');
M.match = readtable(fullfile(root, 'data', 'matching', 'matching.csv'), o);
M.naming = readtable(fullfile(root, 'data', 'matching', 'color_naming.csv'), opts{:});
M.focal = readtable(fullfile(root, 'data', 'matching', 'focal_colors.csv'), opts{:});
M.stim = readtable(fullfile(root, 'data', 'matching', 'crt_stimuli.csv'), opts{:});
assert(all(M.stim.id' == 1:1355));
M.ljg = [M.stim.L M.stim.j M.stim.g];
M.rgb = [M.stim.R M.stim.G M.stim.B]/255;
% M.index: "L,j,g" -> color id, for looking colors up by their coordinates
M.index = containers.Map(arrayfun(@(i) sprintf('%d,%d,%d', M.ljg(i,:)), 1:size(M.ljg,1), 'UniformOutput', false), num2cell((1:1355)'));
end
