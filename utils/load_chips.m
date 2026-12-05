function chips = load_chips()
% LOAD_CHIPS  The 424 chips of the OSA Uniform Color Scales (data/osa_chips.csv).
%   chips.n          424
%   chips.ljg        424 x 3 nominal lattice coordinates (L, j, g), integers
%   chips.ljg_meas   424 x 3 measured coordinates (MacAdam, 1978; the laboratory table)
%   chips.xyY        424 x 3 chromaticity and luminance factor under D65 (Y = 100 for white)
%   chips.rgb        424 x 3 sRGB rendering in [0, 1] (for drawing only)
%   chips.index      containers.Map from "L,j,g" to chip number
%   chips.L_levels   the 13 lightness levels, -7:5
T = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'osa_chips.csv'));
assert(all(T.chip' == 1:424));
chips.n = 424;
chips.ljg = [T.L_nominal T.j_nominal T.g_nominal];
chips.ljg_meas = [T.L T.j T.g];
chips.xyY = [T.x T.y T.Y];
chips.rgb = [T.R T.G T.B]/255;
% chips.index: "L,j,g" -> chip number, e.g. chips.index('-2,0,0') is the gray of the holder
chips.index = containers.Map(arrayfun(@(i) sprintf('%d,%d,%d', chips.ljg(i,:)), 1:size(chips.ljg,1), 'UniformOutput', false), num2cell((1:424)'));
chips.L_levels = -7:5;
end
