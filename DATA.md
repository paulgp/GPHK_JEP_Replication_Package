# Data Description

This replication package uses the following data files:

## Primary Data Sources

### 1. Journal of Finance Replication Data

**Files:**
- `jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_MainData_NETSscrambled.dta` (23 MB)
- `jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_DataForTableIA11.dta` (58 MB)

**Source:**
Farre-Mensa, Joan, Deepak Hegde, and Alexander Ljungqvist. 2020. "Replication data for: What Is a Patent Worth? Evidence from the U.S. Patent 'Lottery'." Journal of Finance Supplementary Materials, Wiley Online Library [distributor]. https://doi.org/10.1111/jofi.12867

**Description:**
These datasets contain information on U.S. patent applications and their outcomes, merged with firm-level data. The main dataset (`MainData_NETSscrambled.dta`) includes:
- Patent application characteristics (art unit, examiner, application year)
- Patent outcomes (approval/rejection, citations, claims)
- Firm-level outcomes from various sources
- Examiner leniency measures (instrument for patent approval)

**Important Note on NETS Data:**
The NETS (National Establishment Time-Series) data in these files has been scrambled to comply with data sharing restrictions. The original NETS subscription does not permit public distribution of the raw data. As documented in the original Stata code, the NETS variables have been randomly reordered while preserving the statistical properties of the dataset. This means:
- All analyses can be run on this data
- Results involving NETS variables will differ from the published paper
- The code functionality can still be verified and understood

Tables in the *original Farre-Mensa et al. (2020) paper* affected by NETS scrambling include Table 1 (Panels A-B), Table 2 (cols. 2-3), Table 3 (col. 2), Table 4, Table 6, Figure 2, and various Internet Appendix tables. **None of the analyses in this replication package use NETS variables**, so all results produced by `create_final_tables.R` are unaffected by the scrambling.

### 2. Patent Classification Data

**File:**
- `artclasses_groups_raw.csv` (7 KB)

**Source:**
Created by the authors based on USPTO patent classification system.

**Description:**
This file maps USPTO patent art classes to three analytical groups (Group I, Group II, Group III) used in the analysis. The classification scheme categorizes patents by their technology area and is used to create technology field dummy variables in the regression analyses.

## Data Access

**Farre-Mensa et al. (2020) Data:**
- Available from: Journal of Finance Supplementary Materials, Wiley Online Library [distributor]
- DOI: 10.1111/jofi.12867
- Access: Publicly available (no registration or fees); distributed as supplementary materials accompanying the published article

**Patent Classification Data:**
- Included in this replication package
- Created by authors
- No access restrictions

## Variables

For detailed variable definitions and construction, please refer to:
1. The original Journal of Finance paper: Farre-Mensa, Joan, Deepak Hegde, and Alexander Ljungqvist. "What Is a Patent Worth? Evidence from the U.S. Patent 'Lottery'." Journal of Finance 75, no. 2 (2020): 639-682.
2. The Stata code file (`Stata code for creating all results in paper in Stata 14 format.txt`) which documents variable construction in detail.

## Computational Notes

- Total data size: Approximately 81 MB
- Data format: Stata (.dta) version 14 and CSV formats
- The R code uses the `readstata13` package to read Stata files
- All data files should be placed in the locations specified in `create_final_tables.R`
