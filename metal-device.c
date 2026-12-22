// Guest probe for darlinghq/darling#4628: asks Metal for its default device and says how far it got.
typedef struct __sFILE FILE; extern FILE *__stderrp; extern int fprintf(FILE *, const char *, ...);
extern void *MTLCreateSystemDefaultDevice(void);
int main(void)
{
	fprintf(__stderrp, "metal-device: asking for the default device\n");
	void *device = MTLCreateSystemDefaultDevice();
	fprintf(__stderrp, "metal-device: returned %s\n", device ? "a device" : "no device");
	return 0;
}
