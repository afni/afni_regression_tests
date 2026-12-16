#!/usr/bin/env tcsh

# ----------------------------------------------------------------------
# CHANGE: note types of tests this might apply to
# TTYPE timing_tool.py

# ----------------------------------------------------------------------
# set at least 4 required variables: dfull, file_stat, file_reg, rv

# CHANGE: local data root (e.g. "" or "AFNI_data7/task_demo_ap/sub-000/")
set dlocal = "rprog/stim_events/"

# ===== start KEEP: do not alter ============================================
# note final files and initialize them, init return value
set file_stat = status.txt
set file_reg  = regress.txt
set rv        = 9    # return value or $status (9 means nothing saved)
echo -n $rv   >! $file_stat
echo -n ""    >! $file_reg

# set droot to required input data root
set droot = "$1"

# set needed dfull: if $droot is known, combine with $dlocal
if ( "$droot" != "" ) then
    set dfull = "$droot/$dlocal"
else
    set dfull = ''
endif
# ===== end KEEP ============================================================

# ----------------------------------------------------------------------
# process - run the main command(s) and set the return value, rv
#
# assumes: $dfull
# result : set $rv
#
# if failure, goto EXIT

# ===== START CHANGE: run main commands to test =====
# Let unmatched output patterns reach the common file check.
set nonomatch

# process TSV (tab separated value) timing files
# ==> but with modulators (based on NARPS data)

set pre = out.c38
set ind = 1

# ------------------------------------------------------------
# files are same but '2' has modulator
timing_tool.py -multi_timing "${dfull}"married.[12]* \
               -write_simple_tsv $pre.$ind.simple
set rv = $status
if ( $rv ) then
   goto EXIT
endif
@ ind += 1

# ------------------------------------------------------------
# very simple files, duration 0 (maybe change to positive)
timing_tool.py -multi_timing "${dfull}"stimesC_0* \
               -write_simple_tsv $pre.$ind.simple
set rv = $status
if ( $rv ) then
   goto EXIT
endif
@ ind += 1

# ------------------------------------------------------------
# applied pamenc - and make corresponding timing files multiple ways
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.tsv" \
        -tsv_labels onset reaction_time trial_type \
        -tsv_def_dur_label duration \
        -write_simple_tsv $pre.$ind.pamenc
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# write out timing based on orig command
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.tsv" \
        -tsv_labels onset reaction_time trial_type \
        -tsv_def_dur_label duration \
        -write_multi_timing $pre.$ind.st.0.orig.
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# write out with processed files
timing_tool.py -multi_timing_3col_tsv $pre.$ind.pamenc* \
               -write_multi_timing $pre.$ind.st.1.mod.
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# and do sample diff
diff $pre.$ind.st.*TASK*
set rv = $status
if ( $rv ) then
   goto EXIT
endif

@ ind += 1

# ------------------------------------------------------------
# multiple modulators
# PLUS: write timing files
timing_tool.py -tsv_labels onset RT participant_response gain loss \
               -multi_timing_3col_tsv "${dfull}"sub-001*.tsv \
               -write_simple_tsv $pre.$ind.mmod.0 \
               -write_multi_timing $pre.$ind.t.0
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# same, just for comparison
timing_tool.py -tsv_labels onset duration trial_type mod_01 mod_02 \
               -multi_timing_3col_tsv $pre.$ind.mmod.0*.tsv \
               -write_simple_tsv $pre.$ind.mmod.1 \
               -write_multi_timing $pre.$ind.t.1
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# diff of new TSVs
diff $pre.$ind.mmod.[01]*01.tsv
set rv = $status
if ( $rv ) then
   goto EXIT
endif
diff $pre.$ind.t.[01]*weakly_accept.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

@ ind += 1
# ===== END CHANGE =====

# ----------------------------------------------------------------------
# basic tests from above process - run any basis tests (non-regression)
#
# assumes: probably nothing (might have filename variables)
#
# if failure, set $rv and goto EXIT
# 

set rv = 0

# ===== START CHANGE: perform local test(s) =====
set outputs = ( out.c38.1.simple*.tsv out.c38.2.simple*.tsv out.c38.3.pamenc*.tsv \
           out.c38.3.st.0.orig.* out.c38.3.st.1.mod.* \
           out.c38.4.mmod.0*.tsv out.c38.4.mmod.1*.tsv out.c38.4.t.0* out.c38.4.t.1* )
foreach outfile ( $outputs )
   if ( ! -f "$outfile" ) then
      echo "== stat: FAIL: missing output, $outfile"
      set rv = 1
      goto EXIT
   endif
end
# ===== END CHANGE =====

# ===============================================
# KEEP: if we are here, the basic tests succeeded
set rv = 0
echo "== stat: SUCCESS"

# ----------------------------------------------------------------------
# CHANGE: regression tests (file test ...) stored in regress file

foreach outfile ( $outputs )
   echo $outfile 0 diff >> $file_reg
   set rv = $status
   if ( $rv ) then
      goto EXIT
   endif
end

# ======================================================================
# KEEP: exit, saving status

EXIT:
echo $rv >! $file_stat

exit $rv

