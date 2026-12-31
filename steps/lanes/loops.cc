// The words' loops in AVX-512. An unproved Rattle build runs the scalar bodies of relk's kernels, so these stand for the proved ones:
// within for window.rt's test_words, places for squeeze512.rt's, gather for the reads of single rows, the sums under four masks for dots.rt's.
// A Rattle slice comes as two arguments.
#include "cut.h"

extern "C" {
u64 lanes_within(const u8 *p, size_t np, u32 w, u64 lo, u64 span, const u64 *on, size_t, u64 *out, size_t) {
  Padded<> room;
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
  Padded<> room;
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

void lanes_bytes(const u8 *p, size_t np, u32 w, u32 k, u32 s, u8 *out, size_t) {
  Padded<> room;
  p = room.of(p, np, w);
  Test t = test_of(w, 0, 0);
  __m512i ks = _mm512_set1_epi8((char)k), ss = _mm512_set1_epi16((short)s), low = _mm512_set1_epi16(255);
  for (u32 g = 0; g < 16; g++, p += 8 * w) {
    soon(p);
    __m512i x = cut(p, t);
    if ((u8)s == 255) x = _mm512_sub_epi8(ks, x);
    else if (s == 1) x = _mm512_add_epi8(ks, x);
    else x = _mm512_add_epi8(ks, _mm512_or_si512(_mm512_and_si512(_mm512_mullo_epi16(x, ss), low), _mm512_slli_epi16(_mm512_mullo_epi16(_mm512_srli_epi16(x, 8), ss), 8)));
    _mm512_storeu_si512(out + 64 * g, x);
  }
}

void lanes_words(const u8 *p, size_t np, u32 w, u32 k, u32 s, u32 *out, size_t) {
  Padded<> room;
  p = room.of(p, np, w);
  if (w > 25) {
    for (u32 j = 0; j < 1024; j++) out[j] = k + s * (u32)residual(p, w, j);
    return;
  }
  __m512i ks = _mm512_set1_epi32(k), ss = _mm512_set1_epi32(s);
  for (u32 g = 0; g < 64; g++, p += 2 * w) {
    soon(p);
    __m512i x = cut_32(p, w);
    _mm512_storeu_si512(out + 16 * g, _mm512_add_epi32(ks, s == 1 ? x : _mm512_mullo_epi32(x, ss)));
  }
}

void lanes_plus(const u8 *x, size_t, const u8 *y, size_t, u8 *out, size_t) {
  for (u32 j = 0; j < 1024; j++) out[j] = x[j] + y[j];
}

void lanes_times_words(const u32 *x, size_t, const u8 *y, size_t, u32 *out, size_t) {
  for (u32 j = 0; j < 1024; j++) out[j] = x[j] * y[j];
}

u64 lanes_parts(const u8 *g, size_t, u32 cells, const u64 *on, size_t, u64 (*out)[16], size_t, u64 *many, size_t, u64 *cell, size_t) {
  u32 n = 0;
  for (u32 c = 0; c < cells; c++) {
    u64 z = 0;
    for (u32 i = 0; i < 16; i++) out[n][i] = _mm512_mask_cmpeq_epi8_mask(on[i], _mm512_loadu_si512(g + 64 * i), _mm512_set1_epi8((char)c)), z += _mm_popcnt_u64(out[n][i]);
    if (z) many[n] = z, cell[n++] = c;
  }
  for (u32 h = n; h < 8; h++) memset(out[h], 0, sizeof out[h]);
  return n;
}

void lanes_sum_bytes(const u8 *x, size_t, const u64 (*on)[16], size_t, u64 *out, size_t) {
  __m512i s[4] = {};
  for (u32 i = 0; i < 16; i++)
    for (u32 h = 0; h < 4; h++) s[h] = added(s[h], on[h][i], _mm512_loadu_si512(x + 64 * i));
  for (u32 h = 0; h < 4; h++) out[h] = _mm512_reduce_add_epi64(s[h]);
}

// Where 64 of the numbers add up to less than 2^32.
void lanes_sum_near(const u32 *x, size_t, const u64 (*on)[16], size_t, u64 *out, size_t) {
  __m512i s[4] = {};
  for (u32 i = 0; i < 64; i++)
    for (u32 h = 0; h < 4; h++) s[h] = _mm512_mask_add_epi32(s[h], (__mmask16)(on[h][i >> 2] >> 16 * (i & 3)), s[h], _mm512_loadu_si512(x + 16 * i));
  for (u32 h = 0; h < 4; h++) out[h] = sum_32(s[h]);
}

void lanes_sum_words(const u32 *x, size_t, const u64 (*on)[16], size_t, u64 *out, size_t) {
  __m512i s[4] = {}, low = _mm512_set1_epi64(0xffffffff);
  for (u32 i = 0; i < 16; i++) {
    u64 e[4], o[4];
    for (u32 h = 0; h < 4; h++) e[h] = evens(on[h][i]), o[h] = odds(on[h][i]);
    for (u32 j = 0; j < 4; j++) {
      __m512i v = _mm512_loadu_si512(x + 64 * i + 16 * j), a = _mm512_and_si512(v, low), b = _mm512_srli_epi64(v, 32);
      for (u32 h = 0; h < 4; h++) s[h] = both(s[h], e[h] >> 8 * j, a, o[h] >> 8 * j, b);
    }
  }
  for (u32 h = 0; h < 4; h++) out[h] = _mm512_reduce_add_epi64(s[h]);
}

void lanes_sum_dots(const u32 *x, size_t, const u8 *y, size_t, const u64 (*on)[16], size_t, u64 *out, size_t) {
  __m512i s[4] = {};
  for (u32 i = 0; i < 16; i++) {
    u64 e[4], o[4];
    for (u32 h = 0; h < 4; h++) e[h] = evens(on[h][i]), o[h] = odds(on[h][i]);
    for (u32 j = 0; j < 4; j++) {
      u32 at = 64 * i + 16 * j;
      Wide v(_mm512_loadu_si512(x + at), _mm512_cvtepu8_epi32(_mm_loadu_si128((const __m128i *)(y + at))));
      for (u32 h = 0; h < 4; h++) s[h] = v.onto(s[h], e[h] >> 8 * j, o[h] >> 8 * j);
    }
  }
  for (u32 h = 0; h < 4; h++) out[h] = _mm512_reduce_add_epi64(s[h]);
}
}
