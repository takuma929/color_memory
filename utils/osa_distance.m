function d = osa_distance(a, b)
% OSA_DISTANCE  Color difference in the OSA uniform color space.
%   d = osa_distance(a, b) returns sqrt(2 dL^2 + dj^2 + dg^2) between the
%   rows of a and b (n x 3 or 1 x 3 arrays of (L, j, g)), the Euclidean
%   distance of the OSA-UCS space in which the 12 nearest neighbours of a
%   lattice point are at distance 2 (MacAdam, 1974).
if size(a,1) == 1 && size(b,1) > 1, a = repmat(a, size(b,1), 1); end
if size(b,1) == 1 && size(a,1) > 1, b = repmat(b, size(a,1), 1); end
dd = a - b;
d = sqrt(2*dd(:,1).^2 + dd(:,2).^2 + dd(:,3).^2);
end
