# Analysis of Skewed Differences between AMSR-E and MODIS SSTs

## The skewed distribution

The distribution of SST<sub>AMSR-E</sub> - SST<sub>convolved MODIS</sub> is skewed to the positive side, a significant fraction of the anomalous values are likely due to unresolved clouds.

## Determining the cause

I think that the best way to address this is to generate a dozen or so figures showing the AMSR-E and MODIS SST fields centered on > 3 sigma matchups, both positive and negative. Five of each should expose the issues pretty quickly since most would be due to a problem rather than a simple Gaussian case.

Task #1: Write a Matlab script to randomly select 50 matchups from the archive (/Volumes//Volumes/MODIS_L2_Orbits/AQUA/RSS_Orbits/2004/mm/ where mm is the month from 01 to 12) with  SST<sub>AMSR-E</sub> - SST<sub>convolved MODIS</sub> > 3 σ and 50 for SST<sub>AMSR-E</sub> - SST<sub>convolved MODIS</sub> < -3 σ. The table of matchups from which a) to determine σ and b) to draw these samples is in /Users/petercornillon/Dropbox/Data/MODIS_L2/matchups_v2/matchups_filtered.parquet. The filenames are in the column 'orbit_name' and the location of the AMSR-E and convolved MODIS pixels in the L2Eqa grid of this orbit are shown. The script should cutout a 33x33 pixel region centered on this location for each of the two fields and these should be put in a new table along with the appropriate variables extracted from the matchup table. The first 50 lines of this table should be for vales > 3σ and the last 50 for values < -3σ. Write the .m script and the output of the script in /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/Claude_diagnostic_analyeses/skewed_AMSR-E_MODIS difference/Matlab/. Create the folder if not there. Finally, to the script add a display option. The display option would allow the user to step through the 100 cases one-by-one showing the AMSR-E SST field to the left, the MODIS SST field to the right and the difference field between the two. The AMSR-E and MODIS fields should use the same colorbar. When you run the script do not run it in the display mode.
