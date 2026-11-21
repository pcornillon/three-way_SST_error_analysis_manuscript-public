function R = amsre_clean_regime_test(years, nBoot)
% AMSRE_CLEAN_REGIME_TEST  Does a problem in AMSR-E leak into sigma_MODIS and
%   sigma_buoy, and can the AMSR-E/MODIS error covariance c be seen changing?
%
%   THE CLAIM UNDER TEST (Peter, 2026-09-13): the headline sigmas should come
%   from the cleanest AMSR-E regime -- low latitude, night -- because there
%   "whatever is wrong with AMSR-E doesn't flow into the other comparisons", so
%   those sigmas sit closest to the true values.
%
%   THE ALGEBRA. Write A = T + a, M = T + m, B = T + b and let c = Cov(a,m), the
%   AMSR-E/MODIS error covariance the method assumes to be zero. Then
%       sigma_A^2 = sigmaA^2 - c,  sigma_M^2 = sigmaM^2 - c,  sigma_B^2 = sigmaB^2 + c
%   (hats omitted). An extra UNCORRELATED AMSR-E error of variance v raises V_AM
%   and V_AB by v, leaves V_MB alone, and lands entirely on sigma_A: it does not
%   touch the other two. So c is the ONLY channel by which an AMSR-E problem can
%   move sigma_MODIS or sigma_buoy, and the question is empirical.
%
%   TEST 1 -- TRACKING, with a control. sigma_M and sigma_B differ between
%   latitude bands for their own reasons, so a bare correlation across strata
%   proves nothing. sd(MODIS - buoy) contains no AMSR-E term at all and is the
%   control:
%       sigma_M tracks sigma_A while sd(M-B) is flat -> AMSR-E is leaking
%       sigma_M tracks sd(M-B) and ignores sigma_A   -> the method absorbs it
%
%   TEST 2 -- c ITSELF, via the split. Since
%       sigma_M^2 + sigma_B^2 = V_MB exactly, whatever c is,
%   the SUM carries no information about c, but the SPLIT does:
%       sigma_M^2 - sigma_B^2 = (sigmaM^2 - sigmaB^2) - 2c
%   So if the true sigmaM and sigmaB are the same in two sub-populations, the
%   change in (sigma_M^2 - sigma_B^2) between them is -2 * the change in c.
%   c itself is NOT identifiable from three sources -- that is why the paper
%   flags a fourth source as the route to r_AM -- but a CHANGE in c is, under a
%   stated invariance assumption.
%
%   THE CONFOUND THAT MUST BE REMOVED FIRST. Cascade stage 4 drops daytime
%   matchups with AMSR-E wind < 6 m/s and keeps every nighttime one, so a bare
%   day/night contrast is also a high-wind/all-wind contrast. That is the trap
%   Task #26 fell into. Both are therefore reported: 'wind-matched' restricts
%   BOTH day and night to wind >= 6 m/s, and is the one to read.
%
%   See also THREE_WAY_COMPARISON_MULTIYEAR, THREE_WAY_SIGMA.

    if nargin < 1 || isempty(years), years = [2002 2003 2004 2006 2007 2009 2010]; end
    if nargin < 2 || isempty(nBoot), nBoot = 1000; end

    cacheDir = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis');
    P = struct();
    for y = years
        cf = fullfile(cacheDir, sprintf('three_way_src_v2_%d.mat', y));
        if ~isfile(cf)
            error('amsre_clean_regime_test:noCache', 'Cache %s not found.', cf);
        end
        S = load(cf);
        if isempty(fieldnames(P)), P = S; else
            f = fieldnames(P);
            for k = 1:numel(f), P.(f{k}) = [P.(f{k}); S.(f{k})]; end
        end
    end

    A = P.Anat; M = P.Mconv; B = P.B;
    keep = iterative_clip(A - M, 3);           % the manuscript's own clip
    A=A(keep); M=M(keep); B=B(keep);
    lat = abs(P.lat(keep)); day = P.isDay(keep) > 0.5; wind = P.wind(keep);
    fprintf('%d years, configuration 2, manuscript clip: %d matchups (%.1f%% day)\n', ...
            numel(years), numel(A), 100*mean(day));
    fprintf('wind: night median %.2f m/s, day median %.2f m/s;  day rows with wind < 6: %.2f%%\n', ...
            median(wind(~day)), median(wind(day)), 100*mean(wind(day) < 6));

    edges = [0 15 30 45 90];
    R = struct('years', years, 'edges', edges, 'nBoot', nBoot);

    for matched = [false true]
        if matched
            sel = wind >= 6;  tag = 'WIND-MATCHED (wind >= 6 m/s both)';
        else
            sel = true(size(wind)); tag = 'UNMATCHED (stage 4 makes day high-wind only)';
        end
        fprintf('\n================ %s ================\n', tag);
        fprintf('%-20s %9s %8s %8s %8s | %9s %9s\n', 'stratum','N','sigA','sigM','sigB', ...
                'sd(A-M)','sd(M-B)');
        rows = {};
        for d = [0 1]
            for k = 1:numel(edges)-1
                m = sel & lat >= edges(k) & lat < edges(k+1) & (day == d);
                if sum(m) < 2000, continue; end
                rows{end+1} = one(sprintf('%2d-%2d %s', edges(k), edges(k+1), ...
                    tern(d,'day','night')), A(m), M(m), B(m)); %#ok<AGROW>
            end
        end
        sa=cellfun(@(s)s.sigA,rows); sm=cellfun(@(s)s.sigM,rows);
        sb=cellfun(@(s)s.sigB,rows); dmb=cellfun(@(s)s.sdMB,rows);
        fprintf('\n  corr(sigma_M, sigma_A) = %+.3f     corr(sigma_M, sd(M-B)) = %+.3f\n', ...
                corr(sm(:),sa(:)), corr(sm(:),dmb(:)));
        fprintf('  corr(sigma_B, sigma_A) = %+.3f     corr(sigma_B, sd(M-B)) = %+.3f\n', ...
                corr(sb(:),sa(:)), corr(sb(:),dmb(:)));
        fprintf('  spread: sigma_A %.4f, sigma_M %.4f, sigma_B %.4f, sd(M-B) %.4f\n', ...
                range(sa), range(sm), range(sb), range(dmb));
        fn = tern(matched,'matched','unmatched');
        R.(fn).rows = rows;
        R.(fn).corr = [corr(sm(:),sa(:)) corr(sm(:),dmb(:)) corr(sb(:),sa(:)) corr(sb(:),dmb(:))];

        % ---- TEST 2: change in c between night and day, per latitude band ----
        fprintf(['\n  change in c (AMSR-E/MODIS error covariance) between night and day,\n' ...
                 '  from delta(sigma_M^2 - sigma_B^2) = -2 delta c, assuming the TRUE\n' ...
                 '  sigmaM and sigmaB do not themselves differ night to day:\n']);
        fprintf('  %-10s %10s %10s %10s %10s %-24s\n','band','D night','D day', ...
                'V_MB night','V_MB day','delta c  [95%]');
        dc = [];
        for k = 1:numel(edges)-1
            mn = sel & lat>=edges(k) & lat<edges(k+1) & ~day;
            md = sel & lat>=edges(k) & lat<edges(k+1) &  day;
            if sum(mn) < 2000 || sum(md) < 2000, continue; end
            [Dn, Vn] = split_stat(A(mn),M(mn),B(mn));
            [Dd, Vd] = split_stat(A(md),M(md),B(md));
            q = boot_dc(A(mn),M(mn),B(mn), A(md),M(md),B(md), nBoot);
            dc(end+1,:) = [edges(k) -0.5*(Dn-Dd) q]; %#ok<AGROW>
            fprintf('  %2d-%-7d %10.5f %10.5f %10.5f %10.5f %+.5f [%+.5f,%+.5f]\n', ...
                    edges(k), edges(k+1), Dn, Dd, Vn, Vd, -0.5*(Dn-Dd), q(1), q(2));
        end
        R.(fn).deltaC = dc;
    end

    % ---- the two extremes, wind-matched ----
    fprintf('\n================ cleanest AMSR-E regime vs the rest ================\n');
    fprintf('%-34s %9s %8s %8s %8s\n','','N','sigA','sigM','sigB');
    clean = lat < 15 & ~day;
    R.cleanAll = one('CLEANEST <15 deg night (all wind)', A(clean), M(clean), B(clean));
    R.restAll  = one('everything else',                   A(~clean), M(~clean), B(~clean));
    R.all      = one('all matchups',                      A, M, B);
    cm = clean & wind >= 6;
    R.cleanWind = one('CLEANEST <15 deg night, wind>=6',  A(cm), M(cm), B(cm));
    R.cleanCI = boot_sig(A(clean), M(clean), B(clean), nBoot);
    R.allCI   = boot_sig(A, M, B, nBoot);
    fprintf('\n  cleanest 95%%: sigA [%.4f,%.4f] sigM [%.4f,%.4f] sigB [%.4f,%.4f]\n', ...
        R.cleanCI(1,1),R.cleanCI(2,1),R.cleanCI(1,2),R.cleanCI(2,2),R.cleanCI(1,3),R.cleanCI(2,3));
    fprintf('  all      95%%: sigA [%.4f,%.4f] sigM [%.4f,%.4f] sigB [%.4f,%.4f]\n', ...
        R.allCI(1,1),R.allCI(2,1),R.allCI(1,2),R.allCI(2,2),R.allCI(1,3),R.allCI(2,3));
end

% --------------------------------------------------------------------------
function [D, V] = split_stat(A, M, B)
% D = sigma_M^2 - sigma_B^2, which carries c;  V = sigma_M^2 + sigma_B^2 = Var(M-B),
% which does not and so says whether the invariance assumption is plausible.
    VAM=var(A-M); VAB=var(A-B); VMB=var(M-B);
    sM2 = 0.5*(VAM+VMB-VAB);  sB2 = 0.5*(VAB+VMB-VAM);
    D = sM2 - sB2;  V = sM2 + sB2;
end

function q = boot_dc(An,Mn,Bn, Ad,Md,Bd, nBoot)
    nn=numel(An); nd=numel(Ad); v=zeros(nBoot,1); rng(42);
    for b=1:nBoot
        i1=randi(nn,nn,1); i2=randi(nd,nd,1);
        v(b) = -0.5*(split_stat(An(i1),Mn(i1),Bn(i1)) - split_stat(Ad(i2),Md(i2),Bd(i2)));
    end
    q = prctile(v,[2.5 97.5]);
end

function ci = boot_sig(A,M,B,nBoot)
    n=numel(A); D=[A-M, A-B, M-B]; S=zeros(nBoot,3); rng(42);
    for b=1:nBoot
        idx=randi(n,n,1); V=var(D(idx,:),0,1);
        S(b,:)=sqrt(max([0.5*(V(1)+V(2)-V(3)),0.5*(V(1)+V(3)-V(2)),0.5*(V(2)+V(3)-V(1))],0));
    end
    ci=prctile(S,[2.5 97.5],1);
end

function s = one(label, A, M, B)
    sig = three_way_sigma(A, M, B);
    s = struct('label',label,'N',numel(A),'sigA',sig.A,'sigM',sig.M,'sigB',sig.B, ...
               'sdAM',std(A-M),'sdAB',std(A-B),'sdMB',std(M-B));
    fprintf('%-20s %9d %8.4f %8.4f %8.4f | %9.4f %9.4f\n', label, s.N, s.sigA, s.sigM, ...
            s.sigB, s.sdAM, s.sdMB);
end

function t = tern(c,a,b), if c, t=a; else, t=b; end, end
