function R = modis_scale_sigma(gen)
% MODIS_SCALE_SIGMA  How much does averaging reduce the MODIS error?
%
%   R = MODIS_SCALE_SIGMA() uses the headline matchups (MATCHUP_SOURCE('pcmask'),
%   post-clip filtered table) and reports, for the three MODIS representations --
%   1 km (regridded_sst_center, the pixel nearest the buoy), L2eqa (10 km cell
%   average) and convolved (L2eqa convolved to the AMSR-E footprint) -- the
%   SD of MODIS minus buoy and the three-way sigma of each, all cool-skin
%   corrected as in APPENDIX_REGION_SIGMA_PROFILES, on the common rows.  Also the
%   number of 1 km pixels in each L2eqa cell (l2eqa_modis_num), which sets the
%   reduction expected if the 1 km error were uncorrelated between pixels.
%
%   Used by: ISSUE_ANALYSES/modis_error_scale/ (Section 4 argument).
%   See also APPENDIX_REGION_SIGMA_PROFILES, THREE_WAY_SIGMA.

    if nargin < 1 || isempty(gen), gen = 'pcmask'; end
    raw_md(gen);
    G = matchup_source(gen);
    T = read_matchup_table(G.derived('filtered'), {'buoy_sst', 'regridded_sst_center', ...
        'l2eqa_amsre_sst', 'conv_modis_sst_cs', 'l2eqa_modis_sst', 'l2eqa_amsre_wind_speed', ...
        'l2eqa_modis_num'});
    dT = -0.14 - 0.30 .* exp(-double(T.l2eqa_amsre_wind_speed) ./ 3.7);
    A  = double(T.l2eqa_amsre_sst);  B = double(T.buoy_sst);
    M.conv  = double(T.conv_modis_sst_cs);
    M.l2eqa = double(T.l2eqa_modis_sst) - dT;
    M.km1   = double(T.regridded_sst_center) - dT;
    n = double(T.l2eqa_modis_num);
    ok = isfinite(A) & isfinite(B) & isfinite(M.conv) & isfinite(M.l2eqa) & isfinite(M.km1);
    fprintf('Generation %s: %d filtered rows, %d with all three MODIS values\n', gen, height(T), nnz(ok));
    fprintf('1 km pixels per L2eqa cell: median %g, 10th pct %g, 90th pct %g\n', ...
            median(n(ok)), prctile(n(ok), 10), prctile(n(ok), 90));
    R = struct('gen', gen, 'N', nnz(ok), 'nMedian', median(n(ok)));
    for f = {'km1', 'l2eqa', 'conv'}
        m = M.(f{1});
        d = m(ok) - B(ok);
        s = three_way_sigma(A(ok), m(ok), B(ok));
        R.(f{1}) = struct('sdMB', std(d), 'robustSdMB', 1.4826 * mad(d, 1), ...
                          'sigA', s.A, 'sigM', s.M, 'sigB', s.B);
        fprintf('  %-6s  SD(M-B) %.4f  robust SD(M-B) %.4f | three-way sigA %.4f  sigM %.4f  sigB %.4f\n', ...
                f{1}, std(d), 1.4826 * mad(d, 1), s.A, s.M, s.B);
    end
end

function raw_md(gen)
% SD of MODIS minus buoy on the unfiltered matchups: drifters and tropical moorings
% (platform types 2, 3) in the D66 period, a finite 1 km and L2eqa MODIS value, and
% nothing else -- no cascade, no cool-skin correction, no clip (Peter, P33).
    S = matchup_source(gen);
    cols = {'buoy_sst','buoy_platform_type','regridded_sst_center','l2eqa_modis_sst', ...
            'l2eqa_modis_num','year','month'};
    [d1, de, nn] = deal({});
    for yr = 2002:2011
        T = parquetread(fullfile(S.dataDir, sprintf('matchups_%d.parquet', yr)), 'SelectedVariableNames', cols);
        ym = double(T.year)*12 + double(T.month);
        k = ym >= S.period(1)*12 + S.period(2) & ym <= S.period(3)*12 + S.period(4) ...
            & ismember(T.buoy_platform_type, [2 3]) & isfinite(T.buoy_sst) ...
            & isfinite(T.regridded_sst_center) & isfinite(T.l2eqa_modis_sst);
        b = double(T.buoy_sst(k));
        d1{end+1} = double(T.regridded_sst_center(k)) - b;  %#ok<AGROW>
        de{end+1} = double(T.l2eqa_modis_sst(k)) - b;       %#ok<AGROW>
        nn{end+1} = double(T.l2eqa_modis_num(k));            %#ok<AGROW>
    end
    d1 = vertcat(d1{:});  de = vertcat(de{:});  nn = vertcat(nn{:});
    fprintf('UNFILTERED (platform 2,3, D66 period, finite 1 km and L2eqa MODIS): N %d\n', numel(d1));
    fprintf('  1 km pixels per L2eqa cell: median %g, 10th pct %g, 90th pct %g\n', median(nn), prctile(nn,10), prctile(nn,90));
    fprintf('  1 km  : mean %+.4f  SD %.4f  robust SD %.4f\n', mean(d1), std(d1), 1.4826*mad(d1,1));
    fprintf('  L2eqa : mean %+.4f  SD %.4f  robust SD %.4f\n\n', mean(de), std(de), 1.4826*mad(de,1));
end
