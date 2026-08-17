/* Adapted from "Nutrition/Nutrition analysis.sas".
   The original reads from `libname a "C:\Users\USER01\Desktop\...";`
   (a.core_0711, a.CT1, a.CT2) and uses PROC SQL to select a subset of
   columns from the baseline and two follow-up waves, renames the
   follow-up columns with an FU_ prefix, and left-joins the two
   follow-up waves before flagging breast-cancer cases and converting
   the fat nutrient field from percent to kcal. Here we build small
   inline baseline/follow-up samples with the same key columns so the
   PROC SQL select + rename + join + recode pipeline runs standalone.
   Column lists, the join key (DIST_ID), and the fat*9 kcal conversion
   are unchanged from the source script. */

data base;
  input ID SEX AGE CA1 CA2 CA3;
  datalines;
101 2 45 1 0 0
102 2 52 0 0 0
103 1 61 0 0 0
104 2 39 0 1 0
105 2 57 1 0 0
;
run;

data ct1;
  input DIST_ID SEX AGE CA1 CA2 CA1SP CA2SP;
  datalines;
101 2 46 1 0 4 0
102 2 53 0 0 0 0
103 1 62 0 0 0 0
104 2 40 0 1 0 4
105 2 58 1 0 4 0
;
run;

data ct2;
  input DIST_ID CT2_SEX CT2_AGE CT2_CA1 CT2_CA2 CT2_CA1SP CT2_CA2SP CT2_SS03;
  datalines;
101 2 47 1 0 4 0 28
102 2 54 0 0 0 0 31
103 1 63 0 0 0 0 25
104 2 41 0 1 0 4 33
105 2 59 1 0 4 0 29
;
run;

proc sql;
  create table base_1 as
  select ID, SEX, AGE, CA1, CA2, CA3
  from base;
quit;

proc sql;
  create table fu_1 as
  select DIST_ID, SEX, AGE, CA1, CA2, CA1SP, CA2SP
  from ct1;
quit;

proc sql;
  create table fu_2 as
  select DIST_ID, CT2_SEX, CT2_AGE, CT2_CA1, CT2_CA2, CT2_CA1SP, CT2_CA2SP, CT2_SS03
  from ct2;
quit;

data fu_1;
  set fu_1;
  rename SEX=FU_SEX AGE=FU_AGE CA1=FU_CA1 CA2=FU_CA2 CA1SP=FU_CA1SP CA2SP=FU_CA2SP;
run;

proc sql;
  create table fu as
  select a.*, b.CT2_SEX, b.CT2_AGE, b.CT2_CA1, b.CT2_CA2, b.CT2_CA1SP, b.CT2_CA2SP, b.CT2_SS03
  from fu_1 as a left join fu_2 as b
  on a.DIST_ID = b.DIST_ID;
quit;

proc freq data=base_1; tables CA1 CA2 CA3; run;
proc freq data=fu_1; tables FU_CA1 FU_CA2 FU_CA1SP FU_CA2SP; run;
proc freq data=fu_2; tables CT2_CA1 CT2_CA2 CT2_CA1SP CT2_CA2SP; run;

/* breast cancer flag from either follow-up cancer-site slot */
data fu;
  set fu;
  if CT2_CA1SP = 4 then br = 1;
  if CT2_CA2SP = 4 then br = 1;
  if br = . then br = 0;
run;
proc freq data=fu; tables br / list missing; run;

/* fat: percent-of-energy field converted to kcal */
data fu;
  set fu;
  fat = CT2_SS03 * 9;
run;
proc means data=fu n mean min max; var fat; run;
