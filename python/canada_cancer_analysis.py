"""Run from project root: python python/run_analysis.py"""
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import statsmodels.api as sm
ROOT=Path(__file__).resolve().parents[1]
RAW=ROOT/'data/raw/13100747.csv'; OUT=ROOT/'data/processed'; FIG=ROOT/'reports/figures'
OUT.mkdir(exist_ok=True,parents=True); FIG.mkdir(exist_ok=True,parents=True)
d=pd.read_csv(RAW)
d=d.rename(columns={'REF_DATE':'reporting_year','GEO':'geography','DGUID':'geography_id','Sex':'sex',
'Primary types of cancer (ICD-O-3)':'cancer_type','2021 Census population structure':'population_structure',
'Characteristics':'characteristic','UOM':'unit_of_measure','UOM_ID':'unit_id','SCALAR_FACTOR':'scalar_factor',
'SCALAR_ID':'scalar_id','VECTOR':'vector_id','COORDINATE':'coordinate','VALUE':'value','STATUS':'status',
'SYMBOL':'symbol','TERMINATED':'terminated','DECIMALS':'decimals'})
d['reporting_year']=pd.to_numeric(d.reporting_year,errors='raise').astype('int16')
d['value']=pd.to_numeric(d.value,errors='coerce'); d['status_group']=d.status.fillna('not_flagged'); d['is_value_missing']=d.value.isna()
key=['reporting_year','geography','sex','cancer_type','characteristic']
assert d.duplicated(key).sum()==0,'Duplicate source grain detected'
d.to_csv(OUT/'cancer_statistics_cleaned.csv',index=False)
idx=['reporting_year','geography','geography_id','sex','cancer_type','population_structure']
w=d.pivot(index=idx,columns='characteristic',values='value').reset_index(); w.columns.name=None
w=w.rename(columns={'Number of new cancer cases':'new_cases','Cancer incidence rate':'incidence_rate',
'Low 95% confidence interval, cancer incidence rate':'incidence_rate_ci_low',
'High 95% confidence interval, cancer incidence rate':'incidence_rate_ci_high',
'Average age at diagnosis':'average_age_at_diagnosis',
'Low 95% confidence interval, average age at diagnosis':'age_ci_low',
'High 95% confidence interval, average age at diagnosis':'age_ci_high'})
w.to_csv(OUT/'cancer_statistics_wide.csv',index=False)
total='Total, all primary sites of cancer [C00.0-C80.9]'
ca=w[(w.geography=='Canada')&(w.sex=='Both sexes')&(w.cancer_type==total)].sort_values('reporting_year')
ca['incidence_rate_yoy_pct']=ca.incidence_rate.pct_change(fill_method=None)*100
ca.to_csv(OUT/'canada_annual_trend.csv',index=False)
plt.figure(figsize=(11,5)); sns.lineplot(data=ca,x='reporting_year',y='incidence_rate',marker='o')
plt.title('Canada all-sites age-standardized incidence rate'); plt.ylabel('Rate per 100,000'); plt.tight_layout()
plt.savefig(FIG/'canada_incidence_trend.png',dpi=160); plt.close()
national_valid=w[(w.geography=='Canada')&(w.sex=='Both sexes')&(w.cancer_type==total)&w.incidence_rate.notna()]
latest_national=int(national_valid.reporting_year.max())
regions=w[(w.sex=='Both sexes')&(w.cancer_type==total)&~w.geography.str.startswith('Canada')&w.incidence_rate.notna()].sort_values(['geography','reporting_year']).groupby('geography',as_index=False).tail(1)
regions.sort_values('incidence_rate',ascending=False).to_csv(OUT/'latest_provincial_comparison.csv',index=False)
types=w[(w.reporting_year==latest_national)&(w.geography=='Canada')&(w.sex=='Both sexes')&(w.cancer_type!=total)&w.incidence_rate.notna()]
types.sort_values('incidence_rate',ascending=False).to_csv(OUT/'top_cancer_types_latest_year.csv',index=False)
w[(w.reporting_year==latest_national)&(w.geography=='Canada')&(w.cancer_type==total)].to_csv(OUT/'latest_sex_comparison.csv',index=False)
q=pd.DataFrame({'column':d.columns,'missing':d.isna().sum().values,'missing_pct':(d.isna().mean()*100).round(3).values,'distinct':d.nunique(dropna=False).values})
q.to_csv(OUT/'data_quality_profile.csv',index=False)
d.groupby(['characteristic','status'],dropna=False).size().rename('records').reset_index().to_csv(OUT/'status_audit.csv',index=False)
m=ca.dropna(subset=['incidence_rate']).copy()
if len(m)>=5:
 x=sm.add_constant(m.reporting_year-m.reporting_year.min()); fit=sm.OLS(m.incidence_rate,x).fit()
 (OUT/'trend_model_summary.txt').write_text(fit.summary().as_text(),encoding='utf-8')
print(f'Complete: {len(d):,} raw records; {len(w):,} wide rows; latest national year {latest_national}.')
