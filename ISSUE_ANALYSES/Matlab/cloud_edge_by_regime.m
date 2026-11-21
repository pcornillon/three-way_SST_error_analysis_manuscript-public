function R = cloud_edge_by_regime(nBoot)
% CLOUD_EDGE_BY_REGIME  Does the 3x3 cloud-edge index survive inside the cleanest
%   AMSR-E regime -- low latitude at night?
%
%   THE GAP THIS FILLS. Task #37 set out what moving the headline sigmas to the
%   < 15 deg night regime would cost, and found that three of the manuscript's
%   four scientific contributions do not survive it. The fourth, S2 -- the
%   cloud-edge index, and the paper's principal L2-specific result -- was left
%   untested, for a mechanical reason: the index needs cascade stage 2 RELAXED
%   (it is the count of invalid cells in the 3x3 MODIS neighbourhood, and stage 2
%   admits only zero), while every cached table here has stage 2 applied.
%
%   `matchups_cloudbin.parquet` is the cascade WITHOUT stage 2, carrying n3x3_nan
%   (0-8) alongside latitude and day/night for the whole record, so it answers the
%   question with no new processing.
%
%   IT USES THE OLD, NEAREST-NEIGHBOUR AMSR-E. That is deliberate and harmless
%   here: the index is a statement about sigma_MODIS, and the nearest-to-natural
%   change moves sigma_MODIS by under 0.001 degC (Section 3 of
%   DOCS/three_way_comparisons.md) while moving sigma_AMSR-E by 0.003. Rebuilding
%   a cloudbin table on the natural-neighbour parquet would cost a full re-read
%   for no change to the quantity in question.
%
%   The iterative 3-sigma clip is applied WITHIN each bin, so every bin gets the
%   treatment the manuscript gives the whole table, and no bin's outliers are
%   judged against another bin's spread.
%
%   See also THREE_WAY_SIGMA, AMSRE_CLEAN_REGIME_TEST.

    if nargin < 1 || isempty(nBoot), nBoot = 500; end
    f = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','matchups_v2', ...
                 'matchups_cloudbin.parquet');
    fprintf('Reading %s\n', f);
    T = parquetread(f, 'SelectedVariableNames', ...
        {'l2eqa_amsre_sst','conv_modis_sst_cs','buoy_sst','n3x3_nan','l2eqa_lat','is_day'});
    A = T.l2eqa_amsre_sst; M = T.conv_modis_sst_cs; B = T.buoy_sst;
    nn = double(T.n3x3_nan); lat = abs(T.l2eqa_lat); day = T.is_day;
    ok = ~isnan(A) & ~isnan(M) & ~isnan(B);
    fprintf('%d rows, %d usable\n', height(T), sum(ok));

    regimes = { 'ALL',              ok; ...
                'tropics night',    ok & lat < 15 & ~day; ...
                'everything else',  ok & ~(lat < 15 & ~day) };
    R = struct('nBoot', nBoot);

    for r = 1:size(regimes,1)
        name = regimes{r,1}; sel = regimes{r,2};
        fprintf('\n================ %s (n = %d) ================\n', name, sum(sel));
        fprintf('%-10s %10s %9s %9s %9s %9s\n','n3x3_nan','N','sigA','sigM','sigB','sd(A-M)');
        rows = [];
        for k = 0:8
            m = sel & nn == k;
            if sum(m) < 500, fprintf('%-10d %10d   (skipped, < 500)\n', k, sum(m)); continue; end
            [sig, out] = three_way_sigma(A(m), M(m), B(m), 'Clip', 3);
            fprintf('%-10d %10d %9.4f %9.4f %9.4f %9.4f\n', k, out.N, sig.A, sig.M, sig.B, ...
                    sqrt(sig.A^2 + sig.M^2));
            rows(end+1,:) = [k out.N sig.A sig.M sig.B]; %#ok<AGROW>
        end
        R.(matlab.lang.makeValidName(name)) = rows;
        if size(rows,1) >= 2
            lo = rows(1,4); hi = rows(end,4);
            fprintf('  sigma_MODIS floor (0 NaN) %.4f  ->  ceiling (%d NaN) %.4f   rise %+.4f\n', ...
                    lo, rows(end,1), hi, hi-lo);
            d = diff(rows(:,4));
            fprintf('  monotonic in sigma_MODIS: %d of %d steps positive\n', sum(d>0), numel(d));
            fprintf('  sigma_buoy  floor %.4f -> ceiling %.4f   rise %+.4f\n', ...
                    rows(1,5), rows(end,5), rows(end,5)-rows(1,5));
            fprintf('  sigma_AMSRE floor %.4f -> ceiling %.4f   rise %+.4f\n', ...
                    rows(1,3), rows(end,3), rows(end,3)-rows(1,3));
        end
    end

    % --- bootstrap the floor and ceiling in the tropics-night regime ---
    fprintf('\n--- bootstrap, tropics night, B = %d ---\n', nBoot);
    for k = [0 8]
        m = regimes{2,2} & nn == k;
        if sum(m) < 500, continue; end
        ci = boot(A(m), M(m), B(m), nBoot);
        [sig,~] = three_way_sigma(A(m), M(m), B(m), 'Clip', 3);
        fprintf('  %d NaN: sigM %.4f [%.4f,%.4f]   sigA %.4f [%.4f,%.4f]   n=%d\n', ...
                k, sig.M, ci(1,2), ci(2,2), sig.A, ci(1,1), ci(2,1), sum(m));
    end
end

function ci = boot(A,M,B,nBoot)
    keep = iterative_clip(A-M,3); A=A(keep); M=M(keep); B=B(keep);
    n=numel(A); D=[A-M, A-B, M-B]; S=zeros(nBoot,3); rng(42);
    for b=1:nBoot
        idx=randi(n,n,1); V=var(D(idx,:),0,1);
        S(b,:)=sqrt(max([0.5*(V(1)+V(2)-V(3)),0.5*(V(1)+V(3)-V(2)),0.5*(V(2)+V(3)-V(1))],0));
    end
    ci=prctile(S,[2.5 97.5],1);
end
