function R = cloud_fraction_cuts(gen, cuts)
% CLOUD_FRACTION_CUTS  Headline three-way sigmas with an added cut on the invalid 1 km fraction.
%
%   R = CLOUD_FRACTION_CUTS(GEN, CUTS) loads the per-matchup rows written by
%   CLOUD_FRACTION_3X3 (GEN default 'pcmask') and, for each cut x in CUTS (default
%   [Inf 0.9 0.7 0.5]), keeps
%     'with3x3'  the headline screen (all nine 3x3 cells valid) AND f1km <= x
%     'f1kmonly' f1km <= x alone, the 3x3 screen dropped
%   then applies the iterative 3-sigma clip of A-M to the pooled rows, as the headline
%   cascade does, and solves the three-way sigmas. x = Inf with 'with3x3' is the headline.
%
%   Also: the observed sd(A-M), sd(A-B), sd(M-B) by f1km bin in the all-valid rows (clip
%   within each bin), which need no three-way partition, overall and by latitude zone.
%   Saves R to <three-way-analysis>/<GEN>/cloud_fraction_cuts.mat.
%   Used by: ISSUE_ANALYSES/cloud_fraction_1km/ (Peter, LOG P683).

    if nargin < 1 || isempty(gen), gen = 'pcmask'; end
    if nargin < 2 || isempty(cuts), cuts = [Inf 0.9 0.7 0.5]; end
    out = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis', gen);
    L = load(fullfile(out, 'cloud_fraction_3x3_rows.mat'));  C = L.rows;  clear L

    % fraction of the all-valid rows' area by zone, to show what a cut does to the sample
    zones = [-70 -40; -40 -20; -20 20; 20 40; 40 80];
    rows = {};
    for scr = {'with3x3', 'f1kmonly'}
        for x = cuts
            k = C.f1km <= x;
            if strcmp(scr{1}, 'with3x3'), k = k & C.nnan == 0; end
            if strcmp(scr{1}, 'f1kmonly') && isinf(x), continue, end
            idx = find(k);  keep = iterative_clip(C.A(idx) - C.M(idx), 3);  idx = idx(keep);
            g = three_way_sigma(C.A(idx), C.M(idx), C.B(idx));
            zf = arrayfun(@(z) mean(C.lat(idx) >= zones(z, 1) & C.lat(idx) < zones(z, 2)), 1:size(zones, 1));
            rows(end + 1, :) = {scr{1}, x, numel(idx), g.A, g.M, g.B, round(100 * zf, 1)}; %#ok<AGROW>
        end
    end
    R.cuts = cell2table(rows, 'VariableNames', {'screen', 'f1km_max', 'N', 'sigA', 'sigM', 'sigB', 'pct_by_zone'});

    % observed pairwise sd by f1km bin, all-valid rows
    e = [0 0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0001];  nb = numel(e) - 1;
    Z = C(C.nnan == 0, :);  fb = discretize(Z.f1km, e);
    sel = {true(height(Z), 1)};  names = {'all'};
    for z = 1:size(zones, 1)
        sel{end + 1} = Z.lat >= zones(z, 1) & Z.lat < zones(z, 2);  names{end + 1} = sprintf('%d..%d', zones(z, :)); %#ok<AGROW>
    end
    R.sd = struct();
    for s = 1:numel(sel)
        T = nan(nb, 4);
        for j = 1:nb
            k = find(sel{s} & fb == j);
            if numel(k) < 2000, T(j, 1) = numel(k); continue, end
            k = k(iterative_clip(Z.A(k) - Z.M(k), 3));
            T(j, :) = [numel(k), std(Z.A(k) - Z.M(k)), std(Z.A(k) - Z.B(k)), std(Z.M(k) - Z.B(k))];
        end
        R.sd(s).stratum = names{s};
        R.sd(s).table = array2table([e(1:end-1)' e(2:end)' T], 'VariableNames', {'f_lo', 'f_hi', 'N', 'sdAM', 'sdAB', 'sdMB'});
    end
    R.zones = zones;  R.gen = gen;
    save(fullfile(out, 'cloud_fraction_cuts.mat'), 'R');

    fprintf('\nHeadline cascade with a cut on f1km (pooled 3-sigma clip of A-M):\n');  disp(R.cuts)
    fprintf('pct_by_zone columns: %s\n', strjoin(names(2:end), ', '));
    for s = 1:numel(R.sd)
        fprintf('\nObserved sd by f1km, all-valid rows, %s:\n', R.sd(s).stratum);  disp(R.sd(s).table)
    end
end
