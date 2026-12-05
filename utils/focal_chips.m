function fc = focal_chips(focal, dataset, observer)
% FOCAL_CHIPS  Focal chip of each category for one observer.
%   fc = focal_chips(D.focal, dataset, observer) returns an 11 x nSessions
%   matrix of chip numbers, rows in the order of fig_parameters().categories
%   and columns the naming sessions; 0 where the observer chose no focal
%   chip for that category in that session (e.g. black, which the chip set
%   does not contain). cascade_metrics uses the first session, falling back
%   to the second where the first has none.
figp = fig_parameters();
sel = focal(focal.dataset == dataset & focal.observer == observer, :);
ns = max([sel.session; 1]);
fc = zeros(11, ns);
for i = 1:height(sel)
    [~, ci] = ismember(sel.category(i), figp.categories);
    fc(ci, sel.session(i)) = sel.chip(i);
end
end
