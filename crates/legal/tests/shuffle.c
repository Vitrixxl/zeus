#include <stdio.h>
#include <string.h>
// Each shuffle against its definition, one lane at a time. What an undefined lane holds does not matter.
struct shuffle { void (*f)(void*, const void*); const char* name; int size, lanes, count; const signed short* mask; };
extern const struct shuffle all[];
extern const int count;
int main(void) {
    unsigned char in[128], out[72];
    int bad = 0;
    // Every byte different, then every lane.
    for (int k = 0; k < count; k++) {
        const struct shuffle* s = &all[k];
        for (int i = 0; i < 128; i++) in[i] = i + 1;
        memset(out, 0xee, sizeof out);
        s->f(out, in);
        int wrong = memcmp(out + s->count * s->size, "\xee\xee\xee\xee\xee\xee\xee\xee", 8) != 0;
        for (int i = 0; i < s->count; i++) {
            int l = s->mask[i];
            if (l < 0) continue;
            const unsigned char* from = l < s->lanes ? in + l * s->size : in + 64 + (l - s->lanes) * s->size;
            wrong |= memcmp(out + i * s->size, from, s->size) != 0;
        }
        if (!wrong) continue;
        if (bad++ < 40) {
            printf("%d: %s\n  got", k, s->name);
            for (int i = 0; i < s->count * s->size; i++) printf("%s%d", i % s->size ? "." : " ", out[i] - 1);
            printf("\n");
        }
    }
    if (bad) printf("%d wrong of %d\n", bad, count);
    return bad != 0;
}
