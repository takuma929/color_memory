% fig5_cascade_summary
% Figure 5: summary of Experiments 1a and 1b (seven observers), by stage of
% the cascade, against the distance-matched null model (cascade_metrics).
% (a) Number of retained chips.
% (b) Mean distance of the retained chips from the test chip.
% (c) Category purity of the retained set.
% (d) Proportion of the retained chips in the test chip's category.
% (e) Centroid shift toward the focal color.
% (f) Change in chroma of the centroid.
% Output: figs/fig5.{png,pdf}; statistics printed.

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
chips = load_chips(); D = load_cascade();
obs = {"maruyama_memory", "O1"; "maruyama_memory", "O2"; "maruyama_memory", "O3"; "maruyama_memory", "O4"; ...
       "sugiyama", "O5"; "sugiyama", "O6"; "sugiyama", "O7"};
nO = size(obs, 1);
Rs = cellfun(@(d, o) cascade_metrics(D, chips, d, o), obs(:,1), obs(:,2), 'UniformOutput', false);
fields = {'n', 'dist', 'purity', 'incl', 'proj', 'dchroma'};
titles = {'Chips kept', 'Distance from test chip', 'Category purity', 'Share of test chip''s category', ...
    'Shift towards focal color', 'Chroma shift'};
% axis labels
ylabels = {'Chips kept', {'Distance from', 'test chip [OSA units]'}, 'Category purity', {'Share of test', 'chip''s category'}, ...
    {'Shift towards', 'focal color [OSA units]'}, {'Chroma shift', '[OSA units]'}};
% per observer, stage and measure: the mean over trials, and the mean of the null means
% over trials with its 2.5-97.5% range over the simulations
obsmean = nan(nO, 4, numel(fields)); nullmean = obsmean; null_lo = obsmean; null_hi = obsmean;
for i = 1:nO
    R = Rs{i};
    for f = 1:numel(fields)
        obsmean(i, :, f) = nanmean(R.(fields{f}), 1);
        nm = squeeze(nanmean(R.null.(fields{f}), 1));          % 4 x samples
        nullmean(i, :, f) = mean(nm, 2);
        null_lo(i, :, f) = prctile(nm, 2.5, 2); null_hi(i, :, f) = prctile(nm, 97.5, 2);
    end
end
% statistics: observer means against the null, per stage (paired across observers)
fprintf('\nObserver means (n = %d) at stages 1-4, observed vs null; paired t test across observers\n', nO);
for f = 3:numel(fields)
    for k = 1:4
        o = obsmean(:, k, f); nl = nullmean(:, k, f);
        [~, p, ~, st] = ttest(o, nl);
        fprintf('  %-28s stage %d: observed %6.3f (sd %.3f), null %6.3f, diff %+6.3f, t(%d) = %5.2f, p = %.2g; observers above null: %d/%d\n', ...
            titles{f}, k, mean(o), std(o), mean(nl), mean(o - nl), st.df, st.tstat, p, sum(o > nl), nO);
    end
end
fprintf('  Chips retained, mean over observers: %s; distance: %s\n', mat2str(mean(obsmean(:,:,1), 1), 3), mat2str(mean(obsmean(:,:,2), 1), 3));

%% ---- figure
W = figp.twocolumn; H = 9.1;
fig = new_figure(W, H);
txt = {'FontSize', figp.fontsize, 'FontName', figp.fontname};
pw = 4.3; ph = 2.7; x0 = [1.7 7.6 13.5]; y0 = [0.75 4.85];   % two rows of three panels
% bars: observed mean (s.e.m.) and null mean (95% range) per stage; circles: observers, joined across stages
colO = [repmat(figp.col.exp1a, 4, 1); repmat(figp.col.exp1b, 3, 1)];
c_obs = figp.col.tint(1,:); c_null = figp.col.null;   % the palette of fig_parameters
off = linspace(-0.11, 0.11, nO);
for f = 1:numel(fields)
    ax = place_axes(fig, [x0(mod(f-1, 3) + 1), y0(ceil(f/3)), pw, ph]);
    m = mean(obsmean(:, :, f), 1); se = std(obsmean(:, :, f), 0, 1)/sqrt(nO);
    base = 0; if f == 1, base = 0.8; end
    if f >= 3
        xb = (1:4) - 0.2; wb = 0.36;
        lo = mean(null_lo(:, :, f), 1); hi = mean(null_hi(:, :, f), 1); mu = mean(nullmean(:, :, f), 1);
        bar(ax, (1:4) + 0.2, mu, wb, 'FaceColor', c_null, 'EdgeColor', 'none', 'BaseValue', base);
        for k = 1:4, plot(ax, (k + 0.2)*[1 1], [lo(k) hi(k)], 'k-', 'LineWidth', 0.6); end
    else
        xb = 1:4; wb = 0.6;
    end
    bar(ax, xb, m, wb, 'FaceColor', c_obs, 'EdgeColor', 'none', 'BaseValue', base);
    for i = 1:nO
        plot(ax, xb + off(i), obsmean(i, :, f), '-', 'Color', [0.72 0.72 0.72 0.6], 'LineWidth', 0.3);
    end
    for i = 1:nO
        plot(ax, xb + off(i), obsmean(i, :, f), 'o', 'MarkerSize', 2.8, 'MarkerFaceColor', colO(i,:), 'MarkerEdgeColor', 'none');
    end
    for k = 1:4, plot(ax, xb(k)*[1 1], m(k) + se(k)*[-1 1], 'k-', 'LineWidth', 0.8); end   % s.e.m., a plain line without caps
    format_axes(ax, 'y'); xlim(ax, [0.4 4.6]); ax.XTick = 1:4; xlabel(ax, 'Stage');
    ylabel(ax, ylabels{f});
    if f == 1, ax.YScale = 'log'; ylim(ax, [0.8 60]); ax.YTick = [1 3 10 30]; ax.YTickLabel = {'1','3','10','30'}; end
    if f == 2, ylim(ax, [0 5]); plot(ax, [0.4 4.6], [2 2], ':', 'Color', 'k', 'LineWidth', 0.5); end   % distance between neighbouring chips
    if f == 3 || f == 4, ylim(ax, [0 1.05]); ax.YTick = 0:0.2:1; end
    if f == 5, ylim(ax, [-0.7 1.2]); plot(ax, [0.4 4.6], [0 0], ':', 'Color', 'k', 'LineWidth', 0.4); end
    if f == 6, ylim(ax, [-1.8 1.6]); plot(ax, [0.4 4.6], [0 0], ':', 'Color', 'k', 'LineWidth', 0.4); end
    panel_letter(fig, ax, sprintf('(%s)', char('a'+f-1)));
end
% key to the bar panels (a) to (f)
ax = place_axes(fig, [0.6 8.65 17 0.3]); axis(ax, 'off'); xlim(ax, [0 17]); ylim(ax, [0 1]);
x = 0;
patch(ax, x + [0 0.5 0.5 0], [0.15 0.15 0.85 0.85], c_obs, 'EdgeColor', 'none'); plot(ax, x + [0.25 0.25], [0.35 0.85], 'k-', 'LineWidth', 0.8);
text(ax, x + 0.6, 0.5, 'observed, mean ± s.e.m.', 'FontSize', figp.fontsize, 'FontName', figp.fontname, 'VerticalAlignment', 'middle');
x = x + 3.9;
keys = {figp.col.exp1a, 'observer, Experiment 1a'; figp.col.exp1b, 'observer, Experiment 1b'};
for i = 1:2
    plot(ax, x + 0.25, 0.5, 'o', 'MarkerSize', 2.8, 'MarkerFaceColor', keys{i,1}, 'MarkerEdgeColor', 'none');
    text(ax, x + 0.6, 0.5, keys{i,2}, 'FontSize', figp.fontsize, 'FontName', figp.fontname, 'VerticalAlignment', 'middle');
    x = x + 3.7;
end
patch(ax, x + [0 0.5 0.5 0], [0.15 0.15 0.85 0.85], c_null, 'EdgeColor', 'none'); plot(ax, x + [0.25 0.25], [0.3 0.9], 'k-', 'LineWidth', 0.6);
text(ax, x + 0.6, 0.5, 'distance-only null (mean, 95% range)', 'FontSize', figp.fontsize, 'FontName', figp.fontname, 'VerticalAlignment', 'middle');
export_panel(fig, 'fig5');
