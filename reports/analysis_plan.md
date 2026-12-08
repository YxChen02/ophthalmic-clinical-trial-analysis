# Statistical analysis plan

Primary: unadjusted marginal Cox treatment HR with patient-cluster robust SE, two-sided 95% Wald CI. Treatment is the only primary contrast; alpha 0.05 is descriptive for this educational reanalysis.

Supportive: age, diagnosis-age type and eye risk adjusted marginal Cox; patient-stratified Cox with treatment and risk. Age and type are structurally related; interpret their joint adjustment cautiously. Patient-level covariates cannot be estimated within patient strata.

Describe patient characteristics once per subject and eye characteristics per treatment. Do not perform baseline significance testing. Keep outcome and observed follow-up summaries separate from baseline measures. All records must pass checks before analysis. No deletions or imputations are automatic.

KM curves describe survival on the supplied shifted scale; robust Cox is used for treatment inference. Standard Schoenfeld diagnostics are screening tools, not cluster-robust tests. Inspect plots and warnings; PH violations require revising the model before asserting a constant effect. No subgroup hypothesis testing is prespecified. Historical selected sample, possible informative censoring, and model assumptions limit interpretation.
