function D = load_cascade()
% LOAD_CASCADE  The cascade-selection data (data/cascade/).
%   D.sel     table of retained chips: dataset, observer, session, test_chip,
%             chip, stage, final, date, sheet (see README)
%   D.naming  table: dataset, observer, session, chip, category
%   D.focal   table: dataset, observer, session, category, chip
%   D.trials  table with one row per trial: dataset, observer, session,
%             test_chip, final_chip, n_stage (1 x 4: chips remaining at each
%             stage), id (row index into D.sel)
%   Categories are the names used in fig_parameters().categories.
root = fileparts(fileparts(mfilename('fullpath')));
opts = {'TextType', 'string'};
D.sel = readtable(fullfile(root, 'data', 'cascade', 'selections.csv'), opts{:});
D.naming = readtable(fullfile(root, 'data', 'cascade', 'color_naming.csv'), opts{:});
D.focal = readtable(fullfile(root, 'data', 'cascade', 'focal_colors.csv'), opts{:});
% one row per trial (dataset, observer, session, test chip): the final chip, the
% number of chips present at each stage, and the rows of D.sel that belong to it
key = strcat(D.sel.dataset, '|', D.sel.observer, '|', string(D.sel.session), '|', string(D.sel.test_chip));
[ukey, ia, ic] = unique(key, 'stable');
nT = numel(ukey);
dataset = D.sel.dataset(ia); observer = D.sel.observer(ia); session = D.sel.session(ia); test_chip = D.sel.test_chip(ia);
final_chip = zeros(nT,1); n_stage = zeros(nT,4);
for t = 1:nT
    rows = find(ic == t);
    f = rows(D.sel.final(rows) == 1);
    assert(numel(f) == 1);
    final_chip(t) = D.sel.chip(f);
    for k = 1:4
        n_stage(t,k) = sum(D.sel.stage(rows) >= k) + (sum(D.sel.stage(rows) >= k) == 0);   % the final chip survives every stage
    end
end
D.trials = table(dataset, observer, session, test_chip, final_chip, n_stage);
D.trials.rows = accumarray(ic, (1:numel(ic))', [nT 1], @(v) {sort(v)});
end
