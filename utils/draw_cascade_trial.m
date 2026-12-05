function lims = draw_cascade_trial(fig, pos, D, chips, t, cat, varargin)
% DRAW_CASCADE_TRIAL  One trial of the cascade selection in the j-g and j-L planes.
%   draw_cascade_trial(fig, [left top width], D, chips, t, cat) draws the
%   j-g plane above the j-L plane, `width` cm wide, for trial t (a row of
%   D.trials): the test chip (red ring), the final choice (black-edged
%   circle in the chip's color), an arrow from one to the other, and the
%   regions of the categories of the test chip and of the retained chips
%   (cat, from category_map), projected onto each plane.
%   Options:
%     'Categories'  category indices to draw (default: as above)
%     'Focal'       11 x 1 focal chip numbers, drawn as stars (0 = none)
%     'Window'      [wj wg wL], extent of the view around the retained chips
%                   (default: the whole plane)
%     'Limits'      the output of another call, to share its frame
%     'Labels'      axis labels (default true)
%     'LLabel'      write the test chip's lightness in the j-g panel
%   Returns the axis limits used (fields xl, yl1, yl2).
p = inputParser; p.addParameter('Categories', []); p.addParameter('Labels', true); p.addParameter('Focal', []);
p.addParameter('Window', []); p.addParameter('LLabel', false); p.addParameter('Limits', []); p.parse(varargin{:}); o = p.Results;
figp = fig_parameters();
tc = D.trials.test_chip(t);
kept = candidate_set(D, t, 1); final = candidate_set(D, t, 4);
if isempty(o.Categories)
    cats = unique(cat([kept; tc])); cats = cats(cats > 0)';
else
    cats = o.Categories;
end
% axis limits
if ~isempty(o.Limits)
    xl = o.Limits.xl; yl1 = o.Limits.yl1; yl2 = o.Limits.yl2;
elseif isempty(o.Window)
    xl = [-8 14]; yl1 = [-12 8]; yl2 = [-8 6];
else
    pts = [kept; tc]; f = [];
    if ~isempty(o.Focal), f = o.Focal(cats); f = f(f > 0); end
    xl = window_limits(chips.ljg([pts; f(:)], 2), chips.ljg(pts, 2), o.Window(1));
    yl1 = window_limits(chips.ljg([pts; f(:)], 3), chips.ljg(pts, 3), o.Window(2));
    yl2 = window_limits(chips.ljg([pts; f(:)], 1), chips.ljg(pts, 1), o.Window(3));
end
lims = struct('xl', xl, 'yl1', yl1, 'yl2', yl2);
w = pos(3); h_jg = w * diff(yl1)/diff(xl); h_jL = w * diff(yl2)/diff(xl);
ax1 = place_axes(fig, [pos(1) pos(2) w h_jg]);
ax2 = place_axes(fig, [pos(1) pos(2) + h_jg + 0.85 w h_jL]);
% category regions
for ci = cats
    shp = category_outline(chips, cat, ci, []);
    if shp.NumRegions > 0, plot(ax1, shp, 'FaceColor', figp.col.category(ci,:), 'FaceAlpha', 0.18, 'EdgeColor', 'none'); end
    shp = category_outline_jL(chips, cat, ci);
    if shp.NumRegions > 0, plot(ax2, shp, 'FaceColor', figp.col.category(ci,:), 'FaceAlpha', 0.18, 'EdgeColor', 'none'); end
end
% final choice
for ch = final'
    scatter(ax1, chips.ljg(ch,2), chips.ljg(ch,3), 7.5^2, 'o', 'MarkerFaceColor', chips.rgb(ch,:), 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
    plot(ax2, chips.ljg(ch,2), chips.ljg(ch,1), 'o', 'MarkerSize', 7.5, 'MarkerFaceColor', chips.rgb(ch,:), 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
end
% focal chips
if ~isempty(o.Focal)
    for ci = cats
        fc = o.Focal(ci); if fc == 0, continue; end
        plot(ax1, chips.ljg(fc,2), chips.ljg(fc,3), 'p', 'MarkerSize', 9, 'MarkerFaceColor', figp.col.category(ci,:), 'MarkerEdgeColor', 'k', 'LineWidth', 0.3);
        plot(ax2, chips.ljg(fc,2), chips.ljg(fc,1), 'p', 'MarkerSize', 9, 'MarkerFaceColor', figp.col.category(ci,:), 'MarkerEdgeColor', 'k', 'LineWidth', 0.3);
    end
end
% test chip, and the shift to the final choice
draw_test_chip(ax1, chips, tc); draw_test_chip(ax2, chips, tc, 'Plane', 'jL');
if ~isempty(final) && final(1) ~= tc
    shift_arrow(ax1, chips.ljg(tc, [2 3]), chips.ljg(final(1), [2 3]));
    shift_arrow(ax2, chips.ljg(tc, [2 1]), chips.ljg(final(1), [2 1]));
end
% axes
format_jg_axes(ax1, 'Labels', o.Labels);
xlim(ax1, xl); ylim(ax1, yl1);
xlim(ax2, xl); ylim(ax2, yl2); ax2.DataAspectRatio = [1 1 1]; format_axes(ax2, false); ax2.Color = 'w';
ax2.XTick = -7:4:13; ax2.YTick = -7:4:5; ax2.TickLength = [0.015 0.015];
if o.Labels, xlabel(ax2, 'Yellowness, {\itj}'); ylabel(ax2, 'Lightness, {\itL}'); end
ax1.FontSize = figp.fontsize; ax2.FontSize = figp.fontsize;
if o.LLabel
    text(ax1, xl(1) + 0.04*diff(xl), yl1(2) - 0.03*diff(yl1), sprintf('{\\itL} = %d', chips.ljg(tc,1)), 'FontSize', figp.fontsize, 'FontName', figp.fontname, ...
        'VerticalAlignment', 'top', 'BackgroundColor', 'w', 'Margin', 0.5);
end
end

function shift_arrow(ax, p1, p2)
% Arrow from p1 to p2, shortened by 0.6 units at both ends to clear the two markers.
d = p2 - p1; L = norm(d);
if L < 1.4, return; end
u = d/L;
draw_arrow(ax, p1 + 0.6*u, p2 - 0.6*u, 'k', 'LineWidth', 0.7, 'HeadLength', 0.10, 'HeadWidth', 0.075);
end

function lim = window_limits(v_all, v_core, w)
% Limits of extent w that contain the core values (retained chips and test chip)
% and, if they fit, the focal chips too; centered on an integer.
lo = min(v_core); hi = max(v_core);
if max(v_all) - min(v_all) <= w - 2, lo = min(v_all); hi = max(v_all); end
c = round((lo + hi)/2);
lim = c + [-w/2 w/2];
end
