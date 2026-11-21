% FIG9A_ROWS  Script (LOG P861, 2026-11-10): recompute fig:sst_wind on the manuscript settings (pcmask1c,
% SSTEdges -1:2:33, WindEdges 0:2:20, N >= 200) and print sigma_AMSR-E per SST row with its rise from
% 4-6 to 10-12 m/s and to the last populated bin. Figure written to a scratch folder, not LATEX/.
G = plot_sigma_sst_wind_map('Generation','pcmask1c','Instruments',[1 2 3],'WindEdges',0:2:20,'SSTEdges',-1:2:33,'OutDir',tempdir);
A = G.sigA; se = G.SSTEdges; we = G.WindEdges;
fprintf('\nsigma_AMSR-E (Fig 9a), rows = buoy SST, cols = wind bins 0-2 ... 18-20\n%-7s', 'SST'); fprintf('%6d', we(1:end-1)); fprintf('  | rise 4-6 -> 10-12, 4-6 -> last\n');
for r = numel(se)-1:-1:1
  fprintf('%3d-%-3d', se(r), se(r+1)); fprintf('%6.3f', A(r,:));
  v = A(r,:); l = find(isfinite(v), 1, 'last');
  fprintf('  | %+.3f  %+.3f\n', v(6)-v(3), v(l)-v(3));
end
