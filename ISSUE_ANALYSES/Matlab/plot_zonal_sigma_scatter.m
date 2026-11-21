function P = plot_zonal_sigma_scatter(tag, outFile, minN, gen, nBoot, panels)
% PLOT_ZONAL_SIGMA_SCATTER  The latitude-band x season strata in the two planes of
%   Section 8: sigma_MODIS against sigma_AMSR-E, and the AMSR-E share f_A against
%   sd(A-M).
%
%   P = PLOT_ZONAL_SIGMA_SCATTER() reads <S.matDir>/zonal_sigma_<tag>.mat, written by
%   ZONAL_SIGMA_BY_SEASON (default tag 'var': 5-degree bands within 40 degrees, 10
%   poleward), and draws every band x season stratum with day and night pooled and at
%   least minN matchups (default 200, the rule of the paper's seasonal profiles since LOG P648).
%   Colour is band-centre latitude, marker is season.
%     (a) sigma_MODIS against sigma_AMSR-E, with dotted arcs of constant sd(A-M):
%         sigma_A^2 + sigma_M^2 = Var(A-M) exactly (Eq. tc_identity).
%     (b) f_A = sigma_A^2 / (sigma_A^2 + sigma_M^2) against sd(A-M), the two
%         coordinates the identity leaves free.
%   Prints the ranges and correlations quoted in the text.  Default outFile
%   LATEX/figures/sigma_scatter_pair.pdf.  gen: the matchup generation whose cache is
%   read, default 'pcmask' ('jaxa' for Task #60).
%
%   Used by: ISSUE_ANALYSES/geo_vs_orbit_strata/ (Task #53); the paper's
%   fig:sigma_scatter.
%   See also ZONAL_SIGMA_BY_SEASON, PLOT_REGION_SEASON_SIGMA_SCATTER.

    if nargin < 1 || isempty(tag), tag = 'var'; end
    if nargin < 2 || isempty(outFile), outFile = fullfile('LATEX', 'figures', 'sigma_scatter_pair.pdf'); end
    if nargin < 3 || isempty(minN), minN = 200; end
    if nargin < 4 || isempty(gen), gen = 'pcmask'; end
    if nargin < 5 || isempty(nBoot), nBoot = 0; end   % LOG P787: >0 draws +-1 whole-orbit bootstrap SD bars
    if nargin < 6 || isempty(panels), panels = 'both'; end   % LOG P829: 'b' draws panel (b) alone (Peter: both panels show the same data)
    onlyB = strcmpi(panels, 'b');
    S = matchup_source(gen);
    Z = load(fullfile(S.matDir, sprintf('zonal_sigma_%s.mat', tag)));

    [j, s] = ndgrid(1:numel(Z.ctr), 1:4);
    v = reshape(Z.sig(:, 1:4, 1, :), [], 8);           % day and night pooled
    keep = v(:, 1) >= minN;
    lat = Z.ctr(j(keep))';  sea = s(keep);  v = v(keep, :);
    sA = v(:, 2);  sM = v(:, 3);  sdAM = v(:, 5);  fA = v(:, 8);
    fprintf('%d band x season strata with >= %d matchups\n', numel(sA), minN);
    eA = zeros(size(sA));  eM = eA;  eAM = eA;  eF = eA;
    if nBoot > 0   % same strata as ZONAL_SIGMA_BY_SEASON: Z.edges x season, day and night pooled
        X = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
            'conv_modis_sst_cs', 'l2eqa_lat', 'month', 'orbit_number'});
        zb = discretize(double(X.l2eqa_lat), Z.edges);  mo = double(X.month);
        sm = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};  jj = j(keep);
        for q = 1:numel(sA)
            i = zb == jj(q) & ismember(mo, sm{sea(q)});
            [~, ~, ~, ~, rb] = cluster_bootstrap_sigma(X.l2eqa_amsre_sst(i), X.conv_modis_sst_cs(i), ...
                X.buoy_sst(i), X.orbit_number(i), nBoot);
            vA = sign(rb(:, 1)) .* rb(:, 1) .^ 2;  vM = sign(rb(:, 2)) .* rb(:, 2) .^ 2;
            eA(q) = std(rb(:, 1));  eM(q) = std(rb(:, 2));  eAM(q) = std(sqrt(vA + vM));  eF(q) = std(vA ./ (vA + vM));
        end
        fprintf('bootstrap SD (%d whole-orbit resamples), median / max: sigma_A %.4f / %.4f  sigma_M %.4f / %.4f  sd(A-M) %.4f / %.4f  f_A %.3f / %.3f\n', ...
            nBoot, median(eA), max(eA), median(eM), max(eM), median(eAM), max(eAM), median(eF), max(eF));
    end
    fprintf('max |sA^2 + sM^2 - sd(A-M)^2| = %.2g degC^2\n', max(abs(sA.^2 + sM.^2 - sdAM.^2)));
    fprintf('sigma_A %.3f-%.3f  sigma_M %.3f-%.3f  sd(A-M) %.3f-%.3f  f_A %.2f-%.2f\n', ...
            min(sA), max(sA), min(sM), max(sM), min(sdAM), max(sdAM), min(fA), max(fA));
    r = @(x, y) subsref(corrcoef(x, y), struct('type', '()', 'subs', {{1, 2}}));
    fprintf('r(sA, sM) %+.2f   r(sd(A-M), sA) %+.2f   r(sd(A-M), sM) %+.2f   r(fA, |lat|) %+.2f\n', ...
            r(sA, sM), r(sdAM, sA), r(sdAM, sM), r(fA, abs(lat)));

    mk = {'o', 's', '^', 'd'};  seasons = Z.seasons(1:4);
    fig = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 24 - 10 * onlyB 11]);   % LOG P669: manuscript size and type, about 8 pt printed (Peter, P35 of session 213efd0e)
    tl = tiledlayout(fig, 1, 2 - onlyB, 'TileSpacing', 'compact', 'Padding', 'compact');
    if ~onlyB
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    xl = [0.20 0.56];  yl = [0.10 0.40];
    th = linspace(0, pi / 2, 400);
    for c = 0.35:0.05:0.60
        plot(ax, c * cos(th), c * sin(th), ':', 'Color', [0.55 0.55 0.55], 'LineWidth', 1);
        xt = sqrt(c^2 - (yl(2) - 0.012)^2);
        if xt > xl(1) && xt < xl(2)
            text(ax, xt, yl(2) - 0.012, sprintf('%.2f', c), 'FontSize', 8, 'Tag', 'contourlabel', 'Color', [0.4 0.4 0.4], ...
                 'HorizontalAlignment', 'center', 'BackgroundColor', 'w', 'Margin', 0.5);
        end
    end
    bars2(ax, sA, sM, eA, eM);
    draw(ax, sA, sM, lat, sea, mk);
    xlim(ax, xl);  ylim(ax, yl);
    xlabel(ax, '\sigma_{AMSR-E} (°C)');  ylabel(ax, '\sigma_{MODIS} (°C)');  title(ax, '(a)');
    h = gobjects(1, 4);
    for k = 1:4
        h(k) = scatter(ax, NaN, NaN, 36, [0.5 0.5 0.5], mk{k}, 'filled', 'MarkerEdgeColor', 'k');
    end
    legend(ax, h, seasons, 'Location', 'southwest');
    end

    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    bars2(ax, sdAM, fA, eAM, eF);
    draw(ax, sdAM, fA, lat, sea, mk);
    xlabel(ax, '\sigma(A-M) (°C)');  ylabel(ax, 'f_A = \sigma_{AMSR-E}^2 / (\sigma_{AMSR-E}^2 + \sigma_{MODIS}^2)');
    title(ax, ternary(onlyB, '', '(b)'));  ylim(ax, [0.2 1]);
    if onlyB
        h = gobjects(1, 4);
        for k = 1:4, h(k) = scatter(ax, NaN, NaN, 36, [0.5 0.5 0.5], mk{k}, 'filled', 'MarkerEdgeColor', 'k'); end
        legend(ax, h, seasons, 'Location', 'southeast');
    end
    colormap(fig, turbo(256));
    cb = colorbar(ax);  cb.Label.String = 'band-centre latitude (°)';
    clim(ax, [-65 75]);  if ~onlyB, clim(tl.Children(end), [-65 75]); end
    fontsize(fig, 13, 'points');  set(findobj(fig, 'Tag', 'contourlabel'), 'FontSize', 10);
    exportgraphics(fig, outFile, 'ContentType', 'vector');
    close(fig);
    fprintf('Saved %s\n', outFile);
    P = struct('lat', lat, 'season', sea, 'sA', sA, 'sM', sM, 'sdAM', sdAM, 'fA', fA, ...
               'eA', eA, 'eM', eM, 'eAM', eAM, 'eF', eF);
end

function bars2(ax, x, y, ex, ey)
% +-1 orbit-bootstrap SD in both coordinates, grey, under the markers (LOG P787)
    if any(ex > 0 | ey > 0)
        errorbar(ax, x, y, ey, ey, ex, ex, 'LineStyle', 'none', 'Color', [0.45 0.45 0.45], 'CapSize', 0, 'LineWidth', 0.8);
    end
end

function draw(ax, x, y, lat, sea, mk)
    for k = 1:4
        w = sea == k;
        scatter(ax, x(w), y(w), 36, lat(w), mk{k}, 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 0.4);
    end
end

function v = ternary(c, a, b)
    if c, v = a; else, v = b; end
end
