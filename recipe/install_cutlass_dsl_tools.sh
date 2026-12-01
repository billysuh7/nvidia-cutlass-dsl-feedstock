#!/bin/bash
set -ex

# conda-build's SP_DIR omits the free-threading ABI suffix, so it points at the
# wrong site-packages on 3.14t: https://github.com/conda/conda-build/issues/5563
python_abi_version="$("$PYTHON" -c "import sysconfig; print(sysconfig.get_config_var('LDVERSION'))")"
tools_dir="$SRC_DIR/nvidia_cutlass_dsl_tools/python${python_abi_version//./}"
export SP_DIR="$PREFIX/lib/python${python_abi_version}/site-packages"

# The archive keeps one tree per interpreter, holding exactly what the tools
# wheel installs: the nvidia_cutlass_dsl_tools package, with iket under
# tool_packages, and the .pth file that puts tool_packages on sys.path. The
# .pth file imports the package at interpreter startup, so it goes next to the
# package directory, not inside it.
mkdir -p "$SP_DIR/nvidia_cutlass_dsl_tools"
cp -vrpd "$tools_dir"/. "$SP_DIR/nvidia_cutlass_dsl_tools/"
mv -v "$SP_DIR/nvidia_cutlass_dsl_tools/nvidia_cutlass_dsl_tools.pth" "$SP_DIR/"

# The archive also ships the dist-info of nvidia-cutlass-dsl, which belongs to
# that output, so copy this one by its exact name.
cp -vrp "$SRC_DIR/nvidia_cutlass_dsl_tools-${PKG_VERSION}.dist-info" "$SP_DIR/"
