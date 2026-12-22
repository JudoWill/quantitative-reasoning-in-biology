# Module 11 lab prompts

Companion to the [Module 11 lab](Module11_lab.ipynb). The load cells in the lab notebook are already filled. Use Colab’s cell-level AI for Q1–Q2B only. Do **not** recompute the gene-wise t-tests or FDR from the walkthrough—the saved `results` table is the input.

You write your own prompts. Below is the point of each step so you know what “done” looks like.

The AI writes code; it does not write your conclusions. After Q1, Q2A, and Q2B, replace the placeholder in the conclusion cell with 2–3 sentences of your own that point to something specific in your figure or table. A step is not done until its conclusion is written.

---

## Load (already in the notebook)

**Point:** Confirm you have `samples`, `log2`, and `results`, with n per group and a non-empty significant gene count.

---

## Q1. Volcano plot

**Point:** Visualize genome-wide effect size (log2 fold change) against statistical confidence (`-log10` FDR), and see how many genes clear FDR &lt; 0.05.

**Then write:** how many genes clear the threshold, and which direction most of them go.

---

## Q2A. Enrichr on the significant list

**Point:** Turn the significant gene list (FDR &lt; 0.05 and |log2FC| &gt; 1) into Hallmark enrichment with `gseapy.enrichr` (`MSigDB_Hallmark_2020`, `outdir=None`) and inspect the top terms.

**Then write:** which terms rank highest, how many significant genes overlap the top term, and whether that fits acute HIV infection.

---

## Q2B. Plot the top |log2FC| genes from one Hallmark term

**Point:** For one significant Enrichr term, take the 10 overlap genes with largest absolute log2FC and show their log2 expression across samples by group—so the pathway hit is tied back to the people in the study.

**Then write:** which term you chose, whether its genes separate infected from uninfected samples, and the number of samples in each group.
