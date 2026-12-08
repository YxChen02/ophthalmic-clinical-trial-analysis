# 眼科临床试验数据分析（R）

公开 DRS 高风险子样本的可复现教学项目。以患者内双眼配对设计为核心，完成数据质控、描述统计、生存分析及英文 HTML 报告。

## 运行

安装 R（建议 4.4 或以上）。在项目根目录打开终端：

```sh
Rscript run_analysis.R
```

或在 RStudio 将工作目录设置为本项目后执行 `source("run_analysis.R")`。
仅依赖推荐包 survival；若缺失，先执行 `install.packages("survival")`。数据直接来自安装包，不需要下载 CSV。完整输出会写入 data/、figures/ 和 reports/。

打开 reports/clinical_study_report.html 阅读英文报告。图表采用相对路径，分享时请保留整个项目目录。

## 内容

- scripts/01_data_validation.R：保留原始数据，检查缺失、主键、配对和编码，失败即停止。
- scripts/02_analysis.R：描述统计、KM、聚类稳健 Cox、调整 Cox、患者分层 Cox、PH 诊断、森林图。
- scripts/03_report.R：将真实运行结果写入 HTML，无需 Quarto。
- reports/clinical_study_report.qmd：可选 Quarto 报告入口。
- reports/analysis_plan.md：分析决策与限制。
- data/data_dictionary.csv：字段说明。

年龄是糖尿病确诊年龄；eye 是被指定治疗眼的侧别；futime 为官方数据中减去 6.5 个月的时间。患者级变量不按眼记录重复计数。事件比例不是删失校正后的风险。

## 实际运行结果

已使用 R 4.6.2 与 survival 完整运行。所有数据质量检查通过。

- 主模型（患者聚类稳健标准误）：HR 0.460，95% CI 0.345–0.614，p=1.39e-7。
- 调整模型：HR 0.457，95% CI 0.340–0.614。
- 患者分层模型：HR 0.387，95% CI 0.260–0.576。
- 主模型 PH 筛查 p=0.483；该检验不是聚类稳健检验，不证明假设成立。

HR 为瞬时风险率比，不是累积风险比。该结果仅代表历史高风险子样本，不用于现代镜片疗效或临床建议。详见英文报告与分析计划。

![KM](figures/kaplan_meier.png)
![Forest](figures/cox_forest.png)

运行环境见 reports/sessionInfo.txt。脚本退出码为0；启动时出现系统区域设置警告，不影响本次输出。数据来自 survival 包，原始数据版权归原作者；本仓库为教学二次分析。

官方数据说明：https://stat.ethz.ch/R-manual/R-devel/library/survival/html/retinopathy.html
