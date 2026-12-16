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

set pre = out.c30

# read and show stats
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-50061_task-pamenc_events.tsv" \
        -multi_show_isi_stats -multi_show_duration_stats \
        | tee $pre.1.isi.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# verbose
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-50061_task-pamenc_events.tsv" \
        -verb 4 | tee $pre.2.verb.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# show event list
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-50061_task-pamenc_events.tsv" \
        -multi_timing_to_event_list GE:ALL - \
        | tee $pre.3.events.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# write timing files
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-50061_task-pamenc_events.tsv" \
        -write_multi_timing s30.pamenc
set rv = $status
if ( $rv ) then
   goto EXIT
endif
set ordinary_outputs = ( s30.pamenc* )
timing_tool.py -multi_timing_3col_tsv "${dfull}sub-50061_task-pamenc_events.tsv" \
        -write_multi_timing s30.pamenc.mar. -write_as_married
set rv = $status
if ( $rv ) then
   goto EXIT
endif


# TODO: select columns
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
set outputs = ( out.c30.1.isi.txt out.c30.2.verb.txt out.c30.3.events.txt \
           $ordinary_outputs s30.pamenc.mar.* )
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

