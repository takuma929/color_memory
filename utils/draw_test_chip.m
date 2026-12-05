function draw_test_chip(ax, chips, c, varargin)
% DRAW_TEST_CHIP  Mark the test chip in a j-g or j-L plane.
%   draw_test_chip(ax, chips, c) draws a ring around the position of chip c
%   in the j-g plane; draw_test_chip(ax, chips, c, 'Plane', 'jL') in the j-L
%   plane. The ring is drawn in figp.col.test.
%   'Size' sets the marker size (default 7).
p = inputParser; p.addParameter('Plane', 'jg'); p.addParameter('Size', 7); p.parse(varargin{:}); o = p.Results;
figp = fig_parameters();
switch o.Plane
    case 'jg', x = chips.ljg(c,2); y = chips.ljg(c,3);
    case 'jL', x = chips.ljg(c,2); y = chips.ljg(c,1);
end
plot(ax, x, y, 'o', 'MarkerSize', o.Size, 'MarkerEdgeColor', figp.col.test, 'MarkerFaceColor', 'none', 'LineWidth', 1.2);
end
