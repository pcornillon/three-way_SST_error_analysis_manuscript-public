function vapor_correction_effect(gen, split)
%VAPOR_CORRECTION_EFFECT  Task #78: on the 'pcmask1v' post-clip table, A-B and A-M with and without the
%   vapour correction, for the rows where it is non-zero, by vapour class and by latitude band.
%   VAPOR_CORRECTION_EFFECT(GEN, 'daynight') repeats the vapour classes for day and night separately
%   (is_day), to see whether a near-surface (diurnal) temperature difference explains the pattern.
%   A = corrected L2eqa_AMSR_E_SST, A0 = L2eqa_AMSR_E_SST_uncorrected, M = conv_modis_sst_cs, B = buoy_sst.
    if nargin < 1 || isempty(gen), gen = 'pcmask1v'; end
    if nargin < 2, split = ''; end
    G = matchup_source(gen);
    T = parquetread(G.derived('filtered'), 'SelectedVariableNames', {'L2eqa_AMSR_E_SST', ...
        'L2eqa_AMSR_E_SST_uncorrected', 'conv_modis_sst_cs', 'buoy_sst', 'l2eqa_amsre_water_vapor', ...
        'l2eqa_amsre_vapor_correction', 'buoy_lat', 'is_day'});
    A = T.L2eqa_AMSR_E_SST;  A0 = T.L2eqa_AMSR_E_SST_uncorrected;  M = T.conv_modis_sst_cs;  B = T.buoy_sst;
    c = T.l2eqa_amsre_vapor_correction;  v = T.l2eqa_amsre_water_vapor;
    fprintf('%s post-clip table: %d rows; correction non-zero in %d\n', gen, height(T), sum(c ~= 0));
    if strcmpi(split, 'daynight')
        E = [0 6 8 9 10 11 12 inf];  nm = {'night', 'day'};
        for d = [0 1]
            for k = 1:numel(E) - 1
                row(sprintf('%s vapour %g-%g mm', nm{d + 1}, E(k), E(k + 1)), T.is_day == d & v >= E(k) & v < E(k + 1));
            end
        end
        return
    end
    row('all rows', true(height(T), 1));
    row('correction non-zero', c ~= 0);
    E = [0 6 8 9 10 11 12 inf];
    for k = 1:numel(E) - 1
        row(sprintf('vapour %g-%g mm', E(k), E(k + 1)), v >= E(k) & v < E(k + 1));
    end
    for b = [-70 -60 -50 -40 40 50 60]
        row(sprintf('lat %d..%d', b, b + 10), T.buoy_lat >= b & T.buoy_lat < b + 10);
    end
    function row(name, s)
        dAB0 = A0(s) - B(s);  dAB = A(s) - B(s);  dAM0 = A0(s) - M(s);  dAM = A(s) - M(s);
        fprintf('%-26s N %7d | mean c %+.3f | A-B mean %+.3f -> %+.3f  sd %.4f -> %.4f | A-M mean %+.3f -> %+.3f  sd %.4f -> %.4f\n', ...
            name, sum(s), mean(c(s)), mean(dAB0), mean(dAB), std(dAB0), std(dAB), mean(dAM0), mean(dAM), std(dAM0), std(dAM));
    end
end
