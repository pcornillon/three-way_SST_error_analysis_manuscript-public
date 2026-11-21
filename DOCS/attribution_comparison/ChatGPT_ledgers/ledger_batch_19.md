File: `2026-10-12_1518_EDT_cornillon-laptop.md`

First line beginning `## `:
```text
## P1 · 2026-10-12 15:18 EDT · Mention L2eqa evaluation in abstract?
```

Last line beginning `## `:
```text
## P27 · 2026-10-14 13:43 EDT · abstract: correlation "which is likely"
```

Read completely. The final entry ends after an abbreviated editing-tool call; completion of that edit is not shown. Prompt references below use the running numbers in the supplied `LOG.md`, rather than obsolete numbers quoted within responses.

Cumulative ledger. Each line gives **idea | first appearance; later refinement where relevant | proposer | provisional class**. “Baseline” means present before the supplied sessions; its earlier provenance remains NA. Proposed explanations and unperformed tests remain explicitly qualified.

1. Global co-orbital L2 analysis | NA—baseline, D1–2 | Humans | R
2. Swath-coordinate rather than Earth-fixed-grid framing | NA—baseline; 1012_1518 P411–415, P417 | Humans; Peter corrects wording, assistant revises | E
3. Distinguishing error, bias and uncertainty | NA—baseline, D16 | Humans | NA
4. AMSR-E calibration, retrieval and RFI error sources | NA—baseline | Humans | NA
5. Short-scale versus coherent MODIS errors | NA—baseline; 0806_1502 P47 | Humans; assistant develops | p
6. Footprint averaging of pixel noise and correct footprint-error notation | NA—baseline; 0806_1502 P47; 1012_1518 P396 | Humans; assistant develops and corrects scale label | p
7. RSS version 7 and MODIS R2019 products | NA—baseline, D3–4 | Humans | NA
8. MODIS averaging to L2eqa followed by footprint convolution | NA—baseline, D3/6 | Humans | p
9. Quality-5 drifter selection | NA—baseline, D5 | Humans | R
10. Exclusion of ships, coastal platforms and Argo | NA—baseline, D69 | Humans | p
11. Buoy duplication and iterative matching | NA—baseline, D7 | Humans | R
12. Space–time matching and exact distance | NA—baseline, D7 | Humans | NA
13. Filtering cascade and correction of its description | NA—baseline; 0807_1209 P92 | Humans; assistant identifies correction | i
14. All-valid 3×3 neighbourhood screen | NA—baseline, D9; 1012_1518 P402–406 | Humans; Peter requests accurate wording | p
15. Donlon cool-skin correction | NA—baseline, D10 | Humans | R
16. Measurement-depth mismatch | NA—baseline | Humans | NA
17. Daytime low-wind exclusion | NA—baseline; 0807_1209 P84; 1012_1518 P419 | Humans; assistant checks cited precedent | p
18. Pair-variance three-way inversion | NA—baseline, D14 | Humans | p
19. Heavy tails and iterative clipping | NA—baseline, D11 | Humans | p
20. Clipping convergence | NA—baseline; 0807_1209 P93 | Humans | p
21. Separating tail behaviour from measurement uncertainty | NA—baseline, D11 | Humans | p
22. Bootstrap uncertainty versus systematic limitations | NA—baseline; 0806_1145 P38–54; 0807_1209 P67 | Humans; assistant validates and corrects | i
23. Correlated-satellite Monte Carlo experiment | NA—baseline, D13 | Humans | p
24. Satellite lower bounds and buoy upper bound | NA—baseline, D13; 0824_1617 P120 | Humans | p
25. Global daytime and nighttime uncertainties | NA—baseline, D63 | Humans | R
26. Baseline MATLAB counts | NA—baseline, D17 | Peter, as recorded | NA
27. L2/L3 uncertainty ordering and neutral wording about gridding effects | NA—baseline; 1012_1518 P412, P416–419 | Humans; Peter challenges directional implication | p
28. Iterative, unclipped and MAD estimates compared | NA—baseline; 0807_1209 P103–104; 0824_1617 P117–120 | Humans; assistant corrects interpretation | i
29. Non-Gaussian buoy-error interpretation withdrawn and reconsidered | NA—baseline; 0824_1617 P117–120; 0829_1230 P130; 1009_2020 P373 | Humans; assistant critiques and rewrites | i
30. Buoy representativeness error | NA—baseline; 0829_1230 P130–135 | Humans | p
31. Residual-warming explanation replaced | NA—baseline; 0807_1209 P86 | Humans; assistant proposes replacement after challenge | i
32. Objections to the warming explanation | NA—baseline; 0807_1209 P65, P78–86 | Human reviewer; assistant develops | i
33. Wind-binned bias analysis | NA—baseline; 1006_2146 P358–360 | Humans; Peter specifies pre-exclusion analysis | p
34. Invalid-neighbour count as a predictor | NA—baseline, D67/70 | Humans | p
35. MODIS uncertainty floor and cloud/atmospheric interpretation | NA—baseline | Humans | R
36. Weak AMSR-E and increasing buoy cloud dependence | NA—baseline; 0829_1230 P131 | Humans; assistant quantifies | p
37. Strict-versus-lenient screening sensitivity, with Gentemann analogy withdrawn | NA—baseline; 1012_1518 P417–419 | Humans; assistant discovers unsupported analogy | p
38. Geographic aerosol and cold-coast patterns | NA—baseline | Humans | R
39. Monthly latitude–time patterns and observing network | NA—baseline | Humans | p
40. Fourth-source constraints on covariance | NA—baseline; 0806_1145 P41 | Humans | p
41. Successor-instrument applications | NA—baseline | Humans | NA
42. Reusable matchup table | NA—baseline | Humans | NA
43. Calling the analysis L2 despite within-swath regridding | 1012_1518 P413; P415, P417 | Peter raises issue; assistant develops qualified defence | i
44. Virtual AMSR-E footprint centred on each L2eqa cell | 1012_1518 P414; P415 | Peter asks; assistant traces implementation | p
45. Native/remapped comparison and verified interpolation sensitivity | 0807_1209 P71–72; 0829_1230 P166–171; 1012_1518 P415–417 | Peter requests and corrects provenance; assistant tests | p
46. Consistent 1 km, L2eqa and convolved MODIS names | 1012_1518 P395–396 | Peter requests distinction; assistant proposes names | E
47. Gentemann input corrections: 1 km MODIS averaged to 25 km, without mixing overpasses | 1012_1518 P417; P418–419 | Peter requests source check; assistant discovers errors | i
48. Cloud screen uses unconvolved L2eqa MODIS, not convolved MODIS | 1012_1518 P396; baseline D17 | Assistant | i
49. Explicit representativeness and covariance equations | 0927_1138 P276–280; 1006_2146 P343–345 | Peter questions; assistant derives and corrects | i
50. Error–truth independence assumptions | 0806_2129 P51; 0807_1209 P56/P90 | Both; precise origination unresolved | NA
51. Sparse-cell problems | 0807_1209 P80–82 | Peter requests audit; assistant discovers | i
52. Fractional-bias calculation inputs | 0824_1617 P124 | Peter identifies missing inputs; assistant derives | p
53. Orbit-coordinate versus geographic analysis | 0721_1441 P16/P21 | Peter | p
54. Regional heterogeneity | NA—July 29–30 index; 0807_1209 P79 | Initial proposer NA; Peter wording, assistant correction | i
55. Nine complete years for seasonal balance | 1006_2146 P358–359, D66 | Peter specifies period; assistant tests and recommends paper-wide use | p
56. Population and mixed-branch wind distinctions | 0723_1615 P31; 0807_1209 P56/P66 | Initial proposer NA; assistant articulates | NA
57. Neighbourhood-range heterogeneity analysis | 0829_1230 P132 | Peter | p
58. Subcell proxy and uncertainty-floor limitations | 0829_1230 P132–133/P157 | Assistant | i
59. Quantisation and aliasing explanation | 0829_1230 P132, D48 | Assistant | i
60. Decile binning and tied values | 0829_1230 P132–133/P135 | Assistant proposes; Peter tests; assistant identifies ties | i
61. Global clipping before binning | 0829_1230 P133, D49 | Assistant | i
62. Manuscript-wide natural-neighbour/MATLAB regeneration | 0926_1723 P232; 1006_2146 P346–347; 1009_2020 P373 | Peter directs; assistant regenerates | R
63. Variance associated with mean structure | 0722_1619 P26/P28 | Initial proposer NA; assistant estimates | NA
64. Antisymmetric AMSR-E and symmetric MODIS structure | 0722_1619 P27–28 | Peter identifies bias issue; assistant develops parity interpretation | i
65. Satellite clipping retains buoy anomaly | 0829_1230 P130, D45 | Peter requests test; assistant corrects interpretation | i
66. Gaussian clipping null need not equal one | 0829_1230 P130, D45/47 | Assistant | i
67. Inversion amplification versus buoy-distribution shape | 0824_1617 P117; 0829_1230 P130 | Assistant | i
68. Buoy-aware clipping lowers inferred buoy uncertainty | 0829_1230 P130, D45; 1009_2020 P373 | Peter requests clipping test; assistant develops variants and finds result | i
69. Buoy heterogeneity hypothesis | 0829_1230 P130, D46 | Peter; assistant tests | p
70. Nonnegative buoy variance bounds satellite covariance | 0806_1145 P40; 0807_1209 P56, D21 | Assistant | i
71. Tighter covariance bounds using nominal buoy uncertainty | 0806_1145 P40; 0807_1209 P56; 1006_2146 P344–345 | Assistant derives and corrects equality to limit | i
72. Pairwise bounds equivalent to D21 | 0807_1209 P71, D28 | Peter asks; assistant derives identity | i
73. Bias analysis must precede warming exclusion | 1006_2146 P358–360 | Assistant discovers consequence; Peter specifies correction | i
74. Wind-matched daytime excess | 0807_1209 P84 | Peter challenges explanation; assistant proposes replacement | i
75. No comparable Region 6 daytime gap | 0807_1209 P86; 0824_1617 P108 | Peter requests test; assistant qualifies | p
76. Earlier wind/latitude confounding claim | NA—current manuscript; origin missing | NA | NA
77. Geometry versus warming explanation | NA—baseline; 0807_1209 P65/P78–86 | Both; precise origination unresolved | NA
78. Within-cloud-bin clipping | 1006_2146 P358/P362; 1009_2020 P374–375 | Assistant proposes; Peter authorises provisional use and tests | i
79. Twenty-four strata | NA—July 29–30 Task 12 index | NA | NA
80. Region 6 austral-winter behaviour | NA—July 29–30 index; 0806_1210 P37; 0807_1209 P65; 1009_2020 P373–374 | Initial proposer NA; Peter interprets, assistant corrects | i
81. MODIS scan-dependent uncertainty persists after averaging | 1009_2020 P375–379/P383 | Peter requests tests; assistant measures and qualifies | i
82. Pairwise daytime/nighttime asymmetry | 0807_1209 P64–65 | Peter | p
83. Sum identity and anticorrelated inferred uncertainties | 0806_1502 P45/P47 | Assistant | i
84. Total-and-share coordinates | 0806_1502 P49 | Assistant; Peter requests transformation | i
85. Three categories of uncertainty | 0807_1209 P67–68 | Assistant; Peter corrects third category | i
86. Regionally varying covariance | 0807_1209 P68; 1012_1518 P407–409 | Peter corrects; assistant formalises and applies caveat | i
87. Reference-temperature and coherent atmospheric errors | 0806_1502 P46–47; 0825_2303 P152 | Peter proposes mechanism; assistant corrects split-window account | i
88. Exceptions to opposing seasonal patterns | 0806_1502 P46 | Peter identifies pattern; assistant finds exceptions | i
89. Covariance shifts both satellite estimates in the same direction | 0806_1502 P47 | Assistant | i
90. Raw MODIS–buoy differences as a geographic guide despite partition differences | 0807_1209 P64; 1012_1518 P407–409 | Peter; assistant adds buoy and covariance caveats | i
91. Across-swath comparison of three MODIS scales | 1009_2020 P376–377/P384–385 | Peter specifies comparison; assistant implements | p
92. Bootstrap validation simulation | 0806_1145 P38 | Peter requests simulation; assistant designs | i
93. True SST cancels from pair differences | 0806_1145 P40 | Assistant | i
94. Measured correlation is not error correlation | 0806_1145 P40 | Assistant | i
95. SST-bin reference-error problem | 0806_1145 P41; 0806_2129 P51 | Peter/earlier ChatGPT; assistant quantifies | i
96. Weighting and multimodality | 0806_1502 P42–43 | Peter requests weighting; assistant discovers effect | i
97. Exclusion of Region 3 | 0807_1209 P56, D22 | Assistant | i
98. Promote stratified results and separate discussion/conclusions | 0807_1209 P66–70, D25 | Peter sets priority; assistant organises | E
99. DJF uses the same pooled months | 0807_1209 P69, D26; 1006_2146 P357 | Peter asks; assistant establishes | i
100. Reject season selection by maximum spread | 0807_1209 P69–70 | Assistant identifies bias; Peter rejects approach | i
101. Put identities in results and interpretation in discussion | 0807_1209 P70, D27 | Assistant | E
102. Common count colour scales | 0807_1209 P73, D30 | Assistant | p
103. Symmetric elevation versus daytime asymmetry | 0807_1209 P78 | Peter proposes mechanism; assistant distinguishes | i
104. Scan-tilt control | 0807_1209 P79 | Peter; assistant develops offset comparison | i
105. Solar-angle/glint test, subsequently dropped | 0807_1209 P78–80 | Peter requests; assistant tests; Peter drops | i
106. Correction of one-arm wind interpretation | 0807_1209 P83–86 | Peter challenges; assistant traces cause | i
107. Consistent symbols and filtering terminology | 0807_1209 P82/P89–92 | Peter directs; assistant edits | E
108. Threshold overclaim | 0807_1209 P93 | Peter asks; assistant identifies contradiction | i
109. Region 4 boundary check | 0807_1209 P98 | Peter; assistant verifies | p
110. Scientific priorities for revision | 0807_1209 P100, D41 | Peter | E
111. Retain MAD and merge Monte Carlo discussion | 0824_1617 P118/P120, D42–43 | Assistant proposes retaining MAD; Peter requests merger | E
112. Warm tails in AMSR-E pair differences | 0824_1617 P129—index only | Assistant, as indexed | i
113. Shared-buoy covariance of pair differences | 0806_2129 P51; 0807_1209 P68; 0829_1230 P131 | Assistant derives; Peter questions | i
114. Homogeneous-AMSR-E prediction | 0829_1230 P134, D50 | Peter | p
115. Correction of claim that AMSR-E is unchanged | 0829_1230 P135, D50 | Assistant bootstraps; Peter questions; assistant corrects | i
116. Heterogeneous-subset analysis | 0829_1230 P155, D51 | Peter; assistant computes | p
117. Buoy-fit intercept as a bound | 0829_1230 P156, D52 | Peter requests plot; assistant fits and interprets | i
118. Unresolved low-range floor | 0829_1230 P157–158 | Peter asks; assistant subdivides | i
119. Wide-bin convexity effect | 0829_1230 P159, D53 | Peter proposes mechanism; assistant determines sign and size | i
120. Aggregation correction | 0829_1230 P160–161 | Peter requests correction; assistant derives | p
121. Fixed-width linearity test | 0829_1230 P159, D53 | Assistant follows Peter’s hypothesis | i
122. Lowest point does not determine slope | 0829_1230 P162 | Peter requests test; assistant finds | i
123. Nine-cell Gaussian calculation | 0829_1230 P163, D54 | Peter; assistant derives | p
124. Failure of simple subpixel quadrature model | 0829_1230 P163–164 | Peter proposes model; assistant tests variants and diagnoses | i
125. Raw MODIS–buoy linearity | 0829_1230 P165 | Assistant | i
126. Eight-neighbour control | 0829_1230 P165 | Assistant | i
127. Synthetic interpolation/noise/gradient experiment | 0829_1230 P166, D55 | Peter requests investigation; assistant designs | i
128. Actual natural-neighbour versus nearest-neighbour provenance | 0807_1209 P72; 0829_1230 P167/P170–171 | Peter demonstrates; assistant verifies | p
129. Longitude-branch defect | 0912_0738 P202; 0926_1723 P244 | Assistant | i
130. Separate generation changes from longitude-fix effects | 0912_0738 P203–204, D57 | Peter; assistant estimates | p
131. Natural interpolation screens problematic AMSR-E values | 0912_0738 P202–203 | Peter proposes stencil issue; assistant identifies outliers | i
132. SST scaling error of factor 200 | 0909_0249 P187–188 | Assistant discovers; Peter directs repair | i
133. Native-L2 seed construction | 0909_0249 P193–196 | Peter; assistant derives and validates | p
134. Whole-year processing avoids month-boundary loss | 0909_0249 P188 | Assistant identifies 45 lost rows | i
135. Controlled 1 km regridding comparison | 0912_0738 P202–204, D58 | Assistant recommends; Peter selects | i
136. Scale-mismatch allocation: lower buoy estimate need not mean better agreement | 0912_0738 P202–205; 0927_1138 P272–278; 1009_2020 P377 | Peter requests tests; assistant interprets and corrects | i
137. Intermediate-scale optimum | 0912_0738 P205–206/P209–210 | Assistant finds; Peter requests multiyear test | i
138. Quadrature claim withdrawn | 0912_0738 P205–206 | Assistant claims; Peter requests test; assistant withdraws | i
139. Interannual spread exceeds bootstrap uncertainty | 0912_0738 P206/P209–210 | Peter requests bootstrap; assistant discovers | i
140. Clean-regime ordering and bounds | 0912_0738 P208–210 | Peter proposes hypothesis; assistant obtains results | i
141. Covariance-invariant ordering requires matched truth | 0912_0738 P210; 1001_1658 P299 | Assistant derives and qualifies | i
142. Clean-cloud results do not establish a Gentemann ceiling | 0912_0738 P210–211 | Assistant proposes test; Peter approves; assistant finds | i
143. Variance as covariance difference | 0912_0738 P214 | Peter requests derivation; assistant resolves factor | i
144. Subcell coverage and standard deviation | 0927_1138 P261/P265–269 | Peter proposes and specifies plots; assistant checks and interprets | i
145. Retain three-way framing, with AMSR-E emphasis secondary | 0927_1138 P271–272, D60 | Peter rejects reframing | E
146. Scale-explicit error definitions | 0927_1138 P276–280/P287–289; 1001_1658 P299–300 | Peter questions and specifies notation; assistant derives and corrects | i
147. Nighttime 1 km cold tail and clearer-sky symmetry | 1001_1658 P303–306 completion/P309–310 | Peter requests test; assistant discovers cloud-stratified result | i
148. Separate second paper | 0927_1138 P272; 1001_1658 midturn 21:04/P311–312 | Peter proposes; assistant delineates; Peter adopts | E
149. Cross-scale covariance bounds | 1001_1658 P313–314 | Peter asks; assistant rejects raw approach and derives bounds | i
150. Retain fixed regions during regeneration | 1006_2146 P353/P355, D64 | Assistant recommends avoiding refit; Peter selects | i
151. Mixed-year table defect | 1006_2146 P356 event/P357, D65 | Assistant discovers; Peter chooses correction | i
152. Longitude/wind cascade | 0926_1723 P234; 1006_2146 P355–356 events | Assistant discovers and diagnoses; some effects unresolved | i
153. Minimum 200 observations per bin | 1006_2146 P365 event/P369–370, D68 | Assistant proposes and assesses impact; Peter adopts | i
154. Untraceable platform range | 1006_2146 P365 event/P369–370, D69 | Assistant finds variants; Peter challenges and approves correction | i
155. Cloud-analysis one-pass versus pooled-clipping defect | 1006_2146 P358–360; 1009_2020 P373, D70 | Peter requests code check; assistant reproduces and diagnoses | i
156. Gaussian cloud-bin clipping test | 1009_2020 P375 event | Peter specifies; assistant tests and interprets | p
157. East/west swath labels corrected | 1009_2020 P382–384 | Assistant checks; Peter approves and adds note | i
158. Restrict uncertainty claims to convolved MODIS | 1012_1518 P391–393/P410 | Peter identifies overclaim; assistant revises | E
159. Remove standalone contributions section and relocate material | 1012_1518 P406–407, D72 | Peter decides; assistant reorganises | E
160. Abstract explains bounds and orbit dependence | 1012_1518 P395/P402/P406–409 | Peter directs; assistant drafts | E
161. Conditional cutout selection | 0721_1441 P3 | Peter; assistant supplies threshold | p
162. Quiet-cutout selection | 0721_1441 P16 | Assistant | i
163. Missing extreme AMSR-E cases | 0721_1441 P25 | Peter; unverified | NA
164. Latitude-adjusted across-track analysis | 0722_1619 P27 | Assistant develops weighted two-way method | i
165. Nonmonotonic even MODIS component | 0722_1619 P28 | Assistant | i
166. Latitude-template parity analysis | 0722_1619 P28 | Assistant | i
167. Annual and seasonal pooling | 0723_1615 P31/P33–34 | Peter; assistant pools | p
168. Sparse-edge correction | 0722_1619 P27 | Assistant | i
169. Detector-noise correlation dilution | 0806_1145 P40 | Assistant | i
170. Negative variances, zero truncation and singular cases | 0806_1145 P38/P54 | Assistant | i
171. Full-covariance identifiability with truth mismatch | 0806_2129 P51; 0912_0738 P209; 1001_1658 P299 | Assistant corrects and adds mismatch covariance | i
172. Sensitivity and true-SST leakage | 0806_2129 P51; 0912_0738 P209 | Assistant | i
173. Local space–time binning proposal | 0806_2129 P51 | Assistant; untested | i
174. Pair-share figure | 0806_1502 P50 | Peter | E
175. Mean standard deviation differs from pooled standard deviation | 0806_1502 P46 | Assistant | i
176. Monotonic relationship between correlation and covariance | 0807_1209 P56 | Assistant | i
177. Nominal-buoy equality requires zero residual mismatch | 0807_1209 P56; 1006_2146 P344–345 | Assistant corrects; Peter approves | i
178. Harmonic approach rejected | 0807_1209 P69–70 | Assistant proposes; Peter rejects | i
179. Geographic confounding of pairwise day/night comparison | 0807_1209 P65 | Peter raises comparison; assistant identifies confounding | i
180. Qualified wind-azimuth explanation | 0807_1209 P65/P78–86 | Assistant proposes; Peter challenges; both refine | i
181. Pairwise seasonal analysis is covariance-blind | 0807_1209 P68 | Peter raises issue; assistant derives | i
182. Region 6 neighbours and seasonal MODIS–buoy behaviour | 0807_1209 P65 | Peter; assistant corrects | i
183. Stacked seasonal maps | 0807_1209 P60 | Peter | p
184. Orbit-branch and equator labels | 0807_1209 P61–62 | Peter | p
185. Bounds distinguished from sampling-error bars | 0807_1209 P67 | Peter; assistant corrects | i
186. Consistent bounds framing | 0807_1209 P56 | Assistant | E
187. Buoy and satellite seasonal covariation | 0807_1209 P64/P68 | Peter; assistant quantifies | i
188. Pairwise bounds under weaker assumptions | 0807_1209 P71 | Peter asks; assistant identifies advantage | i
189. Interpolation smooths noise | 0807_1209 P71–72 | Peter; assistant corrects account | i
190. Smoothing versus collocation confounding | 0807_1209 P72; 0829_1230 P167/P171; 1012_1518 P415–416 | Assistant; Peter requests explicit trade-off wording | i
191. Stratum bootstrap standard deviations | 0807_1209 P66/P74 | Peter; assistant computes | p
192. Region 6 bias-gradient contribution to variance | 0807_1209 P78 | Assistant | i
193. MODIS daytime-bias control | 0807_1209 P79 | Peter; assistant quantifies and corrects | i
194. Tsamalis wind-based alternative | 0807_1209 P82 | Assistant; Peter challenges | i
195. Winter pattern persists without Region 6 | 0807_1209 P83 | Peter requests test; assistant runs | p
196. Filtering-induced wind/day asymmetry | 0807_1209 P84 | Peter asks; assistant measures | i
197. MODIS-only variance cancels from AMSR-E estimate | 0807_1209 P84 | Assistant | i
198. High-wind weakening | 0807_1209 P86 | Assistant | p
199. Three-curve Region 6 wind comparison | 0807_1209 P85–86 | Peter requests; assistant adds third curve | p
200. General covariance equation | 0807_1209 P90, D38 | Peter; assistant qualifies | p
201. Filters distinguished from corrections | 0807_1209 P92 | Assistant corrects; Peter adds clause | i
202. Section order and forward references | 0807_1209 local P44; running P94–97 | Peter; assistant implements | E
203. Retire mirror text and use pointers | 0807_1209 local P54; running P100, D41 | Peter; assistant proposes alternative | E
204. Sample distribution versus estimator distribution | 0807_1209 P103 | Peter asks; assistant distinguishes | p
205. Pre-clipping figure-caption correction | 0807_1209 P103–104 | Assistant; Peter approves | E
206. Premature headline wording | 0807_1209 P102 | Peter; assistant revises | E
207. Swath asymmetry as a principal L2 result | 0807_1209 P100 | Peter sets priority; assistant develops L2 rationale | i
208. Regional wind versus global-gap distinction | 0824_1617 P107–108 | Assistant | i
209. Same-sample MAD comparison does not establish buoy shape | 0824_1617 P117 | Assistant critiques | i
210. Pre-clipping MAD robustness | 0824_1617 P118 | Assistant self-corrects | i
211. Scaled-MAD definition | 0824_1617 P117/P120 | Assistant | p
212. Bias-sign algebra | 0824_1617 P118 | Peter asks; assistant distinguishes | i
213. Correlated-error literature | 0824_1617 P118–120 | Peter requests search; assistant supplies references | p
214. Monte Carlo inputs checked | 0824_1617 P124 | Peter; assistant verifies | p
215. Figure-caption trimming | 0824_1617 P125 | Peter; assistant edits | E
216. Section 7.1 rewriting and grammar | 0824_1617 P107/P114–115 | Peter requests rewrite; assistant edits | E
217. Gentemann single-author citation correction | 0824_1617 P109 | Peter corrects; assistant repairs | E
218. Support gap for S3 | 0825_2303 P153; 0829_1230 local P21 | Assistant retrospectively identifies; no change established | NA
219. Incorrect daytime MAD denominator | 0829_1230 P130 | Assistant corrects Peter’s calculation | i
220. Orbit-cluster bootstrap for ratios | 0829_1230 P130 | Peter requests test; assistant designs and identifies IID understatement | i
221. Aerosol explanation for MODIS hotspots | 0829_1230 P130 | Assistant; provisional | i
222. Gaussian core of pair differences is not buoy-error shape | 0829_1230 P130 | Peter requests clipping; assistant distinguishes target | i
223. Signed and absolute AMSR-E–buoy/MODIS–buoy cloud patterns | 0829_1230 P131 | Peter; assistant identifies patterns | i
224. Pair distributions converge | 0829_1230 P133 | Peter requests histograms; assistant discovers | i
225. Buoy-only variance cancels | 0829_1230 P135 | Peter; assistant derives | p
226. Compact seasonal figure | 0829_1230 P136–144/P154–155 | Peter; assistant implements | E
227. Reject zigzag pair interpretation | 0829_1230 P140–142 | Peter; assistant frames | p
228. Mean versus third-quartile correction | 0829_1230 P157 | Peter; assistant audits | p
229. Residual terms contributing to a floor | 0829_1230 P157 | Peter asks; assistant combines | i
230. R² does not prove linearity | 0829_1230 P158 | Peter raises convexity; assistant withdraws claim | p
231. Circularity of corrected-point argument | 0829_1230 P161 | Assistant | i
232. Local versus global slope correction | 0829_1230 P162 | Peter requests local analysis; assistant identifies overcorrection | i
233. Shared-gradient hypothesis | 0829_1230 P165 | Assistant; untested | i
234. Natural-neighbour consistency and computational cost | 0829_1230 P168 | Peter asks; assistant benchmarks | i
235. Gradient-split prediction | 0829_1230 P169–171; 0908_1015 P173/P180 | Assistant; proposed bounds not established | i
236. Natural AMSR-E/native MODIS 9×9 reconstruction | 0829_1230 P172/local P46–48; 0909_0249 P196/P198/P218 | Peter; assistant implements and validates | p
237. Separate coarse geolocation seed, later superseded | 0829_1230 P172/local P46; 0909_0249 P193–196 | Assistant initially proposes; Peter replaces | i
238. Dateline correction | 0829_1230 local P48; 0908_1015 P180 | Peter remarks; assistant discovers and tests | i
239. Single precision and metadata | 0829_1230 local P47–48 | Assistant tests; Peter chooses | p
240. Section 6.8 and CDF cuts | 0829_1230 P160–161 | Peter requests shortening; assistant proposes cuts | E
241. Distance columns | 0908_1015 P184 | Peter; assistant implements | p
242. Wind-field provenance | 0829_1230 P171; 0908_1015 P180 | Assistant checks; original proposer NA | p
243. Finite-value criterion and quality caveat | 0829_1230 local P46; 0909_0249 P187 | Peter specifies criterion; assistant identifies limitation | i
244. Natural-neighbour coverage change | 0908_1015 P181; 0909_0249 P187–188; 0912_0738 P202 | Assistant identifies masks; Peter develops mechanism | i
245. Within-cell standard deviation and pixel count | 0909_0249 P192/P194/P196 | Peter; assistant characterises and implements | p
246. Two-corner orientation is insufficient | 0909_0249 P192/P194/P196 | Peter requests geometry; assistant identifies insufficiency | i
247. Physical-angle correction | 0909_0249 P218 | Assistant | i
248. Additional 2010 natural/nearest comparison | 0909_0249 P219 | Assistant | i
249. Per-year versus pooled analysis | 0912_0738 P201; 0926_0841 P225/P227 | Assistant distinguishes; Peter selects | i
250. 2002 validation | 0912_0738 P201 | Peter | p
251. Value changes versus sampling changes | 0912_0738 P201/P211 | Assistant decomposes and corrects | i
252. Across-track loss denominator correction | 0912_0738 P202 | Assistant self-corrects | i
253. Retained-value longitude check | 0912_0738 P202–203 | Assistant checks; Peter requests impact assessment | i
254. Stage-2 proximity selection for 1 km matches | 0912_0738 P203 | Peter requests histogram; assistant identifies selection | i
255. SST_In is noisier despite closer proximity | 0912_0738 P202–203 | Peter separates comparison; assistant identifies confounding | i
256. Raw versus wind-qualified availability | 0912_0738 P203 | Assistant corrects | i
257. Six-configuration comparison | 0912_0738 P205 | Peter | p
258. Two-MODIS covariance allocation | 0912_0738 P205 | Peter proposes triplet; assistant interprets | i
259. Common sample sizes and clipping conventions | 0912_0738 P206 | Peter asks about counts; assistant develops variants | i
260. Paired bootstrap | 0912_0738 P206 | Peter requests intervals; assistant chooses paired method | i
261. Noise/representativeness model for an interior optimum | 0912_0738 P206 | Peter asks; assistant proposes model | i
262. Five-scale test proposal | 0912_0738 P206 | Assistant; not run | i
263. Centring confound | 0912_0738 P206 | Assistant | i
264. Clean-regime estimand differs from global headline | 0912_0738 P206/P208 | Peter asks about headline; assistant distinguishes | i
265. Independent AMSR-E error remains allocated to AMSR-E | 0912_0738 P208 | Peter asks about leakage; assistant corrects | i
266. Δc plus half-Δs² diagnostic and wind-control caveat | 0912_0738 P208–209; 1001_1658 P299/P306 | Assistant designs; Peter approves | i
267. Direct-covariance check fails | 0912_0738 P209 | Assistant tests | i
268. Opposite latitude dependences | 0912_0738 P209 | Assistant discovers | i
269. Buoy latitude dependence as representativeness | 0912_0738 P209 | Assistant; provisional | i
270. Global headline plus clean-regime bounds proposal | 0912_0738 P210 | Assistant; not adopted | i
271. Cloud bin reproduces headline | 0912_0738 P211 | Assistant discovers | i
272. Pairwise identity still holds with covariance | 0912_0738 P205/P207; P211/P214; 0927_1138 P275 | Assistant corrects after Peter’s arithmetic question | i
273. Sums of squares and bias-product terms | 0912_0738 P214; 1006_1330 P331–332 | Peter requests derivation and mean clarification; assistant adds caveat | i
274. Ten-year, per-year validation | 0926_0841 P225–226 completion | Peter; assistant confirms | p
275. Step change in coverage gain | 0926_0841 P226 completion | Assistant; interannual cause unresolved | i
276. Pooled manuscript clipping | 0926_0841 P227 | Peter | p
277. Independent MATLAB validation of published results | 0926_0841 P227 completion | Assistant adds validation | i
278. Pooled value-versus-sampling decomposition | 0926_0841 P227 completion | Assistant | i
279. Pooled/per-year population difference | 0926_0841 P227 completion | Assistant explains | i
280. Zero standard deviation does not establish identity | 0926_1723 P229 | Assistant identifies wording weakness | i
281. Higher SST does not imply higher error | 0926_1723 P230 | Peter asks; assistant corrects | p
282. Targeted SST/wind column refresh | 0926_1723 P233–234 | Peter requests targeted update; assistant identifies columns | p
283. Archive correction and copied tests | 0926_1723 P234/P239–240 | Peter requires; assistant implements procedure | p
284. Downstream polar-branch effects | 0926_1723 P237–238/local P12 | Peter asks; assistant measures and corrects | i
285. Corner-edge artifact and unverified padding explanation | 0926_1723 P237/P243 | Assistant discovers and revises explanation | i
286. Spherical nearest-neighbour longitude treatment | 0926_1723 P239 | Peter requests adjustment; assistant derives | i
287. Beyond-grid continuity | 0926_1723 P242 | Peter | p
288. Retain NaN SST entries | 0926_1723 P243 | Peter predicts problem; assistant retains | p
289. Random-orbit survey of defect extent | 0926_1723 P240 completion | Peter requests 100 random orbits; assistant develops diagnostics and finds results | i
290. Apparent distant geolocation errors are empty-edge cases | 0926_1723 P240 event/P243 | Assistant corrects; Peter inspects | i
291. Production global-shift defect | 0926_1723 P244 | Assistant discovers different affected function | i
292. Longitude correction before regridding | 0926_1723 P247 | Peter | p
293. Orbit 000884 contains a MODIS gap rather than a wrong pair | 0926_1723 P248 background | Assistant corrects; Peter confirms | i
294. Swath-outline plot | 0926_1723 P249 | Peter | p
295. Longitude fix can alter existing values, not only coverage | 0926_1723 P244 background/P252 | Assistant identifies exception; cause unverified | i
296. Longitude-fix generation and full-rebuild check | 0926_1801 NA—September 30 summary; 0930_1710 P293 | Detailed proposer NA; companion record absent | NA
297. Screening removes fronts and changes estimand | 0927_1138 P261 | Peter proposes screen; assistant identifies risk | i
298. Normalise pixel counts by across-track capacity | 0927_1138 P261/P265 | Assistant proposes normalisation; Peter requests maximum-count measurement | i
299. Maximum pixel counts occur in multiples of eleven | 0927_1138 P265 event/P283 | Peter requests profile; assistant finds pattern and code explanation | i
300. Require at least two central pixels for standard deviation | 0927_1138 P265 event | Assistant | p
301. Valid convolved value can have an empty central cell | 0927_1138 P265 event | Assistant discovers | i
302. Clear, high-spread conditions may be geophysical | 0927_1138 P265 event/P267 | Assistant initially proposes; Peter develops | i
303. Central-cell versus block clear fraction | 0927_1138 P267 | Peter requests plot; assistant identifies contrast | i
304. Central-lattice scan confounding | 0927_1138 P267 | Assistant discovers | i
305. Two-regime cloud/geophysical interpretation near 0.2 | 0927_1138 P267–268 | Peter hypothesises; assistant finds U-shape and limitations | i
306. Sign-asymmetry, day/night and geographic tests | 0927_1138 P267 | Peter asks; assistant designs | i
307. Stage-2 restriction and equal-retention comparison | 0927_1138 P267 | Peter proposes discriminator; assistant compares | i
308. Cold mean shift exceeds asymmetry | 0927_1138 P268 | Assistant discovers in authorised analysis | i
309. Clear-sky warm bias | 0927_1138 P268 | Assistant discovers; unexplained | i
310. Zero count iff NaN check for 2002 | 0927_1138 P268 | Assistant verifies | p
311. All-valid neighbourhood still permits low-coverage cold cases | 0927_1138 P268 | Assistant discovers | i
312. Within-cell budget separates real structure from scale noise | 0927_1138 P268 | Peter requests budget; assistant corrects terms | i
313. Best-bin bound and covariance/minimum-selection caveats | 0927_1138 P270 | Peter proposes bound; assistant identifies limits | i
314. Subcell material in body versus appendix | 0927_1138 P270 | Peter; assistant outlines | E
315. Low-coverage MODIS versus clear high-spread buoy allocation | 0927_1138 P269 event | Peter requests decomposition; assistant tests | p
316. Clear MODIS estimate below stated floor | 0927_1138 P269 event | Assistant discovers; fixed-corner uncertainty pending | i
317. Stronger nighttime low-coverage cold effect | 0927_1138 P267 proposal/P269 event | Assistant proposes; Peter approves; assistant tests | i
318. High AMSR-E estimate at low within-cell standard deviation | 0927_1138 P269 event | Assistant discovers; unexplained | i
319. Four objectives | 0927_1138 P271 | Peter | E
320. Geographic 1 km clean-regime analysis | 0927_1138 P272 | Peter | p
321. Equal-transfer identity is not proof of a physical mechanism | 0927_1138 P272/P276–277 | Assistant overclaims; Peter questions; assistant corrects | i
322. Cross-scale constraints require outside information | 0927_1138 P276–277 | Peter asks about constraint; assistant derives and corrects | i
323. Allocation involving mismatch–error covariance | 0927_1138 P278 | Peter raises covariance; assistant derives | p
324. Atmospheric covariance approximately constant across scales | 0927_1138 P278; 1001_1658 P316 | Peter proposes mechanism/search; assistant offers tentative support; unverified | i
325. Four-source identifiability limitations | 0927_1138 P278/P280 | Peter proposes additional observations; assistant distinguishes constraints | i
326. True SST versus retrieval definitions | 0927_1138 P278–280 | Peter asks for clarity; assistant defines | p
327. Stepwise common-reference derivation retaining covariance | 0927_1138 P287–289; 1001_1658 P300; 1006_1330 P333 | Peter specifies steps and delays zero assumptions; assistant derives | p
328. Descriptive figure names and rendered references | 0927_1138 P263–264; 1006_2146 P359 | Peter identifies and requests changes | E
329. Floor/ceiling claim and live Gentemann wording | 0927_1138 P262 | Peter asks; assistant identifies commented-text gap | i
330. Regridded MODIS smoothing lowers MODIS–buoy spread | 0927_1138 P283 | Peter proposes mechanism; assistant checks code | p
331. Possible cloud-edge buffer | 0927_1138 P283 | Assistant; unverified | i
332. Effective-resolution estimate | 0927_1138 P283 | Peter asks; assistant estimates under assumptions | p
333. Structure-function/NaN test proposal | 0927_1138 P283 | Assistant; not run | i
334. Within-cell standard deviation/count derived from smoothed MODIS | 0927_1138 P283 | Assistant finds in code | i
335. Move effective-resolution work to product paper | 0927_1138 P284/P286 | Peter sets scope | E
336. Variance/standard-deviation labelling and changing MODIS–buoy variance | 1001_1658 P299 | Assistant identifies and rewrites | i
337. Within-patch distribution need not be Gaussian; pooled tails differ | 1001_1658 P301 | Peter asks; assistant reasons without new data | i
338. Demeaning does not imply symmetry; clipping can remove real mismatch | 1001_1658 P301–302 | Peter asks; assistant derives consequences | i
339. Control experiment and approximately 78% third-moment result | 1001_1658 P303 | Peter specifies test; assistant discovers control result | i
340. Rank-two third-moment/coskewness closure | 1001_1658 P303–304/P308 | Assistant derives and checks | i
341. Buoy–MODIS skew increases at finer scale | 1001_1658 P304 | Peter requests pair comparison; assistant identifies trend | i
342. Demeaning invariance and small day/night effect | 1001_1658 P305–306 | Peter requests; assistant tests | p
343. Separate day/night skewness figures | 1001_1658 P307 | Peter specifies; assistant computes | p
344. Clear-regime AMSR-E warm tail | 1001_1658 P306 event/P309 | Assistant discovers; cause unknown | i
345. Clear-regime daytime buoy–MODIS warm tail | 1001_1658 P306 event/P309–310 | Assistant discovers; Peter requests figures and uncertainty | i
346. Approximately 0.11 clear-regime mean shift and region/season confounding | 1001_1658 P309 | Assistant discovers and qualifies | i
347. Year-based uncertainty usually, not always, exceeds IID uncertainty | 1001_1658 P310 event/P311 midturn | Peter requests bootstrap; assistant checks years; Peter requests bars | i
348. Corrected mask probably used in production, but not verified | 1001_1658 P311 | Assistant challenges provenance from code | i
349. Restricted mask-comparison test | 1001_1658 P311–312 | Assistant proposes; Peter limits scope | i
350. Native 9×9 block is not a geographic square because of bow-tie geometry | 1001_1658 P312 | Peter | p
351. Regridded-mask versus distance-based alternatives | 1001_1658 P312 | Assistant; neither selected | i
352. Raw covariance is dominated by SST variation and fails as an error bound | 1001_1658 P313 | Peter requests calculation; assistant identifies failure | i
353. Cross-scale covariance bounds include zero and have clipping limitations | 1001_1658 P314 | Assistant interprets | i
354. Skewness does not establish cross-scale covariance | 1001_1658 P313 | Peter motivates analysis; assistant corrects inference | i
355. Positive skew concerns the tail, not necessarily most observations | 1001_1658 P317 | Peter asks; assistant clarifies | p
356. Daytime-tail mechanisms and proposed tests | 1001_1658 P317–318 | Peter asks; assistant proposes; tests not run | i
357. Bit-5 cold-only interpretation corrected | 1001_1658 P317–318 | Assistant self-corrects | i
358. R2019 error increases with SST | 1001_1658 P318 | Peter; supporting citation NA | p
359. Heteroscedastic weighting and tail/mean independence | 1001_1658 P318 | Assistant develops; untested | i
360. Explicit covariance notation | 1005_0806 P320 | Peter; assistant edits | E
361. Explicit variance-of-mismatch notation while retaining σ | 1005_2123 P323–324 | Peter; assistant edits and explains | E
362. Centre-versus-3×3-ring identity | 1005_2123 P325–326 | Peter specifies quantity; assistant derives; reply only | p
363. Structure-function expression for 3×3 variance | 1005_2123 P325 | Assistant derives; reply only | i
364. Shared-pixel noise factor 8/9 | 1005_2123 P325 | Assistant derives conditionally; no data test | i
365. Linear gradient cancellation and curvature contribution | 1005_2123 P326 | Assistant derives; reply only | i
366. Signed mismatch versus absolute mismatch and variance | 1005_2123 P328–329 | Peter asks; assistant clarifies and qualifies | p
367. Smoothing and absolute mismatch under conditional variance | 1005_2123 P329 | Peter proposes intuition; assistant derives; general claim untested | i
368. Mean-square normalisation by 1/N | 1006_1330 P331–332 | Peter asks about mean; assistant corrects normalisation | i
369. Proposed low-range covariance ceiling near 0.013 | 1006_2146 P336 | Assistant; not tested | i
370. Proposed variance-versus-squared-range refit | 1006_2146 P336 | Assistant; not run | i
371. Colocated toy calculation with specified uncertainties | 1006_2146 P340 | Peter specifies fully; assistant computes | p
372. Additional 100-realisation fragility test | 1006_2146 P340 | Assistant adds | i
373. One-pair versus two-pair information | 1006_2146 P341–342 | Peter identifies issue; assistant qualifies and derives | p
374. Put covariance equations in methods rather than appendix | 1006_2146 P343–344 | Peter requests; assistant places | E
375. Caret notation for estimators | 1006_2146 P344 | Assistant | E
376. Partial-season claim found false | 1006_2146 P357 | Peter asks about bias; assistant discovers | i
377. Trim months rather than weight years | 1006_2146 P358 | Assistant identifies limitation | i
378. Lighter tails after natural-neighbour update | 1006_2146 P356 event/P358; 1009_2020 P373 | Assistant discovers; later validates on v2 | i
379. Tight clipping produces runaway or erratic buoy estimates | 1006_2146 P358; 1009_2020 P373 | Assistant discovers and corrects | i
380. Remaining low-wind daytime cases are early morning | 1006_2146 P360 | Peter asks; assistant traces | i
381. Twelve cloud-analysis variants fail to reproduce earlier result | 1006_2146 P358/P360 | Assistant discovers; Peter requests cause; assistant tests | i
382. Tenth cloud bin represents nine invalid cells | 1006_2146 P358/P362 | Assistant discovers | i
383. Blank maps for negative inferred variance | 1006_2146 P358 | Assistant chooses; prior zero treatment not verified | p
384. Minimum ten observations for Hovmöller cells | 1006_2146 P358 | Assistant chooses; earlier convention unknown | p
385. Sparse-bin count mismatch corrected | 1006_2146 P360/P365 | Assistant discovers; Peter requests trace; assistant fixes | i
386. Reproduce cloud analysis with original code | 1006_2146 P363–364; 1009_2020 P373 | Assistant proposes strategy; Peter supplies code | i
387. Minimum-200 sampling rationale differs from cited 500 threshold | 1006_2146 P369–370 | Peter asks about impact/citation; assistant quantifies and corrects | i
388. Near-land explanation for coastal improvement | 1006_2146 P369 | Assistant; untested | i
389. Tsamalis threshold/latitude confounding | 1009_2020 P373 | Peter asks why; assistant inspects and explains | i
390. Bias removal has small global but larger daytime/JJA effects | 1009_2020 P373 | Peter requests completion; assistant measures; claimed text insertion unconfirmed | i
391. Raw AMSR-E–buoy southern daytime contrast | 1009_2020 P373 | Peter requests pair figure; assistant distinguishes inversion from cause | i
392. Remove unsupported warming claims | 1009_2020 P373 | Assistant finds contradiction and revises | i
393. Buoy cloud-range claim corrected from 0.16 to 0.24–0.28 | 1009_2020 P373 | Assistant discovers | i
394. Region 5 MODIS seasonality is absent rather than reversed | 1009_2020 P373 | Assistant discovers and revises | i
395. Pooled clipping flattens cloud dependence | 1009_2020 P374 | Peter requests comparison; assistant measures and interprets | i
396. Per-bin MAD shape diagnostic and pairwise benchmarks | 1009_2020 P375 event | Peter requests diagnostic; assistant supplies benchmarks and interpretation | i
397. Separate bounds/representativeness subsection | 1009_2020 P374–375 | Assistant proposes; Peter approves | E
398. Redundancy cuts marked but retained for review | 1009_2020 P375/P385 | Peter requests review; assistant marks cuts; Peter retains | E
399. Instrument-specific bias is not identified by centred pair differences | 1009_2020 P376 | Peter requests plots; assistant identifies limitation and substitute | i
400. Full two-way debiasing versus constant subtraction | 1009_2020 P378 | Peter requests debiasing; assistant defines and tests valid operation | i
401. Retract precise 0.16/73% noise allocation because of mismatch contamination | 1009_2020 P379/P381 | Assistant self-corrects; 0.14 versus earlier 0.099 remains unresolved | i
402. Regional near-nadir MODIS–buoy trend differs from block uncertainty | 1009_2020 P380 event | Peter specifies plots; assistant finds; water-vapour explanation untested | i
403. Cell-41 proxy and complete-block control | 1009_2020 P380 event | Peter requests cell comparison; assistant adds proxy caveat | i
404. Clear-bin check already done; replace proposal with complete 1 km-block test | 1009_2020 P382–383 | Assistant corrects own proposal | i
405. U-shape persists in complete blocks while scale gap nearly disappears | 1009_2020 P383 event | Assistant tests and discovers; cloud attribution remains inference | i
406. Region 6 flat 1 km curve versus averaged curves | 1009_2020 P384 event | Peter requests 1 km comparison; assistant finds; unexplained | i
407. Appendix comparison of three MODIS scales on common axes | 1009_2020 P382–385 | Peter specifies appendix/scales/axes; assistant builds | p
408. “Not averaged out” must distinguish curve shape from uncertainty magnitude | 1009_2020 P385 | Assistant flags; approved wording not shown corrected | i
409. “MODIS-resolution” incorrectly labels the 10 km L2eqa grid | 1012_1518 P396 | Assistant discovers during Peter’s naming pass | i
410. Footprint angles come from one near-equatorial orbit and are reused across orbits | 1012_1518 P414–415 | Peter asks about orientation; assistant discovers implementation and adds description | i
411. Possible high-latitude footprint misrotation contribution to AMSR-E uncertainty | 1012_1518 P414 | Assistant proposes; Peter declines measurement; untested | i
412. Consistent acronym expansion, including reset after abstract | 1012_1518 P415 | Peter requests comprehensive pass; assistant implements | E
413. Interpolation comparison initially predates longitude correction | 1012_1518 P416–417 | Assistant discovers provenance mismatch, proposes rerun; Peter authorises | i
414. Corrected-data rerun revises maximum annual MODIS change to 0.002 °C | 1012_1518 P417 and completion | Assistant discovers exception in authorised rerun | i
415. Gentemann 125×101-window/CF0.5 attribution is unsupported by the checked paper | 1012_1518 P417–419 | Assistant discovers during source check; Peter requests follow-up and correction | i
416. Own all-valid-cell screen shares incomplete within-cell coverage limitation | 1012_1518 P419; related earlier finding at 0927_1138 P268 | Assistant adds explicit comparative qualification; actual minimum-count implementation not established here | i
417. Positive satellite-error correlation described as likely in abstract | 1012_1518 P421 | Peter specifies wording; completed edit not shown | p

BATCH DONE