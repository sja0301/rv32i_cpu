/* Minimal freestanding runtime: ee_printf (%d %i %u %x %s %c, optional 0/width/l) plus memset/memcpy. */
#include <stdarg.h>
#include "coremark.h"

void uart_putc(char c);

static void put_str(const char *s)
{
    while (*s)
        uart_putc(*s++);
}

static void put_num(unsigned long v, unsigned base, int neg, int width, char pad)
{
    char buf[16];
    int  i = 0, n;

    do
    {
        unsigned d = v % base;
        buf[i++]   = d < 10 ? '0' + d : 'a' + d - 10;
        v /= base;
    } while (v);

    n = i + (neg ? 1 : 0);
    if (neg && pad == '0')
        uart_putc('-');
    for (; n < width; n++)
        uart_putc(pad);
    if (neg && pad != '0')
        uart_putc('-');
    while (i)
        uart_putc(buf[--i]);
}

int ee_printf(const char *fmt, ...)
{
    va_list ap;
    va_start(ap, fmt);

    for (; *fmt; fmt++)
    {
        char pad   = ' ';
        int  width = 0;

        if (*fmt != '%')
        {
            uart_putc(*fmt);
            continue;
        }
        fmt++;
        if (*fmt == '0')
        {
            pad = '0';
            fmt++;
        }
        while (*fmt >= '0' && *fmt <= '9')
            width = width * 10 + (*fmt++ - '0');
        while (*fmt == 'l')
            fmt++;

        switch (*fmt)
        {
            case 'd':
            case 'i': {
                long v = va_arg(ap, long);
                put_num(v < 0 ? 0UL - (unsigned long)v : (unsigned long)v, 10, v < 0, width, pad);
                break;
            }
            case 'u':
                put_num(va_arg(ap, unsigned long), 10, 0, width, pad);
                break;
            case 'x':
            case 'X':
                put_num(va_arg(ap, unsigned long), 16, 0, width, pad);
                break;
            case 's':
                put_str(va_arg(ap, const char *));
                break;
            case 'c':
                uart_putc((char)va_arg(ap, int));
                break;
            case '\0':
                fmt--;
                break;
            default:
                uart_putc(*fmt);
                break;
        }
    }

    va_end(ap);
    return 0;
}

/* Keep GCC from turning these loops back into calls to themselves. */
__attribute__((optimize("no-tree-loop-distribute-patterns")))
void *memset(void *d, int c, unsigned int n)
{
    unsigned char *p = d;
    while (n--)
        *p++ = (unsigned char)c;
    return d;
}

__attribute__((optimize("no-tree-loop-distribute-patterns")))
void *memcpy(void *d, const void *s, unsigned int n)
{
    unsigned char       *p = d;
    const unsigned char *q = s;
    while (n--)
        *p++ = *q++;
    return d;
}
