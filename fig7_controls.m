% fig7_controls
% Figure 7: role of color names in Experiment 1, by stage of the cascade.
% Left column: the same chips remembered without a task and while counting
% aloud (O8, O9). Right column: selection from memory and from the
% observer's own color name (O3, O4). Trials of the two observers pooled.
% (a, b) Category purity.
% (c, d) Mean distance of the retained chips from the test chip.
% Output: figs/fig7.{png,pdf}; statistics printed, including the focal shift
% and the chroma shift, which are not drawn.

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
chips = load_chips(); D = load_cascade();
sets = {"maruyama_counting","O8"; "maruyama_nocount","O8"; "maruyama_counting","O9"; "maruyama_nocount","O9"; ...
        "maruyama_naming","O3"; "maruyama_naming","O4"; "maruyama_memory","O3"; "maruyama_memory","O4"};
Rx = cellfun(@(d, o) cascade_metrics(D, chips, d, o), sets(:,1), sets(:,2), 'UniformOutput', false);
get = @(d, o) Rx{find(cellfun(@(x) string(x) == string(d), sets(:,1)) & cellfun(@(x) string(x) == string(o), sets(:,2)), 1)};
txt = {'FontSize', figp.fontsize, 'FontName', figp.fontname};
% observed mean (row 1) and null mean (row 2) of a measure over trials, per stage
summ = @(R, f) [nanmean(R.(f), 1); reshape(nanmean(nanmean(R.null.(f), 1), 3), 1, 4)];
for i = 1:size(sets,1)
    R = Rx{i}; p = summ(R, 'purity'); c = summ(R, 'incl');
    fprintf('%-18s %s (n = %2d): chips %s; purity %s (null %s); share %s (null %s); focal shift %s; chroma shift %s\n', sets{i,1}, sets{i,2}, numel(R.trials), ...
        mat2str(round(nanmean(R.n,1),1)), mat2str(p(1,:),2), mat2str(p(2,:),2), mat2str(c(1,:),2), mat2str(c(2,:),2), ...
        mat2str(nanmean(R.proj,1),2), mat2str(nanmean(R.dchroma,1),2));
end
% statistics over trials, the two observers of a pair pooled, at every stage: purity of each
% condition against its null (paired t test: the trial against the mean of its null draws), and
% purity, distance, focal shift (proj) and chroma shift (dchroma) between the two conditions of a
% pair (two-sample t test)
nullmean = @(R, f) reshape(nanmean(R.null.(f), 3), [], 4);      % trials x 4: mean of the null draws
pooled = @(d, obs, f) [get(d, obs(1)).(f); get(d, obs(2)).(f)];
pooled_null = @(d, obs, f) [nullmean(get(d, obs(1)), f); nullmean(get(d, obs(2)), f)];
pairs = {{"maruyama_counting", "maruyama_nocount", ["O8" "O9"], {'counting aloud', 'no task'}, [1 2]}, ...
         {"maruyama_memory", "maruyama_naming", ["O3" "O4"], {'memory', 'own name'}, [3 4]}};
meas = {'purity', 'Category purity', [0.4 1.05]; 'dist', {'Distance from', 'test chip [OSA units]'}, [0 5]};
stat_fields = {'purity', 'dist', 'proj', 'dchroma'};
fprintf('\nStatistics over trials, the two observers pooled (t tests)\n');
for q = 1:2
    P = pairs{q};
    for m = 1:numel(stat_fields)
        f = stat_fields{m}; V1 = pooled(P{1}, P{3}, f); V2 = pooled(P{2}, P{3}, f);
        fprintf('  %-8s %s (n = %d) vs %s (n = %d):\n', f, P{1}, size(V1,1), P{2}, size(V2,1));
        for k = 1:4
            line = sprintf('    stage %d: %.2f vs %.2f', k, nanmean(V1(:,k)), nanmean(V2(:,k)));
            if ~strcmp(f, 'dist')
                N1 = pooled_null(P{1}, P{3}, f); N2 = pooled_null(P{2}, P{3}, f);
                [~, pa, ~, sa] = ttest(V1(:,k), N1(:,k)); [~, pb, ~, sb] = ttest(V2(:,k), N2(:,k));
                line = [line sprintf(' (null %.2f, %.2f); vs null t(%d) = %.2f, p = %.2g and t(%d) = %.2f, p = %.2g', ...
                    nanmean(N1(:,k)), nanmean(N2(:,k)), sa.df, sa.tstat, pa, sb.df, sb.tstat, pb)];
            end
            [~, pc, ~, sc] = ttest2(V1(:,k), V2(:,k));
            fprintf('%s; between conditions t(%d) = %.2f, p = %.2g\n', line, sc.df, sc.tstat, pc);
        end
    end
end

%% ---- figure: two rows (purity, distance) by two columns (control pairs), bars by stage
W = figp.twocolumn; H = 9.6;
fig = new_figure(W, H);
pw = 6.4; ph = 2.75; x0 = [1.75 10.9]; y0 = 2.15 + (0:1)*3.7;
colC = figp.col.cond;
mk = {'o', 's'};        % first and second observer of a pair
% the standard condition (no task; memory) first in each pair
ppairs = {{"maruyama_nocount", "maruyama_counting", ["O8" "O9"], {'no task', 'counting aloud'}, [3 4]}, ...
          {"maruyama_memory", "maruyama_naming", ["O3" "O4"], {'memory', 'own color name'}, [3 4]}};
% keys above each column: the two conditions (bars); the two observers (symbols) and the null (mark)
for q = 1:2
    P = ppairs{q}; ax = place_axes(fig, [x0(q) 0.75 pw 0.9]); axis(ax, 'off'); xlim(ax, [0 pw]); ylim(ax, [0 2]); kax(q) = ax;
    xc = [0 2.6];   % the two conditions, upper line
    for c = 1:2
        patch(ax, xc(c) + [0 0.35 0.35 0], 1.5 + [-0.35 -0.35 0.35 0.35], colC(P{5}(c), :), 'EdgeColor', 'none');
        text(ax, xc(c) + 0.45, 1.5, P{4}{c}, txt{:}, 'VerticalAlignment', 'middle');
    end
    xo = [0.17 1.27];   % the two observers and the null, lower line
    for i = 1:2
        plot(ax, xo(i), 0.5, mk{i}, 'MarkerSize', 3.6, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 0.4);
        text(ax, xo(i) + 0.25, 0.5, char(P{3}(i)), txt{:}, 'VerticalAlignment', 'middle');
    end
    plot(ax, 3.0 + [0 0.35], [0.5 0.5], 'k-', 'LineWidth', 1.0); text(ax, 3.45, 0.5, 'null model', txt{:}, 'VerticalAlignment', 'middle');
end
letters = 'abcd';
for r = 1:2   % purity, distance
    f = meas{r,1};
    for q = 1:2
        P = ppairs{q}; ax = place_axes(fig, [x0(q) y0(r) pw ph]);
        for c = 1:2
            col = colC(P{5}(c), :); xb = (1:4) + (c - 1.5)*0.4;
            V = pooled(P{c}, P{3}, f); m = nanmean(V, 1); se = nanstd(V, 0, 1) ./ sqrt(sum(~isnan(V), 1));
            % the bar: mean over the pooled trials of the two observers, with its s.e.m. as a line
            bar(ax, xb, m, 0.36, 'FaceColor', col, 'EdgeColor', 'none');
            for k = 1:4, plot(ax, xb(k)*[1 1], m(k) + se(k)*[-1 1], 'k-', 'LineWidth', 0.8); end
            % the null model, a black mark across the bar (none for the distance, which the null matches)
            if ~strcmp(f, 'dist')
                mn = nanmean(pooled_null(P{c}, P{3}, f), 1);
                for k = 1:4, plot(ax, xb(k) + [-0.18 0.18], mn(k)*[1 1], 'k-', 'LineWidth', 1.0); end
            end
            % the two observers' own means: circle, square (white-filled)
            for i = 1:2
                plot(ax, xb + (i - 1.5)*0.14, nanmean(get(P{c}, P{3}(i)).(f), 1), mk{i}, 'MarkerSize', 3.6, ...
                    'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 0.4);
            end
        end
        yl = meas{r,3};
        if strcmp(f, 'dist'), plot(ax, [0.4 4.6], [2 2], 'k:', 'LineWidth', 0.5); end   % one lattice step
        format_axes(ax, 'y'); xlim(ax, [0.4 4.6]); ylim(ax, yl); ax.XTick = 1:4;
        if strcmp(f, 'purity'), ax.YTick = 0.4:0.2:1; end
        if strcmp(f, 'dist'), ax.YTick = 0:1:5; end
        if r == 2, xlabel(ax, 'Stage'); end   % the bottom row
        ylabel(ax, meas{r,2});
        if r == 1   % the letter above the key of the column
            panel_letter(fig, ax, sprintf('(%s)', letters(q)), 'X', x0(q) - 1.45, 'TopAxes', kax(q));
        else
            panel_letter(fig, ax, sprintf('(%s)', letters(2*(r-1) + q)), 'X', x0(q) - 1.45);   % one x per column, whatever the y label
        end
    end
end
export_panel(fig, 'fig7');
