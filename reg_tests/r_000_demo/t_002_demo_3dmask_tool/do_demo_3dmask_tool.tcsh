#!/usr/bin/env tcsh

# ----------------------------------------------------------------------
# note types of tests this might apply to
# TTYPE demo

# ----------------------------------------------------------------------
# set 4 required variables: dfull, rv, file_stat, file_reg

# CHANGE: local data root (e.g. "" or "AFNI_data7/task_demo_ap/sub-000/")
set dlocal = "AFNI_data6/afni/"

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
set outset = mask_smooth.nii.gz
3dmask_tool -input "${dfull}"mask.left.vis.aud+orig   \
            -dilate_input 5 -5                        \
            -prefix $outset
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
if ( ! -f $outset ) then
   echo "== stat: FAIL: missing output, $outset"
   set rv = 1
   goto EXIT
endif

# perform any extra local tests
set nvox = `3dBrickStat -non-zero -count $outset`
if ( "$nvox" != 303 ) then
   echo "== stat: FAIL: count $nvox != 303"
   set rv = 1
   goto EXIT
endif
set tout = out.nvox.txt
echo $nvox >! $tout
# ===== END CHANGE =====

# ===============================================
# KEEP: if we are here, the basic tests succeeded
set rv = 0
echo "== stat: SUCCESS"

# ----------------------------------------------------------------------
# CHANGE: regression tests (file test ...) stored in regress file

echo $tout 0 diff >> $file_reg
echo $outset 0.000 3dDiff >> $file_reg

# ======================================================================
# KEEP: exit, saving status

EXIT:
echo $rv >! $file_stat

exit $rv

