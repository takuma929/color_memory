function export_panel(fig, name)
% EXPORT_PANEL  Save a figure into figs/ as a high-resolution PNG and a PDF.
%   export_panel(fig, name) writes figs/<name>.png and figs/<name>.pdf at
%   the size the figure was built at, and closes the figure. Fractional
%   tick labels are first given a uniform number of decimals.
%
%   The PNG is written at fig_parameters().dpi (600), reduced where needed
%   so that neither side exceeds 3990 px (print rasterises in 4000-px tiles
%   and clips markers that cross a tile boundary): 560 dpi for a two-column
%   figure.

figp = fig_parameters();
figs_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'figs');
if ~exist(figs_dir,'dir'); mkdir(figs_dir); end

% linear axes whose ticks include a fraction: the same number of decimals on every
% tick label (axes with hand-set labels are left alone)
for ax = findobj(fig, 'Type', 'axes')'
    for d = 'XY'
        if ~strcmp(ax.([d 'Scale']), 'linear') || ~strcmp(ax.([d 'TickLabelMode']), 'auto'), continue; end
        tk = ax.([d 'Tick']); if isempty(tk) || all(abs(tk - round(tk)) < 1e-9), continue; end
        nd = 1; if any(abs(tk*10 - round(tk*10)) > 1e-9), nd = 2; end
        ax.([d 'TickLabel']) = arrayfun(@(v) sprintf(['%.' num2str(nd) 'f'], v), tk, 'UniformOutput', false);
    end
end
drawnow;
align_panel_letters(fig);   % letters in one column share an x, in one row a y
fig.PaperPositionMode = 'auto';
fig.PaperUnits = 'centimeters';
fig.PaperSize = fig.Position(3:4);
dpi = min(figp.dpi, floor(3990 / max(fig.Position(3:4)) * 2.54 / 10) * 10);
print(fig, fullfile(figs_dir,[name '.png']), '-dpng', ['-r' num2str(dpi)]);
print(fig, fullfile(figs_dir,[name '.pdf']), '-dpdf', '-painters');
close(fig);
fprintf('  -> figs/%s.{png,pdf}\n', name);
end
