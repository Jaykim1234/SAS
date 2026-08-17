/* Adapted from "Cancer1 vs Multiple cancer/cancer_analysis_concise.sas".
   The original reads a private cohort extract via
   `libname A 'C:\Users\USER01\Desktop\...\Data analysis';` and builds
   b.thesis from a.thesis_total. Here we build a small inline sample with
   the same column shape (age, sex, marital status, education, income,
   and the per-cancer-site flags) so the same recode + PROC FREQ logic
   runs standalone. Recode thresholds and variable names are unchanged
   from the source script. */

data thesis;
  length DS1_SEX DS1_MARRY_A DS1_MARRY DS1_EDU DS1_INCOME $5;
  input DS1_AGE DS1_SEX $ DS1_MARRY_A $ DS1_MARRY $ DS1_EDU $ DS1_INCOME $
        CA LI_C CO_C BR_C CE_C THY_C LU_C PRO_C BL_C OT_C;
  datalines;
48 1 1 1 3 2 1 0 0 0 0 0 0 0 0 0
52 2 2 1 5 4 0 1 0 0 0 0 0 0 0 0
61 1 1 1 6 6 1 1 0 0 0 0 0 0 0 0
39 2 1 1 4 3 0 0 0 0 0 0 0 0 0 0
57 1 2 2 2 1 1 0 1 0 0 0 0 0 0 0
63 2 1 1 7 7 0 0 0 0 0 0 0 0 0 0
44 1 6 6 8 8 1 0 0 0 0 0 0 0 0 0
66 2 1 1 0 1 0 0 0 1 0 0 0 0 0 0
71 1 1 1 3 5 1 1 1 0 0 0 0 0 0 0
54 2 2 6 1 2 0 0 0 0 0 0 0 0 0 0
;
run;

/* number of cancer sites flagged per subject: group1=0 single cancer,
   group1=1 multiple cancers -- same rule as the source script */
data thesis;
  set thesis;
  if ca + LI_C + CO_C + BR_C + CE_C + THY_C + LU_C + PRO_C + BL_C + OT_C = 1 then group1 = 0;
  else if ca + LI_C + CO_C + BR_C + CE_C + THY_C + LU_C + PRO_C + BL_C + OT_C >= 2 then group1 = 1;
run;
proc freq data=thesis; tables group1 / list missing; run;

/* age */
data thesis;
  set thesis;
  cage = DS1_AGE + 0;
run;
data thesis;
  set thesis;
  if cage < 50 then DS1_AGE1 = 1;
  else if cage < 55 then DS1_AGE1 = 2;
  else if cage < 60 then DS1_AGE1 = 3;
  else if cage < 65 then DS1_AGE1 = 4;
  else DS1_AGE1 = 5;
run;
proc freq data=thesis; tables DS1_AGE1*group1 / chisq; run;
proc univariate data=thesis; class group1; var cage; run;
proc ttest data=thesis; class group1; var cage; run;

/* sex */
data thesis;
  set thesis;
  if DS1_SEX in ('1') then DS1_SEX1 = 1;
  else if DS1_SEX in ('2') then DS1_SEX1 = 2;
  else if DS1_SEX in ('99999') then DS1_SEX1 = 99;
run;
proc freq data=thesis; tables DS1_SEX1*group1 / chisq; run;

/* marital status: divorced/separated/widowed/other (1), married/cohabiting (2) */
data thesis;
  set thesis;
  if DS1_MARRY_A in ('2') or DS1_MARRY in ('2','6') then DS1_MARRY_A_1 = 2;
  else if DS1_MARRY_A in ('66666','99999') and DS1_MARRY in ('66666','99999') then DS1_MARRY_A_1 = 99;
  else DS1_MARRY_A_1 = 1;
run;
proc freq data=thesis; tables DS1_MARRY_A_1*group1 / chisq; run;

/* education: <= middle school (1) vs >= high school (2) */
data thesis;
  set thesis;
  if DS1_EDU in ('0','1','2','3','4') then DS1_EDU1 = 1;
  else if DS1_EDU in ('5','6','7','8') then DS1_EDU1 = 2;
  else if DS1_EDU in ('99999') then DS1_EDU1 = 99;
run;
proc freq data=thesis; tables DS1_EDU1*group1 / chisq; run;

/* income: <150 (1), 150-300 (2), >=300 (3) man won-equivalent bands */
data thesis;
  set thesis;
  if DS1_INCOME in ('1','2','3','4') then DS1_INCOME1 = 1;
  else if DS1_INCOME in ('5','6') then DS1_INCOME1 = 2;
  else if DS1_INCOME in ('7','8') then DS1_INCOME1 = 3;
  else if DS1_INCOME in ('66666','99999') then DS1_INCOME1 = 99;
run;
proc freq data=thesis; tables DS1_INCOME1*group1 / chisq; run;
