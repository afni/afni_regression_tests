#!/usr/bin/env tcsh

# ----------------------------------------------------------------------
# CHANGE: note types of tests this might apply to
# TTYPE timing_tool.py

# ----------------------------------------------------------------------
# set at least 4 required variables: dfull, file_stat, file_reg, rv

# CHANGE: local data root (e.g. "" or "AFNI_data7/task_demo_ap/sub-000/")
set dlocal = ""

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
echo -n "" >! out.c12.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# compare stats output against mrt:

make_random_timing.py -num_stim 3 -num_runs 4 \
                -run_time 200 190 185 225 \
                -stim_dur 3.5 4.5 3 -num_reps 8 10 15 \
                -pre_stim_rest 20 -post_stim_rest 20 \
                -show_timing_stats -seed 31415 \
                -prefix stimes.f |& tee -a out.c12.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

echo '======================================================================' |& tee -a out.c12.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py \
        -multi_timing stimes.f_*.1D \
        -run_len 200 190 185 225 \
        -multi_stim_dur 3.5 4.5 3 \
        -multi_show_isi_stats \
        -write_all_rest_times all_rest.txt |& tee -a out.c12.txt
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
set outputs = ( out.c12.txt stimes.f_01*.1D stimes.f_02*.1D stimes.f_03*.1D all_rest.txt )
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

