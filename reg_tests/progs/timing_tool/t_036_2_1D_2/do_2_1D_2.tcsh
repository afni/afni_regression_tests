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
echo -n "" >! out.c36.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

set prefix = o.c36

# more complicated times to 1D examples

# just show the contents at first
timing_tool.py -timing "${dfull}married.3.txt" -show_events |& tee -a out.c36.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# to pure binary 1D
timing_tool.py -timing "${dfull}married.3.txt" -timing_to_1D $prefix.m.1.1D \
        -tr 2 -run_len 60 -verb 4
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# same, but per run
timing_tool.py -timing "${dfull}married.3.txt" -timing_to_1D $prefix.m.2 \
        -per_run_file -show_timing \
        -tr 2 -run_len 60 |& tee -a out.c36.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# write amplitues, instead of binary
timing_tool.py -timing "${dfull}married.3.txt" -timing_to_1D $prefix.m.3 \
        -timing_to_1D_mods \
        -per_run_file -show_timing \
        -tr 2 -run_len 60 |& tee -a out.c36.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# write amplitues, across runs
timing_tool.py -timing "${dfull}married.3.txt" -timing_to_1D $prefix.m.4 \
        -timing_to_1D_mods \
        -tr 2 -run_len 60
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
set outputs = ( out.c36.txt o.c36.m.1.1D o.c36.m.2* o.c36.m.3* o.c36.m.4* )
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

