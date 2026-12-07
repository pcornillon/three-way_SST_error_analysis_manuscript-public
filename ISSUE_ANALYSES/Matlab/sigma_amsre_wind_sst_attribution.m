function R = sigma_amsre_wind_sst_attribution(varargin)
%SIGMA_AMSRE_WIND_SST_ATTRIBUTION  Split the equator-to-pole rise of sigma_AMSR-E into wind and SST parts.
%
%   R = SIGMA_AMSRE_WIND_SST_ATTRIBUTION() uses the headline set (cascade_stage == 8) of
%   matchup_source('pcmask1c'):
%     1. mean AMSR-E wind and mean buoy SST in an equatorial and a high-latitude region;
%     2. the actual change: sigma_AMSR-E solved on all matchups of each region (three-way);
%     3. the grid of Figure fig:sst_wind a (2 degC buoy SST x 2 m/s AMSR-E wind, N >= 200, the bins of
%        PLOT_SIGMA_AMSRE_VS_SST_BY_WIND), interpolated linearly between bin centres at the regional means:
%          wind part = sigma(Wp, T) - sigma(We, T), averaged over T = Te and T = Tp
%          SST part  = sigma(W, Tp) - sigma(W, Te), averaged over W = We and W = Wp
%        (e = equatorial, p = polar). The two averaged parts sum exactly to the grid's own
%        sigma(Wp,Tp) - sigma(We,Te).
%   Regions: 'Pairs', rows of [equatorial |lat| limits; polar |lat| limits]. Default: |lat| < 10 vs
%   |lat| >= 50, and the manuscript's 15S-25N vs |lat| >= 40.
%   Printed only; LOG.md P1198 (Task #82).

    p = inputParser;
    p.addParameter('SSTEdges', -1:2:31);
    p.addParameter('WindEdges', 0:2:16);
    p.addParameter('MinN', 200);
    p.parse(varargin{:});  o = p.Results;

    G = matchup_source('pcmask1c');
    cols = {'cascade_stage', 'l2eqa_lat', 'L2eqa_AMSR_E_SST', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_amsre_wind_speed'};
    D = [];
    for y = 2002:2011
        T = parquetread(fullfile(G.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        D = [D; T(T.cascade_stage == 8, :)];   %#ok<AGROW>
    end
    A = double(D.L2eqa_AMSR_E_SST);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    W = double(D.l2eqa_amsre_wind_speed);  lat = double(D.l2eqa_lat);

    % the grid
    se = o.SSTEdges;  we = o.WindEdges;  sc = 0.5 * (se(1:end-1) + se(2:end));  wc = 0.5 * (we(1:end-1) + we(2:end));
    sig = nan(numel(sc), numel(wc));
    for a = 1:numel(sc)
        for k = 1:numel(wc)
            j = B >= se(a) & B < se(a+1) & W >= we(k) & W < we(k+1);
            if nnz(j) >= o.MinN, sig(a, k) = tw(A(j), M(j), B(j)); end
        end
    end
    F = griddedInterpolant({sc, wc}, sig, 'linear', 'none');

    % regions: {name, equatorial mask, polar mask}
    regs = { '|lat| < 10 vs |lat| >= 50',  abs(lat) < 10,              abs(lat) >= 50; ...
             '15S-25N vs |lat| >= 40',     lat >= -15 & lat < 25,      abs(lat) >= 40 };
    R = struct([]);
    for r = 1:size(regs, 1)
        e = regs{r, 2} & isfinite(W);  q = regs{r, 3} & isfinite(W);
        We = mean(W(e));  Wp = mean(W(q));  Te = mean(B(e));  Tp = mean(B(q));
        sE = tw(A(e), M(e), B(e));  sP = tw(A(q), M(q), B(q));
        g = @(t, w) F(t, w);
        windPart = 0.5 * ((g(Te, Wp) - g(Te, We)) + (g(Tp, Wp) - g(Tp, We)));
        sstPart  = 0.5 * ((g(Tp, We) - g(Te, We)) + (g(Tp, Wp) - g(Te, Wp)));
        gridChange = g(Tp, Wp) - g(Te, We);
        fprintf('\n=== %s ===\n', regs{r, 1});
        fprintf('N: equatorial %d, polar %d\n', nnz(e), nnz(q));
        fprintf('mean AMSR-E wind: equatorial %.2f, polar %.2f m/s\n', We, Wp);
        fprintf('mean buoy SST:    equatorial %.2f, polar %.2f degC\n', Te, Tp);
        fprintf('actual sigma_AMSR-E (solved per region): equatorial %.3f, polar %.3f, change %+.3f K\n', sE, sP, sP - sE);
        fprintf('grid at the means: sigma(Te,We) %.3f, sigma(Tp,Wp) %.3f, change %+.3f K\n', g(Te, We), g(Tp, Wp), gridChange);
        fprintf('  corners: sigma(Te,Wp) %.3f, sigma(Tp,We) %.3f\n', g(Te, Wp), g(Tp, We));
        fprintf('wind part %+.3f K, SST part %+.3f K, sum %+.3f K\n', windPart, sstPart, windPart + sstPart);
        fprintf('fractions of the summed parts: wind %.0f %%, SST %.0f %%\n', 100 * windPart / gridChange, 100 * sstPart / gridChange);
        fprintf('summed parts / actual change: %.2f\n', gridChange / (sP - sE));
        R(r).name = regs{r, 1};  R(r).We = We;  R(r).Wp = Wp;  R(r).Te = Te;  R(r).Tp = Tp;
        R(r).sigmaEq = sE;  R(r).sigmaPole = sP;  R(r).windPart = windPart;  R(r).sstPart = sstPart;
    end
end

function s = tw(A, M, B)
    s = sqrt(max(0.5 * (var(A - M) + var(A - B) - var(M - B)), 0));
end
