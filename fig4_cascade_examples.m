% fig4_cascade_examples
% Figure 4: five example trials of Experiment 1a, each in the j-g (top) and
% j-L (bottom) planes: the test chip, the final choice, the shift between
% them, and the observer's category regions and focal chips.
% Output: figs/fig4.{png,pdf}; the composition of the retained sets is printed.

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
chips = load_chips(); D = load_cascade();

% dataset, observer, test chip, session, title
ex = {"maruyama_memory", "O1", 73, 1, {'brown chip near the focal', 'color: kept within brown'};
      "maruyama_memory", "O2", 152, 1, {'green chip at the yellow', 'border: kept within green'};
      "maruyama_memory", "O1", 280, 1, {'pink/orange border,', 'session 1: pink'};
      "maruyama_memory", "O1", 280, 2, {'the same chip,', 'session 2: orange'};
      "maruyama_memory", "O3", 190, 1, {'beige chip between', 'three categories'}};
W = figp.twocolumn; H = 9.15;
fig = new_figure(W, H);
pw = 3.05; x0 = 0.95; gap = 0.42; ytop = 1.35;
% one column per example; (d) is drawn before (c), which shares its frame and categories
lims_d = [];
for i = [1 2 4 3 5]
    t = find(D.trials.dataset == ex{i,1} & D.trials.observer == ex{i,2} & D.trials.test_chip == ex{i,3} & D.trials.session == ex{i,4});
    assert(numel(t) == 1);
    cat = category_map(D.naming, "maruyama", ex{i,2});
    f = focal_chips(D.focal, "maruyama", ex{i,2}); foc = f(:, 1);   % the naming data are filed under "maruyama"
    if size(f, 2) > 1, foc(foc == 0) = f(foc == 0, 2); end
    c = ex{i,3};
    fprintf('%s chip %d: consistent category %s; focal chips %s\n', ex{i,2}, c, mat2str(cat(c)), mat2str(foc'));
    extra = {}; if i == 3, extra = {'Limits', lims_d, 'Categories', [7 8]}; end   % (c) in the frame of (d), pink and orange only
    lims = draw_cascade_trial(fig, [x0 + (i-1)*(pw+gap), ytop, pw], D, chips, t, cat, 'Labels', i == 1, 'Focal', foc, 'Window', [12 12 10], 'LLabel', true, extra{:});
    if i == 4, lims_d = lims; end
    % panel letter and title lines
    xa = x0 + (i-1)*(pw+gap);
    panel_label(fig, xa - 0.1, 0.0, sprintf('(%s)', char('a'+i-1)));
    panel_label(fig, xa, 0.42, sprintf('%s, (%d, %d, %d), session %d', ex{i,2}, chips.ljg(c,:), ex{i,4}), 'FontWeight', 'normal', 'FontSize', figp.fontsize - 0.5);
    panel_label(fig, xa, 0.69, ex{i,5}, 'FontWeight', 'normal', 'FontSize', figp.fontsize - 0.5, 'Color', figp.col.gray);
    % composition of the retained set at each stage
    for k = 1:4
        cs = candidate_set(D, t, k); cc = cat(cs); cc = cc(cc > 0);
        h = histcounts(cc, 0.5:11.5);
        [~, ord] = sort(h, 'descend');
        fprintf('%s chip %d s%d stage %d: %d chips: %s\n', ex{i,2}, c, ex{i,4}, k, numel(cs), ...
            strjoin(arrayfun(@(j) sprintf('%s %d', figp.categories{j}, h(j)), ord(h(ord) > 0), 'UniformOutput', false), ', '));
    end
end
% key
ax = place_axes(fig, [0.9 8.6 16.5 0.4]); axis(ax, 'off'); xlim(ax, [0 16.5]); ylim(ax, [0 1]);
x = 0.2;
plot(ax, x, 0.5, 'o', 'MarkerSize', 7.5, 'MarkerEdgeColor', figp.col.test, 'LineWidth', 1.2);
text(ax, x + 0.3, 0.5, 'test chip', 'FontSize', figp.fontsize, 'FontName', figp.fontname, 'VerticalAlignment', 'middle');
x = x + 2.0;
plot(ax, x, 0.5, 'o', 'MarkerSize', 7.5, 'MarkerFaceColor', [0.75 0.75 0.75], 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
text(ax, x + 0.3, 0.5, 'final choice', 'FontSize', figp.fontsize, 'FontName', figp.fontname, 'VerticalAlignment', 'middle');
x = x + 2.3;
draw_arrow(ax, [x - 0.3 0.5], [x + 0.5 0.5], 'k', 'LineWidth', 0.7, 'HeadLength', 0.10, 'HeadWidth', 0.075);
text(ax, x + 0.8, 0.5, 'shift from test chip to final choice', 'FontSize', figp.fontsize, 'FontName', figp.fontname, 'VerticalAlignment', 'middle');
x = x + 5.6;
plot(ax, x, 0.5, 'p', 'MarkerSize', 9, 'MarkerFaceColor', [0.75 0.75 0.75], 'MarkerEdgeColor', 'k', 'LineWidth', 0.3);
text(ax, x + 0.3, 0.5, 'focal chip (filled with the category color)', 'FontSize', figp.fontsize, 'FontName', figp.fontname, 'VerticalAlignment', 'middle');
export_panel(fig, 'fig4');
