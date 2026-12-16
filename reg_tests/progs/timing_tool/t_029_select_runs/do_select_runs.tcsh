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

### redo - parameters are the runs from the original timing file
#          that should go into the new one (a zero means empty)
#
#          So the list length is the new number of runs, and the
#          the parameters are bounded by [0,N_OLD_RUNS].

# convert FSL timing into standard, pad into runs, possibly truncate

timing_tool.py -fsl_timing_files "${dfull}"fsl.Bcond.* \
        -write_timing out.c29.0.baisc.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -fsl_timing_files "${dfull}"fsl.Bcond.* \
        -select_runs 0 2 1 0 1 -write_timing out.c29.1.pad.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

set o2 = out.c29.2.places.txt
timing_tool.py -fsl_timing_files "${dfull}"fsl.Bcond.* \
        -nplaces 1 -mplaces 1 \
        -select_runs 0 2 1 0 1 -write_timing out.c29.2.places.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# and test just permuting (reversing) the order of the runs
timing_tool.py -timing $o2 -select_runs 5 4 3 2 1 \
        -write_timing out.c29.3.perm.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# or removing runs
timing_tool.py -timing $o2 -select_runs 3 3 0 \
        -write_timing out.c29.4.short.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# based on example 18d:
timing_tool.py -fsl_timing_files "${dfull}"fsl.Bcond.[12].*.txt \
        -nplaces 1 -mplaces 1 -write_as_married \
        -select_runs 0 0 1 2 0 -write_timing out.c29.5.18d.txt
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
set outputs = ( out.c29.0.baisc.txt out.c29.1.pad.txt out.c29.2.places.txt \
           out.c29.3.perm.txt out.c29.4.short.txt out.c29.5.18d.txt )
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

