transcript on
if {[file exists gate_work]} {
	vdel -lib gate_work -all
}
vlib gate_work
vmap work gate_work

vlog -vlog01compat -work work +incdir+. {ram_8_1200mv_85c_slow.vo}

vlog -vlog01compat -work work +incdir+C:/Users/Lab505/Desktop/e2/lab2(1)/lab2 {C:/Users/Lab505/Desktop/e2/lab2(1)/lab2/Block1_tb.v}

vsim -t 1ps +transport_int_delays +transport_path_delays -L altera_ver -L cycloneiii_ver -L gate_work -L work -voptargs="+acc"  Block1_tb

add wave *
view structure
view signals
run -all
