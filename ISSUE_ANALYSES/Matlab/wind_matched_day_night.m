function T = wind_matched_day_night(varargin)
%WIND_MATCHED_DAY_NIGHT  Does the day/night sigma difference survive matching on wind?
%
%   Peter's pushback, 2026-08-14, on the claim that "wind is day/night symmetric, so a
%   wind-only account predicts equal day and night seasonal amplitudes". He is right that
%   the claim was too glib, and it was wrong in two separate ways:
%
%     1. There IS a diurnal cycle in ocean surface wind speed. Aqua samples it at two
%        fixed local times, about 13:30 ascending and 01:30 descending, not at "day" and
%        "night" averages, so the two branches see two specific phases of that cycle.
%     2. Far more importantly, OUR day and night samples have different wind
%        distributions BY CONSTRUCTION. The diurnal-warming filter of Section 6.2 removes
%        daytime matchups below 6 m/s and leaves night untouched, so the daytime sample is
%        truncated from below and the night-time one is not.
%
%   Arguing about which way those biases push is unnecessary, because they can be removed.
%   This script applies the SAME wind floor to both branches and compares them at matched
%   wind speed. Three things are computed over a latitude band:
%
%     1. Mean AMSR-E wind speed by month, day and night, with and without the 6 m/s floor
%        -- measuring the diurnal asymmetry Peter asks about rather than assuming it away.
%     2. sigma_AMSR-E in wind-speed bins, day and night separately. If the day/night
%        difference vanishes at matched wind, wind explains it.
%     3. The seasonal amplitude of sigma_AMSR-E, day and night, computed on the
%        wind-matched samples.
%
%   THE DECISIVE COMPARISON IS (2). If sigma_AMSR-E is higher by day than by night at the
%   same wind speed, no wind-speed dependence of any shape can account for the difference,
%   because wind has been held fixed. That is a stronger statement than comparing
%   amplitudes, which depends on the shape of sigma(wind).
%
%   Name/Value options:
%     'File'      <matchups_v2>/matchups_filtered.parquet
%     'Band'      [-60 -10]   Latitude band.
%     'WindFloor' 6           Applied to BOTH branches, matching the Section 6.2 daytime cut.
%     'WindEdges' [6 8 10 12 14 20]  Wind-speed bin edges, m/s.
%     'Save'      true
%     'OutDir'    <Dropbox three-way-analysis>
%
%   See also HOVMOLLER_WITHOUT_R6, REGION_SEASON_THREE_WAY.

    p = inputParser;
    p.addParameter('Generation', 'v2',   @(x) ischar(x) || isstring(x));   % D63; MATCHUP_SOURCE
    p.addParameter('File',      '',      @ischar);
    p.addParameter('Band',      [-60 -10], @(x) isnumeric(x) && numel(x) == 2);
    p.addParameter('WindFloor', 6,       @isscalar);
    p.addParameter('WindEdges', [6 8 10 12 14 20], @isnumeric);
    p.addParameter('Save',      true,    @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir',    '',      @ischar);
    p.parse(varargin{:});
    opt = p.Results;
    G = matchup_source(char(opt.Generation));
    if isempty(opt.File),   opt.File   = G.derived('filtered'); end
    if isempty(opt.OutDir), opt.OutDir = G.matDir; end

    want = {'l2eqa_lat','month','is_day','l2eqa_amsre_wind_speed', ...
            'l2eqa_col','l2eqa_row', ...
            'l2eqa_amsre_sst','conv_modis_sst_cs','buoy_sst'};
    D = read_matchup_table(opt.File, want);

    % R6 membership, so the daytime series can be split into "R6" and "everything else".
    % R6 is wholly daytime, so it contributes to the day curve and nothing to the night one.
    R = load_regions(opt.OutDir);
    g = R(1).grid;
    ci = floor(double(D.l2eqa_col) / g.colBin) + 1;
    ri = floor(double(D.l2eqa_row) / g.rowBin) + 1;
    okb = ci >= 1 & ci <= g.nColBins & ri >= 1 & ri <= g.nRowBins;
    inR6 = false(height(D), 1);
    has6 = any(strcmp({R.name}, 'R6'));                % no R6 under the five regions (D76)
    m6 = false(g.nColBins, g.nRowBins);  if has6, m6 = R(strcmp({R.name}, 'R6')).mask; end
    inR6(okb) = m6(sub2ind([g.nColBins g.nRowBins], ci(okb), ri(okb)));

    A = D.l2eqa_amsre_sst;  M = D.conv_modis_sst_cs;  B = D.buoy_sst;
    W = D.l2eqa_amsre_wind_speed;  mon = double(D.month);  day = logical(D.is_day);
    band = D.l2eqa_lat >= opt.Band(1) & D.l2eqa_lat <= opt.Band(2) & isfinite(W);

    fprintf('\n=== Day/night at matched wind speed, %g to %g ===\n', opt.Band(1), opt.Band(2));
    fprintf('%d matchups in band with a wind retrieval\n\n', nnz(band));

    % ---- 1. Is there a diurnal asymmetry in wind speed? -------------------
    fprintf('(1) mean AMSR-E wind speed [m/s] by month\n');
    fprintf('    month:');  fprintf('%7d', 1:12);  fprintf('\n');
    for k = 1:4
        switch k
            case 1, sel = band & day;              lab = 'day  raw';
            case 2, sel = band & ~day;             lab = 'night raw';
            case 3, sel = band & day  & W >= opt.WindFloor; lab = 'day  >=6';
            case 4, sel = band & ~day & W >= opt.WindFloor; lab = 'night>=6';
        end
        v = arrayfun(@(mo) mean(W(sel & mon == mo)), 1:12);
        fprintf('    %-9s', lab);  fprintf('%7.2f', v);  fprintf('\n');
    end

    fprintf('\n    fraction of raw matchups below the %g m/s floor:  day %.3f   night %.3f\n', ...
            opt.WindFloor, nnz(band & day & W < opt.WindFloor)/nnz(band & day), ...
            nnz(band & ~day & W < opt.WindFloor)/nnz(band & ~day));

    % ---- 2. sigma in wind bins, day vs night ------------------------------
    fprintf('\n(2) sigma_AMSR-E in wind bins, both branches floored at %g m/s  [THE TEST]\n', opt.WindFloor);
    fprintf('    wind bin        N_day    N_night   sig_day  sig_night   day-night\n');
    e = opt.WindEdges;  rows = {};
    for b = 1:numel(e)-1
        inb = band & W >= e(b) & W < e(b+1);
        jd = inb & day;  jn = inb & ~day;
        if nnz(jd) < 500 || nnz(jn) < 500, continue; end
        jx = jd & ~inR6;                       % day, R6 removed
        sd = three_way(A(jd), M(jd), B(jd));
        sn = three_way(A(jn), M(jn), B(jn));
        sx = three_way(A(jx), M(jx), B(jx));
        fprintf(['    %4.0f-%-4.0f m/s  %8d  %8d    %.3f     %.3f     %+.3f' ...
                 '   | dayNoR6 %.3f (n=%d)  gap %+.3f  R6 share %.0f%%\n'], ...
                e(b), e(b+1), nnz(jd), nnz(jn), sd, sn, sd-sn, ...
                sx, nnz(jx), sx-sn, 100*(sd-sx)/max(sd-sn, eps));
        rows{end+1} = table(e(b), e(b+1), nnz(jd), nnz(jn), nnz(jx), sd, sn, sx, ...
            sd-sn, sx-sn, ...
            'VariableNames', {'wlo','whi','n_day','n_night','n_dayNoR6', ...
                              'sig_day','sig_night','sig_dayNoR6','gap','gap_noR6'}); %#ok<AGROW>
    end

    % ---- 3. seasonal amplitude on the wind-matched samples ----------------
    fprintf('\n(3) seasonal amplitude of sigma_AMSR-E, both branches floored at %g m/s\n', opt.WindFloor);
    fprintf('    subset    ');  fprintf('%7d', 1:12);  fprintf('    amplitude\n');
    for k = 1:2
        sel = band & W >= opt.WindFloor & (k == 1) == day;
        v = arrayfun(@(mo) sigma_or_nan(A, M, B, sel & mon == mo), 1:12);
        fprintf('    %-10s', ternary(k == 1, 'day  >=6', 'night>=6'));
        fprintf('%7.3f', v);  fprintf('    %.3f\n', max(v) - min(v));
    end

    T = vertcat(rows{:});
    if opt.Save
        if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end
        f = fullfile(opt.OutDir, 'wind_matched_day_night.mat');
        save(f, 'T');  fprintf('\nSaved: %s\n\n', f);
    end
end

% ======================================================================
function s = sigma_or_nan(A, M, B, sel)
    if nnz(sel) < 500, s = NaN; else, s = three_way(A(sel), M(sel), B(sel)); end
end

% ======================================================================
function s = three_way(A, M, B)
    s = sqrt(max(0.5 * (var(A-M) + var(A-B) - var(M-B)), 0));
end

% ======================================================================
function o = ternary(c, a, b)
    if c, o = a; else, o = b; end
end

% ======================================================================
function R = load_regions(dataDir)
    f = fullfile(dataDir, 'sigma_regions_c8_r64.mat');
    if isfile(f), L = load(f); R = L.R;
    else,         R = define_sigma_regions('Plot', false);
    end
end
