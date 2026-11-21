function R = cloud_measure_compare(gen)
% CLOUD_MEASURE_COMPARE  Observed pairwise sd and three-way sigma by three nearby-cloud measures.
%
%   R = CLOUD_MEASURE_COMPARE(GEN) loads the rows cached by CLOUD_FRACTION_3X3 (GEN default
%   'pcmask') and, in the all-valid rows (3x3 NaN count 0), bins by
%     f1km       invalid 1 km fraction of the nine cells
%     fc         invalid 1 km fraction of the centre cell alone (Peter, P685)
%     fminvalid  valid fraction of the least-filled of the nine cells (a cell with few valid
%                pixels enters the convolution with full weight)
%   and prints, all / night, N and sd(A-M), sd(A-B), sd(M-B) and the three-way sigmas, with
%   the iterative 3-sigma clip of A-M within each bin.
%   Used by: ISSUE_ANALYSES/cloud_fraction_1km/ (LOG P685).

    if nargin < 1 || isempty(gen), gen = 'pcmask'; end
    out = fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis', gen);
    L = load(fullfile(out, 'cloud_fraction_3x3_rows.mat'));  C = L.rows;  clear L
    C = C(C.nnan == 0, :);
    E.f1km = [0 0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0001];
    E.fc = [0 0.01 0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0001];
    E.fminvalid = [0 0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 0.99 1.0001];
    R = struct();
    for m = {'f1km', 'fc', 'fminvalid'}
        e = E.(m{1});  fb = discretize(C.(m{1}), e);
        for dn = {'all', 'night'}
            sel = true(height(C), 1);  if strcmp(dn{1}, 'night'), sel = ~C.day; end
            T = nan(numel(e) - 1, 9);
            for j = 1:numel(e) - 1
                k = find(sel & fb == j);  T(j, 1:3) = [e(j) min(e(j + 1), 1) numel(k)];
                if numel(k) < 2000, continue, end
                k = k(iterative_clip(C.A(k) - C.M(k), 3));  g = three_way_sigma(C.A(k), C.M(k), C.B(k));
                T(j, 3:9) = [numel(k) std(C.A(k) - C.M(k)) std(C.A(k) - C.B(k)) std(C.M(k) - C.B(k)) g.A g.M g.B];
            end
            T = array2table(T, 'VariableNames', {'lo', 'hi', 'N', 'sdAM', 'sdAB', 'sdMB', 'sigA', 'sigM', 'sigB'});
            R.(m{1}).(dn{1}) = T;
            fprintf('\n%s, %s, all-valid rows\n', m{1}, dn{1});  disp(T)
        end
    end
    save(fullfile(out, 'cloud_measure_compare.mat'), 'R');
end
