CC=gcc
CFLAGS=-Wall -Wextra -std=c11 -pedantic
SAN=-fsanitize=address,undefined -fno-omit-frame-pointer

INPUTS=sample.txt input.txt

.PHONY: test

test: sol 
	./sol $(INPUTS)

sol: sol.c
	$(CC) $(CFLAGS) -o sol sol.c



