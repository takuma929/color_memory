function h = draw_chip_plane(ax, chips, L, scale)
% DRAW_CHIP_PLANE  The chips of one lightness level as colored tiles in the j-g plane.
%   draw_chip_plane(ax, chips, L) draws every chip at lightness level L as
%   a diamond tile filled with its sRGB rendering. scale (default 0.94) is
%   the tile size relative to the full tile.
if nargin < 4, scale = 0.94; end
idx = find(chips.ljg(:,1) == L);
h = gobjects(numel(idx), 1);
for i = 1:numel(idx)
    c = idx(i);
    [x, y] = diamond(chips.ljg(c,2), chips.ljg(c,3), scale);
    h(i) = patch(ax, x, y, chips.rgb(c,:), 'EdgeColor', 'none');
end
end
