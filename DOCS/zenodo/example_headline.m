% EXAMPLE_HEADLINE  Reproduce the three-way error estimates of the paper from the matchup tables.
%
%   Run in the folder holding matchups_2002.parquet ... matchups_2011.parquet (MATLAB R2019a or
%   later, for parquetread). Selects the 495,187 matchups that survived every stage of the filter
%   cascade (cascade_stage == 8), applies the cool-skin correction to the convolved MODIS SST and
%   solves the three-way system assuming uncorrelated errors. Expected output:
%       N = 495187
%       sigma AMSR-E 0.317, MODIS 0.270, buoy 0.233 degC
%       bounds AMSR-E [0.241, 0.393], MODIS [0.175, 0.356], buoy [0, 0.310] degC

cols = {'cascade_stage', 'buoy_sst', 'L2eqa_AMSR_E_SST', 'l2eqa_conv_modis_sst', 'l2eqa_amsre_wind_speed'};
A = []; M = []; B = [];
for yr = 2002:2011
    T = parquetread(sprintf('matchups_%d.parquet', yr), 'SelectedVariableNames', cols);
    T = T(T.cascade_stage == 8, :);                          % the matchups of the paper
    W = double(T.l2eqa_amsre_wind_speed);
    dT = -0.14 - 0.30 .* exp(-W ./ 3.7);                     % skin minus sub-skin (cool skin)
    A = [A; double(T.L2eqa_AMSR_E_SST)];                     %#ok<AGROW>
    M = [M; double(T.l2eqa_conv_modis_sst) - dT];            %#ok<AGROW>
    B = [B; double(T.buoy_sst)];                             %#ok<AGROW>
end

Vam = var(A - M);  Vab = var(A - B);  Vmb = var(M - B);
a = (Vam + Vab - Vmb) / 2;  m = (Vam + Vmb - Vab) / 2;  b = (Vab + Vmb - Vam) / 2;
fprintf('N = %d\n', numel(A));
fprintf('sigma AMSR-E %.3f, MODIS %.3f, buoy %.3f degC\n', sqrt(a), sqrt(m), sqrt(b));
fprintf('bounds AMSR-E [%.3f, %.3f], MODIS [%.3f, %.3f], buoy [0, %.3f] degC\n', ...
        a / sqrt(Vam), sqrt(Vab), m / sqrt(Vam), sqrt(Vmb), sqrt(b + a * m / Vam));
