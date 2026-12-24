#!/bin/sh
# Assemble the single BuildLang compilation unit from its modules.
# Module files must not define main(); the only main() lives in cli.bld.
set -e
{
  echo '// blpdf - generated from inflate.bld, blpdf_core.bld, filters.bld, pdf_obj.bld, fonts.bld, struct_tree.bld, cli.bld'
  echo ''
  cat inflate.bld
  cat blpdf_core.bld
  cat filters.bld
  cat pdf_obj.bld
  if [ -f gl_tables.bld ]; then cat gl_tables.bld; fi
  if [ -f fonts.bld ]; then cat fonts.bld; fi
  if [ -f interp.bld ]; then cat interp.bld; fi
  if [ -f struct_tree.bld ]; then cat struct_tree.bld; fi
  if [ -f cli.bld ]; then cat cli.bld; fi
} > blpdf.bld
