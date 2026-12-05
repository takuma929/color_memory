% fig6_category_effects
% Figure 6: colors at a category boundary (Experiment 1).
% (a) Category purity at stages 1 to 3 for interior test chips (all 12
%     lattice neighbours in the same category) and border test chips,
%     observed and null.
% (b) Proportion of test chips whose stage-2 sets had the same majority
%     category in the two sessions of Experiment 1a, observed and null.
% Output: figs/fig6.{png,pdf}; statistics printed.

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
txt = {'FontSize', figp.fontsize, 'FontName', figp.fontname};
chips = load_chips(); D = load_cascade();
obs = {"maruyama_memory", "O1"; "maruyama_memory", "O2"; "maruyama_memory", "O3"; "maruyama_memory", "O4"; ...
       "sugiyama", "O5"; "sugiyama", "O6"; "sugiyama", "O7"};
Rs = cellfun(@(d, o) cascade_metrics(D, chips, d, o), obs(:,1), obs(:,2), 'UniformOutput', false);
nO = numel(Rs);
% one color per observer of Experiment 1a for the dots of (b)
colO = [figp.col.series(2,:); figp.col.series(3,:); figp.col.series(4,:); 0.25 0.25 0.25; 0.5 0.5 0.5; 0.5 0.5 0.5; 0.5 0.5 0.5];

%% interior vs border test chips
% a test chip is 'interior' if all 12 lattice neighbours (distance 2) share its category
neighbours = @(c) find(osa_distance(chips.ljg, chips.ljg(c,:)) <= 2.01 & (1:424)' ~= c);
pur_int = nan(nO, 2); pur_bor = nan(nO, 2);   % observed, null (stage 2, for the text)
pur_int3 = nan(nO, 3, 2); pur_bor3 = nan(nO, 3, 2);   % the same at stages 1 to 3 (panel c)
sess_int = nan(nO, 2); sess_bor = nan(nO, 2); n_int = zeros(nO,1); n_bor = zeros(nO,1); n_nocat = zeros(nO,1);
for i = 1:nO
    R = Rs{i}; cat = R.cat; nT = numel(R.trials);
    interior = false(nT, 1);
    for t = 1:nT
        tc = R.test(t); nb = neighbours(tc);
        interior(t) = cat(tc) > 0 && all(cat(nb) == cat(tc));
    end
    for k = 1:3
        pur_int3(i, k, :) = [nanmean(R.purity(interior, k)), nanmean(nanmean(R.null.purity(interior, k, :), 3))];
        pur_bor3(i, k, :) = [nanmean(R.purity(~interior, k)), nanmean(nanmean(R.null.purity(~interior, k, :), 3))];
    end
    k = 2;
    pur_int(i, :) = [nanmean(R.purity(interior, k)), nanmean(nanmean(R.null.purity(interior, k, :), 3))];
    pur_bor(i, :) = [nanmean(R.purity(~interior, k)), nanmean(nanmean(R.null.purity(~interior, k, :), 3))];
    n_int(i) = sum(interior); n_bor(i) = sum(~interior); n_nocat(i) = sum(cat(R.test) == 0);   % test chips without a consistent name count as border
    % session agreement (Experiment 1a only: two sessions); seeded so that the null is reproducible
    rng(1);
    if R.dataset == "maruyama_memory"
        tests = unique(R.test); agree = nan(numel(tests), 1); isint = false(numel(tests), 1); agree_null = nan(numel(tests), 1);
        for j = 1:numel(tests)
            tt = find(R.test == tests(j));
            if numel(tt) ~= 2, continue; end
            isint(j) = interior(tt(1));
            m = zeros(1, 2);
            for q = 1:2
                c = candidate_set(D, R.trials(tt(q)), k); cc = cat(c); cc = cc(cc > 0);
                if isempty(cc), m(q) = 0; else, m(q) = mode(cc); end
            end
            agree(j) = m(1) == m(2) && m(1) > 0;
            % null: majority category of two independent null draws of the same sizes
            tc = tests(j); d_all = osa_distance(chips.ljg, chips.ljg(tc,:)); b_all = discretize(d_all, R.edges);
            prob = R.retention(b_all, k); prob = max(prob, 1e-6);
            ag = zeros(50, 1);
            for s = 1:50
                mm = zeros(1, 2);
                for q = 1:2
                    nk = R.n(tt(q), k); c = zeros(nk, 1); pp = prob;
                    for ii = 1:nk, cs = cumsum(pp); rr = rand*cs(end); kk = find(cs >= rr, 1); c(ii) = kk; pp(kk) = 0; end
                    cc = cat(c); cc = cc(cc > 0); if isempty(cc), mm(q) = 0; else, mm(q) = mode(cc); end
                end
                ag(s) = mm(1) == mm(2) && mm(1) > 0;
            end
            agree_null(j) = mean(ag);
        end
        sess_int(i, :) = [nanmean(agree(isint)), nanmean(agree_null(isint))];
        sess_bor(i, :) = [nanmean(agree(~isint)), nanmean(agree_null(~isint))];
    end
end
fprintf('Stage-2 purity, interior test chips (n = %d): observed %.3f, null %.3f; border chips (n = %d): observed %.3f, null %.3f\n', ...
    sum(n_int), mean(pur_int(:,1)), mean(pur_int(:,2)), sum(n_bor), mean(pur_bor(:,1)), mean(pur_bor(:,2)));
[~, p1, ~, s1] = ttest(pur_int(:,1), pur_int(:,2)); [~, p2, ~, s2] = ttest(pur_bor(:,1), pur_bor(:,2)); [~, p3, ~, s3] = ttest(pur_int(:,1), pur_bor(:,1));
fprintf('  paired t tests over observers: interior obs vs null t(%d) = %.2f, p = %.2g; border obs vs null t(%d) = %.2f, p = %.2g; interior vs border (observed) t(%d) = %.2f, p = %.2g\n', ...
    s1.df, s1.tstat, p1, s2.df, s2.tstat, p2, s3.df, s3.tstat, p3);
fprintf('  test chips (trials) with no consistent category, counted as border: %d of %d\n', sum(n_nocat), sum(n_int) + sum(n_bor));
for k = 1:3
    [~, pk1, ~, sk1] = ttest(pur_int3(:,k,1), pur_int3(:,k,2)); [~, pk2, ~, sk2] = ttest(pur_bor3(:,k,1), pur_bor3(:,k,2));
    fprintf('  stage %d: interior vs null t(%d) = %.2f, p = %.2g; border vs null t(%d) = %.2f, p = %.2g\n', k, sk1.df, sk1.tstat, pk1, sk2.df, sk2.tstat, pk2);
end
fprintf('  purity by stage, interior obs %s null %s; border obs %s null %s\n', mat2str(squeeze(mean(pur_int3(:,:,1),1))',2), mat2str(squeeze(mean(pur_int3(:,:,2),1))',2), mat2str(squeeze(mean(pur_bor3(:,:,1),1))',2), mat2str(squeeze(mean(pur_bor3(:,:,2),1))',2));
fprintf('Session agreement of the majority category (Experiment 1a, 4 observers): interior obs %.2f null %.2f; border obs %.2f null %.2f\n', ...
    nanmean(sess_int(:,1)), nanmean(sess_int(:,2)), nanmean(sess_bor(:,1)), nanmean(sess_bor(:,2)));
% paired t test over the four observers: border chips, observed agreement against the null's
[~, p_sb, ~, st_sb] = ttest(sess_bor(:,1), sess_bor(:,2));
fprintf('  border chips, observed vs null agreement: paired t(%d) = %.2f, p = %.2g; per observer obs %s null %s\n', st_sb.df, st_sb.tstat, p_sb, mat2str(round(sess_bor(:,1)',2)), mat2str(round(sess_bor(:,2)',2)));

%% ---- figure
W = figp.onecolumn; H = 5.4;
fig = new_figure(W, H);
pw = 3.2; ph = 3.2; x0 = [1.05 5.65]; y0 = 1.3;   % square panels; the y label of (b) has two lines
% key to the observer colors of (b)
kax = place_axes(fig, [x0(2) 0.75 pw 0.4]); axis(kax, 'off'); xlim(kax, [0 pw]); ylim(kax, [0 1]);
x = 0.08;
for i = 1:4
    plot(kax, x, 0.5, 'o', 'MarkerSize', 3.5, 'MarkerFaceColor', colO(i,:), 'MarkerEdgeColor', 'none');
    text(kax, x + 0.15, 0.5, sprintf('O%d', i), txt{:}, 'VerticalAlignment', 'middle'); x = x + 0.78;
end
% (a) interior vs border purity
ax = place_axes(fig, [x0(1) y0 pw ph]);
% interior (circles) and border (squares) test chips, observed (solid) and null (gray, dotted); mean and s.e. over observers
cI = figp.col.accent; cB = figp.col.exp1b;
series = {pur_int3(:,:,1), 'o', cI, '-'; pur_bor3(:,:,1), 's', cB, '-'; pur_int3(:,:,2), 'o', [0.55 0.55 0.55], ':'; pur_bor3(:,:,2), 's', [0.55 0.55 0.55], ':'};
for q = 1:4
    v = series{q,1}; m = mean(v, 1); se = std(v, 0, 1)/sqrt(nO); xq = (1:3) + 0.06*(mod(q,2) - 0.5);
    plot(ax, xq, m, series{q,4}, 'Color', series{q,3}, 'LineWidth', 1.0);
    for k = 1:3, plot(ax, xq(k)*[1 1], m(k) + se(k)*[-1 1], '-', 'Color', series{q,3}, 'LineWidth', 0.8); end
    ms = 6; if series{q,2} == 's', ms = 7; end   % a square looks smaller than a circle of the same size
    plot(ax, xq, m, series{q,2}, 'MarkerSize', ms, 'MarkerFaceColor', series{q,3}, 'MarkerEdgeColor', 'k', 'LineWidth', 0.4);
end
format_axes(ax, 'y'); xlim(ax, [0.6 3.4]); ylim(ax, [0.4 1.05]); ax.YTick = 0.4:0.2:1; ax.XTick = 1:3;
ylabel(ax, 'Category purity'); xlabel(ax, 'Stage');
% key
kx = 2.5; ky = [0.60 0.53 0.46];
plot(ax, kx, ky(1), 'o', 'MarkerSize', 6, 'MarkerFaceColor', cI, 'MarkerEdgeColor', 'k', 'LineWidth', 0.4); text(ax, kx + 0.15, ky(1), 'interior', txt{:}, 'VerticalAlignment', 'middle');
plot(ax, kx, ky(2), 's', 'MarkerSize', 7, 'MarkerFaceColor', cB, 'MarkerEdgeColor', 'k', 'LineWidth', 0.4); text(ax, kx + 0.15, ky(2), 'border', txt{:}, 'VerticalAlignment', 'middle');
plot(ax, kx + [-0.12 0.12], ky(3)*[1 1], ':', 'Color', [0.55 0.55 0.55], 'LineWidth', 1.0); text(ax, kx + 0.15, ky(3), 'null', txt{:}, 'VerticalAlignment', 'middle');
panel_letter(fig, ax, '(a)', 'TopAxes', kax);   % level with (b), which sits below its key
% (b) session agreement
ax = place_axes(fig, [x0(2) y0 pw ph]);
xs = [1 2 3.2 4.2]; cols = {figp.col.tint(1,:), figp.col.null, figp.col.tint(1,:), figp.col.null};   % observed / null, interior then border
vals = {sess_int(:,1), sess_int(:,2), sess_bor(:,1), sess_bor(:,2)};
for q = 1:4
    v = vals{q}; v = v(~isnan(v));
    bar(ax, xs(q), mean(v), 0.8, 'FaceColor', cols{q}, 'EdgeColor', 'none');
    for i = 1:nO, if ~isnan(vals{q}(i)), plot(ax, xs(q) + (i-2.5)*0.1, vals{q}(i), 'o', 'MarkerSize', 3.5, 'MarkerFaceColor', colO(i,:), 'MarkerEdgeColor', 'none'); end, end
    plot(ax, xs(q)*[1 1], mean(v) + std(v)/sqrt(numel(v))*[-1 1], 'k-', 'LineWidth', 0.7);
end
format_axes(ax, 'y'); xlim(ax, [0.3 4.9]); ylim(ax, [0 1.02]); ax.YTick = 0:0.2:1; ax.XTick = [1.5 3.7]; ax.XTickLabel = {'interior', 'border'};
ylabel(ax, {'Same category', 'in both sessions'}); xlabel(ax, 'Test chip (Exp. 1a)');
panel_letter(fig, ax, '(b)', 'TopAxes', kax);   % above the key
export_panel(fig, 'fig6');
