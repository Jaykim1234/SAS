/* Adapted from "Demention_Reduction/Demention_Reduction.sas".
   The original reads from `libname EX "/userdata07/room284/.../SUBJECT";`
   cohort extracts. Here we build a small inline sample with the age,
   menarche/menopause age, and risk-factor columns the script recodes,
   so the same age-group / menarche / menopause / risk-factor binning
   and the PROC FORMAT value labels run standalone. Bin edges and
   variable names are unchanged from the source script. */

data cohort;
  input AGE QC_MNC_AGE MNS_YN_1 MNP_AGE QC_BRFD_DRT Q_DRK_FRQ_V09N EXER
        G1E_BMI G1E_WSTC G1E_FBS G1E_TG G1E_HDL G1E_BP_SYS G1E_BP_DIA;
  datalines;
42 13 1 0  2 1 1 21.5 74 98  110 55 118 76
47 15 2 46 1 0 0 24.8 82 105 160 42 132 84
53 12 1 0  3 2 2 27.1 90 120 190 38 140 88
58 16 2 49 2 1 3 22.0 70 92  100 60 116 74
61 14 2 52 4 3 1 29.4 96 130 210 35 150 92
44 17 1 0  1 0 0 19.8 66 88  95  62 108 70
50 13 2 44 3 2 2 25.6 84 110 175 40 128 82
65 15 2 51 2 1 4 31.2 100 140 230 33 158 96
39 16 1 0  1 0 1 20.5 68 85  90  58 104 68
56 12 2 47 4 2 2 26.3 88 115 185 39 134 86
;
run;

data cohort;
  set cohort;
  if 40 <= AGE < 45 then AGEGP_1 = 1;
  else if 45 <= AGE < 50 then AGEGP_1 = 2;
  else if 50 <= AGE < 55 then AGEGP_1 = 3;
  else if 55 <= AGE < 60 then AGEGP_1 = 4;
  else if 60 <= AGE < 65 then AGEGP_1 = 5;
  else if 65 <= AGE < 70 then AGEGP_1 = 6;
  label AGEGP_1 = "age group: 5-year bands";

  if QC_MNC_AGE <= 14 then MENAAGE_1 = 1;
  else if QC_MNC_AGE <= 16 then MENAAGE_1 = 2;
  else if QC_MNC_AGE <= 17 then MENAAGE_1 = 3;
  else if QC_MNC_AGE < 30 then MENAAGE_1 = 4;
  else MENAAGE_1 = 999;
  label MENAAGE_1 = "age at menarche, 4 bands";

  if MNP_AGE = 0 then MENOAGE_1 = 8;
  else if MNP_AGE <= 20 then MENOAGE_1 = 999;
  else if MNP_AGE <= 45 then MENOAGE_1 = 1;
  else if MNP_AGE <= 50 then MENOAGE_1 = 2;
  else if MNP_AGE <= 55 then MENOAGE_1 = 3;
  else MENOAGE_1 = 4;
  label MENOAGE_1 = "age at menopause, 5 bands";

  if G1E_BMI = . then BMI_1 = 999;
  else if G1E_BMI < 9 then BMI_1 = 999;
  else if G1E_BMI > 100 then BMI_1 = 999;
  else if G1E_BMI < 23 then BMI_1 = 1;
  else if G1E_BMI < 25 then BMI_1 = 2;
  else BMI_1 = 3;
  label BMI_1 = "BMI bands at 23, 25";

  if G1E_FBS = . then FBS_1 = 999;
  else if G1E_FBS < 10 then FBS_1 = 999;
  else if G1E_FBS > 2000 then FBS_1 = 999;
  else if G1E_FBS < 126 then FBS_1 = 0;
  else FBS_1 = 1;
  label FBS_1 = "fasting glucose <126 threshold";

  if G1E_BP_SYS = . or G1E_BP_DIA = . then BP_1 = 999;
  else if G1E_BP_SYS < 130 and G1E_BP_DIA < 85 then BP_1 = 0;
  else BP_1 = 1;
  label BP_1 = "hypertension threshold 130/85";
run;

proc format;
  value AGEGP 1='40<=AGE<45' 2='45<=AGE<50' 3='50<=AGE<55' 4='55<=AGE<60' 5='60<=AGE<65' 6='65<=AGE<70';
  value MENAAGE 1='AGE<=14' 2='AGE<=16' 3='AGE<=17' 4='AGE>17' 999='missing';
  value MENOAGE 0='PREMENO' 1='AGE<=45' 2='AGE<=50' 3='AGE<=55' 4='AGE>55' 999='missing';
  value BMI 1='<23' 2='<25' 3='>=25' 999='missing';
run;

data cohort;
  set cohort;
  format AGEGP_1 AGEGP.;
  format MENAAGE_1 MENAAGE.;
  format MENOAGE_1 MENOAGE.;
  format BMI_1 BMI.;
run;

proc freq data=cohort; tables AGEGP_1 MENAAGE_1 MENOAGE_1 BMI_1 FBS_1 BP_1 / list missing; run;
proc univariate data=cohort; var QC_MNC_AGE G1E_BMI G1E_BP_SYS G1E_BP_DIA G1E_FBS G1E_TG G1E_HDL; run;
proc univariate data=cohort; where MNS_YN_1 = 2; var MNP_AGE; run;
