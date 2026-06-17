options obs=100 nocenter validvarname=upcase;

/* ------------------------------------------------------------------ *
 * Bundle setup for build_harvest.sas.
 *
 * The master file (pcornet_cdm_etl_master_file.sas) sets the datamart
 * identity macro variables and the MBSF table/year; build_harvest reads
 * "from lib_den.&MBSFTBL.&startyr" purely to drive a SELECT DISTINCT of
 * constant columns. We reproduce the master file's macro values and
 * stand in a small mbsf_abc2016 source table in WORK so the HARVEST
 * build runs in isolation.
 * ------------------------------------------------------------------ */

/* datamart identity, verbatim from the master file's user-input block */
%let NETID  = CMS;
%let NETNM  = CMS;
%let DMID   = FIVEPCT;
%let DMNM   = CMS 5 PCT SAMPLE;
%let DMPLFM = 05;

/* MBSF table stem and first transform year, from the master file */
%let MBSFTBL = mbsf_abc;
%let startyr = 2016;

/* mock MBSF base extract that the SELECT DISTINCT reads from */
data mbsf_abc2016;
  length BENE_ID $15;
  do i = 1 to 8;
    BENE_ID = cats('B', put(i, z14.));
    output;
  end;
  drop i;
run;
