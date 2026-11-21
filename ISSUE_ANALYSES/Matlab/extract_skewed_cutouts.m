function T = extract_skewed_cutouts(varargin)
% EXTRACT_SKEWED_CUTOUTS  Build 65x65 SST cutouts around >3-sigma AMSR-E-minus-MODIS matchups.
%
%   Purpose (Section 7.1 "skewed AMSR-E - MODIS differences" case studies):
%   sample matchups from the heavy tails of the AMSR-E-minus-convolved-MODIS
%   difference distribution, and pull the surrounding AMSR-E and convolved-MODIS
%   SST fields from the L2eqa orbit archive so the physical cause of each outlier
%   (unresolved cloud, RFI, rain, representativeness, ...) can be inspected.
%
%   T = EXTRACT_SKEWED_CUTOUTS() builds a 100-row table:
%     rows 1..50   : matchups with (A - M_cs) >  mu + 3*sigma   (positive tail)
%     rows 51..100 : matchups with (A - M_cs) <  mu - 3*sigma   (negative tail)
%   where A = l2eqa AMSR-E SST, M_cs = cool-skin-corrected convolved MODIS SST,
%   and mu, sigma are the mean and standard deviation of (A - M_cs) over the full
%   pre-clip matchup table (the N=2,959,813 distribution of manuscript Fig. 1).
%   Each row carries every column of the source matchup table plus:
%       tail          "pos" | "neg"
%       sel_diff      the (A - M_cs) value used for selection (deg C)
%       amsre_cutout  65x65 double, AMSR-E SST field   (amsreSST_on_modis)
%       modis_cutout  65x65 double, convolved MODIS SST field (modis_rss)
%   centred on the matchup pixel, NaN-padded at orbit edges. The table and a
%   metadata struct are saved to skewed_3sigma_cutouts.mat in
%   ~/Dropbox/Data/MODIS_L2/three-way-analysis/ (not in the repo).
%
%   IMPORTANT design choices (verified against the data, 2026-07-20):
%   * Source is the PRE-CLIP matchup table (matchups_preclip.parquet). The
%     post-clip matchups_filtered.parquet has ZERO points beyond 3-sigma by
%     construction of the iterative clip, so it cannot supply tail samples.
%   * Selection uses the cool-skin-corrected difference (A - M_cs), i.e. the same
%     residual the manuscript clips and plots. The DISPLAYED field difference
%     (amsre_cutout - modis_cutout) is the raw AMSR-E minus raw convolved-MODIS
%     from the orbit files (no cool-skin term); the cool-skin correction is a
%     small wind-dependent offset that does not matter for spotting cloud/RFI
%     structure in the fields.
%   * Sampling is restricted to Year (default 2004), the year whose orbit archive
%     the task points at; 2004 holds 1711 positive and 422 negative >3-sigma
%     matchups, ample for 50 each. Other years are present in the archive too.
%   * Orbit field access: field(l2eqa_col+1, l2eqa_row+1) on the [232 x 4027]
%     ([across-track x along-track]) grid; table row/col are 0-based.
%
%   Name/Value options:
%     'Display'    false        If true, step through the 100 cases one-by-one
%                               (loads the saved .mat if present). Do NOT enable
%                               this in a batch/-batch run.
%     'Year'       2004         Year to sample from.
%     'Nsigma'     3            Tail threshold in standard deviations.
%     'NPerTail'   50           Number of matchups per tail.
%     'HalfWidth'  32           Cutout half-width; window is (2*HalfWidth+1)^2 = 65x65.
%     'ClipPct'    5            Display colour range: each panel floats independently
%                               on its own [ClipPct, 100-ClipPct] percentile range
%                               (per cent); the difference panel uses a symmetric
%                               version of the same percentile clip.
%     'Seed'       0            RNG seed for the random tail sampling (reproducible).
%     'Rebuild'    false        Rebuild even if the output .mat already exists.
%     'PreclipFile' <default>   Path to matchups_preclip.parquet.
%     'ArchiveRoot' <default>   Root of the AQUA RSS orbit .mat archive.
%     'OutFile'    <default>    Output .mat path.
%
%   Examples:
%     extract_skewed_cutouts;                       % build + save (batch-safe)
%     extract_skewed_cutouts('Display', true);      % interactive stepping
%
%   See also the reproduce-tables toolset in
%   ISSUE_ANALYSES/Matlab/.

    matDir = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');
    if ~isfolder(matDir), mkdir(matDir); end   % .mat outputs live in Dropbox, not the repo

    p = inputParser;
    p.addParameter('Display',   false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Year',      2004,  @(x) isscalar(x));
    p.addParameter('Nsigma',    3,     @(x) isscalar(x) && x > 0);
    p.addParameter('NPerTail',  50,    @(x) isscalar(x) && x > 0);
    p.addParameter('HalfWidth', 32,    @(x) isscalar(x) && x >= 1);
    p.addParameter('ClipPct',   5,     @(x) isscalar(x) && x >= 0 && x < 50);
    p.addParameter('Seed',      0,     @(x) isscalar(x));
    p.addParameter('Rebuild',   false, @(x) islogical(x) || isnumeric(x));
    p.addParameter('PreclipFile', ...
        '/Users/petercornillon/Dropbox/Data/MODIS_L2/matchups_v2/matchups_preclip.parquet', @ischar);
    p.addParameter('ArchiveRoot', '/Volumes/MODIS_L2_Orbits/AQUA/RSS_Orbits', @ischar);
    p.addParameter('OutFile', fullfile(matDir, 'skewed_3sigma_cutouts.mat'), @ischar);
    p.parse(varargin{:});
    opt = p.Results;
    hw  = opt.HalfWidth;

    % ---- Fast path: display an already-built table -----------------------
    if opt.Display && ~opt.Rebuild && isfile(opt.OutFile)
        S = load(opt.OutFile, 'T', 'meta');
        T = S.T;
        display_cases(T, S.meta, hw, opt.ClipPct);
        return
    end

    % ---- Load the pre-clip matchup table ---------------------------------
    if ~isfile(opt.PreclipFile)
        error('extract_skewed_cutouts:noPreclip', ...
              ['Pre-clip table not found: %s\n' ...
               'Build it first with build_preclip_matchups.m (in the ' ...
               'Reproduce_manuscript_tables/Matlab toolset).'], opt.PreclipFile);
    end
    fprintf('Loading pre-clip matchups: %s\n', opt.PreclipFile);
    Tp = parquetread(opt.PreclipFile);

    % ---- Selection statistics on the full pre-clip distribution ----------
    d     = Tp.l2eqa_amsre_sst - Tp.conv_modis_sst_cs;   % A - M_cs (manuscript residual)
    mu    = mean(d, 'omitnan');
    sigma = std(d, 'omitnan');
    thrPos = mu + opt.Nsigma * sigma;
    thrNeg = mu - opt.Nsigma * sigma;
    fprintf('A - M_cs over pre-clip: mu=%.4f  sigma=%.4f  (+%dsig=%.4f, -%dsig=%.4f)\n', ...
            mu, sigma, opt.Nsigma, thrPos, opt.Nsigma, thrNeg);

    inYear = (Tp.year == opt.Year);
    posIdx = find(inYear & d > thrPos);
    negIdx = find(inYear & d < thrNeg);
    fprintf('Year %d: %d positive-tail and %d negative-tail candidates.\n', ...
            opt.Year, numel(posIdx), numel(negIdx));
    if numel(posIdx) < opt.NPerTail || numel(negIdx) < opt.NPerTail
        error('extract_skewed_cutouts:tooFew', ...
              'Not enough tail matchups in %d (need %d each; have %d/%d).', ...
              opt.Year, opt.NPerTail, numel(posIdx), numel(negIdx));
    end

    % ---- Random sample of each tail (reproducible) -----------------------
    rng(opt.Seed);
    posSel = posIdx(randperm(numel(posIdx), opt.NPerTail));
    negSel = negIdx(randperm(numel(negIdx), opt.NPerTail));
    % Order within each tail by magnitude (most extreme first) for tidy stepping.
    [~, op] = sort(d(posSel), 'descend'); posSel = posSel(op);
    [~, on] = sort(d(negSel), 'ascend');  negSel = negSel(on);
    selIdx  = [posSel; negSel];

    T = Tp(selIdx, :);
    T.tail     = [repmat("pos", opt.NPerTail, 1); repmat("neg", opt.NPerTail, 1)];
    T.sel_diff = d(selIdx);

    % ---- Extract cutouts from the orbit archive --------------------------
    n = 2*hw + 1;
    amsreCut = cell(height(T), 1);
    modisCut = cell(height(T), 1);
    orbitCache = containers.Map('KeyType', 'char', 'ValueType', 'any');
    nMissing = 0;

    for r = 1:height(T)
        matf = orbitname_to_matfile(char(T.orbit_name(r)), opt.ArchiveRoot);
        if isKey(orbitCache, matf)
            O = orbitCache(matf);
        elseif isfile(matf)
            O = load(matf, 'amsreSST_on_modis', 'modis_rss');
            orbitCache(matf) = O;
        else
            warning('extract_skewed_cutouts:missingOrbit', 'Orbit file not found: %s', matf);
            amsreCut{r} = nan(n); modisCut{r} = nan(n);
            nMissing = nMissing + 1;
            continue
        end
        ci = T.l2eqa_col(r) + 1;   % dim 1 (across-track, 232)
        cj = T.l2eqa_row(r) + 1;   % dim 2 (along-track, 4027)
        amsreCut{r} = padded_cutout(O.amsreSST_on_modis, ci, cj, hw);
        modisCut{r} = padded_cutout(O.modis_rss,        ci, cj, hw);
        if mod(r, 20) == 0, fprintf('  ...%d/%d cutouts\n', r, height(T)); end
    end
    T.amsre_cutout = amsreCut;
    T.modis_cutout = modisCut;

    meta = struct('created_from', opt.PreclipFile, 'archive', opt.ArchiveRoot, ...
                  'year', opt.Year, 'nsigma', opt.Nsigma, 'nPerTail', opt.NPerTail, ...
                  'halfwidth', hw, 'window', n, 'seed', opt.Seed, ...
                  'mu', mu, 'sigma', sigma, 'thrPos', thrPos, 'thrNeg', thrNeg, ...
                  'nCandPos', numel(posIdx), 'nCandNeg', numel(negIdx), ...
                  'nMissingOrbits', nMissing, ...
                  'amsre_field', 'amsreSST_on_modis', 'modis_field', 'modis_rss', ...
                  'note', ['Selection uses A - cool-skin-corrected convolved MODIS; ' ...
                           'cutout fields are raw AMSR-E and raw convolved MODIS from orbit files.']);

    save(opt.OutFile, 'T', 'meta', '-v7.3');
    fprintf('Saved %d rows (%d pos, %d neg; %d missing orbits) to:\n  %s\n', ...
            height(T), opt.NPerTail, opt.NPerTail, nMissing, opt.OutFile);

    if opt.Display
        display_cases(T, meta, hw, opt.ClipPct);
    end
end

% ======================================================================
function matf = orbitname_to_matfile(orbitName, archiveRoot)
% Map a matchup 'orbit_name' (MODIS .nc4) to the AQUA RSS orbit .mat path.
%   AQUA_MODIS_orbit_008836_20040101T002530_L2_SST-URI_24-2.nc4
%     -> <root>/2004/01/AQUA_RSS_orbit_008836_20040101T002530.mat
    tok = regexp(orbitName, 'orbit_(\d+)_(\d{8}T\d{6})', 'tokens', 'once');
    if isempty(tok)
        error('extract_skewed_cutouts:badOrbitName', ...
              'Cannot parse orbit number/time from: %s', orbitName);
    end
    onum = tok{1};  dt = tok{2};
    yr = dt(1:4);   mo = dt(5:6);
    matf = fullfile(archiveRoot, yr, mo, sprintf('AQUA_RSS_orbit_%s_%s.mat', onum, dt));
end

% ======================================================================
function out = padded_cutout(field, ci, cj, hw)
% (2*hw+1) x (2*hw+1) window of FIELD centred on (ci,cj), NaN-padded at edges.
    n = 2*hw + 1;
    out = nan(n, n);
    [d1, d2] = size(field);
    r1 = ci - hw; r2 = ci + hw;   % dim 1
    c1 = cj - hw; c2 = cj + hw;   % dim 2
    sr1 = max(1, r1); sr2 = min(d1, r2);
    sc1 = max(1, c1); sc2 = min(d2, c2);
    if sr1 > sr2 || sc1 > sc2, return; end   % center off-grid: all NaN
    or1 = sr1 - r1 + 1; or2 = or1 + (sr2 - sr1);
    oc1 = sc1 - c1 + 1; oc2 = oc1 + (sc2 - sc1);
    out(or1:or2, oc1:oc2) = field(sr1:sr2, sc1:sc2);
end

% ======================================================================
function display_cases(T, meta, hw, clipPct) %#ok<INUSL>
% Step through the 100 cases in a 2x2 layout:
%   top-left  AMSR-E SST      top-right  convolved MODIS SST
%   bot-left  AMSR-E - MODIS  bot-right  histogram of that difference
% Each SST panel floats INDEPENDENTLY on its own [clipPct, 100-clipPct] percentile
% colour range; the difference panel uses a symmetric version of the same clip (so
% 0 stays white on the diverging map). A black dot marks the matchup pixel in the
% three field panels; the histogram marks 0 and the matchup-pixel difference.
%
% Navigation uses a key-press callback (WindowKeyPressFcn) plus uiwait/uiresume
% rather than waitforbuttonpress. waitforbuttonpress only registers keys when the
% FIGURE has keyboard focus; if you type into the Command Window (where MATLAB
% shows "Busy") nothing happens. Here figure(fig) is called each step so the
% window grabs focus automatically, and keys are captured by the callback.
%
%   Keys: space / n / right-arrow  -> next
%         p / left-arrow           -> previous
%         k                        -> drop to the command line, then advance
%         q / ESC                  -> quit
    if nargin < 4 || isempty(clipPct), clipPct = 5; end
    plo = clipPct;  phi = 100 - clipPct;
    N = height(T);
    fig = figure('Name', 'Skewed >3sigma cutouts', 'Color', 'w', ...
                 'Position', [100 100 980 820]);
    divmap = diverging_map(256);

    % Key handling: the callback stashes the pressed key and releases uiwait.
    setappdata(fig, 'lastKey', '');
    fig.WindowKeyPressFcn = @(src,evt) key_cb(src, evt);

    fprintf(['Stepping through %d cases (colour range = %g-%g percentile per panel).\n' ...
             'Click the figure if needed, then use keys: space/n/-> next, ' ...
             'p/<- prev, k keyboard, q quit.\n'], N, plo, phi);
    k = 1;
    while ishghandle(fig) && k >= 1 && k <= N
        A = T.amsre_cutout{k};  M = T.modis_cutout{k};  D = A - M;
        ctr = floor(size(A,1)/2) + 1;   % matchup pixel: centre of the cutout
        climA = safe_clim(pctl(A, [plo phi]));      % each panel floats separately
        climM = safe_clim(pctl(M, [plo phi]));
        dq = pctl(D, [plo phi]);  dm = max(abs(dq));
        if ~isfinite(dm) || dm == 0, dm = 1; end
        climD = [-dm dm];
        clf(fig);

        ax1 = subplot(2,2,1);
        imagesc(A, 'AlphaData', ~isnan(A)); set(ax1,'Color',[.85 .85 .85]);
        axis(ax1,'image'); clim(ax1, climA); colormap(ax1, parula); colorbar(ax1);
        mark_center(ax1, ctr);
        title(ax1, 'AMSR-E SST');

        ax2 = subplot(2,2,2);
        imagesc(M, 'AlphaData', ~isnan(M)); set(ax2,'Color',[.85 .85 .85]);
        axis(ax2,'image'); clim(ax2, climM); colormap(ax2, parula); colorbar(ax2);
        mark_center(ax2, ctr);
        title(ax2, 'convolved MODIS SST');

        ax3 = subplot(2,2,3);
        imagesc(D, 'AlphaData', ~isnan(D)); set(ax3,'Color',[.85 .85 .85]);
        axis(ax3,'image'); clim(ax3, climD); colormap(ax3, divmap); colorbar(ax3);
        mark_center(ax3, ctr);
        title(ax3, 'AMSR-E - MODIS');

        ax4 = subplot(2,2,4);
        diff_histogram(ax4, D, ctr);
        
        onm = strrep(char(T.orbit_name(k)), '_', '\_');   % escape underscores for tex
        sgtitle(sprintf(['case %d/%d   tail=%s   sel\\_diff=%.2f\\circC   ' ...
                         'lat=%.2f lon=%.2f   %s'], ...
                 k, N, T.tail(k), T.sel_diff(k), T.l2eqa_lat(k), T.l2eqa_lon(k), onm), ...
                 'Interpreter','tex');

        % Wait for a key. figure(fig) pulls the window to the front and gives it
        % keyboard focus so the callback actually fires.
        setappdata(fig, 'lastKey', '');
        figure(fig);
        uiwait(fig);
        if ~ishghandle(fig), break; end     % window closed while waiting
        ch = getappdata(fig, 'lastKey');
        switch ch
            case {'q', 'escape'}
                break
            case {'p', 'leftarrow', 'uparrow'}
                k = max(1, k - 1);
            case 'k'                % drop to the command line, then advance
                fprintf(['[case %d/%d] keyboard mode: A, M, D and row T(%d,:) are in ' ...
                         'scope. Type dbcont (or return) to resume.\n'], k, N, k);
                keyboard
                k = k + 1;
            otherwise               % space, n, right-arrow, down-arrow, anything else
                k = k + 1;
        end
    end
    if ishghandle(fig), close(fig); end
end

% ======================================================================
function diff_histogram(ax, D, ctr)
% Histogram of the (AMSR-E - MODIS) differences over the valid cutout pixels.
% Dashed line at 0; solid line at the matchup-pixel difference.
    vals = D(~isnan(D));
    cla(ax);
    if isempty(vals)
        text(ax, 0.5, 0.5, 'no valid differences', 'Units', 'normalized', ...
             'HorizontalAlignment', 'center'); axis(ax, 'off'); return
    end
    histogram(ax, vals, 'FaceColor', [.4 .4 .4], 'EdgeColor', 'none');
    hold(ax, 'on');
    yl = ylim(ax);
    plot(ax, [0 0], yl, 'k--', 'LineWidth', 1);
    cd = D(ctr, ctr);
    if isfinite(cd)
        plot(ax, [cd cd], yl, 'r-', 'LineWidth', 1.5);
    end
    hold(ax, 'off');
    xlabel(ax, 'AMSR-E - MODIS (\circC)', 'Interpreter', 'tex');
    ylabel(ax, 'count');
    title(ax, 'difference histogram');
    grid(ax, 'on');
end

% ======================================================================
function key_cb(src, evt)
% WindowKeyPressFcn callback: record the key name and release uiwait.
    setappdata(src, 'lastKey', evt.Key);   % 'space','leftarrow','escape','q',...
    uiresume(src);
end

% ======================================================================
function mark_center(ax, ctr)
% Black dot at the matchup pixel (always the cutout centre, ctr = hw+1).
    hold(ax, 'on');
    plot(ax, ctr, ctr, 'o', 'MarkerSize', 6, ...
         'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'w', 'LineWidth', 0.5);
    hold(ax, 'off');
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
