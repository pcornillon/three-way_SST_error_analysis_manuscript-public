function T = hovmoller_without_R6(varargin)
%HOVMOLLER_WITHOUT_R6  Does Figure 8's southern seasonal cycle survive dropping R6?
%
%   Peter's question, 2026-08-14. The top panel of Figure 8 -- the zonally averaged
%   monthly sigma_AMSR-E Hovmoller -- shows sigma rising through southern-hemisphere
%   winter as far north as about 10 S, which is consistent with Figures 3 and 9. Tsamalis
%   (2022) attributes AMSR-E's day/night and latitudinal sigma differences to wind speed,
%   acting through surface roughness and hence emissivity. That does not explain the
%   left-right swath asymmetry, and Peter's point is that if the asymmetry is strong and
%   inconsistent with a wind explanation, the wind explanation for the whole southern
%   signal is in doubt.
%
%   R6 is the stratum that carries the asymmetry: southern, daytime, right half-swath.
%   If Figure 8's seasonal cycle is really an R6 artefact, removing R6 should flatten it.
%   If the cycle survives, the asymmetry is a separate and smaller effect riding on a
%   seasonal signal that exists independently of it.
%
%   FOUR SUBSETS, all on the same latitude x month binning:
%       all          every matchup, which is what Figure 8 plots
%       noR6         every matchup except those falling in R6
%       night        descending branch only -- R6 is daytime, so this excludes it entirely
%       day          ascending branch only
%
%   The night subset is the sharper test of the two. R6 is wholly daytime, so a seasonal
%   cycle present at night cannot come from R6 at all, whatever its magnitude.
%
%   Name/Value options:
%     'File'    <matchups_v2>/matchups_filtered.parquet
%     'LatBin'  5      Latitude bin width in degrees.
%     'Band'    [-60 -10]  The southern band whose seasonal cycle is summarised.
%     'Save'    true   Write the table to 'OutDir'.
%     'OutDir'  <Dropbox three-way-analysis>
%
%   Returns a table of sigma_AMSR-E by latitude bin, month and subset.
%
%   See also REGION_SEASON_THREE_WAY, DEFINE_SIGMA_REGIONS.

    defDir  = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis');
    defFile = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'matchups_v2', ...
                       'matchups_filtered.parquet');

    p = inputParser;
    p.addParameter('File',   defFile, @ischar);
    p.addParameter('LatBin', 5,       @(x) isscalar(x) && x > 0);
    p.addParameter('Band',   [-60 -10], @(x) isnumeric(x) && numel(x) == 2);
    p.addParameter('Save',   true,    @(x) islogical(x) || isnumeric(x));
    p.addParameter('OutDir', defDir,  @ischar);
    p.parse(varargin{:});
    opt = p.Results;

    want = {'l2eqa_col','l2eqa_row','l2eqa_lat','month','is_day', ...
            'l2eqa_amsre_sst','conv_modis_sst_cs','buoy_sst'};
    D = parquetread(opt.File, 'SelectedVariableNames', want);

    R = load_regions(opt.OutDir);
    g = R(1).grid;
    ci = floor(double(D.l2eqa_col) / g.colBin) + 1;
    ri = floor(double(D.l2eqa_row) / g.rowBin) + 1;
    ok = ci >= 1 & ci <= g.nColBins & ri >= 1 & ri <= g.nRowBins;

    k6 = find(strcmp({R.name}, 'R6'), 1);
    inR6 = false(height(D), 1);
    idx = sub2ind([g.nColBins g.nRowBins], ci(ok), ri(ok));
    m6 = R(k6).mask;
    inR6(ok) = m6(idx);

    A = D.l2eqa_amsre_sst;  M = D.conv_modis_sst_cs;  B = D.buoy_sst;
    lat = D.l2eqa_lat;  mon = double(D.month);  day = logical(D.is_day);

    fprintf('\n=== Figure 8 southern seasonal cycle, with and without R6 ===\n');
    fprintf('%d matchups, %d in R6 (%.1f%%)\n', height(D), nnz(inR6), 100*nnz(inR6)/height(D));
    inBand = lat >= opt.Band(1) & lat <= opt.Band(2);
    fprintf('in the %g to %g band: %d matchups, %d in R6 (%.1f%%)\n\n', ...
            opt.Band(1), opt.Band(2), nnz(inBand), nnz(inBand & inR6), ...
            100*nnz(inBand & inR6)/max(nnz(inBand),1));

    % 'dayNoR6' is the one that separates "daytime" from "R6": if it collapses to the
    % night amplitude, the whole daytime excess is R6; if it stays high, the excess is
    % broader than R6 and R6 is only its most extreme corner.
    subs = {'all',     true(height(D),1); ...
            'noR6',    ~inR6; ...
            'night',   ~day; ...
            'day',     day; ...
            'dayNoR6', day & ~inR6};

    fprintf('sigma_AMSR-E, band mean by month of year [degC]\n');
    fprintf('  month:');  fprintf('%7d', 1:12);  fprintf('    amplitude\n');
    rows = {};
    for s = 1:size(subs,1)
        sel = subs{s,2} & inBand;
        v = nan(1,12);
        for mo = 1:12
            j = sel & mon == mo;
            if nnz(j) >= 500
                v(mo) = three_way(A(j), M(j), B(j));
            end
        end
        fprintf('  %-6s', subs{s,1});  fprintf('%7.3f', v);
        fprintf('    %.3f\n', max(v) - min(v));
        rows{end+1} = table(string(subs{s,1}), v, max(v)-min(v), ...
            'VariableNames', {'subset','sigma_by_month','amplitude'}); %#ok<AGROW>
    end

    T = vertcat(rows{:});
    if opt.Save
        if ~isfolder(opt.OutDir), mkdir(opt.OutDir); end
        f = fullfile(opt.OutDir, 'hovmoller_without_R6.mat');
        save(f, 'T');  fprintf('\nSaved: %s\n\n', f);
    end
end

% ======================================================================
function s = three_way(A, M, B)
    vAM = var(A - M);  vAB = var(A - B);  vMB = var(M - B);
    s = sqrt(max(0.5 * (vAM + vAB - vMB), 0));
end

% ======================================================================
function R = load_regions(dataDir)
    f = fullfile(dataDir, 'sigma_regions_c8_r64.mat');
    if isfile(f), L = load(f); R = L.R;
    else,         R = define_sigma_regions('Plot', false);
    end
end
