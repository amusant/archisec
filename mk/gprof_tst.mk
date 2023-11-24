

PROG_C=\#include<stdio.h> \n\
void func1(void){\
	printf("Inside func1");\
    int i = 0;\
    for(;i<0xffff;i++);\
    return;}\
;static void func2(void){\
    printf("Inside func2");\
    int i = 0;\
    for(;i<0xfffaa;i++);\
    return;}\
;int main(void){\
	printf("Inside main()");\
    int i = 0;\
    for(;i<0xffffff;i++);\
    func1();func2();\
    return 0;}

test-gprof:
	echo -e '$(PROG_C)'| gcc -pg -g -o tst.out -xc -
	./tst.out
	gprof tst.out gmon.out