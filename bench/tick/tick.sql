-- Synthetic market data in schema tick matching tpch/specs/TickSchema.antt and load.sql dictionaries.
-- Caller may set variable trades before running; otherwise default to 1,000,000 trades.
set variable trades = coalesce(getvariable('trades'), 1000000)::bigint;

drop schema if exists tick cascade;
create schema tick;

-- Top 53 bits of a 64-bit hash give an exact uniform double in [0, 1) without random().
create temp macro u01(h) as ((h >> 11)::double / 9007199254740992.0);
-- Inverse CDF maps a uniform value to a rank in 1..n with a power law of exponent about 1.
create temp macro zipf(h, n) as least(n::bigint, floor(pow(n + 1.0, u01(h)))::bigint);

-- Ascending dictionaries so sym and sector codes match load.sql (0-based row in sorted distinct text).
create table tick.sym as
select printf('S%03d', i) as text
from range(500) r(i)
order by 1;

create table tick.sector as
select text from (values
    ('COMM'), ('CONS'), ('ENER'), ('FIN'), ('HLTH'), ('IND'),
    ('MATL'), ('REAL'), ('STPL'), ('TECH'), ('UTIL')
) v(text)
order by 1;

drop type if exists tick_sym_t;
create temp type tick_sym_t as enum (select text from tick.sym order by 1);
drop type if exists tick_sector_t;
create temp type tick_sector_t as enum (select text from tick.sector order by 1);

-- 500 stocks, 11 sectors, exactly 15 (3%) halted; stored by sym.
create table tick.stock as
with secs as (
    select text, row_number() over (order by text) - 1 as idx
    from tick.sector
)
select
    enum_code(s.text::tick_sym_t)::bigint as sym,
    enum_code(sec.text::tick_sector_t)::bigint as sector,
    case when row_number() over (order by hash(s.text, 'halt'), s.text) <= 15 then 1::bigint else 0::bigint end as halted
from tick.sym s
join secs sec
  on sec.idx = (hash(s.text, 'sector') % 11)::bigint
order by sym;

-- Stage trades once so quotes stay tied to the same symbol, time slot, and price walk.
-- Two 6.5-hour days (2024-01-02 and 2024-01-03, 09:30:00..16:00:00) match T1 and T4.
drop table if exists _trade_plan;
create temp table _trade_plan as
with act as (
    select sym, row_number() over (order by hash(sym, 'act'), sym) as rk
    from tick.stock
),
raw as (
    select
        i,
        a.sym,
        (hash(i, 'day') % 2)::bigint as day
    from range(getvariable('trades')) r(i)
    join act a
      on a.rk = zipf(hash(i, 'sym'), 500)
),
slotted as (
    select
        sym,
        day,
        row_number() over (partition by sym, day order by i) - 1 as r,
        count(*) over (partition by sym, day) as m,
        23400000000000::bigint // count(*) over (partition by sym, day) as slot,
        case when day = 0 then epoch_ns(timestamp '2024-01-02 09:30:00')
             else epoch_ns(timestamp '2024-01-03 09:30:00') end as day_start
    from raw
),
walked as (
    select
        sym,
        day,
        r,
        slot,
        day_start,
        day_start + r * slot + (slot // 2) + (hash(sym, day, r, 'tt') % (slot - (slot // 2)))::bigint as time,
        (2000 + (hash(sym, 'base') % 18001)::bigint)
          + sum((hash(sym, day, r, 'step') % 5)::bigint - 2) over (partition by sym order by day, r) as raw_price
    from slotted
)
select
    sym,
    day,
    r,
    slot,
    day_start,
    time,
    -- Reflect prices at 100 cents ($1.00) so prices stay positive and step size stays <= 2 cents.
    abs(raw_price - 100) + 100 as price,
    case when hash(sym, day, r, 'blk') % 100 < 15
         then 100 * (10 + (hash(sym, day, r, 'sz') % 21)::bigint)
         else 100 * (1 + (hash(sym, day, r, 'sz') % 4)::bigint)
    end as size,
    -- Uniform 3..7 quotes per trade averages 5 quotes per trade.
    3 + (hash(sym, day, r, 'nq') % 5)::bigint as nq
from walked;

-- Trade table stored by (sym, time); price is in cents and time is epoch nanoseconds.
create table tick.trade as
select sym, time, price, size
from _trade_plan
order by sym, time;

-- Quote table stored by (sym, time); each trade's quotes fill the first half of its slot so times never collide.
create table tick.quote as
with expanded as (
    select
        sym,
        day,
        r,
        day_start,
        slot,
        nq,
        (slot // 2) // nq as qslot,
        price,
        unnest(range(nq)) as q
    from _trade_plan
),
priced as (
    select
        sym,
        day_start + r * slot + q * qslot + (hash(sym, day, r, q, 'qt') % qslot)::bigint as time,
        price + (hash(sym, day, r, q, 'qm') % 3)::bigint - 1 as mid,
        1 + (hash(sym, day, r, q, 'spr') % 5)::bigint as spread,
        (100 + (hash(sym, 'liq') % 301)::bigint) + (hash(sym, day, r, q, 'asksz') % 101)::bigint - 50 as asked
    from expanded
)
select
    sym,
    time,
    mid - (spread // 2) as bid,
    mid - (spread // 2) + spread as ask,
    asked
from priced
order by sym, time;

drop table _trade_plan;
