#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
static uint64_t word(const unsigned char *s,int n) {
  uint64_t x=0;
  while(n) x=(x<<8)+s[--n];
  return x;
}
#define STEP(x,y,z,t) x -= y+z; x ^= z t
static uint64_t asset_id(unsigned char* p,int n){
 uint64_t a=0,b=0,c=0x9e3779b97f4a7c13ULL;
 int len=n;
 for(;;){
  if(n>=24) { a+=word(p,8); b+=word(p+8,8); c+=word(p+16,8); }
  else {c+=len; if(n>16)c+=word(p+16,n-16)<<8;if(n>8)b+=word(p+8,n>=16?8:n-8);a+=word(p,n>=8?8:n);}
  STEP(a,b,c,>>43); STEP(b,c,a,<<9); STEP(c,a,b,>>8);
  STEP(a,b,c,>>38); STEP(b,c,a,<<23); STEP(c,a,b,>>5);
  STEP(a,b,c,>>35); STEP(b,c,a,<<49); STEP(c,a,b,>>11);
  STEP(a,b,c,>>12); STEP(b,c,a,<<18); STEP(c,a,b,>>22);
  if(n<24) return c;
  n-=24;p+=24;
 }
}
int main(){char *s=NULL;size_t cap=0;ssize_t n;while((n=getline(&s,&cap,stdin))>0){
 while(n&&(s[n-1]=='\n'||s[n-1]=='\r'))s[--n]=0;
 printf("%016lx %s\n",asset_id((unsigned char*)s,n),s);
}}
