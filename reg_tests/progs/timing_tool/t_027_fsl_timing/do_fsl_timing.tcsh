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
echo -n "" >! out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# process FSL timing files: rows of 'time duration amplite',
# one file per run


# start with simple files (constand duration and amplitude 1)
timing_tool.py -fsl_timing_files "${dfull}"fsl.0.* \
               -write_timing ftimes.0.simple.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -fsl_timing_files "${dfull}"fsl.0.* \
                -write_timing ftimes.0.married.txt -write_as_married
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# varying duration and amplitude
timing_tool.py -fsl_timing_files "${dfull}"fsl.1.* -write_timing ftimes.1.married.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -fsl_timing_files "${dfull}"fsl.1.* -write_timing - -verb 4 |& tee -a out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# include an empty run
timing_tool.py -fsl_timing_files "${dfull}fsl.0.r1.txt" "${dfull}fsl.empty.txt" "${dfull}fsl.empty.0.txt" \
                                 "${dfull}fsl.0.r3.txt" -write_timing - -verb 3 |& tee -a out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

echo "\n=== fsl.0 stats" |& tee -a out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -fsl_timing_files "${dfull}"fsl.0.* -show_duration_stats |& tee -a out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -fsl_timing_files "${dfull}"fsl.0.* -show_isi_stats |& tee -a out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
echo "" |& tee -a out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

echo "\n=== fsl.1 stats" |& tee -a out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -fsl_timing_files "${dfull}"fsl.1.* -show_duration_stats |& tee -a out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -fsl_timing_files "${dfull}"fsl.1.* -show_isi_stats |& tee -a out.c27.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
echo "" |& tee -a out.c27.txt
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
set outputs = ( ftimes.0.simple.txt ftimes.0.married.txt ftimes.1.married.txt out.c27.txt )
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

