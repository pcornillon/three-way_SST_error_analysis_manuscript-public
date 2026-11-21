function R = mask_sigma_significance(varargin)
% MASK_SIGMA_SIGNIFICANCE  Does the AMSR-E proximity mask change the three-way sigma? (Task #48)
%
%   R = MASK_SIGMA_SIGNIFICANCE() compares the headline iterative-3sigma triplet on the
%   unmasked natural-neighbour matchups (generation 'lonfix', (b)) with the triplet on the
%   proximity-masked matchups ('pcmask', (c)), both read from their filtered tables
%   (FILTER_MATCHUPS, D66 period). Three uncertainty estimates for the change b -> c:
%
%     1. manuscript   Sec 6.5 as written: each post-clip table resampled with replacement
%                     to its own size, B replicates, 95% percentile interval. The two
%                     tables are bootstrapped independently, and the change is judged by
%                     z = delta / sqrt(sd_b^2 + sd_c^2). This ignores that ~70% of the
%                     rows are shared, so it overstates the noise in delta (conservative).
%     2. paired iid   one resample of the union of the two post-clip tables per replicate;
%                     sigma_b from the drawn rows that are in (b), sigma_c from those in
%                     (c). Shared rows are drawn once for both, so the sampling noise
%                     common to both cancels in delta.
%     3. paired orbit as 2, resampling whole orbits (cluster bootstrap; matchups in one
%                     orbit share a scene), as in SIGMA_RATIO_BOOTSTRAP.
%
%   It also reports (b) restricted to the rows (c) keeps, without re-clipping, which
%   splits delta into "rows removed" and "clip re-converged".
%
%   Rows are matched on (orbit_number, l2eqa_row, l2eqa_col, buoy_time_unix, buoy_sst);
%   the masked files are the lonfix rows with AMSR-E set to NaN where masked, so a row
%   kept in (c) has the same values as in (b) (MODIS_L2 D25, D28) -- checked below.
%
%   Options: 'NBoot' (1000, as Sec 6.5), 'Seed' (20261019).
%   Saves R to the pcmask .mat folder as mask_sigma_significance.mat.

    p = inputParser;
    p.addParameter('NBoot', 1000, @(x) isscalar(x) && x > 0);
    p.addParameter('Seed', 20261019, @isscalar);
    p.parse(varargin{:});  o = p.Results;

    cols = {'orbit_number', 'l2eqa_row', 'l2eqa_col', 'buoy_time_unix', 'buoy_sst', ...
            'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'is_day'};
    Gb = matchup_source('lonfix');  Gc = matchup_source('pcmask');
    Tb = read_matchup_table(Gb.derived('filtered'), cols);
    Tc = read_matchup_table(Gc.derived('filtered'), cols);
    kb = keyof(Tb);  kc = keyof(Tc);
    [inB, locB] = ismember(kc, kb, 'rows');
    fprintf('(b) N %d, (c) N %d; (c) rows found in (b) %d, not found %d\n', ...
            height(Tb), height(Tc), nnz(inB), nnz(~inB));
    sameA = isequal(double(Tc.l2eqa_amsre_sst(inB)), double(Tb.l2eqa_amsre_sst(locB(inB))));
    fprintf('AMSR-E identical on shared rows: %d\n', sameA);

    % union index: (b) rows first, then (c) rows absent from (b)
    nb = height(Tb);  extra = find(~inB);  nu = nb + numel(extra);
    uB = [true(nb, 1); false(numel(extra), 1)];
    uC = false(nu, 1);  uC(locB(inB)) = true;  uC(nb + (1:numel(extra))) = true;
    cOfU = zeros(nu, 1);  cOfU(locB(inB)) = find(inB);  cOfU(nb + (1:numel(extra))) = extra;
    [Ab, Mb, Bb] = abm(Tb);  [Ac, Mc, Bc] = abm(Tc);
    AU = [Ab; Ac(extra)];  MU = [Mb; Mc(extra)];  BU = [Bb; Bc(extra)];
    orbU = [double(Tb.orbit_number); double(Tc.orbit_number(extra))];
    dayU = [logical(Tb.is_day); logical(Tc.is_day(extra))];

    R.sb = tw(Ab, Mb, Bb);  R.sc = tw(Ac, Mc, Bc);  R.delta = R.sc - R.sb;
    R.Nb = nb;  R.Nc = height(Tc);  R.Nshared = nnz(inB);
    R.sbOnC = tw(AU(uB & uC), MU(uB & uC), BU(uB & uC));
    for br = ["day", "night"]
        w = dayU == (br == "day");
        R.(br).sb = tw(AU(uB & w), MU(uB & w), BU(uB & w));
        R.(br).sc = tw(AU(uC & w), MU(uC & w), BU(uC & w));
        R.(br).Nb = nnz(uB & w);  R.(br).Nc = nnz(uC & w);
    end

    rng(o.Seed);  B = o.NBoot;
    bsB = nan(B, 3);  bsC = nan(B, 3);  pI = nan(B, 3);  pO = nan(B, 3);
    [uo, ~, io] = unique(orbU);  no = numel(uo);
    byOrb = accumarray(io, (1:nu)', [], @(v) {v});
    t = tic;
    for b = 1:B
        i = randi(nb, nb, 1);                bsB(b, :) = tw(Ab(i), Mb(i), Bb(i));
        i = randi(R.Nc, R.Nc, 1);            bsC(b, :) = tw(Ac(i), Mc(i), Bc(i));
        i = randi(nu, nu, 1);
        pI(b, :) = tw(AU(i(uC(i))), MU(i(uC(i))), BU(i(uC(i)))) - tw(AU(i(uB(i))), MU(i(uB(i))), BU(i(uB(i))));
        i = vertcat(byOrb{randi(no, no, 1)});
        pO(b, :) = tw(AU(i(uC(i))), MU(i(uC(i))), BU(i(uC(i)))) - tw(AU(i(uB(i))), MU(i(uB(i))), BU(i(uB(i))));
        if mod(b, 100) == 0, fprintf('  %d/%d replicates, %.1f min\n', b, B, toc(t) / 60); end
    end
    R.ciB = prctile(bsB, [2.5 97.5]);  R.ciC = prctile(bsC, [2.5 97.5]);
    R.sdB = std(bsB);  R.sdC = std(bsC);
    R.zManuscript = R.delta ./ sqrt(R.sdB .^ 2 + R.sdC .^ 2);
    R.ciPairedIid = prctile(pI, [2.5 97.5]);  R.sdPairedIid = std(pI);
    R.ciPairedOrbit = prctile(pO, [2.5 97.5]);  R.sdPairedOrbit = std(pO);
    R.zPairedIid = R.delta ./ R.sdPairedIid;  R.zPairedOrbit = R.delta ./ R.sdPairedOrbit;
    R.nBoot = B;  R.seed = o.Seed;  R.nOrbits = no;

    nm = {'AMSR-E', 'MODIS', 'buoy'};
    fprintf('\n%-7s %8s %8s %9s | %-17s %-17s %7s | %-19s %7s | %-19s %7s | %8s\n', 'source', ...
            'sig b', 'sig c', 'c-b', 'CI b (Sec 6.5)', 'CI c (Sec 6.5)', 'z', 'paired iid CI', 'z', ...
            'paired orbit CI', 'z', 'b on c');
    for k = 1:3
        fprintf('%-7s %8.4f %8.4f %+9.4f | %.4f-%.4f   %.4f-%.4f   %7.1f | %+.4f..%+.4f %7.1f | %+.4f..%+.4f %7.1f | %8.4f\n', ...
            nm{k}, R.sb(k), R.sc(k), R.delta(k), R.ciB(:, k), R.ciC(:, k), R.zManuscript(k), ...
            R.ciPairedIid(:, k), R.zPairedIid(k), R.ciPairedOrbit(:, k), R.zPairedOrbit(k), R.sbOnC(k));
    end
    for br = ["day", "night"]
        fprintf('%-5s N b %d c %d | b %.4f %.4f %.4f | c %.4f %.4f %.4f\n', br, R.(br).Nb, R.(br).Nc, ...
                R.(br).sb, R.(br).sc);
    end
    out = fullfile(Gc.matDir, 'mask_sigma_significance.mat');
    if ~isfolder(Gc.matDir), mkdir(Gc.matDir); end
    save(out, 'R');  fprintf('saved %s\n', out);
end

function k = keyof(T)
    k = [double(T.orbit_number) double(T.l2eqa_row) double(T.l2eqa_col) ...
         double(T.buoy_time_unix) round(double(T.buoy_sst) * 1e4)];
end

function [A, M, B] = abm(T)
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
end

function s = tw(A, M, B)
    V = [var(A - M), var(A - B), var(M - B)];
    s = sqrt(0.5 * [V(1) + V(2) - V(3), V(1) + V(3) - V(2), V(2) + V(3) - V(1)]);
end
