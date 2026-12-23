typedef const void *R; extern unsigned long CGImageGetTypeID(void), CGLayerGetTypeID(void); extern R CFCopyTypeIDDescription(unsigned long); extern int printf(const char *, ...), fflush(void *), atoi(const char *);
int main(int c, char **v) { printf("%p\n", CFCopyTypeIDDescription(c > 1 ? CGImageGetTypeID() : CGLayerGetTypeID())); return 0; }
