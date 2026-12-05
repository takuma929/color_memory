function [cat, sessions] = category_map(naming, dataset, observer, rule)
% CATEGORY_MAP  Category of each chip for one observer, from the naming data.
%   cat = category_map(D.naming, dataset, observer) returns a 424 x 1 vector
%   of category indices (1-11 in the order of fig_parameters().categories)
%   for the chips named with the same category in every session of that
%   observer, and 0 for chips named inconsistently (or not named).
%   category_map(..., 'any') returns, for each chip, the category of its
%   last session instead (every named chip gets a category; chips named
%   differently across sessions take the category of the later session).
%   category_map(..., 'majority') gives the category named in more than half
%   of the sessions. The second output is the number of sessions found.
%   The paper uses the 'consistent' rule.
if nargin < 4, rule = 'consistent'; end
figp = fig_parameters();
sel = naming(naming.dataset == dataset & naming.observer == observer, :);
sessions = max(sel.session);
cat = zeros(424, 1);
if sessions == 0, return; end
% per(c, s): category index of chip c in session s (0 = not named)
per = zeros(424, sessions);
for s = 1:sessions
    rows = sel(sel.session == s, :);
    [~, ci] = ismember(rows.category, figp.categories);
    per(rows.chip, s) = ci;
end
switch rule
    case 'consistent'
        cons = all(per == per(:, 1), 2) & per(:, 1) > 0;
        cat(cons) = per(cons, 1);
    case 'any'
        for c = 1:424
            v = per(c, per(c, :) > 0);
            if ~isempty(v), cat(c) = v(end); end
        end
    case 'majority'
        for c = 1:424
            v = per(c, per(c, :) > 0);
            if isempty(v), continue; end
            m = mode(v);
            if sum(v == m) > numel(v)/2, cat(c) = m; end
        end
end
end
