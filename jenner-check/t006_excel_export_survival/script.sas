/* Adapted from "How to change into exel.sas".
   The original writes an Excel-readable HTML listing via
   `ods chtml file = 'C:\Users\USER01\Desktop\...\BC_UNI_HR.xls';` and
   fits Cox models (PROC PHREG) of follow-up time to breast-cancer
   event (FU_DAY*BCA(0)) on an age-group covariate (QC_MNC_AGE and its
   two recoded forms). Here we build a small inline "temp" sample with
   the same follow-up/event/age columns and drop the ODS destination
   to plain listing output, so the PROC MEANS / PROC FREQ / PROC PHREG
   sequence runs standalone. Model specs are unchanged from the source
   script. */

data temp;
  input FU_DAY BCA QC_MNC_AGE QC_MNC_AGE_1 QC_MNC_AGE_2;
  datalines;
1825 1 52 1 0
2190 0 61 1 1
1460 1 45 0 0
3650 0 58 1 1
900  1 39 0 0
2555 0 66 1 1
1095 1 48 1 0
3285 0 71 1 1
1642 1 55 1 1
2920 0 44 0 0
;
run;

proc means data=temp n nmiss min median max;
  var QC_MNC_AGE;
run;
proc freq data=temp; tables QC_MNC_AGE_1 QC_MNC_AGE_2 / list missing; run;

proc phreg data=temp;
  class QC_MNC_AGE_1(param=ref ref='1') QC_MNC_AGE_2(param=ref ref='1');
  model FU_DAY*BCA(0) = QC_MNC_AGE / risklimits;
run;

proc phreg data=temp;
  class QC_MNC_AGE_1(param=ref ref='1') QC_MNC_AGE_2(param=ref ref='1');
  model FU_DAY*BCA(0) = QC_MNC_AGE_1 / risklimits;
run;

proc phreg data=temp;
  class QC_MNC_AGE_1(param=ref ref='1') QC_MNC_AGE_2(param=ref ref='1');
  model FU_DAY*BCA(0) = QC_MNC_AGE_2 / risklimits;
run;
