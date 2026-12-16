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

# process TSV (tab separated value) timing files
# ==> but with missing duration values (n/a)

set pre = out.c32

set tsv_orig = "${dfull}sub-10517_task-pamenc_events.tsv"
set tsv_mod  = "${dfull}sub-10517_task-pamenc_events.mod.tsv"
set ind = 1

# show event list

# default columns
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.tsv" \
        -multi_timing_to_event_list GE:ALL - \
        | tee $pre.$ind.events.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# matches AFNI_pamenc analysis
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.tsv" \
        -tsv_labels onset reaction_time trial_type \
        -tsv_def_dur_label duration \
        -multi_timing_to_event_list GE:ALL - \
        | tee $pre.$ind.events.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# modified columns, bad columns    ==> FAILURE
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.mod.tsv" \
        -multi_timing_to_event_list GE:ALL - \
        |& tee $pre.$ind.fail.bad_cols.txt
set rv = $status
if ( $rv != 1 ) then
   echo "== stat: FAIL: expected command status 1, got $rv"
   set rv = 1
   goto EXIT
endif

# modified columns, with n/a, use default of MISSING
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.mod.tsv" \
        -tsv_labels onset reaction_time CONDITION \
        -multi_timing_to_event_list GE:ALL - \
        | tee $pre.$ind.na2missing.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# modified columns, with n/a
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.mod.tsv" \
        -tsv_labels onset reaction_time CONDITION \
        -tsv_def_dur_label DEF_DUR \
        -multi_timing_to_event_list GE:ALL - \
        | tee $pre.$ind.na2duration.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# verb
@ ind += 1
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-10517_task-pamenc_events.mod.tsv" \
        -tsv_labels onset reaction_time CONDITION \
        -tsv_def_dur_label DEF_DUR -verb 5 \
        -multi_timing_to_event_list GE:ALL - \
        | tee $pre.$ind.verb.txt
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
set outputs = ( out.c32.2.events.txt out.c32.3.events.txt out.c32.4.fail.bad_cols.txt \
           out.c32.5.na2missing.txt out.c32.6.na2duration.txt out.c32.7.verb.txt )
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

