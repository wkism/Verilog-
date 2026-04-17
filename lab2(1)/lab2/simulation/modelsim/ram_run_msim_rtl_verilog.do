transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+E:/24071009/lab2(1)/lab2 {E:/24071009/lab2(1)/lab2/ram.v}
vlog -vlog01compat -work work +incdir+E:/24071009/lab2(1)/lab2 {E:/24071009/lab2(1)/lab2/seg_71.v}

vlog -vlog01compat -work work +incdir+E:/24071009/lab2(1)/lab2/simulation/modelsim {E:/24071009/lab2(1)/lab2/simulation/modelsim/ram.vt}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneiii_ver -L rtl_work -L work -voptargs="+acc"  ram_tb

add wave *
view structure
view signals
run -all
