/* entry points used by call.tst */
#include <string.h>

void call_fstr(char *s)
{
  strcpy(s,"abcdef");
}

void call_fadd(double *a,double *b,double *c)
{
  *c = *a + *b;
}
