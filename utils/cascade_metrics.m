function R = cascade_metrics(D, chips, dataset, observer, varargin)
% CASCADE_METRICS  Trial-by-trial measures of the cascade selections of one observer,
%   with the same measures under a distance-only null model.
%
%   R = cascade_metrics(D, chips, dataset, observer) computes, for every trial
%   of the observer in the dataset and every stage k = 1..4, from the set of
%   chips retained at that stage (candidate_set):
%     R.n(t,k)        number of chips retained
%     R.dist(t,k)     their mean OSA distance from the test chip
%     R.purity(t,k)   the largest fraction of the retained chips that share one category
%     R.incl(t,k)     the fraction of retained chips in the category of the test chip
%     R.proj(t,k)     the centroid shift (retained chips minus test chip, OSA
%                     metric) projected on the unit vector from the test chip
%                     to the focal chip of its category (NaN if the test chip has no
%                     chromatic category or lies on its focal chip)
%     R.dchroma(t,k)  the change of chroma (distance from the achromatic axis in
%                     the j-g plane) of the centroid relative to the test chip
%     R.dL(t,k)       the change of lightness of the centroid
%   and the same fields in R.null.*(t,k,s) for s = 1..n_null simulated
%   selections of the null model, in which each chip is retained at stage k
%   with a probability that depends only on its distance from the test chip
%   (the observer's own retention rate in bins of distance, pooled over
%   trials) and the number retained is that of the trial (chips drawn
%   without replacement with those probabilities). R.cat is the category of
%   each chip (category_map with the 'consistent' rule: chips named
%   differently in different sessions have none and are left out of the
%   purity and share), R.focal the focal chip of each category (the first
%   session), R.test the test chips, R.trials the rows of D.trials.
%
%   Options: 'NullSamples' (default 200), 'Seed' (default 0), 'Rule' for
%   category_map (default 'consistent').
p = inputParser; p.addParameter('NullSamples', 200); p.addParameter('Seed', 0); p.addParameter('Rule', 'consistent');
p.parse(varargin{:}); o = p.Results;
rng(o.Seed);
dsn = dataset; if startsWith(dataset, "maruyama"), dsn = "maruyama"; end
cat = category_map(D.naming, dsn, observer, o.Rule);
fc = focal_chips(D.focal, dsn, observer); focal = fc(:, 1);
for ci = 1:11, if focal(ci) == 0 && size(fc,2) > 1, focal(ci) = fc(ci, 2); end, end
tr = find(D.trials.dataset == dataset & D.trials.observer == observer);
nT = numel(tr);
w = [2 1 1];
fields = {'n','dist','purity','incl','proj','dchroma','dL'};
for f = fields, R.(f{1}) = nan(nT, 4); R.null.(f{1}) = nan(nT, 4, o.NullSamples); end
R.trials = tr; R.test = D.trials.test_chip(tr); R.cat = cat; R.focal = focal; R.observer = observer; R.dataset = dataset;
% distance bins for the retention rate: edges at the lattice distances
edges = [0 1 2.5 3.5 4.5 5.5 6.5 8 10 13 100];
% pass 1: the observed measures of every trial and stage, and the counts needed
% for the retention curve (chips kept / chips offered, per distance bin and stage)
retained = zeros(numel(edges)-1, 4); offered = zeros(numel(edges)-1, 4);
sets = cell(nT, 4);
for i = 1:nT
    t = tr(i); tc = R.test(i);
    d_all = osa_distance(chips.ljg, chips.ljg(tc,:));
    b_all = discretize(d_all, edges);
    for k = 1:4
        c = candidate_set(D, t, k); sets{i,k} = c;
        R.n(i,k) = numel(c);
        m = measures(c, tc, cat, focal, chips, w);
        for f = fields(2:end), R.(f{1})(i,k) = m.(f{1}); end
        isin = false(424,1); isin(c) = true;
        retained(:,k) = retained(:,k) + accumarray(b_all, isin, [numel(edges)-1 1]);
        offered(:,k) = offered(:,k) + accumarray(b_all, 1, [numel(edges)-1 1]);
    end
end
R.retention = retained ./ max(offered, 1); R.edges = edges;
% pass 2: the null model, drawing for every trial and stage n_null sets of the
% observed size with the distance-only probabilities, and measuring them as in pass 1
for i = 1:nT
    tc = R.test(i);
    d_all = osa_distance(chips.ljg, chips.ljg(tc,:)); b_all = discretize(d_all, edges);
    for k = 1:4
        % probability of each chip from its distance bin; the test chip itself (distance 0,
        % bin 1) is eligible, since it was shuffled among the other 423 chips
        prob = R.retention(b_all, k);
        prob(tc) = R.retention(1, k);
        nk = R.n(i,k);
        prob = max(prob, 1e-6);
        for s = 1:o.NullSamples
            if nk >= 424, c = (1:424)'; else, c = weighted_sample(prob, nk); end
            m = measures(c, tc, cat, focal, chips, w);
            R.null.n(i,k,s) = nk;
            for f = fields(2:end), R.null.(f{1})(i,k,s) = m.(f{1}); end
        end
    end
end
end

function m = measures(c, tc, cat, focal, chips, w)
% the measures of one set of chips c for test chip tc (see the header); w = [2 1 1]
% are the weights of the OSA metric
    m.dist = mean(osa_distance(chips.ljg(c,:), chips.ljg(tc,:)));
    cc = cat(c); cc = cc(cc > 0);
    if isempty(cc), m.purity = NaN; else, m.purity = max(histcounts(cc, 0.5:11.5)) / numel(cc); end
    if cat(tc) > 0 && ~isempty(cc), m.incl = mean(cc == cat(tc)); else, m.incl = NaN; end
    cen = mean(chips.ljg(c,:), 1); t = chips.ljg(tc,:);
    shift = cen - t;
    m.dL = shift(1);
    m.dchroma = hypot(cen(2), cen(3)) - hypot(t(2), t(3));
    m.proj = NaN;
    if cat(tc) > 0 && cat(tc) <= 8 && focal(cat(tc)) > 0
        v = chips.ljg(focal(cat(tc)),:) - t;
        nv = sqrt(sum(v.^2 .* w));
        if nv > 0, m.proj = sum(shift .* v .* w) / nv; end
    end
end

function c = weighted_sample(prob, n)
% n distinct chips drawn one after another with probability proportional to prob
    c = zeros(n, 1); p = prob(:);
    for i = 1:n
        cs = cumsum(p); r = rand * cs(end);
        k = find(cs >= r, 1); c(i) = k; p(k) = 0;
    end
end
