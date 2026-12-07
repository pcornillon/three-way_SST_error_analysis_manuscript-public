function S = plot_wind_matched_insitu(varargin)
%PLOT_WIND_MATCHED_INSITU  Figure 5 (fig:wind_matched) with the buoy's own wind instead of AMSR-E's (Task #81).
%
%   S = PLOT_WIND_MATCHED_INSITU() reads the headline set (cascade_stage == 8) of the ten source files of
%   matchup_source('pcmask1c'), keeps the matchups with a buoy wind (buoy_wind_speed >= 0; missing is
%   stored as -1), and repeats PLOT_WIND_MATCHED_DAY_NIGHT on them with buoy_wind_speed on the abscissa:
%   three-way sigma of AMSR-E, MODIS and buoy, day (is_day) and night, in the same wind bins, daytime
%   from 'WindFloor', error bars from a whole-orbit bootstrap. A and M are L2eqa_AMSR_E_SST and
%   conv_modis_sst_cs, as in the headline solution.
%
%   The daytime floor is applied to the buoy wind. The cascade's diurnal-warming cut was made on AMSR-E
%   wind, so every daytime matchup already has AMSR-E wind >= 6 m/s; daytime matchups with buoy wind
%   below the floor are left out, as Figure 5 leaves out daytime below 6 m/s.
%
%   For comparison the same matchups are also binned by AMSR-E wind (printed, and in S.amsreWind), so a
%   difference from Figure 5 can be split into "different matchups" and "different wind".
%
%   Buoy winds are as stored: not adjusted to 10 m, so they are not on AMSR-E's 10 m-equivalent scale.
%
%   Options: 'WindFloor' 6, 'NightFloor' 0, 'WindEdges' [0 2 4 6 8 10 12 14 20], 'MinN' 500,
%   'Bootstrap' 200, 'Save' true, 'OutDir' <repo>/ISSUE_ANALYSES/insitu_wind.

    p = inputParser;
    p.addParameter('WindFloor', 6);
    p.addParameter('NightFloor', 0);
    p.addParameter('WindEdges', [0 2 4 6 8 10 12 14 20]);
    p.addParameter('MinN', 500);
    p.addParameter('Bootstrap', 200);
    p.addParameter('Save', true);
    p.addParameter('OutDir', fullfile(fileparts(fileparts(mfilename('fullpath'))), 'insitu_wind'));
    p.parse(varargin{:});  o = p.Results;

    G = matchup_source('pcmask1c');
    cols = {'cascade_stage', 'is_day', 'l2eqa_lat', 'L2eqa_AMSR_E_SST', 'conv_modis_sst_cs', 'buoy_sst', ...
            'orbit_number', 'l2eqa_amsre_wind_speed', 'buoy_wind_speed', 'buoy_platform_type'};
    D = [];
    for y = 2002:2011
        T = parquetread(fullfile(G.dataDir, sprintf('matchups_%d.parquet', y)), 'SelectedVariableNames', cols);
        D = [D; T(T.cascade_stage == 8, :)];   %#ok<AGROW>
    end
    A = double(D.L2eqa_AMSR_E_SST);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    Wb = double(D.buoy_wind_speed);  Wa = double(D.l2eqa_amsre_wind_speed);
    day = logical(D.is_day);  orb = double(D.orbit_number);
    has = Wb >= 0;
    fprintf('headline set: %d matchups; with buoy wind %d (%.2f %%): day %d, night %d\n', height(D), nnz(has), ...
        100 * mean(has), nnz(has & day), nnz(has & ~day));
    pt = string(D.buoy_platform_type);
    for t = unique(pt)'
        fprintf('  %-16s %7d of %7d with buoy wind\n', t, nnz(has & pt == t), nnz(pt == t));
    end
    fprintf('buoy wind on those rows: median %.1f, 99th pct %.1f, max %.1f m/s; > %g m/s: %d (outside the bins)\n', ...
        median(Wb(has)), prctile(Wb(has), 99), max(Wb(has)), o.WindEdges(end), nnz(Wb > o.WindEdges(end)));
    fprintf('buoy - AMSR-E wind on those rows: mean %+.2f, sd %.2f m/s; day %+.2f, night %+.2f\n', ...
        mean(Wb(has) - Wa(has), 'omitnan'), std(Wb(has) - Wa(has), 'omitnan'), ...
        mean(Wb(has & day) - Wa(has & day), 'omitnan'), mean(Wb(has & ~day) - Wa(has & ~day), 'omitnan'));

    rng(42);
    S = struct();
    [S.sigma, S.err, S.n] = binned(Wb, has, day, A, M, B, orb, o, 'buoy wind');
    [S.amsreWind.sigma, S.amsreWind.err, S.amsreWind.n] = binned(Wa, has, day, A, M, B, orb, o, 'AMSR-E wind, same matchups');

    e = o.WindEdges;  ctr = 0.5 * (e(1:end-1) + e(2:end));
    fh = figure('Color', 'w', 'Position', [80 80 820 480], 'Visible', 'off');
    ax = axes(fh);  hold(ax, 'on');
    cD = [0.85 0.33 0.10];  cN = [0.00 0.45 0.74];
    st = {'-o', '--s', ':^'};  fc = {'c', 'w', 'c'};
    names = {'AMSR-E', 'MODIS', 'buoy'};  h = gobjects(1, 6);  lab = cell(1, 6);
    for i = 1:3
        for k = 1:2
            c = cD;  br = 'day (ascending)';
            if k == 2, c = cN;  br = 'night (descending)'; end
            mf = c;  if fc{i} == 'w', mf = 'w'; end
            h(2*i-2+k) = errorbar(ax, ctr, S.sigma(k, :, i), S.err(k, :, i), st{i}, 'Color', c, ...
                'MarkerFaceColor', mf, 'LineWidth', 1.6, 'MarkerSize', 4, 'CapSize', 4);
            lab{2*i-2+k} = sprintf('%s, %s', names{i}, br);
        end
    end
    grid(ax, 'on');  box(ax, 'on');  set(ax, 'FontSize', 10, 'GridAlpha', 0.15);
    xlabel(ax, 'buoy wind speed (as reported)  [m s^{-1}]', 'FontSize', 11);
    ylabel(ax, 'σ̂  [K]', 'FontSize', 11);
    xlim(ax, [e(1) - 0.5, e(end) + 0.5]);
    title(ax, sprintf('headline matchups with a buoy wind, N = %s; bins with N ≥ %d', num2str(nnz(has)), o.MinN), ...
        'FontWeight', 'normal', 'FontSize', 10);
    legend(ax, h, lab, 'Location', 'eastoutside', 'FontSize', 9, 'Box', 'off');
    S.file = '';
    if o.Save
        if ~isfolder(o.OutDir), mkdir(o.OutDir); end
        S.file = fullfile(o.OutDir, 'wind_matched_insitu.pdf');
        exportgraphics(fh, S.file, 'ContentType', 'vector');  fprintf('wrote %s\n', S.file);
    end
end

function [sig, err, cnt] = binned(W, has, day, A, M, B, orb, o, what)
% sig, err: 2 (day, night) x bins x 3 (AMSR-E, MODIS, buoy); cnt: 2 x bins.
    e = o.WindEdges;  nb = numel(e) - 1;
    sig = nan(2, nb, 3);  err = nan(2, nb, 3);  cnt = zeros(2, nb);
    keep = has & isfinite(W) & ((day & W >= o.WindFloor) | (~day & W >= o.NightFloor));
    fprintf('\n=== binned by %s; day >= %g, night >= %g m/s; N >= %d ===\n', what, o.WindFloor, o.NightFloor, o.MinN);
    fprintf('   bin      N day  N night | AMSR-E day night | MODIS day night | buoy day night\n');
    for b = 1:nb
        inb = keep & W >= e(b) & W < e(b+1);
        for k = 1:2
            j = inb & (day == (k == 1));
            cnt(k, b) = nnz(j);
            if cnt(k, b) < o.MinN, continue, end
            sig(k, b, :) = reshape([tw(A(j), M(j), B(j)), tw(M(j), A(j), B(j)), tw(B(j), A(j), M(j))], 1, 1, 3);
            if o.Bootstrap > 0
                sdc = cluster_bootstrap_sigma(A(j), M(j), B(j), orb(j), o.Bootstrap);
                err(k, b, :) = reshape(sdc(1:3), 1, 1, 3);
            end
        end
        fprintf('%4g-%-4g %7d %8d | %.3f %.3f | %.3f %.3f | %.3f %.3f\n', e(b), e(b+1), cnt(:, b), ...
            sig(1, b, 1), sig(2, b, 1), sig(1, b, 2), sig(2, b, 2), sig(1, b, 3), sig(2, b, 3));
    end
end

function s = tw(A, M, B)
    s = sqrt(max(0.5 * (var(A - M) + var(A - B) - var(M - B)), 0));
end
