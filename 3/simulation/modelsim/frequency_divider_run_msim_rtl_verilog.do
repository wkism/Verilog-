transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+D:/shuziluoji/pre/3 {D:/shuziluoji/pre/3/counter_74LS163.v}
vlog -vlog01compat -work work +incdir+D:/shuziluoji/pre/3 {D:/shuziluoji/pre/3/seg_7.v}
vlog -vlog01compat -work work +incdir+D:/shuziluoji/pre/3 {D:/shuziluoji/pre/3/top.v}
vlog -vlog01compat -work work +incdir+D:/shuziluoji/pre/3 {D:/shuziluoji/pre/3/frequency_divider.v}
vlog -vlog01compat -work work +incdir+D:/shuziluoji/pre/3 {D:/shuziluoji/pre/3/top_frequency_divider.v}

vlog -vlog01compat -work work +incdir+D:/shuziluoji/pre/3 {D:/shuziluoji/pre/3/tb_top_frequency_divider.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneiii_ver -L rtl_work -L work -voptargs="+acc"  tb_top_frequency_divider

add wave *
view structure
view signals
run -all
