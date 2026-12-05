function figp = fig_parameters()
% FIG_PARAMETERS  Shared figure sizing/styling constants for the paper figures.
%   figp = fig_parameters() returns a struct used by every figure script so
%   that all figures share one size and typography. Each figure is built at
%   the size it is printed at, one column (8.9 cm) or two columns (17.8 cm)
%   wide, and exported as one file (see export_panel).
%
%   Usage (units in centimetres, positions from the top-left corner):
%       figp = fig_parameters();
%       fig = new_figure(figp.twocolumn, 5.6);
%       ax = place_axes(fig, [1.2 0.5 4.4 4.0]);
%       ... plot ...
%       format_axes(ax);
%       panel_label(fig, 0.1, 0.05, '(a)');
%       export_panel(fig, 'fig4');

% Widths in centimetres
figp.twocolumn = 17.8;
figp.onecolumn = 8.9;

% Typography
figp.fontname       = 'Helvetica';
figp.fontsize       = 7;           % tick labels / annotations [pt]
figp.fontsize_axis  = 8;           % axis labels [pt]
figp.fontsize_label = 10;          % panel letters [pt]

% Lines
figp.axeslinewidth = 0.5;

% Backgrounds
figp.axescolor   = ones(1,3)*0.97;
figp.figurecolor = 'w';

% Export
figp.dpi = 600;

% The 11 basic color categories, in the order used throughout the data
% files, with the color used to draw each category's region and symbols.
figp.categories = {'red','green','yellow','blue','brown','purple','pink','orange','white','black','gray'};
figp.category_label = {'Red','Green','Yellow','Blue','Brown','Purple','Pink','Orange','White','Black','Gray'};
figp.col.category = [ ...
    204  30  40;    % red
     40 150  60;    % green
    235 190   0;    % yellow
     30  90 200;    % blue
    135  80  30;    % brown
    125  50 160;    % purple
    240 120 170;    % pink
    245 130  30;    % orange
    255 255 255;    % white (drawn with a gray outline)
     40  40  40;    % black
    130 130 130]/255;  % gray

figp.col.test  = [0.95 0.20 0.20];     % the test color marker
figp.col.gray  = [0.45 0.45 0.45];

% Data-series palette: the Okabe-Ito colorblind-safe set (Okabe & Ito, 2008;
% Wong, 2011, Nat. Methods 8, 441), used for observers and conditions so
% that series differ in lightness as well as hue.
oi = [0 114 178; 213 94 0; 0 158 115; 204 121 167; 230 159 0; 86 180 233]/255;
% Observed data are blue and the null model gray; further series are orange, green and
% purple, in that order. Bars take the tint of the color, lines and markers the full color.
figp.col.series = oi([1 5 3 4], :);                   % blue, orange, green, purple
figp.col.tint = 0.45 + 0.55*figp.col.series;          % the same, for bars
figp.col.null = [0.78 0.78 0.78];                     % the null model (bars)
figp.col.accent = figp.col.series(1, :);              % the data color (lines, markers)
figp.col.observer = figp.col.series([1 2 3], :);      % O5, O10, O7 (Experiments 2 and 3): blue, orange, green
figp.col.exp1a = figp.col.series(1, :);               % Experiment 1a observers: blue
figp.col.exp1b = figp.col.series(2, :);               % Experiment 1b observers: orange
figp.col.cond = figp.col.tint([2 3 1 4], :);          % counting aloud, no task, memory, own name (bars)
figp.markeredge = 0.4;                                % thin black edge on filled markers [pt]
end
