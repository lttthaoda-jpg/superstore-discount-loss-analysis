/* Quy ước chung:
   - Tiền tệ: USD (giả định, dữ liệu gốc không ghi đơn vị)
   - Đơn lãi: Profit > 0 | Đơn lỗ: Profit < 0 | Profit = 0 không tính vào cả hai
 */
use [retail sales 2]
go
/*1. Lợi nhuận theo khu vực: Central thấp nhất trong 4 khu vực */
select
    Region,
    count(*)                                                         as SoDong,
    cast(sum(Sales)  as decimal(18,2))                               as "Doanh số (USD)",
    cast(sum(Profit) as decimal(18,2))                               as "Lợi nhuận (USD)",
    cast(sum(Profit) * 100.0 / nullif(sum(Sales), 0)  as decimal(5,2)) as "Biên lợi nhuận (%)",
    cast(sum(Profit) * 100.0 / sum(sum(Profit)) over () as decimal(5,1)) as "Tỷ trọng LN (%)"
from dbo.Orders
group by Region
order by sum(Profit) desc;

/*2. Toàn công ty: các đơn lỗ ăn mất bao nhiêu % lãi của các đơn có lãi */
select
    cast(sum(case when Profit > 0 then Profit end)       as decimal(18,2)) as "Tổng lãi (USD)",
    cast(abs(sum(case when Profit < 0 then Profit end))  as decimal(18,2)) as "Tổng lỗ (USD)",
    sum(case when Profit < 0 then 1 else 0 end)                            as "Số dòng lỗ",
    cast(sum(case when Profit < 0 then 1 else 0 end) * 100.0 / count(*)
         as decimal(5,2))                                                  as "% dòng lỗ",
    cast(abs(sum(case when Profit < 0 then Profit end)) * 100.0
         / nullif(sum(case when Profit > 0 then Profit end), 0)
         as decimal(5,2))                                                  as "Tỷ lệ lỗ/lãi (%)"
from dbo.Orders;

/* 3. Khu vực nào chịu lỗ nặng nhất?*/
select
    Region,
    count(*)                                                    as "Số dòng lỗ",
    cast(abs(sum(Profit)) as decimal(18,2))                     as "Tổng lỗ (USD)",
    cast(abs(sum(Profit)) * 100.0
         / sum(abs(sum(Profit))) over () as decimal(5,1))       as "Tỷ trọng trong tổng lỗ (%)"
from dbo.Orders
where Profit < 0
group by Region
order by sum(Profit);          

/* 4. Tỷ lệ lỗ/lãi theo khu vực */
select
    Region,
    cast(sum(case when Profit > 0 then Profit end)      as decimal(18,2)) as "Tổng lãi (USD)",
    cast(abs(sum(case when Profit < 0 then Profit end)) as decimal(18,2)) as "Tổng lỗ (USD)",
    cast(abs(sum(case when Profit < 0 then Profit end)) * 100.0
         / nullif(sum(case when Profit > 0 then Profit end), 0)
         as decimal(6,2))                                                 as "Tỷ lệ lỗ/lãi (%)"
from dbo.Orders
group by Region
order by "Tỷ lệ lỗ/lãi (%)" desc;

/* 5. Central: tỷ lệ lỗ/lãi theo Category */
with CTE as
(
    select *
    from dbo.Orders
    where Region = 'Central'
)
select
    Category,
    count(*)                                                              as SoDong,
    cast(sum(case when Profit > 0 then Profit end)      as decimal(18,2)) as "Tổng lãi (USD)",
    cast(abs(sum(case when Profit < 0 then Profit end)) as decimal(18,2)) as "Tổng lỗ (USD)",
    cast(abs(sum(case when Profit < 0 then Profit end)) * 100.0
         / nullif(sum(case when Profit > 0 then Profit end), 0)
         as decimal(6,2))                                                 as "Tỷ lệ lỗ/lãi (%)",
    cast(sum(case when Profit < 0 then 1 else 0 end) * 100.0 / count(*)
         as decimal(5,2))                                                 as "% dòng lỗ"
from CTE
group by Category
order by "Tỷ lệ lỗ/lãi (%)" desc;

/* 6. Mức giảm giá theo Sub-Category: tìm ngưỡng giảm giá an toàn */
select
    Category,
    Sub_Category,
    cast(Discount as decimal(4,2))                                         as Discount,
    count(*)                                                               as SoDong,
    case when count(*) >= 30 then 'Có' else 'Không' end                    as "Đủ mẫu (>=30)",
    cast(sum(case when Profit < 0 then 1 else 0 end) * 100.0 / count(*)
         as decimal(5,2))                                                  as "% dòng lỗ",
    cast(sum(Profit) as decimal(18,2))                                     as "Tổng lợi nhuận (USD)",
    cast(sum(Profit) * 100.0 / nullif(sum(Sales), 0) as decimal(6,2))      as "Biên lợi nhuận (%)"
from dbo.Orders
group by Category, Sub_Category, cast(Discount as decimal(4,2))
order by Category, Sub_Category, Discount;

/* 7. Mức giảm giá theo khu vực: Central có giảm sâu hơn không? */
select
    Region,
    count(*)                                                               as SoDong,
    cast(avg(Discount) as decimal(5,3))                                    as "Discount TB",
    cast(sum(case when Discount > 0   then 1 else 0 end) * 100.0 / count(*)
         as decimal(5,2))                                                  as "% dòng có giảm giá",
    cast(sum(case when Discount >= 0.3 then 1 else 0 end) * 100.0 / count(*)
         as decimal(5,2))                                                  as "% dòng giảm >= 30%",
    cast(sum(case when Profit < 0 then 1 else 0 end) * 100.0 / count(*)
         as decimal(5,2))                                                  as "% dòng lỗ"
from dbo.Orders
group by Region
order by "Discount TB" desc;
