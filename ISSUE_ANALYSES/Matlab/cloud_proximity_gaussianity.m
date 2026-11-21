function T = cloud_proximity_gaussianity(varargin)
% CLOUD_PROXIMITY_GAUSSIANITY  Diagnostic, not a manuscript figure: how Gaussian is each
% 3x3 invalid-cell bin of Figure 8 after the iterative 3-sigma clip, under the two clips.
%
%   T = CLOUD_PROXIMITY_GAUSSIANITY(Name, Value) reads the cloudbin table exactly as
%   PLOT_CLOUD_PROXIMITY does (columns l2eqa_amsre_sst, conv_modis_sst_cs, buoy_sst,
%   n3x3_nan), applies the iterative 3-sigma clip of A-M either within each bin
%   ('perbin', D67, the manuscript's) or once on bins 0-9 together ('pooled'), and
%   for each bin 0-8 and each pairwise difference A-M, A-B, M-B reports
%
%       MAD/SD = 1.4826 * median|d - median(d)| / std(d)    (the D47 test)
%       skewness, excess kurtosis.
%
%   Gaussian benchmark. A Gaussian has MAD/SD = 1, but a Gaussian put through the
%   iterative 3-sigma clip loses variance and almost no MAD, so it lands above 1
%   (BUOY_CLIP_GAUSSIANITY measured 1.0120). That holds for the clipped variable,
%   A-M. A-B and M-B are not clipped themselves, only through their correlation with
%   A-M, so their benchmark is lower. Both are measured here by simulation: Gaussian
%   errors with the bin-0 per-bin three-way sigmas, N = 'NSim', clip on A-M.
%
%   Options: 'Generation' (default 'lonfix'), 'OutDir' (default
%   ISSUE_ANALYSES/Figure_8), 'NSim' (default 3e6).
%
%   See also PLOT_CLOUD_PROXIMITY, PLOT_CLOUD_PROXIMITY_CLIP_COMPARE, BUOY_CLIP_GAUSSIANITY.

    p = inputParser;
    p.addParameter('Generation', 'lonfix', @(x) ischar(x) || isstring(x));
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'Figure_8'), @ischar);
    p.addParameter('NSim', 3e6, @(x) isscalar(x) && x > 1000);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(char(o.Generation));

    D = read_matchup_table(G.derived('cloudbin'), ...
        {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'n3x3_nan'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);
    B = double(D.buoy_sst);         nn = double(D.n3x3_nan);
    clear D
    fprintf('cloudbin %s: %d rows\n', o.Generation, numel(A));

    modes = {'perbin', 'pooled'};  pairs = {'A-M', 'A-B', 'M-B'};
    keepAll = iterative_clip(A - M, 3);                % pooled: bins 0-9 together
    S = struct();
    for m = 1:2
        st = nan(9, 3, 3);  N = zeros(9, 1);  sig = nan(9, 3);   % st(bin, pair, [madsd skew exkurt])
        for b = 0:8
            k = nn == b;
            if m == 1
                kk = false(size(k));  kk(k) = iterative_clip(A(k) - M(k), 3);  k = kk;
            else
                k = k & keepAll;
            end
            d = [A(k) - M(k), A(k) - B(k), M(k) - B(k)];
            N(b+1) = nnz(k);
            for j = 1:3, st(b+1, j, :) = shape(d(:, j)); end
            s3 = three_way_sigma(A(k), M(k), B(k));  sig(b+1, :) = [s3.A s3.M s3.B];
        end
        S.(modes{m}) = struct('st', st, 'N', N, 'sig', sig);
    end

    % ---- Gaussian benchmark through the same clip -------------------------
    rng(20261009, 'twister');
    s0 = S.perbin.sig(1, :);
    n = o.NSim;
    eA = s0(1) * randn(n, 1);  eM = s0(2) * randn(n, 1);  eB = s0(3) * randn(n, 1);
    kg = iterative_clip(eA - eM, 3);
    bench = [shape(eA(kg) - eM(kg)); shape(eA(kg) - eB(kg)); shape(eM(kg) - eB(kg))];
    fprintf('\nGaussian benchmark: N = %d, errors with sigma A/M/B = %.4f %.4f %.4f (bin 0, per-bin)\n', n, s0);
    fprintf('  clip on A-M keeps %.4f\n', mean(kg));
    for j = 1:3
        fprintf('  %s  MAD/SD %.4f  skew %+.4f  ex.kurt %+.4f\n', pairs{j}, bench(j, :));
    end

    % ---- table -------------------------------------------------------------
    fprintf('\n%-6s %3s %9s | %-24s | %-24s | %-24s\n', 'clip', 'bin', 'N', ...
            'A-M MAD/SD skew exk', 'A-B MAD/SD skew exk', 'M-B MAD/SD skew exk');
    rows = {};
    for m = 1:2
        Q = S.(modes{m});
        for b = 0:8
            v = squeeze(Q.st(b+1, :, :));       % 3 pairs x 3 stats
            fprintf('%-6s %3d %9d | %6.4f %+6.3f %+7.3f | %6.4f %+6.3f %+7.3f | %6.4f %+6.3f %+7.3f\n', ...
                    modes{m}, b, Q.N(b+1), v(1, :), v(2, :), v(3, :));
            rows(end+1, :) = {modes{m}, b, Q.N(b+1), v(1,1), v(1,2), v(1,3), ...
                              v(2,1), v(2,2), v(2,3), v(3,1), v(3,2), v(3,3)}; %#ok<AGROW>
        end
    end
    T = cell2table(rows, 'VariableNames', {'clip', 'bin', 'N', 'AM_madsd', 'AM_skew', 'AM_exkurt', ...
        'AB_madsd', 'AB_skew', 'AB_exkurt', 'MB_madsd', 'MB_skew', 'MB_exkurt'});
    out = fullfile(G.matDir, 'cloud_proximity_gaussianity.mat');
    save(out, 'T', 'S', 'bench');
    fprintf('saved %s\n', out);

    % ---- figure ------------------------------------------------------------
    f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 18 13]);
    ax = axes(f);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    c = [0.85 0.37 0.0; 0.29 0.59 0.89; 0.4 0.68 0.33];  mk = 'os^';
    h = gobjects(0);  lab = {};
    for j = 1:3
        h(end+1) = plot(ax, 0:8, S.perbin.st(:, j, 1), ['-' mk(j)], 'Color', c(j,:), ...
                        'MarkerFaceColor', c(j,:), 'LineWidth', 1.5); %#ok<AGROW>
        lab{end+1} = sprintf('%s, clip within each bin', pairs{j}); %#ok<AGROW>
    end
    for j = 1:3
        h(end+1) = plot(ax, 0:8, S.pooled.st(:, j, 1), ['--' mk(j)], 'Color', c(j,:), ...
                        'MarkerFaceColor', 'w', 'LineWidth', 1.5); %#ok<AGROW>
        lab{end+1} = sprintf('%s, clip on all bins together', pairs{j}); %#ok<AGROW>
    end
    h(end+1) = yline(ax, bench(1, 1), 'k-.', 'LineWidth', 1.2);
    lab{end+1} = sprintf('Gaussian through the same A-M clip: A-M %.4f', bench(1, 1));
    for j = 2:3
        h(end+1) = yline(ax, bench(j, 1), ':', 'Color', c(j,:), 'LineWidth', 1.2); %#ok<AGROW>
        lab{end+1} = sprintf('Gaussian through the same A-M clip: %s %.4f', pairs{j}, bench(j, 1)); %#ok<AGROW>
    end
    h(end+1) = yline(ax, 1, 'k-', 'LineWidth', 0.8);
    lab{end+1} = 'Gaussian, unclipped: 1';
    xticks(ax, 0:8);  xlim(ax, [-0.3 8.3]);
    xlabel(ax, 'NaN count in 3x3 MODIS neighbourhood (0 = fully clear, 8 = only centre valid)');
    ylabel(ax, 'MAD/SD  (1.4826 MAD / SD)');
    title(ax, sprintf('Gaussianity of each cloud-edge bin after the iterative 3\\sigma clip of A-M (%s)', ...
          o.Generation), 'FontWeight', 'normal', 'FontSize', 10);
    legend(ax, h, lab, 'Location', 'southoutside', 'NumColumns', 2, 'FontSize', 7.5);
    exportgraphics(f, fullfile(o.OutDir, sprintf('cloud_proximity_gaussianity_%s.png', o.Generation)), ...
                   'Resolution', 200);
    save_figure(f, o.OutDir, sprintf('cloud_proximity_gaussianity_%s', o.Generation), 'pdf');
end

function v = shape(d)
    d = d(isfinite(d));
    v = [1.4826 * median(abs(d - median(d))) / std(d), skewness(d), kurtosis(d) - 3];
end
