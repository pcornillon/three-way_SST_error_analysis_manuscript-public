function R = wind_gen_compare(yr)
% Read-only comparison of l2eqa_amsre_wind_speed between matchups_v2 and
% PCC-matchups_natural_lonfix for one year.
H = getenv('HOME');
fo = fullfile(H,'Dropbox/Data/MODIS_L2/matchups_v2',sprintf('matchups_%d.parquet',yr));
fn = fullfile(H,'Data/three-way/PCC-matchups_natural_lonfix',sprintf('matchups_%d.parquet',yr));
keys = {'buoy_time_unix','buoy_lat','buoy_lon','l2eqa_row','l2eqa_col','orbit_number'};
common = [keys {'buoy_platform_type','l2eqa_modis_3x3','l2eqa_amsre_wind_speed','l2eqa_lat','l2eqa_lon','native_amsre_sst','buoy_wind_speed','is_day'}];
O = parquetread(fo,'SelectedVariableNames',[common {'l2eqa_amsre_sst'}]);
N = parquetread(fn,'SelectedVariableNames',[common {'L2eqa_AMSR_E_SST'}]);
fprintf('\n===== %d =====\nrows old %d new %d\n',yr,height(O),height(N));
assert(height(O)==height(N),'row count differs');
for k=1:numel(keys)
    a=double(O.(keys{k})); b=double(N.(keys{k}));
    fprintf('key %-15s identical(NaN-equal): %d\n',keys{k},isequaln(a,b));
end
fprintf('platform identical %d; native_amsre_sst identical %d; buoy_wind identical %d\n', ...
    isequaln(double(O.buoy_platform_type),double(N.buoy_platform_type)), ...
    isequaln(double(O.native_amsre_sst),double(N.native_amsre_sst)), ...
    isequaln(double(O.buoy_wind_speed),double(N.buoy_wind_speed)));

c3 = O.l2eqa_modis_3x3;
if iscell(c3), ok3 = cellfun(@(v) numel(v)==9 && all(~isnan(v)), c3); else, ok3 = all(~isnan(c3),2); end
plat = ismember(double(O.buoy_platform_type),[2 3]);
F = plat & ok3;
fprintf('after platform+3x3 filter: %d rows\n',nnz(F));

wo = double(O.l2eqa_amsre_wind_speed(F)); wn = double(N.l2eqa_amsre_wind_speed(F));
so = double(O.l2eqa_amsre_sst(F));        sn = double(N.L2eqa_AMSR_E_SST(F));
lat = double(O.buoy_lat(F)); lon = double(O.buoy_lon(F)); col = double(O.l2eqa_col(F));
orb = double(O.orbit_number(F)); nat = double(O.native_amsre_sst(F)); bw = double(O.buoy_wind_speed(F));
day = double(O.is_day(F));

xt = @(a,b,na,nb) fprintf('  %s valid & %s valid: %d | %s valid,%s NaN: %d | %s NaN,%s valid: %d | both NaN: %d\n', ...
    na,nb,nnz(~isnan(a)&~isnan(b)),na,nb,nnz(~isnan(a)&isnan(b)),na,nb,nnz(isnan(a)&~isnan(b)),nnz(isnan(a)&isnan(b)));
fprintf('wind NaN old %d new %d; SST NaN old %d new %d\n',nnz(isnan(wo)),nnz(isnan(wn)),nnz(isnan(so)),nnz(isnan(sn)));
fprintf('Wind old vs new:\n'); xt(wo,wn,'old','new');
fprintf('SST old vs new:\n');  xt(so,sn,'old','new');
fprintf('old: wind vs SST:\n'); xt(wo,so,'wind','sst');
fprintf('new: wind vs SST:\n'); xt(wn,sn,'wind','sst');
fprintf('missing-value pass (wind&sst valid): old %d new %d\n',nnz(~isnan(wo)&~isnan(so)),nnz(~isnan(wn)&~isnan(sn)));

G = isnan(wo) & ~isnan(wn);   % gain
L = ~isnan(wo) & isnan(wn);   % loss
B = ~isnan(wo) & ~isnan(wn);
fprintf('\n-- gain rows (old NaN, new valid): %d\n',nnz(G));
fprintf('  SST in gain rows: old valid %d, new valid %d, both %d, native_amsre_sst valid %d\n', ...
    nnz(G&~isnan(so)),nnz(G&~isnan(sn)),nnz(G&~isnan(so)&~isnan(sn)),nnz(G&~isnan(nat)));
% orbit concentration: fraction of each orbit's filtered rows with old wind NaN
[uo,~,ib] = unique(orb);
nr = accumarray(ib,1); nwoNaN = accumarray(ib,double(isnan(wo))); nwnNaN = accumarray(ib,double(isnan(wn)));
fracOld = nwoNaN./nr;  fracNew = nwnNaN./nr;
gOrb = accumarray(ib,double(G));
wholeOld = fracOld==1 & nr>=5 & fracNew<0.9;
fprintf('  orbits: %d; orbits with >=5 rows, old wind all NaN and new <90%% NaN: %d\n',numel(uo),nnz(wholeOld));
fprintf('  gain rows in those orbits: %d (%.1f%%)\n',sum(gOrb(wholeOld)),100*sum(gOrb(wholeOld))/max(nnz(G),1));
gs = sort(gOrb,'descend'); cs=cumsum(gs);
fprintf('  orbits holding 50%%/90%% of gain rows: %d / %d (of %d orbits with any gain)\n', ...
    find(cs>=0.5*cs(end),1),find(cs>=0.9*cs(end),1),nnz(gOrb));
% location
edges = [-90 -60 -40 -20 0 20 40 60 90];
fprintf('  |lat| hist (gain vs all filtered), bins %s\n',mat2str(edges));
fprintf('   gain: %s\n   all : %s\n',mat2str(histcounts(lat(G),edges)),mat2str(histcounts(lat,edges)));
cedges=[0 6 20 60 116 172 212 226 232];
fprintf('  l2eqa_col hist bins %s\n   gain: %s\n   both: %s\n',mat2str(cedges),mat2str(histcounts(col(G),cedges)),mat2str(histcounts(col(B),cedges)));
fprintf('  day fraction: gain %.3f, both-valid %.3f\n',mean(day(G)==1),mean(day(B)==1));
% wind values
pr = @(x) fprintf('mean %.2f med %.2f p1 %.2f p99 %.2f min %.2f max %.2f\n',mean(x),median(x),prctile(x,1),prctile(x,99),min(x),max(x));
fprintf('  new wind in gain rows: '); pr(wn(G));
fprintf('  new wind in both-valid: '); pr(wn(B));
gb = G & ~isnan(bw); bb = B & ~isnan(bw);
fprintf('  vs buoy wind: gain n=%d, mean(new-buoy) %.2f sd %.2f r %.3f | both n=%d, mean %.2f sd %.2f r %.3f\n', ...
    nnz(gb),mean(wn(gb)-bw(gb)),std(wn(gb)-bw(gb)),corr(wn(gb),bw(gb)), ...
    nnz(bb),mean(wn(bb)-bw(bb)),std(wn(bb)-bw(bb)),corr(wn(bb),bw(bb)));
% SST in gain rows vs native, compare to both-valid
gS = G & ~isnan(sn) & ~isnan(nat); bS = B & ~isnan(sn) & ~isnan(nat);
fprintf('  new SST - native SST: gain n=%d sd %.3f | both-valid n=%d sd %.3f\n',nnz(gS),std(sn(gS)-nat(gS)),nnz(bS),std(sn(bS)-nat(bS)));
fprintf('\n-- loss rows (old valid, new NaN): %d\n',nnz(L));
fprintf('\n-- both valid: %d\n',nnz(B));
d = wn(B)-wo(B);
fprintf('  new-old: mean %.4f sd %.4f, identical %.4f, |d|<=0.01 %.4f, |d|>1 %d, max|d| %.3f\n', ...
    mean(d),std(d),mean(d==0),mean(abs(d)<=0.01),nnz(abs(d)>1),max(abs(d)));
% where the both-valid diffs are large, are they in the same orbits as gains?
big = false(size(wo)); big(B) = abs(d)>0.01;
bigOrb = accumarray(ib,double(big));
fprintf('  rows with |d|>0.01 lying in orbits that also have gain rows: %d of %d\n',sum(bigOrb(gOrb>0)),sum(bigOrb));
% for the whole-orbit gain orbits print a few
w = find(wholeOld); [~,s]=sort(gOrb(w),'descend'); w=w(s);
fprintf('  top whole-orbit-gain orbits: '); fprintf('%d(%d) ',[uo(w(1:min(10,end)))'; gOrb(w(1:min(10,end)))']); fprintf('\n');
% gain rows outside whole-orbit cases: where?
G2 = G & ~ismember(orb,uo(wholeOld));
fprintf('  gain rows NOT in whole-orbit cases: %d; lat hist %s; col hist %s\n',nnz(G2),mat2str(histcounts(lat(G2),edges)),mat2str(histcounts(col(G2),cedges)));
fprintf('   their SST: old valid %d new valid %d; new wind ',nnz(G2&~isnan(so)),nnz(G2&~isnan(sn))); pr(wn(G2));
dl = fracOld-fracNew;
fprintf('  gain rows by orbit drop in wind-NaN fraction (old-new): >0.5: %d, 0.2-0.5: %d, 0.05-0.2: %d, <0.05: %d\n', ...
   sum(gOrb(dl>0.5)),sum(gOrb(dl>0.2&dl<=0.5)),sum(gOrb(dl>0.05&dl<=0.2)),sum(gOrb(dl<=0.05)));
fprintf('  orbits with dl>0.2: %d; their mean old/new NaN frac %.2f/%.2f\n',nnz(dl>0.2),mean(fracOld(dl>0.2)),mean(fracNew(dl>0.2)));
fprintf('  buoy_wind_speed: NaN %d, zero %d, >0 %d of %d\n',nnz(isnan(bw)),nnz(bw==0),nnz(bw>0),numel(bw));
fprintf('  gain rows: lat<-50 %d, lat>50 %d; day %d night %d\n',nnz(G&lat<-50),nnz(G&lat>50),nnz(G&day==1),nnz(G&day==0));
fprintf('  all filtered day frac %.3f; old-wind-NaN rows day frac %.3f; new-wind-NaN day frac %.3f\n',mean(day==1),mean(day(isnan(wo))==1),mean(day(isnan(wn))==1));
R = struct('yr',yr,'nF',nnz(F),'gain',nnz(G),'loss',nnz(L),'both',nnz(B));
end
