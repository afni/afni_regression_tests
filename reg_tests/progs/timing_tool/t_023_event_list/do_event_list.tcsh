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

# use of -multi_timing_to_event_list (but no partitioning)
#
#   1.    make ordered events using 'index' style (eg 12 should match 8)
#   2,3. list events using GE:ALL
#   4.   comparisons with list events specifying columns
#   5.   specifying an odd column list



# 1. index list
timing_tool.py -multi_timing "${dfull}stim.wl.vcboxes.txt" "${dfull}"stim.comb.wl.* \
               -multi_timing_to_event_list index out.c23.1.ilist.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# 2,3. event list
timing_tool.py -multi_timing "${dfull}stim.wl.vcboxes.txt" "${dfull}"stim.comb.wl.* \
               -multi_timing_to_event_list GE:ALL out.c23.2.wl.ALL.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -multi_timing "${dfull}"stimesC_*.1D \
               -multi_timing_to_event_list GE:ALL out.c23.3.sC.ALL.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# 4. event list, but compare with old
timing_tool.py -multi_timing "${dfull}"stimesC_*.1D \
               -multi_stim_dur 0.9 -tr 1 -min_frac 0.5 -run_len 190 \
               -multi_timing_to_event_pair out.c23.4.e.txt out.c23.4.i.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
grep -v 0 out.c23.4.e.txt > out.c23.ee
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py -multi_timing "${dfull}"stimesC_*.1D \
               -multi_timing_to_event_list GE:i - \
               -verb 0 | grep -v '^$' > out.c23.4.E.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif
diff out.c23.ee out.c23.4.E.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif


# 5. but choose some odd column order
timing_tool.py -multi_timing "${dfull}stim.wl.vcboxes.txt" "${dfull}stim.bad.wl.vcboxes.txt" "${dfull}"stim.comb.wl.* \
               -multi_timing_to_event_list GE:tioodmf out.c23.5.wl.misc.txt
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
set outputs = ( out.c23.1.ilist.txt out.c23.2.wl.ALL.txt out.c23.3.sC.ALL.txt \
           out.c23.4.e.txt out.c23.4.i.txt out.c23.ee out.c23.4.E.txt \
           out.c23.5.wl.misc.txt )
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

