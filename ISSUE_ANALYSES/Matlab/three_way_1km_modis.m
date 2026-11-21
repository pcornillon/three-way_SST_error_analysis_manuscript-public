function R = three_way_1km_modis(yr, whichField)
% THREE_WAY_1KM_MODIS  Three-way analysis with the 1 km MODIS pixel nearest the
%   buoy in place of the L2eqa footprint-convolved MODIS value.
%
%   R = THREE_WAY_1KM_MODIS(2002)             runs both 1 km fields, separately
%   R = THREE_WAY_1KM_MODIS(2002,'regridded') runs only regridded_sst_center
%   R = THREE_WAY_1KM_MODIS(2002,'SST_In')    runs only SST_In_center
%
%   The manuscript's M is l2eqa_conv_modis_sst: 1 km MODIS averaged onto the
%   10 km L2eqa grid and then convolved with the AMSR-E footprint, so M and A
%   share a scale of ~50 km and the buoy -- a point measurement -- does not.
%   The new parquet carries the full-resolution alternative, so M can instead be
%   a single 1 km pixel, putting M and B on nearly a common scale and leaving A
%   as the odd one out.
%
%   THE TWO FIELDS ARE RUN AS TWO SEPARATE ANALYSES (Peter, 2026-09-12), not as
%   two columns of one, because they are not the same measurement:
%
%     regridded_sst_center -- from regridded_sst, the URI MR2019 field that the
%                             manuscript's convolved value is itself built from.
%                             NOT quality-masked.
%     SST_In_center        -- from SST_In, and the search additionally requires
%                             0 <= qual_sst <= 1.
%
%   They are also different pixels: the two searches run against different
%   geolocations, which differ by up to 0.15 deg, so they generally land
%   somewhere else. Comparing them therefore confounds the field difference with
%   the quality-mask difference; that is stated, not resolved.
%
%   Each analysis reports, in this order:
%     1. availability and buoy-to-pixel separation
%     2. the convolved baseline and the 1 km value against a distance cut, under
%        the full Section 6.2 cascade
%     3. the same without stage 2, where the distance effect is visible -- with
%        stage 2 on, the 3x3 all-valid screen already forces a nearby pixel
%     4. a like-for-like pair on identical rows, with the pairwise difference
%        standard deviations, which is the part that should be read first
%
%   WHY THE PAIRWISE SDs. The triple-collocation identity gives them exactly
%   from the sigma triplet -- V_AM = sigma_A^2 + sigma_M^2, and so on -- and they
%   say what the sigmas alone hide. Swapping to the 1 km value drops sigma_buoy
%   sharply, which reads as the buoys being better; the pairwise sds show that
%   MODIS-buoy agreement actually gets slightly WORSE and that sigma_B falls only
%   because the inversion subtracts a larger V_AM.
%
%   A is the natural-neighbour L2eqa_AMSR_E_SST. The cool-skin correction is
%   applied to whichever MODIS value is in use -- all three are skin estimates.
%   The clip is per-year, as in COMPARE_NATURAL_VS_NEAREST_SIGMA.
%
%   See also THREE_WAY_SIGMA, BUOY_MODIS_SEPARATION_HIST.

    if nargin < 1 || isempty(yr), yr = 2002; end
    if nargin < 2 || isempty(whichField), whichField = 'both'; end

    oldF = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2', ...
                    sprintf('matchups_%d.parquet', yr));
    newF = sprintf('/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/matchups_%d.parquet', yr);

    fprintf('Reading %s\n', newF);
    N = parquetread(newF, 'SelectedVariableNames', ...
        {'buoy_sst','buoy_platform_type','l2eqa_modis_3x3','l2eqa_conv_modis_sst', ...
         'l2eqa_amsre_wind_speed','l2eqa_local_hour','L2eqa_AMSR_E_SST', ...
         'regridded_sst_center','regridded_dist_km','SST_In_center','SST_In_dist_km'});
    fprintf('Reading %s\n', oldF);
    O = parquetread(oldF, 'SelectedVariableNames', {'l2eqa_amsre_sst'});

    B     = N.buoy_sst;
    WS    = N.l2eqa_amsre_wind_speed;
    dTcs  = -0.14 - 0.30 .* exp(-WS ./ 3.7);          % Donlon 2002
    Mconv = N.l2eqa_conv_modis_sst - dTcs;
    Anat  = N.L2eqa_AMSR_E_SST;
    Anear = O.l2eqa_amsre_sst;

    v3 = cellfun(@(x) ~any(isnan(x)), N.l2eqa_modis_3x3);
    s1 = ismember(N.buoy_platform_type, [2 3]);
    dw = (N.l2eqa_local_hour >= 10 & N.l2eqa_local_hour <= 16) & (WS < 6);
    base    = s1 & ~isnan(B) & ~isnan(WS) & ~dw & ~isnan(Anat);
    keepS2  = base & v3;
    keepNo2 = base;

    specs = { 'regridded', 'regridded_sst_center', N.regridded_sst_center, N.regridded_dist_km, ...
                  'URI MR2019 regridded_sst -- NOT quality-masked'; ...
              'SST_In',    'SST_In_center',        N.SST_In_center,        N.SST_In_dist_km, ...
                  'SST_In, search requires 0 <= qual_sst <= 1' };
    if ~strcmpi(whichField,'both')
        specs = specs(strcmpi(specs(:,1), whichField), :);
        if isempty(specs), error('three_way_1km_modis:field','Unknown field %s', whichField); end
    end

    R = struct('year', yr);
    for k = 1:size(specs,1)
        R.(specs{k,1}) = one_analysis(specs{k,2}, specs{k,3}, specs{k,4}, specs{k,5});
    end

    % ===================================================================== %
    function A1 = one_analysis(name, Mraw, dist, note)
        % availability is a property of the FIELD, so it is measured on the raw
        % value -- the cool-skin term is NaN wherever wind is missing and would
        % otherwise be counted as the 1 km field being absent.
        M1 = Mraw - dTcs;
        fprintf('\n');
        fprintf('=========================================================================\n');
        fprintf('  M = %s\n', name);
        fprintf('  %s\n', note);
        fprintf('=========================================================================\n');

        A1 = struct('field', name, 'note', note);
        cuts = [50 25 10 5];

        avail = ~isnan(Mraw) & ~isnan(dist);
        fprintf('\n1. AVAILABILITY AND SEPARATION\n');
        fprintf('   field non-NaN on %d of %d rows (%.1f%%)\n', sum(avail), numel(Mraw), 100*mean(avail));
        fprintf('   of those, also with AMSR-E wind (needed for cool skin): %d\n', sum(avail & ~isnan(dTcs)));
        fprintf('   buoy-to-pixel distance, all available : median %.2f km, p90 %.2f, p99 %.2f\n', ...
            median(dist(avail)), prctile(dist(avail),90), prctile(dist(avail),99));
        inCasc = avail & keepS2;
        fprintf('   buoy-to-pixel distance, full cascade  : median %.2f km, p90 %.2f, p99 %.2f  (n = %d)\n', ...
            median(dist(inCasc)), prctile(dist(inCasc),90), prctile(dist(inCasc),99), sum(inCasc));
        A1.nAvailable = sum(avail);
        A1.distPct    = prctile(dist(avail),[50 90 99]);
        A1.distPctCasc= prctile(dist(inCasc),[50 90 99]);

        fprintf('\n2. FULL CASCADE (stage 2 on) -- %d rows entering\n', sum(keepS2));
        fprintf('   %-42s %8s %8s %8s %10s\n','','sigA','sigM','sigB','N');
        A1.full.baseline = rep('convolved L2eqa MODIS (baseline)', Anat, Mconv, B, keepS2 & ~isnan(Mconv));
        for d = cuts
            f = sprintf('d%d', d);
            A1.full.(f) = rep(sprintf('%s, dist <= %2d km', name, d), Anat, M1, B, keepS2 & avail & dist <= d);
        end

        fprintf('\n3. WITHOUT STAGE 2 (no 3x3 screen) -- %d rows entering\n', sum(keepNo2));
        fprintf('   %-42s %8s %8s %8s %10s\n','','sigA','sigM','sigB','N');
        A1.noS2.baseline = rep('convolved L2eqa MODIS (baseline)', Anat, Mconv, B, keepNo2 & ~isnan(Mconv));
        for d = cuts
            f = sprintf('d%d', d);
            A1.noS2.(f) = rep(sprintf('%s, dist <= %2d km', name, d), Anat, M1, B, keepNo2 & avail & dist <= d);
        end

        mc = keepS2 & avail & dist <= 5 & ~isnan(Mconv);
        fprintf('\n4. LIKE FOR LIKE -- identical rows (full cascade, dist <= 5 km), n = %d\n', sum(mc));
        fprintf('   %-42s %8s %8s %8s %10s\n','','sigA','sigM','sigB','N');
        a = rep('convolved L2eqa MODIS (~50 km)', Anat,  Mconv, B, mc);
        b = rep(sprintf('%s (1 km)', name),        Anat,  M1,    B, mc);
        c = rep('  same, A = nearest-neighbour AMSR-E', Anear, M1, B, mc);
        A1.like.convolved = a;  A1.like.oneKm = b;  A1.like.oneKmOldA = c;

        fprintf('\n   implied pairwise difference sd, degC (V_AM = sigA^2 + sigM^2, etc.)\n');
        fprintf('   %-28s %10s %10s %10s\n','','convolved','1 km','change');
        pr('AMSR-E - MODIS', sqrt(a.sigA^2+a.sigM^2), sqrt(b.sigA^2+b.sigM^2));
        pr('AMSR-E - buoy ', sqrt(a.sigA^2+a.sigB^2), sqrt(b.sigA^2+b.sigB^2));
        pr('MODIS  - buoy ', sqrt(a.sigM^2+a.sigB^2), sqrt(b.sigM^2+b.sigB^2));
        A1.pairwise.convolved = [sqrt(a.sigA^2+a.sigM^2) sqrt(a.sigA^2+a.sigB^2) sqrt(a.sigM^2+a.sigB^2)];
        A1.pairwise.oneKm     = [sqrt(b.sigA^2+b.sigM^2) sqrt(b.sigA^2+b.sigB^2) sqrt(b.sigM^2+b.sigB^2)];
    end
end

function pr(lbl, v1, v2)
    fprintf('   %-28s %10.4f %10.4f %+10.4f\n', lbl, v1, v2, v2-v1);
end

function s = rep(label, A, M, B, keep)
    A = A(keep); M = M(keep); B = B(keep);
    if numel(A) < 100
        fprintf('   %-42s %8s %8s %8s %10d\n', label, '-','-','-', numel(A));
        s = struct('label',label,'sigA',NaN,'sigM',NaN,'sigB',NaN,'N',numel(A));
        return
    end
    [sig, out] = three_way_sigma(A, M, B, 'Clip', 3);
    fprintf('   %-42s %8.4f %8.4f %8.4f %10d\n', label, sig.A, sig.M, sig.B, out.N);
    s = struct('label',label,'sigA',sig.A,'sigM',sig.M,'sigB',sig.B,'N',out.N);
end
