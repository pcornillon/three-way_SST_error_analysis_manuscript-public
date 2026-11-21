function R = appendix_region_sigma_profiles(varargin)
% APPENDIX_REGION_SIGMA_PROFILES  Appendix candidate (Peter, 2026-10-11 P12): three-way sigma
% against across-track position for each of the six regions, with MODIS as the convolved
% field (the manuscript's M, solid), as the L2eqa 10 km average (dashed) and, for comparison
% only (Peter, 2026-10-12), as the 1 km pixel nearest the buoy (dash-dot).
%
%   Rows: sigma_AMSR-E, sigma_MODIS, sigma_buoy. Columns: R1-R6 (DEFINE_SIGMA_REGIONS on the
%   lonfix caches, D64). All matchups of each region; 8-px L2eqa column bins with >= 500
%   matchups; raw per-column three-way sigma (not latitude-adjusted). All three MODIS fields are
%   cool-skin corrected (1 km: regridded_sst_center, D58); the y axis is fixed at 0-0.6 degC so
%   the instruments can be compared; the matchups and the 3-sigma clip are the manuscript's (filtered
%   lonfix table, D66), so every matchup has passed the 3x3 all-valid L2eqa screen.
%
%   Two checks, printed and drawn in a second (diagnostic) figure:
%     swath side  sign of d(longitude)/d(l2eqa_col) on daytime (ascending, northbound)
%                 matchups within 30 deg of the equator, per orbit: positive means higher
%                 l2eqa_col is EAST, i.e. the right-hand side of a northbound track.
%     1 km cloud  the same profiles restricted to matchups whose 9x9 1 km regridded_sst block
%                 around the buoy is complete (81 valid), from the raw per-year files
%                 ('CloudCheck', default true). Tests whether the MODIS U is sub-cell cloud.
%
%   Writes appendix_region_sigma_profiles.pdf/.png and
%   appendix_region_sigma_profiles_complete9x9.pdf/.png to 'OutDir'
%   (default ISSUE_ANALYSES/orbit_position_dependence).
%   'Generation' picks the matchups (default 'lonfix'; 'pcmask' for Task #48). 'PaperFile'
%   defaults to LATEX/figures -- pass another path, or '', when not installing.
%   'Strata' 'orbit' (default, the regions above) or 'latitude' (Task #53, D77): columns are
%   the l2eqa_lat bands between 'LatEdges' (default [-70 -40 -15 15 40 80]), day and night
%   pooled.

    p = inputParser;
    p.addParameter('MinCount', 500, @isscalar);
    p.addParameter('CloudCheck', true, @islogical);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'orbit_position_dependence'), @ischar);
    p.addParameter('PaperFile', fullfile('LATEX', 'figures', 'region_sigma_across_track'), @ischar);
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));   % Task #48
    p.addParameter('Strata', 'orbit', @(x) any(strcmp(x, {'orbit', 'latitude'})));   % Task #53
    p.addParameter('LatEdges', [-70 -40 -15 15 40 80], @isnumeric);
    p.addParameter('Bootstrap', 200, @isscalar);   % LOG P787: whole-orbit bootstrap SD per bin, 0 = none
    p.parse(varargin{:});  opt = p.Results;
    G = matchup_source(char(opt.Generation));

    T = read_matchup_table(G.derived('filtered'), {'orbit_number', 'l2eqa_row', 'l2eqa_col', ...
        'buoy_time_unix', 'buoy_sst', 'regridded_sst_center', 'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
        'l2eqa_modis_sst', 'l2eqa_amsre_wind_speed', 'l2eqa_lon', 'l2eqa_lat', 'is_day', 'year'});
    N = height(T);
    dT = -0.14 - 0.30 .* exp(-double(T.l2eqa_amsre_wind_speed) ./ 3.7);
    A = double(T.l2eqa_amsre_sst);  B = double(T.buoy_sst);
    Mc = double(T.conv_modis_sst_cs);  Me = double(T.l2eqa_modis_sst) - dT;
    M1 = double(T.regridded_sst_center) - dT;
    col = double(T.l2eqa_col);  row = double(T.l2eqa_row);

    % ---- swath side ------------------------------------------------------------
    k = logical(T.is_day) & abs(double(T.l2eqa_lat)) < 30;
    [orb, ~, io] = unique(double(T.orbit_number(k)));
    lon = double(T.l2eqa_lon(k));  c = col(k);
    sl = nan(numel(orb), 1);
    for o = 1:numel(orb)
        w = io == o;
        if nnz(w) < 5 || range(c(w)) < 40, continue; end
        lw = unwrap(deg2rad(lon(w))) * 180 / pi;
        q = polyfit(c(w), lw, 1);  sl(o) = q(1);
    end
    fprintf('swath side: %d day orbits usable; d(lon)/d(col) > 0 in %.1f %%, median %.4f deg/px\n', ...
            nnz(isfinite(sl)), 100 * mean(sl(isfinite(sl)) > 0), median(sl, 'omitnan'));
    R.swathSlope = sl;

    % ---- regions -------------------------------------------------------------------
    if strcmp(opt.Strata, 'latitude')
        e = opt.LatEdges;  hs = @(x) sprintf('%d°%s', abs(x), char('S' * (x < 0) + 'N' * (x > 0)));
        Rg = struct('name', arrayfun(@(k) [hs(e(k)) '–' hs(e(k+1))], 1:numel(e) - 1, 'UniformOutput', false), ...
                    'branch', '');
        reg = discretize(double(T.l2eqa_lat), e);  reg(isnan(reg)) = 0;
    else
        Rg = define_sigma_regions('DataDir', G.matDir, 'Plot', false, 'Save', false);  g = Rg(1).grid;
        ci = floor(col / g.colBin) + 1;  ri = floor(row / g.rowBin) + 1;
        inG = ci >= 1 & ci <= g.nColBins & ri >= 1 & ri <= g.nRowBins;
        lin = nan(N, 1);  lin(inG) = sub2ind([g.nColBins g.nRowBins], ci(inG), ri(inG));
        reg = zeros(N, 1);
        for kk = 1:numel(Rg), reg(inG & ismember(lin, find(Rg(kk).mask))) = kk; end
    end
    P.nCB = 29;  P.dn = (((1:P.nCB)') - 0.5) * 8 - 0.5 - 115.5;  P.MinCount = opt.MinCount;
    P.nBoot = opt.Bootstrap;  P.orb = double(T.orbit_number);
    cb = floor(col / 8) + 1;

    good = isfinite(A) & isfinite(B) & isfinite(Mc) & isfinite(Me);
    fprintf('matchups with all of A, B, Mc, Me finite: %d; of those, 1 km M1 not finite: %d\n', nnz(good), nnz(good & ~isfinite(M1)));
    good = good & isfinite(M1);
    R.all = profiles(A, Mc, Me, M1, B, cb, reg, good, P, Rg);
    print_profiles('all filtered matchups', R.all, Rg);
    make_figure(R.all, P, Rg, opt.OutDir, 'appendix_region_sigma_profiles', ...
                'Three-way \sigma against across-track position, by region', G.name);
    if ~isempty(opt.PaperFile)   % manuscript copy: no figure title (the caption carries it)
        [pd, pn] = fileparts(opt.PaperFile);
        make_figure(R.all, P, Rg, pd, pn, '', G.name);
    end

    % ---- 1 km cloud check ------------------------------------------------------------
    if opt.CloudCheck
        key = [double(T.orbit_number) row col double(T.buoy_time_unix) ...
               round(B * 1e4) round(double(T.regridded_sst_center) * 1e4)];
        nv = zeros(N, 1);
        for y = unique(double(T.year))'
            f = fullfile(G.dataDir, sprintf('matchups_%d.parquet', y));
            Rw = parquetread(f, 'SelectedVariableNames', {'orbit_number', 'l2eqa_row', 'l2eqa_col', ...
                             'buoy_time_unix', 'buoy_sst', 'regridded_sst_center'});
            kr = [double(Rw.orbit_number) double(Rw.l2eqa_row) double(Rw.l2eqa_col) double(Rw.buoy_time_unix) ...
                  round(double(Rw.buoy_sst) * 1e4) round(double(Rw.regridded_sst_center) * 1e4)];
            [hit, loc] = ismember(kr, key, 'rows');
            ds = parquetDatastore(f, 'SelectedVariableNames', {'regridded_sst_9x9'}, 'ReadSize', 'rowgroup');
            r = 0;
            while hasdata(ds)
                cc = read(ds).regridded_sst_9x9;  m = numel(cc);
                for i = find(hit(r+1:r+m))'
                    x = cc{i};
                    if numel(x) == 81, nv(loc(r+i)) = nnz(isfinite(x)); end
                end
                r = r + m;
            end
            fprintf('%d: joined %d\n', y, nnz(hit));
        end
        full9 = good & nv == 81;
        fprintf('complete 9x9 blocks: %d of %d (%.1f %%)\n', nnz(full9), nnz(good), 100 * nnz(full9) / nnz(good));
        R.full9 = profiles(A, Mc, Me, M1, B, cb, reg, full9, P, Rg);
        print_profiles('complete 9x9 1 km blocks only', R.full9, Rg);
        make_figure(R.full9, P, Rg, opt.OutDir, 'appendix_region_sigma_profiles_complete9x9', ...
                    'DIAGNOSTIC: as the appendix candidate, matchups with a complete 9x9 1 km block only', G.name);
    end
    save(fullfile(G.matDir, 'appendix_region_sigma_profiles.mat'), 'R', 'P');
end

% ======================================================================
function Q = profiles(A, Mc, Me, M1, B, cb, reg, use, P, Rg)
    for k = 1:numel(Rg)
        w = use & reg == k;
        Q(k).N = nnz(w); %#ok<AGROW>
        Q(k).n = accumarray(cb(w), 1, [P.nCB 1]);
        Q(k).sc = nan(P.nCB, 3);  Q(k).se = nan(P.nCB, 3);  Q(k).s1 = nan(P.nCB, 3);
        Q(k).ec = zeros(P.nCB, 3);  Q(k).ee = zeros(P.nCB, 3);  Q(k).e1 = zeros(P.nCB, 3);
        for c = find(Q(k).n >= P.MinCount)'
            v = w & cb == c;
            Q(k).sc(c, :) = tw(A(v), Mc(v), B(v));
            Q(k).se(c, :) = tw(A(v), Me(v), B(v));
            Q(k).s1(c, :) = tw(A(v), M1(v), B(v));
            if P.nBoot > 0   % +-1 whole-orbit bootstrap SD (LOG P787)
                Q(k).ec(c, :) = cluster_bootstrap_sigma(A(v), Mc(v), B(v), P.orb(v), P.nBoot);
                Q(k).ee(c, :) = cluster_bootstrap_sigma(A(v), Me(v), B(v), P.orb(v), P.nBoot);
                Q(k).e1(c, :) = cluster_bootstrap_sigma(A(v), M1(v), B(v), P.orb(v), P.nBoot);
            end
        end
        Q(k).pc = tw(A(w), Mc(w), B(w));  Q(k).pe = tw(A(w), Me(w), B(w));  Q(k).p1 = tw(A(w), M1(w), B(w));
    end
end

function s = tw(A, M, B)
    V = [var(A - M), var(A - B), var(M - B)];
    v2 = 0.5 * [V(1) + V(2) - V(3), V(1) + V(3) - V(2), V(2) + V(3) - V(1)];
    v2(v2 < 0) = NaN;  s = sqrt(v2);
end

function print_profiles(name, Q, Rg)
    fprintf('\n-- %s: pooled sigma A / M / B, convolved | L2eqa | 1 km; sigma_M min-max over column bins\n', name);
    for k = 1:numel(Rg)
        fprintf('%s N %7d | conv %.4f %.4f %.4f | L2eqa %.4f %.4f %.4f | 1km %.4f %.4f %.4f | sigM conv %.4f-%.4f L2eqa %.4f-%.4f 1km %.4f-%.4f\n', ...
            Rg(k).name, Q(k).N, Q(k).pc, Q(k).pe, Q(k).p1, min(Q(k).sc(:, 2)), max(Q(k).sc(:, 2)), ...
            min(Q(k).se(:, 2)), max(Q(k).se(:, 2)), min(Q(k).s1(:, 2)), max(Q(k).s1(:, 2)));
    end
    mx = max(cell2mat(arrayfun(@(q) max([q.sc; q.se; q.s1], [], 1), Q(:), 'UniformOutput', false)), [], 1);
    fprintf('largest per-bin sigma A / M / B over all regions and fields: %.4f %.4f %.4f (axis top 0.6)\n', mx);
end

function make_figure(Q, P, Rg, outDir, name, ttl, gen)
    nR = numel(Rg);
    f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 34 19]);
    tl = tiledlayout(f, 3, nR, 'TileSpacing', 'compact', 'Padding', 'compact');
    rl = {'σ̂_{AMSR-E}', 'σ̂_{MODIS}', 'σ̂_{buoy}'};
    ax = gobjects(3, nR);
    % LOG P882 (Peter, 2026-11-12): colour as well as line style, the three curves were hard to tell apart.
    % Okabe-Ito colour-blind-safe: convolved blue, L2eqa vermilion, 1 km bluish green.
    cC = [0 114 178] / 255;  cE = [213 94 0] / 255;  c1 = [0 158 115] / 255;
    for j = 1:3
        for k = 1:nR
            ax(j, k) = nexttile(tl, (j - 1) * nR + k);  hold(ax(j, k), 'on');  grid(ax(j, k), 'on');  box(ax(j, k), 'on');
            hc = plot(ax(j, k), P.dn, Q(k).sc(:, j), '-', 'Color', cC, 'LineWidth', 1.6);
            he = plot(ax(j, k), P.dn, Q(k).se(:, j), '--', 'Color', cE, 'LineWidth', 1.4);
            h1 = plot(ax(j, k), P.dn, Q(k).s1(:, j), '-.', 'Color', c1, 'LineWidth', 1.4);
            if isfield(Q, 'ec')   % +-1 orbit-bootstrap SD (LOG P787)
                errorbar(ax(j, k), P.dn, Q(k).sc(:, j), Q(k).ec(:, j), 'LineStyle', 'none', 'Color', cC, 'CapSize', 2);
                errorbar(ax(j, k), P.dn, Q(k).se(:, j), Q(k).ee(:, j), 'LineStyle', 'none', 'Color', cE, 'CapSize', 2);
                errorbar(ax(j, k), P.dn, Q(k).s1(:, j), Q(k).e1(:, j), 'LineStyle', 'none', 'Color', c1, 'CapSize', 2);
            end
            xline(ax(j, k), 0, 'k:');  xlim(ax(j, k), [-90 90]);
            if j == 1
                t = Rg(k).name;  if ~isempty(Rg(k).branch), t = [t ', ' Rg(k).branch]; end
                title(ax(j, k), {t, sprintf('N = %d', Q(k).N)}, ...
                      'FontWeight', 'normal', 'FontSize', 9);
            end
            if k == 1, ylabel(ax(j, k), [rl{j} ' (^{\circ}C)']); end
        end
        set(ax(j, :), 'YLim', [0 0.6]);
    end
    lg = legend(ax(3, nR), [hc he h1], {'MODIS convolved to the AMSR-E footprint', ...
                'MODIS L2eqa 10 km cell average', 'MODIS 1 km pixel nearest the buoy'}, 'NumColumns', 3);
    lg.Layout.Tile = 'south';
    xlabel(tl, sprintf('across-track distance from nadir (L2eqa pixels); 8-px bins with < %d matchups not drawn', P.MinCount));
    if ~isempty(ttl)
        title(tl, {ttl, [gen ' filtered matchups, Sep 2002 - Aug 2011; raw per-column three-way \sigma']}, 'FontSize', 10);
        exportgraphics(f, fullfile(outDir, [name '.png']), 'Resolution', 200);
    else   % manuscript copy
        f.Position = [0 0 30 19];  fontsize(f, 16, 'points');  lg.FontSize = 14;   % LOG P669: manuscript size and type, about 8 pt printed (Peter, P35 of session 213efd0e)
    end
    save_figure(f, outDir, name, 'pdf');
end
