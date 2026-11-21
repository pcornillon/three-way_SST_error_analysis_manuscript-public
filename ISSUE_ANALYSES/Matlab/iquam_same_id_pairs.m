% IQUAM_SAME_ID_PAIRS  Same-ID matchup pairs of one orbit that survive the D87 track rule
% (pcmask1b, September 2005): their time difference, separation, implied speed, and the IDs.
% Issue: ISSUE_ANALYSES/buoy_id_iquam/ (LOG.md P730, D88).
f = fullfile(getenv('HOME'),'Data','three-way','iQuam_v2.10','200509-STAR-L2i_GHRSST-SST-iQuam-V2.10-v01.0-fv01.0.nc');
r = @(v) ncread(f, v);
t = posixtime(datetime(double(r('year')),double(r('month')),double(r('day')),double(r('hour')),double(r('minute')),double(r('second')),'TimeZone','UTC'));
lat=double(r('lat')); lon=double(r('lon')); id=r('platform_id');
G = matchup_source('pcmask1b');
F = read_matchup_table(G.derived('preclip'), {'buoy_lat','buoy_lon','buoy_time_unix','buoy_platform_type','orbit_number','l2eqa_row','l2eqa_col','time_diff_hours'});
d = datetime(double(F.buoy_time_unix),'ConvertFrom','posixtime','TimeZone','UTC'); F = F(year(d)==2005 & month(d)==9,:);
k = @(tt,la,lo) [round(tt), round(la*1e3), round(lo*1e3)];
[tf,loc] = ismember(k(double(F.buoy_time_unix),double(F.buoy_lat),double(F.buoy_lon)), k(t,lat,lon),'rows');
F.id = id(loc);
[~,~,g] = unique(strcat(string(F.orbit_number),'_',F.id)); n = accumarray(g,1);
fprintf('orbit x ID groups with >1 matchup: %d (sizes: %s)\n', sum(n>1), mat2str(accumarray(n(n>1),1)'));
dts=[]; dd=[]; same=0;
for q = find(n>1)'
  rr = find(g==q); a=rr(1); b=rr(2);
  dt = abs(double(F.buoy_time_unix(a))-double(F.buoy_time_unix(b)))/3600;
  R=6371; p1=deg2rad(F.buoy_lat(a)); p2=deg2rad(F.buoy_lat(b));
  h=sin((p2-p1)/2)^2+cos(p1)*cos(p2)*sin(deg2rad(double(F.buoy_lon(b)-F.buoy_lon(a)))/2)^2; dk=2*R*asin(sqrt(h));
  dts(end+1)=dt; dd(end+1)=dk;
end
fprintf('dt (h): ==0 %d, <0.1 %d, >=0.1 %d; p50 %.2f p90 %.2f max %.2f\n', sum(dts==0), sum(dts<0.1), sum(dts>=0.1), prctile(dts,[50 90]), max(dts));
fprintf('separation km: p50 %.1f p90 %.1f max %.1f; implied speed > 1 m/s+2km: %d\n', prctile(dd,[50 90]), max(dd), sum(dd > 3.6*dts + 2));
fprintf('of dt>=0.1 pairs, speed (m/s) p10/50/90: %s\n', mat2str(prctile((dd(dts>=0.1)-0)./(dts(dts>=0.1)*3.6),[10 50 90]),3));
ids = strings(0); pts=[]; 
for q = find(n>1)', rr=find(g==q); ids(end+1)=F.id(rr(1)); pts(end+1)=F.buoy_platform_type(rr(1)); end
[u,~,c]=unique(ids); cnt=accumarray(c,1); [cnt,o]=sort(cnt,'descend'); u=u(o);
fprintf('platform types of the pairs: %s\n', mat2str(accumarray(pts',1)'));
for j=1:min(12,numel(u)), fprintf('  id "%s" in %d groups\n', u(j), cnt(j)); end
% track of the most common ID across the month
j1 = u(1); s = id==j1; tt=t(s); [tt,o]=sort(tt); la=lat(s); lo=lon(s); la=la(o); lo=lo(o);
fprintf('ID %s: %d iQuam reports in month; lat range %.2f..%.2f lon %.2f..%.2f; median gap %.2f h\n', j1, sum(s), min(la),max(la),min(lo),max(lo), median(diff(tt))/3600);
for j=1:min(10,numel(tt)), fprintf('   %s  %.3f %.3f\n', datestr(datetime(tt(j),'ConvertFrom','posixtime')), la(j), lo(j)); end
