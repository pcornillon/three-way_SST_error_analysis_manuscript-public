function T = extract_highvar_cutouts(varargin)
% EXTRACT_HIGHVAR_CUTOUTS  65x65 SST cutouts around WELL-MATCHED matchups that
% nonetheless sit in a locally VARIABLE convolved-MODIS field.
%
%   Motivation: extract_skewed_cutouts samples the heavy tails of the AMSR-E-minus-
%   MODIS difference. Here we do the opposite on the *difference* axis but the same
%   on the *scene* axis: pick matchups where AMSR-E and convolved MODIS AGREE well
%   (|A - M_cs - mu| < DiffThresh * sigma, default 0.1 sigma), yet the convolved
%   MODIS SST has substantial local structure -- the standard deviation of modis_rss
%   in a 33x33 window centred on the matchup exceeds SigmaThresh (default 0.5 degC).
%   These are cases with a fair amount of local variability but small A-M difference;
%   a larger 65x65 region is extracted so the surrounding structure is visible.
%
%   T = EXTRACT_HIGHVAR_CUTOUTS() builds an N-row table (default N = 50), all drawn
%   from Year (default 2004). Each row carries every column of the source matchup
%   table plus:
%       sel_diff      the (A - M_cs) value at the matchup (deg C)
%       local_sigma   std of modis_rss in the 33x33 selection window (deg C)
%       local_nvalid  number of non-NaN pixels that std was computed over
%       amsre_cutout  65x65 double, AMSR-E SST field   (amsreSST_on_modis)
%       modis_cutout  65x65 double, convolved MODIS SST field (modis_rss)
%   centred on the matchup pixel, NaN-padded at orbit edges. The table and a
%   metadata struct are saved to highvar_smalldiff_cutouts.mat in
%   ~/Dropbox/Data/MODIS_L2/three-way-analysis/ (not in the repo).
%
%   Selection is a two-stage screen:
%     1. Cheap, table-only: Year == Year AND |d - mu| < DiffThresh*sigma, where
%        d = l2eqa_amsre_sst - conv_modis_sst_cs (the manuscript residual). This
%        narrows to the core of the difference distribution.
%     2. Orbit-based: for candidates in random order, load modis_rss, compute the
%        std in the 33x33 window; accept if it exceeds SigmaThresh and at least
%        MinValidFrac of the window is valid. Stop once N are accepted.
%
%   With odd window sizes the matchup pixel sits exactly at the centre, local index
%   floor(W/2)+1 (17 of 33 for the sigma window, 33 of 65 for the extraction). The
%   display marks that pixel with a black dot in every field panel.
%
%   Name/Value options:
%     'Display'      false      If true, step through the cases one-by-one (loads
%                               the saved .mat if present). Do NOT enable in -batch.
%     'Year'         2004       Year to sample from.
%     'DiffThresh'   0.1        Small-difference threshold, in units of sigma.
%     'CenterOnMu'   true       If true screen |d - mu| < DiffThresh*sigma; if false
%                               screen |d| < DiffThresh*sigma.
%     'SigmaWin'     33         Side length of the local-variability window (pixels).
%     'SigmaThresh'  0.5        Local std of modis_rss must exceed this (deg C).
%     'MinValidFrac' 0.25       Min fraction of the sigma window that must be valid.
%     'N'            50         Number of matchups to collect.
%     'CutSize'      65         Side length of the extracted cutouts (pixels).
%     'StatWin'      35         Side length of the window over which the header
%                               difference statistics (n/mean/median/std) are
%                               computed, centred on the matchup pixel (pixels).
%     'HistRange'    2          Difference-histogram x-axis spans [-HistRange,
%                               +HistRange] deg C.
%     'ClipPct'      5          Display colour range percentile (see below).
%     'Seed'         0          RNG seed for the random candidate ordering.
%     'MaxExamine'   20000      Give up after screening this many candidates.
%     'Rebuild'      false      Rebuild even if the output .mat already exists.
%     'PreclipFile'  <default>  Path to matchups_preclip.parquet.
%     'ArchiveRoot'  <default>  Root of the AQUA RSS orbit .mat archive.
%     'OutFile'      <default>  Output .mat path.
%
%   Examples:
%     extract_highvar_cutouts;                    % build + save (batch-safe)
%     extract_highvar_cutouts('Display', true);   % interactive stepping
%
%   See also EXTRACT_SKEWED_CUTOUTS (heavy-tail counterpart).

    matDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');
    if ~isfolder(matDir), mkdir(matDir); end   % .mat outputs live in Dropbox, not the repo

    p = inputParser;
    p.addParameter('Display',      false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Year',         2004,  @(x) isscalar(x));
    p.addParameter('DiffThresh',   0.1,   @(x) isscalar(x) && x > 0);
    p.addParameter('CenterOnMu',   true,  @(x) islogical(x) || isnumeric(x));
    p.addParameter('SigmaWin',     33,    @(x) isscalar(x) && x >= 2);
    p.addParameter('SigmaThresh',  0.5,   @(x) isscalar(x) && x > 0);
    p.addParameter('MinValidFrac', 0.25,  @(x) isscalar(x) && x >= 0 && x <= 1);
    p.addParameter('N',            50,    @(x) isscalar(x) && x > 0);
    p.addParameter('CutSize',      65,    @(x) isscalar(x) && x >= 2);
    p.addParameter('StatWin',      35,    @(x) isscalar(x) && x >= 1);
    p.addParameter('HistRange',    2,     @(x) isscalar(x) && x > 0);
    p.addParameter('ClipPct',      5,     @(x) isscalar(x) && x >= 0 && x < 50);
    p.addParameter('Seed',         0,     @(x) isscalar(x));
    p.addParameter('MaxExamine',   20000, @(x) isscalar(x) && x >= 1);
    p.addParameter('Rebuild',      false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('PreclipFile', ...
        '/Users/petercornillon/Dropbox/Data/MODIS_L2/matchups_v2/matchups_preclip.parquet', @ischar);
    p.addParameter('ArchiveRoot', '/Volumes/MODIS_L2_Orbits/AQUA/RSS_Orbits', @ischar);
    p.addParameter('OutFile', fullfile(matDir, 'highvar_smalldiff_cutouts.mat'), @ischar);
    p.parse(varargin{:});
    opt = p.Results;

    % Even-window offsets: matchup pixel lands at floor(W/2)+1.
    sigBefore = floor(opt.SigmaWin/2);  sigAfter = opt.SigmaWin - sigBefore - 1;
    cutBefore = floor(opt.CutSize/2);   cutAfter = opt.CutSize  - cutBefore - 1;
    ctr = cutBefore + 1;   % matchup pixel index within a CutSize cutout

    % ---- Fast path: display an already-built table -----------------------
    if opt.Display && ~opt.Rebuild && isfile(opt.OutFile)
        S = load(opt.OutFile, 'T', 'meta');
        T = S.T;
        display_cases(T, S.meta, ctr, opt.ClipPct);
        return
    end

    % ---- Load the pre-clip matchup table ---------------------------------
    if ~isfile(opt.PreclipFile)
        error('extract_highvar_cutouts:noPreclip', ...
              'Pre-clip table not found: %s', opt.PreclipFile);
    end
    fprintf('Loading pre-clip matchups: %s\n', opt.PreclipFile);
    Tp = parquetread(opt.PreclipFile);

    % ---- Difference statistics on the full pre-clip distribution ---------
    d     = Tp.l2eqa_amsre_sst - Tp.conv_modis_sst_cs;   % A - M_cs (manuscript residual)
    mu    = mean(d, 'omitnan');
    sigma = std(d, 'omitnan');
    if opt.CenterOnMu
        small = abs(d - mu) < opt.DiffThresh * sigma;
        howStr = sprintf('|d - mu| < %.3g*sigma', opt.DiffThresh);
    else
        small = abs(d) < opt.DiffThresh * sigma;
        howStr = sprintf('|d| < %.3g*sigma', opt.DiffThresh);
    end
    fprintf('A - M_cs over pre-clip: mu=%.4f  sigma=%.4f  (small-diff: %s = %.4f degC)\n', ...
            mu, sigma, howStr, opt.DiffThresh * sigma);

    inYear  = (Tp.year == opt.Year);
    candIdx = find(inYear & small);
    fprintf('Year %d: %d small-difference candidates before the local-sigma screen.\n', ...
            opt.Year, numel(candIdx));
    if isempty(candIdx)
        error('extract_highvar_cutouts:noCand', 'No small-difference candidates in %d.', opt.Year);
    end

    % ---- Random order, then screen on local convolved-MODIS variability --
    rng(opt.Seed);
    cand = candIdx(randperm(numel(candIdx)));

    n = opt.CutSize;
    accIdx   = zeros(opt.N, 1);
    accSigma = zeros(opt.N, 1);
    accNvld  = zeros(opt.N, 1);
    accOrbN    = zeros(opt.N, 1);   % whole-orbit A-M difference statistics
    accOrbMean = nan(opt.N, 1);
    accOrbMed  = nan(opt.N, 1);
    accOrbStd  = nan(opt.N, 1);
    accOrbD1   = zeros(opt.N, 1);   % orbit size: dim1 across-track (col range)
    accOrbD2   = zeros(opt.N, 1);   % orbit size: dim2 along-track  (row range)
    amsreCut = cell(opt.N, 1);
    modisCut = cell(opt.N, 1);
    nAcc = 0;  examined = 0;  nMissing = 0;
    minValid = opt.MinValidFrac * opt.SigmaWin^2;

    for i = 1:numel(cand)
        if nAcc >= opt.N || examined >= opt.MaxExamine, break; end
        r = cand(i);
        examined = examined + 1;

        matf = orbitname_to_matfile(char(Tp.orbit_name(r)), opt.ArchiveRoot);
        if ~isfile(matf)
            nMissing = nMissing + 1;
            continue
        end
        ci = Tp.l2eqa_col(r) + 1;   % dim 1 (across-track, 232)
        cj = Tp.l2eqa_row(r) + 1;   % dim 2 (along-track, 4027)

        % Screen with the convolved-MODIS field only (cheaper than loading both).
        Om = load(matf, 'modis_rss');
        [s, nv] = window_sigma(Om.modis_rss, ci, cj, sigBefore, sigAfter);
        if ~isfinite(s) || nv < minValid || s <= opt.SigmaThresh
            continue
        end

        % Passed -- now pull the AMSR-E field and both 65x65 cutouts.
        Oa = load(matf, 'amsreSST_on_modis');
        nAcc = nAcc + 1;
        accIdx(nAcc)   = r;
        accSigma(nAcc) = s;
        accNvld(nAcc)  = nv;
        amsreCut{nAcc} = padded_window(Oa.amsreSST_on_modis, ci, cj, cutBefore, cutAfter);
        modisCut{nAcc} = padded_window(Om.modis_rss,         ci, cj, cutBefore, cutAfter);

        % Whole-orbit AMSR-E - convolved-MODIS difference statistics (both fields
        % are in hand, so compute here rather than reloading the orbit at display).
        Dorb = Oa.amsreSST_on_modis - Om.modis_rss;
        dv   = Dorb(isfinite(Dorb));
        accOrbN(nAcc) = numel(dv);
        if ~isempty(dv)
            accOrbMean(nAcc) = mean(dv);
            accOrbMed(nAcc)  = median(dv);
            accOrbStd(nAcc)  = std(dv);
        end
        szO = size(Oa.amsreSST_on_modis);
        accOrbD1(nAcc) = szO(1);   % across-track (col index range)
        accOrbD2(nAcc) = szO(2);   % along-track  (row index range)
        if mod(nAcc, 10) == 0
            fprintf('  ...%d/%d accepted (%d examined)\n', nAcc, opt.N, examined);
        end
    end

    if nAcc < opt.N
        error('extract_highvar_cutouts:tooFew', ...
              ['Only %d/%d matchups passed the local-sigma screen after examining ' ...
               '%d candidates (%d missing orbits). Loosen SigmaThresh/MinValidFrac, ' ...
               'raise DiffThresh/MaxExamine, or check the archive mount.'], ...
              nAcc, opt.N, examined, nMissing);
    end

    accIdx = accIdx(1:nAcc);
    T = Tp(accIdx, :);
    T.sel_diff        = d(accIdx);
    T.local_sigma     = accSigma(1:nAcc);
    T.local_nvalid    = accNvld(1:nAcc);
    T.orbit_ndiff     = accOrbN(1:nAcc);      % whole-orbit A-M difference stats
    T.orbit_diff_mean = accOrbMean(1:nAcc);
    T.orbit_diff_med  = accOrbMed(1:nAcc);
    T.orbit_diff_std  = accOrbStd(1:nAcc);
    T.orbit_dim1      = accOrbD1(1:nAcc);      % across-track size (col index range)
    T.orbit_dim2      = accOrbD2(1:nAcc);      % along-track size  (row index range)
    T.amsre_cutout    = amsreCut(1:nAcc);
    T.modis_cutout    = modisCut(1:nAcc);
    % Order by local variability (most variable first) for tidy stepping.
    [~, ord] = sort(T.local_sigma, 'descend');
    T = T(ord, :);

    meta = struct('created_from', opt.PreclipFile, 'archive', opt.ArchiveRoot, ...
                  'year', opt.Year, 'diffThresh', opt.DiffThresh, ...
                  'centerOnMu', logical(opt.CenterOnMu), ...
                  'sigmaWin', opt.SigmaWin, 'sigmaThresh', opt.SigmaThresh, ...
                  'minValidFrac', opt.MinValidFrac, 'cutSize', opt.CutSize, ...
                  'statWin', opt.StatWin, 'histRange', opt.HistRange, ...
                  'centerIdx', ctr, 'seed', opt.Seed, ...
                  'mu', mu, 'sigma', sigma, 'nCand', numel(candIdx), ...
                  'nExamined', examined, 'nMissingOrbits', nMissing, ...
                  'amsre_field', 'amsreSST_on_modis', 'modis_field', 'modis_rss', ...
                  'note', ['Small A - M_cs difference, high local std of convolved ' ...
                           'MODIS (modis_rss) in the SigmaWin window; cutouts are raw ' ...
                           'AMSR-E and raw convolved MODIS from the orbit files.']);

    save(opt.OutFile, 'T', 'meta', '-v7.3');
    fprintf(['Saved %d rows (examined %d, %d missing orbits) to:\n  %s\n'], ...
            height(T), examined, nMissing, opt.OutFile);

    if opt.Display
        display_cases(T, meta, ctr, opt.ClipPct);
    end
end

% ======================================================================
function matf = orbitname_to_matfile(orbitName, archiveRoot)
% Map a matchup 'orbit_name' (MODIS .nc4) to the AQUA RSS orbit .mat path.
    tok = regexp(orbitName, 'orbit_(\d+)_(\d{8}T\d{6})', 'tokens', 'once');
    if isempty(tok)
        error('extract_highvar_cutouts:badOrbitName', ...
              'Cannot parse orbit number/time from: %s', orbitName);
    end
    onum = tok{1};  dt = tok{2};
    yr = dt(1:4);   mo = dt(5:6);
    matf = fullfile(archiveRoot, yr, mo, sprintf('AQUA_RSS_orbit_%s_%s.mat', onum, dt));
end

% ======================================================================
function [s, nv] = window_sigma(field, ci, cj, nBefore, nAfter)
% Std of FIELD in the window centred (as best as even sizing allows) on (ci,cj).
    w = padded_window(field, ci, cj, nBefore, nAfter);
    vals = w(~isnan(w));
    nv = numel(vals);
    if nv < 2, s = NaN; else, s = std(vals); end
end

% ======================================================================
function out = padded_window(field, ci, cj, nBefore, nAfter)
% (nBefore+nAfter+1) x (nBefore+nAfter+1) window of FIELD, matchup pixel (ci,cj) at
% local index (nBefore+1, nBefore+1). NaN-padded at orbit edges. This mapping is
% edge-invariant: the padding only adds NaNs around the pixel, never shifts it.
    m = nBefore + nAfter + 1;
    out = nan(m, m);
    [d1, d2] = size(field);
    r1 = ci - nBefore; r2 = ci + nAfter;   % dim 1
    c1 = cj - nBefore; c2 = cj + nAfter;   % dim 2
    sr1 = max(1, r1); sr2 = min(d1, r2);
    sc1 = max(1, c1); sc2 = min(d2, c2);
    if sr1 > sr2 || sc1 > sc2, return; end  % center off-grid: all NaN
    or1 = sr1 - r1 + 1; or2 = or1 + (sr2 - sr1);
    oc1 = sc1 - c1 + 1; oc2 = oc1 + (sc2 - sc1);
    out(or1:or2, oc1:oc2) = field(sr1:sr2, sc1:sc2);
end

% ======================================================================
function display_cases(T, meta, ctr, clipPct) %#ok<INUSL>
% Step through the cases in a 2x2 layout under a multi-row text header:
%   top-left  AMSR-E SST      top-right  convolved MODIS SST
%   bot-left  AMSR-E - MODIS  bot-right  histogram of that difference
% Each SST panel floats INDEPENDENTLY on its own [clipPct, 100-clipPct] percentile
% colour range; the difference panel uses a symmetric version of the same clip. A
% black dot marks the matchup pixel in the three field panels; the histogram spans
% the fixed range [-histRange, +histRange] and marks 0 and the matchup-pixel diff.
%
% The header reports, for each case: matchup row/col; the AMSR-E - MODIS difference
% count/mean/median/std over the central StatWin x StatWin block and over the whole
% orbit; and the number of valid AMSR-E and MODIS pixels in that block. StatWin and
% histRange come from meta (defaults 35 and 2) so older .mat files still display.
%
% Navigation uses WindowKeyPressFcn + uiwait/uiresume (not waitforbuttonpress,
% which only registers keys when the FIGURE has focus). figure(fig) is called each
% step so the window grabs focus automatically.
%   Keys: space / n / right-arrow -> next;  p / left-arrow -> previous;
%         k -> keyboard (inspect, then advance);  q / ESC -> quit.
    if nargin < 4 || isempty(clipPct), clipPct = 5; end
    plo = clipPct;  phi = 100 - clipPct;
    N = height(T);
    hasSig   = ismember('local_sigma',     T.Properties.VariableNames);
    hasOrbit = ismember('orbit_diff_mean', T.Properties.VariableNames);
    hasDims  = ismember('orbit_dim2',      T.Properties.VariableNames);
    statWin   = get_meta(meta, 'statWin',   35);   % header stats window
    histRange = get_meta(meta, 'histRange', 2);    % histogram x-axis half-range
    fig = figure('Name', 'High-local-variance, small-difference cutouts', ...
                 'Color', 'w', 'Position', [80 60 1000 900]);
    divmap = diverging_map(256);

    % Panel positions (leave the top band free for the multi-row header).
    posA = [0.07 0.40 0.37 0.30];   posM = [0.57 0.40 0.37 0.30];  % top row
    posD = [0.07 0.06 0.37 0.30];   posH = [0.60 0.06 0.34 0.30];  % bottom row

    setappdata(fig, 'lastKey', '');
    fig.WindowKeyPressFcn = @(src,evt) key_cb(src, evt);

    fprintf(['Stepping through %d cases (colour range = %g-%g percentile per panel).\n' ...
             'Click the figure if needed, then use keys: space/n/-> next, ' ...
             'p/<- prev, k keyboard, q quit.\n'], N, plo, phi);
    k = 1;
    while ishghandle(fig) && k >= 1 && k <= N
        A = T.amsre_cutout{k};  M = T.modis_cutout{k};  D = A - M;
        ctr = floor(size(A,1)/2) + 1;   % matchup pixel: centre of the cutout
        climA = safe_clim(pctl(A, [plo phi]));
        climM = safe_clim(pctl(M, [plo phi]));
        dq = pctl(D, [plo phi]);  dm = max(abs(dq));
        if ~isfinite(dm) || dm == 0, dm = 1; end
        climD = [-dm dm];
        clf(fig);

        ax1 = axes(fig, 'Position', posA);
        imagesc(ax1, A, 'AlphaData', ~isnan(A)); set(ax1,'Color',[.85 .85 .85]);
        axis(ax1,'image'); clim(ax1, climA); colormap(ax1, parula); colorbar(ax1);
        mark_center(ax1, ctr);
        title(ax1, 'AMSR-E SST');

        ax2 = axes(fig, 'Position', posM);
        imagesc(ax2, M, 'AlphaData', ~isnan(M)); set(ax2,'Color',[.85 .85 .85]);
        axis(ax2,'image'); clim(ax2, climM); colormap(ax2, parula); colorbar(ax2);
        mark_center(ax2, ctr);
        title(ax2, 'convolved MODIS SST');

        ax3 = axes(fig, 'Position', posD);
        imagesc(ax3, D, 'AlphaData', ~isnan(D)); set(ax3,'Color',[.85 .85 .85]);
        axis(ax3,'image'); clim(ax3, climD); colormap(ax3, divmap); colorbar(ax3);
        mark_center(ax3, ctr);
        title(ax3, 'AMSR-E - MODIS');

        ax4 = axes(fig, 'Position', posH);
        diff_histogram(ax4, D, ctr, histRange);

        % ---- Multi-row header -------------------------------------------
        st  = window_diff_stats(A, M, ctr, statWin);   % StatWin x StatWin block
        onm = strrep(char(T.orbit_name(k)), '_', '\_');       % escape for tex
        row = T.l2eqa_row(k);  col = T.l2eqa_col(k);
        if hasSig, lsig = T.local_sigma(k); else, lsig = NaN; end
        if hasDims
            rowStr = sprintf('row=%d of %d', row, T.orbit_dim2(k));   % along-track
            colStr = sprintf('col=%d of %d', col, T.orbit_dim1(k));   % across-track
        else
            rowStr = sprintf('row=%d', row);
            colStr = sprintf('col=%d', col);
        end
        lines = { ...
            sprintf('case %d/%d      orbit %s', k, N, onm), ...
            sprintf(['matchup  %s  %s      lat=%.2f  lon=%.2f      ' ...
                     'sel diff=%.2f\\circC      local \\sigma=%.2f\\circC'], ...
                    rowStr, colStr, T.l2eqa_lat(k), T.l2eqa_lon(k), T.sel_diff(k), lsig), ...
            sprintf(['%d\\times%d  A-M  (n=%d):   mean=%.3f   median=%.3f   ' ...
                     'std=%.3f  \\circC'], statWin, statWin, st.nDiff, ...
                    st.meanD, st.medD, st.stdD), ...
            sprintf('%d\\times%d  valid pixels:   AMSR-E=%d   MODIS=%d   (of %d)', ...
                    statWin, statWin, st.nA, st.nM, st.nTot), ...
            orbit_line(hasOrbit, T, k) };
        annotation(fig, 'textbox', [0.04 0.74 0.93 0.24], 'String', lines, ...
                   'Interpreter', 'tex', 'EdgeColor', 'none', ...
                   'FontName', 'FixedWidth', 'FontSize', 10, ...
                   'VerticalAlignment', 'top');

        setappdata(fig, 'lastKey', '');
        figure(fig);                 % pull window to front / grab keyboard focus
        uiwait(fig);
        if ~ishghandle(fig), break; end
        ch = getappdata(fig, 'lastKey');
        switch ch
            case {'q', 'escape'}
                break
            case {'p', 'leftarrow', 'uparrow'}
                k = max(1, k - 1);
            case 'k'
                fprintf(['[case %d/%d] keyboard mode: A, M, D and row T(%d,:) are in ' ...
                         'scope. Type dbcont (or return) to resume.\n'], k, N, k);
                keyboard
                k = k + 1;
            otherwise               % space, n, right/down arrow, anything else
                k = k + 1;
        end
    end
    if ishghandle(fig), close(fig); end
end

% ======================================================================
function key_cb(src, evt)
% WindowKeyPressFcn callback: record the key name and release uiwait.
    setappdata(src, 'lastKey', evt.Key);   % 'space','leftarrow','escape','q',...
    uiresume(src);
end

% ======================================================================
function mark_center(ax, ctr)
% Black dot at the matchup pixel (local index ctr, both dims).
    hold(ax, 'on');
    plot(ax, ctr, ctr, 'o', 'MarkerSize', 6, ...
         'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'w', 'LineWidth', 0.5);
    hold(ax, 'off');
end

% ======================================================================
function diff_histogram(ax, D, ctr, histRange)
% Histogram of the (AMSR-E - MODIS) differences over the valid cutout pixels, binned
% and displayed on the fixed range [-histRange, +histRange] deg C. Dashed line at 0;
% solid red line at the matchup-pixel difference.
    if nargin < 4 || isempty(histRange), histRange = 2; end
    vals = D(~isnan(D));
    cla(ax);
    if isempty(vals)
        text(ax, 0.5, 0.5, 'no valid differences', 'Units', 'normalized', ...
             'HorizontalAlignment', 'center'); axis(ax, 'off'); return
    end
    histogram(ax, vals, 'BinLimits', [-histRange histRange], 'NumBins', 80, ...
              'FaceColor', [.4 .4 .4], 'EdgeColor', 'none');
    hold(ax, 'on');
    yl = ylim(ax);
    plot(ax, [0 0], yl, 'k--', 'LineWidth', 1);
    cd = D(ctr, ctr);
    if isfinite(cd)
        plot(ax, [cd cd], yl, 'r-', 'LineWidth', 1.5);
    end
    hold(ax, 'off');
    xlim(ax, [-histRange histRange]);
    xlabel(ax, 'AMSR-E - MODIS (\circC)', 'Interpreter', 'tex');
    ylabel(ax, 'count');
    title(ax, 'difference histogram');
    grid(ax, 'on');
end

% ======================================================================
function st = window_diff_stats(A, M, ctr, win)
% Statistics of the AMSR-E - MODIS difference over a win x win block centred on the
% matchup pixel (ctr), clamped to the cutout. Also counts valid AMSR-E / MODIS px.
    half = floor(win/2);
    [nr, nc] = size(A);
    r0 = max(1, ctr-half); r1 = min(nr, ctr+half);
    c0 = max(1, ctr-half); c1 = min(nc, ctr+half);
    As = A(r0:r1, c0:c1);
    Ms = M(r0:r1, c0:c1);
    Ds = As - Ms;
    gd = isfinite(Ds);
    st.nTot  = numel(Ds);
    st.nDiff = nnz(gd);
    st.nA    = nnz(isfinite(As));
    st.nM    = nnz(isfinite(Ms));
    dv = Ds(gd);
    if isempty(dv)
        st.meanD = NaN; st.medD = NaN; st.stdD = NaN;
    else
        st.meanD = mean(dv); st.medD = median(dv); st.stdD = std(dv);
    end
end

% ======================================================================
function s = orbit_line(hasOrbit, T, k)
% Header line for the whole-orbit AMSR-E - MODIS difference statistics.
    if hasOrbit && isfinite(T.orbit_diff_mean(k))
        s = sprintf(['whole orbit  A-M  (n=%d):   mean=%.3f   median=%.3f   ' ...
                     'std=%.3f  \\circC'], T.orbit_ndiff(k), T.orbit_diff_mean(k), ...
                    T.orbit_diff_med(k), T.orbit_diff_std(k));
    else
        s = 'whole orbit  A-M:   n/a  (rebuild to populate whole-orbit stats)';
    end
end

% ======================================================================
function v = get_meta(meta, field, dflt)
% Fetch meta.field, falling back to dflt when absent (older .mat files).
    if isstruct(meta) && isfield(meta, field) && ~isempty(meta.(field))
        v = meta.(field);
    else
        v = dflt;
    end
end

% ======================================================================
function c = safe_clim(c)
% Guarantee a strictly increasing 2-element colour limit.
    if numel(c) ~= 2 || any(~isfinite(c)) || c(2) <= c(1)
        if numel(c) == 2 && all(isfinite(c))
            m = mean(c);  c = [m - 0.5, m + 0.5];
        else
            c = [0 1];
        end
    end
end

% ======================================================================
function v = pctl(x, p)
% Percentile(s) p of x (NaNs ignored), no toolbox dependency. p may be a vector.
    x = sort(x(~isnan(x(:))));
    n = numel(x);
    if n == 0, v = nan(size(p)); return; end
    if n == 1, v = repmat(x, size(p)); return; end
    pos = ((1:n) - 0.5) / n * 100;
    v = interp1(pos, x, p, 'linear');
    v(p <= pos(1))   = x(1);
    v(p >= pos(end)) = x(end);
end

% ======================================================================
function cmap = diverging_map(m)
% Simple blue-white-red diverging colormap (no toolbox dependency).
    if nargin < 1, m = 256; end
    half = floor(m/2);
    up   = linspace(0, 1, half)';
    down = linspace(1, 0, m - half)';
    top    = [up, up, ones(half,1)];              % blue -> white
    bottom = [ones(m-half,1), down, down];        % white -> red
    cmap = [top; bottom];
end
