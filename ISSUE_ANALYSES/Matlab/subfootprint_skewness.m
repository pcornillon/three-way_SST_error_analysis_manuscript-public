function R = subfootprint_skewness(years)
% SUBFOOTPRINT_SKEWNESS  Is small-scale-minus-large-scale SST symmetric?
%
%   R = SUBFOOTPRINT_SKEWNESS(2002:2011)
%
%   Task #41. Peter, 2026-10-01: pool, over every matchup, the central 1 km MODIS
%   value minus the AMSR-E value, and ask whether the distribution is skewed. It is
%   a first-order look at whether sub-footprint SST structure has a preferred sign
%   (diurnal warming -> warm tail; filaments, upwelling -> cold tail).
%
%   Every difference is SMALL SCALE minus LARGE SCALE, so a warm small-scale
%   feature is a positive value. In the notation of DOCS/three_way_algebra.md:
%
%     M1 - A     d_{M1,A}  + e_M1 - e_A       Peter's test
%     M1 - MA    d_{M1,A}  + e_M1 - e_MA      same mismatch, AMSR-E error removed
%     M1 - M10   d_{M1,M10}+ e_M1 - e_M10     1 km vs the 10 km cell around it
%     B  - A     d_{B,A}   + e_B  - e_A       a true point vs the footprint
%     B  - MA    d_{B,A}   + e_B  - e_MA      same mismatch, MODIS instead of AMSR-E
%     MA - A     0         + e_MA - e_A       CONTROL: no mismatch in principle
%     B  - M1    d_{B,M1}  + e_B  - e_M1      point vs 1 km (added P6)
%     B  - M10   d_{B,M10} + e_B  - e_M10     point vs 10 km (added P6)
%
%   None isolates the mismatch: each carries two sources' errors. The control row
%   says how much skew instrument error alone produces.
%
%   Rows: the per-year caches written by THREE_WAY_COMPARISON_MULTIYEAR -- cascade
%   stages 1, 2 and 4, before any clip, every configuration available. Stage 4
%   removes daytime matchups with wind < 6 m/s, i.e. most diurnal warming, so the
%   warm tail it would produce is largely absent from these rows by construction.
%   AMSR-E is the natural-neighbour field (Anat). MODIS values carry the Donlon
%   cool-skin term, which cancels in MODIS-MODIS differences.

    if nargin < 1 || isempty(years), years = 2002:2011; end
    cacheDir = fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis');
    outDir   = fullfile(fileparts(mfilename('fullpath')), '..', 'subfootprint_skewness');

    P = struct('B',[],'Anat',[],'Mconv',[],'Ml2',[],'Mreg',[],'isDay',[],'wind',[],'yr',[]);
    f = fieldnames(P);
    for y = years
        S = load(fullfile(cacheDir, sprintf('three_way_src_v2_%d.mat', y)), f{:});
        for k = 1:numel(f), P.(f{k}) = [P.(f{k}); S.(f{k})]; end
    end
    n = numel(P.B);
    fprintf('loaded %d rows, %d years\n', n, numel(years));

    name = {'M1 - A','M1 - MA','M1 - M10','B - A','B - MA','MA - A (control)', ...
            'B - M1','B - M10'};
    D = [P.Mreg-P.Anat, P.Mreg-P.Mconv, P.Mreg-P.Ml2, P.B-P.Anat, P.B-P.Mconv, ...
         P.Mconv-P.Anat, P.B-P.Mreg, P.B-P.Ml2];
    sub  = {'all', true(n,1); 'day', P.isDay==1; 'night', P.isDay==0};

    R.name = name; R.years = years; R.n = n;
    hdr = '%-17s %-6s %9s %8s %8s %7s %8s %8s %8s %8s %8s %8s\n';
    fmt = '%-17s %-6s %9d %+8.4f %+8.4f %7.4f %+8.3f %8.2f %+8.4f %+8.4f %8.2f %+8.4f\n';
    fprintf(['\n' hdr], 'difference','rows','N','mean','median','sd', ...
            'skew','kurt','Bowley','p1/p99','tail+/-','k3');
    for s = 1:size(sub,1)
        m = sub{s,2};
        for k = 1:numel(name)
            st = stats(D(m,k));
            R.(sub{s,1})(k) = st;
            fprintf(fmt, name{k}, sub{s,1}, st.N, st.mean, st.median, st.sd, ...
                    st.skew, st.kurt, st.bowley, st.p1p99, st.tailRatio, st.k3);
        end
        fprintf('\n');
    end

    % Day and night means removed separately, then pooled (P8). A single constant
    % changes no shape statistic, but two strata with different means form a
    % mixture, and removing each stratum's own mean removes that contribution.
    isD = P.isDay == 1;
    Ddn = D;
    mDay = mean(D(isD,:),1,'omitnan');  mNight = mean(D(~isD,:),1,'omitnan');
    Ddn(isD,:)  = D(isD,:)  - mDay;
    Ddn(~isD,:) = D(~isD,:) - mNight;
    fprintf(['day and night means removed separately, pooled:\n' ...
             '%-17s %9s %9s %9s %8s %7s %8s %8s %8s %8s %8s\n'], 'difference', ...
             'mean day','mean ngt','ten-yr','median','sd','skew','kurt','Bowley','p1/p99','k3');
    for k = 1:numel(name)
        st = stats(Ddn(:,k));
        st.k3 = mean((Ddn(~isnan(Ddn(:,k)),k)).^3);
        st.meanDay = mDay(k);  st.meanNight = mNight(k);
        R.dayNightDemeaned(k) = st;
        fprintf('%-17s %+9.4f %+9.4f %+9.4f %+8.4f %7.4f %+8.3f %8.2f %+8.4f %+8.4f %+8.4f\n', ...
                name{k}, mDay(k), mNight(k), mean(D(:,k),'omitnan'), st.median, st.sd, ...
                st.skew, st.kurt, st.bowley, st.p1p99, st.k3);
    end
    fprintf('\n');

    % Year-to-year stability of the robust measure, all rows.
    fprintf('p1/p99 skewness by year (all rows):\n%-17s', '');
    fprintf(' %7d', years); fprintf('\n');
    R.perYearP1p99 = nan(numel(name), numel(years));
    for k = 1:numel(name)
        fprintf('%-17s', name{k});
        for j = 1:numel(years)
            st = stats(D(P.yr==years(j),k));
            R.perYearP1p99(k,j) = st.p1p99;
            fprintf(' %+7.3f', st.p1p99);
        end
        fprintf('\n');
    end

    % Third cumulants (degC^3) add for INDEPENDENT terms, so two exact identities
    % between differences become tests of independence:
    %   B-A  = (B-MA) + (MA-A)       and      M1-A = (M1-MA) + (MA-A)
    % The residual is the co-skewness of the two pieces. Because the third cumulant
    % of a difference is odd in each term, the three-way system for it has rank 2:
    % only DIFFERENCES of the sources' third cumulants are identified, never their
    % values -- unlike the variances, there is no triple-collocation solution.
    k3 = @(x) mean((x(~isnan(x)) - mean(x(~isnan(x)))).^3);
    fprintf('\nthird cumulants (degC^3), all rows:\n');
    K = arrayfun(@(k) k3(D(:,k)), 1:numel(name));
    for k = 1:numel(name), fprintf('  %-17s %+8.4f\n', name{k}, K(k)); end
    fprintf('  closure  B-A  vs (B-MA)+(MA-A)  : %+8.4f vs %+8.4f\n', K(4), K(5)+K(6));
    fprintf('  closure  M1-A vs (M1-MA)+(MA-A) : %+8.4f vs %+8.4f\n', K(1), K(2)+K(6));
    R.k3 = K;

    plot_tails(D, name, P.isDay, fullfile(outDir, 'subfootprint_skewness.png'));
    % Day and night on their own (P9): each stratum minus its own mean, never pooled.
    plot_one(D(isD,:)  - mDay,   name, [0.85 0.33 0.10], 'DAY rows, day mean removed', ...
             fullfile(outDir, 'subfootprint_skewness_day.png'));
    plot_one(D(~isD,:) - mNight, name, [0.00 0.45 0.74], 'NIGHT rows, night mean removed', ...
             fullfile(outDir, 'subfootprint_skewness_night.png'));
    save(fullfile(cacheDir, 'subfootprint_skewness.mat'), '-struct', 'R');
    fprintf('\nsaved %s\n', fullfile(cacheDir, 'subfootprint_skewness.mat'));
end

% ===================================================================== %
function st = stats(x)
% Moment skewness and kurtosis are dominated by the extreme tail, so two robust
% measures go beside them: Bowley (quartiles) for the core, and the 1/99
% percentile skew for the tails proper. tailRatio is the count more than 1 degC
% above the median over the count more than 1 degC below it.
    x = x(~isnan(x));
    st.N = numel(x);
    st.mean = mean(x);  st.sd = std(x);
    z = (x - st.mean) / st.sd;
    st.skew = mean(z.^3);  st.kurt = mean(z.^4);
    q = prctile(x, [1 25 50 75 99]);
    st.median = q(3);
    st.bowley = (q(4) + q(2) - 2*q(3)) / (q(4) - q(2));
    st.p1p99  = (q(5) + q(1) - 2*q(3)) / (q(5) - q(1));
    st.tailRatio = sum(x > q(3) + 1) / max(sum(x < q(3) - 1), 1);
    st.k3 = mean((x - st.mean).^3);
end

% ===================================================================== %
function plot_tails(D, name, isDay, file)
% Each panel: the histogram of (d - median) as a solid line and its mirror image
% as a dashed line, log scale. Where they part, the distribution is asymmetric:
% solid above dashed on the right is a warm tail.
    edges = -3:0.02:3;  c = edges(1:end-1) + 0.01;
    fig = figure('Visible','off','Position',[0 0 1950 850]);
    cols = {[0.85 0.33 0.10], [0.00 0.45 0.74]};  lab = {'day','night'};
    for k = 1:numel(name)
        ax = subplot(2,4,k); hold(ax,'on');
        for j = 1:2
            x = D(isDay == (2-j), k);  x = x(~isnan(x));  x = x - median(x);
            h = histcounts(x, edges, 'Normalization','pdf');
            semilogy(ax, c, h, '-', 'Color', cols{j}, 'LineWidth', 1.2, ...
                     'DisplayName', lab{j});
            semilogy(ax, c, fliplr(h), '--', 'Color', cols{j}, 'LineWidth', 0.8, ...
                     'DisplayName', [lab{j} ' mirrored']);
        end
        set(ax,'YScale','log'); ylim(ax,[1e-5 5]); xlim(ax,[-3 3]); grid(ax,'on');
        title(ax, name{k}); xlabel(ax, 'difference − median (°C)');
        if k == 1, ylabel(ax,'pdf'); legend(ax,'Location','southwest','FontSize',8); end
    end
    sgtitle(fig, 'Small-scale minus large-scale SST: solid = distribution, dashed = its mirror image');
    exportgraphics(fig, file, 'Resolution', 150);
    close(fig);
end

% ===================================================================== %
function plot_one(D, name, col, ttl, file)
% One stratum, already mean-removed: the histogram (solid) and its mirror image
% about zero (dashed), log scale. Unlike PLOT_TAILS this centres on the MEAN, so
% the offset of the peak from zero is itself the mean-minus-median asymmetry.
    edges = -3:0.02:3;  c = edges(1:end-1) + 0.01;
    fig = figure('Visible','off','Position',[0 0 1950 850]);
    for k = 1:numel(name)
        ax = subplot(2,4,k); hold(ax,'on');
        x = D(:,k);  x = x(~isnan(x));
        h = histcounts(x, edges, 'Normalization','pdf');
        semilogy(ax, c, h, '-', 'Color', col, 'LineWidth', 1.2, 'DisplayName', 'distribution');
        semilogy(ax, c, fliplr(h), '--', 'Color', 0.45*col, 'LineWidth', 0.8, ...
                 'DisplayName', 'mirror image');
        set(ax,'YScale','log'); ylim(ax,[1e-5 5]); xlim(ax,[-3 3]); grid(ax,'on');
        xline(ax, 0, ':', 'HandleVisibility','off');
        title(ax, sprintf('%s   (N = %d)', name{k}, numel(x)));
        xlabel(ax, 'difference − mean (°C)');
        if k == 1, ylabel(ax,'pdf'); legend(ax,'Location','southwest','FontSize',8); end
    end
    sgtitle(fig, ttl);
    exportgraphics(fig, file, 'Resolution', 150);
    close(fig);
end
