% fig1_hypotheses
% Figure 1: two accounts of memory for a color.
% (a) (i) Uniform uncertainty; (ii) uncertainty bounded by the category and
%     drawn toward its focal color; (iii) a color at a border, which settles
%     into one category on each trial. Drawn on the L = 0 plane with the
%     green and yellow regions of one observer.
% (b) The bowl-and-ball model.
% Output: figs/fig1.{png,pdf}

clearvars; close all;
project_root = fileparts(mfilename('fullpath'));
addpath(fullfile(project_root, 'utils'));
figp = fig_parameters();
chips = load_chips();
txt = {'FontSize', figp.fontsize, 'FontName', figp.fontname};
colT = 'k';
colU = [0.5 0.5 0.5];
W = figp.twocolumn; H = 5.4;
fig = new_figure(W, H);

%% (a) the two accounts in three cases, drawn on the L = 0 plane with two categories (green and yellow)
D = load_cascade();
cat = category_map(D.naming, "sugiyama", "O5");
titles = {{'(i) color difference:', 'uniform uncertainty'}, ...
          {'(ii) categorical: bounded,', 'drawn to the focal color (star)'}, ...
          {'(iii) at a border: settles', 'into one category per trial'}};
ci_pair = [2 3];  % green, yellow
test_jg = {[5 1], [5 1], [7 -1]};
fjg = chips.ljg(chips.index('-4,4,4'), 2:3);    % focal green of O5
fyl = [11 -1];
% for the illustration, the yellow and green regions of O5 at L = 0 are enlarged by a few tiles;
% the tile at (7, -1), the test color of (iii), belongs to both
yellow_extra = [8 -2; 10 -2; 12 -2; 10 0; 12 0; 12 2; 10 -4; 12 -4; 7 -1; 9 -1];
green_extra = [5 1; 6 0; 6 2; 4 0; 7 1; 7 -1];   % (7, -1): the border tile of (iii), in both regions
for q = 1:3
    ax = place_axes(fig, [0.9 + (q-1)*4.3, 1.1, 3.8, 3.5]);
    if q == 1, ax_a = ax; end
    % the two category regions as contours (a small dilation and erosion closes the corner contacts of the tiles)
    for ci = ci_pair
        shp = category_outline(chips, cat, ci, 0);
        extra = {[], green_extra, yellow_extra};   % by category index (1 red, 2 green, 3 yellow)
        for e = 1:size(extra{ci}, 1), [xe, ye] = diamond(extra{ci}(e,1), extra{ci}(e,2), 1.001); shp = union(shp, polyshape(xe, ye)); end
        shp = rmholes(polybuffer(polybuffer(shp, 0.5, 'JointType', 'miter'), -0.4, 'JointType', 'miter'));   % closes the corner contacts and the gaps between tiles
        plot(ax, shp, 'FaceColor', 'none', 'EdgeColor', figp.col.category(ci,:), 'LineWidth', 0.8);
    end
    t = test_jg{q};
    th = linspace(0, 2*pi, 100);
    switch q
        case 1
            % uniform uncertainty: a pale gray disc, with arrows at equal angles
            patch(ax, t(1) + 2.25*cos(th), t(2) + 2.25*sin(th), colU, 'FaceAlpha', 0.24, 'EdgeColor', 'none');
            for ang = (0:45:315)*pi/180
                draw_arrow(ax, t + 0.7*[cos(ang) sin(ang)], t + 1.9*[cos(ang) sin(ang)], 'k', 'LineWidth', 0.7, 'HeadLength', 0.14, 'HeadWidth', 0.11);
            end

        case 2
            % a blob inside the green region, elongated towards the focal green
            d = fjg - t; u = d/norm(d); R = [u; -u(2) u(1)]';
            for r = [1 2 3]
                e = R * ([cos(th)*1.4*r; sin(th)*0.8*r]) + t' + 0.5*r*u';
                patch(ax, e(1,:), e(2,:), figp.col.category(2,:), 'FaceAlpha', 0.24, 'EdgeColor', 'none');
            end
            % the shift, from the test color to the remembered color
            draw_arrow(ax, t + 0.7*u, t + 1.9*u, 'k');
            remembered(ax, t + 2.3*u);
            plot(ax, fjg(1), fjg(2), 'p', 'MarkerSize', 8, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
        case 3
            for k = 1:2
                f = {fjg, fyl}; f = f{k}; col = figp.col.category(ci_pair(k),:);
                d = f - t; u = d/norm(d); R = [u; -u(2) u(1)]';
                for r = [1 2 2.8]
                    e = R * ([cos(th)*1.2*r; sin(th)*0.7*r]) + t' + 1.0*r*u';
                    patch(ax, e(1,:), e(2,:), col, 'FaceAlpha', 0.24, 'EdgeColor', 'none');
                end
                plot(ax, f(1), f(2), 'p', 'MarkerSize', 8, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
                draw_arrow(ax, t + 0.7*u, t + 1.9*u, 'k');
                remembered(ax, t + 2.3*u);
            end
            % labels of the two trials
            text(ax, 0.0, 8.45, 'trial 1', txt{:}, 'Color', figp.col.category(2,:), 'VerticalAlignment', 'top');
            text(ax, 6.6, -4.3, 'trial 2', txt{:}, 'Color', figp.col.category(3,:), 'HorizontalAlignment', 'right');
    end
    plot(ax, t(1), t(2), 'o', 'MarkerSize', 6, 'MarkerEdgeColor', 'none', 'MarkerFaceColor', colT);
    if q == 1
        text(ax, 3.3, -2.25, 'test color', txt{:}, 'Color', colT, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');   % clear of the yellow outline on the right
        plot(ax, [3.45 4.77], [-2.05 0.45], '-', 'Color', colT, 'LineWidth', 0.5);
    end
    xlim(ax, [-2 13.5]); ylim(ax, [-6 8.5]); ax.DataAspectRatio = [1 1 1]; format_axes(ax, false); ax.Color = 'w';
    ax.XTick = []; ax.YTick = [];
    if q == 1, xlabel(ax, 'Yellowness, {\itj}'); ylabel(ax, 'Greenness, {\itg}'); end
    title(ax, titles{q}, txt{:}, 'FontWeight', 'normal');
    % category names
    if q == 1
        text(ax, 10.2, 5.2, 'green', 'Color', figp.col.category(2,:), txt{:}, 'VerticalAlignment', 'middle');
        text(ax, 10.2, 3.85, 'yellow', 'Color', figp.col.category(3,:), txt{:}, 'VerticalAlignment', 'middle');
    end
end
panel_letter(fig, ax_a, '(a)');

%% (b) the bowl-and-ball model
ax = place_axes(fig, [14.1 1.5 3.5 3.5]);
x = linspace(0, 10, 400);
V = 1 - 0.9*exp(-((x-2.5)/1.6).^2) - 0.9*exp(-((x-7.5)/1.6).^2);
hold(ax, 'on');
fill(ax, [x fliplr(x)], [V 1.3*ones(size(V))], [0.92 0.92 0.92], 'EdgeColor', 'none');
plot(ax, x(x <= 5), V(x <= 5), '-', 'Color', figp.col.category(2,:), 'LineWidth', 1.5);
plot(ax, x(x > 5), V(x > 5), '-', 'Color', figp.col.category(3,:), 'LineWidth', 1.5);
% balls on the slopes and on the ridge
ballx = [3.6 5.0 6.3];
for k = 1:3
    xb = ballx(k); yb = interp1(x, V, xb) + 0.075;
    plot(ax, xb, yb, 'o', 'MarkerSize', 6, 'MarkerFaceColor', colT, 'MarkerEdgeColor', 'none');   % the ball: the test color, as in (a)
end
% arrows: down the slopes towards the bottoms; from the ridge, either way
xlim(ax, [0 10]); ylim(ax, [-0.4 1.3]);   % set before the arrows, which are sized on the page
slope = @(x1, x2, col) draw_arrow(ax, [x1 interp1(x, V, x1) + 0.075], [x2 interp1(x, V, x2) + 0.075], 'k');   % arrows black (col unused)
slope(3.35, 2.75, figp.col.category(2,:)); slope(6.55, 7.15, figp.col.category(3,:));
slope(4.75, 4.1, figp.col.category(2,:)); slope(5.25, 5.9, figp.col.category(3,:));
% labels below the bottoms of the bowls
text(ax, 2.5, -0.02, 'focal green', txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
text(ax, 7.5, -0.02, 'focal yellow', txt{:}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
xlim(ax, [0 10]); ylim(ax, [-0.4 1.3]); axis(ax, 'off');
tt = title(ax, 'The bowl-and-ball model', txt{:}, 'FontWeight', 'normal');
tt.Units = 'normalized'; tt.Position(2) = 1.07;   % a little above the top of the bowls
panel_letter(fig, ax, '(b)', 'TopAxes', ax_a);
export_panel(fig, 'fig1');

function remembered(ax, xy)
% The remembered color: a white disc with a black edge, drawn on top of the shading.
h = plot(ax, xy(1), xy(2), 'o', 'MarkerSize', 5, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 0.7);
uistack(h, 'top');
end
