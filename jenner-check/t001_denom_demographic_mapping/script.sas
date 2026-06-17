/* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
* Derived from etl_denom.sas (CMS_Data_transformation_package_v40):
*   the %make_mapping_denom code-mapping and the %add_newvars_denom
*   variable declarations, applied to the mock MBSF rows from autoexec.
*
* This is the demographic core of the Medicare -> PCORnet CDM transform:
* the CMS source codes for race (RACE_CMS), Hispanic ethnicity, and sex
* are mapped to the PCORnet CDM Demographic table's controlled vocabulary,
* then summarised with the same RACE_CMS*HISPANIC, RACE_CMS*RACE and
* SEX*SEX crosstabs that etl_denom prints via the %stats macro.
* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * */;

data demographic;

  /* %add_newvars_denom: target Demographic column declarations */
  length PATID                        $15
         BIRTH_DATE                   8
         SEX                          $2
         HISPANIC                     $2
         RACE                         $2;

  /* keep the raw source code alongside the mapped output for the crosstab */
  length RACE_CMS_IN $5;

  set denom_raw(rename=(bene_id=patid race_cms=RACE_CMS));
  RACE_CMS_IN = RACE_CMS;
  BIRTH_DATE  = BENE_DOB;

  /* ---- %make_mapping_denom (verbatim mapping logic) ---- */
  SELECT (compress(RACE_CMS));
    WHEN ('0') HISPANIC  = 'UN';
    WHEN ('5') HISPANIC  = 'Y';
    WHEN ('')  HISPANIC  = 'NI';
    OTHERWISE  HISPANIC  = 'OT';
  END;

  SELECT (compress(RACE_CMS));
    WHEN ('6') RACE  = '01';
    WHEN ('4') RACE  = '02';
    WHEN ('2') RACE  = '03';
    WHEN ('1') RACE  = '05';
    WHEN ('3') RACE  = 'OT';
    WHEN ('5') RACE  = 'OT';
    WHEN ('0') RACE  = 'UN';
    WHEN ('')  RACE  = 'NI';
  END;

  SELECT (compress(SEX));
    WHEN ('2') SEX  = 'F';
    WHEN ('1') SEX  = 'M';
    WHEN ('0') SEX  = 'UN';
    WHEN ('')  SEX  = 'NI';
  END;
run;

/* ---- the three mapping crosstabs etl_denom prints via %stats ---- */
title1 "MBSF_AB Data Transformation";

title2 "Race (input) to Hispanic (output) mapping crosstab";
proc freq data=demographic;
  table RACE_CMS_IN*HISPANIC / nocum list;
run;

title2 "Race (input) to Race (output) mapping crosstab";
proc freq data=demographic;
  table RACE_CMS_IN*RACE / nocum list;
run;

title2 "Sex (input) to Sex (output) mapping crosstab";
proc freq data=demographic;
  table SEX / nocum list;
run;

proc print data=demographic(obs=5);
  var PATID BIRTH_DATE SEX HISPANIC RACE;
  title2 "Demographic Sample Listing - 5 Rows";
run;
