SRC = lab3.asm
TARGET = lab3
OBJ = lab3.o

all:
	nasm -f elf64 -g $(SRC) -o $(OBJ)
	ld $(OBJ) -o $(TARGET)
clean:
	rm -f $(OBJ) $(TARGET)

run: all
	export MYFILE=tests.txt && ./$(TARGET) 