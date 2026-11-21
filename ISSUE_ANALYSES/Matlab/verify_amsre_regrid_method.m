function T = verify_amsre_regrid_method(varargin)
%VERIFY_AMSRE_REGRID_METHOD  Which griddata method produced L2eqa_AMSR_E_SST.
%
%   T = VERIFY_AMSRE_REGRID_METHOD() opens a sample of URI swath orbit files and,
%   for each, re-derives the AMSR-E field on the L2eqa grid with each candidate
%   griddata method, comparing the result against the stored
%   /Regrid_to_L2eqa/L2eqa_AMSR_E_SST. Whichever method reproduces the stored
%   field is the one the archive used.
%
%   WHY THIS IS THE RIGHT TEST AND THE MATCHUP TABLE IS NOT. Everything needed
%   sits in one file: the group /Regrid_to_L2eqa holds AMSR_E_lon, AMSR_E_lat and
%   AMSR_E_SST -- the swath as it was read -- beside L2eqaLon, L2eqaLat and the
%   regridded product. So the question can be answered by redoing the operation
%   on its own inputs, with nothing inferred.
%
%   Inferring it from matchups_preclip.parquet instead gives the WRONG answer,
%   and it is worth recording why. In that file l2eqa_amsre_sst lies on a
%   0.01 degC lattice for every row and equals native_amsre_sst for 53% of them,
%   which looks conclusive for nearest neighbour. It is not: the matchup file
%   quantises on write, so the lattice says nothing; and natural-neighbour
%   interpolation evaluated at a cell that happens to lie close to an AMSR-E
%   sample returns essentially that sample's value, so after rounding the two
%   agree. The difference distribution is a spike at zero -- median |d| = 0.0000
%   -- with heavy tails to 0.2 degC, not the smooth spread that a coincidence
%   argument assumes.
%
%   Name/value arguments:
%     'Files'   cell array of orbit files; default a sample from 'Dir'
%     'Dir'     where to look    (default the mounted URI swath archive, 2006)
%     'N'       how many orbits to test                        (default 6)
%     'Methods' {'nearest','natural','linear'}
%
%   See also REGRID_AMSRE_TO_L2EQA (in the MODIS_L2 repo), AMSRE_REGRID_NOISE_SPLIT.

    p = inputParser;
    p.addParameter('Dir', '/Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/2006', @ischar);
    p.addParameter('Files', {}, @iscell);
    p.addParameter('N', 6, @isscalar);
    p.addParameter('Methods', {'nearest','natural','linear'}, @iscell);
    p.parse(varargin{:});
    opt = p.Results;

    files = opt.Files;
    if isempty(files)
        d = dir(fullfile(opt.Dir, '**', '*_L2_SST-URI_*.nc4'));
        d = d(~startsWith({d.name}, '._'));
        if isempty(d)
            error('verify_amsre_regrid_method:noFiles', ...
                  ['No orbit files under %s. The archive is an SMB share that ' ...
                   'drops when idle; remount and retry.'], opt.Dir);
        end
        pick  = round(linspace(1, numel(d), min(opt.N, numel(d))));
        files = arrayfun(@(k) fullfile(d(k).folder, d(k).name), pick, ...
                         'UniformOutput', false);
    end

    g = '/Regrid_to_L2eqa/';
    rows = cell(0,1);
    fprintf('\n  method that reproduces the stored L2eqa_AMSR_E_SST\n');
    fprintf('    orbit                          N cells');
    fprintf('   %-9s', opt.Methods{:});  fprintf('\n');
    for k = 1:numel(files)
        f = files{k};
        try
            qlon = ncread(f,[g 'L2eqaLon']);  qlat = ncread(f,[g 'L2eqaLat']);
            st   = ncread(f,[g 'L2eqa_AMSR_E_SST']);
            alon = ncread(f,[g 'AMSR_E_lon']); alat = ncread(f,[g 'AMSR_E_lat']);
            asst = ncread(f,[g 'AMSR_E_SST']);
        catch ME
            fprintf('    %-30s  skipped (%s)\n', shortname(f), ME.identifier);
            continue
        end
        s = isfinite(alon)&isfinite(alat)&isfinite(asst);
        q = isfinite(qlon)&isfinite(qlat)&isfinite(st);
        if sum(s(:)) < 100 || sum(q(:)) < 100, continue; end
        x=double(alon(s)); y=double(alat(s)); z=double(asst(s));
        xq=double(qlon(q)); yq=double(qlat(q)); zs=double(st(q));
        sd = nan(1, numel(opt.Methods));
        for m = 1:numel(opt.Methods)
            w = warning('off','all');
            v = griddata(x,y,z,xq,yq,opt.Methods{m});
            warning(w);
            dd = v - zs;  sd(m) = std(dd(isfinite(dd)));
        end
        fprintf('    %-30s %8d', shortname(f), numel(xq));
        fprintf('   %9.4f', sd);  fprintf('\n');
        rows{end+1,1} = [{shortname(f)}, {numel(xq)}, num2cell(sd)]; %#ok<AGROW>
    end
    T = cell2table(vertcat(rows{:}), 'VariableNames', ...
                   [{'orbit','nCells'}, opt.Methods]);
    fprintf(['\n  the column with sd near zero is the method used; a smooth field ' ...
             'makes the\n  others differ by only a few hundredths, so read the ' ...
             'ORDER OF MAGNITUDE, not the value.\n']);
end

function s = shortname(f)
    [~, n] = fileparts(f);
    s = extractBetween([n '_'], 'orbit_', '_L2');
    if isempty(s), s = n; else, s = ['orbit ' s{1}]; end
end
