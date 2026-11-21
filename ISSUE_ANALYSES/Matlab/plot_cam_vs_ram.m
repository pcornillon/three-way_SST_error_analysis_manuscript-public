function T = plot_cam_vs_ram(varargin)
% PLOT_CAM_VS_RAM  c_AM against r_AM: in the simulation of fig:correlated_sim and for the real data.
%
%   T = PLOT_CAM_VS_RAM() draws two panels (Peter, LOG.md P751):
%   (a) c_AM against r_AM. In the simulation of fig:correlated_sim the true sigmas are fixed
%       (0.40, 0.30, 0.25 degC), so c_AM = r_AM * 0.40 * 0.30, a straight line. For the real
%       filtered matchups the true sigmas are unknown: with the recovered variances a = sA_hat^2,
%       m = sM_hat^2, b = sB_hat^2 (Equation tc_solution) and Equation tc_bias,
%           sigma_A^2 = a + c,  sigma_M^2 = m + c,  sigma_buoy^2 + sigma_delta^2 = b - c,
%       and c = r * sigma_A * sigma_M gives c^2 (1 - r^2) - r^2 (a + m) c - r^2 a m = 0, whose
%       root with the sign of r is drawn.
%   (b) the true sigma_A, sigma_M and sqrt(sigma_buoy^2 + sigma_delta^2) implied by the real data
%       at each r_AM. Where b - c < 0 (r_AM above the limit set by a non-negative buoy variance)
%       the curves stop.
%   Also prints the limits that hold for either sign of c_AM (P751): sigma_A >= a/sqrt(V_AM),
%   sigma_M >= m/sqrt(V_AM) (from |r_AM| <= 1), and the upper limits sqrt(V_AB), sqrt(V_MB).
%   Returns the table of r, c and the implied sigmas. Options: 'Generation' ('pcmask1c'),
%   'OutDir' (ISSUE_ANALYSES/sign_of_cAM/figures), 'Format' ('pdf').
%   Issue ISSUE_ANALYSES/sign_of_cAM/.

    p = inputParser;
    p.addParameter('Generation', 'pcmask1c');
    p.addParameter('OutDir', fullfile('ISSUE_ANALYSES', 'sign_of_cAM', 'figures'));
    p.addParameter('Format', 'pdf');
    p.parse(varargin{:});  o = p.Results;
    G = matchup_source(o.Generation);
    D = read_matchup_table(G.derived('filtered'), {'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst'});
    A = D.l2eqa_amsre_sst;  M = D.conv_modis_sst_cs;  B = D.buoy_sst;
    Vam = var(A - M);  Vab = var(A - B);  Vmb = var(M - B);
    a = (Vam + Vab - Vmb) / 2;  m = (Vam + Vmb - Vab) / 2;  b = (Vab + Vmb - Vam) / 2;
    fprintf('%s: N %d; recovered sigma A %.4f, M %.4f, buoy %.4f degC\n', o.Generation, numel(A), sqrt(a), sqrt(m), sqrt(b));
    % Sign-free limits (P751): sigma_A^2 = a + c and sigma_M^2 = m + c share one c, and |r_AM| <= 1
    % gives c >= -a m / (a + m) (r_AM = -1), while sigma_buoy^2 + sigma_delta^2 = b - c >= 0 gives c <= b.
    cmin = -a * m / (a + m);
    fprintf('c_AM range: [%.4f, %.4f] degC^2 (r_AM = -1 and buoy variance = 0)\n', cmin, b);
    fprintf('sigma_A in [%.4f, %.4f] = [a/sqrt(V_AM), sqrt(V_AB)]; sigma_M in [%.4f, %.4f] = [m/sqrt(V_AM), sqrt(V_MB)]; sqrt(sigma_buoy^2 + sigma_delta^2) in [0, %.4f] degC\n', ...
        sqrt(a + cmin), sqrt(a + b), sqrt(m + cmin), sqrt(m + b), sqrt(b - cmin));
    fprintf('check: a/sqrt(V_AM) %.4f, m/sqrt(V_AM) %.4f, sqrt(V_AB) %.4f, sqrt(V_MB) %.4f\n', a / sqrt(Vam), m / sqrt(Vam), sqrt(Vab), sqrt(Vmb));

    r = (-0.99:0.01:0.99)';
    c = zeros(size(r));
    for i = 1:numel(r)
        q = [1 - r(i)^2, -r(i)^2 * (a + m), -r(i)^2 * a * m];
        z = roots(q);  z = z(isreal(z) & sign(z) == sign(r(i)));
        if r(i) == 0, c(i) = 0; elseif isempty(z), c(i) = NaN; else, c(i) = z(1); end
    end
    sA = sqrt(a + c);  sM = sqrt(m + c);  sBd = sqrt(max(b - c, NaN));
    ok = b - c >= 0;
    rMax = max(r(ok));
    fprintf('largest r_AM with a non-negative buoy variance: %.2f (c_AM = %.4f degC^2)\n', rMax, c(r == rMax));
    for rr = [-0.6 -0.4 -0.2 0 0.2 0.39]
        [~, i] = min(abs(r - rr));
        fprintf('r_AM %+.2f: c_AM %+.4f degC^2; implied sigma A %.3f, M %.3f, sqrt(buoy+delta) %.3f degC\n', ...
            r(i), c(i), sA(i), sM(i), sqrt(max(b - c(i), 0)));
    end
    T = table(r, c, sA, sM, sBd, 'VariableNames', {'r_AM', 'c_AM', 'sigma_A', 'sigma_M', 'sigma_buoy_delta'});

    f = figure('Visible', 'off', 'Position', [50 50 1100 460]);
    tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
    ax = nexttile(tl);  hold(ax, 'on');
    plot(ax, r, r * 0.40 * 0.30, 'k--', 'LineWidth', 1.2);
    plot(ax, r(ok), c(ok), '-', 'Color', [0 0.45 0.74], 'LineWidth', 2);
    plot(ax, r(~ok), c(~ok), ':', 'Color', [0 0.45 0.74], 'LineWidth', 1.2);
    xline(ax, rMax, ':', 'Color', [0.5 0.5 0.5]);  yline(ax, 0, 'Color', [0.6 0.6 0.6]);  xline(ax, 0, 'Color', [0.6 0.6 0.6]);
    grid(ax, 'on');  box(ax, 'on');  xlim(ax, [-1 1]);  ylim(ax, [-0.13 0.15]);  xlabel(ax, 'r_{AM}');  ylabel(ax, 'c_{AM} (°C^2)');
    legend(ax, {'simulation of Fig. 3: 0.40 \times 0.30 \times r_{AM}', 'real data, buoy variance \geq 0', ...
        'real data, buoy variance < 0 (excluded)'}, 'Location', 'northwest');
    title(ax, '(a) c_{AM} against r_{AM}');
    ax = nexttile(tl);  hold(ax, 'on');
    plot(ax, r(ok), sA(ok), '-', 'Color', [0.13 0.59 0.95], 'LineWidth', 2);
    plot(ax, r(ok), sM(ok), '-', 'Color', [1 0.6 0], 'LineWidth', 2);
    plot(ax, r(ok), sBd(ok), '-', 'Color', [0.30 0.69 0.31], 'LineWidth', 2);
    xline(ax, rMax, ':', 'Color', [0.5 0.5 0.5]);  xline(ax, 0, 'Color', [0.6 0.6 0.6]);
    grid(ax, 'on');  box(ax, 'on');  xlim(ax, [-1 1]);  ylim(ax, [0 0.7]);
    xlabel(ax, 'r_{AM}');  ylabel(ax, 'implied true \sigma (°C)');
    legend(ax, {'\sigma AMSR-E', '\sigma MODIS', '(\sigma_{buoy}^2 + \sigma_\delta^2)^{1/2}'}, 'Location', 'northeast');
    title(ax, '(b) True \sigma implied by the matchups');
    fontsize(f, 13, 'points');
    save_figure(f, o.OutDir, 'cam_vs_ram', o.Format);
end
