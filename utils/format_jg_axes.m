function format_jg_axes(ax, varargin)
% FORMAT_JG_AXES  Standard limits, ticks and labels of a j-g plane.
%   format_jg_axes(ax) sets the j (yellowness, -7..13) and g (greenness,
%   -11..7) axes with equal aspect ratio. Options: 'Labels' (true/false),
%   'Ticks' (true/false), 'Grid' (default false).
p = inputParser; p.addParameter('Labels', true); p.addParameter('Ticks', true); p.addParameter('Grid', false);
p.parse(varargin{:}); o = p.Results;
figp = fig_parameters();
% the j-g plane holds all 424 chips within j = -7..13 and g = -11..7; equal aspect so
% that the lattice tiles are regular diamonds
xlim(ax, [-8 14]); ylim(ax, [-12 8]);
ax.DataAspectRatio = [1 1 1];
format_axes(ax, o.Grid);
ax.Color = 'w';
if o.Ticks
    ax.XTick = -7:4:13; ax.YTick = -11:4:7;
else
    ax.XTick = []; ax.YTick = [];
end
if o.Labels
    xlabel(ax, 'Yellowness, {\itj}'); ylabel(ax, 'Greenness, {\itg}');
end
ax.TickLength = [0.015 0.015];
ax.FontSize = figp.fontsize;
end
