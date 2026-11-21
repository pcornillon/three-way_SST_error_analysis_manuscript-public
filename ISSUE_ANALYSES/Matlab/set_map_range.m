function set_map_range(rng, varargin)
%SET_MAP_RANGE  Set the colour range of the difference-map images in Figures 1 & 3.
%
%   The mean maps (Figure 1) and standard-deviation maps (Figure 3) drawn by
%   MATCHUP_ORBIT_POSITION_MAP default to a PER-PANEL percentile colour range, so the
%   three panels in a figure are NOT on a common scale and cannot be compared by eye.
%   This helper overrides those ranges on the already-drawn figures -- the usual use is
%   to put every difference map on ONE common range.  Run
%   matchup_orbit_position_map('Plot', true) first, then call this.
%
%   set_map_range(W)         SYMMETRIC.  Each difference map -> centre +/- W, where the
%                            centre is the value the panel was built around: the
%                            count-weighted MEAN for a Figure-1 mean map, the whole-orbit
%                            pooled SIGMA for a Figure-3 std map.  This gives every panel
%                            the SAME contrast while keeping its natural centre.  W in degC.
%   set_map_range([LO HI])   ABSOLUTE.  Each difference map -> clim [LO HI] (degC).
%   set_map_range({a,b,c})   PER-PANEL, in the order A-M, A-B, M-B; each of a,b,c is
%                            itself a W or an [LO HI] as above ([] leaves that panel as is).
%   set_map_range([])        RESET every difference map to its automatic percentile range.
%
%   Name/value options:
%     'Kind'     'both'      Which figure's maps to act on:
%                            'mean' (Figure 1 only) | 'std' (Figure 3 only) | 'both'.
%                            NOTE: a Figure-1 bias map varies by ~+/-0.03 degC while a
%                            Figure-3 std map sits near ~0.3 degC, so a single scalar W
%                            rarely suits both at once -- set them separately with 'Kind',
%                            or use absolute [LO HI] per figure.
%     'Figures'  <handles>   Only act on these figures.  Default: every open figure that
%                            contains difference maps.
%     'Count'    false       Also apply to the matchup-count map (rarely wanted; a scalar
%                            W is ignored for it since it has no centre -- use [LO HI]).
%
%   Examples:
%     matchup_orbit_position_map('Plot', true);      % draw Figures 1-3
%     set_map_range(0.03, 'Kind', 'mean');           % Fig 1: every bias map -> mu +/- 0.03
%     set_map_range([-0.03 0.03], 'Kind', 'mean');   % Fig 1: absolute common scale
%     set_map_range(0.05, 'Kind', 'std');            % Fig 3: every std map -> sigma +/- 0.05
%     set_map_range({0.02, 0.03, 0.03}, 'Kind', 'mean');   % per-panel A-M/A-B/M-B
%     set_map_range([], 'Kind', 'std');              % Fig 3 back to automatic
%
%   See also MATCHUP_ORBIT_POSITION_MAP.

    p = inputParser;
    p.addParameter('Kind',    'both', @(s) any(strcmpi(s, {'both', 'mean', 'std'})));
    p.addParameter('Figures', [],     @(h) isempty(h) || all(isgraphics(h(:))));
    p.addParameter('Count',   false,  @(x) islogical(x) || isnumeric(x));
    p.parse(varargin{:});
    o = p.Results;

    % Validate rng up front so a bad call fails clearly rather than per-axis.
    if ~(isempty(rng) || (isnumeric(rng) && (isscalar(rng) || numel(rng) == 2)) || iscell(rng))
        error('set_map_range:badRange', ...
              ['RNG must be [] (reset), a scalar W, a 2-vector [LO HI], or a cell ' ...
               '{a,b,c} of those for the A-M, A-B, M-B panels.']);
    end

    if isempty(o.Figures)
        figs = findobj(groot, 'Type', 'figure');
    else
        figs = o.Figures;
    end
    if isempty(figs)
        warning('set_map_range:noFigures', 'No open figures to act on.');
        return
    end

    axAll = findobj(figs, 'Type', 'axes');
    n = 0;
    for i = 1:numel(axAll)
        a    = axAll(i);
        tag  = a.Tag;
        kind = getappdata(a, 'mapKind');
        isDiff  = strcmp(tag, 'diffmap');
        isCount = strcmp(tag, 'countmap');
        if ~(isDiff || (isCount && o.Count)), continue; end
        if isDiff && ~strcmpi(o.Kind, 'both') && ~strcmpi(kind, o.Kind), continue; end

        spec = pick_spec(rng, getappdata(a, 'mapPair'));
        if apply_clim(a, spec), n = n + 1; end
    end

    if n == 0
        warning('set_map_range:noMaps', ...
                ['No matching difference-map axes found. Run ' ...
                 'matchup_orbit_position_map(''Plot'', true) first (and check ''Kind'').']);
    else
        fprintf('set_map_range: updated %d map axis(es).\n', n);
    end
end

% ======================================================================
function spec = pick_spec(rng, pair)
% Resolve the range spec for one panel. A cell selects by panel (A-M, A-B, M-B);
% anything else applies to every panel.
    if iscell(rng)
        idx = find(strcmp(pair, {'AM', 'AB', 'MB'}), 1);
        if isempty(idx) || idx > numel(rng)
            spec = 'skip';                 % e.g. the count map under a per-panel cell
        else
            spec = rng{idx};
        end
    else
        spec = rng;                        % [], scalar, or [lo hi] -> all panels
    end
end

% ======================================================================
function did = apply_clim(a, spec)
% Set clim on axis a from spec: [] resets to autoClim; scalar is a half-width about the
% panel centre; a 2-vector is absolute. Returns whether anything was changed.
    did = false;
    if isequal(spec, 'skip'), return; end

    if isempty(spec)                                   % reset
        c = getappdata(a, 'autoClim');
        if numel(c) == 2 && c(2) > c(1), clim(a, c); did = true; end
        return
    end

    if isscalar(spec)                                  % centre +/- W
        ctr = getappdata(a, 'mapCenter');
        if isempty(ctr) || ~isfinite(ctr)
            warning('set_map_range:noCentre', ...
                    'Axis "%s" has no centre; use an absolute [LO HI] for it.', a.Tag);
            return
        end
        lo = ctr - spec;  hi = ctr + spec;
        if strcmpi(getappdata(a, 'mapKind'), 'std'), lo = max(lo, 0); end
    else                                               % absolute [lo hi]
        lo = spec(1);  hi = spec(2);
    end

    if hi > lo
        clim(a, [lo hi]);
        did = true;
    else
        warning('set_map_range:emptyRange', 'Ignoring non-increasing range [%g %g].', lo, hi);
    end
end
