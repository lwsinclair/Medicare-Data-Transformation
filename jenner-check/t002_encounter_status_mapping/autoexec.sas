options obs=100 nocenter validvarname=upcase;

/* ------------------------------------------------------------------ *
 * Bundle setup: a small mock of the inpatient-claim source columns
 * that etl_ip.sas feeds into %make_mapping_stus_ipsnfmp:
 *   SRC_ADMS  -> admitting source code
 *   PTNTSTUS  -> patient discharge disposition code
 *   STUS_CD   -> patient discharge status code
 * The real package reads these from the CMS Inpatient base claim
 * (lib_ip). Here we stand in 14 rows that span the source codes the
 * mapping recognises so each WHEN branch is exercised.
 * ------------------------------------------------------------------ */
data ip_raw;
  length CLM_ID $15 SRC_ADMS $1 PTNTSTUS $1 STUS_CD $2;
  infile datalines dlm='|' missover;
  input CLM_ID $ SRC_ADMS $ PTNTSTUS $ STUS_CD $;
  datalines;
C00000000000001|2|A|01
C00000000000002|7|B|07
C00000000000003|B|C|20
C00000000000004|1|A|06
C00000000000005|F|A|50
C00000000000006|D|B|02
C00000000000007|4|C|04
C00000000000008|3|A|08
C00000000000009|5|B|62
C00000000000010|0|C|09
C00000000000011|E|A|03
C00000000000012|6|B|
C00000000000013|9|A|0
C00000000000014| | |
;
run;
