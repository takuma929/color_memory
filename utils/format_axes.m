function format_axes(ax, minor_grid)
% FORMAT_AXES  Apply the shared typography and axis styling to a panel.
%   format_axes(ax) sets the font (tick labels 7 pt, axis labels 8 pt), tick
%   direction, axis color and line width used throughout the paper and
%   switches on a thin dark-gray grid with minor lines on both axes.
%   format_axes(ax, 'y') draws major grid lines on the y axis only (for
%   panels with categorical x), format_axes(ax, 'ym') the same with minor
%   lines; format_axes(ax, false) leaves the grid off.

if nargin < 2; minor_grid = true; end
grid_y_only = ischar(minor_grid) || isstring(minor_grid);
minor_lines = ~grid_y_only || strcmp(char(minor_grid), 'ym');
if grid_y_only, minor_grid = true; end
figp = fig_parameters();
% typography and axis lines (ticks outside, no box, black axes drawn beneath the data)

ax.FontName = figp.fontname; ax.FontSize = figp.fontsize;
ax.LineWidth = figp.axeslinewidth; ax.TickDir = 'out'; box(ax,'off');
ax.XColor = 'k'; ax.YColor = 'k'; ax.Layer = 'bottom';
ax.LabelFontSizeMultiplier = 1; ax.TitleFontSizeMultiplier = 1;
ax.XLabel.FontSize = figp.fontsize_axis; ax.YLabel.FontSize = figp.fontsize_axis;
ax.XTickLabelRotation = 0; ax.TickLength = [0.02 0.02];
if minor_grid
    grid(ax, 'on');
    if minor_lines, grid(ax, 'minor'); else, ax.XMinorGrid = 'off'; ax.YMinorGrid = 'off'; end   % log axes switch minor lines on by themselves
    ax.GridColor = [0.25 0.25 0.25]; ax.GridAlpha = 0.22; ax.GridLineWidth = 0.3;
    ax.MinorGridColor = [0.25 0.25 0.25]; ax.MinorGridAlpha = 0.12; ax.MinorGridLineStyle = '-'; ax.MinorGridLineWidth = 0.3;
    if grid_y_only, ax.XGrid = 'off'; ax.XMinorGrid = 'off'; end
end
end
