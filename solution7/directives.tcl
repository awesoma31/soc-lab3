############################################################
## This file is generated automatically by Vivado HLS.
## Please DO NOT edit it.
## Copyright (C) 1986-2019 Xilinx, Inc. All Rights Reserved.
############################################################
set_directive_pipeline "matmul/col"
set_directive_array_partition -type complete -dim 1 "matmul" A
set_directive_array_partition -type complete -dim 1 "matmul" B
