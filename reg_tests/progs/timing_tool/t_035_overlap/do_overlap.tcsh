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

set pre = out.c35

set sfiles = ( "${dfull}"stimuli.jf/stim* )

set ind = 0

# unmarked times as 0
@ ind += 1
timing_tool.py -multi_timing $sfiles -multi_timing_to_event_list GE:ALL - \
        | tee $pre.$ind.events.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -multi_timing $sfiles -multi_show_isi_stats \
        | tee $pre.$ind.isi_stats.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif


# specify times, but override duration modulation
@ ind += 1
timing_tool.py -multi_timing $sfiles \
        -multi_stim_dur  5  5 1.5 1.5 3 3 3 \
        -multi_timing_to_event_list GE:ALL - \
        | tee $pre.$ind.events.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -multi_timing $sfiles \
        -multi_stim_dur  5  5 1.5 1.5 3 3 3 \
        -multi_show_isi_stats \
        | tee $pre.$ind.isi_stats.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif


# specify times, but do NOT override DM
@ ind += 1
timing_tool.py -multi_timing $sfiles \
        -multi_stim_dur -1 -1 1.5 1.5 3 3 3 \
        -multi_timing_to_event_list GE:ALL - \
        | tee $pre.$ind.events.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -multi_timing $sfiles \
        -multi_stim_dur -1 -1 1.5 1.5 3 3 3 \
        -multi_show_isi_stats \
        | tee $pre.$ind.isi_stats.txt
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
set outputs = ( out.c35.1.events.txt out.c35.1.isi_stats.txt out.c35.2.events.txt \
           out.c35.2.isi_stats.txt out.c35.3.events.txt out.c35.3.isi_stats.txt )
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

