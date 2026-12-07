function S = plot_wind_night_insitu_vs_amsre(varargin)
%PLOT_WIND_NIGHT_INSITU_VS_AMSRE  Night-time sigma against buoy wind and against AMSR-E wind (Task #81).
%
%   S = PLOT_WIND_NIGHT_INSITU_VS_AMSRE('Compare','all') draws, for night-time (is_day == 0) matchups of
%   the headline set (cascade_stage == 8) of matchup_source('pcmask1c'), the three-way sigma of AMSR-E,
%   MODIS and buoy in Figure 5's wind bins:
%     blue  -- binned by buoy_wind_speed, matchups with a buoy wind only (as PLOT_WIND_MATCHED_INSITU);
%     red   -- binned by l2eqa_amsre_wind_speed, on
%                'all'  every night-time headline matchup (Figure 5's night branch), or
%                'same' only the night-time matchups that have a buoy wind (a straight comparison).
%   Line style marks the instrument as in Figure 5: solid circles AMSR-E, dashed squares MODIS, dotted
%   triangles buoy. Bins drawn when N >= 'MinN' (500, as Figure 5); whole-orbit bootstrap error bars.
%
%   Output ISSUE_ANALYSES/insitu_wind/wind_night_insitu_vs_amsre_<Compare>.pdf.

    p = inputParser;
    p.addParameter('Compare', 'all', @(s) any(strcmpi(s, {'all', 'same'})));
    p.addParameter('WindEdges', [0 2 4 6 8 10 12 14 20]);
    p.addParameter('MinN', 500);
    p.addParameter('Bootstrap', 200);
    p.addParameter('OutDir', fullfile(fileparts(fileparts(mfilename('fullpath'))), 'insitu_wind'));
    p.parse(varargin{:});  o = p.Results;

    G = matchup_source('pcmask1c');
    cols = {'cascade_stage', 'is_day', 'L2eqa_AMSR_E_SST', 'conv_modis_sst_cs', 'buoy_sst', ...
            'orbit_number', 'l2eqa_amsre_wind_speed', 'buoy_wind_speed'};
    D = [];
    for y = 2002:2011
        T = parquetread(fullfile(G.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        D = [D; T(T.cascade_stage == 8 & ~T.is_day, :)];   %#ok<AGROW>
    end
    A = double(D.L2eqa_AMSR_E_SST);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    Wb = double(D.buoy_wind_speed);  Wa = double(D.l2eqa_amsre_wind_speed);  orb = double(D.orbit_number);
    has = Wb >= 0;
    sel = true(size(has));  if strcmpi(o.Compare, 'same'), sel = has; end
    fprintf('night-time headline matchups: %d; with buoy wind %d; AMSR-E curve uses %d (%s)\n', ...
        height(D), nnz(has), nnz(sel & isfinite(Wa)), o.Compare);

    rng(42);
    [S.buoy.sigma, S.buoy.err, S.buoy.n]   = binned(Wb, has, A, M, B, orb, o, 'buoy wind');
    [S.amsre.sigma, S.amsre.err, S.amsre.n] = binned(Wa, sel & isfinite(Wa), A, M, B, orb, o, ...
        sprintf('AMSR-E wind (%s)', o.Compare));

    e = o.WindEdges;  ctr = 0.5 * (e(1:end-1) + e(2:end));
    fh = figure('Color', 'w', 'Position', [80 80 860 480], 'Visible', 'off');
    ax = axes(fh);  hold(ax, 'on');
    cB = [0.00 0.45 0.74];  cA = [0.80 0.10 0.10];
    st = {'-o', '--s', ':^'};  hollow = [false true false];
    names = {'AMSR-E', 'MODIS', 'buoy'};
    if strcmpi(o.Compare, 'all')
        aLab = sprintf('AMSR-E wind, all night matchups (N = %s)', num2str(nnz(sel & isfinite(Wa))));
    else
        aLab = sprintf('AMSR-E wind, same matchups (N = %s)', num2str(nnz(sel & isfinite(Wa))));
    end
    bLab = sprintf('buoy wind (N = %s)', num2str(nnz(has)));
    h = gobjects(1, 6);  lab = cell(1, 6);
    for i = 1:3
        for k = 1:2
            if k == 1, c = cB;  Q = S.buoy;  w = bLab;  dx = -0.12;
            else,      c = cA;  Q = S.amsre; w = aLab;  dx = 0.12;
            end
            mf = c;  if hollow(i), mf = 'w'; end
            h(2*i-2+k) = errorbar(ax, ctr + dx, Q.sigma(:, i), Q.err(:, i), st{i}, 'Color', c, ...
                'MarkerFaceColor', mf, 'LineWidth', 1.6, 'MarkerSize', 4, 'CapSize', 4);
            lab{2*i-2+k} = sprintf('%s; %s', names{i}, w);
        end
    end
    grid(ax, 'on');  box(ax, 'on');  set(ax, 'FontSize', 10, 'GridAlpha', 0.15);
    xlabel(ax, 'wind speed  [m s^{-1}]', 'FontSize', 11);
    ylabel(ax, 'σ̂  [K]', 'FontSize', 11);
    xlim(ax, [e(1) - 0.5, e(end) + 0.5]);
    title(ax, sprintf('night-time (descending) headline matchups; bins with N ≥ %d', o.MinN), ...
        'FontWeight', 'normal', 'FontSize', 10);
    legend(ax, h, lab, 'Location', 'eastoutside', 'FontSize', 9, 'Box', 'off');
    if ~isfolder(o.OutDir), mkdir(o.OutDir); end
    S.file = fullfile(o.OutDir, sprintf('wind_night_insitu_vs_amsre_%s.pdf', lower(o.Compare)));
    exportgraphics(fh, S.file, 'ContentType', 'vector');  fprintf('wrote %s\n', S.file);
end

function [sig, err, cnt] = binned(W, use, A, M, B, orb, o, what)
% sig, err: bins x 3 (AMSR-E, MODIS, buoy); cnt: bins x 1.
    e = o.WindEdges;  nb = numel(e) - 1;
    sig = nan(nb, 3);  err = nan(nb, 3);  cnt = zeros(nb, 1);
    fprintf('\n=== night, binned by %s; N >= %d ===\n   bin        N | AMSR-E  MODIS   buoy\n', what, o.MinN);
    for b = 1:nb
        j = use & W >= e(b) & W < e(b+1);
        cnt(b) = nnz(j);
        if cnt(b) >= o.MinN
            sig(b, :) = [tw(A(j), M(j), B(j)), tw(M(j), A(j), B(j)), tw(B(j), A(j), M(j))];
            if o.Bootstrap > 0
                sdc = cluster_bootstrap_sigma(A(j), M(j), B(j), orb(j), o.Bootstrap);
                err(b, :) = sdc(1:3);
            end
        end
        fprintf('%4g-%-4g %8d | %.3f  %.3f  %.3f\n', e(b), e(b+1), cnt(b), sig(b, :));
    end
end

function s = tw(A, M, B)
    s = sqrt(max(0.5 * (var(A - M) + var(A - B) - var(M - B)), 0));
end
