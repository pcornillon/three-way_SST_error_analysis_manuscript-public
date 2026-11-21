function S = plot_wind_matched_day_night(varargin)
%PLOT_WIND_MATCHED_DAY_NIGHT  sigma_AMSR-E against wind speed, day and night.
%
%   The manuscript figure Peter asked for on 2026-08-14 (Task #26). It is the cleanest
%   evidence in the paper that something day-specific acts on {\amsre} beyond wind speed.
%
%   The argument the figure has to carry, in one frame:
%
%     * sigma_AMSR-E rises steeply with wind speed on BOTH branches, which is the
%       dependence Tsamalis (2022) reports and the reason wind is the first suspect.
%     * At every matched wind speed the DAYTIME value is higher. Wind is held fixed
%       along the abscissa, so no wind-speed dependence of any shape can produce that
%       separation. Something else, active only in daylight, is adding to it.
%
%   (Before LOG P786 both branches were floored at 6 m/s, for the reason below. In wind bins the
%   floor is needed only for daytime, so night now starts at 'NightFloor', default 0.)
%   WHY BOTH BRANCHES WERE FLOORED AT 6 m/s. The diurnal-warming filter of Section 6.2
%   removes daytime matchups below 6 m/s and leaves night untouched, so the raw samples
%   differ in mean wind by about 2.2 m/s -- an artefact of our own selection, not a
%   diurnal cycle. Applying the same floor to both closes that gap to 0.05-0.10 m/s and
%   makes the comparison honest. Points below the floor are therefore absent by
%   construction and are not plotted.
%
%   A second panel gives sigma_MODIS on the same samples, bins and y-axis (Peter, P127,
%   2026-10-29): if the rise of sigma_AMSR-E with wind is a microwave effect (surface
%   roughness on emissivity), sigma_MODIS should be close to flat.
%
%   Error bars are bootstrap standard deviations of sigma within each bin, so the reader
%   can see that the separation is far outside sampling noise. They are small enough to
%   be nearly invisible, which is itself the point.
%
%   Name/Value options:
%     'File'      <matchups_v2>/matchups_filtered.parquet
%     'Band'      [-90 90]    Latitude band. All latitudes since P130 (2026-10-29); the old
%                             60S-10S band followed R6, which the five regions no longer have.
%     'WindFloor' 6           Applied to both branches.
%     'WindEdges' [6 8 10 12 14 20]
%     'Bootstrap' 200         Resamples per bin for the error bars; 0 to skip.
%     'Save'      true
%     'OutDir'    <repo>/ISSUE_ANALYSES/geo_temporal_sigma_analysis
%     'Format'    'pdf'
%
%   See also WIND_MATCHED_DAY_NIGHT, HOVMOLLER_WITHOUT_R6.

    p = inputParser;
    p.addParameter('Generation', 'v2',   @(x) ischar(x) || isstring(x));   % D63; MATCHUP_SOURCE
    p.addParameter('File',      '',      @ischar);
    p.addParameter('Band',      [-90 90],  @(x) isnumeric(x) && numel(x) == 2);
    p.addParameter('WindFloor', 6,       @isscalar);     % daytime floor (the diurnal-warming cut)
    p.addParameter('NightFloor', 0,      @isscalar);     % night floor; 6 before LOG P786
    p.addParameter('WindEdges', [0 2 4 6 8 10 12 14 20], @isnumeric);   % [6 8 10 12 14 20] before P786
    p.addParameter('Bootstrap', 200,     @(x) isscalar(x) && x >= 0);
    p.addParameter('Save',      true,    @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir',    default_outdir(), @ischar);
    p.addParameter('Format',    'pdf',   @(s) any(strcmpi(s, {'png','pdf'})));
    p.addParameter('Buoy',      false,   @(x) islogical(x) || isnumeric(x));   % add sigma_buoy (LOG P811)
    p.addParameter('Name',      'wind_matched_day_night', @ischar);            % output file stem
    p.parse(varargin{:});
    opt = p.Results;
    G = matchup_source(char(opt.Generation));
    if isempty(opt.File), opt.File = G.derived('filtered'); end

    want = {'l2eqa_lat','is_day','l2eqa_amsre_wind_speed','l2eqa_col','l2eqa_row', ...
            'l2eqa_amsre_sst','conv_modis_sst_cs','buoy_sst','orbit_number'};
    D = read_matchup_table(opt.File, want);

    % R6 -- southern, daytime, right half-swath -- carries most of the day/night gap, so
    % the figure must show the daytime curve with it removed as well as with it in. Without
    % that third curve the figure reads as "daytime AMSR-E is worse everywhere", which the
    % data do not support.
    R = load_regions(G.matDir);
    g = R(1).grid;
    ci = floor(double(D.l2eqa_col) / g.colBin) + 1;
    ri = floor(double(D.l2eqa_row) / g.rowBin) + 1;
    okb = ci >= 1 & ci <= g.nColBins & ri >= 1 & ri <= g.nRowBins;
    inR6 = false(height(D), 1);
    has6 = any(strcmp({R.name}, 'R6'));                % no R6 under the five regions (D76)
    m6 = false(g.nColBins, g.nRowBins);  if has6, m6 = R(strcmp({R.name}, 'R6')).mask; end
    inR6(okb) = m6(sub2ind([g.nColBins g.nRowBins], ci(okb), ri(okb)));

    A = D.l2eqa_amsre_sst;  M = D.conv_modis_sst_cs;  B = D.buoy_sst;
    W = D.l2eqa_amsre_wind_speed;  day = logical(D.is_day);
    % Daytime starts at the diurnal-warming cut; night-time, which the cut leaves untouched,
    % starts at NightFloor (Peter, LOG P786: the figure shows the post-cascade data, and in
    % wind bins a night point with no daytime partner biases nothing).
    keep = D.l2eqa_lat >= opt.Band(1) & D.l2eqa_lat <= opt.Band(2) & isfinite(W) & ...
           ((day & W >= opt.WindFloor) | (~day & W >= opt.NightFloor));

    e  = opt.WindEdges;
    nb = numel(e) - 1;
    ctr = 0.5 * (e(1:end-1) + e(2:end));
    sig = nan(3, nb);  err = zeros(3, nb);  cnt = zeros(3, nb);
    sigM = nan(3, nb); errM = zeros(3, nb);
    sigB = nan(3, nb); errB = zeros(3, nb);

    rng(42);
    fprintf('\n=== sigma_AMSR-E vs wind, %g to %g, day >= %g m/s, night >= %g m/s ===\n', ...
            opt.Band(1), opt.Band(2), opt.WindFloor, opt.NightFloor);
    for b = 1:nb
        inb = keep & W >= e(b) & W < e(b+1);
        for k = 1:3
            switch k
                case 1, j = inb & day;            % day, all
                case 2, j = inb & ~day;           % night
                case 3, j = inb & day & ~inR6;    % day, R6 removed
            end
            cnt(k,b) = nnz(j);
            if cnt(k,b) < 500, continue; end
            sig(k,b)  = three_way(A(j), M(j), B(j));
            sigM(k,b) = three_way(M(j), A(j), B(j));     % sigma_MODIS: swap the two satellites
            sigB(k,b) = three_way(B(j), A(j), M(j));     % sigma_buoy
            if opt.Bootstrap > 0
                % whole orbits resampled (Task #63, 2026-11-04); single matchups before
                sdc = cluster_bootstrap_sigma(A(j), M(j), B(j), D.orbit_number(j), opt.Bootstrap);
                err(k,b) = sdc(1);  errM(k,b) = sdc(2);  errB(k,b) = sdc(3);
            end
        end
        for k = 1:2
            jj = inb & (k == 1) == day;
            if nnz(jj) >= 500
                fprintf('  %4.0f-%-4.0f %-5s sd(A-M) %.3f  sd(A-B) %.3f  sd(M-B) %.3f\n', e(b), e(b+1), ...
                        ternary(k == 1, 'day', 'night'), std(A(jj)-M(jj)), std(A(jj)-B(jj)), std(M(jj)-B(jj)));
            end
        end
        fprintf(['  %4.0f-%-4.0f  day %.3f (n=%d)  night %.3f (n=%d)  dayNoR6 %.3f (n=%d)' ...
                 '   gap %+.3f -> %+.3f   | MODIS day %.3f night %.3f | buoy day %.3f night %.3f\n'], ...
                e(b), e(b+1), sig(1,b), cnt(1,b), sig(2,b), cnt(2,b), sig(3,b), cnt(3,b), ...
                sig(1,b)-sig(2,b), sig(3,b)-sig(2,b), sigM(1,b), sigM(2,b), sigB(1,b), sigB(2,b));
    end

    % One panel (Peter, P130, 2026-10-29): sigma_AMSR-E and sigma_MODIS, day and night, on
    % one axis. AMSR-E solid with circles, MODIS dashed with squares; day orange, night blue.
    fh = figure('Color', 'w', 'Position', [80 80 640 480]);
    ax = axes(fh);  hold(ax, 'on');
    cD = [0.85 0.33 0.10];   % day
    cN = [0.00 0.45 0.74];   % night
    h = gobjects(1, 4);
    h(1) = errorbar(ax, ctr, sig(1,:),  err(1,:),  '-o', 'Color', cD, 'MarkerFaceColor', cD, ...
                    'LineWidth', 1.6, 'MarkerSize', 4, 'CapSize', 4);
    h(2) = errorbar(ax, ctr, sig(2,:),  err(2,:),  '-o', 'Color', cN, 'MarkerFaceColor', cN, ...
                    'LineWidth', 1.6, 'MarkerSize', 4, 'CapSize', 4);
    h(3) = errorbar(ax, ctr, sigM(1,:), errM(1,:), '--s', 'Color', cD, 'MarkerFaceColor', 'w', ...
                    'LineWidth', 1.6, 'MarkerSize', 4, 'CapSize', 4);
    h(4) = errorbar(ax, ctr, sigM(2,:), errM(2,:), '--s', 'Color', cN, 'MarkerFaceColor', 'w', ...
                    'LineWidth', 1.6, 'MarkerSize', 4, 'CapSize', 4);
    names = {'AMSR-E, day (ascending)', 'AMSR-E, night (descending)', ...
             'MODIS, day (ascending)', 'MODIS, night (descending)'};
    if opt.Buoy     % buoy dotted with triangles (LOG P811)
        h(5) = errorbar(ax, ctr, sigB(1,:), errB(1,:), ':^', 'Color', cD, 'MarkerFaceColor', cD, ...
                        'LineWidth', 1.6, 'MarkerSize', 4, 'CapSize', 4);
        h(6) = errorbar(ax, ctr, sigB(2,:), errB(2,:), ':^', 'Color', cN, 'MarkerFaceColor', cN, ...
                        'LineWidth', 1.6, 'MarkerSize', 4, 'CapSize', 4);
        names = [names, {'buoy, day (ascending)', 'buoy, night (descending)'}];
    end
    grid(ax, 'on');  box(ax, 'on');
    set(ax, 'FontSize', 10, 'GridAlpha', 0.15);
    xlabel(ax, 'AMSR-E wind speed  [m s^{-1}]', 'FontSize', 11);
    ylabel(ax, 'σ̂  [\circC]', 'FontSize', 11);
    xlim(ax, [e(1) - 0.5, e(end) + 0.5]);
    loc = 'east';  if opt.Buoy, loc = 'eastoutside'; fh.Position(3) = 820; end
    legend(ax, h(isgraphics(h)), names, 'Location', loc, 'FontSize', 9, 'Box', 'off');
    hold(ax, 'off');

    file = '';
    if opt.Save
        if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end
        file = fullfile(opt.OutDir, [opt.Name '.' lower(opt.Format)]);
        if strcmpi(opt.Format, 'pdf')
            exportgraphics(fh, file, 'ContentType', 'vector');
        else
            exportgraphics(fh, file, 'Resolution', 200);
        end
        fprintf('  wrote %s\n\n', file);
    end
    S = struct('fig', fh, 'centres', ctr, 'sigma', sig, 'err', err, 'sigmaM', sigM, ...
               'errM', errM, 'sigmaB', sigB, 'errB', errB, 'n', cnt, 'file', file);
end

% ======================================================================
function s = three_way(A, M, B)
    s = sqrt(max(0.5 * (var(A-M) + var(A-B) - var(M-B)), 0));
end

% ======================================================================
function [sd, sdM] = boot_sd(A, M, B, nBoot)
    n = numel(A);  v = nan(nBoot, 1);  vM = nan(nBoot, 1);
    for b = 1:nBoot
        j = randi(n, n, 1);
        v(b)  = three_way(A(j), M(j), B(j));
        vM(b) = three_way(M(j), A(j), B(j));
    end
    sd = std(v, 'omitnan');  sdM = std(vM, 'omitnan');
end

% ======================================================================
function R = load_regions(dataDir)
    f = fullfile(dataDir, 'sigma_regions_c8_r64.mat');
    if isfile(f), L = load(f); R = L.R;
    else,         R = define_sigma_regions('Plot', false);
    end
end

% ======================================================================
function d = default_outdir()
    here = fileparts(mfilename('fullpath'));
    d = fullfile(fileparts(here), 'geo_temporal_sigma_analysis');
end

% ======================================================================
function o = ternary(c, a, b)
    if c, o = a; else, o = b; end
end
