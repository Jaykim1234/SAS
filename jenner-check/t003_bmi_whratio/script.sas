/* Adapted from "Cancer vs no cancer/cancerSurvivor.sas".
   The original reads from `libname A '...\Data';` /
   `libname B '...\Data analysis';` cohort extracts (DS1_HEIGHT,
   DS1_WEIGHT, DS1_WAIST, DS1_HIP, and CA/Total_Chronic group flags).
   Here we build a small inline sample with the same columns so the
   BMI / waist-hip-ratio categorization block and the group cross-tab
   with chi-square run standalone. Thresholds (25, 23, 18.5, 0.85) and
   variable names are unchanged from the source script. */

data total;
  input group DS1_HEIGHT DS1_WEIGHT DS1_WAIST DS1_HIP;
  datalines;
1 165 68 82 98
0 158 55 70 90
1 172 90 98 105
0 160 50 65 88
1 168 78 88 100
0 155 60 75 92
1 175 95 102 108
0 162 58 72 91
1 170 65 80 96
0 150 45 62 85
;
run;

data total;
  set total;
  if DS1_HEIGHT in (66666, 99999) or DS1_WEIGHT in (66666, 99999) then cbmi = 99999;
  else if DS1_HEIGHT not in (66666, 99999) and DS1_WEIGHT not in (66666, 99999)
       then cbmi = DS1_WEIGHT / ((DS1_HEIGHT / 100) * (DS1_HEIGHT / 100));

  if 0 < cbmi < 25 then cbmi1 = 1;
  else if 25 <= cbmi < 99999 then cbmi1 = 2;
  else if cbmi = 99999 then cbmi1 = 99999;

  if 0 < cbmi < 23 then cbmi2 = 1;
  else if 23 <= cbmi < 99999 then cbmi2 = 2;
  else if cbmi = 99999 then cbmi2 = 99999;

  if 0 < cbmi < 18.5 then cbmi3 = 1;
  else if 18.5 <= cbmi < 23 then cbmi3 = 2;
  else if 23 <= cbmi < 25 then cbmi3 = 3;
  else if 25 <= cbmi < 99999 then cbmi3 = 4;
  else if cbmi = 99999 then cbmi3 = 99999;

  if DS1_WAIST in (66666, 99999) or DS1_HIP in (66666, 99999) then cwhratio = 99999;
  else if DS1_WAIST not in (66666, 99999) and DS1_HIP not in (66666, 99999)
       then cwhratio = DS1_WAIST / DS1_HIP;

  if 0 < cwhratio < 0.85 then cwhratio1 = 1;
  else if 0.85 <= cwhratio < 99999 then cwhratio1 = 2;
  else if cwhratio = 99999 then cwhratio1 = 99999;
run;

proc freq data=total; tables cbmi cbmi1 cbmi2 cbmi3 cwhratio cwhratio1; run;
proc freq data=total; where cbmi ^= 99999; tables (cbmi1 cbmi2 cbmi3 cwhratio1)*group / chisq; run;
proc freq data=total; tables (cbmi2)*group / chisq; run;
