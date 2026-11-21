% IQUAM_JOIN_TEST  Do the pcmask1b matchups of September 2005 find their iQuam v2.10 record, and its
% platform_id? Exact key: buoy time (s), lat and lon to 1e-3 deg. Issue: ISSUE_ANALYSES/buoy_id_iquam/
% (LOG.md P730, D88). Needs ~/Data/iQuam_v2.10/200509-...nc.
f = fullfile(getenv('HOME'),'Data','three-way','iQuam_v2.10','200509-STAR-L2i_GHRSST-SST-iQuam-V2.10-v01.0-fv01.0.nc');
r = @(v) ncread(f, v);
t = posixtime(datetime(double(r('year')),double(r('month')),double(r('day')),double(r('hour')),double(r('minute')),double(r('second')),'TimeZone','UTC'));
Q = table(t, double(r('lat')), double(r('lon')), double(r('platform_type')), r('platform_id'), double(r('sst')), double(r('quality_level')), ...
    'VariableNames', {'t','lat','lon','pt','id','sst','ql'});
fprintf('iQuam rows %d; platform types: %s\n', height(Q), mat2str(unique(Q.pt)'));
G = matchup_source('pcmask1b');
for nm = {'preclip','filtered'}
  F = read_matchup_table(G.derived(nm{1}), {'buoy_lat','buoy_lon','buoy_time_unix','buoy_platform_type','buoy_sst','orbit_number'});
  d = datetime(double(F.buoy_time_unix),'ConvertFrom','posixtime','TimeZone','UTC');
  F = F(year(d)==2005 & month(d)==9, :);
  fprintf('\n%s: Sep 2005 matchups %d; types %s\n', nm{1}, height(F), mat2str(unique(double(F.buoy_platform_type))'));
  k = @(tt,la,lo) [round(tt), round(la*1e3), round(lo*1e3)];
  [~, ia, ib] = intersect(k(double(F.buoy_time_unix),double(F.buoy_lat),double(F.buoy_lon)), k(Q.t,Q.lat,Q.lon), 'rows');
  fprintf('  exact key (time s, lat/lon 1e-3 deg) matched: %d of %d unique-key rows\n', numel(ia), height(F));
  % count iQuam multiplicity per key and ID agreement
  KQ = k(Q.t,Q.lat,Q.lon); [uk,~,gq] = unique(KQ,'rows'); mult = accumarray(gq,1);
  [tf, loc] = ismember(k(double(F.buoy_time_unix),double(F.buoy_lat),double(F.buoy_lon)), uk, 'rows');
  fprintf('  matchups with a key in iQuam: %d (%.2f%%); of these, keys with >1 iQuam record: %d\n', sum(tf), 100*mean(tf), sum(mult(loc(tf))>1));
  % multiple records: same ID?
  m = find(tf);  ambig = 0;  ids = strings(height(F),1);  ptq = nan(height(F),1);  dsst = nan(height(F),1);
  for j = m'
    rows = find(gq==loc(j));
    if numel(unique(Q.id(rows)))>1, ambig = ambig+1; end
    ids(j) = Q.id(rows(1));  ptq(j) = Q.pt(rows(1));  dsst(j) = double(F.buoy_sst(j)) - Q.sst(rows(1));
  end
  fprintf('  keys mapping to >1 distinct ID: %d\n', ambig);
  fprintf('  platform type agrees: %d of %d; |buoy_sst - iQuam sst| median %.4f, p99 %.4f (units as stored)\n', sum(ptq(tf)==double(F.buoy_platform_type(tf))), sum(tf), median(abs(dsst(tf))), prctile(abs(dsst(tf)),99));
  fprintf('  distinct IDs %d; per orbit, matchups sharing an ID with another of the same orbit: %d\n', numel(unique(ids(tf))), ...
      sum(tf) - size(unique([double(F.orbit_number(tf)), double(categorical(ids(tf)))],'rows'),1));
end
