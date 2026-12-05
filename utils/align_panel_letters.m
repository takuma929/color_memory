function align_panel_letters(fig, varargin)
% ALIGN_PANEL_LETTERS  Line up the panel letters of a figure in columns and rows.
%   align_panel_letters(fig) moves the letters written by panel_letter so
%   that letters in the same column share one x (the left-most of them) and
%   letters in the same row share one y (the highest of them). A column is a
%   run of letters whose x positions are within 'ColumnGap' cm (default 1.5)
%   of their neighbor, a row likewise with 'RowGap' (default 1.0). Because the
%   letters only move left or up, every panel still lies to the right of and
%   below its letter. export_panel calls this before saving, so every figure
%   gets it.
p = inputParser; p.addParameter('ColumnGap', 1.5); p.addParameter('RowGap', 1.0); p.parse(varargin{:}); o = p.Results;
canvas = findobj(fig, 'Tag', 'label_canvas');
if isempty(canvas), return; end
t = findobj(canvas, 'Type', 'text', 'Tag', 'panel_letter');   % the letters only, not other text on the canvas
if numel(t) < 2, return; end
x = arrayfun(@(h) h.Position(1), t); y = arrayfun(@(h) h.Position(2), t);   % canvas cm; y grows downward
x = snap(x, o.ColumnGap); y = snap(y, o.RowGap);
for i = 1:numel(t), t(i).Position(1:2) = [x(i) y(i)]; end
end

function v = snap(v, gap)
% Values closer than gap to their sorted neighbor form a cluster; each cluster is set to its minimum.
[s, order] = sort(v); cl = cumsum([1; diff(s(:)) > gap]);
for c = unique(cl)', s(cl == c) = min(s(cl == c)); end
v(order) = s;
end
