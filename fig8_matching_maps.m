% fig8_matching_maps
% Figure 8: memory matching on the CRT (Experiment 2).
% (a) Trial procedure.
% (b-d) For each observer (O5, O10, O7; one row each), an arrow from each of
%     the 203 test colors to the mean of its five matches in the j-g plane,
%     in four bands of test lightness, over the observer's category regions
%     and focal colors.
% Output: figs/fig8.{png,pdf}

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
M = load_matching();

W = figp.twocolumn; H = 18.4;
fig = new_figure(W, H);
txt = {'FontSize', figp.fontsize, 'FontName', figp.fontname};

%% (a) time course
ax = place_axes(fig, [0.6 0.9 6.2 3.72]); axis(ax, 'off'); ax.Color = 'none';   % 5 x 3 data units, drawn 6.2 cm wide
xlim(ax, [0 5]); ylim(ax, [0 3.0]); ax.YDir = 'reverse'; ax.DataAspectRatio = [1 1 1];
c_gray = [0.48 0.48 0.48];
gray_id = M.index('-2,0,0');
draw_frame = @(x, y, col) [patch(ax, x + [0 1.4 1.4 0], y + [0 0 1.4 1.4], c_gray, 'EdgeColor', 'k', 'LineWidth', 0.4), ...
                            patch(ax, x + 0.7 + 0.23*[-1 1 1 -1], y + 0.7 + 0.23*[-1 -1 1 1], col, 'EdgeColor', 'none')];
tid = M.index('0,6,-8');
draw_frame(0.1, 0.1, M.rgb(tid,:));
text(ax, 0.8, 1.6, {'test color', '5 s'}, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
draw_frame(1.8, 0.1, M.rgb(gray_id,:));
text(ax, 2.5, 1.6, {'gray', '30 s'}, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
draw_frame(3.5, 0.1, M.rgb(M.index('0,7,-7'),:));
text(ax, 4.2, 1.6, {'adjust to', 'the memory'}, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
plot(ax, [1.55 1.75], [0.8 0.8], 'k-', 'LineWidth', 0.5); plot(ax, [3.25 3.45], [0.8 0.8], 'k-', 'LineWidth', 0.5);
panel_letter(fig, ax, '(a)');

%% maps: rows = observers, columns = bands of lightness (of the test color)
obs = ["O5" "O10" "O7"];
bands = {[-7 -6 -5], [-4 -3 -2], [-1 0 1], [2 3 4 5]};
colx = [1.0 5.25 9.5 13.75]; pw = 3.9; rowy = [4.9 9.3 13.7];
letters = {'(b)', '(c)', '(d)'};
for r = 1:3
    o = obs(r);
    cat = crt_category_map(M.naming, o);
    rr = M.match(M.match.observer == o, :);
    fc = M.focal(M.focal.observer == o, :);
    % the mean of the five matches of every test color, in the j-g plane
    [tid, ~, it] = unique(rr.test_id);
    mj = accumarray(it, rr.match_j, [], @mean); mg = accumarray(it, rr.match_g, [], @mean); nmatch = accumarray(it, 1);
    for c = 1:4
        Ls = bands{c};
        ax = place_axes(fig, [colx(c) rowy(r) pw pw]);
        % category regions at these levels (union of the tiles of the colors of each category)
        for ci = 1:11
            idx = find(cat == ci & ismember(M.ljg(:,1), Ls));
            if isempty(idx), continue; end
            shp = polyshape();
            pts = unique(M.ljg(idx, 2:3), 'rows');
            for i = 1:size(pts,1)
                shp = union(shp, polyshape(pts(i,1) + [1 0 -1 0]*1.001, pts(i,2) + [0 1 0 -1]*1.001));
            end
            plot(ax, shp, 'FaceColor', figp.col.category(ci,:), 'FaceAlpha', 0.06, 'EdgeColor', 0.45 + 0.55*figp.col.category(ci,:), 'LineWidth', 0.5);
        end
        % an arrow from each test color to the mean of its matches, and a black dot at the test color
        sel = find(ismember(M.ljg(tid, 1), Ls));
        for i = sel'
            id = tid(i); tj = M.ljg(id,2); tg = M.ljg(id,3);
            if hypot(mj(i) - tj, mg(i) - tg) > 0.05   % an arrow from the test color to the mean of its matches
                draw_arrow(ax, [tj tg], [mj(i) mg(i)], [0.3 0.3 0.3], 'LineWidth', 0.5, 'HeadLength', 0.07, 'HeadWidth', 0.06);
            end
        end
        for i = sel'
            id = tid(i);
            plot(ax, M.ljg(id,2), M.ljg(id,3), 'o', 'MarkerSize', 1.6, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'none');
        end
        % focal colors at these levels
        for i = 1:height(fc)
            if ismember(fc.L(i), Ls)
                plot(ax, fc.j(i), fc.g(i), 'p', 'MarkerSize', 7, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
            end
        end
        % axis labels on the outer panels only (left column: g; bottom row: j)
        format_jg_axes(ax, 'Labels', true);
        if c > 1, ax.YLabel.String = ''; end
        if r < 3, ax.XLabel.String = ''; end
        t = title(ax, sprintf('%s, {\\itL} = %d to %d', o, Ls(1), Ls(end)), txt{:}, 'FontWeight', 'normal');
        t.Units = 'normalized'; t.Position = [0 1.02 0]; t.HorizontalAlignment = 'left'; t.VerticalAlignment = 'bottom';
        if c == 1, panel_letter(fig, ax, letters{r}, 'X', 0.3); end
        fprintf('%s L = %s: %d test colors (%d matches), %d focal colors; mean shift of the match means %.2f OSA units in j-g\n', ...
            o, mat2str(Ls), numel(sel), sum(nmatch(sel)), sum(ismember(fc.L, Ls)), mean(hypot(mj(sel) - M.ljg(tid(sel),2), mg(sel) - M.ljg(tid(sel),3))));
    end
end
% key: the test color, the mean of its matches, the focal-color symbol
ax = place_axes(fig, [8.3 3.7 9.3 0.4]); axis(ax, 'off'); xlim(ax, [0 9.3]); ylim(ax, [0 1]);   % lower right of (a), clear of it
plot(ax, 0.2, 0.5, 'o', 'MarkerSize', 1.6, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'none');
text(ax, 0.5, 0.5, 'test color', txt{:}, 'VerticalAlignment', 'middle');
plot(ax, 2.4, 0.5, 'o', 'MarkerSize', 1.6, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'none'); draw_arrow(ax, [2.4 0.5], [3.0 0.5], [0.3 0.3 0.3], 'LineWidth', 0.5, 'HeadLength', 0.07, 'HeadWidth', 0.06);
text(ax, 3.3, 0.5, 'shift to the mean of its five matches', txt{:}, 'VerticalAlignment', 'middle');
plot(ax, 7.6, 0.5, 'p', 'MarkerSize', 7, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
text(ax, 7.9, 0.5, 'focal color', txt{:}, 'VerticalAlignment', 'middle');
export_panel(fig, 'fig8');
