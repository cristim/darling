#include <sys/epoll.h>
int __real_epoll_wait(int,struct epoll_event*,int,int);
int __wrap_epoll_wait(int a,struct epoll_event*b,int c,int d){return __real_epoll_wait(a,b,c,d);}
