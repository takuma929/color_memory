function chips = candidate_set(D, t, k)
% CANDIDATE_SET  The chips remaining at stage k of trial t of the cascade data.
%   chips = candidate_set(D, t, k) returns the chip numbers that the
%   observer had retained at stage k (1 = after the first pass through the
%   424 chips, 4 = the final choice) in trial t (a row of D.trials). The
%   final chip belongs to every stage. In the data file, a chip's stage is
%   the last stage at which it was retained.
rows = D.trials.rows{t};
chips = D.sel.chip(rows(D.sel.stage(rows) >= k | D.sel.final(rows) == 1));
end
