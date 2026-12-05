function [cat, sessions] = crt_category_map(naming, observer, min_sessions)
% CRT_CATEGORY_MAP  Category of each of the 1355 CRT colors for one observer.
%   cat = crt_category_map(M.naming, observer) returns a 1355 x 1 vector of
%   category indices for the colors named with the same category in all
%   sessions (two sessions; for O10, who ran five, the category given in at
%   least four of them, as in the original analysis), and 0 otherwise.
%   crt_category_map(..., k) requires agreement in at least k sessions.
figp = fig_parameters();
sel = naming(naming.observer == observer, :);
sessions = max(sel.session);
if nargin < 3 || isempty(min_sessions)
    min_sessions = sessions - (sessions >= 5);
end
% per(c, s): category index of color c in session s (0 = not named)
per = zeros(1355, sessions);
for s = 1:sessions
    rows = sel(sel.session == s, :);
    [~, ci] = ismember(rows.category, figp.categories);
    per(rows.id, s) = ci;
end
% a color's category is the most frequent name if it was given in at least min_sessions sessions
cat = zeros(1355, 1);
for c = 1:1355
    v = per(c, per(c, :) > 0);
    if isempty(v), continue; end
    m = mode(v);
    if sum(v == m) >= min_sessions, cat(c) = m; end
end
end
