BLOOD ?= blood

.PHONY: test bench deps

test: deps
	$(BLOOD) test exl3 --release

bench: deps
	$(BLOOD) build exl3bench.main --release -o exl3_bench
	./exl3_bench

deps:
	$(BLOOD) pkg fetch
