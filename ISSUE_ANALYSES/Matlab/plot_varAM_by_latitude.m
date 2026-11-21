function R = plot_varAM_by_latitude(varargin)
%PLOT_VARAM_BY_LATITUDE  Var(A-M) against latitude for one season, with its two Eq. 10 parts.
%
%   R = PLOT_VARAM_BY_LATITUDE(...) uses PLOT_FA_VS_SIGMAAM('Mode','bands') for the season and
%   bands of Figure 8's seasonal profiles and plots Var(A-M) = sigma_AMSR-E^2 + sigma_MODIS^2
%   (eq:tc_identity) against band-centre latitude, with the two estimated satellite variances as
%   thinner lines. Bars on Var(A-M) are +-1 orbit-bootstrap SD (2 sigma(A-M) x SD of sigma(A-M)).
%   Options passed through: 'Generation', 'Season' ('DJF'), 'Edges', 'Boot', 'MinN'; plus 'OutDir',
%   'Save'.  LOG P828 (Peter, 2026-11-09).

    p = inputParser;  p.KeepUnmatched = true;
    p.addParameter('Season', 'DJF');
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'sigma_annual_by_latitude'));
    p.addParameter('Save', true);
    p.parse(varargin{:});  o = p.Results;
    pass = namedargs(p.Unmatched);
    B = plot_fA_vs_sigmaAM('Mode', 'bands', 'Season', o.Season, 'Save', false, pass{:});
    close(gcf);
    E = [-70 -60 -50 -40:5:40 50 60 70 80];
    if isfield(p.Unmatched, 'Edges'), E = p.Unmatched.Edges; end
    ctr = (E(1:end - 1) + E(2:end))' / 2;
    V = B.sigAM .^ 2;  sV = 2 * B.sigAM .* B.sdsigAM;  ok = isfinite(V);

    fh = figure('Color', 'w', 'Position', [60 60 900 480]);
    ax = axes(fh);  hold(ax, 'on');
    h1 = errorbar(ax, ctr(ok), V(ok), sV(ok), '-o', 'Color', 'k', 'MarkerFaceColor', 'k', ...
        'LineWidth', 1.8, 'MarkerSize', 5, 'CapSize', 3);
    h2 = plot(ax, ctr(ok), B.sigA(ok) .^ 2, '-s', 'Color', [0.00 0.45 0.74], 'MarkerSize', 4, 'LineWidth', 1);
    h3 = plot(ax, ctr(ok), B.sigM(ok) .^ 2, '-^', 'Color', [0.85 0.33 0.10], 'MarkerSize', 4, 'LineWidth', 1);
    grid(ax, 'on');  box(ax, 'on');  xlim(ax, [-70 80]);  set(ax, 'XTick', -60:20:80, 'FontSize', 10);
    xlabel(ax, 'Latitude (band centre)');  ylabel(ax, 'Variance (\circC^2)');
    legend(ax, [h1 h2 h3], {'Var(A-M)', '\sigma^2_{AMSR-E}', '\sigma^2_{MODIS}'}, 'Location', 'north', 'Box', 'off');
    title(ax, sprintf('%s, all years: Var(A-M) = \\sigma^2_{AMSR-E} + \\sigma^2_{MODIS} (Eq. 10)', o.Season), ...
        'FontWeight', 'normal');
    fprintf('%8s %7s %8s %8s %8s %8s\n', 'lat', 'N', 'VarAM', 'SD', 'sigA2', 'sigM2');
    for k = find(ok)'
        fprintf('%8.1f %7d %8.4f %8.4f %8.4f %8.4f\n', ctr(k), B.N(k), V(k), sV(k), B.sigA(k) ^ 2, B.sigM(k) ^ 2);
    end
    file = '';
    if o.Save
        file = fullfile(o.OutDir, sprintf('varAM_by_latitude_%s.png', o.Season));
        exportgraphics(fh, file, 'Resolution', 200);  fprintf('wrote %s\n', file);
    end
    R = struct('lat', ctr, 'VarAM', V, 'sdVarAM', sV, 'sigA2', B.sigA .^ 2, 'sigM2', B.sigM .^ 2, 'N', B.N, 'file', file);
end

function c = namedargs(s)
    f = fieldnames(s);  c = cell(1, 2 * numel(f));
    for k = 1:numel(f), c{2 * k - 1} = f{k};  c{2 * k} = s.(f{k}); end
end
