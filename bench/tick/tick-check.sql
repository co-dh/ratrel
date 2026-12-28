-- Checks for schema tick; each check query returns 0 rows when all is well.

-- Check 1: row counts, halted share (3%), and quote-to-trade ratio (~5:1).
with stats as (
    select
        (select count(*) from tick.sym) as n_sym,
        (select count(*) from tick.sector) as n_sector,
        (select count(*) from tick.stock) as n_stock,
        (select count(*) filter (where halted = 1) from tick.stock) as n_halted,
        (select count(*) filter (where halted not in (0, 1)) from tick.stock) as bad_halted,
        (select count(*) from tick.trade) as n_trade,
        (select count(*) from tick.quote) as n_quote
)
select 'count_or_ratio' as check_name, issue, detail from (
    select 'sym_count' as issue, n_sym::varchar as detail from stats where n_sym <> 500
    union all select 'sector_count', n_sector::varchar from stats where n_sector <> 11
    union all select 'stock_count', n_stock::varchar from stats where n_stock <> 500
    union all select 'halted_count', n_halted::varchar from stats where n_halted <> 15
    union all select 'bad_halted_flag', bad_halted::varchar from stats where bad_halted > 0
    union all select 'trade_count', n_trade::varchar from stats
      where case when getvariable('trades') is not null then n_trade <> getvariable('trades')::bigint else n_trade = 0 end
    union all select 'quote_trade_ratio', round(n_quote::double / n_trade, 3)::varchar from stats
      where n_trade = 0 or n_quote::double / n_trade not between 4.5 and 5.5
);

-- Check 2: every dictionary code and foreign key must exist in its table.
select 'missing_fk' as check_name, fk, bad_rows from (
    select 'stock.sym' as fk, count(*) as bad_rows from tick.stock where sym not between 0 and (select count(*) - 1 from tick.sym)
    union all select 'stock.sector', count(*) from tick.stock where sector not between 0 and (select count(*) - 1 from tick.sector)
    union all select 'trade.sym', count(*) from tick.trade t left join tick.stock s on t.sym = s.sym where s.sym is null
    union all select 'quote.sym', count(*) from tick.quote q left join tick.stock s on q.sym = s.sym where s.sym is null
) where bad_rows > 0;

-- Check 3: primary keys must be unique and both dictionaries must be strictly ascending.
select 'dup_pk_or_dict' as check_name, tbl, bad_rows from (
    select 'stock.sym' as tbl, count(*) as bad_rows from (select 1 from tick.stock group by sym having count(*) > 1)
    union all select 'trade.(sym,time)', count(*) from (select 1 from tick.trade group by sym, time having count(*) > 1)
    union all select 'quote.(sym,time)', count(*) from (select 1 from tick.quote group by sym, time having count(*) > 1)
    union all select 'sym_dict_order', count(*) from (select text, lag(text) over (order by rowid) as prev from tick.sym) where text <= prev
    union all select 'sector_dict_order', count(*) from (select text, lag(text) over (order by rowid) as prev from tick.sector) where text <= prev
) where bad_rows > 0;

-- Check 4: bid < ask, positive prices/sizes, trading hours, and small price steps.
with win as (
    select
        epoch_ns(timestamp '2024-01-02 09:30:00') as d0_lo,
        epoch_ns(timestamp '2024-01-02 16:00:00') as d0_hi,
        epoch_ns(timestamp '2024-01-03 09:30:00') as d1_lo,
        epoch_ns(timestamp '2024-01-03 16:00:00') as d1_hi
)
select 'value_invariant' as check_name, issue, bad_rows from (
    select 'quote_bid_ge_ask' as issue, count(*) as bad_rows from tick.quote where bid >= ask
    union all select 'quote_nonpos_bid_or_asked', count(*) from tick.quote where bid <= 0 or asked <= 0
    union all select 'trade_nonpos_price_or_size', count(*) from tick.trade where price <= 0 or size <= 0
    union all select 'trade_outside_hours', count(*) from tick.trade, win
      where not ((time >= d0_lo and time < d0_hi) or (time >= d1_lo and time < d1_hi))
    union all select 'quote_outside_hours', count(*) from tick.quote, win
      where not ((time >= d0_lo and time < d0_hi) or (time >= d1_lo and time < d1_hi))
    union all select 'trade_big_price_step', count(*)
      from (select abs(price - lag(price) over (partition by sym order by time)) as diff from tick.trade)
      where diff > 5
) where bad_rows > 0;

-- Check 5: stock stored by sym; trade and quote stored by sym, then time.
select 'storage_order' as check_name, tbl, inversions from (
    select 'stock.(sym)' as tbl, count(*) as inversions
    from (select sym, lag(sym) over (order by rowid) as prev from tick.stock)
    where sym < prev
    union all
    select 'trade.(sym,time)', count(*)
    from (select sym, time, lag(sym) over (order by rowid) as ps, lag(time) over (order by rowid) as pt from tick.trade)
    where sym < ps or (sym = ps and time < pt)
    union all
    select 'quote.(sym,time)', count(*)
    from (select sym, time, lag(sym) over (order by rowid) as ps, lag(time) over (order by rowid) as pt from tick.quote)
    where sym < ps or (sym = ps and time < pt)
) where inversions > 0;

-- Report: share of rows held by the ten most active symbols.
with ranked as (
    select 'trade.sym' as table_col, count(*) as cnt,
           row_number() over (order by count(*) desc, sym) as rk,
           sum(count(*)) over () as total_rows
    from tick.trade group by sym
    union all
    select 'quote.sym', count(*),
           row_number() over (order by count(*) desc, sym),
           sum(count(*)) over ()
    from tick.quote group by sym
)
select table_col,
       round(100.0 * max(case when rk = 1 then cnt else 0 end) / max(total_rows), 2) as top1_pct,
       sum(case when rk <= 10 then cnt else 0 end) as top10_rows,
       max(total_rows) as total_rows,
       round(100.0 * sum(case when rk <= 10 then cnt else 0 end) / max(total_rows), 2) as top10_pct
from ranked
group by table_col
order by table_col;
