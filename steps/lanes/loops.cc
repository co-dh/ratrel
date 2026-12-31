// The words' loops in AVX-512. An unproved Rattle build runs the scalar bodies of relk's kernels, so these stand for the proved ones:
// within for window.rt's test_words, places for squeeze512.rt's, gather for the reads of single rows. A Rattle slice comes as two arguments.
#include "cut.h"

extern "C" {
u64 lanes_within(const u8 *p, size_t np, u32 w, u64 lo, u64 span, const u64 *on, size_t, u64 *out, size_t) {
  Padded room;
  p = room.of(p, np, w);
  u64 z = 0;
  if (w > 16) {
    for (u32 g = 0; g < 16; g++) {
      u64 m = 0;
      for (u32 j = 0; j < 64; j++) m |= (u64)(residual(p, w, 64 * g + j) - lo <= span) << j;
      out[g] = m & on[g], z += _mm_popcnt_u64(out[g]);
    }
    return z;
  }
  Test t = test_of(w, lo, span);
  for (u32 g = 0; g < 16; g++, p += 8 * w) {
    soon(p), soon(p + 64);
    out[g] = on[g] & (w <= 8 ? near_8(cut(p, t), t) : near_16(p, w, t)), z += _mm_popcnt_u64(out[g]);
  }
  return z;
}

u64 lanes_places(const u64 *on, size_t, u16 *out, size_t) {
  u32 n = 0;
  for (u32 g = 0; g < 16; g++) n += listed((u32)on[g], 64 * g, out + n), n += listed((u32)(on[g] >> 32), 64 * g + 32, out + n);
  return n;
}

void lanes_gather(const u8 *p, size_t np, u32 w, i64 b, i64 s, const u16 *at, size_t n, i64 *out, size_t) {
  Padded room;
  p = room.of(p, np, w);
  for (size_t i = 0; i < n; i++) out[i] = b + s * (i64)residual(p, w, at[i]);
}

void lanes_times(const i64 *x, size_t n, const i64 *y, size_t, i64 *out, size_t) {
  for (size_t i = 0; i < n; i++) out[i] = x[i] * y[i];
}

i64 lanes_sum(const i64 *x, size_t n) {
  i64 s = 0;
  for (size_t i = 0; i < n; i++) s += x[i];
  return s;
}
}
