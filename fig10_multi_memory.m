% fig10_multi_memory
% Figure 10: memory for three colors (Experiment 3, observers O10 and O5).
% (a) Trial procedure.
% (b-d) Three example trials of O10, one panel per remembered color, with the
%     accepted colors nearest to it and the observer's category regions.
% (e) Number of accepted colors per remembered color, by condition.
% (f) Proportion of accepted colors in the test colors' categories, by
%     condition, with the null model.
% Output: figs/fig10.{png,pdf}; statistics printed.

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
M = load_matching(); X = load_multi();
txt = {'FontSize', figp.fontsize, 'FontName', figp.fontname};
rng(0);

%% trial table: one row per trial with the test colors, the accepted colors and the measures
T = table();
for o = ["O10" "O5"]
    cat = crt_category_map(M.naming, o);
    tst = X.tests(X.tests.observer == o, :);
    cls = containers.Map(tst.id, cellstr(tst.class)); cname = containers.Map(tst.id, cellstr(tst.category));
    for mode = ["single" "multi"]
        r = X.sel(X.sel.observer == o & X.sel.mode == mode, :);
        key = strcat(string(r.session), '|', string(r.file), '|', string(r.trial));
        [uk, ~, ic] = unique(key, 'stable');
        for k = 1:numel(uk)
            rows = find(ic == k); tids = [r.test_id1(rows(1)) r.test_id2(rows(1)) r.test_id3(rows(1))]; tids = tids(~isnan(tids));
            sel = r.selected_id(rows); sel = sel(~isnan(sel));
            nfocal = sum(cellfun(@(t) strcmp(cls(t), 'focal'), num2cell(tids)));
            samecat = numel(unique(cellfun(@(t) cname(t), num2cell(tids), 'UniformOutput', false))) == 1;
            tc = unique(cat(tids)); tc = tc(tc > 0);
            cs = cat(sel); cs = cs(cs > 0);
            insame = NaN; if ~isempty(cs), insame = mean(ismember(cs, tc)); end
            % null: each accepted color displaced from its nearest test color by the same distance in a random direction
            innull = NaN;
            if ~isempty(sel)
                acc = zeros(numel(sel), 20);
                for i = 1:numel(sel)
                    d = osa_distance(M.ljg(tids,:), M.ljg(sel(i),:)); [dm, j] = min(d);
                    dir = randn(20, 3); dir = dir ./ sqrt(sum(dir.^2, 2));
                    target = M.ljg(tids(j),:) .* sqrt([2 1 1]) + dm * dir;
                    [~, ids] = min(sum((permute(M.ljg .* sqrt([2 1 1]), [3 2 1]) - target).^2, 2), [], 3);
                    cn = cat(ids); acc(i, :) = ismember(cn, tc)'; acc(i, cn == 0) = NaN;
                end
                innull = nanmean(acc(:));
            end
            T = [T; table(o, mode, numel(tids), nfocal, samecat, numel(sel), insame, innull, {tids}, {sel}, ...
                'VariableNames', {'observer', 'mode', 'n_test', 'n_focal', 'same_cat', 'n_sel', 'in_cat', 'in_cat_null', 'tests', 'sel'})];
        end
    end
end
for o = ["O10" "O5"]
    for mode = ["single" "multi"]
        s = T.observer == o & T.mode == mode;
        fprintf('%s %s: %d trials, accepted %.1f per trial (%.1f per test color); in test categories %.2f (null %.2f)\n', o, mode, sum(s), mean(T.n_sel(s)), mean(T.n_sel(s) ./ T.n_test(s)), nanmean(T.in_cat(s)), nanmean(T.in_cat_null(s)));
    end
    s = T.observer == o & T.mode == "multi";
    conds = {[3 0], [1 0], [0 0], [1 1], [0 1]}; names = {'3 focal, different', '1 focal + 2 edge, different', '3 edge, different', '1 focal + 2 edge, same', '3 edge, same'};
    % in-category fraction against the null, paired t test over trials, per kind of triplet
    for c = 1:5
        q = s & T.n_focal == conds{c}(1) & T.same_cat == conds{c}(2);
        [~, pv, ~, st] = ttest(T.in_cat(q), T.in_cat_null(q));
        fprintf('   %-28s n=%2d accepted %.1f in-category %.2f (null %.2f); t(%d) = %.2f, p = %.2g\n', names{c}, sum(q), mean(T.n_sel(q)), nanmean(T.in_cat(q)), nanmean(T.in_cat_null(q)), st.df, st.tstat, pv);
    end
    s1 = T.observer == o & T.mode == "single";
    kinds = {1, 'focal'; 0, 'edge'};
    for kk = 1:2
        kind = kinds{kk,1}; q = s1 & T.n_focal == kind; [~, pv, ~, st] = ttest(T.in_cat(q), T.in_cat_null(q));
        fprintf('   single, %s tests: n=%d accepted %.1f in-cat %.2f (null %.2f); t(%d) = %.2f, p = %.2g\n', kinds{kk,2}, sum(q), mean(T.n_sel(q)), nanmean(T.in_cat(q)), nanmean(T.in_cat_null(q)), st.df, st.tstat, pv);
    end
end

%% figure
W = figp.twocolumn; H = 19.3;
fig = new_figure(W, H);
%% (a) procedure: the three test colors, the gray, then the 406 colors one at a time
ax = place_axes(fig, [0.5 0.75 16.8 2.0]); axis(ax, 'off'); ax.Color = 'none';   % one row across the width
xlim(ax, [0 16.8]); ylim(ax, [0 2.0]); ax.YDir = 'reverse'; ax.DataAspectRatio = [1 1 1];
c_gray = [0.48 0.48 0.48];
frame = @(x, y, w, col) [patch(ax, x + [0 w w 0], y + [0 0 w w], c_gray, 'EdgeColor', 'k', 'LineWidth', 0.4), ...
    patch(ax, x + w/2 + w/6*[-1 1 1 -1], y + w/2 + w/6*[-1 -1 1 1], col, 'EdgeColor', 'none')];
ids = [M.index('-5,-5,3'), M.index('0,8,-8'), M.index('-3,2,-9')];
for i = 1:3
    frame(0.1 + (i-1)*1.3, 0.1, 1.1, M.rgb(ids(i),:));
    text(ax, 0.65 + (i-1)*1.3, 1.3, {sprintf('color %d', i), '5 s'}, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
end
frame(4.0, 0.1, 1.1, M.rgb(M.index('-2,0,0'),:));
text(ax, 4.55, 1.3, {'gray', '30 s'}, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
text(ax, 5.7, 0.65, {'then the 406 colors,', 'one at a time:'}, txt{:}, 'VerticalAlignment', 'middle');
% ten example colors: accepted (Y) within 3 OSA units of a test color, rejected (N) beyond 6 units of all three
crt = unique(X.sel.selected_id(~isnan(X.sel.selected_id)));   % colors the CRT reproduced
dall = zeros(numel(crt), 3); for i = 1:3, dall(:, i) = osa_distance(M.ljg(crt,:), M.ljg(ids(i),:)); end
rng(2); pool = [];
for i = 1:3, near = crt(dall(:, i) > 0 & dall(:, i) <= 3); pool(end+1) = near(randi(numel(near))); end
far = crt(all(dall > 6, 2)); pool = [pool, far(randperm(numel(far), 7))']; pool = pool(randperm(10));
for i = 1:10
    frame(8.6 + (i-1)*0.76, 0.33, 0.64, M.rgb(pool(i),:));
    yn = 'N'; if min(osa_distance(M.ljg(ids,:), M.ljg(pool(i),:))) <= 3, yn = 'Y'; end
    text(ax, 8.92 + (i-1)*0.76, 1.05, yn, txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontWeight', 'bold');
end
panel_letter(fig, ax, '(a)');

%% (b-d) example trials of O10: one row per trial, one panel per test color; each accepted color is drawn
% with its nearest test color
cat = crt_category_map(M.naming, "O10");
ex_cond = {[3 0], [0 0], [0 1]};
titles = {{'three focal colors'}, {'three edge colors'}, {'three edge colors', 'of one category'}};   % lines of the trial-kind title
xs = [1.4 7.0 12.6]; pw = 3.4; ys = 3.3 + (0:2)*4.0;
for q = 1:3
    s = find(T.observer == "O10" & T.mode == "multi" & T.n_focal == ex_cond{q}(1) & T.same_cat == ex_cond{q}(2));
    if q == 1, pick = s(1); elseif q == 2, pick = s(2); else, pick = s(1); end
    tids = T.tests{pick}; sel = T.sel{pick};
    % each accepted color goes with the nearest test color
    dsel = zeros(numel(sel), numel(tids));
    for i = 1:numel(tids), dsel(:, i) = osa_distance(M.ljg(sel,:), M.ljg(tids(i),:)); end
    [~, owner] = min(dsel, [], 2);
    cats_here = unique(cat([tids(:); sel(:)])); cats_here = cats_here(cats_here > 0)';
    for k = 1:numel(tids)
        ax = place_axes(fig, [xs(k) ys(q) pw pw]);
        for ci = cats_here
            idx = find(cat == ci); pts = unique(M.ljg(idx, 2:3), 'rows');
            shp = polyshape();
            for i = 1:size(pts,1), shp = union(shp, polyshape(pts(i,1) + [1 0 -1 0]*1.001, pts(i,2) + [0 1 0 -1]*1.001)); end
            plot(ax, shp, 'FaceColor', figp.col.category(ci,:), 'FaceAlpha', 0.10, 'EdgeColor', 0.35 + 0.65*figp.col.category(ci,:), 'LineWidth', 0.3);   % thin, pale contour
        end
        mine = sel(owner == k);
        for i = 1:numel(mine)
            plot(ax, M.ljg(mine(i),2) + 0.25*(rand-0.5), M.ljg(mine(i),3) + 0.25*(rand-0.5), 'o', 'MarkerSize', 2.6, 'MarkerFaceColor', M.rgb(mine(i),:), 'MarkerEdgeColor', [0.25 0.25 0.25], 'LineWidth', 0.3);
        end
        % the other two test colors as thin gray rings, this panel's test color as the red ring
        for i = setdiff(1:numel(tids), k)
            plot(ax, M.ljg(tids(i),2), M.ljg(tids(i),3), 'o', 'MarkerSize', 6.5, 'MarkerEdgeColor', [0.6 0.6 0.6], 'LineWidth', 0.6);
        end
        plot(ax, M.ljg(tids(k),2), M.ljg(tids(k),3), 'o', 'MarkerSize', 6.5, 'MarkerEdgeColor', figp.col.test, 'LineWidth', 1.1);
        format_jg_axes(ax, 'Labels', true);
        if k > 1, ax.YLabel.String = ''; ax.YTickLabel = []; end   % tick labels on the outer axes only
        if q < 3, ax.XLabel.String = ''; ax.XTickLabel = []; end
        ttl = sprintf('color %d (%s)', k, lower(char(figp.category_label{cat(tids(k))})));
        ttl = {ttl}; if k == 1, ttl = [titles{q}, ttl]; end   % the kind of trial in the first panel of the row
        % title inside the panel, in its emptiest corner
        occ = [M.ljg(mine, 2:3); M.ljg(tids(:), 2:3)];
        for ci = cats_here, idx = find(cat == ci); occ = [occ; unique(M.ljg(idx, 2:3), 'rows')]; end
        inside_title(ax, ttl, occ, txt);
        if k == 1, panel_letter(fig, ax, sprintf('(%s)', char('a' + q)), 'X', 0.3); end
    end
    fprintf('example %d: tests %s (%d accepted; %s per test color)\n', q, mat2str(tids), numel(sel), mat2str(accumarray(owner, 1, [numel(tids) 1])'));
end
%% (e) accepted colors by condition, (f) in-category fraction by condition
conds = {"single", [1 0]; "single", [0 0]; "multi", [3 0]; "multi", [1 0]; "multi", [0 0]; "multi", [1 1]; "multi", [0 1]};
% condition labels, one item per line
labels = {'1 focal', '1 edge', '3 focal\newline3 cat.', '1 focal\newline2 edge\newline3 cat.', '3 edge\newline3 cat.', '1 focal\newline2 edge\newline1 cat.', '3 edge\newline1 cat.'};
colO = figp.col.observer([2 1], :);   % O10 orange, O5 blue, as in Figure 9
tintO = 0.45 + 0.55*colO;   % for bars
ey = 15.9;
for panel = 1:2
    ax = place_axes(fig, [1.7 + (panel-1)*8.7, ey, 7.3, 2.2]);
    for c = 1:size(conds,1)
        for i = 1:2
            o = ["O10" "O5"]; o = o(i);
            if conds{c,1} == "single", s = T.observer == o & T.mode == "single" & T.n_focal == conds{c,2}(1);
            else, s = T.observer == o & T.mode == "multi" & T.n_focal == conds{c,2}(1) & T.same_cat == conds{c,2}(2); end
            if panel == 2, v = T.in_cat(s); nl = nanmean(T.in_cat_null(s)); else, v = T.n_sel(s) ./ T.n_test(s); nl = NaN; end
            m = nanmean(v); se = nanstd(v)/sqrt(sum(s));
            x = c + (i - 1.5)*0.36;
            bar(ax, x, m, 0.34, 'FaceColor', tintO(i,:), 'EdgeColor', 'none');
            plot(ax, [x x], m + se*[-1 1], 'k-', 'LineWidth', 0.5);
            if panel == 2, plot(ax, x + [-0.17 0.17], nl*[1 1], '-', 'Color', 'k', 'LineWidth', 1.2); end
        end
    end
    format_axes(ax, 'y'); xlim(ax, [0.4 7.6]); ax.XTick = 1:7; ax.XTickLabel = labels; ax.XTickLabelRotation = 0;
    if panel == 2
        ylim(ax, [0 1.25]); ax.YTick = 0:0.2:1; ylabel(ax, {'Accepted colors', 'in test categories'});
        panel_letter(fig, ax, '(f)');
    else
        ylim(ax, [0 22]); ax.YTick = 0:5:20; ylabel(ax, {'Accepted colors', 'per test color'});
        text(ax, 1.5, 21.5, 'one color', txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
        text(ax, 5, 21.5, 'three colors', txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
        text(ax, 7.5, 21.5, 'O10', 'Color', colO(1,:), txt{:}, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
        text(ax, 7.5, 18.0, 'O5', 'Color', colO(2,:), txt{:}, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');   % clear of O10 above it
        panel_letter(fig, ax, '(e)');
    end
    plot(ax, [2.5 2.5], ylim(ax), ':', 'Color', 'k', 'LineWidth', 0.5);
end
export_panel(fig, 'fig10');

function inside_title(ax, ttl, occ, txt)
% Write the panel title in the corner of the axes that holds the fewest of the drawn points occ (n x 2).
xl = xlim(ax); yl = ylim(ax); bw = 0.48*diff(xl); bh = 0.12*max(numel(ttl), 2)*diff(yl);
corners = {[xl(1) yl(2)], 'left', 'top'; [xl(2) yl(2)], 'right', 'top'; [xl(1) yl(1)], 'left', 'bottom'; [xl(2) yl(1)], 'right', 'bottom'};
n = zeros(4, 1);
for c = 1:4
    x0 = min(corners{c,1}(1), corners{c,1}(1) + bw*(1 - 2*strcmp(corners{c,2}, 'right')));
    y0 = min(corners{c,1}(2), corners{c,1}(2) + bh*(1 - 2*strcmp(corners{c,3}, 'top')));
    n(c) = sum(occ(:,1) >= x0 & occ(:,1) <= x0 + bw & occ(:,2) >= y0 & occ(:,2) <= y0 + bh);
end
[~, c] = min(n);
pad = [0.02*diff(xl) 0.02*diff(yl)]; p = corners{c,1} + pad .* [1 - 2*strcmp(corners{c,2}, 'right'), 1 - 2*strcmp(corners{c,3}, 'top')];
text(ax, p(1), p(2), ttl, txt{:}, 'HorizontalAlignment', corners{c,2}, 'VerticalAlignment', corners{c,3});
end
