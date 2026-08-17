/* Adapted from "Cancer_analysis_k_means/kjh_kmean_code.sas".
   The original reads from `libname KJH "/userdata07/room284/.../KJH";`
   (KJH.br_gr_09_10_1) and standardizes + k-means clusters a set of
   risk-factor variables (Q_PHX_DX_ETC, G1E_HB_DRK/SMK/PA, G1E_BMI,
   G1E_TOT_CHOL, G1E_FBS, G1E_BP_SYS/DIA). Here we build a small inline
   sample with the same columns so the PROC STANDARD + PROC FASTCLUS
   pipeline runs standalone. Variable list and cluster counts (3, 5)
   are unchanged from the source script; MAXITER is reduced from
   100000 to 100 to keep the sample run fast. */

data trimmed;
  input Q_PHX_DX_ETC G1E_HB_DRK G1E_HB_SMK G1E_HB_PA G1E_BMI G1E_TOT_CHOL G1E_FBS G1E_BP_SYS G1E_BP_DIA;
  datalines;
0 1 0 1 21.5 180 92  118 76
1 0 1 0 27.8 210 105 132 84
0 1 0 1 23.1 190 96  122 78
1 1 1 0 29.4 230 118 140 90
0 0 0 1 20.5 170 88  110 70
1 1 1 1 31.2 245 130 150 96
0 0 0 0 22.0 185 94  116 74
1 1 0 1 26.3 205 100 128 82
0 1 1 0 24.7 195 98  124 80
1 0 0 1 19.8 165 85  108 68
0 1 0 0 25.9 200 102 126 80
1 1 1 1 30.1 240 122 146 94
;
run;

proc means data=trimmed n nmiss mean median max min;
  var Q_PHX_DX_ETC G1E_HB_DRK G1E_HB_SMK G1E_HB_PA G1E_BMI G1E_TOT_CHOL G1E_FBS G1E_BP_SYS G1E_BP_DIA;
run;

proc standard data=trimmed mean=0 std=1 out=trimmed_std;
  var Q_PHX_DX_ETC G1E_HB_DRK G1E_HB_SMK G1E_HB_PA G1E_BMI G1E_TOT_CHOL G1E_FBS G1E_BP_SYS G1E_BP_DIA;
run;

proc means data=trimmed_std min max;
  title 'Before capping outliers';
  var Q_PHX_DX_ETC G1E_HB_DRK G1E_HB_SMK G1E_HB_PA G1E_BMI G1E_TOT_CHOL G1E_FBS G1E_BP_SYS G1E_BP_DIA;
run;

proc fastclus data=trimmed_std out=outtest maxc=3 maxiter=100;
  var Q_PHX_DX_ETC G1E_HB_DRK G1E_HB_SMK G1E_HB_PA G1E_BMI G1E_TOT_CHOL G1E_FBS G1E_BP_SYS G1E_BP_DIA;
  title '3 clustering';
run;

proc fastclus data=trimmed_std out=outtest maxc=5 maxiter=100;
  var Q_PHX_DX_ETC G1E_HB_DRK G1E_HB_SMK G1E_HB_PA G1E_BMI G1E_TOT_CHOL G1E_FBS G1E_BP_SYS G1E_BP_DIA;
  title '5 clustering';
run;
