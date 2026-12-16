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
# test -marry_AM (for Jillian Wiggins)

timing_tool.py -timing "${dfull}stimesB_01_houses.1D" -run_len 180 \
               -marry_AM lin_run_fraq \
               -write_timing t25.marry.1.house.fraq.txt \
               -nplaces 3
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -timing "${dfull}stimesB_01_houses.1D" -run_len 180 \
               -marry_AM lin_event_index \
               -write_timing t25.marry.2.house.index.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -timing "${dfull}married.1.txt" -run_len 380 \
               -marry_AM lin_run_fraq \
               -write_timing t25.marry.3.marry.fraq.txt \
               -nplaces 3
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -timing "${dfull}married.1.txt" -run_len 380 \
               -marry_AM lin_event_index \
               -write_timing t25.marry.4.marry.index.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -timing "${dfull}married.2.txt" -run_len 380 \
               -marry_AM lin_run_fraq \
               -write_timing t25.marry.5.marry.2.fraq.txt \
               -nplaces 3
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -timing "${dfull}married.2.txt" -run_len 380 \
               -marry_AM lin_event_index \
               -write_timing t25.marry.6.marry.2.index.txt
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
set outputs = ( t25.marry.1.house.fraq.txt t25.marry.2.house.index.txt \
           t25.marry.3.marry.fraq.txt t25.marry.4.marry.index.txt \
           t25.marry.5.marry.2.fraq.txt t25.marry.6.marry.2.index.txt )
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

