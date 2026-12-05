function shp = category_outline(chips, cat, ci, L)
% CATEGORY_OUTLINE  Region of a category in the j-g plane as a polyshape.
%   shp = category_outline(chips, cat, ci, L) unites the tiles (diamond.m)
%   of the chips of category index ci (from category_map) at lightness
%   level L. With L = [] the tiles of every level are united (the region of
%   the category projected on the j-g plane). Returns an empty polyshape if
%   the category has no chip there.
if isempty(L)
    idx = find(cat == ci);
else
    idx = find(cat == ci & chips.ljg(:,1) == L);
end
shp = polyshape();
if isempty(idx), return; end
X = zeros(numel(idx), 4); Y = X;
for i = 1:numel(idx)
    [X(i,:), Y(i,:)] = diamond(chips.ljg(idx(i),2), chips.ljg(idx(i),3), 1.001);
end
shp = polyshape(X(1,:), Y(1,:));
for i = 2:numel(idx)
    shp = union(shp, polyshape(X(i,:), Y(i,:)));
end
end
