transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+E:/24071009/lab4 {E:/24071009/lab4/frequency_divider.v}
vlog -vlog01compat -work work +incdir+E:/24071009/lab4 {E:/24071009/lab4/dynamic_scan.v}
vlog -vlog01compat -work work +incdir+E:/24071009/lab4 {E:/24071009/lab4/seg_7.v}
vlog -vlog01compat -work work +incdir+E:/24071009/lab4 {E:/24071009/lab4/choose8_1.v}
vlog -vlog01compat -work work +incdir+E:/24071009/lab4 {E:/24071009/lab4/move.v}

vlog -vlog01compat -work work +incdir+E:/24071009/lab4 {E:/24071009/lab4/move_tb.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneiii_ver -L rtl_work -L work -voptargs="+acc"  move_tb

add wave *
view structure
view signals
run -all
