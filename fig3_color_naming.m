% fig3_color_naming
% Figure 3: categorical color naming in Experiments 1a and 1b (seven observers).
% (a) Majority category of each chip; tile size shows the agreement among observers.
% (b) Focal chips of each observer.
% (c) Number of chips given each category name by all, a majority or a
%     minority of the observers.
% (d) Number of chips named consistently across the two sessions, per observer.
% Output: figs/fig3.{png,pdf}; the counts are printed.

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
chips = load_chips(); D = load_cascade();
txt = {'FontSize', figp.fontsize, 'FontName', figp.fontname};

obs = {"maruyama", "O1"; "maruyama", "O2"; "maruyama", "O3"; "maruyama", "O4"; "sugiyama", "O5"; "sugiyama", "O6"; "sugiyama", "O7"};
nO = size(obs, 1);
cats = zeros(424, nO); foc = zeros(11, nO);
for i = 1:nO
    cats(:, i) = category_map(D.naming, obs{i,1}, obs{i,2});
    f = focal_chips(D.focal, obs{i,1}, obs{i,2}); foc(:, i) = f(:, 1);
    fprintf('%s %s: %d of 424 chips named consistently in both sessions\n', obs{i,1}, obs{i,2}, sum(cats(:,i) > 0));
end
% majority category per chip
maj = zeros(424, 1); agree = zeros(424, 1);
for c = 1:424
    v = cats(c, cats(c,:) > 0);
    if isempty(v), continue; end
    m = mode(v); n = sum(v == m);
    if n > nO/2, maj(c) = m; agree(c) = n; end
end
n_all = sum(agree == nO); n_maj = sum(maj > 0 & agree < nO); n_none = sum(maj == 0);
fprintf('Chips with the same category from all %d observers: %d; majority only: %d; no majority: %d\n', nO, n_all, n_maj, n_none);
for ci = 1:11
    fprintf('  %-7s %3d chips (majority), focal chips: %s\n', figp.categories{ci}, sum(maj == ci), mat2str(foc(ci, foc(ci,:) > 0)));
end

W = figp.twocolumn; H = 12.9;
fig = new_figure(W, H);
%% (a) majority maps, two rows of seven; the level of each plane is written above it
pw = 2.42; ph = 2.1; x0 = 0.75; y0 = 0.8; gapx = 0.07; rowgap = 1.2;
Ls = chips.L_levels;
for i = 1:13
    row = (i > 7); col = i - 1 - 7*row;
    ax = place_axes(fig, [x0 + col*(pw+gapx), y0 + row*(ph+rowgap), pw, ph]);
    if i == 1, ax_a = ax; end
    idx = find(chips.ljg(:,1) == Ls(i));
    for c = idx'
        if maj(c) > 0
            % the tile grows with the number of observers that agree (4 of 7 smallest, 7 largest)
            [x, y] = diamond(chips.ljg(c,2), chips.ljg(c,3), tile_size(agree(c), nO));
            col_c = figp.col.category(maj(c),:);
            ec = 'none'; if maj(c) == 9, ec = [0.6 0.6 0.6]; end     % the white category needs an outline
            patch(ax, x, y, col_c, 'EdgeColor', ec, 'LineWidth', 0.3);
        else
            % no majority: a small open circle
            plot(ax, chips.ljg(c,2), chips.ljg(c,3), 'o', 'MarkerSize', 2.4, 'MarkerEdgeColor', [0.55 0.55 0.55], 'LineWidth', 0.4);
        end
    end
    format_jg_axes(ax, 'Labels', false, 'Ticks', true);
    if ~(i == 1 || i == 8), ax.XTickLabel = []; ax.YTickLabel = []; end
    t = title(ax, sprintf('{\\itL} = %d', Ls(i)), txt{:}, 'FontWeight', 'normal');
    t.Units = 'normalized'; t.Position = [0 1.02 0]; t.HorizontalAlignment = 'left'; t.VerticalAlignment = 'bottom';
    if i == 8, xlabel(ax, 'Yellowness, {\itj}'); ylabel(ax, 'Greenness, {\itg}'); end
    if i == 1, ylabel(ax, 'Greenness, {\itg}'); end
end
% key: the category colors, in the empty 14th cell (two columns)
kx = 15.35; kw = 2.4;    % the key must end inside the 17.8-cm canvas
ax = place_axes(fig, [kx, y0 + (ph+rowgap) - 0.35, kw, ph]); axis(ax, 'off'); xlim(ax, [0 1]); ylim(ax, [0 1]); ax.YDir = 'reverse';
for ci = 1:11
    r = mod(ci-1, 6); cc = floor((ci-1)/6);
    patch(ax, 0.02 + cc*0.47 + [0 0.09 0.09 0], 0.02 + r*0.125 + [0 0 0.10 0.10], figp.col.category(ci,:), 'EdgeColor', [0.5 0.5 0.5], 'LineWidth', 0.2);
    text(ax, 0.14 + cc*0.47, 0.07 + r*0.125, figp.category_label{ci}, txt{:});
end
% size key: the tile grows with the number of observers that agree (4 to 7)
text(ax, 0.02, 0.88, 'agreement (4 to 7):', txt{:}, 'VerticalAlignment', 'middle');   % a little below the category names
for a = ceil(nO/2):nO   % the four diamonds centered under the label, clear of it
    s = 0.12*tile_size(a, nO)/0.94; xk = 0.2 + (a - ceil(nO/2))*0.2;
    patch(ax, xk + s/kw*[-1 0 1 0], 1.04 + s/ph*[0 -1 0 1], [0.45 0.45 0.45], 'EdgeColor', 'none', 'Clipping', 'off');   % just below the axes, which are not drawn
end
panel_letter(fig, ax_a, '(a)', 'Gap', 0.35);   % a little higher, clear of the L = -7 label

%% (b) focal chips
ry = 8.3;    % top of the second block of panels
ax = place_axes(fig, [1.1 ry 4.0 3.6]);
for ci = 1:8
    shp = category_outline(chips, maj, ci, []);
    if shp.NumRegions > 0, plot(ax, shp, 'FaceColor', figp.col.category(ci,:), 'FaceAlpha', 0.12, 'EdgeColor', 'none'); end
end
mk = {'o', 's', 'd', '^', 'v', '>', '<'};
rng(1);
for i = 1:nO
    for ci = 1:11
        c = foc(ci, i); if c == 0, continue; end
        jit = 0.7*(rand(1,2) - 0.5);
        ec = figp.col.category(ci,:); if ci == 9, ec = [0.45 0.45 0.45]; end   % white category: gray outline, or the symbol vanishes
        plot(ax, chips.ljg(c,2) + jit(1), chips.ljg(c,3) + jit(2), mk{i}, 'MarkerSize', 3.0, 'MarkerFaceColor', chips.rgb(c,:), 'MarkerEdgeColor', ec, 'LineWidth', 0.6);
    end
end
format_jg_axes(ax);
% key to the observer symbols, in one row above the plot
axk = place_axes(fig, [1.0 ry - 0.5 4.6 0.3]); axis(axk, 'off'); xlim(axk, [0 4.6]); ylim(axk, [0 1]);
for i = 1:nO
    xk = 0.08 + (i-1)*0.65;   % a little space between the entries
    plot(axk, xk, 0.5, mk{i}, 'MarkerSize', 3.0, 'MarkerFaceColor', [0.75 0.75 0.75], 'MarkerEdgeColor', [0.35 0.35 0.35], 'LineWidth', 0.6);
    text(axk, xk + 0.12, 0.5, sprintf('O%d', i), txt{:}, 'VerticalAlignment', 'middle');
end
panel_letter(fig, ax, '(b)', 'TopAxes', axk);

%% (c) agreement by category
ax = place_axes(fig, [6.8 ry 5.0 3.4]);
% three layers per category: chips named so by all seven observers, by a majority (4 to 6), and by fewer than four
counts = zeros(11, 3);
for ci = 1:11
    counts(ci, 1) = sum(maj == ci & agree == nO);
    counts(ci, 2) = sum(maj == ci & agree < nO);
    counts(ci, 3) = sum(any(cats == ci, 2) & maj ~= ci);
end
fprintf('Chips per category named by any observer: %s\n', mat2str(sum(counts, 2)'));
b = bar(ax, 1:11, counts, 'stacked', 'BarWidth', 0.7, 'EdgeColor', [0.5 0.5 0.5], 'LineWidth', 0.3);
b(1).FaceColor = 'flat'; b(1).CData = figp.col.category; b(2).FaceColor = 'flat'; b(2).CData = 0.55 + 0.45*figp.col.category;
b(3).FaceColor = 'flat'; b(3).CData = 0.82 + 0.18*figp.col.category;
format_axes(ax, 'y'); ax.XTick = 1:11; ax.XTickLabel = figp.category_label; ax.XTickLabelRotation = 45;
ylabel(ax, 'Number of chips'); xlim(ax, [0.3 11.7]); ylim(ax, [0 150]);
% key
patch(ax, 7.0 + [0 0.5 0.5 0], 136 + [0 0 7 7], [0.3 0.3 0.3], 'EdgeColor', 'none');
text(ax, 7.7, 139.5, 'all 7 agree', txt{:}, 'VerticalAlignment', 'middle');
patch(ax, 7.0 + [0 0.5 0.5 0], 123 + [0 0 7 7], [0.65 0.65 0.65], 'EdgeColor', 'none');
text(ax, 7.7, 126.5, 'majority', txt{:}, 'VerticalAlignment', 'middle');
patch(ax, 7.0 + [0 0.5 0.5 0], 110 + [0 0 7 7], [0.86 0.86 0.86], 'EdgeColor', 'none');
text(ax, 7.7, 113.5, 'minority', txt{:}, 'VerticalAlignment', 'middle');
panel_letter(fig, ax, '(c)');

%% (d) per-observer consistency
ax = place_axes(fig, [13.3 ry 4.2 3.4]);
cons = sum(cats > 0, 1);
labels = cellfun(@char, obs(:,2), 'UniformOutput', false);
bar(ax, 1:nO, cons, 'FaceColor', [0.6 0.6 0.6], 'EdgeColor', 'none', 'BarWidth', 0.6);
format_axes(ax, 'y'); ax.XTick = 1:nO; ax.XTickLabel = labels; ylim(ax, [0 424]); ax.YTick = 0:100:400;
ylabel(ax, {'Chips named', 'consistently'}); xlabel(ax, 'Observer');
panel_letter(fig, ax, '(d)');

export_panel(fig, 'fig3');

function s = tile_size(agree, nO)
% Side of a chip's tile in (a) from the number of observers that agree: 0.55 at a bare majority, 0.94 at all.
s = 0.55 + 0.39*(agree - ceil(nO/2)) / (nO - ceil(nO/2));
end
