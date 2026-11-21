function d = dt3x3_smallest_ranges(gen)
% DT3X3_SMALLEST_RANGES  Is the smallest Delta T_3x3 set by the 0.005 degC storage step?
%   (Peter, LOG P575.)
%
%   d = DT3X3_SMALLEST_RANGES() reads the post-clip table (MATCHUP_SOURCE, default
%   'pcmask'), checks that every L2eqa MODIS 3x3 value is a multiple of 0.005 degC, and
%   counts matchups whose range max - min is 0, 0.005, ..., 0.030 degC.  Returns the range
%   of every matchup in units of 0.005 degC.
%
%   Used by: ISSUE_ANALYSES/dT3x3_quantization/.
%   See also MODIS_3X3_RANGE_HIST.

    if nargin < 1 || isempty(gen), gen = 'pcmask'; end
    S = matchup_source(gen);
    P = read_matchup_table(S.derived('filtered'), {'l2eqa_modis_3x3'});
    X = reshape(cell2mat(P.l2eqa_modis_3x3), 9, [])';
    q = X / 0.005;
    fprintf('%s: %d post-clip matchups; max |X/0.005 - round(X/0.005)| = %.3g\n', ...
            gen, size(X, 1), max(abs(q(:) - round(q(:)))));
    d = round((max(X, [], 2) - min(X, [], 2)) / 0.005);
    for k = 0:6, fprintf('dT3x3 = %.3f degC: %d\n', k * 0.005, nnz(d == k)); end
end
