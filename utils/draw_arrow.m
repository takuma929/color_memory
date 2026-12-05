function h = draw_arrow(ax, p1, p2, col, varargin)
% DRAW_ARROW  A straight arrow in data coordinates with a filled head.
%   h = draw_arrow(ax, p1, p2, col) draws a line from p1 to p2 (data units,
%   [x y]) with a filled triangular head at p2, in color col. The head is
%   sized in centimetres on the page (so it looks the same in every axes,
%   whatever the data scaling), by converting the data units to
%   centimetres through the axes' position and limits; axes with a fixed
%   DataAspectRatio use the smaller of the two scales, as MATLAB does.
%   Options: 'LineWidth' (0.8), 'HeadLength' (0.18 cm), 'HeadWidth' (0.14 cm).
%   Returns the handles of the line and the head.

p = inputParser;
addParameter(p, 'LineWidth', 0.8);
addParameter(p, 'HeadLength', 0.18);
addParameter(p, 'HeadWidth', 0.14);
parse(p, varargin{:});
o = p.Results;

% centimetres per data unit along x and y
u = ax.Units; ax.Units = 'centimeters'; pos = ax.Position; ax.Units = u;
sx = pos(3) / diff(xlim(ax)); sy = pos(4) / diff(ylim(ax));
if strcmp(ax.DataAspectRatioMode, 'manual')
    s = min(sx, sy) ./ ax.DataAspectRatio(1:2) * ax.DataAspectRatio(1);
    sx = s(1); sy = s(2);
end
S = [sx sy];

q1 = p1 .* S; q2 = p2 .* S;             % in centimetres
d = q2 - q1; L = norm(d); if L == 0, h = []; return; end
dir = d / L; nrm = [-dir(2) dir(1)];
base = q2 - o.HeadLength * dir;          % the line stops at the base of the head
tri = [q2; base + o.HeadWidth/2 * nrm; base - o.HeadWidth/2 * nrm];
hl = plot(ax, [q1(1) base(1)] / sx, [q1(2) base(2)] / sy, '-', 'Color', col, 'LineWidth', o.LineWidth);
hh = patch(ax, tri(:,1) / sx, tri(:,2) / sy, col, 'EdgeColor', 'none');
h = [hl hh];
end
