function D = check_zonal_differences(tag)
% CHECK_ZONAL_DIFFERENCES  Are the between-stratum differences quoted in Sections 6.5 and 8
%   larger than sampling noise?  (Peter, LOG P571.)
%
%   D = CHECK_ZONAL_DIFFERENCES() loads <S.matDir>/zonal_sigma_<tag>.mat (default 'var',
%   written by ZONAL_SIGMA_BY_SEASON with nBoot > 0) and, band by band, prints each
%   difference the text quotes with its z = d / sqrt(sd1^2 + sd2^2), the two bootstrap
%   SDs treated as independent.  |z| >= 1.96 is flagged 'ok', otherwise 'NOISE'.
%     day - night, sigma_A and sigma_M        (all months)
%     local winter - local summer, sigma_A and sigma_M  (DJF/JJA, day and night pooled;
%                                             north: DJF - JJA, south: JJA - DJF)
%   Seasonal pairs need >= minNSeason matchups in both seasons.
%
%   See also ZONAL_SIGMA_BY_SEASON, ZONAL_SIGMA_BOOTSTRAP.

    if nargin < 1 || isempty(tag), tag = 'var'; end
    S = matchup_source('pcmask');
    Z = load(fullfile(S.matDir, sprintf('zonal_sigma_%s.mat', tag)));
    e = Z.edges;  nb = numel(Z.ctr);  sig = Z.sig;  sd = Z.sd;
    lab = @(j) sprintf('%4d to %4d', e(j), e(j+1));
    names = {'sigma_A', 'sigma_M'};

    fprintf('day - night (all months), z = d / sqrt(sd_day^2 + sd_night^2)\n');
    D.dayNight = nan(nb, 2, 2);
    for k = 1:2
        fprintf('  %s\n', names{k});
        for j = 1:nb
            d = sig(j, 5, 2, k + 1) - sig(j, 5, 3, k + 1);
            z = d / hypot(sd(j, 5, 2, k), sd(j, 5, 3, k));
            D.dayNight(j, k, :) = [d z];
            fprintf('    %s  d %+7.4f  z %+6.1f  %s\n', lab(j), d, z, flag(z));
        end
    end

    fprintf('\nlocal winter - local summer (day and night pooled; DJF vs JJA)\n');
    D.winter = nan(nb, 2, 2);
    for k = 1:2
        fprintf('  %s\n', names{k});
        for j = 1:nb
            if all(sig(j, [1 3], 1, 1) >= Z.minNSeason)
                d = sig(j, 1, 1, k + 1) - sig(j, 3, 1, k + 1);     % DJF - JJA
                if Z.ctr(j) < 0, d = -d; end                       % south: JJA - DJF
                z = d / hypot(sd(j, 1, 1, k), sd(j, 3, 1, k));
                D.winter(j, k, :) = [d z];
                fprintf('    %s  d %+7.4f  z %+6.1f  %s\n', lab(j), d, z, flag(z));
            end
        end
    end
end

function s = flag(z)
    if abs(z) >= 1.96, s = 'ok'; else, s = 'NOISE'; end
end
