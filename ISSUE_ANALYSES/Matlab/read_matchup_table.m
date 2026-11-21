function T = read_matchup_table(file, want)
% READ_MATCHUP_TABLE  parquetread of selected columns, either matchup generation.
%
%   T = READ_MATCHUP_TABLE(FILE, WANT) reads the columns WANT from FILE. If WANT
%   asks for l2eqa_amsre_sst and FILE carries only L2eqa_AMSR_E_SST (a _lonfix
%   table, D63), that column is read instead and returned under the old name
%   (ALIAS_AMSRE_COLUMN).

    want  = cellstr(string(want));
    avail = string(parquetinfo(file).VariableNames);
    nn = 'l2eqa_amsre_sst';  nat = 'L2eqa_AMSR_E_SST';
    if ismember(nn, want) && ~any(avail == nn) && any(avail == nat)
        want{strcmp(want, nn)} = nat;
    end
    T = alias_amsre_column(parquetread(file, 'SelectedVariableNames', want));
end
