"""Redraw LATEX/figures/correlated_error_simulation.pdf (fig:correlated_sim).

The simulation is cell 16 of Arup's ISSUE_ANALYSES/Figure_8/3wayAnalysis_clean.ipynb,
copied unchanged (same seed, sample size, true sigmas, r_AM grid and three_way
estimator from cell 5).  Two differences: the right-hand panel (per cent bias,
the left panel rescaled) and the suptitle are dropped (Peter, 2026-10-26), and
r_AM, sigma and degC, written as plain text in the original, are typeset as
$r_{AM}$, $\\sigma$ and degrees C.

Error bars (Peter, 2026-10-27, LOG P569): at each r_AM, the sampling uncertainty the
recovered sigma would have for a sample the size of the whole dataset (N_FULL) and of
the smallest latitude-band stratum drawn in Section 6.5 (N_SMALL).  Each is +-2 SD of
the recovered sigma over independent samples of that size drawn from the same model
(Gaussian errors, the true sigmas and r_AM of that point): N_REP_FULL and N_REP_SMALL
replicates, seed 7.  These are not uncertainties of the plotted points (N 200,000).

P749 (D89): r_AM now spans -1 to 1, since the sign of c_AM is not established; the r_AM >= 0
points are drawn first, from the same streams as before, so they are unchanged.

Used by: ISSUE_ANALYSES/figure_label_typesetting/; ISSUE_ANALYSES/sign_of_cAM/.
Usage:  python3 correlated_error_simulation_fig.py <output.pdf>
"""
import sys
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

COL_A, COL_M, COL_B = '#2196F3', '#FF9800', '#4CAF50'


def three_way(a, m, b):
    V_am, V_ab, V_mb = np.var(a - m), np.var(a - b), np.var(m - b)
    return (np.sqrt(max((V_am + V_ab - V_mb) / 2, 0)),
            np.sqrt(max((V_am + V_mb - V_ab) / 2, 0)),
            np.sqrt(max((V_ab + V_mb - V_am) / 2, 0)))


n_samples = 200_000
true_sigma_a, true_sigma_m, true_sigma_b = 0.40, 0.30, 0.25
rng = np.random.default_rng(42)
true_sst = rng.normal(15, 8, n_samples)

N_FULL, N_SMALL = 495_187, 232   # Task #65 (D88); was 524_662, 239 (D87), 706_326, 361 (D85) and 2_484_326, 1_269
N_REP_FULL, N_REP_SMALL = 100, 2000
rng_mc = np.random.default_rng(7)


def sampling_sd(cov, n, n_rep, chunk=500_000):
    """SD of the recovered sigmas over n_rep independent samples of size n."""
    L = np.linalg.cholesky(cov)
    out = np.empty((n_rep, 3))
    for k in range(n_rep):
        s = np.zeros(6); cnt = 0       # running sums of the three differences and squares
        while cnt < n:
            m = min(chunk, n - cnt)
            e = rng_mc.standard_normal((m, 3)) @ L.T
            d = np.column_stack((e[:, 0] - e[:, 1], e[:, 0] - e[:, 2], e[:, 1] - e[:, 2]))
            s[:3] += d.sum(0); s[3:] += (d**2).sum(0); cnt += m
        V_am, V_ab, V_mb = (s[3:] - s[:3]**2 / n) / (n - 1)
        out[k] = [np.sqrt(max((V_am + V_ab - V_mb) / 2, 0)), np.sqrt(max((V_am + V_mb - V_ab) / 2, 0)),
                  np.sqrt(max((V_ab + V_mb - V_am) / 2, 0))]
    return out.std(0, ddof=1)


results = []
sd_full, sd_small = [], []
# r_AM >= 0 first, exactly as before (same random streams); the negative half (P749, D89: the sign
# of c_AM is not known) is drawn afterwards from the continuing streams, then the rows are sorted.
R_GRID = np.concatenate((np.arange(0.0, 1.001, 0.05), -np.arange(0.05, 1.001, 0.05)))
for r_am in R_GRID:
    cov_am = r_am * true_sigma_a * true_sigma_m
    Sigma = np.array([[true_sigma_a**2, cov_am, 0.0],
                      [cov_am, true_sigma_m**2, 0.0],
                      [0.0, 0.0, true_sigma_b**2]])
    eps = rng.multivariate_normal([0, 0, 0], Sigma, n_samples)
    results.append((r_am, *three_way(true_sst + eps[:, 0], true_sst + eps[:, 1],
                                     true_sst + eps[:, 2])))
    if abs(r_am) < 0.999:              # |r_AM| = 1: singular covariance, no Cholesky
        sd_full.append(sampling_sd(Sigma, N_FULL, N_REP_FULL))
        sd_small.append(sampling_sd(Sigma, N_SMALL, N_REP_SMALL))
    else:
        sd_full.append(np.full(3, np.nan)); sd_small.append(np.full(3, np.nan))
sim = np.array(results)
sd_full, sd_small = np.array(sd_full), np.array(sd_small)
o = np.argsort(sim[:, 0]); sim, sd_full, sd_small = sim[o], sd_full[o], sd_small[o]

RAM = r'$r_{AM}$'
# LOG P669: smaller canvas, larger type, so labels print near 8 pt at 0.6 of the text width (was 7.5 x 6 in, 10 pt)
plt.rcParams.update({'font.size': 12})
fig, ax1 = plt.subplots(figsize=(5.2, 5.2))
ax1.axhline(y=true_sigma_a, color=COL_A, ls='--', alpha=0.7, label=rf'True $\sigma$ AMSR-E ({true_sigma_a})')
ax1.axhline(y=true_sigma_m, color=COL_M, ls='--', alpha=0.7, label=rf'True $\sigma$ MODIS ({true_sigma_m})')
ax1.axhline(y=true_sigma_b, color=COL_B, ls='--', alpha=0.7, label=rf'True $\sigma$ Buoy ({true_sigma_b})')
ax1.plot(sim[:, 0], sim[:, 1], 'o-', ms=3, color=COL_A, lw=2, label=r'Estimated $\hat{\sigma}$ AMSR-E')
ax1.plot(sim[:, 0], sim[:, 2], 's-', ms=3, color=COL_M, lw=2, label=r'Estimated $\hat{\sigma}$ MODIS')
ax1.plot(sim[:, 0], sim[:, 3], '^-', ms=3, color=COL_B, lw=2, label=r'Estimated $\hat{\sigma}$ Buoy')
dx = 0.012
for j, col in enumerate((COL_A, COL_M, COL_B)):
    ax1.errorbar(sim[:, 0] - dx, sim[:, j + 1], yerr=2 * sd_full[:, j], fmt='none', ecolor='k',
                 elinewidth=1, capsize=2, zorder=3)
    ax1.errorbar(sim[:, 0] + dx, sim[:, j + 1], yerr=2 * sd_small[:, j], fmt='none', ecolor=col,
                 elinewidth=1, capsize=2, alpha=0.8, zorder=3)
ax1.errorbar([], [], yerr=[], fmt='none', ecolor='k', capsize=2,
             label=rf'$\pm 2$ SD sampling, $N$ = {N_FULL:,} (left)')
ax1.errorbar([], [], yerr=[], fmt='none', ecolor='0.4', capsize=2,
             label=rf'$\pm 2$ SD sampling, $N$ = {N_SMALL:,} (right)')
ax1.set_xlabel(f'Cross-correlation between AMSR-E and MODIS errors ({RAM})')
ax1.set_ylabel(r'$\hat{\sigma}$ (°C)')
ax1.set_title(r'Three-way $\hat{\sigma}$ estimates vs satellite error correlation')
ax1.legend(loc='upper center', bbox_to_anchor=(0.5, -0.21), ncol=2, fontsize=10, frameon=False)   # below the axes from LOG P669: at the larger type it hid the MODIS curve
ax1.grid(alpha=0.3)
ax1.set_ylim(bottom=0)
ax1.set_xlim(-1.05, 1.05)
ax1.axvline(0, color='0.5', lw=0.8)

plt.tight_layout()
plt.savefig(sys.argv[1], dpi=300, bbox_inches='tight')

print(f"{'r_AM':>6} {'sigA':>8} {'sigM':>8} {'sigB':>8} | SD N_full A M B | SD N_small A M B")
for row, f, sm in zip(sim, sd_full, sd_small):
    print(f"{row[0]:>6.2f} {row[1]:>8.4f} {row[2]:>8.4f} {row[3]:>8.4f} | "
          f"{f[0]:.4f} {f[1]:.4f} {f[2]:.4f} | {sm[0]:.4f} {sm[1]:.4f} {sm[2]:.4f}")
