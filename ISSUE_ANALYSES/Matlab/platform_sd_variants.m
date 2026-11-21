function platform_sd_variants(gen)
% PLATFORM_SD_VARIANTS  Task #38: which matchup base gives Sec 5's pairwise sd by platform?
%
%   Sec 5 says ships and coastal moorings show pairwise sd of 1.0-2.2 degC against
%   0.4-0.6 for drifters and tropical moorings. UNSCRIPTED_TEXT_NUMBERS, on the cascade
%   without the platform filter, does not give that range. This prints sd(A-B) and
%   sd(M-B) per iQuam platform type on four nested bases, no clip:
%     raw      every matchup row with A, M (convolved) and B present
%     +wind    and the AMSR-E wind present (cascade stage 3)
%     +3x3     and the 3x3 MODIS neighbourhood all valid (stage 2)
%     +DW      and outside the diurnal-warming exclusion (stage 4)
%   GEN is 'v2' (default; the published numbers' data) or 'lonfix'.

    if nargin < 1, gen = 'v2'; end
    G = matchup_source(gen);  aCol = G.amsreCol;  parts = {};
    for yr = 2002:2011
        X = read_matchup_year(G, yr);
        if isempty(X), continue, end
        ok = ~isnan(X.buoy_sst) & ~isnan(X.(aCol)) & ~isnan(X.l2eqa_conv_modis_sst);
        X = X(ok, :);
        w  = ~isnan(X.l2eqa_amsre_wind_speed);
        v3 = cellfun(@(c) ~any(isnan(c)), X.l2eqa_modis_3x3);
        dw = (X.l2eqa_local_hour >= 10 & X.l2eqa_local_hour <= 16) & X.l2eqa_amsre_wind_speed < 6;
        parts{end+1} = table(X.(aCol) - X.buoy_sst, X.l2eqa_conv_modis_sst - X.buoy_sst, ...
            double(X.buoy_platform_type), w, v3, ~dw, ...
            'VariableNames', {'AB', 'MB', 'pt', 'w', 'v3', 'ndw'}); %#ok<AGROW>
    end
    D = vertcat(parts{:});
    bases = {'raw', true(height(D), 1); '+wind', D.w; '+3x3', D.w & D.v3; '+DW', D.w & D.v3 & D.ndw};
    fprintf('%s: sd(A-B) / sd(M-B) by platform type (1 ship, 2 drifter, 3 tropical moored, 4 coastal moored, 5 Argo, 7 hi-res drifter)\n', gen);
    fprintf('%-6s', 'type');  fprintf('%26s', bases{:, 1});  fprintf('\n');
    for t = unique(D.pt)'
        fprintf('%-6d', t);
        for b = 1:size(bases, 1)
            k = bases{b, 2} & D.pt == t;
            fprintf('   %9d %6.3f /%6.3f', nnz(k), std(D.AB(k)), std(D.MB(k)));
        end
        fprintf('\n');
    end
end
