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
# convert stimulus timing to 1D (see example 6 from the -help)

timing_tool.py -timing "${dfull}timing.txt" -timing_to_1D sfile.1D \
               -tr 0.5 -stim_dur 2.5 -min_frac 0.3 \
               -run_len 360 360 400
set rv = $status
if ( $rv ) then
   goto EXIT
endif

waver -GAM -TR 0.5 -peak 1 -input sfile.1D > waver.1D
set rv = $status
if ( $rv ) then
   goto EXIT
endif

3dDeconvolve -nodata 2240 0.5 -concat '1D: 0 720 1440' \
             -polort -1 -num_stimts 1 \
             -stim_times 1 "${dfull}timing.txt" 'BLOCK(2.5)' \
             -x1D X.xmat.1D -x1D_stop
set rv = $status
if ( $rv ) then
   goto EXIT
endif

echo ""
set rv = $status
if ( $rv ) then
   goto EXIT
endif
echo "consider: 1dplot -sepscl sfile.1D waver.1D X.xmat.1D"
set rv = $status
if ( $rv ) then
   goto EXIT
endif
echo ""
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
set outputs = ( sfile.1D waver.1D X.xmat.1D )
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

