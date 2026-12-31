// Q6 as one loop over the rows of a block, 64 at a time: a row's three tests are made while its residuals are in registers, and nothing
// is written down but the rows left, about 19 a block, so that their number costs one wrong guess of a branch a block and not 16.
#include "steps/lanes/cut.h"

extern "C" void q6_block(const u8 *ship, size_t nship, u32 wship, u64 loship, u64 inship,      //
                         const u8 *disc, size_t ndisc, u32 wdisc, u64 lodisc, u64 indisc,      //
                         const u8 *many, size_t nmany, u32 wmany, u64 lomany, u64 inmany,      //
                         const u8 *price, size_t nprice, u32 wprice, i64 base, i64 step, i64 bdisc, i64 sdisc,  //
                         u32 rows, i64 *all, size_t) {
  Padded a, b, c, d;
  ship = a.of(ship, nship, wship), disc = b.of(disc, ndisc, wdisc), many = c.of(many, nmany, wmany), price = d.of(price, nprice, wprice);
  Test ts = test_of(wship, loship, inship), td = test_of(wdisc, lodisc, indisc), tm = test_of(wmany, lomany, inmany);
  alignas(64) u16 at[1024 + 32];
  alignas(64) u8 taken[1024 + 64];
  u32 n = 0;
  for (u32 g = 0; 64 * g < rows; g++, ship += 8 * wship, disc += 8 * wdisc, many += 8 * wmany) {
    soon(ship), soon(ship + 64), soon(disc), soon(many);
    __m512i x = cut(disc, td);
    u64 m = near_16(ship, wship, ts) & near_8(x, td) & near_8(cut(many, tm), tm);
    if (rows - 64 * g < 64) m &= ~0ull >> (64 - (rows - 64 * g));
    _mm512_storeu_si512(taken + n, _mm512_maskz_compress_epi8(m, x));
    u32 k = listed((u32)m, 64 * g, at + n);
    n += k + listed((u32)(m >> 32), 64 * g + 32, at + n + k);
  }
  i64 sum = 0;
  for (u32 i = 0; i < n; i++) sum += (base + step * (i64)residual(price, wprice, at[i])) * (bdisc + sdisc * taken[i]);
  all[0] += sum, all[1] += n;
}
