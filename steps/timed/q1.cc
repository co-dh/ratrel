// Q1 as one loop over the rows of a block, 64 at a time. The four groups that the data have are written out, by hand: a flag and a state give
// the number 2 * f + s, and 0, 2, 3 and 4 are there. A row that is in none is counted, and the caller refuses the block.
//
// The net price is 100 * price - price * discount, and the second product with 32 others still fits 32 bits. A charge is the price times
// (100 - discount) * (100 + tax), which fits 16 bits, so a row costs one wide product and not two.
#include "steps/lanes/cut.h"

// head: the base of price; the widths of ship, flag, state, quantity, discount, tax and price; the last residual of ship; and the bases of
// the group number, discount and tax.
// all: for each group the quantities, prices, prices by discount, charges, discounts and rows; then the rows in no group.
extern "C" void q1_block(const u8 *ps, size_t ns, const u8 *pf, size_t nf, const u8 *pl, size_t nl, const u8 *pq, size_t nq, const u8 *pd, size_t nd,
                         const u8 *pt, size_t nt, const u8 *pp, size_t np, const i64 *head, size_t, u32 rows, i64 *all, size_t) {
  Padded<16> rs;
  Padded<8> rf, rl, rq, rd, rt;
  Padded<25> rp;
  const u32 ws = head[1], wf = head[2], wl = head[3], wq = head[4], wd = head[5], wt = head[6], wp = head[7];
  ps = rs.of(ps, ns, ws), pf = rf.of(pf, nf, wf), pl = rl.of(pl, nl, wl), pq = rq.of(pq, nq, wq), pd = rd.of(pd, nd, wd), pt = rt.of(pt, nt, wt), pp = rp.of(pp, np, wp);
  const Test ts = test_of(ws, 0, head[8]), tf = test_of(wf, 0, 0), tl = test_of(wl, 0, 0), tq = test_of(wq, 0, 0), td = test_of(wd, 0, 0), tt = test_of(wt, 0, 0);
  const __m512i base = _mm512_set1_epi32((u32)head[0]), hundred = _mm512_set1_epi8(100), first = _mm512_set1_epi8((char)head[9]), least = _mm512_set1_epi8((char)head[10]), over = _mm512_set1_epi8((char)(100 + head[11])), group[4] = {_mm512_setzero_si512(), _mm512_set1_epi8(2), _mm512_set1_epi8(3), _mm512_set1_epi8(4)};
  __m512i q[4] = {}, d[4] = {}, charge[4] = {};
  i64 n[4] = {}, left = 0;
  for (u32 half = 0; half < 2; half++) {
    __m512i price[4] = {}, off[4] = {};
    for (u32 g = 8 * half; g < 8 * half + 8 && 64 * g < rows; g++) {
      soon(ps + 8 * ws * g), soon(ps + 8 * ws * g + 64), soon(pf + 8 * wf * g), soon(pl + 8 * wl * g), soon(pq + 8 * wq * g), soon(pd + 8 * wd * g), soon(pt + 8 * wt * g);
      soon(pp + 8 * wp * g), soon(pp + 8 * wp * g + 64), soon(pp + 8 * wp * g + 128);
      u64 on = near_16(ps + 8 * ws * g, ws, ts);
      if (rows - 64 * g < 64) on &= ~0ull >> (64 - (rows - 64 * g));
      left += _mm_popcnt_u64(on);
      __m512i f = cut(pf + 8 * wf * g, tf), at = _mm512_add_epi8(_mm512_add_epi8(_mm512_add_epi8(f, f), first), cut(pl + 8 * wl * g, tl));
      __m512i vq = cut(pq + 8 * wq * g, tq), vd = _mm512_add_epi8(least, cut(pd + 8 * wd * g, td)), net = _mm512_sub_epi8(hundred, vd), more = _mm512_add_epi8(over, cut(pt + 8 * wt * g, tt));
      u64 m[4], e[4], o[4];
      for (u32 h = 0; h < 4; h++) {
        m[h] = _mm512_mask_cmpeq_epi8_mask(on, at, group[h]), e[h] = evens(m[h]), o[h] = odds(m[h]), n[h] += _mm_popcnt_u64(m[h]);
        q[h] = added(q[h], m[h], vq), d[h] = added(d[h], m[h], vd);
      }
      __m512i by[2] = {_mm512_mullo_epi16(_mm512_cvtepu8_epi16(_mm512_castsi512_si256(net)), _mm512_cvtepu8_epi16(_mm512_castsi512_si256(more))),
                       _mm512_mullo_epi16(_mm512_cvtepu8_epi16(_mm512_extracti64x4_epi64(net, 1)), _mm512_cvtepu8_epi16(_mm512_extracti64x4_epi64(more, 1)))};
      __m128i ds[4] = {_mm512_castsi512_si128(vd), _mm512_extracti32x4_epi32(vd, 1), _mm512_extracti32x4_epi32(vd, 2), _mm512_extracti32x4_epi32(vd, 3)};
      for (u32 j = 0; j < 4; j++) {
        __m512i x = _mm512_add_epi32(base, cut_32(pp + 8 * wp * g + 2 * wp * j, wp)), y = _mm512_mullo_epi32(x, _mm512_cvtepu8_epi32(ds[j]));
        Wide c(x, _mm512_cvtepu16_epi32(j & 1 ? _mm512_extracti64x4_epi64(by[j >> 1], 1) : _mm512_castsi512_si256(by[j >> 1])));
        for (u32 h = 0; h < 4; h++) {
          __mmask16 k = (__mmask16)(m[h] >> 16 * j);
          price[h] = _mm512_mask_add_epi32(price[h], k, price[h], x), off[h] = _mm512_mask_add_epi32(off[h], k, off[h], y);
          charge[h] = c.onto(charge[h], e[h] >> 8 * j, o[h] >> 8 * j);
        }
      }
    }
    for (u32 h = 0; h < 4; h++) all[6 * h + 1] += sum_32(price[h]), all[6 * h + 2] += sum_32(off[h]);
  }
  for (u32 h = 0; h < 4; h++) {
    all[6 * h] += _mm512_reduce_add_epi64(q[h]), all[6 * h + 3] += _mm512_reduce_add_epi64(charge[h]), all[6 * h + 4] += _mm512_reduce_add_epi64(d[h]);
    all[6 * h + 5] += n[h], left -= n[h];
  }
  all[24] += left;
}
