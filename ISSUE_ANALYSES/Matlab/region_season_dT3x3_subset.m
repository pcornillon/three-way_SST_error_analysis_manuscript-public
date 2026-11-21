function T = region_season_dT3x3_subset(thresh, direction, varargin)
%REGION_SEASON_DT3X3_SUBSET  The 24 stratified three-way solutions on a dT3x3 subset.
%
%   T = REGION_SEASON_DT3X3_SUBSET(THRESH, DIRECTION) runs the 6-region x
%   4-season stratification of Table 4 on the subset of the post-clip table
%   selected by the 3x3 MODIS SST range,
%
%       'below'    dT3x3 <  THRESH
%       'atleast'  dT3x3 >= THRESH
%
%   and caches the 24-row result to
%       ~/Dropbox/Data/MODIS_L2/three-way-analysis/region_season_three_way_dT<nnn><tag>.mat
%   where <nnn> is 1000*THRESH and <tag> is empty for 'below' and 'hi' for
%   'atleast'. PLOT_SIGMA_VS_LATITUDE reads those caches by name.
%
%   The decile boundaries of Section 6.8 are the natural thresholds:
%   REGION_SEASON_DT3X3_SUBSET(0.155,'below') is the most homogeneous decile,
%   already built by REGION_SEASON_LOW_DT3X3, and
%   REGION_SEASON_DT3X3_SUBSET(0.835,'atleast') is the least homogeneous one.
%
%   As everywhere in this stratification (D49) the iterative-3sigma clip is the
%   global one, already baked into matchups_filtered.parquet, so the subsets are
%   partitions of the post-clip sample rather than separate analyses.
%
%   Name/value arguments are passed through to REGION_SEASON_THREE_WAY;
%   'Bootstrap' defaults to 500, matching the published Table 4.
%
%   See also REGION_SEASON_THREE_WAY, REGION_SEASON_LOW_DT3X3,
%   MODIS_3X3_RANGE_HIST, PLOT_SIGMA_VS_LATITUDE.

    p = inputParser;
    p.KeepUnmatched = true;
    p.addParameter('Bootstrap', 500, @isscalar);
    p.parse(varargin{:});
    extra = namedargs2cell(p.Unmatched);

    direction = lower(direction);
    switch direction
        case 'below'
            sel = @(D) row_range(D.l2eqa_modis_3x3) <  thresh;
            tag = '';
        case 'atleast'
            sel = @(D) row_range(D.l2eqa_modis_3x3) >= thresh;
            tag = 'hi';
        otherwise
            error('region_season_dT3x3_subset:direction', ...
                  'DIRECTION must be ''below'' or ''atleast''.');
    end

    outName = sprintf('region_season_three_way_dT%03d%s', round(1000*thresh), tag);
    fprintf('\nregion_season_dT3x3_subset: dT3x3 %s %.3f degC -> %s\n', ...
            direction, thresh, outName);

    T = region_season_three_way('Source', 'matchups', ...
                                'ExtraVars', {'l2eqa_modis_3x3'}, ...
                                'Select', sel, ...
                                'Bootstrap', p.Results.Bootstrap, ...
                                'OutName', outName, ...
                                'Save', true, extra{:});
end

% ---------------------------------------------------------------------------
function r = row_range(c)
    X = reshape(cell2mat(c), 9, [])';
    r = max(X, [], 2) - min(X, [], 2);
end
