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

# process TSV (tab separated value) timing files
# ==> but with modulators (based on NARPS data)

set pre = out.c33
set ind = 1

# capture the timing in text
timing_tool.py -tsv_labels onset RT participant_response gain loss \
               -multi_timing_3col_tsv "${dfull}"sub-001*.tsv \
               -multi_timing_to_event_list GE:ALL $pre.$ind.events.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# and using indices
timing_tool.py -tsv_labels 0 4 5 2 3 \
               -multi_timing_3col_tsv "${dfull}"sub-001*.tsv \
               -multi_timing_to_event_list GE:ALL $pre.$ind.einds.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

diff $pre.$ind.events.txt $pre.$ind.einds.txt |& tee $pre.$ind.diff.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

@ ind += 1

# create timing files
timing_tool.py -tsv_labels onset RT participant_response gain loss \
               -multi_timing_3col_tsv "${dfull}"sub-001*.tsv \
               -write_multi_timing $pre.$ind.
set rv = $status
if ( $rv ) then
   goto EXIT
endif

set iprev = $ind
@ ind += 1

# combine the 4 conditions into 1, this is what we used for NARPS
set tfiles = ( $pre.$iprev.times.{strongly,weakly}_{accept,reject}.txt )
timing_tool.py -timing $tfiles[1] \
        -extend $tfiles[2] \
        -extend $tfiles[3] \
        -extend $tfiles[4] \
        -sort -write_timing $pre.$ind.timing.Resp.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

set iprev = $ind
@ ind += 1

diff $pre.$iprev.timing.Resp.txt "${dfull}NARPS_applied.Resp.txt" |& tee $pre.$ind.diff.txt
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
set outputs = ( out.c33.1.events.txt out.c33.1.einds.txt out.c33.1.diff.txt \
           $tfiles out.c33.3.timing.Resp.txt out.c33.4.diff.txt )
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

