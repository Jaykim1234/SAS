/* Adapted from "Odds ratio analysis/Odds ratio analysis.sas".
   The original reads b.thesis from
   `libname B 'D:\...\Data analysis\result';`. Here we build a small
   inline sample with the smoking/drinking/exercise/BMI/covariate columns
   the script recodes, so the same csmok/cdrink/gexer_wk1/gbmi1 recode
   logic and the age+sex-adjusted PROC LOGISTIC models run standalone.
   Recode rules and model specs are unchanged from the source script,
   trimmed to the smoking model (Model 1) plus the drinking cross-tabs
   for brevity. */

data thesis;
  length DS1_SMOKE DS1_SMOKE_100 DS1_DRINK DS1_EXER DS1_EXERFQ DS1_EXERDU
         DS1_HEIGHT DS1_WEIGHT DS1_SEX1 group1 $6;
  input group1 cage DS1_SEX1 DS1_SMOKE $ DS1_SMOKE_100 $ DS1_DRINK $
        DS1_EXER $ DS1_EXERFQ DS1_EXERDU DS1_HEIGHT $ DS1_WEIGHT $;
  datalines;
0 51 1 1 1 1 2 2 3 165 68
1 47 2 3 3 3 1 1 2 158 55
0 62 1 2 2 2 1 4 5 172 80
1 39 2 1 1 1 2 3 4 160 50
0 55 1 3 3 3 2 2 3 168 90
1 66 2 1 1 1 1 1 2 155 60
0 44 1 2 2 2 2 4 6 175 70
1 58 2 3 3 3 1 2 3 162 58
0 71 1 1 1 1 2 3 4 170 65
1 33 2 2 2 2 1 1 1 150 45
;
run;

/* smoking: csmok = current smoker (1) vs never/former (0) */
data thesis;
  set thesis;
  if DS1_SMOKE in ('66666', '99999') and DS1_SMOKE_100 in ('66666', '99999') then csmok = 99;
  else if DS1_SMOKE = '3' or DS1_SMOKE_100 = '3' then csmok = 1;
  else if DS1_SMOKE in ('1', '2') or DS1_SMOKE_100 in ('1', '2') then csmok = 0;

  if DS1_SMOKE in ('66666', '99999') and DS1_SMOKE_100 in ('66666', '99999') then psmok = 99;
  else if DS1_SMOKE = '3' or DS1_SMOKE_100 = '3' then psmok = 2;
  else if DS1_SMOKE in ('2') or DS1_SMOKE_100 in ('2') then psmok = 1;
  else if DS1_SMOKE in ('1') or DS1_SMOKE_100 in ('1') then psmok = 0;
run;

/* Model1: smoking status adjusted for age, sex */
proc logistic data=thesis;
  where csmok not in (99);
  class group1(param=ref ref='0') DS1_SEX1(param=ref ref='1');
  model csmok(ref='0') = group1 cage DS1_SEX1;
run;

/* drinking: cdrink = current drinker (1) vs never/former (0) */
data thesis;
  set thesis;
  if DS1_DRINK in ('66666', '99999') then cdrink = 99;
  else if DS1_DRINK = '3' then cdrink = 1;
  else if DS1_DRINK in ('1', '2') then cdrink = 0;

  if DS1_DRINK in ('66666', '99999') then pdrink = 99;
  else if DS1_DRINK = '3' then pdrink = 2;
  else if DS1_DRINK = '2' then pdrink = 1;
  else if DS1_DRINK in ('1') then pdrink = 0;
run;
proc freq data=thesis; tables cdrink*group1 / chisq; run;
proc freq data=thesis; tables pdrink*group1 / chisq; run;

/* physical activity: gexer_wk = exercise-minutes/week, gexer_wk1 = </>=150 min */
data thesis;
  set thesis;
  if DS1_EXER in ('66666', '99999') then gexer = 99;
  else if DS1_EXER = '2' then gexer = 1;
  else if DS1_EXER in ('1') then gexer = 0;

  if DS1_EXERFQ = 1 then gexer_n = 1.5;
  else if DS1_EXERFQ = 2 then gexer_n = 3.5;
  else if DS1_EXERFQ = 3 then gexer_n = 5.5;
  else if DS1_EXERFQ = 4 then gexer_n = 7;
  else if DS1_EXER in ('1') then gexer_n = 0;

  if gexer_n not in (99999) and DS1_EXERDU not in (99999) then gexer_wk = gexer_n * DS1_EXERDU;
  else if DS1_EXER in ('1') then gexer_wk = 0;

  if 0 <= gexer_wk < 150 then gexer_wk1 = 1;
  else if 150 <= gexer_wk < 99999 then gexer_wk1 = 2;
run;
proc freq data=thesis; tables gexer_wk1*group1 / chisq; run;

/* obesity: gbmi = weight(kg) / height(m)^2, gbmi1 = <23 (1) vs >=23 (2) */
data thesis;
  set thesis;
  gbmi = DS1_WEIGHT / ((DS1_HEIGHT / 100) * (DS1_HEIGHT / 100));
  if 0 < gbmi < 23 then gbmi1 = 1;
  else if 23 <= gbmi < 99999 then gbmi1 = 2;
run;

/* Model1: obesity adjusted for age, sex */
proc logistic data=thesis;
  where gbmi1 not in (99);
  class group1(param=ref ref='0') DS1_SEX1(param=ref ref='1');
  model gbmi1(ref='1') = group1 cage DS1_SEX1;
run;
