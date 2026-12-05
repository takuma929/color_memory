% fig9_matching_summary
% Figure 9: memory matches in Experiment 2 (three observers).
% (a) Distribution of the distance between test and matched colors.
% (b) Proportion of matches in the test color's category, for interior and
%     border test colors, observed and null (random direction, same distance).
% (c) Shift toward the focal color, observed and null.
% (d) Lightness shift by test lightness. (e) Chroma shift by test chroma.
% (f) Category purity of the matches to a test color, interior and border test colors.
% Output: figs/fig9.{png,pdf}; statistics printed.

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
M = load_matching();
obs = ["O5" "O10" "O7"];
colO = figp.col.observer;
tintO = 0.45 + 0.55*colO;   % for bars
Rs = arrayfun(@(o) matching_metrics(M, o), obs, 'UniformOutput', false);
W = figp.twocolumn; H = 9.6;
fig = new_figure(W, H);
pw = 4.3; ph = 2.9; x0 = [1.7 7.6 13.5]; y0 = [0.75 5.45];
txt = {'FontSize', figp.fontsize, 'FontName', figp.fontname};
%% (a) distance distribution
ax = place_axes(fig, [x0(1) y0(1) pw ph]);
edges = -0.5:1:12.5;
for i = 1:3
    R = Rs{i};
    h = histcounts(R.d, edges, 'Normalization', 'probability');
    plot(ax, 0:12, h, '-', 'Color', colO(i,:), 'LineWidth', 0.9);
    plot(ax, 0:12, h, 'o', 'MarkerFaceColor', colO(i,:), 'MarkerEdgeColor', 'k', 'MarkerSize', 5, 'LineWidth', figp.markeredge);
    fprintf('%s: %d matches; distance mean %.2f, median %.2f, exact %.0f%%, within 2 (nearest neighbours) %.0f%%, mean spread of the matches to a test color %.2f\n', ...
        obs(i), numel(R.d), mean(R.d), median(R.d), 100*mean(R.d == 0), 100*mean(R.d <= 2.01), nanmean(R.spread));
end
format_axes(ax, true); xlim(ax, [-0.5 10]); xlabel(ax, {'Distance of match', 'from test color [OSA units]'}); ylabel(ax, 'Fraction of matches');
olab = @(ax, x, y, dy) arrayfun(@(i) text(ax, x, y - dy*(i-1), char(obs(i)), 'Color', colO(i,:), txt{:}, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top'), 1:3);
olab(ax, 9.8, 0.395, 0.045);
panel_letter(fig, ax, '(a)');
%% (b) same category, interior vs border
ax = place_axes(fig, [x0(2) y0(1) pw ph]);
% the lattice neighbours (distance 2) of a CRT color; a test color is 'interior' if all of them share its category
nb = @(id) find(osa_distance(M.ljg, M.ljg(id,:)) <= 2.01 & (1:1355)' ~= id);
same_int = nan(3, 2); same_bor = nan(3, 2); n_int = zeros(3,1); n_bor = zeros(3,1);
for i = 1:3
    R = Rs{i}; cat = R.cat;
    interior = false(numel(R.d), 1);
    for k = 1:numel(R.d)
        t = R.test_id(k); interior(k) = cat(t) > 0 && all(cat(nb(t)) == cat(t));
    end
    ok = ~isnan(R.same);
    same_int(i,:) = [nanmean(R.same(interior & ok)), nanmean(nanmean(R.null.same(interior & ok, :), 2))];
    same_bor(i,:) = [nanmean(R.same(~interior & ok)), nanmean(nanmean(R.null.same(~interior & ok, :), 2))];
    n_int(i) = sum(interior & ok); n_bor(i) = sum(~interior & ok);
    fprintf('%s: same category, interior tests (n = %d) obs %.2f null %.2f; border tests (n = %d) obs %.2f null %.2f; all obs %.2f null %.2f\n', ...
        obs(i), n_int(i), same_int(i,1), same_int(i,2), n_bor(i), same_bor(i,1), same_bor(i,2), nanmean(R.same), nanmean(R.null.same(:)));
end
xs = [1 2 3.2 4.2]; vals = {same_int(:,1), same_int(:,2), same_bor(:,1), same_bor(:,2)};
cols = {figp.col.tint(1,:), figp.col.null, figp.col.tint(1,:), figp.col.null};
for q = 1:4
    bar(ax, xs(q), mean(vals{q}), 0.8, 'FaceColor', cols{q}, 'EdgeColor', 'none');
    for i = 1:3, plot(ax, xs(q) + (i-2)*0.2, vals{q}(i), 'o', 'MarkerSize', 3.8, 'MarkerFaceColor', colO(i,:), 'MarkerEdgeColor', 'k', 'LineWidth', figp.markeredge); end
    plot(ax, xs(q)*[1 1], mean(vals{q}) + std(vals{q})/sqrt(3)*[-1 1], 'k-', 'LineWidth', 0.7);
end
format_axes(ax, 'y'); xlim(ax, [0.3 4.9]); ylim(ax, [0 1.2]); ax.YTick = 0:0.2:1; ax.XTick = [1.5 3.7]; ax.XTickLabel = {'interior', 'border'};
ylabel(ax, {'Match in', 'test''s category'}); xlabel(ax, 'Test color');
% labels of the two kinds of bar
text(ax, xs(1), 0.05, 'observed', txt{:}, 'Rotation', 90, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle');
text(ax, xs(2), 0.05, 'null', txt{:}, 'Rotation', 90, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle');
olab(ax, 4.8, 1.19, 0.095);
panel_letter(fig, ax, '(b)');
%% (c) shift towards focal color
ax = place_axes(fig, [x0(3) y0(1) pw ph]);
for i = 1:3
    R = Rs{i}; ok = ~isnan(R.proj) & R.d > 0;
    o = R.proj(ok); nl = R.null.proj(ok, :);
    mo = mean(o); so = std(o)/sqrt(numel(o)); mn = mean(nl(:)); 
    bar(ax, i - 0.2, mo, 0.36, 'FaceColor', tintO(i,:), 'EdgeColor', 'none');
    plot(ax, (i - 0.2)*[1 1], mo + so*[-1 1], 'k-', 'LineWidth', 0.6);
    bar(ax, i + 0.2, mn, 0.36, 'FaceColor', figp.col.null, 'EdgeColor', 'none');
    [~, p, ~, st] = ttest(o, mean(nl, 2));
    fprintf('%s: shift towards focal (matches that moved, n = %d): obs %.3f (sem %.3f), null %.3f, t(%d) = %.2f, p = %.2g; fraction towards %.0f%%\n', ...
        obs(i), numel(o), mo, so, mn, st.df, st.tstat, p, 100*mean(o > 0));
end
plot(ax, [0.4 3.6], [0 0], 'k:', 'LineWidth', 0.5);
format_axes(ax, 'y'); xlim(ax, [0.4 3.6]); ylim(ax, [0 1.1]); ax.YTick = 0:0.2:1; ax.XTick = 1:3; ax.XTickLabel = cellstr(obs); ylabel(ax, {'Shift towards', 'focal color [OSA units]'}); xlabel(ax, 'Observer');
% labels of the two bars, with leader lines
text(ax, 2.55, 0.86, 'observed', txt{:}, 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');
plot(ax, [2.25 2.0], [0.85 0.76], 'k-', 'LineWidth', 0.5);
text(ax, 3.3, 0.44, 'null', txt{:}, 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');
plot(ax, [3.3 3.2], [0.42 0.11], 'k-', 'LineWidth', 0.5);
panel_letter(fig, ax, '(c)');
%% (d) lightness
ax = place_axes(fig, [x0(1) y0(2) pw ph]);
for i = 1:3
    R = Rs{i}; r = M.match(M.match.observer == obs(i), :);
    Lt = unique(r.test_L)'; m = arrayfun(@(L) mean(R.dL(r.test_L == L)), Lt); se = arrayfun(@(L) std(R.dL(r.test_L == L))/sqrt(sum(r.test_L == L)), Lt);
    errorbar(ax, Lt + (i-2)*0.15, m, se, '-', 'Color', colO(i,:), 'LineWidth', 0.9, 'CapSize', 0);
    plot(ax, Lt + (i-2)*0.15, m, 'o', 'MarkerFaceColor', colO(i,:), 'MarkerEdgeColor', 'k', 'MarkerSize', 5, 'LineWidth', figp.markeredge);
    b = polyfit(r.test_L, R.dL, 1);
    fprintf('%s: dL = %.2f %+.2f L_test (slope); matches lighter at L=-6: %+.2f, darker at L=4: %+.2f\n', obs(i), b(2), b(1), m(1), m(end));
end
plot(ax, [-7 5], [0 0], 'k:', 'LineWidth', 0.5);
format_axes(ax, true); xlim(ax, [-7 5]); ylim(ax, [-1.6 1.0]); xlabel(ax, 'Lightness of test color, {\itL}'); ylabel(ax, {'Lightness shift', 'of match [OSA units]'});
olab(ax, 4.7, 0.98, 0.22);
panel_letter(fig, ax, '(d)');
%% (e) chroma
ax = place_axes(fig, [x0(2) y0(2) pw ph]);
cb = [0 2 4 6 8 10 14];
for i = 1:3
    R = Rs{i}; r = M.match(M.match.observer == obs(i), :);
    ct = hypot(r.test_j, r.test_g); b = discretize(ct, cb);
    m = arrayfun(@(k) mean(R.dchroma(b == k)), 1:numel(cb)-1); se = arrayfun(@(k) std(R.dchroma(b == k))/sqrt(sum(b == k)), 1:numel(cb)-1);
    mn = arrayfun(@(k) mean(mean(R.null.dchroma(b == k, :))), 1:numel(cb)-1);
    xc = (cb(1:end-1) + cb(2:end))/2;
    errorbar(ax, xc + (i-2)*0.2, m, se, '-', 'Color', colO(i,:), 'LineWidth', 0.9, 'CapSize', 0);
    plot(ax, xc + (i-2)*0.2, mn, '--', 'Color', colO(i,:), 'LineWidth', 0.7);
    plot(ax, xc + (i-2)*0.2, m, 'o', 'MarkerFaceColor', colO(i,:), 'MarkerEdgeColor', 'k', 'MarkerSize', 5, 'LineWidth', figp.markeredge);
    fprintf('%s: chroma change mean %+.2f (null %+.2f); for test chroma < 4: %+.2f, > 8: %+.2f\n', obs(i), mean(R.dchroma), mean(R.null.dchroma(:)), mean(R.dchroma(ct < 4)), mean(R.dchroma(ct > 8)));
end
plot(ax, [0 14], [0 0], 'k:', 'LineWidth', 0.5);
format_axes(ax, true); xlim(ax, [0 14]); ylim(ax, [-1.6 1.2]); xlabel(ax, 'Chroma of test color [OSA units]'); ylabel(ax, {'Chroma shift', 'of match [OSA units]'});
olab(ax, 13.7, 1.18, 0.24);
panel_letter(fig, ax, '(e)');
%% (f) category purity of the matches to a test color, interior vs border test colors
ax = place_axes(fig, [x0(3) y0(2) pw ph]);
for i = 1:3
    R = Rs{i};
    cat = R.cat; ut = R.test_unique;
    interior = arrayfun(@(t) cat(t) > 0 && all(cat(nb(t)) == cat(t)), ut);
    pin = nanmean(R.purity(interior)); pbo = nanmean(R.purity(~interior));
    sin_ = nanstd(R.purity(interior))/sqrt(sum(interior)); sbo = nanstd(R.purity(~interior))/sqrt(sum(~interior));
    bar(ax, i - 0.2, pin, 0.36, 'FaceColor', tintO(i,:), 'EdgeColor', 'none');   % interior: the tint
    bar(ax, i + 0.2, pbo, 0.36, 'FaceColor', 0.8 + 0.2*colO(i,:), 'EdgeColor', 'none');   % border: paler still
    plot(ax, (i - 0.2)*[1 1], pin + sin_*[-1 1], 'k-', 'LineWidth', 0.6); plot(ax, (i + 0.2)*[1 1], pbo + sbo*[-1 1], 'k-', 'LineWidth', 0.6);
    fprintf('%s: purity of the matches to a test color: interior tests %.2f (n = %d), border tests %.2f (n = %d); all in one category: %.0f%% / %.0f%%\n', ...
        obs(i), pin, sum(interior), pbo, sum(~interior), 100*mean(R.purity(interior) == 1), 100*mean(R.purity(~interior) == 1));
end
format_axes(ax, 'y'); xlim(ax, [0.4 3.6]); ylim(ax, [0.5 1.2]); ax.YTick = 0.5:0.1:1; ax.XTick = 1:3; ax.XTickLabel = cellstr(obs);
ylabel(ax, {'Purity of', 'the matches'}); xlabel(ax, 'Observer');
% labels of the two bars, with leader lines
text(ax, 0.8, 1.19, 'interior', txt{:}, 'VerticalAlignment', 'top', 'HorizontalAlignment', 'center');
plot(ax, [0.8 0.8], [1.11 1.02], 'k-', 'LineWidth', 0.5);
text(ax, 1.55, 1.19, 'border', txt{:}, 'VerticalAlignment', 'top', 'HorizontalAlignment', 'center');
plot(ax, [1.4 1.2], [1.11 0.91], 'k-', 'LineWidth', 0.5);
panel_letter(fig, ax, '(f)');
export_panel(fig, 'fig9');
