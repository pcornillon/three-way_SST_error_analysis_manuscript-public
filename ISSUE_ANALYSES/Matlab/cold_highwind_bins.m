% COLD_HIGHWIND_BINS  Script (LOG P859, 2026-11-10): who populates the cold (< 9 degC), high-wind bins of
% fig:sst_wind -- N, distinct buoys, largest single-buoy share, sigma with that buoy removed, latitude,
% 3x3 spread -- and the SST -1..1 / wind 10..12 m/s bin in detail. pcmask1c, day and night pooled.
S = matchup_source('pcmask1c');
T = read_matchup_table(S.derived('filtered'), {'buoy_sst','l2eqa_amsre_sst','conv_modis_sst_cs', ...
   'l2eqa_amsre_wind_speed','buoy_id','buoy_lat','buoy_lon','month','year','buoy_platform_type','l2eqa_modis_3x3'});
A=double(T.l2eqa_amsre_sst); M=double(T.conv_modis_sst_cs); B=double(T.buoy_sst);
W=double(T.l2eqa_amsre_wind_speed); id=string(T.buoy_id); lat=double(T.buoy_lat); lon=double(T.buoy_lon);
mo=double(T.month); yr=double(T.year); sp=cellfun(@(v) std(double(v),'omitnan'), T.l2eqa_modis_3x3);
se=-1:2:9; we=0:2:20;
fprintf('%-6s %-6s %6s %5s %5s %6s | %5s %5s %5s | %6s %6s %6s | %s\n','SST','wind','N','nbuoy','top%','N>=200','sA','sM','sB','medlat','fracSH','medSp','sB w/o top buoy');
for r=1:numel(se)-1
 for c=1:numel(we)-1
  i = B>=se(r)&B<se(r+1)&W>=we(c)&W<we(c+1); n=nnz(i); if n<100, continue; end
  [u,~,k]=unique(id(i)); cnt=accumarray(k,1); [mx,j]=max(cnt);
  t=three_way_sigma(A(i),M(i),B(i));
  ii=i & id~=u(j); t2=three_way_sigma(A(ii),M(ii),B(ii));
  fprintf('%3d-%-3d %2d-%-3d %6d %5d %5.1f %6d | %.3f %.3f %.3f | %6.1f %6.2f %6.3f | %.3f\n', se(r),se(r+1),we(c),we(c+1),n,numel(u),100*mx/n,n>=200,t.A,t.M,t.B,median(lat(i)),mean(lat(i)<0),median(sp(i)),t2.B);
 end
end
% the bottom-row bin in detail
i = B>=-1&B<1&W>=10&W<12;
fprintf('\nSST -1..1, wind 10..12: N=%d\n', nnz(i));
[u,~,k]=unique(id(i)); cnt=accumarray(k,1); [cs,o]=sort(cnt,'descend');
for q=1:min(8,numel(u)), j=i&id==u(o(q)); fprintf('  buoy %s: %d matchups, lat %.1f..%.1f lon %.1f..%.1f, %d-%02d..%d-%02d, platform %s\n', u(o(q)), cs(q), min(lat(j)),max(lat(j)),min(lon(j)),max(lon(j)), min(yr(j)),min(mo(j(:))&0)+min(mo(j)),max(yr(j)),max(mo(j)), string(T.buoy_platform_type(find(j,1)))); end
fprintf('months: %s\n', mat2str(accumarray(mo(i),1,[12 1])'));
fprintf('years: %s\n', mat2str(accumarray(yr(i)-2001,1,[10 1])'));
fprintf('lat hist SH<-60 / -60..-40 / NH>40: %d %d %d\n', nnz(i&lat<-60), nnz(i&lat>=-60&lat<-40), nnz(i&lat>40));
fprintf('mean A-B %.3f  M-B %.3f  A-M %.3f; sd A-B %.3f  M-B %.3f  A-M %.3f\n', mean(A(i)-B(i)),mean(M(i)-B(i)),mean(A(i)-M(i)),std(A(i)-B(i)),std(M(i)-B(i)),std(A(i)-M(i)));
% neighbours in that row
for c=[4 5 7]; j=B>=-1&B<1&W>=we(c)&W<we(c+1); fprintf('row -1..1 wind %d-%d: N=%d sd A-B %.3f M-B %.3f A-M %.3f\n', we(c),we(c+1), nnz(j), std(A(j)-B(j)),std(M(j)-B(j)),std(A(j)-M(j))); end
