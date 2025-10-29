NAME = boids
TEST_NAME = $(NAME)Test
CC = gcc
SRC_DIR = ./src
INC_DIR = ./include
LIB_DIR = ./lib
BIN_DIR = ./bin
BUILD_DIR = ./build
TEST_DIR = ./tests
CFLAGS = -Wall -Winit-self -Wfloat-equal -Wshadow -Wswitch-default -Wconversion -O0
LFLAGS = -lglfw -lGLEW -lGL -lm
HFILE = h
CFILE = c
EXE = $(BIN_DIR)/$(NAME)
EXE_TEST = $(BIN_DIR)/$(TEST_NAME)

define GENERATE_OBJS
$(shell for f in $$(ls -R $(1) | grep '\.$(CFILE)' | sed 's/\.$(CFILE)/.o/;s/$(2).o//'); do echo $(BUILD_DIR)/$$f; done)
endef

OBJS = $(call GENERATE_OBJS,$(SRC_DIR),$(NAME))
TEST_OBJS = $(call GENERATE_OBJS,$(TEST_DIR),$(TEST_NAME))

all: $(EXE)

run: all
	$(EXE)

$(EXE): $(BUILD_DIR)/$(NAME).o $(OBJS) 
	$(CC) $(CFLAGS) $(LFLAGS) $< $(OBJS) -o $@

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.$(CFILE) $(INC_DIR)/%.$(HFILE)
	$(CC) -c $(CFLAGS) $(LFLAGS) $< -I $(INC_DIR) -o $@

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.$(CFILE)
	$(CC) -c $(CFLAGS) $(LFLAGS) $< -I $(INC_DIR) -o $@

test: $(EXE_TEST)

run_test: test
	$(EXE_TEST)

$(EXE_TEST): $(BUILD_DIR)/$(TEST_NAME).o $(OBJS) $(TEST_OBJS)
	$(CC) $(CFLAGS) $(LFLAGS) $< $(OBJS) $(TEST_OBJS) -o $(EXE_TEST)

$(BUILD_DIR)/%.o: $(TEST_DIR)/%.$(CFILE)
	$(CC) -c $(CFLAGS) $(LFLAGS) $< -I $(INC_DIR) -I $(LIB_DIR) -o $@

leak_check: all
	valgrind --track-origins=yes --leak-check=full --show-leak-kinds=all $(EXE) > /dev/null 

heap_profiler: all
	valgrind --tool=massif --massif-out-file=massif.txt $(EXE) > /dev/null
	ms_print massif.txt > ms_out.txt

clean:
	rm -f $(BUILD_DIR)/*
	rm -f $(EXE)
	rm -f $(EXE_TEST)