# Prespecified primary model: marginal Cox with patient-cluster robust SE.
# Adjusted and patient-stratified models are supportive sensitivity analyses.
summary_by_group <- do.call(rbind, lapply(split(df, df$treatment), function(z)
 data.frame(group = as.character(z$treatment[1]), eyes = nrow(z), events = sum(z$status),
 observed_event_fraction = mean(z$status), risk_median = median(z$risk),
 risk_q1 = unname(quantile(z$risk,.25)), risk_q3 = unname(quantile(z$risk,.75)),
 observed_time_median = median(z$futime))))
write.csv(summary_by_group, "reports/eye_summary.csv", row.names = FALSE)
write.csv(data.frame(patients=nrow(patient), age_mean=mean(patient$age), age_sd=sd(patient$age),
 age_median=median(patient$age)), "reports/patient_summary.csv", row.names=FALSE)
models <- list(primary = coxph(Surv(futime,status) ~ treatment, data=df, cluster=id, x=TRUE),
 adjusted = coxph(Surv(futime,status) ~ treatment + age + type + risk, data=df, cluster=id, x=TRUE),
 paired = coxph(Surv(futime,status) ~ treatment + risk + strata(id), data=df, x=TRUE))
extract <- function(m, name) {
 s <- summary(m); b <- s$coefficients; ci <- s$conf.int
 data.frame(model=name, term=rownames(b), HR=ci[,1], lower95=ci[,3], upper95=ci[,4],
 p_value=b[,ncol(b)], row.names=NULL)
}
results <- do.call(rbind, Map(extract, models, names(models)))
write.csv(results, "reports/cox_results.csv", row.names=FALSE)
ph <- lapply(models[1:2], cox.zph)
for(n in names(ph)) {
 write.csv(ph[[n]]$table, paste0("reports/ph_",n,".csv"))
 png(paste0("figures/ph_",n,".png"), width=1400,height=1000,res=140)
 plot(ph[[n]]); dev.off()
}
km <- survfit(Surv(futime,status) ~ treatment, data=df)
png("figures/kaplan_meier.png",width=1200,height=900,res=140)
plot(km,col=c("#D97706","#2563EB"),lwd=2,conf.int=FALSE,
 xlab="Dataset follow-up time (months; shifted by 6.5)",ylab="Vision-loss-free probability")
legend("bottomleft",levels(df$treatment),col=c("#D97706","#2563EB"),lwd=2,bty="n"); dev.off()
k <- summary(km, times=c(0,12,24,36,48), extend=FALSE)
write.csv(data.frame(group=k$strata,time=k$time,n_risk=k$n.risk,survival=k$surv),
 "reports/km_landmarks.csv",row.names=FALSE)
png("figures/age_distribution.png",width=1200,height=850,res=140)
hist(patient$age,breaks=12,col="#2563EB",main="Age at diabetes diagnosis",xlab="Years");dev.off()
png("figures/risk_boxplot.png",width=1200,height=850,res=140)
boxplot(risk~treatment,data=df,col=c("#D97706","#2563EB"),ylab="Eye risk score",main="Baseline eye risk");dev.off()
t <- subset(results,term=="treatmentLaser")
png("figures/cox_forest.png",width=1200,height=850,res=140)
plot(t$HR,seq_len(nrow(t)),log="x",xlim=c(min(t$lower95) * 0.9, max(1, t$upper95) * 1.12),
 yaxt="n",xaxt="n",pch=19,
 xlab="Hazard ratio (95% CI)",ylab="",main="Laser treatment effect")
axis(1, at=c(0.25, 0.4, 0.6, 0.8, 1), labels=c("0.25", "0.40", "0.60", "0.80", "1.00"))
axis(2,at=seq_len(nrow(t)),labels=t$model,las=1)
segments(t$lower95,seq_len(nrow(t)),t$upper95,seq_len(nrow(t)));abline(v=1,lty=2);dev.off()
saveRDS(list(models=models,ph=ph,km=km),"reports/fitted_models.rds")
