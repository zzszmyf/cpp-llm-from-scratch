CXX      = clang++
CXXFLAGS ?= -O2 -g -std=c++17 -Wall -Wextra -Iinclude
LDFLAGS  ?= -framework Accelerate

SRC := $(wildcard src/*.cpp)
BIN := build/bench

.PHONY: all run clean

all: $(BIN)

$(BIN): $(SRC) $(wildcard include/*.h)
	@mkdir -p build
	$(CXX) $(CXXFLAGS) $(SRC) $(LDFLAGS) -o $@

run: $(BIN)
	./$(BIN)

clean:
	rm -rf build
