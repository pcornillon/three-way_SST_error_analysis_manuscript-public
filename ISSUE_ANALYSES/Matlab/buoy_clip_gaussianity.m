function R = buoy_clip_gaussianity(varargin)
% BUOY_CLIP_GAUSSIANITY  Is the core of the buoy difference distribution Gaussian?
%
%   The headline analysis clips iteratively at 3sigma on A-M alone (Equation
%   11). That is the reason sigma_buoy barely moves between the Unclipped and
%   Iterative-3sigma columns of Table 3 (ratio 0.967) while both satellite
%   values fall by 13-26%: the clip removes anomalous AMSR-E and anomalous
%   MODIS values and leaves anomalous buoy values in place. The MAD-based
%   sigma_buoy, by contrast, is 28% below the unclipped value (0.169 vs 0.235),
%   which says the buoy-containing differences have heavy tails that the
%   variance sees and the MAD does not.
%
%   This function asks whether the CORE is Gaussian once those tails are cut,
%   by running the same iterative-3sigma procedure on the buoy-containing
%   differences instead of on A-M.
%
%   A note on what is being clipped. The buoy SST values themselves cannot be
%   clipped meaningfully -- their spread is the spread of ocean temperature,
%   not of error. What is clipped is a DIFFERENCE, which is the only thing in
%   this dataset that is an error-like quantity. Four clip definitions are run:
%
%       'A-M'    the manuscript's clip                      (baseline)
%       'M-B'    the buoy pair least contaminated by AMSR-E's warm tail
%       'A-B'    the other buoy pair
%       'all'    intersection of all three clips (symmetric in the three pairs)
%
%   For each, every pairwise difference is re-described (mean, SD, scaled MAD,
%   MAD/SD, skewness, excess kurtosis) and the three-way solution is computed
%   under both the variance and the MAD estimator. If the retained core is
%   Gaussian, MAD/SD -> 1, skew -> 0, excess kurtosis -> 0, and the two
%   estimators of sigma_buoy agree.
%
%   Name/value arguments:
%     'Plot'  draw Q-Q plots of the buoy differences before and after their own
%             clip                                            (default true)
%
%     'Generation'  matchup generation, 'v2' or 'lonfix' (default 'v2', Task #38)
%
%   See also PAIRWISE_ESTIMATOR_STATS, ITERATIVE_CLIP, OUTLIER_ATTRIBUTION.

    p = inputParser;
    p.addParameter('Plot', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Generation', 'v2', @(s) ischar(s) || isstring(s));   % Task #38
    p.parse(varargin{:});

    P = build_preclip_matchups('Generation', p.Results.Generation);
    A = P.l2eqa_amsre_sst;
    M = P.conv_modis_sst_cs;
    B = P.buoy_sst;
    ok = isfinite(A) & isfinite(M) & isfinite(B);
    A = A(ok); M = M(ok); B = B(ok);
    N = numel(A);
    fprintf('\nbuoy_clip_gaussianity: N = %d pre-clip triples\n', N);

    kAM = iterative_clip(A - M, 3);
    kMB = iterative_clip(M - B, 3);
    kAB = iterative_clip(A - B, 3);

    defs = {'none',  true(N,1); ...
            'A-M',   kAM; ...
            'M-B',   kMB; ...
            'A-B',   kAB; ...
            'all',   kAM & kMB & kAB};

    R.N = N;
    for j = 1:size(defs,1)
        nm = defs{j,1};  k = defs{j,2};
        S  = block(A(k), M(k), B(k));
        S.clip = nm;
        S.frac_removed = 1 - sum(k)/N;
        R.(matlab.lang.makeValidName(nm)) = S;
        show(nm, S);
    end

    % ---- the direct Gaussianity test on the buoy pairs ---------------------
    fprintf('\nGaussianity of the retained core, buoy-containing pairs\n');
    fprintf('  clip on its own pair, then compare the core with a Gaussian of the same SD:\n');
    % The benchmark is NOT MAD/SD = 1. Truncating a Gaussian at 3 sigma removes
    % variance but almost no MAD, so a perfectly Gaussian core put through this
    % same iterative clip lands above 1. Measure that benchmark rather than
    % assume it.
    rng(20260829, 'twister');
    g  = randn(N, 1);
    kg = iterative_clip(g, 3);
    bm = shape(g(kg));
    fprintf('  benchmark: a Gaussian of the same N through the SAME iterative clip\n');
    fprintf('             keeps %.4f, MAD/SD %.4f, skew %+.2f, ex.kurt %+.3f\n', ...
            sum(kg)/N, bm.madsd, bm.skew, bm.exkurt);
    R.gaussian_benchmark = bm;
    R.gaussian_benchmark.frac_kept = sum(kg)/N;

    fprintf('  pair   frac kept    SD      1.4826MAD   MAD/SD   (bench %.4f)   skew   ex.kurt   q99span/N   q99.9span/N\n', bm.madsd);
    R.core = struct();
    for pr = ["M-B" "A-B" "A-M"]
        switch pr
            case "M-B", d = M - B; k = kMB;
            case "A-B", d = A - B; k = kAB;
            case "A-M", d = A - M; k = kAM;
        end
        c  = d(k);
        s  = shape(c);
        % central spans relative to a Gaussian of the same SD; 1.0 = Gaussian
        q  = prctile(c - median(c), [0.05 0.5 99.5 99.95]);
        r99  = (q(3)-q(2)) / (s.sd * (norminv(0.995)  - norminv(0.005)));
        r999 = (q(4)-q(1)) / (s.sd * (norminv(0.9995) - norminv(0.0005)));
        s.r99 = r99; s.r999 = r999; s.frac_kept = sum(k)/N;
        fprintf('  %s   %8.4f  %7.4f  %9.4f  %7.4f  %14s  %6.2f  %8.2f  %10.3f  %12.3f\n', ...
                pr, s.frac_kept, s.sd, s.smad, s.madsd, '', s.skew, s.exkurt, r99, r999);
        R.core.(matlab.lang.makeValidName(pr)) = s;
    end

    if p.Results.Plot
        draw_qq(A, M, B, kMB, kAB);
    end

    out = matchup_source(char(p.Results.Generation)).matDir;   % per generation (Task #48)
    if ~isfolder(out), mkdir(out); end
    save(fullfile(out,'buoy_clip_gaussianity.mat'), '-struct', 'R');
    fprintf('\nsaved to %s\n', fullfile(out,'buoy_clip_gaussianity.mat'));
end

% ---------------------------------------------------------------------------
function S = block(A, M, B)
    S.AM = shape(A - M);
    S.AB = shape(A - B);
    S.MB = shape(M - B);
    S.N  = numel(A);
    S.sigma_sd  = solve3(S.AM.sd^2,   S.AB.sd^2,   S.MB.sd^2);
    S.sigma_mad = solve3(S.AM.smad^2, S.AB.smad^2, S.MB.smad^2);
    S.mad_over_sd_sigma = S.sigma_mad ./ S.sigma_sd;
end

function s = shape(d)
    d       = d(isfinite(d));
    s.n     = numel(d);
    s.mean  = mean(d);
    s.sd    = std(d);
    s.smad  = 1.4826 * median(abs(d - median(d)));
    s.madsd = s.smad / s.sd;
    s.skew  = skewness(d);
    s.exkurt= kurtosis(d) - 3;
end

function v = solve3(VAM, VAB, VMB)
    v2 = 0.5 * [VAM + VAB - VMB, VAM + VMB - VAB, VAB + VMB - VAM];
    v  = sqrt(max(v2, NaN));
end

function show(nm, S)
    fprintf('\nclip on %-5s  N = %d  (%.2f%% removed)\n', nm, S.N, 100*S.frac_removed);
    fprintf('  pair    mean       SD    1.4826MAD   MAD/SD    skew   ex.kurt\n');
    for pr = ["AM" "AB" "MB"]
        s = S.(pr);
        fprintf('  %s   %7.4f  %7.4f  %9.4f  %7.4f  %6.2f  %8.2f\n', ...
                pr, s.mean, s.sd, s.smad, s.madsd, s.skew, s.exkurt);
    end
    fprintf('  sigma  SD  %.3f %.3f %.3f    MAD %.3f %.3f %.3f    MAD/SD %.3f %.3f %.3f\n', ...
            S.sigma_sd, S.sigma_mad, S.mad_over_sd_sigma);
end

function draw_qq(A, M, B, kMB, kAB)
    fig = figure('Position', [100 100 900 700], 'Color', 'w');
    tl  = tiledlayout(fig, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');
    sets = {'M-B, all',       M - B,        true(numel(B),1); ...
            'M-B, own clip',  M - B,        kMB; ...
            'A-B, all',       A - B,        true(numel(B),1); ...
            'A-B, own clip',  A - B,        kAB};
    for j = 1:4
        d = sets{j,2}; d = d(sets{j,3});
        d = d - median(d);
        % subsample for a drawable Q-Q
        idx = round(linspace(1, numel(d), 20000));
        ds  = sort(d);  ds = ds(idx);
        th  = norminv((idx - 0.5) / numel(d)) * std(d);
        ax  = nexttile(tl);
        plot(ax, th, ds, '.', 'MarkerSize', 4); hold(ax, 'on');
        lim = max(abs([th(:); ds(:)]));
        plot(ax, [-lim lim], [-lim lim], 'r-');
        axis(ax, 'equal'); xlim(ax, [-lim lim]); ylim(ax, [-lim lim]);
        grid(ax, 'on');
        title(ax, sets{j,1});
        xlabel(ax, 'Gaussian quantile (\circC)');
        ylabel(ax, 'sample quantile (\circC)');
    end
    outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
    if isfolder(outdir)
        exportgraphics(fig, fullfile(outdir, 'buoy_clip_qq.pdf'), ...
                       'ContentType', 'image', 'Resolution', 200);
        fprintf('  wrote %s\n', fullfile(outdir, 'buoy_clip_qq.pdf'));
    end
end
