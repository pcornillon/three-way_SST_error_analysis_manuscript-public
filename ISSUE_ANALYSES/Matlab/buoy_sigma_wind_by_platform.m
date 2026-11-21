% BUOY_SIGMA_WIND_BY_PLATFORM  Night-time sigma_buoy by AMSR-E wind, all platforms vs drifters only,
% with the drifters' median 3x3 L2eqa MODIS spread. Script, not function; run as written for LOG P857
% (2026-11-10): does sigma_buoy rise with wind because of the moored/drifter mix or the 3x3 spread?
% Platform codes: 2 = drifting, 3 = tropical moored. Run from the repo root with ISSUE_ANALYSES/Matlab on the path.
S = matchup_source('pcmask1c');
T = read_matchup_table(S.derived('filtered'), {'buoy_sst','l2eqa_amsre_sst','conv_modis_sst_cs', ...
    'l2eqa_amsre_wind_speed','buoy_platform_type','l2eqa_modis_3x3','is_day'});
A = double(T.l2eqa_amsre_sst); M = double(T.conv_modis_sst_cs); B = double(T.buoy_sst);
W = double(T.l2eqa_amsre_wind_speed); pt = string(T.buoy_platform_type); night = ~logical(T.is_day);
sp = cellfun(@(v) std(double(v),'omitnan'), T.l2eqa_modis_3x3);
u = unique(pt); for k=1:numel(u), fprintf('platform %s: %d\n', u(k), nnz(pt==u(k))); end
e = [0 2 4 6 8 10 12 14 20];
fprintf('\n%-6s | %-26s | %-26s | %s\n','wind','all: N  fracMoored  sigB','drifters night: N  sigA sigM sigB','drifters night median spread');
for k = 1:numel(e)-1
    i = W>=e(k) & W<e(k+1) & night;
    fm = nnz(i & pt~=pt(1) & contains(lower(pt),'moor') | (i & contains(pt,'3')))/max(nnz(i),1);
    ta = three_way_sigma(A(i),M(i),B(i));
    d = i & (contains(lower(pt),'drift') | pt=="2");
    td = three_way_sigma(A(d),M(d),B(d));
    fprintf('%2d-%-3d | %7d %5.2f %6.3f | %7d %6.3f %6.3f %6.3f | %6.3f\n', e(k), e(k+1), nnz(i), fm, ta.B, nnz(d), td.A, td.M, td.B, median(sp(d)));
end
