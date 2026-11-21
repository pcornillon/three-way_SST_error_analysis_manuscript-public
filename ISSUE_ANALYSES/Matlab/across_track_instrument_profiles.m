function R = across_track_instrument_profiles(varargin)
% ACROSS_TRACK_INSTRUMENT_PROFILES  Across-track bias and three-way sigma per instrument,
% with UNCONVOLVED (L2eqa) MODIS, for all matchups and for each of the six regions.
%
%   R = ACROSS_TRACK_INSTRUMENT_PROFILES() reads the filtered lonfix matchup table (D63,
%   D66 period) and replaces the convolved MODIS SST (conv_modis_sst_cs) with the L2eqa
%   MODIS SST at the matchup pixel (l2eqa_modis_sst), cool-skin corrected the same way
%   (Donlon 2002, dT = -0.14 - 0.30 exp(-w/3.7), w = l2eqa_amsre_wind_speed). The
%   matchup set is unchanged: the cascade and the 3-sigma clip were applied on the
%   convolved A - M, so this is the same matchups with a different MODIS value.
%
%   For each subset (all / day / night / each study year) and 8-px L2eqa column bin:
%     bias row   latitude-adjusted across-track profile b(x) from the two-way additive
%                fit d_ij ~ a_i + s_j (as ACROSS_TRACK_BIAS_SIGMA), of
%                  AMSR-E column: A - B     MODIS column: M - B     buoy column: A - M
%                A buoy's error cannot depend on where it falls in the satellite swath,
%                so the across-track structure of A - B is AMSR-E's and that of M - B is
%                MODIS's (each up to a constant). There is no buoy-only bias to show;
%                the buoy column carries the third difference, A - M = b_AB - b_MB.
%     sigma row  three-way sigma of AMSR-E, MODIS, buoy from the variances of the three
%                differences in the bin, raw (NOT latitude-adjusted, NOT de-biased
%                within the column), as ACROSS_TRACK_SIGMA_PROFILES.
%     sd row     sd(M - B) in the column bin, raw (no inversion, not latitude-adjusted),
%                the same panel content in every column of a figure (Peter, 2026-10-11).
%   Dotted black on the sd and sigma rows (Peter, 2026-10-11): the same quantity for all
%   matchups after subtracting each matchup's two-way fitted bias a(x) + s(row) from
%   each difference. Removing a(x) alone changes nothing within one column (it is
%   constant there); the change comes from s(row), the along-track / latitude term
%   that varies inside a column. Region titles read 'raw / bias removed'.
%   A bin is drawn only with >= 'MinCount' matchups (default 500).
%
%   'Modis' selects the MODIS value (default 'l2eqa'):
%     'l2eqa'  l2eqa_modis_sst, the L2eqa pixel at the matchup
%     '1km'    regridded_sst_center, the 1 km MR2019 pixel nearest the buoy (D58: the
%              1 km field from the same MR2019 product the convolved value is built
%              from; SST_In_center is not used). No distance cut: the cascade's 3x3
%              all-valid screen already forces a nearby pixel.
%   Both are cool-skin corrected as above. Figure and cache names carry '_1km' for '1km'.
%
%   Figures, in 'OutDir' (default ISSUE_ANALYSES/orbit_position_dependence), PNG + PDF:
%     across_track_instrument_profiles_l2eqa   3 x 3: bias / sd(M-B) / sigma x AMSR-E, MODIS, buoy
%     across_track_regions_amsre               3 x 6: bias / sd(M-B) / sigma x regions R1-R6
%     across_track_regions_modis               (same, MODIS)
%     across_track_regions_buoy                (same, buoy)
%   Regions are DEFINE_SIGMA_REGIONS on the lonfix orbit-position caches (D64), assigned
%   as in REGION_SEASON_THREE_WAY. The latitude adjustment is refitted within each region.
%
%   Caches R in ~/Dropbox/Data/MODIS_L2/three-way-analysis/lonfix/across_track_instrument_profiles.mat.
%
%   See also ACROSS_TRACK_BIAS_SIGMA, ACROSS_TRACK_SIGMA_PROFILES, DEFINE_SIGMA_REGIONS.

    p = inputParser;
    p.addParameter('MinCount', 500, @(x) isscalar(x) && x > 2);
    p.addParameter('Modis', 'l2eqa', @(x) any(strcmpi(x, {'l2eqa', '1km'})));
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'orbit_position_dependence'), @ischar);
    p.parse(varargin{:});  opt = p.Results;
    if strcmpi(opt.Modis, '1km')
        mcol = 'regridded_sst_center';  ftag = '_1km';  mlab = 'MODIS (1 km)';
    else
        mcol = 'l2eqa_modis_sst';  ftag = '';  mlab = 'MODIS (L2eqa)';
    end

    G = matchup_source('lonfix');
    file = G.derived('filtered');
    fprintf('Reading %s ...\n', file);
    T = read_matchup_table(file, {'l2eqa_col', 'l2eqa_row', 'l2eqa_amsre_sst', mcol, 'regridded_dist_km', ...
                                  'conv_modis_sst_cs', 'l2eqa_amsre_wind_speed', 'buoy_sst', ...
                                  'is_day', 'year', 'month'});
    dTcs = -0.14 - 0.30 .* exp(-double(T.l2eqa_amsre_wind_speed) ./ 3.7);
    A = double(T.l2eqa_amsre_sst);  B = double(T.buoy_sst);
    M = double(T.(mcol)) - dTcs;  dkm = double(T.regridded_dist_km);  Mc = double(T.conv_modis_sst_cs);
    col = double(T.l2eqa_col);  row = double(T.l2eqa_row);
    day = logical(T.is_day);  yr = double(T.year);  mo = double(T.month);
    clear T
    fprintf('rows %d; %s finite %d; mean(M - conv M) %.4f, sd %.4f degC\n', numel(A), mcol, ...
            nnz(isfinite(M)), mean(M - Mc, 'omitnan'), std(M - Mc, 'omitnan'));
    if strcmpi(opt.Modis, '1km')
        g1 = isfinite(M);
        fprintf('buoy-to-1km-pixel distance: median %.2f km, p90 %.2f, p99 %.2f\n', prctile(dkm(g1), [50 90 99]));
    end
    good = isfinite(A) & isfinite(M) & isfinite(B);
    A = A(good); M = M(good); B = B(good); col = col(good); row = row(good);
    day = day(good); yr = yr(good); mo = mo(good);
    N = numel(A);
    fprintf('finite triples %d\n', N);

    P.ColBin = 8;  P.RowBin = 64;  P.NAcross = 232;  P.NAlong = 4027;  P.MinCount = opt.MinCount;
    ci = floor(col / P.ColBin) + 1;  P.nCB = ceil(P.NAcross / P.ColBin);
    ri = floor(row / P.RowBin) + 1;  P.nRB = ceil(max(max(row) + 1, P.NAlong) / P.RowBin);
    P.x0 = (P.NAcross - 1) / 2;  P.xc = (((1:P.nCB)') - 0.5) * P.ColBin - 0.5;

    D = [A - M, A - B, M - B];
    sy = yr + (mo >= 9);  sylist = unique(sy)';

    % ---- regions ---------------------------------------------------------
    Rg = define_sigma_regions('DataDir', G.matDir, 'Plot', false, 'Save', false);
    g = Rg(1).grid;
    inGrid = ci >= 1 & ci <= g.nColBins & ri >= 1 & ri <= g.nRowBins;
    lin = nan(N, 1);  lin(inGrid) = sub2ind([g.nColBins g.nRowBins], ci(inGrid), ri(inGrid));
    reg = zeros(N, 1);
    for k = 1:numel(Rg), reg(inGrid & ismember(lin, find(Rg(k).mask))) = k; end
    fprintf('assigned to a region: %d of %d\n', nnz(reg > 0), N);

    % ---- profiles --------------------------------------------------------
    R.all = subset_set(D, ci, ri, true(N, 1), day, sy, sylist, P);
    for k = 1:numel(Rg)
        S = subset_set(D, ci, ri, reg == k, day, sy, sylist, P);
        S.name = Rg(k).name;  S.desc = Rg(k).desc;  S.branch = Rg(k).branch;
        R.reg(k) = S; %#ok<AGROW>
    end
    R.P = P;  R.N = N;  R.modis = mcol;  R.mlab = mlab;  R.ftag = ftag;

    print_summary('all matchups', R.all, P);
    for k = 1:numel(Rg), print_summary(sprintf('%s (%s)', Rg(k).name, Rg(k).branch), R.reg(k), P); end

    out = fullfile(G.matDir, ['across_track_instrument_profiles' ftag '.mat']);
    save(out, 'R');
    fprintf('saved %s\n', out);

    fig_instruments(R, opt.OutDir);
    inst = {'amsre', 'AMSR-E'; 'modis', mlab; 'buoy', 'Buoy'};
    for j = 1:3, fig_regions(R, j, [inst{j, 1} ftag], inst{j, 2}, opt.OutDir); end
end

% ======================================================================
function S = subset_set(D, ci, ri, base, day, sy, sylist, P)
    S.N = nnz(base);
    S.all   = one_profile(D(base, :), ci(base), ri(base), P);
    k = base & day;   S.day   = one_profile(D(k, :), ci(k), ri(k), P);  S.Nday = nnz(k);
    k = base & ~day;  S.night = one_profile(D(k, :), ci(k), ri(k), P);  S.Nnight = nnz(k);
    for u = 1:numel(sylist)
        k = base & sy == sylist(u);
        S.yr(u) = one_profile(D(k, :), ci(k), ri(k), P);
    end
end

function Q = one_profile(D, ci, ri, P)
% bias: latitude-adjusted b(x) of [A-B, M-B, A-M]; sig: three-way [A M B]; n: count
    sz = [P.nCB P.nRB];
    Q.n = accumarray(ci, 1, [P.nCB 1]);
    Q.ok = Q.n >= P.MinCount;
    Q.bias = nan(P.nCB, 3);  Q.sig = nan(P.nCB, 3);  Q.sdMB = nan(P.nCB, 1);
    Q.pooledSig = nan(1, 3);  Q.pooledSdMB = NaN;
    Q.sigDB = nan(P.nCB, 3);  Q.sdMBDB = nan(P.nCB, 1);  Q.pooledSigDB = nan(1, 3);  Q.pooledSdMBDB = NaN;
    if isempty(D), return; end
    Dr = D;                             % de-biased: minus the two-way fit a_i + s_j (fit is linear, so
                                        % the AM = AB - MB identity survives and the inversion stays valid)
    cnt = accumarray([ci ri], 1, sz);
    order = [2 3 1];                    % A-B, M-B, A-M
    for j = 1:3
        s1 = accumarray([ci ri], D(:, order(j)), sz);
        mn = s1 ./ cnt;  mn(cnt == 0) = NaN;
        [a, sr] = twoway_profile(mn, cnt);
        Dr(:, order(j)) = D(:, order(j)) - a(ci) - sr(ri)';
        a(~Q.ok) = NaN;
        w = Q.n;  gg = isfinite(a);
        a = a - sum(w(gg) .* a(gg)) / sum(w(gg));      % zero count-weighted mean (offset is not identifiable)
        Q.bias(:, j) = a;
    end
    for c = find(Q.ok)'
        V = var(D(ci == c, :), 0, 1);
        Q.sig(c, :) = tw(V);  Q.sdMB(c) = sqrt(V(3));
        V = var(Dr(ci == c, :), 0, 1);
        Q.sigDB(c, :) = tw(V);  Q.sdMBDB(c) = sqrt(V(3));
    end
    Q.pooledSig = tw(var(D, 0, 1));  Q.pooledSdMB = std(D(:, 3));
    Q.pooledSigDB = tw(var(Dr, 0, 1));  Q.pooledSdMBDB = std(Dr(:, 3));
end

function s = tw(V)
    v2 = 0.5 * [V(1) + V(2) - V(3), V(1) + V(3) - V(2), V(2) + V(3) - V(1)];
    v2(v2 < 0) = NaN;
    s = sqrt(v2);
end

% --- copied verbatim from MATCHUP_ORBIT_POSITION_MAP (via ACROSS_TRACK_BIAS_SIGMA) ---
function [a, s] = twoway_profile(Dm, W)
    [nC, nR] = size(Dm);
    D0 = Dm;  D0(W == 0) = 0;
    nCol = sum(W, 2);
    nRow = sum(W, 1);
    s = zeros(1, nR);
    a = zeros(nC, 1);
    for it = 1:200
        E = D0 - repmat(s, nC, 1);   E(W == 0) = 0;
        aNew = sum(E .* W, 2) ./ max(nCol, eps);
        F = D0 - repmat(aNew, 1, nR);  F(W == 0) = 0;
        s = sum(F .* W, 1) ./ max(nRow, eps);
        s = s - sum(s .* nRow) / max(sum(nRow), eps);
        if it > 1 && max(abs(aNew - a)) < 1e-9, a = aNew; break; end
        a = aNew;
    end
    a(nCol == 0) = NaN;
end

function print_summary(name, S, P)
    dn = P.xc - P.x0;
    fprintf('\n-- %s  N %d (day %d, night %d)\n', name, S.N, S.Nday, S.Nnight);
    lab = {'all', 'day', 'night'};  inst = {'A', 'M', 'B'};  bl = {'A-B', 'M-B', 'A-M'};
    for q = 1:3
        Q = S.(lab{q});
        if ~any(Q.ok), fprintf('   %-5s no column bin with >= %d\n', lab{q}, P.MinCount); continue; end
        fprintf('   %-5s bins %2d, |x| %3.0f-%3.0f px | pooled sig A %.4f M %.4f B %.4f\n', lab{q}, ...
                nnz(Q.ok), min(abs(dn(Q.ok))), max(abs(dn(Q.ok))), Q.pooledSig);
        for j = 1:3
            fprintf('         sig_%s min %.4f max %.4f   bias %s range %.4f\n', inst{j}, ...
                    min(Q.sig(:, j), [], 'omitnan'), max(Q.sig(:, j), [], 'omitnan'), bl{j}, ...
                    max(Q.bias(:, j)) - min(Q.bias(:, j)));
        end
    end
end

% ======================================================================
function draw(ax, S, fld, j, dn)
    hold(ax, 'on');  box(ax, 'on');  grid(ax, 'on');
    cY = [0.75 0.75 0.75];  cD = [0.85 0.37 0.0];  cN = [0.0 0.45 0.70];
    for u = 1:numel(S.yr), plot(ax, dn, S.yr(u).(fld)(:, j), '-', 'Color', cY, 'LineWidth', 0.6); end
    if any(S.day.ok) && any(S.night.ok)        % single-branch regions: day or night = all
        plot(ax, dn, S.day.(fld)(:, j),   '-', 'Color', cD, 'LineWidth', 1.4);
        plot(ax, dn, S.night.(fld)(:, j), '-', 'Color', cN, 'LineWidth', 1.4);
    end
    plot(ax, dn, S.all.(fld)(:, j),   'k-', 'LineWidth', 1.8);
    if isfield(S.all, [fld 'DB']), plot(ax, dn, S.all.([fld 'DB'])(:, j), 'k:', 'LineWidth', 1.8); end
    xline(ax, 0, 'k:');
    if strcmp(fld, 'bias'), yline(ax, 0, 'k:'); end
    xlim(ax, [-120 120]);
end

function add_legend(tl, ax, P)
    h = gobjects(5, 1);  hold(ax, 'on');
    h(1) = plot(ax, NaN, NaN, 'k-', 'LineWidth', 1.8);
    h(2) = plot(ax, NaN, NaN, '-', 'Color', [0.85 0.37 0.0], 'LineWidth', 1.4);
    h(3) = plot(ax, NaN, NaN, '-', 'Color', [0.0 0.45 0.70], 'LineWidth', 1.4);
    h(4) = plot(ax, NaN, NaN, '-', 'Color', [0.75 0.75 0.75], 'LineWidth', 0.6);
    h(5) = plot(ax, NaN, NaN, 'k:', 'LineWidth', 1.8);
    lg = legend(ax, h, {'all', 'day', 'night', 'study years (Sep-Aug)', ...
                'all, bias removed (two-way fit a(x) + s(row) subtracted per matchup)'}, 'NumColumns', 5);
    lg.Layout.Tile = 'south';
    xlabel(tl, sprintf(['across-track distance from nadir (L2eqa pixels; positive = higher l2eqa\\_col); ' ...
                        '8-px bins with < %d matchups not drawn'], P.MinCount));
end

function same_ylim(axs)
    yl = cell2mat(arrayfun(@(a) ylim(a), axs(:), 'UniformOutput', false));
    set(axs, 'YLim', [min(yl(:, 1)) max(yl(:, 2))]);
end

function fig_instruments(R, outDir)
    P = R.P;  dn = P.xc - P.x0;  S = R.all;  ml = R.mlab;
    f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 26 21]);
    tl = tiledlayout(f, 3, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    bt = {'AMSR-E: A - B', [ml ': M - B'], 'buoy column: A - M (no buoy-only bias exists)'};
    st = {'\sigma_{AMSR-E}', ['\sigma_{MODIS} ' strrep(ml, 'MODIS ', '')], '\sigma_{buoy}'};
    axB = gobjects(3, 1);  axD = gobjects(3, 1);  axS = gobjects(3, 1);
    for j = 1:3
        axB(j) = nexttile(tl, j);  draw(axB(j), S, 'bias', j, dn);
        title(axB(j), {bt{j}, 'latitude-adjusted bias b(x), zero mean'}, 'FontWeight', 'normal', 'FontSize', 9);
        axD(j) = nexttile(tl, j + 3);  draw(axD(j), S, 'sdMB', 1, dn);
        title(axD(j), {'sd(M - B), pairwise, no inversion', sprintf('pooled: %.4f, bias removed %.4f ^{\\circ}C', S.all.pooledSdMB, S.all.pooledSdMBDB)}, ...
              'FontWeight', 'normal', 'FontSize', 9);
        axS(j) = nexttile(tl, j + 6);  draw(axS(j), S, 'sig', j, dn);
        title(axS(j), {[st{j} ' (three-way)'], sprintf('pooled: %.4f, bias removed %.4f ^{\\circ}C', S.all.pooledSig(j), S.all.pooledSigDB(j))}, ...
              'FontWeight', 'normal', 'FontSize', 9);
    end
    ylabel(axB(1), 'bias (^{\circ}C)');  ylabel(axD(1), 'sd(M - B) (^{\circ}C)');  ylabel(axS(1), '\sigma (^{\circ}C)');
    same_ylim(axB);
    add_legend(tl, axS(3), P);
    title(tl, {sprintf('Across-track bias (top), sd(M - B) (middle), three-way \\sigma (bottom); %s, cool-skin corrected', ml), ...
               'lonfix filtered matchups, Sep 2002 - Aug 2011; sd and \sigma raw per column (not latitude-adjusted, not de-biased within the column)'}, ...
          'FontSize', 10);
    nm = ['across_track_instrument_profiles' R.ftag];
    if isempty(R.ftag), nm = [nm '_l2eqa']; end
    exportgraphics(f, fullfile(outDir, [nm '.png']), 'Resolution', 200);
    save_figure(f, outDir, nm, 'pdf');
end

function fig_regions(R, j, tag, iname, outDir)
    P = R.P;  dn = P.xc - P.x0;  nR = numel(R.reg);  ml = R.mlab;
    f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 36 20]);
    tl = tiledlayout(f, 3, nR, 'TileSpacing', 'compact', 'Padding', 'compact');
    bl = {'A - B', 'M - B', 'A - M (no buoy-only bias)'};
    axB = gobjects(nR, 1);  axD = gobjects(nR, 1);  axS = gobjects(nR, 1);
    for k = 1:nR
        S = R.reg(k);
        axB(k) = nexttile(tl, k);  draw(axB(k), S, 'bias', j, dn);
        title(axB(k), {sprintf('%s, %s', S.name, S.branch), sprintf('N = %d', S.N)}, ...
              'FontWeight', 'normal', 'FontSize', 9);
        axD(k) = nexttile(tl, k + nR);  draw(axD(k), S, 'sdMB', 1, dn);
        title(axD(k), sprintf('sd(M - B) %.4f / %.4f ^{\\circ}C', S.all.pooledSdMB, S.all.pooledSdMBDB), 'FontWeight', 'normal', 'FontSize', 9);
        axS(k) = nexttile(tl, k + 2 * nR);  draw(axS(k), S, 'sig', j, dn);
        title(axS(k), sprintf('\\sigma %.4f / %.4f ^{\\circ}C', S.all.pooledSig(j), S.all.pooledSigDB(j)), ...
              'FontWeight', 'normal', 'FontSize', 9);
    end
    ylabel(axB(1), {['bias ' bl{j}], '(^{\circ}C)'});  ylabel(axD(1), {'sd(M - B)', '(^{\circ}C)'});
    ylabel(axS(1), {['\sigma ' iname], '(^{\circ}C)'});
    same_ylim(axB);  same_ylim(axD);  same_ylim(axS);
    add_legend(tl, axS(nR), P);
    title(tl, {sprintf('%s by region: latitude-adjusted bias %s (top), sd(M - B) (middle), three-way \\sigma (bottom)', iname, bl{j}), ...
               sprintf('lonfix filtered matchups, Sep 2002 - Aug 2011; %s, cool-skin corrected; latitude fit within each region; sd and \\sigma raw per column', ml)}, ...
          'FontSize', 10);
    exportgraphics(f, fullfile(outDir, sprintf('across_track_regions_%s.png', tag)), 'Resolution', 200);
    save_figure(f, outDir, sprintf('across_track_regions_%s', tag), 'pdf');
end
