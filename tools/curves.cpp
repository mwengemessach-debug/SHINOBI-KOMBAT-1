#include <cstdio>
#include <ozz/base/maths/vec_float.h>
#include "ease.h"
int main(){
 using namespace ozz::math;
 puts("extends RefCounted\nconst KEYS=[");
 for(int i=0;i<=36;++i){float t=i/36.f;
 auto p=Lerp(Float3(1.f,1.f,1.f),Float3(105.f,105.f,0.f),getEaseOutCubic(t));
 printf("Vector3(%.6f,%.6f,%.6f),\n",p.x,p.y,p.z);}
 puts("]");}
