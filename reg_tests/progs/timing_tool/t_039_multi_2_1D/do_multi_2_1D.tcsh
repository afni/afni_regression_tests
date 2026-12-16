#!/usr/bin/env tcsh

# ----------------------------------------------------------------------
# CHANGE: note types of tests this might apply to
# TTYPE timing_tool.py

# ----------------------------------------------------------------------
# set at least 4 required variables: dfull, file_stat, file_reg, rv

# CHANGE: local data root (e.g. "" or "AFNI_data7/task_demo_ap/sub-000/")
set dlocal = ""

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

# ===========================================================================
# test timing creation with timing_to_1D of multiple files

set pre = out.c39

# ===========================================================================
# generate timing files for classic task:
#     houses, faces, donuts, tacos, pizza

# 20 events per run with mean times 3, 2x0.5, 2
# 40 events with mean time 2 for pizza
# so 20*(6+2x2) = 200 s total stim time

make_random_timing.py -num_runs 2 -run_time 400 \
   -pre_stim_rest 10 -post_stim_rest 10 \
   -rand_post_stim_rest no \
   -add_timing_class stima 0.5 3 10 \
   -add_timing_class stimb 0.1 0.5 3 \
   -add_timing_class stimc 0.5 2  3.5 dist=uniform_grid \
   -add_timing_class resta 0.2 .7 1.2 dist=uniform_rand \
   -add_timing_class restb 0.5 1  1.5 dist=uniform_grid \
   -add_timing_class restc 0 -1 -1 \
   -add_stim_class houses 20 stima resta \
   -add_stim_class faces  20 stimb restb \
   -add_stim_class donuts 20 stimb restb \
   -add_stim_class tacos  20 stimc restc \
   -add_stim_class pizza  40 stimc restc \
   -seed 31415 -prefix $pre.stim
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# ===========================================================================

set tr = .2
set frac = 0.5

set indices = ( `count_afni -digits 2 1 5` )
set rv = $status
if ( $rv ) then
   goto EXIT
endif
foreach sind ( $indices )
   timing_tool.py -timing $pre.stim_$sind* -timing_to_1D $pre.t1d.$sind.1D \
                  -timing_to_1D_method sum \
                  -tr $tr -min_frac $frac -run_len 400
   set rv = $status
   if ( $rv ) then
      goto EXIT
   endif
end

# get max of all previous (and remove the header)
3dMean -sum -prefix tt.1D $pre.t1d.*.1D >& /dev/null
set rv = $status
if ( $rv ) then
   goto EXIT
endif
1dcat tt.1D > $pre.3dsum.1D
set rv = $status
if ( $rv ) then
   goto EXIT
endif
rm tt.1D
set rv = $status
if ( $rv ) then
   goto EXIT
endif

# and all together
timing_tool.py -multi_timing $pre.stim_* -timing_to_1D $pre.sum.1D \
   -tr $tr -min_frac $frac -run_len 400
set rv = $status
if ( $rv ) then
   goto EXIT
endif

3dTstat -mean -prefix $pre.total_frac.1D $pre.3dsum.1D\' >& /dev/null
set rv = $status
if ( $rv ) then
   goto EXIT
endif
set total_frac = ( `1dcat $pre.total_frac.1D` )
set rv = $status
if ( $rv ) then
   goto EXIT
endif
echo "== total fraction: $total_frac" | tee $pre.total_frac.txt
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
set outputs = ( out.c39.stim_01_houses.1D out.c39.stim_02_faces.1D \
           out.c39.stim_03_donuts.1D out.c39.stim_04_tacos.1D out.c39.stim_05_pizza.1D \
           out.c39.t1d.01.1D out.c39.t1d.02.1D out.c39.t1d.03.1D \
           out.c39.t1d.04.1D out.c39.t1d.05.1D out.c39.3dsum.1D \
           out.c39.sum.1D out.c39.total_frac.1D out.c39.total_frac.txt )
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

