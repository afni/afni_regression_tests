#!/usr/bin/env tcsh

# ==== set up a regression testing tree ====

# ----------------------------------------------------------------------
# inputs:
#   - path/to/new/testing/parent
#   - (optional)path/to/afni_boot_package
#
# outputs:
#   - install $1/test_root testing tree
# ----------------------------------------------------------------------

# for now, make an encompassing tree, then we can ponder shrinking
# (notably for newer tests)

# later, make this a more reasonable @Install script,
# possibly with an option like -data_download_path

# ----------------------------------------------------------------------
# install data under $dirreg
# - bootcamp   : 7.4G
# - apmulti 1  : 1.0G   (only one run, same as AD7, so maybe omit)
# - apmulti 2  : 0.0004G (only one run, same as AD7, so maybe omit)
# - can be smaller (boot_qc, handouts, demos, suma)

# ===========================================================================
# get to work
# ===========================================================================

# ----------------------------------------------------------------------
# check inputs, an output parent and locate for downloaded data

set dout_parent = ''
set dboot_packs = ''
if ( $#argv < 1 ) then
   echo "usage: $0 DIR_OUT_PARENT DIR_DATA_DOWNLOAD"
   exit 0
endif

# output parent, and be sure it exists
set dout_parent = $argv[1]
if ( ! -d $dout_parent ) then
   echo "** missing 'test_root' parent directory, $dout_parent"
endif

# get full path to parent
cd $dout_parent
set dout_parent = `pwd`
cd -


# possible download dir
if ( $#argv >= 2 ) then
   set dboot_packs = $argv[2]
   if ( ! -d $dboot_packs ) then
      echo "** missing data download dir, $dboot_packs"
      exit 1
   endif
endif


# will install testing tree under test_root
set full_root = $dout_parent/test_root

# for local playing, maybe we want to skip the actual installation
# goto DONE_WITH_INSTALL

# ===========================================================================
# start real work

# init regression data root, call it data_root
set dirreg = $full_root/data_root
mkdir -p $dirreg

# start with bootcamp data, either with data dir or not
if ( -d $dboot_packs ) then
   cd $dboot_packs
   install_bootcamp_data.tcsh -do_install yes -install_root $dirreg
   set rv = $status
   cd -
else
   install_bootcamp_data.tcsh -do_install yes -install_root $dirreg \
                              -do_clean yes
   set rv = $status
endif
if ( $rv ) exit 1


# some data is probably not needed for now (SUMA files should come from ad7)
cd $dirreg
rm -fr bootcamp_qc_sub_* suma_demo std_meshes afni_handouts

# get AFNI_data4
afni_open -aw AFNI_data4.tgz
tar xfz AFNI_data4.tgz
rm AFNI_data4.tgz

# get APMULTI demos
@Install_APMULTI_Demo1_rest
@Install_APMULTI_Demo2_realtime
rm APMULTI*.tgz

# ----------------------------------------------------------------------
# back at $full_root, get regression_tests tree

cd ..
git clone https://github.com/afni/afni_regression_tests.git

echo ""
echo "    ===== installation complete"
echo ""

DONE_WITH_INSTALL:

# ----------------------------------------------------------------------
# example of running one or more tests

# note root of all data
cd data_root
setenv AFNI_REGTEST_DROOT `pwd`
cd -

cat << EOF

# ============================================================
# to run one tree of tests, it is nicer to do it where we
# just put all of the data and a new repo
#
#   note: the little run script does not yet have options,
#         so specify the data root with env var:
#              AFNI_REGTEST_DROOT
#   note: use 2 arguments:
#         - a path to existing test scripts
#         - an empty output dir

   cd $full_root

   setenv AFNI_REGTEST_DROOT `pwd`/data_root

   afni_regression_tests/scripts/run_given_tests.tcsh \\
      afni_regression_tests/reg_tests/r_000_demo      \\
      new_results

EOF

# results/r_000_demo tree mirrors input tree at
#   afni_regression_tests/reg_tests/r_000_demo


# ======================================================================
# local code follows ...  so exit now
# ======================================================================

exit 0





# ----------------------------------------------------------------------
# get local test data

# gen_ss_review_table.py
  cp -rp gen_ss_review_table/test.data $dirreg/review_tables

# timing_tool.py
  cp -rp timing_tool/test.data $dirreg/stim_events

# 1d_tool.py
  cp -rp 1d_tool/test.data $dirreg/1d_files

# make_random_timing.py : no test data

# afni_proc.py - have files.uniq.txt
  cp -rp afni_proc/test.data $dirreg/AP_extras
  rm -fr $dirreg/AP_extras/ad7.small

# ----------------------------------------------------------------------
# command dirs
cd new.lap/progs
  foreach dir ( * )
     cd $dir
     mv commands commands.$dir
     tar cfz commands.$dir.tgz commands.$dir
     mv commands.$dir commands
     mv commands.$dir.tgz ..
     cd ..
  end

