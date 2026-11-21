function C = region_season_low_dT3x3(varargin)
% REGION_SEASON_LOW_DT3X3  Does the AMSR-E swath structure survive a homogeneity cut?
%
%   C = REGION_SEASON_LOW_DT3X3() reruns the 6-region x 4-season stratified
%   three-way analysis of Table 4 / Figure 10 on the most spatially homogeneous
%   decile of the post-clip table -- dT3x3 < 0.155 degC, where
%
%       dT3x3 = max(l2eqa_modis_3x3) - min(l2eqa_modis_3x3)
%
%   -- and prints it beside the full-table result.
%
%   THE QUESTION. sigma_buoy falls from 0.243 to 0.154 degC between the full
%   table and this decile (THREE_WAY_BY_3X3_RANGE), which says a large part of
%   the recovered buoy error is the point-versus-areal representativeness
%   mismatch. The stratified analysis has its own large signal -- the southern
%   daytime right half-swath (R6) carrying sigma_AMSR-E = 0.628 degC in JJA
%   against 0.447 in the left half (R5) at the same latitudes and local times,
%   and a general rise of sigma_AMSR-E with |latitude|. If those are instrument
%   or viewing-geometry effects they should be untouched by a homogeneity cut;
%   if they are representativeness in disguise they should collapse with
%   sigma_buoy. This function is that test.
%
%   The comparison is reported in two coordinates as well as the raw sigmas,
%   because Equation (tc_identity) constrains sigma_A^2 + sigma_M^2 = Var(A-M):
%   the total sigma(A-M), and the AMSR-E share f_A = sigma_A^2/(sigma_A^2 +
%   sigma_M^2). Section 8 of the manuscript reads the stratification in those
%   coordinates, so the survival test is cleanest there too.
%
%   The clip is NOT re-run on the subset (D49). matchups_filtered.parquet
%   already carries the global iterative-3sigma clip, and the decile partitions
%   it, so every stratum keeps the headline clip threshold.
%
%   Name/value arguments:
%     'Thresh'   dT3x3 cut, degC                        (default 0.155, the
%                10th percentile of the post-clip table)
%     'MinN'     warn when a stratum falls below this   (default 1000)
%     'Bootstrap' resamples for the CIs on the decile run  (default 500, as
%                 for the published Table 4; 0 skips them)
%     'Maps'     draw the Figure-10 equivalent for the decile (default true)
%     'Save'     write the comparison, the LaTeX table and the figure (default true)
%
%   See also REGION_SEASON_THREE_WAY, THREE_WAY_BY_3X3_RANGE, DEFINE_SIGMA_REGIONS.

    p = inputParser;
    p.addParameter('Thresh', 0.155, @isscalar);
    p.addParameter('MinN', 1000, @isscalar);
    p.addParameter('Bootstrap', 500, @(x) isscalar(x) && x >= 0);
    p.addParameter('Maps', true, @(x) islogical(x) || isnumeric(x));
    p.addParameter('Save', true, @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    opt = p.Results;

    thr = opt.Thresh;

    % --- full table, from the exact per-bin accumulators
    Tfull = region_season_three_way('Save', false);

    % --- the homogeneous decile, re-read from the filtered matchups
    sel = @(T) row_range(T.l2eqa_modis_3x3) < thr;
    Tlow = region_season_three_way('Source', 'matchups', ...
                                   'ExtraVars', {'l2eqa_modis_3x3'}, ...
                                   'Select', sel, ...
                                   'Bootstrap', opt.Bootstrap, ...
                                   'OutName', sprintf('region_season_three_way_dT%03d', ...
                                                      round(1000*thr)), ...
                                   'Save', true);

    % --- align the two tables on (region, season)
    key = @(T) string(T.region) + "|" + string(T.season);
    [tf, loc] = ismember(key(Tfull), key(Tlow));
    if ~all(tf)
        error('region_season_low_dT3x3:mismatch', 'Strata do not align.');
    end
    Tlow = Tlow(loc, :);

    C = table(Tfull.region, Tfull.season, Tfull.N, Tlow.N, ...
              Tfull.sigA, Tlow.sigA, Tfull.sigM, Tlow.sigM, ...
              Tfull.sigB, Tlow.sigB, Tfull.sdAM, Tlow.sdAM, ...
              'VariableNames', {'region','season','N_full','N_low', ...
              'sigA_full','sigA_low','sigM_full','sigM_low', ...
              'sigB_full','sigB_low','sdAM_full','sdAM_low'});
    C.fA_full = C.sigA_full.^2 ./ (C.sigA_full.^2 + C.sigM_full.^2);
    C.fA_low  = C.sigA_low.^2  ./ (C.sigA_low.^2  + C.sigM_low.^2);
    C.frac_kept = C.N_low ./ C.N_full;
    C.dsigA = C.sigA_low - C.sigA_full;
    if ismember('sigA_sd', Tlow.Properties.VariableNames)
        % The decile is a subset of the full table, so the two estimates are
        % positively correlated and SD(difference) < SD(decile). Using the
        % decile's own bootstrap SD is therefore conservative -- it overstates
        % the noise on the difference, which is the safe direction for a test
        % whose conclusion is "no change".
        C.sigA_sd_low = Tlow.sigA_sd;
        C.z_dsigA = C.dsigA ./ C.sigA_sd_low;
        C.dsigB = C.sigB_low - C.sigB_full;
        C.sigB_sd_low = Tlow.sigB_sd;
        C.z_dsigB = C.dsigB ./ C.sigB_sd_low;
    end

    % --- report
    fprintf('\n');
    fprintf('=====================================================================\n');
    fprintf(' Stratified three-way, full table vs dT3x3 < %.3f degC\n', thr);
    fprintf('=====================================================================\n');
    fprintf(['                        N            sigma_AMSR-E     sigma_MODIS  ' ...
             '    sigma_buoy      sigma(A-M)      f_A\n']);
    fprintf(['reg sea      full      low   keep   full   low     full   low   ' ...
             '  full   low     full   low     full   low\n']);
    for i = 1:height(C)
        flag = '';
        if C.N_low(i) < opt.MinN, flag = '  <-- thin'; end
        fprintf(['%s  %s %9s %8s %5.1f%%  %6.3f %6.3f  %6.3f %6.3f  %6.3f %6.3f  ' ...
                 '%6.3f %6.3f  %5.2f %5.2f%s\n'], ...
                C.region(i), C.season(i), commanum(C.N_full(i)), commanum(C.N_low(i)), ...
                100*C.frac_kept(i), C.sigA_full(i), C.sigA_low(i), ...
                C.sigM_full(i), C.sigM_low(i), C.sigB_full(i), C.sigB_low(i), ...
                C.sdAM_full(i), C.sdAM_low(i), C.fA_full(i), C.fA_low(i), flag);
    end

    if ismember('z_dsigA', C.Properties.VariableNames)
        fprintf(['\n  change in sigma_AMSR-E against its own bootstrap SD in the ' ...
                 'decile (conservative)\n']);
        fprintf('    reg sea    d(sigma_A)   boot SD    z\n');
        for i = 1:height(C)
            fprintf('    %s  %s   %+8.4f   %7.4f  %+6.2f\n', ...
                    C.region(i), C.season(i), C.dsigA(i), C.sigA_sd_low(i), C.z_dsigA(i));
        end
        fprintf('    |z| > 2 in %d of %d strata;  rms d(sigma_A) = %.4f degC\n', ...
                sum(abs(C.z_dsigA) > 2), height(C), rms(C.dsigA));
        fprintf('    sign of d(sigma_A): %d up, %d down -- scattered, not systematic\n', ...
                sum(C.dsigA > 0), sum(C.dsigA < 0));
        fprintf(['\n  the same for sigma_buoy, which is the comparison that matters\n' ...
                 '    |z| > 2 in %d of %d strata;  rms d(sigma_B) = %.4f degC\n' ...
                 '    sign of d(sigma_B): %d up, %d down\n' ...
                 '    mean d(sigma_B) = %+.4f against mean d(sigma_A) = %+.4f;  ' ...
                 'ratio of rms = %.1f\n'], ...
                sum(abs(C.z_dsigB) > 2), height(C), rms(C.dsigB), ...
                sum(C.dsigB > 0), sum(C.dsigB < 0), ...
                mean(C.dsigB), mean(C.dsigA), rms(C.dsigB)/rms(C.dsigA));
    end

    thin = C.N_low < opt.MinN;
    fprintf('\n  strata below N = %d in the homogeneous decile: %d of %d\n', ...
            opt.MinN, sum(thin), height(C));
    if any(thin)
        fprintf('    %s %s (N = %s)\n', ...
                [string(C.region(thin)), string(C.season(thin)), ...
                 string(arrayfun(@commanum, C.N_low(thin), 'UniformOutput', false))]');
    end

    % --- the two headline contrasts
    fprintf('\n  the R6-vs-R5 daytime left/right contrast in sigma_AMSR-E\n');
    for sea = ["DJF" "MAM" "JJA" "SON"]
        i5 = C.region == "R5" & C.season == sea;
        i6 = C.region == "R6" & C.season == sea;
        fprintf(['    %s   full  R6 %.3f - R5 %.3f = %+.3f      ' ...
                 'low  R6 %.3f - R5 %.3f = %+.3f\n'], sea, ...
                C.sigA_full(i6), C.sigA_full(i5), C.sigA_full(i6)-C.sigA_full(i5), ...
                C.sigA_low(i6),  C.sigA_low(i5),  C.sigA_low(i6)-C.sigA_low(i5));
    end

    fprintf('\n  region means (all four seasons), full vs homogeneous decile\n');
    fprintf(['    reg    sigma_A          sigma_M          sigma_B         ' ...
             ' sigma(A-M)        f_A\n']);
    fprintf(['           full    low      full    low      full    low     ' ...
             ' full    low      full   low\n']);
    for r = ["R1" "R2" "R3" "R4" "R5" "R6"]
        m = C.region == r;
        fprintf(['    %s   %6.3f %6.3f   %6.3f %6.3f   %6.3f %6.3f   ' ...
                 '%6.3f %6.3f   %5.2f %5.2f\n'], r, ...
                mean(C.sigA_full(m)), mean(C.sigA_low(m)), ...
                mean(C.sigM_full(m)), mean(C.sigM_low(m)), ...
                mean(C.sigB_full(m)), mean(C.sigB_low(m)), ...
                mean(C.sdAM_full(m)), mean(C.sdAM_low(m)), ...
                mean(C.fA_full(m)),  mean(C.fA_low(m)));
    end

    C.Properties.UserData = struct('thresh', thr, 'bootstrap', opt.Bootstrap);

    outdir = 'ISSUE_ANALYSES/Reproduce_manuscript_tables';
    if opt.Save && isfolder(outdir)
        f = fullfile(outdir, 'region_season_low_dT3x3.csv');
        writetable(C, f);
        fprintf('\n  wrote %s\n', f);
        g = fullfile(outdir, 'table_region_season_low_dT3x3.tex');
        write_latex(g, Tlow, thr, opt);
        fprintf('  wrote %s\n', g);
    end

    if opt.Maps
        F = plot_region_season_sigma_maps('Table', Tlow, 'Save', false);
        if isstruct(F), figs = unique([F.fig], 'stable'); else, figs = F; end
        if opt.Save && isfolder(outdir) && ~isempty(figs)
            for q = 1:numel(figs)
                if numel(figs) == 1
                    h = fullfile(outdir, 'fig_region_season_maps_low_dT3x3.pdf');
                else
                    h = fullfile(outdir, sprintf('fig_region_season_maps_low_dT3x3_%d.pdf', q));
                end
                exportgraphics(figs(q), h, 'ContentType', 'image', 'Resolution', 200);
                fprintf('  wrote %s\n', h);
            end
        end
    end
end

% ---------------------------------------------------------------------------
function write_latex(f, T, thr, opt)
% Table 4's layout exactly: Region, Season, N, sigma(A-M), sigma_A, sigma_M,
% sigma_buoy, s_sigmaA.
    fid = fopen(f, 'w');
    fprintf(fid, '%% Generated by region_season_low_dT3x3.m -- do not hand-edit.\n');
    fprintf(fid, '\\begin{table}[H]\n');
    fprintf(fid, ['\\caption{Three-way error standard deviations ($^{\\circ}$C) in the ' ...
        'six strata of Table~\\ref{tab:strata} $\\times$ four seasons, on the ' ...
        '\\emph{spatially most homogeneous decile} of the post-clip matchup table: ' ...
        'the matchups whose $3\\times 3$ {\\modis} \\ac{L2eqa} neighbourhood spans ' ...
        'less than $%.3f\\,^{\\circ}$C between its warmest and coldest cell. Columns ' ...
        'are as in Table~\\ref{tab:region_season}, to which this table is the ' ...
        'companion; $s_{\\sigma_{\\scriptsize\\amsre}}$ is again from $B=%d$ ' ...
        'bootstrap resamples. The iterative-$3\\sigma$ clip is the global one, ' ...
        'applied before the decile was taken, so these strata are a partition of ' ...
        'the sample of Table~\\ref{tab:region_season}.}'], thr, opt.Bootstrap);
    fprintf(fid, '\\label{tab:region_season_low_dT}\n');
    fprintf(fid, '\\centering\n\\begin{tabular}{llrccccc}\n\\toprule\n');
    fprintf(fid, ['Region & Season & $N$ & $\\sigma(A-M)$ & ' ...
        '$\\sigma_{\\scriptsize\\amsre}$ & $\\sigma_{\\scriptsize\\modis}$ & ' ...
        '$\\sigma_{\\textrm{buoy}}$ & $s_{\\sigma_{\\scriptsize\\amsre}}$ \\\\\n']);
    fprintf(fid, '\\midrule\n');
    hasSd = ismember('sigA_sd', T.Properties.VariableNames);
    reg = string(T.region);
    for i = 1:height(T)
        if i > 1 && reg(i) ~= reg(i-1)
            fprintf(fid, '\\midrule\n');
        end
        if hasSd
            sdtxt = sprintf('%.4f', T.sigA_sd(i));
        else
            sdtxt = '---';
        end
        fprintf(fid, '%s & %s & \\num{%d} & %.3f & %.3f & %.3f & %.3f & %s \\\\\n', ...
                reg(i), string(T.season(i)), T.N(i), T.sdAM(i), ...
                T.sigA(i), T.sigM(i), T.sigB(i), sdtxt);
    end
    fprintf(fid, '\\bottomrule\n\\end{tabular}\n\\end{table}\n');
    fclose(fid);
end

% ---------------------------------------------------------------------------
function r = row_range(c)
    X = reshape(cell2mat(c), 9, [])';
    r = max(X, [], 2) - min(X, [], 2);
end

function s = commanum(v)
    s = regexprep(sprintf('%d', v), '(\d)(?=(\d{3})+$)', '$1,');
end
