% fig2_stimuli_procedure
% Figure 2: stimuli and cascade procedure (Experiment 1).
% (a) The 424 OSA chips at their 13 lightness levels in the j-g plane, with
%     the test chips (rings: Experiment 1a; dots: Experiment 1b).
% (b) A chip in its gray holder.
% (c) Trial procedure and the four stages of the cascade, with the chips
%     retained at each stage of one trial (that of Figure 4a).
% Output: figs/fig2.{png,pdf}

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
chips = load_chips(); D = load_cascade();
txt = {'FontSize', figp.fontsize, 'FontName', figp.fontname};

test20 = unique(D.trials.test_chip(D.trials.dataset == "maruyama_memory"));
test108 = unique(D.trials.test_chip(D.trials.dataset == "sugiyama"));
fprintf('Test chips: %d (Maruyama) and %d (Sugiyama), %d in common\n', numel(test20), numel(test108), numel(intersect(test20, test108)));

W = figp.twocolumn; H = 12.4;
fig = new_figure(W, H);

%% (a) the 13 lightness planes, two rows; the level of each plane is written above it
pw = 2.42; ph = 2.1; x0 = 0.75; y0 = 0.8; gapx = 0.07; rowgap = 1.2;
Ls = chips.L_levels;
for i = 1:13
    row = (i > 7); col = i - 1 - 7*row;
    ax = place_axes(fig, [x0 + col*(pw+gapx), y0 + row*(ph+rowgap), pw, ph]);
    if i == 1, ax_a = ax; end
    draw_chip_plane(ax, chips, Ls(i));
    % test chips
    c108 = intersect(find(chips.ljg(:,1) == Ls(i)), test108);
    dotcol = 'k'; if Ls(i) < 0, dotcol = 'w'; end   % white dots on the dark levels, where black would vanish
    plot(ax, chips.ljg(c108,2), chips.ljg(c108,3), '.', 'Color', dotcol, 'MarkerSize', 4);
    c20 = intersect(find(chips.ljg(:,1) == Ls(i)), test20);
    plot(ax, chips.ljg(c20,2), chips.ljg(c20,3), 'o', 'MarkerSize', 4.2, 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
    format_jg_axes(ax, 'Labels', false, 'Ticks', true);
    ax.XTick = -7:4:13; ax.YTick = -11:4:7;
    if ~(i == 1 || i == 8), ax.XTickLabel = []; ax.YTickLabel = []; end
    plane_title(ax, sprintf('{\\itL} = %d', Ls(i)), figp);
    if i == 8, xlabel(ax, 'Yellowness, {\itj}'); ylabel(ax, 'Greenness, {\itg}'); end
    if i == 1, ylabel(ax, 'Greenness, {\itg}'); end
end
% key for the test chips, in the empty 14th cell
ax = place_axes(fig, [x0 + 6*(pw+gapx), y0 + (ph+rowgap), pw, ph]); axis(ax, 'off');
xlim(ax, [0 1]); ylim(ax, [0 1]);
plot(ax, 0.10, 0.80, 'o', 'MarkerSize', 4.2, 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
text(ax, 0.22, 0.80, {'20 test chips', '(Exp. 1a)'}, txt{:});
plot(ax, 0.10, 0.40, '.', 'Color', 'k', 'MarkerSize', 5);
text(ax, 0.22, 0.40, {'108 test chips', '(Exp. 1b)'}, txt{:});
panel_letter(fig, ax_a, '(a)');

%% (b) the chip holder
by = 8.1;
ax = place_axes(fig, [0.9 by 3.6 3.6]); axis(ax, 'off'); ax.Color = 'none';
xlim(ax, [-0.6 3.4]); ylim(ax, [-0.6 3.4]); ax.DataAspectRatio = [1 1 1];
patch(ax, [0 3 3 0], [0 0 3 3], [0.53 0.53 0.53], 'EdgeColor', 'k', 'LineWidth', 0.5);
th = linspace(0, 2*pi, 100); r = 1.25/2 * (3/6) * 2;  % 2.5 cm of 6 cm
c = 73;
patch(ax, 1.5 + r*cos(th), 1.5 + r*sin(th), chips.rgb(c,:), 'EdgeColor', 'none');
% dimensions
plot(ax, [0 3], [-0.25 -0.25], 'k-', 'LineWidth', 0.5); plot(ax, [0 0; 3 3]', [-0.35 -0.15; -0.35 -0.15]', 'k-', 'LineWidth', 0.5);
text(ax, 1.5, -0.3, '6 cm', txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
ya = 1.5 - r - 0.18;
plot(ax, [1.5-r 1.5+r], [ya ya], 'k-', 'LineWidth', 0.5); plot(ax, [1.5-r 1.5-r; 1.5+r 1.5+r]', ya + [-0.08 0.08; -0.08 0.08]', 'k-', 'LineWidth', 0.5);
text(ax, 1.5, ya - 0.05, '2.5 cm (3°)', txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
text(ax, 0.1, 2.9, {'gray', 'N 5.5'}, txt{:}, 'Color', 'w', 'VerticalAlignment', 'top');
panel_letter(fig, ax, '(b)');

%% (c) the time course and the cascade
cx = 5.2; cy = by;
ax = place_axes(fig, [cx cy 12.4 3.6]); axis(ax, 'off'); ax.Color = 'none';
xlim(ax, [0 12.4]); ylim(ax, [0 3.6]); ax.YDir = 'reverse'; ax.DataAspectRatio = [1 1 1];
% timeline boxes
patch(ax, [0 1.7 1.7 0], [0.2 0.2 1.0 1.0], chips.rgb(c,:), 'EdgeColor', 'k', 'LineWidth', 0.4);
text(ax, 0.85, 1.15, {'test chip', '10 s'}, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
patch(ax, [2.0 3.7 3.7 2.0], [0.2 0.2 1.0 1.0], [0.15 0.15 0.15], 'EdgeColor', 'k', 'LineWidth', 0.4);
text(ax, 2.85, 1.15, {'eyes closed', '30 s'}, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
% the cascade: the chips retained at each stage of the trial, ordered by distance from the test chip
stage_x = [4.3 6.5 8.7 10.9];
t = find(D.trials.dataset == "maruyama_memory" & D.trials.observer == "O1" & D.trials.test_chip == c & D.trials.session == 1);
assert(numel(t) == 1);
labels = {{'stage 1', 'reject chips', 'clearly different'}, {'stage 2', 'reject chips', 'probably different'}, ...
          {'stage 3', 'keep every chip', 'that could be it'}, {'stage 4', 'choose', 'one chip'}};
for k = 1:4
    sel = candidate_set(D, t, k);
    dd = chips.ljg(sel,:) - chips.ljg(c,:); [~, ord] = sort(sqrt(2*dd(:,1).^2 + dd(:,2).^2 + dd(:,3).^2)); sel = sel(ord);
    n = numel(sel); cols = 6; if k > 1, cols = 4; end
    for i = 1:n
        r = floor((i-1)/cols); cc = mod(i-1, cols);
        x = stage_x(k) + cc*0.24; y = 0.2 + r*0.24;
        patch(ax, x + [0 0.21 0.21 0], y + [0 0 0.21 0.21], chips.rgb(sel(i),:), 'EdgeColor', 'none');
    end
    text(ax, stage_x(k), 1.55, labels{k}{1}, txt{:}, 'FontWeight', 'bold', 'VerticalAlignment', 'top');
    text(ax, stage_x(k), 1.85, labels{k}(2:3), txt{:}, 'VerticalAlignment', 'top');
end
arr = @(x1, x2, y) [plot(ax, [x1 x2], [y y], 'k-', 'LineWidth', 0.5), plot(ax, x2, y, 'k>', 'MarkerSize', 3, 'MarkerFaceColor', 'k')];
arr(3.8, 4.15, 0.5);
arr_from = [1.55 1.05 0.8];
for k = 1:3, arr(stage_x(k) + arr_from(k) + 0.15, stage_x(k+1) - 0.35, 0.5); end
panel_letter(fig, ax, '(c)');

export_panel(fig, 'fig2');

function plane_title(ax, str, figp)
% a short title above the panel, left-aligned with the plot area
t = title(ax, str, 'FontSize', figp.fontsize, 'FontName', figp.fontname, 'FontWeight', 'normal');
t.Units = 'normalized'; t.Position = [0 1.02 0]; t.HorizontalAlignment = 'left'; t.VerticalAlignment = 'bottom';
end
