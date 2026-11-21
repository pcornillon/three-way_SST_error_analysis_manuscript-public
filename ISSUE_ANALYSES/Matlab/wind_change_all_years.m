function wind_change_all_years
% WIND_CHANGE_ALL_YEARS  Row-by-row change in l2eqa_amsre_wind_speed, matchups_v2 vs
% _lonfix, all ten years, unfiltered (Task #38). Run 2026-10-08: changed 173,338,
% NaN->value 1,560,681, value->NaN 8,688 -- identical to the MODIS_L2 refresh log.
H=getenv('HOME'); T=zeros(1,5);
for yr=2002:2011
 fo=fullfile(H,'Dropbox/Data/MODIS_L2/matchups_v2',sprintf('matchups_%d.parquet',yr));
 fn=fullfile(H,'Data/three-way/PCC-matchups_natural_lonfix',sprintf('matchups_%d.parquet',yr));
 if ~isfile(fn), fprintf('%d: new file missing\n',yr); continue, end
 a=double(parquetread(fo,'SelectedVariableNames',{'l2eqa_amsre_wind_speed'}).l2eqa_amsre_wind_speed);
 b=double(parquetread(fn,'SelectedVariableNames',{'l2eqa_amsre_wind_speed'}).l2eqa_amsre_wind_speed);
 if numel(a)~=numel(b), fprintf('%d: row count differs %d %d\n',yr,numel(a),numel(b)); continue, end
 both=~isnan(a)&~isnan(b);
 r=[numel(a), nnz(both & a~=b), nnz(isnan(a)&~isnan(b)), nnz(~isnan(a)&isnan(b)), max(abs(a(both)-b(both)))];
 fprintf('%d: rows %d changed %d NaN->value %d value->NaN %d max|d| %.3f\n',yr,r);
 T(1:4)=T(1:4)+r(1:4); T(5)=max(T(5),r(5));
end
fprintf('TOTAL rows %d changed %d NaN->value %d value->NaN %d max|d| %.3f\n',T);
end
