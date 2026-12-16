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
echo -n "" >! out.c19.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# games with married files
set pre = out.19

# make a new file
timing_tool.py -timing "${dfull}married.1.txt" -add_offset 2.5 \
               -write_timing married.1.2.5.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# extend and sort
timing_tool.py -timing "${dfull}married.1.txt" \
               -extend married.1.2.5.txt -sort \
               -write_timing married.1.ext.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# tr stats and offsets
timing_tool.py -show_tr_stats -multi_timing married.1.2.5.txt married.1.ext.txt "${dfull}"married.*.txt -tr 6.5 |& tee -a out.c19.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -show_tr_offsets -timing "${dfull}married.1.txt" -tr 6.5 |& tee -a out.c19.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -show_tr_offsets -timing "${dfull}married.1.txt" -tr 6.5 -verb 0 \
               | 3dhistog -nbin 20 1D:stdin |& tee -a out.c19.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -show_tr_offset_stats -timing "${dfull}married.1.txt" -tr 6.5 \
      >& $pre.1.tr_off_stats.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -show_tr_offset_stats -timing "${dfull}married.1.txt" -tr 6.5 -verb 0 |& tee -a out.c19.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# modulation stats
timing_tool.py -show_modulator_stats -multi_timing "${dfull}"married.?.txt \
      >& $pre.2.mod_stats.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# warnings
timing_tool.py -warn_tr_stats -multi_timing "${dfull}"married.[125].txt -tr 6.5 |& tee -a out.c19.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -warn_tr_stats -multi_timing "${dfull}"married.[125].txt -tr 6.5 \
               -min_frac 0.95 |& tee -a out.c19.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
timing_tool.py -show_tr_offset_stats -multi_timing "${dfull}"t.warn.*.txt -tr 2 -verb 0 |& tee -a out.c19.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# to binary 1D
timing_tool.py -timing "${dfull}married.2.txt" -timing_to_1D m2.1D -tr 2 -run_len 400
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# ----

# to global
timing_tool.py -timing "${dfull}married.2.txt" -local_to_global m2.global.1D \
               -tr 2 -run_len 400 400 400
set rv = $status
if ( $rv ) then
   goto EXIT
endif
# and back
timing_tool.py -timing m2.global.1D -global_to_local m2.local.1D \
               -tr 2 -run_len 400 400 400
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# diff?
diff m2.local.1D "${dfull}married.2.txt"
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# test 5 amplitudes and duration
timing_tool.py -timing "${dfull}married.5.txt" -local_to_global m5.global.1D \
               -tr 2 -run_len 400 400 400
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
set outputs = ( married.1.2.5.txt married.1.ext.txt out.19.1.tr_off_stats.txt \
           out.19.2.mod_stats.txt out.c19.txt m2.1D m2.global.1D \
           m2.local.1D m5.global.1D )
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

