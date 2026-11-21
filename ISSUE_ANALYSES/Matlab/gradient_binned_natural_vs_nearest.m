function R = gradient_binned_natural_vs_nearest(years, nBins, outMat)
% GRADIENT_BINNED_NATURAL_VS_NEAREST  Natural- vs nearest-neighbour AMSR-E three-way
%   sigmas in bins of local SST gradient magnitude, on the proximity-masked headline.
%
%   R = GRADIENT_BINNED_NATURAL_VS_NEAREST() pools 2002:2011 in 5 quantile bins.
%
%   Question: is the higher sigma_A of nearest-neighbour AMSR-E caused by the
%   spatial mismatch between the native AMSR-E pixel and the L2eqa cell where
%   convolved MODIS is evaluated, or by natural-neighbour interpolation averaging
%   AMSR-E errors?  The mismatch contribution scales with |grad T| x offset; the
%   averaging contribution does not depend on the gradient (interpolation of a
%   linear field is exact).  So a nearest-minus-natural difference that grows with
%   |grad T| points to mismatch, a flat one to averaging.
%
%   Rows: PCC-matchups_natural_pcmask (MATCHUP_SOURCE('pcmask'), D66 period),
%   cascade stages 1-4 and cool-skin as in LONFIX_NATURAL_VS_NEAREST_SIGMA.
%   AMSR-E two ways, on the common rows (mask passed AND both values finite):
%     natural -- L2eqa_AMSR_E_SST from the pcmask file (the headline field)
%     nearest -- l2eqa_amsre_sst from matchups_v2, row-aligned (checked)
%   Gradient: |grad T| of the L2eqa MODIS 3x3 neighbourhood (all nine valid after
%   stage 2), centred differences over 2 x 10 km, in degC per km.  The tables
%   carry no AMSR-E gradient, so MODIS stands in for it.
%   Bins: quantiles of |grad T| on the pooled common rows.  Per bin: iterative-3sigma
%   clip on each arm's own A-M, and unclipped; pooled and per year.
%
%   Used by: ISSUE_ANALYSES/nearest_natural_gradient/.
%   See also LONFIX_NATURAL_VS_NEAREST_SIGMA, MATCHUP_SOURCE, THREE_WAY_SIGMA.

    if nargin < 1 || isempty(years), years = 2002:2011; end
    if nargin < 2 || isempty(nBins), nBins = 5; end
    S = matchup_source('pcmask');
    if nargin < 3 || isempty(outMat)
        outMat = fullfile(S.matDir, 'gradient_binned_natural_vs_nearest.mat');
    end
    v2Dir = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2');

    cols = {'buoy_time_unix','buoy_sst','buoy_platform_type','l2eqa_row','l2eqa_col', ...
            'l2eqa_modis_3x3','l2eqa_conv_modis_sst','l2eqa_amsre_wind_speed', ...
            'l2eqa_local_hour','year','month','L2eqa_AMSR_E_SST'};
    ny = numel(years);
    [An,Ar,M,B,G,Y] = deal(cell(ny,1));

    for i = 1:ny
        yr = years(i);
        L = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', yr)), ...
                        'SelectedVariableNames', cols);
        V = parquetread(fullfile(v2Dir, sprintf('matchups_%d.parquet', yr)), ...
                        'SelectedVariableNames', {'buoy_time_unix','l2eqa_row','l2eqa_col','l2eqa_amsre_sst'});
        if height(L) ~= height(V) || ~isequaln(double(L.buoy_time_unix), double(V.buoy_time_unix)) ...
                || ~isequaln(double(L.l2eqa_row), double(V.l2eqa_row)) ...
                || ~isequaln(double(L.l2eqa_col), double(V.l2eqa_col))
            error('gradcmp:align', '%d: pcmask and v2 rows are not aligned.', yr);
        end
        ym = double(L.year)*12 + double(L.month);
        inP = ym >= S.period(1)*12 + S.period(2) & ym <= S.period(3)*12 + S.period(4);
        T3 = L.l2eqa_modis_3x3;
        v3 = cellfun(@(x) ~any(isnan(x)), T3);
        g  = nan(height(L),1);
        g(v3) = cellfun(@grad3x3, T3(v3));
        L.l2eqa_modis_3x3 = [];

        aNat = double(L.L2eqa_AMSR_E_SST);  aNear = double(V.l2eqa_amsre_sst);
        b  = double(L.buoy_sst);  Mraw = double(L.l2eqa_conv_modis_sst);
        WS = double(L.l2eqa_amsre_wind_speed);  hr = double(L.l2eqa_local_hour);
        k = inP & ismember(L.buoy_platform_type, [2 3]) & v3 & ~isnan(b) & ~isnan(Mraw) & ~isnan(WS) ...
            & ~((hr >= 10 & hr <= 16) & (WS < 6)) & ~isnan(aNat) & ~isnan(aNear);
        Mcs = Mraw - (-0.14 - 0.30 .* exp(-WS ./ 3.7));      % cool-skin (Donlon 2002)
        fprintf('%d: common rows %d\n', yr, sum(k));

        An{i}=aNat(k); Ar{i}=aNear(k); M{i}=Mcs(k); B{i}=b(k); G{i}=g(k); Y{i}=repmat(yr,sum(k),1);
        clear L V
    end

    cat1 = @(c) vertcat(c{:});
    An=cat1(An); Ar=cat1(Ar); M=cat1(M); B=cat1(B); G=cat1(G); Y=cat1(Y);
    edges = [0, quantile(G, (1:nBins-1)/nBins), Inf];
    bin = discretize(G, edges);

    R = struct('years',years,'edges',edges,'source',S.dataDir,'period',S.period);
    fprintf('\n=== POOLED, all common rows ===\n');
    R.all = pairrow('all', An, Ar, M, B);
    fprintf('\n=== POOLED by |grad T| bin (degC/km) ===\n');
    for j = 1:nBins
        s = bin == j;
        R.bin(j) = pairrow(sprintf('%.4f-%.4f med %.4f', edges(j), edges(j+1), median(G(s))), ...
                           An(s), Ar(s), M(s), B(s));
        R.bin(j).medGrad = median(G(s));
    end
    fprintf('\n=== per year: dsigA (nearest - natural, clip 3), %% by bin ===\n');
    R.yearPct = nan(ny, nBins);
    for i = 1:ny
        for j = 1:nBins
            s = bin == j & Y == years(i);
            sn = three_way_sigma(An(s), M(s), B(s), 'Clip', 3);
            sr = three_way_sigma(Ar(s), M(s), B(s), 'Clip', 3);
            R.yearPct(i,j) = 100*(sr.A - sn.A)/sn.A;
        end
        fprintf('  %d %s\n', years(i), sprintf(' %+6.2f', R.yearPct(i,:)));
    end

    d = fileparts(outMat); if ~isfolder(d), mkdir(d); end
    save(outMat, '-struct', 'R');
    fprintf('\nSaved %s\n', outMat);
end

function g = grad3x3(x)
    T = reshape(double(x), 3, 3);
    g = hypot(T(3,2) - T(1,2), T(2,3) - T(2,1)) / 20;     % 10 km cells
end

function r = pairrow(label, An, Ar, M, B)
    sn = three_way_sigma(An, M, B, 'Clip', 3);  [sr, o] = three_way_sigma(Ar, M, B, 'Clip', 3);
    un = three_way_sigma(An, M, B);             ur = three_way_sigma(Ar, M, B);
    r = struct('label',label,'N',numel(An),'Nclip',o.N, ...
               'natA',sn.A,'nearA',sr.A,'natM',sn.M,'nearM',sr.M,'natB',sn.B,'nearB',sr.B, ...
               'unNatA',un.A,'unNearA',ur.A,'sdAnAr',std(Ar-An),'medGrad',NaN);
    fprintf(['  %-34s N %8d | clip3 sigA nat %.4f near %.4f (%+.2f%%)  sigM %.4f/%.4f  sigB %.4f/%.4f' ...
             ' | unclipped sigA %.4f/%.4f (%+.2f%%) | sd(near-nat) %.4f\n'], label, r.N, ...
            sn.A, sr.A, 100*(sr.A-sn.A)/sn.A, sn.M, sr.M, sn.B, sr.B, ...
            un.A, ur.A, 100*(ur.A-un.A)/un.A, r.sdAnAr);
end
