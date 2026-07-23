.PHONY: smoke regression lint coverage clean all

smoke:
	cd sim && ./run_iverilog.sh

regression:
	cd sim && ./run_iverilog_regression.sh

lint:
	cd sim && ./run_verilator_lint.sh

coverage:
	cd sim && ./run_verilator_coverage.sh

clean:
	cd sim && ./clean.sh

all: regression lint
