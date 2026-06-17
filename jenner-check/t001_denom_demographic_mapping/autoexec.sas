options obs=100 nocenter validvarname=upcase;

/* ------------------------------------------------------------------ *
 * Bundle setup: a small mock of the MBSF (Master Beneficiary Summary
 * File) base extract that etl_denom.sas reads from lib_den. The real
 * package reads bene_id / sex / race_cms / bene_dob from CMS RIF data;
 * here we stand in 12 representative rows so the mapping logic below
 * runs in isolation. The column shape (SEX, RACE_CMS, BENE_DOB, BENE_ID)
 * matches what %make_mapping_denom consumes.
 * ------------------------------------------------------------------ */
* the source codes below are exactly the RACE_CMS / SEX values that
* %make_mapping_denom recognises (6,4,2,1,3,5,0 and blank for race;
* 1,2,0 and blank for sex) so every row exercises a real mapping branch;
data denom_raw;
  length BENE_ID $15 SEX $5 RACE_CMS $5;
  format BENE_DOB date9.;
  infile datalines dlm='|' missover;
  input BENE_ID $ SEX $ RACE_CMS $ BENE_DOB :date9.;
  datalines;
B0000000000001|1|1|03JAN1940
B0000000000002|2|2|15MAR1945
B0000000000003|1|3|22JUL1950
B0000000000004|2|4|09SEP1938
B0000000000005|1|5|30DEC1955
B0000000000006|2|6|11FEB1942
B0000000000007|1|0|01JAN1960
B0000000000008|2| |18APR1948
B0000000000009|0|6|25MAY1952
B0000000000010|1|4|07AUG1935
B0000000000011|2|2|19NOV1958
B0000000000012| |1|14JUN1947
;
run;
