AS_ARM = /usr/bin/arm-linux-gnu-as
LD_ARM = /usr/bin/arm-linux-gnu-ld
CFLAGS = -march=armv2a -mno-thumb-interwork -Wall -O1
LD_FLAGS = -Bstatic -fix-v4bx

fic= str_ldr

all : $(fic)

str_ldr : str_ldr.o
	${LD_ARM} ${LD_FLAGS} -T sections.lds -o str_ldr str_ldr.o

str_ldr.o : str_ldr.s
	${AS_ARM} -c str_ldr.s -o str_ldr.o


clean :
	rm -f $(fic) *.o
