# Dependency-free HTML report generated from actual fitted results.
escape <- function(x) { x<-gsub("&","&amp;",as.character(x),fixed=TRUE); x<-gsub("<","&lt;",x,fixed=TRUE); gsub(">","&gt;",x,fixed=TRUE) }
html_table <- function(x) {
 rows <- apply(x,1,function(z) paste0("<tr>",paste0("<td>",escape(z),"</td>",collapse=""),"</tr>"))
 paste0("<table><tr>",paste0("<th>",escape(names(x)),"</th>",collapse=""),"</tr>",paste(rows,collapse=""),"</table>")
}
r <- subset(results,model=="primary" & term=="treatmentLaser")
report <- c('<!doctype html><html lang="en"><meta charset="utf-8"><title>Ophthalmic trial analysis</title>',
 '<style>body{max-width:1000px;margin:40px auto;font:17px/1.6 system-ui;padding:20px;color:#172033}table{border-collapse:collapse;font-size:14px}td,th{padding:8px;border:1px solid #ccc}img{max-width:100%}</style>',
 '<h1>Laser treatment and vision loss in diabetic retinopathy</h1>',
 paste0('<p>Generated: ',Sys.Date(),'. Educational secondary analysis of public DRS high-risk subset.</p>'),
 '<h2>Design and estimand</h2>',
 paste0('<p>',nrow(patient),' patients, ',nrow(df),' eye records. One eye per patient was randomized to laser. Primary estimand: marginal treatment hazard ratio using a Cox model with patient-cluster robust standard errors.</p>'),
 '<p>The endpoint is visual acuity below 5/200 on two consecutive visits. Dataset times are shifted by 6.5 months; axes retain that scale. The eye field identifies the assigned treated eye, not the anatomical side of each row.</p>',
 '<h2>Data quality</h2>',html_table(checks),
 '<h2>Descriptive results</h2>',html_table(summary_by_group),
 '<p>Observed event fractions are descriptive and do not adjust for censoring. Median observed time is not reverse-KM median follow-up. Outcomes and follow-up are not baseline characteristics.</p>',
 '<h2>Treatment effect</h2>',
 sprintf('<p>Primary HR %.3f (95%% CI %.3f to %.3f), robust Wald p = %.4g. HR describes instantaneous event rates, not cumulative risk reduction.</p>',r$HR,r$lower95,r$upper95,r$p_value),
 html_table(results),'<img src="../figures/cox_forest.png" alt="Cox forest plot">',
 '<h2>Descriptive survival</h2><img src="../figures/kaplan_meier.png" alt="Kaplan Meier plot">',
 '<p>KM curves are descriptive; no independence-based log-rank p value or confidence bands are reported. Risk-set counts are in km_landmarks.csv.</p>',
 '<h2>Proportional hazards diagnostics</h2>',html_table(as.data.frame(ph$primary$table)),
 '<img src="../figures/ph_primary.png" alt="Schoenfeld residual diagnostics">',
 '<p>Schoenfeld tests and plots are diagnostic screens. The standard test is not a cluster-robust PH test. A small p value or systematic time trend requires reconsidering a constant HR and a revised time-varying analysis; no automatic clinical conclusion is made.</p>',
 '<h2>Limitations</h2><p>This is a historical selected high-risk subset, not a modern lens or myopia trial. Generalization is limited. Cox inference assumes appropriate censoring and model form; cluster robust errors address within-patient correlation but not informative censoring or model misspecification. Adjusted and paired models estimate different conditional contrasts and are supportive. No exploratory subgroup claims or clinical recommendations are made.</p>',
 '<h2>Reproducibility and sources</h2><p>See sessionInfo.txt, analysis_plan.md and the scripts. No missing data are imputed; failed validation halts analysis.</p>',
 '<p><a href="https://stat.ethz.ch/R-manual/R-devel/library/survival/html/retinopathy.html">survival dataset documentation</a>. Huster, Brookmeyer &amp; Self (1989), Biometrics 45:145–156.</p></html>')
writeLines(report,"reports/clinical_study_report.html")
