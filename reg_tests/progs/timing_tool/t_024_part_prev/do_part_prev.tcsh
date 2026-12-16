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

# use of -multi_timing_to_event_list for partitioning
# (based on request from Wan-Ling Tseng)

timing_tool.py \
    -multi_timing "${dfull}stim.wl.vcboxes.txt" \
                  "${dfull}stim.comb.wl.pos.txt" "${dfull}stim.comb.wl.rig.txt" \
    -multi_timing_to_event_list part out.part.vc.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py \
    -timing "${dfull}stim.wl.vcboxes.txt" -partition out.part.vc.txt out.stim.wc.vc.part
set rv = $status
if ( $rv ) then
   goto EXIT
endif



# test with a faulty partion set

# this command should complain, but run
timing_tool.py \
    -multi_timing "${dfull}stim.bad.wl.vcboxes.txt" \
                  "${dfull}stim.comb.wl.pos.txt" "${dfull}stim.comb.wl.rig.txt" \
    -multi_timing_to_event_list part out.bad.part.vc.txt |& tee out.c24.partition_warning.txt
set rv = $status
if ( $rv ) then
   goto EXIT
endif

timing_tool.py \
    -timing "${dfull}stim.bad.wl.vcboxes.txt" \
    -partition out.bad.part.vc.txt out.bad.stim.wc.vc.part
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
set outputs = ( out.part.vc.txt out.stim.wc.vc.part* out.bad.part.vc.txt \
           out.c24.partition_warning.txt out.bad.stim.wc.vc.part* )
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

