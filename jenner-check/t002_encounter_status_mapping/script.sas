/* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
* Derived from varlists.sas (CMS_Data_transformation_package_v40):
*   the %make_mapping_stus_ipsnfmp encounter-status mapping, called the
*   same way etl_ip.sas calls it -- %make_mapping_stus_ipsnfmp(SRC_ADMS,
*   PTNTSTUS, STUS_CD) -- together with the relevant %add_newvars_encounter
*   target declarations.
*
* This maps the CMS Inpatient claim's admitting-source, discharge-
* disposition and discharge-status codes onto the PCORnet CDM Encounter
* table's ADMITTING_SOURCE / DISCHARGE_DISPOSITION / DISCHARGE_STATUS
* controlled vocabularies, then crosstabs each source code against its
* mapped output to verify the recode.
* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * */;

data encounter;

  /* relevant %add_newvars_encounter declarations for the mapped outputs */
  length DISCHARGE_DISPOSITION     $2
         DISCHARGE_STATUS          $2
         ADMITTING_SOURCE          $2;

  set ip_raw;

  /* ---- %make_mapping_stus_ipsnfmp(SRC_ADMS, PTNTSTUS, STUS_CD) ---- */
  SELECT (SRC_ADMS);
    WHEN ('2','E') ADMITTING_SOURCE  = 'AV';
    WHEN ('7') ADMITTING_SOURCE  = 'ED';
    WHEN ('B','C') ADMITTING_SOURCE  = 'HH';
    WHEN ('1') ADMITTING_SOURCE  = 'HO';
    WHEN ('F') ADMITTING_SOURCE  = 'HS';
    WHEN ('D') ADMITTING_SOURCE  = 'IH';
    WHEN ('4') ADMITTING_SOURCE  = 'IP';
    WHEN ('3','6','8','A') ADMITTING_SOURCE  = 'OT';
    WHEN ('5') ADMITTING_SOURCE  = 'SN';
    WHEN ('0','9') ADMITTING_SOURCE  = 'UN';
    WHEN ('') ADMITTING_SOURCE   = 'NI';
  END;

  SELECT (PTNTSTUS);
    WHEN ('A') DISCHARGE_DISPOSITION  = 'A';
    WHEN ('B') DISCHARGE_DISPOSITION  = 'E';
    WHEN ('C') DISCHARGE_DISPOSITION  = 'OT';
    WHEN ('') DISCHARGE_DISPOSITION  = 'NI';
  END;

  SELECT (STUS_CD);
    WHEN ('07') DISCHARGE_STATUS  = 'AM';
    WHEN ('20','40','41','42') DISCHARGE_STATUS  = 'EX';
    WHEN ('06','86') DISCHARGE_STATUS  = 'HH';
    WHEN ('01','81') DISCHARGE_STATUS  = 'HO';
    WHEN ('50','51') DISCHARGE_STATUS  = 'HS';
    WHEN ('02','05','43','65','66','82','85','88','93','94') DISCHARGE_STATUS  = 'IP';
    WHEN ('04','64','84','92') DISCHARGE_STATUS  = 'NH';
    WHEN ('08','21','63','69','70','71','72','87','91','95') DISCHARGE_STATUS  = 'OT';
    WHEN ('62','90') DISCHARGE_STATUS  = 'RH';
    WHEN ('09','30') DISCHARGE_STATUS  = 'SH';
    WHEN ('03','61','83','89') DISCHARGE_STATUS  = 'SN';
    WHEN ('0') DISCHARGE_STATUS  = 'UN';
    WHEN ('') DISCHARGE_STATUS  = 'NI';
  END;
run;

title1 "Inpatient Encounter Status Mapping (CMS -> PCORnet CDM)";

title2 "Admitting source: SRC_ADMS (input) to ADMITTING_SOURCE (output)";
proc freq data=encounter;
  table SRC_ADMS*ADMITTING_SOURCE / nocum list;
run;

title2 "Discharge disposition: PTNTSTUS (input) to DISCHARGE_DISPOSITION (output)";
proc freq data=encounter;
  table PTNTSTUS*DISCHARGE_DISPOSITION / nocum list;
run;

title2 "Discharge status: STUS_CD (input) to DISCHARGE_STATUS (output)";
proc freq data=encounter;
  table STUS_CD*DISCHARGE_STATUS / nocum list;
run;

proc print data=encounter;
  var CLM_ID SRC_ADMS ADMITTING_SOURCE PTNTSTUS DISCHARGE_DISPOSITION STUS_CD DISCHARGE_STATUS;
  title2 "Encounter Status Mapping - Full Listing";
run;
