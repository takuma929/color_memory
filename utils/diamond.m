function [x, y] = diamond(j, g, s)
% DIAMOND  Vertices of the tile of a lattice point (j, g) in the j-g plane.
%   [x, y] = diamond(j, g) returns the four vertices of the diamond-shaped
%   tile centerd at (j, g) that tessellates the OSA lattice of one lightness
%   level, in which neighbouring chips are at (j +- 2, g) and (j, g +- 2)
%   and the points of the lattice form a checkerboard. s (default 1) scales
%   the tile about its center.
if nargin < 3, s = 1; end
x = j + s*[1 0 -1 0];
y = g + s*[0 1 0 -1];
end
