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
# test converting between global and local times (examples 9a and 9b)

timing_tool.py -timing "${dfull}stim.1D" \
      -global_to_local local.1D \
      -run_len 200 200 200
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -timing local.1D \
      -local_to_global g.1D \
      -run_len 200 200 200
set rv = $status
if ( $rv ) then
   goto EXIT
endif

sed 's/ //g' g.1D > global.1D
set rv = $status
if ( $rv ) then
   goto EXIT
endif
diff "${dfull}stim.1D" global.1D
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# and test verbose level
timing_tool.py -timing "${dfull}stim.1D" -global_to_local lll.1D \
      -run_len 200 200 200 -verb 5
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -timing local.1D -local_to_global ggg.1D \
      -run_len 200 200 200 -verb 5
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
set outputs = ( local.1D g.1D global.1D lll.1D ggg.1D )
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

