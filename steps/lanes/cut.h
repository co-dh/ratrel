// Residuals cut from a packed block in the lanes of a vector, 64 rows at a time. Row j of width w begins at bit j * w, so 64 rows begin at
// a whole byte. The words' loops and the one fused loop of Q6 share this, so that they differ in nothing but where the loops end.
#pragma once
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <immintrin.h>
typedef uint8_t u8;
typedef uint16_t u16;
typedef uint32_t u32;
typedef uint64_t u64;
typedef int64_t i64;

// Where each byte of a vector comes from, and how far its bits are shifted in their word of 8 bytes.
struct Places {
  alignas(64) u8 from[64], shift[64];
};
struct Tables {
  Places bytes[9], halves[17];
  struct { alignas(64) u8 from[64]; alignas(64) u32 shift[16]; } words[26];
  constexpr Tables() : bytes(), halves(), words() {
    for (u32 w = 1; w <= 25; w++)
      for (u32 j = 0; j < 64; j++) words[w].from[j] = (j / 4 * w >> 3) + j % 4, words[w].shift[j / 4] = j / 4 * w & 7;
    for (u32 w = 1; w <= 8; w++)
      for (u32 q = 0; q < 8; q++)
        for (u32 j = 0; j < 8; j++) bytes[w].from[8 * q + j] = q * w + j, bytes[w].shift[8 * q + j] = j * w;
    for (u32 w = 1; w <= 16; w++)
      for (u32 q = 0; q < 8; q++)
        for (u32 j = 0; j < 8; j++) halves[w].from[8 * q + j] = (4 * w * q >> 3) + j, halves[w].shift[8 * q + j] = ((4 * w * q & 7) + (j >> 1) * w + (j & 1) * 8) & 63;
  }
};
inline constexpr Tables tables;

// Whether a residual is in lo ..= lo + span.
struct Test {
  __m512i from, shift, mask, lo, span;
};
static inline Test test_of(u32 w, u64 lo, u64 span) {
  const Places &at = w <= 8 ? tables.bytes[w] : tables.halves[w];
  auto all = [&](u64 x) { return w <= 8 ? _mm512_set1_epi8((char)x) : _mm512_set1_epi16((short)x); };
  return {_mm512_load_si512(at.from), _mm512_load_si512(at.shift), all((1ull << w) - 1), all(lo), all(span)};
}
static inline void soon(const u8 *p) { _mm_prefetch((const char *)p + 4096, _MM_HINT_T0); }
static inline __m512i cut(const u8 *p, const Test &t) {
  return _mm512_and_si512(_mm512_multishift_epi64_epi8(t.shift, _mm512_permutexvar_epi8(t.from, _mm512_loadu_si512(p))), t.mask);
}
// 16 rows of up to 25 bits, from their first byte.
static inline __m512i cut_32(const u8 *p, u32 w) {
  __m512i x = _mm512_permutexvar_epi8(_mm512_load_si512(tables.words[w].from), _mm512_loadu_si512(p));
  return _mm512_and_si512(_mm512_srlv_epi32(x, _mm512_load_si512(tables.words[w].shift)), _mm512_set1_epi32((1u << w) - 1));
}
// Two vectors added to the sums, each where its mask says so.
static inline __m512i both(__m512i s, u32 evens, __m512i a, u32 odds, __m512i b) {
  s = _mm512_mask_add_epi64(s, (u8)evens, s, a);
  return _mm512_mask_add_epi64(s, (u8)odds, s, b);
}
// The products of 16 numbers with 16 of up to 16 bits, those of the even rows and of the odd ones, added where the mask has the row.
// A row's bit lies in m at twice its place among the even or the odd.
struct Wide {
  __m512i even, odd;
  Wide(__m512i x, __m512i y) : even(_mm512_mul_epu32(x, y)), odd(_mm512_mul_epu32(_mm512_srli_epi64(x, 32), _mm512_srli_epi64(y, 32))) {}
  __m512i onto(__m512i s, u32 evens, u32 odds) const { return both(s, evens, even, odds, odd); }
};
static inline u64 evens(u64 m) { return _pext_u64(m, 0x5555555555555555); }
static inline u64 odds(u64 m) { return _pext_u64(m, 0xaaaaaaaaaaaaaaaa); }
// The sum of the bytes whose bits are set, in 8 parts.
static inline __m512i added(__m512i s, u64 m, __m512i x) { return _mm512_add_epi64(s, _mm512_sad_epu8(_mm512_maskz_mov_epi8(m, x), _mm512_setzero_si512())); }
static inline i64 sum_32(__m512i s) { return _mm512_reduce_add_epi64(_mm512_add_epi64(_mm512_and_si512(s, _mm512_set1_epi64(0xffffffff)), _mm512_srli_epi64(s, 32))); }
// 64 rows of up to 8 bits, and of 9 to 16.
static inline u64 near_8(__m512i x, const Test &t) { return _mm512_cmple_epu8_mask(_mm512_sub_epi8(x, t.lo), t.span); }
static inline u64 near_16(const u8 *p, u32 w, const Test &t) {
  u64 a = _mm512_cmple_epu16_mask(_mm512_sub_epi16(cut(p, t), t.lo), t.span);
  u64 b = _mm512_cmple_epu16_mask(_mm512_sub_epi16(cut(p + 4 * w, t), t.lo), t.span);
  return a | b << 32;
}
// The residual of row j, of up to 57 bits.
static inline u64 residual(const u8 *p, u32 w, u32 j) {
  u64 x;
  memcpy(&x, p + ((u64)j * w >> 3), 8);
  return x >> (j * w & 7) & ((1ull << w) - 1);
}
// The numbers of the rows of 32 whose bits are set, moved together at out, which has room for 32.
static inline u32 listed(u32 m, u32 first, u16 *out) {
  static constexpr struct Up {
    alignas(64) u16 x[32];
    constexpr Up() : x() { for (u32 j = 0; j < 32; j++) x[j] = j; }
  } up;
  _mm512_storeu_si512(out, _mm512_maskz_compress_epi16(m, _mm512_add_epi16(_mm512_load_si512(up.x), _mm512_set1_epi16((short)first))));
  return (u32)_mm_popcnt_u32(m);
}
// A block with the bytes behind it that a vector reads: a copy where the file ends before them.
template <u32 W = 57> struct Padded {
  alignas(64) u8 room[128 * W + 64];
  const u8 *of(const u8 *p, size_t n, u32 w) {
    size_t need = 128 * (size_t)w;
    if (n >= need + 64) return p;
    memset(room + need, 0, 64);
    memcpy(room, p, n < need ? n : need);
    return room;
  }
};
