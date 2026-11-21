function R = clip_tail_cloud_fraction(gen, outDir)
%CLIP_TAIL_CLOUD_FRACTION  Is the heavy tail removed by the 3-sigma clip cloud-related?
%
%   R = CLIP_TAIL_CLOUD_FRACTION(GEN, OUTDIR) compares the matchups kept by the iterative
%   3-sigma clip of A-M (the post-clip table, 495,187 rows for 'pcmask1c') with those it
%   removes (pre-clip rows absent from the post-clip table). All of them have nine valid
%   L2eqa cells, so the cloud measure is at 1 km: the invalid fraction of the 1 km pixels
%   in the 3x3 L2eqa neighbourhood (f3x3) and in the centre cell alone (fc), with the
%   per-column block sizes and flattening order saved by CLOUD_FRACTION_3X3 ('pcmask',
%   the same source files). Plots the two PDFs of each on one axis and prints summaries.
%
%   Peter, LOG P887 (2026-11-12): "most of the tail is from cloud-contamination" -- look.
%   See also CLOUD_FRACTION_3X3, PLOT_CLOUD_PROXIMITY.

    if nargin < 1 || isempty(gen), gen = 'pcmask1c'; end
    if nargin < 2 || isempty(outDir)
        outDir = fullfile('ISSUE_ANALYSES', 'skewed_AMSR-E_MODIS_differences', 'figures');
    end
    if ~isfolder(outDir), mkdir(outDir); end
    S = matchup_source(gen);
    base = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');
    Q = load(fullfile(base, 'pcmask', 'cloud_fraction_3x3.mat'));  blk = Q.R.blk;  ord = Q.R.order;

    cols = {'orbit_number', 'l2eqa_row', 'l2eqa_col', 'buoy_time_unix', 'buoy_sst', ...
            'l2eqa_modis_num_3x3', 'l2eqa_amsre_sst', 'conv_modis_sst_cs'};
    P = read_matchup_table(S.derived('preclip'), cols);
    F = read_matchup_table(S.derived('filtered'), cols(1:5));
    key = @(T) [double(T.orbit_number) double(T.l2eqa_row) double(T.l2eqa_col) ...
                double(T.buoy_time_unix) round(double(T.buoy_sst) * 1e4)];
    kept = ismember(key(P), key(F), 'rows');
    fprintf('pre-clip %d, post-clip %d, matched as kept %d, clipped %d (%.2f %%)\n', ...
            height(P), height(F), nnz(kept), nnz(~kept), 100 * mean(~kept));

    Nm = reshape(double(cell2mat(P.l2eqa_modis_num_3x3)), 9, [])';
    c = double(P.l2eqa_col) + 1;
    if strcmp(ord, 'rowmajor'), off = repmat([-1 0 1], 1, 3); else, off = kron([-1 0 1], [1 1 1]); end
    ok = c >= 2 & c <= 231;
    bc = nan(height(P), 9);  bc(ok, :) = blk(c(ok) + off);
    f3 = 1 - sum(Nm, 2) ./ sum(bc, 2);
    fc = 1 - Nm(:, 5) ./ bc(:, 5);
    dAM = double(P.l2eqa_amsre_sst) - double(P.conv_modis_sst_cs);

    e = 0:0.02:1;
    f = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 26 10]);
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
    nm = {'3\times3 neighbourhood', 'centre cell'};  X = {f3, fc};
    for j = 1:2
        ax = nexttile(tl);  hold(ax, 'on');  box(ax, 'on');  grid(ax, 'on');
        histogram(ax, X{j}(kept & ok), e, 'Normalization', 'pdf', 'DisplayStyle', 'stairs', ...
                  'EdgeColor', [0 114 178] / 255, 'LineWidth', 1.6);
        histogram(ax, X{j}(~kept & ok), e, 'Normalization', 'pdf', 'DisplayStyle', 'stairs', ...
                  'EdgeColor', [213 94 0] / 255, 'LineWidth', 1.6);
        set(ax, 'YScale', 'log');  xlim(ax, [0 1]);
        xlabel(ax, ['invalid fraction of 1 km pixels, ' nm{j}]);  ylabel(ax, 'PDF');
        if j == 1
            legend(ax, {sprintf('kept by the clip (N = %d)', nnz(kept & ok)), ...
                        sprintf('removed by the clip (N = %d)', nnz(~kept & ok))}, 'Location', 'northeast');
        end
    end
    title(tl, sprintf('%s: matchups with nine valid L2eqa cells, kept vs removed by the 3\\sigma clip of A-M', gen), ...
          'FontSize', 10, 'Interpreter', 'tex');
    exportgraphics(f, fullfile(outDir, 'clip_tail_cloud_fraction.pdf'), 'ContentType', 'vector');
    exportgraphics(f, fullfile(outDir, 'clip_tail_cloud_fraction.png'), 'Resolution', 200);
    fprintf('wrote %s\n', fullfile(outDir, 'clip_tail_cloud_fraction.pdf'));

    fprintf('\n%-10s %-8s %9s %8s %8s %8s %8s %10s\n', 'measure', 'set', 'N', 'mean', 'median', 'p90', 'f=0 %', 'f>0.2 %');
    lab = {'kept', 'removed'};
    for j = 1:2
        for s = 1:2
            k = ok & (kept == (s == 1));  x = X{j}(k);
            fprintf('%-10s %-8s %9d %8.3f %8.3f %8.3f %8.1f %10.1f\n', strrep(nm{j}, '\times', 'x'), ...
                    lab{s}, ...
                    numel(x), mean(x), median(x), prctile(x, 90), 100 * mean(x == 0), 100 * mean(x > 0.2));
        end
    end
    % share of the removed matchups by decile of f3x3 of the pre-clip set
    q = prctile(f3(ok), 0:10:100);  q(end) = q(end) + eps;  q = unique(q);
    b = discretize(f3, q);
    fprintf('\nfraction removed by the clip, by bin of f3x3 (pre-clip quantile edges)\n');
    for i = 1:numel(q) - 1
        k = ok & b == i;
        fprintf('  f3x3 %.3f-%.3f  N %7d  removed %.2f %%  sd(A-M) of kept %.3f\n', q(i), q(i + 1), nnz(k), ...
                100 * mean(~kept(k)), std(dAM(k & kept)));
    end
    R = struct('gen', gen, 'kept', kept, 'f3', f3, 'fc', fc, 'ok', ok);
end
