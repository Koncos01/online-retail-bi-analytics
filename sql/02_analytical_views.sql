 -- create view customer_rfm as (
 create view V_customer_rfm as (
 with base as (
select c.customerID,
co.Country,
max(o.invoicedate) as LastPurchaseDate,
datediff((
select max(invoicedate) from orders), max(o.invoicedate)) as Recencydays,
Count(DISTINCT o.invoiceno) as Frequency,
sum(oi.unitprice * oi.Quantity) as Money_Value
	from customers c
    join countries co on c.CountryID = co.CountryID 
    join orders o on  c.CustomerID = o.CustomerID
    join orderitems oi on o.InvoiceNo = oi.InvoiceNO
    group by c.CustomerID, co.Country
    order by Recencydays asc, Frequency desc, Money_value desc
    ),
    rfm_score as (
    select 
    NTILE(5) over (order by Recencydays desc) as R_score,
    NTILe(5) over (order by Frequency asc) as F_score,
    Ntile(5) over (order by Money_value asc) as M_score
from base
)
Select *,
CONCAT(R_SCORE, F_SCORE, M_SCORE) as RFM_SCORE
from rfm_score);
    
 --   order by LastpurchaseDate desc;  --> kellett, hogy megnézzem melyik az utolsó dátum, a datediff függvényemhez. 2011.12.09 12:50-es az utolsó.
 
 select * from v_customer_rfm;

 
-- 2. Létrehozok egy teljes táblát, amit majd Power BI-on belül is lehet kezelni 1:N kapcsolattal és soronként leszámolja az összegeket.
 
create view v_order_details as (
select
oi.InvoiceNo,
o.InvoiceDate,
o.CustomerID,
oi.StockCode,
oi.Quantity,
oi.UnitPrice,
Round(oi.UnitPrice * oi.Quantity, 2) as Totalvalue
from orderitems as oi
join orders as o
on oi.InvoiceNo = o.InvoiceNO);

select * 
from v_order_details;

-- 3. országonkénti eladások száma, befolyt bevétel, vevők száma


create view v_sales_by_country as (
select 
co.Country,
count(DISTINCT c.CustomerID) as TotalCustomers,
count(DISTINCT o.InvoiceNO) as TotalOrders,
Round(SUM(oi.UnitPrice * Oi.Quantity), 2) as TotalRevenue
from countries co
join Customers c on co.CountryID = c.CountryID
join orders  o on c.CustomerID = o.CustomerID
join orderitems oi on o.InvoiceNO = oi.invoiceNO
group by country
order by TotalRevenue desc, TotalOrders desc, TotalCustomers desc);

select *
from v_sales_by_country;


-- 4. Product rangsor.

select * from products;


create view v_Product_performance as
select
p.stockcode,
p.description,
Sum(oi.Quantity) as TotalQuantitySold,
count(Distinct o.InvoiceNo) as TotalOrders,
round(sum(oi.Quantity * oi.UnitPrice), 2) as TotalRevenue
from products p
join orderitems oi on p.stockcode = oi.stockcode
join orders o on oi.InvoiceNo = o.Invoiceno
group by p.stockcode;
-- having totalrevenue = 0 --> ezzel megnéztem, hogy van-e olyan termék, aminek a bevétele 0 volt
