# A Gap in Our Understanding? Reconsidering the Evidence for Partisan Knowledge Gaps

**Carrie Roush and Gaurav Sood**

How big are the gaps between what Democrats and Republicans know about politics? We assemble 162,369 responses to 187 knowledge items on 48 surveys. The average signed partisan gap is 6.5 percentage points, and about 30% of gaps run in the direction opposite to the one expected. Most question features do not predict gap size. Questions with vague response options have larger estimated absolute gaps, though the estimate is imprecise. Where gaps exist, they look more like motivated responding than real differences in factual knowledge.

Related: [know_pgap_format](https://github.com/finite-sample/know_pgap_format) (how survey instruments and scoring change the gap) and [know_pgap_cues](https://github.com/finite-sample/know_pgap_cues) (partisan cues and evaluations of the same economic figures).

## Manuscript

* [manuscript](ms/)

### Table 1

From the repository root, run `Rscript --vanilla scripts/04_density_plot_and_table.R` to rebuild the paper's exhibits from the archived item estimates. Run `Rscript --vanilla tests/table_1.R` to check the survey assignments, both outcomes, and the printed results. Run `Rscript --vanilla tests/anes.R` to check the ANES recodes against the survey files and `Rscript --vanilla scripts/inflation_check.R` for the annual CPI comparison. The exhibit script uses dplyr, readr, ggplot2, xtable, stargazer, and clubSandwich. The tests also use haven and sandwich. To rebuild the paper, run `latexmk -pdf partisan_gap_gs.tex` in `ms/`.

Figure 1 uses the signed gap. A negative value means that the party expected to answer more accurately did worse. Table 1 uses the absolute difference between the parties' correct-answer rates. The regression gives each item equal weight and includes study indicators. It uses survey-clustered CR2 standard errors and two-sided Satterthwaite tests. Degrees of freedom vary by coefficient because the surveys contribute unevenly to each comparison.

The [sensitivity estimates](tabs/table_1_sensitivity.csv) give the coefficient and standard error for “Response open to interpretation” in percentage points. The `_topic` models also control for question topic. Clustering by collection allows for shared question selection or coding across surveys. There are only four collections, so treat that comparison cautiously.

### Workflow

1. [Item wise results from Jerit and Barabas](scripts/01_j_and_j.R)
	* Input  = [jnj](data/jerit_barabas/JeritBarabas_JOP_Data/PB1.dta)
	* Output = [jnj results](tabs/jnj.csv)

2. [Item wise results from ANES](scripts/02_anes.R)
	* Inputs = [anes data](data/anes/)
	* Output = [anes results](tabs/anes_results.csv)

3. [Item wise results from Prior et al. and Bullock et al.](scripts/03_prior_and_bullock.R)
	* Inputs
		* [bullock et al. cces](data/bullock_et_al_2015/CCES2008/CCES2008PublicReplicationDataset.dta)
		* [bullock et al. mturk](data/bullock_et_al_2015/MTurk12/MTURK2012PublicReplicationDataset.dta)
		* [prior et al.](data/prior_et_al_2015/psk_wide_recode_pid_by_CR.dta)
	* Output = 
		* [bullock and prior results](tabs/bullock_prior_results.csv)

4. [Filter, Combine, and Plot](scripts/04_density_plot_and_table.R)
	* Inputs = 
		1. Study wise files: [jnj results](tabs/jnj.csv), [anes results](tabs/anes_results.csv), [bullock and prior results](tabs/bullock_prior_results.csv)
		2. Filter anes items to relevant set using [ANES filter](data/roush_sood/anes_filter_list.csv)
		3. Join to [item meta data file](data/roush_sood/item_metadata.csv). [Codebook](data/roush_sood/coding_question_features.txt)
		4. [Item meta data file for partisan retrospection items](data/roush_sood/anes_econ_items_metadata.csv)

	* Outputs = 
		1. [Table 1](tabs/table_1.tex)
		2. [Table SI 1.1](tabs/append_table_1_all_partisan_gap_by_item.tex)
		3. [Table SI 1.2](tabs/append_table_2_misinfo_partisan_gap_by_item.tex)
		4. [Table SI 4.5](tabs/append_table_3_retro_partisan_gap_by_item.tex)
		5. [Figure 1](figs/partisan_gap_density.pdf)
		6. [Figure SI 3.1](figs/abs_value_p_gap.pdf)

5. [Run all scripts from the raw data](scripts/05_run_all.R) with `Rscript --vanilla scripts/05_run_all.R` from the repository root.

## Cite

Roush, Carrie and Gaurav Sood. 2023. "A Gap in Our Understanding? Reconsidering the Evidence for Partisan Knowledge Gaps." *Quarterly Journal of Political Science*.

### Authors

Carrie Roush and Gaurav Sood

<!-- adjacent:start -->

## 🔗 Adjacent Repositories

- [finite-sample/know_hidden](https://github.com/finite-sample/know_hidden) — Mis-measuring Political Knowledge? Do People Know More—or Even Less—about Politics than Commonly Thought?
- [finite-sample/know_pgap_format](https://github.com/finite-sample/know_pgap_format) — How do \(biased\) guessing encouraging features and guessing agnostic coding techniques affect the partisan gap?
- [finite-sample/know_pgap_cues](https://github.com/finite-sample/know_pgap_cues) — Partisan cues and evaluations of the same economic information \(Roush and Sood\)
- [finite-sample/know_casablanca](https://github.com/finite-sample/know_casablanca) — The Waters of Casablanca: On Political Misinformation \(Luskin and Sood\). Data, code, and manuscript.
- [finite-sample/know_gains](https://github.com/finite-sample/know_gains) — Measuring Learning in Informative Processes \(Luskin, Helfer, Sood\)

_Powered by [Adjacent](https://github.com/gojiplus/adjacent)_

<!-- adjacent:end -->
