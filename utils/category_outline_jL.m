function shp = category_outline_jL(chips, cat, ci)
% CATEGORY_OUTLINE_JL  Region of a category in the j-L plane as a polyshape.
%   shp = category_outline_jL(chips, cat, ci) unites the tiles of the chips
%   of category index ci (from category_map), projected over g. A tile is
%   a diamond with half-widths 1 in j and 1 in L, enlarged by 0.1% so that
%   the union has no hairline gaps. Returns an empty polyshape if the
%   category has no chip.
idx = find(cat == ci);
shp = polyshape();
if isempty(idx), return; end
pts = unique(chips.ljg(idx, [2 1]), 'rows');
shp = polyshape(pts(1,1) + [1 0 -1 0]*1.001, pts(1,2) + [0 1 0 -1]*1.001);
for i = 2:size(pts,1)
    shp = union(shp, polyshape(pts(i,1) + [1 0 -1 0]*1.001, pts(i,2) + [0 1 0 -1]*1.001));
end
end
