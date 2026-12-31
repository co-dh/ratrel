// The words' loops in AVX-512. An unproved Rattle build runs the scalar bodies of relk's kernels, so these stand for the proved ones:
// within for window.rt's test_words, places for squeeze512.rt's, gather for the reads of single rows, the sums under four masks for dots.rt's.
// A Rattle slice comes as two arguments. Row j of a packed block of width w begins at bit j * w, so 64 rows begin at a whole byte.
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
// The residual of row j. One of more than 57 bits may reach into a ninth byte.
static inline u64 residual(const u8 *p, u32 w, u32 j) {
  u64 x;
  u32 s = j * w & 7;
  p += (u64)j * w >> 3;
  memcpy(&x, p, 8);
  x >>= s;
  if (w + s > 64) x |= (u64)p[8] << (64 - s);
  return w < 64 ? x & ((1ull << w) - 1) : x;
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
struct Padded {
  alignas(64) u8 room[128 * 64 + 64];
  const u8 *of(const u8 *p, size_t n, u32 w) {
    size_t need = 128 * (size_t)w;
    if (n >= need + 64) return p;
    memset(room + need, 0, 64);
    memcpy(room, p, n < need ? n : need);
    return room;
  }
};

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

void lanes_bytes(const u8 *p, size_t np, u32 w, u32 k, u32 s, u8 *out, size_t) {
  Padded room;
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
  Padded room;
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
