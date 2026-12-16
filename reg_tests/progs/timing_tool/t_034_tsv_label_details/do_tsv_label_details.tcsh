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
# Check failures in pipelines and command substitutions.
set anyerror
# Let unmatched output patterns reach the common file check.
set nonomatch

# process TSV (tab separated value) timing files using -show_tsv_label_details

set pre = out.c34

set ind = 0


# default columns
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.tsv" \
        -show_tsv_label_details \
        | tee $pre.$ind.labels.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# matches AFNI_pamenc analysis
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.tsv" \
        -tsv_labels onset reaction_time trial_type \
        -tsv_def_dur_label duration \
        -show_tsv_label_details \
        -write_tsv_cols_of_interest $pre.$ind.cols_of_int.tsv \
        | tee $pre.$ind.labels.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# modified columns, bad columns    ==> FAILURE, but status=0 since -show
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.mod.tsv" \
        -show_tsv_label_details \
        |& tee $pre.$ind.labels.txt
set rv = $status
if ( $rv != 0 ) then
   echo "== stat: FAIL: expected command status 0, got $rv"
   set rv = 1
   goto EXIT
endif

# modified columns, with n/a, use default of MISSING
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.mod.tsv" \
        -tsv_labels onset reaction_time CONDITION \
        -show_tsv_label_details \
        | tee $pre.$ind.labels.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# modified columns, with n/a
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.mod.tsv" \
        -tsv_labels onset reaction_time CONDITION \
        -tsv_def_dur_label DEF_DUR \
        -show_tsv_label_details \
        | tee $pre.$ind.labels.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# ---------------------------------------------------------------------------
# sub-001 timing files

@ ind += 1
timing_tool.py -tsv_labels onset RT participant_response gain loss \
               -multi_timing_3col_tsv "${dfull}"sub-001*run-0[12]*.tsv \
               -show_tsv_label_details \
               | tee $pre.$ind.labels.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# and using indices
@ ind += 1
timing_tool.py -tsv_labels 0 4 5 2 3 \
               -multi_timing_3col_tsv "${dfull}"sub-001*run-0[12]*.tsv \
               -show_tsv_label_details \
               | tee $pre.$ind.labels.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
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
set outputs = ( out.c34.1.labels.txt out.c34.2.labels.txt out.c34.2.cols_of_int.tsv \
           out.c34.3.labels.txt out.c34.4.labels.txt out.c34.5.labels.txt \
           out.c34.6.labels.txt out.c34.7.labels.txt )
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

