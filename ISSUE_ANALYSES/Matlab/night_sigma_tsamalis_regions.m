function R = night_sigma_tsamalis_regions()
% NIGHT_SIGMA_TSAMALIS_REGIONS  Our three-way sigma and the pairwise bound sd(A-B) in the
%   samples Tsamalis & Saunders (2018) report (Peter, LOG P584): all, day, night, and
%   night north and south of 35 S, on the post-clip headline table (MATCHUP_SOURCE('pcmask')).
%   sd(A-B) bounds sigma_AMSR-E whatever r_AM (Section 6.2).
%
%   Used by: ISSUE_ANALYSES/aatsr_three_way_comparison/.
%   See also THREE_WAY_SIGMA, ZONAL_SIGMA_BY_SEASON.

    S = matchup_source('pcmask');
    T = read_matchup_table(S.derived('filtered'), {'buoy_sst', 'l2eqa_amsre_sst', ...
        'conv_modis_sst_cs', 'l2eqa_lat', 'is_day'});
    A = double(T.l2eqa_amsre_sst);  M = double(T.conv_modis_sst_cs);  B = double(T.buoy_sst);
    day = logical(T.is_day);  lat = double(T.l2eqa_lat);
    sel = {true(size(day)), day, ~day, ~day & lat >= -35, ~day & lat < -35};
    names = {'all', 'day', 'night', 'night, north of 35S', 'night, south of 35S'};
    R = struct('name', names, 'N', [], 'sA', [], 'sM', [], 'sB', [], 'sdAB', [], 'sdMB', [], 'meanLat', []);
    for k = 1:numel(sel)
        i = sel{k};  t = three_way_sigma(A(i), M(i), B(i));
        R(k).N = nnz(i);  R(k).sA = t.A;  R(k).sM = t.M;  R(k).sB = t.B;
        R(k).sdAB = std(A(i) - B(i));  R(k).sdMB = std(M(i) - B(i));  R(k).meanLat = mean(lat(i));
        fprintf('%-22s N %8d  sA %.4f  sM %.4f  sB %.4f  sd(A-B) %.4f  sd(M-B) %.4f  mean lat %6.1f\n', ...
                names{k}, R(k).N, t.A, t.M, t.B, R(k).sdAB, R(k).sdMB, R(k).meanLat);
    end
end
