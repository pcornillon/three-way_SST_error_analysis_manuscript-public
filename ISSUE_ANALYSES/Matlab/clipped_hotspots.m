% CLIPPED_HOTSPOTS  Which sensor departs from the buoy among clipped matchups in four regions
% (Task #77, LOG P1107). Script; run with addpath('ISSUE_ANALYSES/Matlab'); clipped_hotspots
S = matchup_source('pcmask1c');
cols = {'orbit_number','l2eqa_row','l2eqa_col','buoy_time_unix','buoy_sst','buoy_lat','buoy_lon','month','is_day','l2eqa_amsre_sst','conv_modis_sst_cs'};
P = read_matchup_table(S.derived('preclip'), cols); F = read_matchup_table(S.derived('filtered'), cols(1:5));
key = @(T) [double(T.orbit_number) double(T.l2eqa_row) double(T.l2eqa_col) double(T.buoy_time_unix) round(double(T.buoy_sst)*1e4)];
rem = ~ismember(key(P), key(F), 'rows');
A=double(P.l2eqa_amsre_sst); M=double(P.conv_modis_sst_cs); B=double(P.buoy_sst); lat=double(P.buoy_lat); lon=double(P.buoy_lon); lon(lon>180)=lon(lon>180)-360;
boxes = {'E trop N Atlantic 10-25N 35-15W', lat>=10&lat<25&lon>=-35&lon<-15; 'Arabian Sea 15-25N 55-70E', lat>=15&lat<25&lon>=55&lon<70; 'south of 50S', lat<-50; 'north of 40N', lat>=40};
for k=1:size(boxes,1)
  b=boxes{k,2}; r=b&rem; summer=ismember(double(P.month),5:9);
  fprintf('%s: pre-clip %d, removed %d (%.1f%%); removed in May-Sep %.0f%% (pre-clip %.0f%%); day %.0f%%\n', boxes{k,1}, sum(b), sum(r), 100*sum(r)/sum(b), 100*mean(summer(r)), 100*mean(summer(b)), 100*mean(P.is_day(r)));
  fprintf('   removed: median A-B %+.2f, M-B %+.2f; MODIS-cold share (M-B < -0.8 & |A-B|<0.8) %.0f%%, AMSR-E-odd share (|A-B|>0.8 & |M-B|<0.8) %.0f%%\n', median(A(r)-B(r)), median(M(r)-B(r)), 100*mean(M(r)-B(r)<-0.8 & abs(A(r)-B(r))<0.8), 100*mean(abs(A(r)-B(r))>0.8 & abs(M(r)-B(r))<0.8));
end
