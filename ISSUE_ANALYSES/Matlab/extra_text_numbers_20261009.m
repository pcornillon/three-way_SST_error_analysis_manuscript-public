if ~exist('gen', 'var'), gen = 'lonfix'; end   % set gen = 'pcmask' first for Task #48
G = matchup_source(gen);
L = load(fullfile(G.matDir,'sigma_regions_c8_r64.mat'),'R'); R = L.R;
T = read_matchup_table(G.derived('filtered'), {'l2eqa_col','l2eqa_row','is_day'});
ci = floor(double(T.l2eqa_col)/8)+1; ri = floor(double(T.l2eqa_row)/64)+1;
ok = ci>=1 & ci<=29 & ri>=1 & ri<=63; lin = nan(height(T),1);
lin(ok) = sub2ind([29 63], ci(ok), ri(ok));
for k = 1:numel(R)
    in = ismember(lin, find(R(k).mask));
    fprintf('%s N %d day share %.3f\n', R(k).name, nnz(in), mean(T.is_day(in)));
end
P = build_preclip_matchups('Generation',gen);
d = P.l2eqa_amsre_sst - P.conv_modis_sst_cs; d = d(isfinite(d));
fprintf('preclip A-M N %d mean %.4f sd %.4f skew %.3f exkurt %.2f\n', numel(d), mean(d), std(d), skewness(d), kurtosis(d)-3);
f = mean(abs(d-mean(d)) > 3*std(d)); fprintf('beyond 3sd %.5f, gaussian 0.0027, factor %.2f\n', f, f/0.0026998);
