function X = alias_amsre_column(X)
% ALIAS_AMSRE_COLUMN  Expose a natural-neighbour AMSR-E column as l2eqa_amsre_sst.
%
%   T = ALIAS_AMSRE_COLUMN(T) renames L2eqa_AMSR_E_SST to l2eqa_amsre_sst in a
%   table read from a _lonfix file (D63), so the scripts written against the
%   nearest-neighbour matchups_v2 run unchanged. The table's Description records
%   that the rename happened. A table that already has l2eqa_amsre_sst, or has
%   neither column, is returned untouched.
%
%   NAMES = ALIAS_AMSRE_COLUMN(NAMES), for a string array of column names (as
%   from PARQUETINFO), adds "l2eqa_amsre_sst" when only "L2eqa_AMSR_E_SST" is
%   present, so availability checks pass before READ_MATCHUP_TABLE is called.
%
%   The rename is in memory only: files on disk keep the true column name, and
%   which field a run used is fixed by its 'Generation' (MATCHUP_SOURCE).

    nat = 'L2eqa_AMSR_E_SST';  nn = 'l2eqa_amsre_sst';
    if istable(X)
        v = X.Properties.VariableNames;
        if ismember(nat, v) && ~ismember(nn, v)
            X = renamevars(X, nat, nn);
            X.Properties.Description = strtrim([X.Properties.Description ...
                ' l2eqa_amsre_sst holds L2eqa_AMSR_E_SST (natural-neighbour, D63).']);
        end
    else
        X = string(X);
        if any(X == nat) && ~any(X == nn), X(end+1) = nn; end
    end
end
