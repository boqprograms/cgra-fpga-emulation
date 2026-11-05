#source .venv/bin/activate

.PHONY: clean fp16 pe cpea io_gen

CXX ?= g++
CXXFLAGS ?= --std=c++23 -Wall -Werror -pedantic -g -Wno-sign-compare -Wno-comment

PEOUT ?= pe_goldenbrick
PEAOUT ?= pe_array_goldenbrick
CPEAOUT ?= cpeaGoldenbrick
IN ?= io_in
OUT ?= cgra
MEMCONTOUT ?= controllerGoldenbrick


clean:
	rm -rf pe/goldenbrick/*.dSYM
	rm -f pe/goldenbrick/pe_goldenbrick
	rm -f pe/goldenbrick/*.txt
	rm -f pe/verilog/pe_goldenbrick.txt
	rm -f pe/goldenbrick/backparser
	rm -rf pe_array/goldenbrick/*.dSYM
	rm -f pe_array/goldenbrick/*.txt
	rm -f pe_array/goldenbrick/pe_array_goldenbrick
	rm -rf cpea/goldenbrick/*.dSYM
	rm -f cpea/goldenbrick/*.txt
	rm -f cpea/goldenbrick/cpeaGoldenbrick
	rm -rf controller/goldenbrick/*.dSYM
	rm -f controller/goldenbrick/*.txt
	rm -f controller/goldenbrick/controller
	find ./io_gen -name '*.txt' ! -name 'io_in.txt' -delete
	rm -rf ./io_gen/io_gen.dSYM
	rm -f io_gen/io_gen
	rm -f io_gen/*.io
	clear


fp16: pe/goldenbrick/fp16.cpp
	$(CXX) $(CXXFLAGS) $< -o pe/goldenbrick/fp16
	./pe/goldenbrick/fp16

pe: pe/goldenbrick/pe_goldenbrick.cpp 
	$(CXX) $(CXXFLAGS) $< -o pe/goldenbrick/pe_goldenbrick
	./pe/goldenbrick/pe_goldenbrick > ./pe/goldenbrick/$(PEOUT).txt
	cp ./pe/goldenbrick/$(PEOUT).txt ./pe/verilog/
	$(CXX) $(CXXFLAGS) pe/goldenbrick/backparser.cpp -o pe/goldenbrick/backparser
	./pe/goldenbrick/backparser ./pe/goldenbrick/$(PEOUT).txt > ./pe/goldenbrick/parsed$(PEOUT).txt



cpea: cpea/goldenbrick/cpeaGoldenbrick.cpp
	$(CXX) $(CXXFLAGS) $< -o cpea/goldenbrick/cpeaGoldenbrick
	./cpea/goldenbrick/cpeaGoldenbrick > ./cpea/goldenbrick/$(CPEAOUT).txt

controller: controller/goldenbrick/controllerGoldenbrick.cpp
	$(CXX) $(CXXFLAGS) $< -o controller/goldenbrick/controllerGoldenbrick
	./controller/goldenbrick/controllerGoldenbrick > ./controller/goldenbrick/$(MEMCONTOUT).txt






io_gen: io_gen/io_gen.cpp
	$(CXX) $(CXXFLAGS) $< -o io_gen/io_gen
	./io_gen/io_gen io_gen/$(IN).txt > io_gen/$(OUT).io

#update_sys:
#	cp ./sys_defs.svh ./pe/verilog/sys_defs.svh
#	cp ./sys_defs.svh ./pe_array/verilog/sys_defs.svh;
#	cp ./sys_defs.svh ./cpea/verilog/sys_defs.svh;
#	cp ./sys_defs.svh ./controller/verilog/sys_defs.svh;
#	cp ./sys_defs.svh ./memController/verilog/sys_defs.svh;





