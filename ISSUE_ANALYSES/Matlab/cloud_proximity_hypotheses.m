function cloud_proximity_hypotheses
% CLOUD_PROXIMITY_HYPOTHESES  Task #38: which processing reproduces published Figure 8?
%
%   The published Figure 8 (cloud_proximity), from the external Python pipeline on
%   matchups_v2, gives sigma A/M/B = 0.400/0.287/0.239 at 0 invalid cells and
%   0.423/0.379/0.279 at 8. PLOT_CLOUD_PROXIMITY does not reproduce them. This
%   rebuilds the v2 cascade without stage 2 from the per-year files and solves bins
%   0 and 8 under each combination of: diurnal-warming cut applied or not, cool-skin
%   correction applied or not, 3-sigma clip within each bin / pooled / none.
%   Also prints the local hours of the daytime matchups below 6 m/s that survive
%   the diurnal cut (the low-wind points of published Figure 6, wind_speed).

    G = matchup_source('v2');  parts = {};
    for yr = 2002:2011
        X = read_matchup_year(G, yr);
        if isempty(X), continue, end
        X = X(ismember(X.buoy_platform_type, [2 3]), :);
        X = X(~isnan(X.buoy_sst) & ~isnan(X.l2eqa_amsre_sst) & ~isnan(X.l2eqa_conv_modis_sst) ...
              & ~isnan(X.l2eqa_amsre_wind_speed), :);
        parts{end+1} = table(X.l2eqa_amsre_sst, X.l2eqa_conv_modis_sst, X.buoy_sst, ...
            X.l2eqa_amsre_wind_speed, X.l2eqa_local_hour, logical(X.is_day), ...
            cellfun(@(c) sum(isnan(c)), X.l2eqa_modis_3x3), ...
            'VariableNames', {'A', 'M', 'B', 'ws', 'h', 'day', 'nn'}); %#ok<AGROW>
    end
    D = vertcat(parts{:});  clear parts X
    dw = (D.h >= 10 & D.h <= 16) & D.ws < 6;
    cs = -0.14 - 0.30 .* exp(-D.ws ./ 3.7);

    k = ~dw & D.day & D.ws < 6 & D.nn == 0;
    fprintf('\nFig 6: daytime, ws<6, surviving the cut: %d; local hour quantiles 0/5/50/95/100%%: %s\n', ...
        nnz(k), mat2str(quantile(D.h(k), [0 .05 .5 .95 1]), 3));
    fprintf('       daytime ws<6 removed by the cut: %d\n', nnz(dw & D.day & D.nn == 0));

    fprintf('\npublished    bin0 0.400 0.287 0.239   bin8 0.423 0.379 0.279\n');
    for useDW = [true false]
        for useCS = [true false]
            for clip = {'perbin', 'pooled', 'none'}
                base = true(height(D), 1);  if useDW, base = ~dw; end
                M = D.M;  if useCS, M = M - cs; end
                if strcmp(clip{1}, 'pooled')
                    kp = false(size(base));  kp(base) = iterative_clip(D.A(base) - M(base), 3);
                end
                s = nan(2, 3);  n = zeros(2, 1);
                for b = [0 8]
                    kb = base & D.nn == b;
                    switch clip{1}
                        case 'perbin', kk = false(size(kb)); kk(kb) = iterative_clip(D.A(kb) - M(kb), 3); kb = kk;
                        case 'pooled', kb = kb & kp;
                    end
                    sig = three_way_sigma(D.A(kb), M(kb), D.B(kb));
                    s(1 + (b == 8), :) = [sig.A sig.M sig.B];  n(1 + (b == 8)) = nnz(kb);
                end
                fprintf('DW %d CS %d %-6s  bin0 %.3f %.3f %.3f (N %d)  bin8 %.3f %.3f %.3f (N %d)\n', ...
                    useDW, useCS, clip{1}, s(1, :), n(1), s(2, :), n(2));
            end
        end
    end
end
