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
echo -n "" >! out.c26.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# test -apply_end_times_as_durations by creating one random timing,
# plus another for which the events randomly follow


# created a pair of ordered stimuli
make_random_timing.py -num_runs 2 -run_time 167 \
   -pre_stim_rest 5 -post_stim_rest 5 \
   -rand_post_stim_rest no \
   -add_timing_class stim   1 \
   -add_timing_class rest   1 3 5 dist=uniform_rand \
   -add_stim_class   cue    20 stim rest \
   -add_stim_class   test   20 stim rest \
   -write_event_list eee.txt \
   -show_timing_stats \
   -ordered_stimuli cue test \
   -seed 31415 -prefix eot |& tee -a out.c26.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# combine them where the time diff becomes the duration of the first
timing_tool.py -timing eot_01_cue.1D \
   -apply_end_times_as_durations eot_02_test.1D \
   -write_timing end.of.times.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# show the resulting timing stats
timing_tool.py -timing end.of.times.txt -show_duration_stats |& tee -a out.c26.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# compare stats with re-combining
timing_tool.py -timing eot_01_cue.1D \
   -apply_end_times_as_durations eot_02_test.1D \
   -show_duration_stats -verb 0 |& tee -a out.c26.txt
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
set outputs = ( eee.txt eot_01_cue.1D eot_02_test.1D end.of.times.txt out.c26.txt )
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

