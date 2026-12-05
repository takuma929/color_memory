function R = matching_metrics(M, observer, varargin)
% MATCHING_METRICS  Measures of the memory matches of one observer, with a null model.
%   R = matching_metrics(M, observer) returns, per match (row of M.match for
%   the observer):
%     R.d        OSA distance between the test color and the match
%     R.same     the match lies in the category of the test color (NaN if either has no category)
%     R.proj     the shift projected on the unit vector from the test color to
%                the focal color of its category (NaN for achromatic categories)
%     R.dchroma  change of chroma (distance from the achromatic axis in j-g)
%     R.dL       change of lightness
%   and the same under a null model in which the match is displaced from the
%   test color by the observed distance in a random direction, to a color
%   of the 1355 (the nearest color to the random displacement), R.null.*
%   (nMatch x nSamples). R.cat is the category map, R.focal the focal colors.
%   Also returns, per test color, the dispersion of its 5 matches: R.spread
%   (mean distance of the matches from their centroid) and R.purity (largest
%   fraction of the matches in one category).
p = inputParser; p.addParameter('NullSamples', 100); p.addParameter('Seed', 0); p.parse(varargin{:}); o = p.Results;
rng(o.Seed);
figp = fig_parameters();
cat = crt_category_map(M.naming, observer);
fc = M.focal(M.focal.observer == observer, :);
focal = zeros(11, 3);
for i = 1:height(fc), [~, ci] = ismember(fc.category(i), figp.categories); focal(ci, :) = [fc.L(i) fc.j(i) fc.g(i)]; end
r = M.match(M.match.observer == observer, :);
test = [r.test_L r.test_j r.test_g]; mt = [r.match_L r.match_j r.match_g];
n = height(r); w = [2 1 1];
R.observer = observer; R.cat = cat; R.focal = focal; R.test_id = r.test_id; R.match_id = r.match_id;
R.d = osa_distance(test, mt);
R.same = nan(n, 1); R.proj = nan(n, 1);
both = cat(r.test_id) > 0 & cat(r.match_id) > 0;
R.same(both) = cat(r.match_id(both)) == cat(r.test_id(both));
R.dchroma = hypot(mt(:,2), mt(:,3)) - hypot(test(:,2), test(:,3));
R.dL = mt(:,1) - test(:,1);
for i = 1:n
    ct = cat(r.test_id(i));
    if ct > 0 && ct <= 8 && any(focal(ct,:))
        v = focal(ct,:) - test(i,:); nv = sqrt(sum(v.^2 .* w));
        if nv > 0, R.proj(i) = sum((mt(i,:) - test(i,:)) .* v .* w) / nv; end
    end
end
% null model: for each match, S colors at the observed distance from the test color in
% random directions of the metric space (axes scaled by sqrt(w)), snapped to the
% nearest of the 1355 lattice colors; a match at distance 0 stays at the test color
S = o.NullSamples;
R.null.same = nan(n, S); R.null.proj = nan(n, S); R.null.dchroma = nan(n, S); R.null.dL = nan(n, S);
ljg = M.ljg; ljgw = ljg .* sqrt(w);
for i = 1:n
    if R.d(i) == 0
        ids = repmat(r.test_id(i), S, 1);
    else
        dir = randn(S, 3); dir = dir ./ sqrt(sum(dir.^2, 2));      % random directions in the metric space
        target = test(i,:) .* sqrt(w) + R.d(i) * dir;               % displaced point in the metric space
        [~, ids] = min(sum((permute(ljgw, [3 2 1]) - target).^2, 2), [], 3);
    end
    mt_n = ljg(ids, :);
    ct = cat(r.test_id(i));
    if ct > 0
        cn = cat(ids); ok = cn > 0; R.null.same(i, ok) = cn(ok) == ct;
    end
    R.null.dchroma(i, :) = hypot(mt_n(:,2), mt_n(:,3))' - hypot(test(i,2), test(i,3));
    R.null.dL(i, :) = mt_n(:,1)' - test(i,1);
    if ct > 0 && ct <= 8 && any(focal(ct,:))
        v = focal(ct,:) - test(i,:); nv = sqrt(sum(v.^2 .* w));
        if nv > 0, R.null.proj(i, :) = ((mt_n - test(i,:)) .* w * v') / nv; end
    end
end
% per test color: the dispersion and the category purity of its five matches
[ut, ~, it] = unique(r.test_id);
R.test_unique = ut; nt = numel(ut);
R.spread = nan(nt, 1); R.purity = nan(nt, 1);
for k = 1:nt
    rows = find(it == k);
    pts = mt(rows, :); cen = mean(pts, 1);
    R.spread(k) = mean(osa_distance(pts, cen));
    cc = cat(r.match_id(rows)); cc = cc(cc > 0);
    if ~isempty(cc), R.purity(k) = max(histcounts(cc, 0.5:11.5)) / numel(cc); end
end
end
