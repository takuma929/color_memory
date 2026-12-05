function panel_letter(fig, ax, str, varargin)
% PANEL_LETTER  Write a panel letter aligned with an axes.
%   panel_letter(fig, ax, '(a)') writes the bold letter so that its left
%   edge is the left edge of everything the axes draws (its y label and tick
%   labels included, from ax.TightInset) and its bottom sits just above the
%   top of the axes and its title. Every figure therefore has its letters in
%   the same place relative to the panels.
%   Option 'TopAxes' (an axes handle): take the top from that axes instead
%   (for a panel with a key drawn in a separate axes above the plot).
%   Option 'Gap' (default 0.12 cm): space between the panel and the letter.
%   Option 'X' (cm from the left edge of the figure): put the letter there
%   instead of at the axes' TightInset, so that the letters of panels whose
%   y labels differ in width still line up.
p = inputParser; p.addParameter('TopAxes', []); p.addParameter('Gap', 0.12); p.addParameter('X', []); p.parse(varargin{:}); o = p.Results;
drawnow;
figp = fig_parameters();
H = fig.Position(4);
pos = ax.Position; ti = ax.TightInset;      % centimeters (place_axes sets the units)
x = pos(1) - ti(1);
if ~isempty(o.X), x = o.X; end
top = ax; if ~isempty(o.TopAxes), top = o.TopAxes; end
tp = top.Position; tt = top.TightInset;
y_top = tp(2) + tp(4) + tt(4);               % from the bottom of the figure
canvas = findobj(fig, 'Tag', 'label_canvas');
if isempty(canvas)
    canvas = axes(fig, 'Units', 'normalized', 'Position', [0 0 1 1], 'Visible', 'off', 'Tag', 'label_canvas', 'HitTest', 'off');
    xlim(canvas, [0 fig.Position(3)]); ylim(canvas, [0 H]); hold(canvas, 'on'); canvas.YDir = 'reverse';
end
text(canvas, x, H - y_top - o.Gap, str, 'FontName', figp.fontname, 'FontSize', figp.fontsize_label, ...
    'FontWeight', 'bold', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'left', 'Tag', 'panel_letter');
end
