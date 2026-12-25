/* A tiny C start-up for Blood programs on Windows x64. It stands in for the parts of the MSVC
 * runtime that Blood's output refers to, so the .exe needs only DLLs that ship with Windows 10/11
 * (no Visual C++ redistributable). */
typedef unsigned long long u64;
typedef void (*cb)(void *, unsigned long, void *);

int main(int, char **, char **);
__declspec(dllimport) int _configure_narrow_argv(int);
__declspec(dllimport) int _initialize_narrow_environment(void);
__declspec(dllimport) int *__p___argc(void);
__declspec(dllimport) char ***__p___argv(void);
__declspec(dllimport) char **_get_initial_narrow_environment(void);
__declspec(dllimport) void _set_app_type(int);
__declspec(dllimport) __declspec(noreturn) void exit(int);

int _fltused = 0x9875;

/* Thread-local storage directory. */
unsigned int _tls_index = 0;
#pragma section(".tls", long, read, write)
#pragma section(".tls$ZZZ", long, read, write)
#pragma section(".CRT$XLA", long, read)
#pragma section(".CRT$XLZ", long, read)
#pragma section(".rdata$T", long, read)
__declspec(allocate(".tls")) char _tls_start = 0;
__declspec(allocate(".tls$ZZZ")) char _tls_end = 0;
__declspec(allocate(".CRT$XLA")) cb __xl_a = 0;
__declspec(allocate(".CRT$XLZ")) cb __xl_z = 0;
struct tls_dir { u64 start, end, index, callbacks; unsigned zero, align; };
extern const struct tls_dir _tls_used;
__declspec(allocate(".rdata$T")) const struct tls_dir _tls_used = {
    (u64)&_tls_start, (u64)&_tls_end, (u64)&_tls_index, (u64)(&__xl_a + 1), 0, 0};
#pragma comment(linker, "/INCLUDE:_tls_used")

/* Stack probe: rax holds the frame size; touch every page down to it and keep all registers. */
__asm__(".globl __chkstk\n"
        "__chkstk:\n"
        "  pushq %rcx\n"
        "  pushq %rax\n"
        "  cmpq $0x1000, %rax\n"
        "  leaq 24(%rsp), %rcx\n"
        "  jb 2f\n"
        "1: subq $0x1000, %rcx\n"
        "  testq %rcx, (%rcx)\n"
        "  subq $0x1000, %rax\n"
        "  cmpq $0x1000, %rax\n"
        "  ja 1b\n"
        "2: subq %rax, %rcx\n"
        "  testq %rcx, (%rcx)\n"
        "  popq %rax\n"
        "  popq %rcx\n"
        "  ret\n");

static __declspec(noreturn) void run(int app_type) {
    _set_app_type(app_type);
    _configure_narrow_argv(1);
    _initialize_narrow_environment();
    exit(main(*__p___argc(), *__p___argv(), _get_initial_narrow_environment()));
}
__declspec(noreturn) void mainCRTStartup(void) { run(1); }
__declspec(noreturn) void WinMainCRTStartup(void) { run(2); }
