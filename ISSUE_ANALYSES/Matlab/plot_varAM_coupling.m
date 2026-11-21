function R = plot_varAM_coupling(varargin)
%PLOT_VARAM_COUPLING  V_AM with sigma_AMSR-E^2 and sigma_MODIS^2 for the data of Figures 3, 5 and 6.
%
%   By eq:tc_identity (Eq. 10) sigma_AMSR-E^2 + sigma_MODIS^2 = V_AM = Var(A-M) in every stratum,
%   so along any stratification the two satellite variances are coupled: a change in one that is
%   not matched by a change in V_AM must appear, with the opposite sign, in the other. This draws
%   V_AM and the two estimated satellite variances on the same axes, on the data of
%     (a) fig:iter_clip (Fig. 3): the pre-clip table, iterative clip of A-M at 'Levels' (1.5:0.1:4);
%     (b) fig:wind_matched (Fig. 5): the post-clip table, all latitudes, AMSR-E wind bins
%         [0 2 4 6 8 10 12 14 20], daytime from 6 m/s, night from 0, bins with N >= 500;
%         night solid, day dashed;
%     (c) fig:cloud_proximity (Fig. 6): the cloudbin table, n3x3_nan = 0..8, iterative 3-sigma
%         clip of A-M within each bin.
%   No bootstrap. Options: 'Generation' ('pcmask1c'), 'OutDir'
%   (ISSUE_ANALYSES/sigma_annual_by_latitude), 'Save' (true).  LOG P829 (Peter, 2026-11-09).

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('Levels', 1.5:0.1:4);
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'sigma_annual_by_latitude'));
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(o.Generation);
    c = {'A', 'M', 'B'};

    % (a) clip sweep
    D = read_matchup_table(G.derived('preclip'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    L = o.Levels(:);  Va = nan(numel(L), 3);  Na = zeros(numel(L), 1);
    for i = 1:numel(L)
        k = iterative_clip(A - M, L(i));  Na(i) = nnz(k);  Va(i, :) = parts(A(k), M(k), B(k));
    end
    fprintf('(a) clip sweep, %s preclip\n%6s %9s %8s %8s %8s\n', o.Generation, 'level', 'N', 'V_AM', 'sigA2', 'sigM2');
    for i = 1:numel(L), fprintf('%6.1f %9d %8.4f %8.4f %8.4f\n', L(i), Na(i), Va(i, :)); end

    % (b) wind, day and night
    D = read_matchup_table(G.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', ...
        'buoy_sst', 'is_day', 'l2eqa_amsre_wind_speed'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);
    W = double(D.l2eqa_amsre_wind_speed);  day = logical(D.is_day);
    e = [0 2 4 6 8 10 12 14 20];  wc = (e(1:end - 1) + e(2:end)) / 2;  nb = numel(wc);
    Vb = nan(nb, 3, 2);  Nb = zeros(nb, 2);
    for b = 1:nb
        inb = W >= e(b) & W < e(b + 1);
        for br = 1:2
            if br == 1, j = inb & ~day; else, j = inb & day & W >= 6; end
            Nb(b, br) = nnz(j);
            if Nb(b, br) >= 500, Vb(b, :, br) = parts(A(j), M(j), B(j)); end
        end
    end
    fprintf('\n(b) wind, %s filtered\n%8s | %7s %8s %8s %8s | %7s %8s %8s %8s\n', o.Generation, 'wind', ...
        'N night', 'V_AM', 'sigA2', 'sigM2', 'N day', 'V_AM', 'sigA2', 'sigM2');
    for b = 1:nb
        fprintf('%8.0f | %7d %8.4f %8.4f %8.4f | %7d %8.4f %8.4f %8.4f\n', wc(b), Nb(b, 1), Vb(b, :, 1), Nb(b, 2), Vb(b, :, 2));
    end

    % (c) NaN count, clip within each bin
    D = read_matchup_table(G.derived('cloudbin'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'n3x3_nan'});
    A = double(D.l2eqa_amsre_sst);  M = double(D.conv_modis_sst_cs);  B = double(D.buoy_sst);  nn = double(D.n3x3_nan);
    Vc = nan(9, 3);  Nc = zeros(9, 1);
    for b = 0:8
        k = find(nn == b);  kk = iterative_clip(A(k) - M(k), 3);  k = k(kk);
        Nc(b + 1) = numel(k);
        if Nc(b + 1) >= 3, Vc(b + 1, :) = parts(A(k), M(k), B(k)); end
    end
    fprintf('\n(c) NaN count, %s cloudbin, per-bin 3-sigma clip\n%6s %9s %8s %8s %8s\n', o.Generation, 'nNaN', 'N', 'V_AM', 'sigA2', 'sigM2');
    for b = 0:8, fprintf('%6d %9d %8.4f %8.4f %8.4f\n', b, Nc(b + 1), Vc(b + 1, :)); end

    % figure
    fh = figure('Color', 'w', 'Position', [60 60 1400 460]);
    tl = tiledlayout(fh, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    col = {[0 0 0], [0.00 0.45 0.74], [0.85 0.33 0.10]};  mk = {'o', 's', '^'};
    nm = {'V_{AM}', '\sigma^2_{AMSR-E}', '\sigma^2_{MODIS}'};
    ax = nexttile(tl);  hold(ax, 'on');  h = gobjects(1, 3);
    for v = 1:3
        h(v) = plot(ax, L, Va(:, v), ['-' mk{v}], 'Color', col{v}, 'MarkerFaceColor', col{v}, 'MarkerSize', 3, 'LineWidth', 1.4 + 0.6 * (v == 1));
    end
    xline(ax, 3, ':', 'Color', [0.5 0.5 0.5]);
    deco(ax, 'Iterative clip threshold (\sigma)', '(a) Fig. 3: clip threshold');
    legend(ax, h, nm, 'Location', 'northwest', 'Box', 'off');
    ax = nexttile(tl);  hold(ax, 'on');
    for v = 1:3
        plot(ax, wc, Vb(:, v, 1), ['-' mk{v}], 'Color', col{v}, 'MarkerFaceColor', col{v}, 'MarkerSize', 5, 'LineWidth', 1.4 + 0.6 * (v == 1));
        plot(ax, wc, Vb(:, v, 2), ['--' mk{v}], 'Color', col{v}, 'MarkerFaceColor', 'w', 'MarkerSize', 5, 'LineWidth', 1.2 + 0.6 * (v == 1));
    end
    deco(ax, 'AMSR-E wind speed (m s^{-1}), bin centre', '(b) Fig. 5: wind; night solid, day dashed');
    ax = nexttile(tl);  hold(ax, 'on');
    for v = 1:3
        plot(ax, 0:8, Vc(:, v), ['-' mk{v}], 'Color', col{v}, 'MarkerFaceColor', col{v}, 'MarkerSize', 5, 'LineWidth', 1.4 + 0.6 * (v == 1));
    end
    xticks(ax, 0:8);
    deco(ax, 'Invalid cells in the 3\times3 neighbourhood', '(c) Fig. 6: NaN count');
    title(tl, 'V_{AM} = Var(A-M) = \sigma^2_{AMSR-E} + \sigma^2_{MODIS} (Eq. 10)', 'FontSize', 12);

    file = '';
    if o.Save
        file = fullfile(o.OutDir, 'varAM_coupling_figs3_5_6.png');
        exportgraphics(fh, file, 'Resolution', 200);  fprintf('wrote %s\n', file);
    end
    R = struct('levels', L, 'clip', Va, 'Nclip', Na, 'wind', wc, 'windV', Vb, 'Nwind', Nb, ...
        'nan', (0:8)', 'nanV', Vc, 'Nnan', Nc, 'cols', {{'V_AM', 'sigA2', 'sigM2'}}, 'file', file);
end

function v = parts(A, M, B)
    vAM = var(A - M);  vAB = var(A - B);  vMB = var(M - B);
    v = [vAM, (vAM + vAB - vMB) / 2, (vAM + vMB - vAB) / 2];
end

function deco(ax, xl, tt)
    grid(ax, 'on');  box(ax, 'on');  xlabel(ax, xl);  ylabel(ax, 'Variance (\circC^2)');
    title(ax, tt, 'FontWeight', 'normal');  ylim(ax, [0 inf]);  set(ax, 'FontSize', 10);
end
