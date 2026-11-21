% SIGMA_BY_SST_ROW_WIND  Script (LOG P859, 2026-11-10): drifters only, three-way sigma at wind 4-6 vs
% 10-12 m/s in 4 degC buoy-SST rows, and the median buoy SST of each wind bin. pcmask1c, day+night.
S = matchup_source('pcmask1c');
T = read_matchup_table(S.derived('filtered'), {'buoy_sst','l2eqa_amsre_sst','conv_modis_sst_cs','l2eqa_amsre_wind_speed','buoy_platform_type'});
A=double(T.l2eqa_amsre_sst); M=double(T.conv_modis_sst_cs); B=double(T.buoy_sst); W=double(T.l2eqa_amsre_wind_speed);
dr = string(T.buoy_platform_type)=="2";
se=-1:4:33; 
fprintf('SST     | wind 4-6: N sA sM sB      | wind 10-12: N sA sM sB    | (drifters only)\n');
for r=1:numel(se)-1
  s = B>=se(r)&B<se(r+1)&dr; i1=s&W>=4&W<6; i2=s&W>=10&W<12;
  if nnz(i1)<200||nnz(i2)<200, fprintf('%3d-%-3d | N %d / %d\n',se(r),se(r+1),nnz(i1),nnz(i2)); continue; end
  a=three_way_sigma(A(i1),M(i1),B(i1)); b=three_way_sigma(A(i2),M(i2),B(i2));
  fprintf('%3d-%-3d | %6d %.3f %.3f %.3f | %6d %.3f %.3f %.3f\n',se(r),se(r+1),nnz(i1),a.A,a.M,a.B,nnz(i2),b.A,b.M,b.B);
end
% composition: median buoy SST by wind bin, drifters
e=[0 2 4 6 8 10 12 14 20];
for k=1:8, i=dr&W>=e(k)&W<e(k+1); fprintf('wind %2d-%-2d drifters N %6d median buoy SST %.1f\n',e(k),e(k+1),nnz(i),median(B(i))); end
