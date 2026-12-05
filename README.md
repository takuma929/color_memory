# Basic color categories structure color memory around their focal colors

Data and MATLAB code to reproduce the figures of

> Morimoto, T., Maruyama, H., Sugiyama, T., & Uchikawa, K.
> *Basic color categories structure color memory around their focal colors.*
> Manuscript in preparation.

Observers remembered a color of the OSA Uniform Color Scales and recovered
it after a delay in one of three tasks:

| Experiment | Task | Observers |
| --- | --- | --- |
| 1 | Cascade selection: sorting all 424 OSA chips in four stages down to one | O1–O9 |
| 2 | Memory matching: adjusting a color on a CRT | O5, O7, O10 |
| 3 | Recognition of three colors: accepting or rejecting each of 406 CRT colors | O5, O10 |

Every observer also named every color with one of the 11 basic color terms.
The analyses compare the remembered colors with each observer's own color
categories, and with a null model in which memory is as uncertain as
observed but has no preferred direction.

The experiments were run at the Tokyo Institute of Technology between 1992
and 1994 (Maruyama, 1992; Sugiyama, 1994; master's theses supervised by
K. Uchikawa). The data were transcribed from the original laboratory files
and data sheets in 2026.

## Requirements

- MATLAB R2023a or newer (tested with R2025b)
- Statistics and Machine Learning Toolbox

No installation is needed. Every helper function is in [`utils/`](utils/).

## Reproducing the figures

```
git clone https://github.com/takuma929/color_memory.git
```

In MATLAB, make the repository the current folder and run

```matlab
run_all
```

This takes about two minutes. Each script can also be run on its own. A
script reads the tables in [`data/`](data/), writes its figure with all of
its panels to `figs/` (PNG and PDF, at print size) and prints the statistics
reported in the paper to the Command Window. The null-model simulations are
recomputed on every run with fixed random seeds, so the output is the same
each time.

| Script | Figure | Content |
| --- | --- | --- |
| `fig1_hypotheses.m` | 1 | Three accounts of memory for a color, and the bowl-and-ball model |
| `fig2_stimuli_procedure.m` | 2 | The 424 OSA chips, the chip holder and the cascade procedure |
| `fig3_color_naming.m` | 3 | Categorical color naming: majority map, focal chips, agreement |
| `fig4_cascade_examples.m` | 4 | Five example trials of Experiment 1a |
| `fig5_cascade_summary.m` | 5 | Experiment 1 by stage: number of retained chips, distance, category purity, share of the test chip's category, shift toward the focal color, chroma |
| `fig6_category_effects.m` | 6 | Colors at a category boundary: purity and agreement between sessions |
| `fig7_controls.m` | 7 | Control conditions: counting aloud, and selection from the observer's own color name |
| `fig8_matching_maps.m` | 8 | Experiment 2: procedure and maps of the shift of the matches |
| `fig9_matching_summary.m` | 9 | Experiment 2: distance, category, focal shift, lightness, chroma and purity of the matches |
| `fig10_multi_memory.m` | 10 | Experiment 3: procedure, example trials and accepted colors by condition |

## Repository layout

```
run_all.m              runs every figure script
fig1_*.m ... fig10_*.m one script per figure
utils/                 data loading, analysis and drawing functions
data/                  the data, as CSV tables
figs/                  the figures (created by the scripts)
```

The analysis is in four functions of `utils/`:

| Function | Purpose |
| --- | --- |
| `category_map.m`, `crt_category_map.m` | An observer's category for each chip or CRT color: the name given consistently across the naming sessions |
| `cascade_metrics.m` | Measures of the retained chips at each stage of a cascade trial, and the same measures under the null model (chips retained with the observer's own probability as a function of distance from the test chip, in the same number) |
| `matching_metrics.m` | Measures of the memory matches, and the same measures under the null model (a color at the observed distance in a random direction) |
| `osa_distance.m` | Color difference in the OSA space, sqrt(2 ΔL² + Δj² + Δg²) |

The other functions load the tables (`load_*.m`) and draw the figures.

## Data

Observers carry the labels of the paper, O1 to O10. Colors are given in the
OSA coordinates lightness *L*, yellowness *j* and greenness *g*. Categories
are `red`, `green`, `yellow`, `blue`, `brown`, `purple`, `pink`, `orange`,
`white`, `black` and `gray`.

### `data/osa_chips.csv`

The 424 chips of the OSA Uniform Color Scales, one row per chip.

| Column | Content |
| --- | --- |
| `chip` | Chip number, 1 to 424 |
| `L_nominal`, `j_nominal`, `g_nominal` | Nominal lattice coordinates (integers) |
| `L`, `j`, `g` | Measured coordinates |
| `Y`, `x`, `y`, `X`, `Z` | Luminance factor, chromaticity and tristimulus values under D65 |
| `R`, `G`, `B` | sRGB rendering (0–255), used only to draw the chips |

### `data/cascade/` (Experiment 1)

`selections.csv` has one row per chip retained in a trial.

| Column | Content |
| --- | --- |
| `dataset` | Condition (table below) |
| `observer` | O1 to O9 |
| `session` | 1 or 2 |
| `test_chip` | Chip to be remembered |
| `chip` | Retained chip |
| `stage` | Last stage (1 to 4) at which the chip was retained |
| `final` | 1 for the chip chosen at the end (at stage 3 in some trials) |
| `date`, `sheet` | Date of the session and page of the original data sheets (`maruyama_*` only) |

| `dataset` | Condition | Test chips | Sessions | Observers |
| --- | --- | --- | --- | --- |
| `maruyama_memory` | Experiment 1a | 20 | 2 | O1–O4 |
| `sugiyama` | Experiment 1b | 108 | 1 | O5–O7 |
| `maruyama_nocount` | Control: no task | 10 | 2 | O8, O9 |
| `maruyama_counting` | Control: counting aloud | 10 | 2 | O8, O9 |
| `maruyama_naming` | Control: selection from the observer's own color name | 20 | 2 | O3, O4 |

`color_naming.csv` gives the category of each of the 424 chips for each
observer and naming session (`dataset`, `observer`, `session`, `chip`,
`category`). `focal_colors.csv` gives the focal chip of each category
(`dataset`, `observer`, `session`, `category`, `chip`). In both files
`dataset` is `maruyama` or `sugiyama`, after the source of the data.

### `data/matching/` (Experiment 2)

| File | Content |
| --- | --- |
| `crt_stimuli.csv` | The 1355 CRT colors: `id`, `L`, `j`, `g`, chromaticity `x`, `y`, luminance factor `Y`, and an sRGB rendering `R`, `G`, `B` |
| `matching.csv` | One row per match: `observer`, `test_set` (1: the first 100 test colors; 2: the 103 added later), `session` (date, m:d:yy), `trial`, the test color (`test_id`, `test_L`, `test_j`, `test_g`) and the matched color (`match_id`, `match_L`, `match_j`, `match_g`) |
| `color_naming.csv` | Category of each of the 1355 colors for each observer and naming session |
| `focal_colors.csv` | Focal color of each category for each observer |

### `data/multi/` (Experiment 3)

| File | Content |
| --- | --- |
| `selections.csv` | One row per accepted color: `observer`, `mode` (`multi`: three test colors; `single`: one), `session`, `file`, `trial`, `n_test`, the test colors (`test_id1` to `test_id3`) and the accepted color (`selected_id`, `L`, `j`, `g`). A trial without an accepted color has one row with an empty `selected_id` |
| `test_colors.csv` | The 32 test colors of each observer, with their `category` and `class` (`focal` or `edge`) |

Color ids refer to `data/matching/crt_stimuli.csv`.

## Citation

Please cite the paper (details will be added on publication) and this
repository ([`CITATION.cff`](CITATION.cff)).

## License

[MIT](LICENSE)
