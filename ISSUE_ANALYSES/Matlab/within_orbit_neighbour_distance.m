% WITHIN_ORBIT_NEIGHBOUR_DISTANCE  How close are matchups of one orbit to each other, after one per
% satellite cell and one per buoy per orbit? Distance from each pcmask1b post-clip matchup to the
% nearest other matchup of the same orbit (L2eqa cell centres), and pairs within 25/100/200 km.
% Issue: ISSUE_ANALYSES/bootstrap_by_orbit/ (LOG.md P732).
G = matchup_source('pcmask1b');
F = read_matchup_table(G.derived('filtered'), {'l2eqa_lat','l2eqa_lon','orbit_number','buoy_lat','buoy_lon'});
lat=double(F.l2eqa_lat); lon=double(F.l2eqa_lon); [~,~,g]=unique(double(F.orbit_number)); n=numel(lat);
npo=accumarray(g,1); fprintf('%d matchups, %d orbits; per orbit median %d mean %.1f\n', n, numel(npo), median(npo), mean(npo));
nn=Inf(n,1); [~,ord]=sort(g); gs=g(ord); e=[0;find(diff(gs));n]; npair=[0 0 0];
for j=1:numel(e)-1
  r=ord(e(j)+1:e(j+1)); if numel(r)<2, continue, end
  la=deg2rad(lat(r)); lo=deg2rad(lon(r));
  h=sin((la-la')/2).^2+cos(la).*cos(la').*sin((lo-lo')/2).^2; D=2*6371*asin(sqrt(min(1,h)));
  D(1:numel(r)+1:end)=Inf; nn(r)=min(D,[],2);
  U=D(triu(true(numel(r)),1)); npair=npair+[sum(U<25) sum(U<100) sum(U<200)];
end
fprintf('nearest other matchup, same orbit (km): p10 %.0f median %.0f p90 %.0f\n', prctile(nn,[10 50 90]));
fprintf('share with another within 25 / 50 / 100 / 200 km: %.1f / %.1f / %.1f / %.1f %%\n', 100*mean(nn<25),100*mean(nn<50),100*mean(nn<100),100*mean(nn<200));
fprintf('pairs within 25 / 100 / 200 km: %d / %d / %d\n', npair);
