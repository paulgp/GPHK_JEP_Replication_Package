# Data and Code for: Leniency Designs: An Operator's Manual

**Authors:** Paul Goldsmith-Pinkham, Peter Hull, and Michal Kolesár

## Data Availability and Provenance Statements

### Statement about Rights

- [X] I certify that the author(s) of the manuscript have legitimate access to and permission to use the data used in this manuscript.
- [X] I certify that the author(s) of the manuscript have documented permission to redistribute/publish the data contained within this replication package.

### License

This replication package is licensed under a Creative Commons Attribution 4.0 International License. See LICENSE.txt for details.

### Summary of Availability

All data used in this replication package are publicly available or included in the package.

### Details on Each Data Source

#### Data Source 1: Farre-Mensa, Hegde, and Ljungqvist (2020) Journal of Finance Replication Data

**Citation:**
Farre-Mensa, Joan, Deepak Hegde, and Alexander Ljungqvist. 2020. "Replication data for: What Is a Patent Worth? Evidence from the U.S. Patent 'Lottery'." Journal of Finance Supplementary Materials, Wiley Online Library [distributor]. https://doi.org/10.1111/jofi.12867

**Data Files:**
- `jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_MainData_NETSscrambled.dta` (23 MB)
- `jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_DataForTableIA11.dta` (58 MB; included for completeness from the original deposit, not used by the replication code)

**Availability:**
- Publicly available
- DOI: https://doi.org/10.1111/jofi.12867
- URL: https://onlinelibrary.wiley.com/doi/full/10.1111/jofi.12867

**Access Conditions:**
- No registration required
- No fees
- No special agreements needed

**Important Note:**
The NETS (National Establishment Time-Series) variables in the main dataset have been scrambled to comply with data sharing restrictions. This means analyses involving NETS variables can be run but will produce different results than the original Farre-Mensa et al. paper. None of the analyses in this replication package use NETS variables, so the results in this package are unaffected by the scrambling. See DATA.md for more details.

#### Data Source 2: Patent Art Class Groupings

**Citation:**
Created by the authors, based on the USPTO art class groupings used in Farre-Mensa, Hegde, and Ljungqvist (2020).

**Data Files:**
- `artclasses_groups_raw.csv` (7 KB)

**Availability:**
- Included in this replication package
- No access restrictions

## Dataset List

| Data File | Source | Provided | File Size | Observations | Variables | Used by Code |
|-----------|--------|----------|-----------|--------------|-----------|--------------|
| `jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_MainData_NETSscrambled.dta` | Farre-Mensa et al. (2020) | Yes | 23 MB | 34,435 | 194 | Yes |
| `jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_DataForTableIA11.dta` | Farre-Mensa et al. (2020) | Yes | 58 MB | 1,132,220 | 22 | No (included for completeness from the original deposit) |
| `artclasses_groups_raw.csv` | Authors | Yes | 7 KB | 505 | 2 | Yes |

## Computational Requirements

### Software Requirements

- **R** version 4.4.2 or higher
  - Tested on R 4.4.2 (2024-10-31) "Pile of Leaves"
  - Download from: https://www.r-project.org/

- **R packages:**
  - `data.table` (1.16.4)
  - `dplyr` (1.1.4)
  - `readstata13` (0.11.0)
  - `ManyIV` (0.0.2.9000) - Install from GitHub: `devtools::install_github("kolesarm/ManyIV")`
  - `tidyr` (1.3.1)
  - `fixest` (0.12.1)
  - `ggplot2` (3.5.1)

See `requirements.txt` for installation instructions.

### Platform Information

**Tested on:**
- Operating System: macOS (aarch64-apple-darwin20)
- Processor: Apple Silicon (ARM64)

**Compatibility:**
The code should work on other platforms (Windows, Linux) with the same R and package versions. No platform-specific code is used.

### Memory and Runtime Requirements

**Memory:**
- Minimum: 16 GB RAM recommended
- Peak memory usage: Approximately 13.6 GB
- Data size: Approximately 81 MB total

**Runtime:**
- Approximate time to reproduce all tables and figures: **79 minutes (1 hour 19 minutes)**
- Tested on Apple Silicon (M-series) processor
- The script runs multiple instrumental variables regressions with high-dimensional fixed effects, which is computationally intensive
- Runtime may vary depending on processor speed and available memory

**Storage:**
- Minimum disk space: 200 MB (including data, code, and outputs)

## Description of Programs/Code

### Main Replication Script

**File:** `create_final_tables.R`
- **Lines:** 603
- **Purpose:** Main replication script that reproduces all tables and figures in the paper
- **Language:** R
- **Dependencies:** See requirements.txt

**What the script does:**
1. Loads required packages and data
2. Merges patent classification data with main dataset
3. Creates analysis variables and instruments
4. Estimates treatment effects using instrumental variables (IV) methods
5. Generates summary statistics (Table 1)
6. Performs balance checks (Table 2)
7. Estimates treatment effect specifications (Table 3; Appendix Table 1 with additional controls)
8. Creates monotonicity check figures
9. Analyzes complier characteristics (Table 4; Appendix Table 2 with additional controls)
10. Exports all results to `final_tables/` directory

### Code Structure

The script is organized into clearly marked sections (section headers in the code):
- Setup and package loading (lines 1-24)
- Table 1: Summary statistics, including data loading and preparation (lines 26-114)
- Table 2: Balance checks (lines 118-152)
- Table 3 and Appendix Table 1: Treatment effect estimates, without and with controls (lines 155-278)
- Monotonicity check figures (lines 282-466)
- Table 4 and Appendix Table 2: Complier characteristics, without and with controls (lines 470-603)

## Instructions for Replicators

### Step 1: Install Required Software

1. Install R (version 4.4.2 or higher) from https://www.r-project.org/

2. Install required R packages:

```r
# Install CRAN packages
install.packages(c("data.table", "dplyr", "readstata13", "tidyr", "fixest", "ggplot2"))

# Install ManyIV from GitHub
install.packages("devtools")
devtools::install_github("kolesarm/ManyIV")
```

### Step 2: Verify Data Files

Ensure the following directory structure exists:

```
JEP_GPHK_Replication_Package/
├── create_final_tables.R
├── artclasses_groups_raw.csv
├── jofi12867-sup-0002-replication-code/
│   ├── Farre-Mensa_Hegde_Ljungqvist_JF2019_MainData_NETSscrambled.dta
│   └── Farre-Mensa_Hegde_Ljungqvist_JF2019_DataForTableIA11.dta
└── final_tables/  (will be created if it doesn't exist)
```

### Step 3: Run the Replication

1. Set your working directory to the root of the replication package (the folder containing `create_final_tables.R`)
2. Run the main script:

```r
# From within R:
setwd("path/to/JEP_GPHK_Replication_Package")
source("create_final_tables.R")
```

Or from the command line:

```bash
cd path/to/JEP_GPHK_Replication_Package
Rscript create_final_tables.R
```

### Step 4: Verify Outputs

After the script completes, verify that the following files exist in `final_tables/`:

**Tables (LaTeX format):**
- `table_1_summary_statistics.tex`
- `table_2_balance_checks.tex`
- `table_3_treatment_effect_estimates.tex`
- `table_4_complier_characteristics.tex`
- `appendix_table_1_treatment_effect_estimates_with_controls.tex`
- `appendix_table_2_complier_characteristics_with_controls.tex`

**Figures (PNG format):**
- `monotonicity_check_total_appl.png`
- `monotonicity_check_total_approved.png`
- `monotonicity_check_total_cites.png`

## List of Tables and Programs

| Table/Figure | Program | Line Numbers | Output File |
|--------------|---------|--------------|-------------|
| Table 1: Summary Statistics | `create_final_tables.R` | Lines 26-114 | `final_tables/table_1_summary_statistics.tex` |
| Table 2: Balance Checks | `create_final_tables.R` | Lines 118-152 | `final_tables/table_2_balance_checks.tex` |
| Table 3: Treatment Effect Estimates | `create_final_tables.R` | Lines 155-226 | `final_tables/table_3_treatment_effect_estimates.tex` |
| Table 4: Complier Characteristics | `create_final_tables.R` | Lines 470-560 | `final_tables/table_4_complier_characteristics.tex` |
| Figure: Monotonicity Check - Applications | `create_final_tables.R` | Lines 282-406 | `final_tables/monotonicity_check_total_appl.png` |
| Figure: Monotonicity Check - Approvals | `create_final_tables.R` | Lines 408-436 | `final_tables/monotonicity_check_total_approved.png` |
| Figure: Monotonicity Check - Citations | `create_final_tables.R` | Lines 438-466 | `final_tables/monotonicity_check_total_cites.png` |
| Appendix Table 1: Treatment Effect Estimates (with controls) | `create_final_tables.R` | Lines 229-278 | `final_tables/appendix_table_1_treatment_effect_estimates_with_controls.tex` |
| Appendix Table 2: Complier Characteristics (with controls) | `create_final_tables.R` | Lines 563-603 | `final_tables/appendix_table_2_complier_characteristics_with_controls.tex` |

## References

Farre-Mensa, Joan, Deepak Hegde, and Alexander Ljungqvist. 2020. "What Is a Patent Worth? Evidence from the U.S. Patent 'Lottery'." *Journal of Finance* 75 (2): 639-682. https://doi.org/10.1111/jofi.12867


## Contact Information

**Paul Goldsmith-Pinkham**
- Affiliation: Yale University
- Email: paul.goldsmith-pinkham@yale.edu

**Peter Hull**
- Affiliation: Brown University
- Email: peter_hull@brown.edu

**Michal Kolesár**
- Affiliation: Princeton University
- Email: mkolesar@princeton.edu

For questions about this replication package, please contact Paul Goldsmith-Pinkham.

---

## Additional Documentation

For more detailed information about the data sources and variables, see:
- `DATA.md` - Comprehensive data documentation
- `requirements.txt` - Detailed software requirements and installation instructions
- `LICENSE.txt` - License information

---

*This README was prepared following the guidelines of the American Economic Association Data Editor.*
*Last updated: 2026-06-12*
