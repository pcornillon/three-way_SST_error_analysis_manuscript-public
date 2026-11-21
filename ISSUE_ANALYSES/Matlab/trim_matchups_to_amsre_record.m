function trim_matchups_to_amsre_record(varargin)
% TRIM_MATCHUPS_TO_AMSRE_RECORD  Drop matchup rows outside the AMSR-E record (Jul 2002 - Oct 2011).
%
%   TRIM_MATCHUPS_TO_AMSRE_RECORD() removes, from each matchups_<yyyy>.parquet of the
%   generation-'pcmask' source folder, the rows whose year and month columns (the ones
%   READ_MATCHUP_YEAR filters on) fall outside July 2002 - October 2011. Peter, LOG.md P739.
%   In the 2011 file these are the November-December rows: no AMSR-E or MODIS value, and no
%   iQuam ID (the iQuam download ends in October 2011). No reported number changes: every
%   analysis already keeps only Sep 2002 - Aug 2011 (D66).
%
%   Safe by construction, per year: rows to remove are counted, with how many carry a finite
%   AMSR-E or convolved-MODIS SST (expected 0); the kept rows are written to <file>.new, read
%   back and compared column by column (isequaln) with the kept rows of the original; only then
%   is the original moved to <dir>/pre_trim/ and the new file renamed into place. Nothing is
%   deleted. A file with nothing to remove is left untouched.
%
%   Options: 'Dir' (the 'pcmask' source folder), 'Years' (2002:2011), 'Period' ([2002 7 2011 10]).
%   D88, Task #65; issue ISSUE_ANALYSES/buoy_id_iquam/.

    p = inputParser;
    p.addParameter('Dir', '');
    p.addParameter('Years', 2002:2011);
    p.addParameter('Period', [2002 7 2011 10]);
    p.parse(varargin{:});  o = p.Results;
    if isempty(o.Dir), S = matchup_source('pcmask');  o.Dir = S.dataDir; end
    P = o.Period;  lo = P(1) * 12 + P(2);  hi = P(3) * 12 + P(4);
    bak = fullfile(o.Dir, 'pre_trim');
    for y = o.Years
        f = fullfile(o.Dir, sprintf('matchups_%d.parquet', y));  t0 = tic;
        Y = parquetread(f, 'SelectedVariableNames', {'year', 'month'});
        ym = double(Y.year) * 12 + double(Y.month);
        out = ym < lo | ym > hi;
        if ~any(out), fprintf('%d: %d rows, none outside the record, untouched\n', y, numel(ym)); continue, end
        T = parquetread(f);
        v = T.Properties.VariableNames;
        nA = sum(out & isfinite(T.L2eqa_AMSR_E_SST));  nM = sum(out & isfinite(T.l2eqa_conv_modis_sst));
        nId = 0;  if ismember('buoy_id', v), nId = sum(out & T.buoy_id ~= ""); end
        mo = unique(ym(out));
        fprintf('%d: %d rows; outside the record %d (months %s); of these, finite AMSR-E %d, finite convolved MODIS %d, with buoy ID %d\n', ...
            y, height(T), sum(out), strjoin(compose('%d-%02d', floor((mo - 1) / 12), mod(mo - 1, 12) + 1), ' '), nA, nM, nId);
        K = T(~out, :);  clear T
        g = [f '.new'];
        parquetwrite(g, K);
        R = parquetread(g);
        if height(R) ~= height(K), error('%d: row count changed on write (%d vs %d)', y, height(R), height(K)); end
        bad = {};
        for k = 1:numel(v)
            if ~isequaln(R.(v{k}), K.(v{k})), bad{end + 1} = v{k}; end %#ok<AGROW>
        end
        if ~isempty(bad), error('%d: columns differ after the round trip: %s (new file left as %s)', y, strjoin(bad, ', '), g); end
        if ~exist(bak, 'dir'), mkdir(bak); end
        movefile(f, fullfile(bak, sprintf('matchups_%d.parquet', y)));
        movefile(g, f);
        fprintf('    kept %d rows, verified (%d columns identical) and replaced; original in %s (%.1f min)\n', ...
            height(R), numel(v), bak, toc(t0) / 60);
    end
end
