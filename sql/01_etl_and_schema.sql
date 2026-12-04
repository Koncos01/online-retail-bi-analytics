
/* Létrehozom a nyers fájlhoz a táblát */

CREATE TABLE raw_online_retail (
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description TEXT,
    Quantity INT,
    InvoiceDate VARCHAR(30), 
    UnitPrice DECIMAL(10,2),
    CustomerID VARCHAR(20),
    Country VARCHAR(50)
);



select * from raw_online_retail;


LOAD DATA INFILE 'C:/programdata/mysql/mysql server 8.0/uploads/online_retail_II.csv'
INTO TABLE raw_online_retail
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

/* Voltak olyan helyek, ahol "Warning"-ot kaptam, erre ránéztem. Itt például a Unitprice 0.00 volt, de ez nem baj, mert később ki lesz szűrve */

SELECT * FROM raw_online_retail 
LIMIT 1 OFFSET 62299;

/* Létrehozok egy megtisztított táblát, hogy ne legyen benne sztornó számla és null értékek */
CREATE TABLE Retail_Table AS
SELECT *
FROM raw_online_retail
WHERE CustomerID IS NOT NULL 
  AND CustomerID != ''
  AND UnitPrice > 0
  AND Quantity > 0
  AND InvoiceNo NOT LIKE 'C%';  
  
  select count(*)
 from retail_table; /*805531 sornyi érték */
 
  /* Rekordok vizsgálata, mit szűrtem ki, miből mennyi, mi mennyit torzított */
  select case
 when INVOICENO like 'C%' then '1 Sztornó számla'
 when CustomerID is null or  CustomerID = '' then '2 Hiányzó CustomerID'
   WHEN UnitPrice <= 0                        THEN '3 Nulla/negatív egységár'
    WHEN Quantity <= 0                         THEN '4 Nulla/negatív mennyiség'
    ELSE '5 Megtartott'
  END AS ok,
  COUNT(*) AS sorok,
  ROUND(SUM(Quantity * UnitPrice), 2) AS ertek
FROM raw_online_retail
GROUP BY ok
ORDER BY ok;

 /*kiugró értékek */
SELECT * FROM Retail_Table ORDER BY Quantity DESC LIMIT 20;
SELECT * FROM Retail_Table ORDER BY UnitPrice DESC LIMIT 20; -- UnitPrice-szal nincs baj, mivel ezek a termékek a riportban ki lesznek szűrve.
/* Quantity-ben találtam 2 kiugró értéket, megnéztem van-e hozzá sztornó számla */
select * from retail_talbe
where customerID = 12346; -- 541431-es számlaszám kiszűrése Queryben

select * from retail_cancelled
where customerID = 12346; 

select * from retail_table
where CustomerID = 16446;

select * from retail_cancelled
where customerID = 16446; -- 581483-as számlaszám kiszűrése Queryben

/* Mivel találtam sztornó számlát, ezeket a rekordokat törölni fogom */
 /* Termékek, amik torzítanak, mivel nem valódi termékek de szerepelnek és kódjuk is van,
 ezt később mjad Query-ben kezelem  */
SELECT StockCode, MAX(Description) AS leiras, COUNT(*) AS sorok,
       ROUND(SUM(Quantity * UnitPrice), 2) AS bevetel
FROM Retail_Table
WHERE StockCode NOT REGEXP '^[0-9]{5}'
GROUP BY StockCode
ORDER BY bevetel DESC;
  
  /* Sztornó számlákat sem hagyom el, ezért ezekből is csinálok egy táblát */
  Create Table retail_Cancelled as 
  select *
  from raw_online_retail
  where InvoiceNo like "C%";
  
  select COUNT(*) from retail_table; /* visszaellenőrzésképpen, hogy hány sorom van */  
  
  
  /* Dátumok átalakítása dátummá */
  
  alter table retail_table
  modify column InvoiceDATE datetime;
  
  alter table retail_cancelled
  modify column INVOICEDATE datetime;
  

  
  select * from retail_table;
  
  SELECT  
    COUNT(*) AS osszes_storno,
    COUNT(CustomerID) AS van_vevo_azonosito,
    COUNT(*) - COUNT(CustomerID) AS hianyzik_a_vevo
FROM retail_Cancelled; 


create table Customers (
CustomerID varchar(20) primary key,
Country varchar(50)
);


select * from retail_table;

/* Itt létrehozom a dimenzió táblákat. */

create table Products (
StockCode varchar(20) Primary key,
Description TEXT
);

Create table countries (
CountryID  int auto_increment primary key,
Country varchar(50)
);

CREATE TABLE Orders (
    InvoiceNo VARCHAR(20) PRIMARY KEY,
    CustomerID VARCHAR(20),
    InvoiceDate DATETIME,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
    );
    
    CREATE TABLE Orderitems (
    OrderITEMID INT AUTO_INCREMENT PRIMARY KEY,
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Quantity INT,
    UnitPrice DECIMAL(10,2),
    FOREIGN KEY (InvoiceNo) REFERENCES Orders(InvoiceNo),
    FOREIGN KEY (StockCode) REFERENCES Products(StockCode)
);


/* betöltöm a táblákba az adatokat */

/* Azért kell a max és group by függvény, hogy egyedi azonosító legyen a CustomerID, a distinct-tel keletkezhetnek anomáliak
pl. ugyanaz a Customer, csak elköltözött */

INSERT INTO Customers (CustomerID, Country)
SELECT  CustomerID, max(Country)
FROM Retail_Table
group by CustomerID;


/* Itt is ugyanaz, anomáliák elkerülése végett */

INSERT INTO Products (StockCode, Description)
SELECT StockCode, MAX(Description)
FROM Retail_Table
GROUP BY StockCode;

/* Fejlécek tábla */

INSERT INTO Orders (InvoiceNo, CustomerID, InvoiceDate)
SELECT 
    InvoiceNo, 
    MAX(CustomerID), 
    MAX(InvoiceDate)
FROM Retail_Table
GROUP BY InvoiceNo;

/* Tétel tábla */

INSERT INTO OrderITEMS (InvoiceNo, StockCode, Quantity, UnitPrice)
SELECT InvoiceNo, StockCode, Quantity, UnitPrice
FROM Retail_Table;

INSERT INTO Countries (Country)
SELECT DISTINCT Country
FROM Retail_Table
WHERE Country IS NOT NULL AND Country != "";


/* Végig nézem a betöltött táblák adatait */
select * from customers;

select count(*)
from Customers
where customerID like "%.0%";


/* Itt ebből észre is vettem, hogy a CustomerID-ban szerepel a végén egy .0 jelző, ezt ki is töröltem */

SET SQL_SAFE_UPDATES = 0;
set foreign_key_checks = 0;

UPDATE Retail_Table 
SET CustomerID = REPLACE(CustomerID, ".0", "")
WHERE CustomerID LIKE "%.0";


UPDATE Customers 
SET CustomerID = REPLACE(CustomerID, ".0", "")
WHERE CustomerID LIKE "%.0";


UPDATE Orders 
SET CustomerID = REPLACE(CustomerID, '.0', '')
WHERE CustomerID LIKE "%.0";

update retail_cancelled
set CustomerID = Replace(CustomerID, ".0", "")
Where CustomerID like "%.0";
  
  
  SET SQL_SAFE_UPDATES = 1;
set foreign_key_checks = 1;






alter table Customers 
add column countryID int;


  SET SQL_SAFE_UPDATES = 0;

UPDATE customers c
JOIN countries co ON c.Country = co.Country
SET c.CountryID = co.CountryID;

/* Kitörlöm a régi Country oszlopot */
ALTER TABLE customers 
DROP COLUMN Country;

/* Idegen kulcs (Foreign Key) megszorítás beállítása */
ALTER TABLE customers
ADD CONSTRAINT fk_customers_countries
FOREIGN KEY (CountryID) REFERENCES countries(CountryID);

set SQL_safe_updates = 1;


/* Megvagyok az adatok betöltésével, szétzedésével és tisztításával, innen kezdem az elemzéseket. */

-- 1.-nek egy vevői szegmentációt szeretnék.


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
-- having totalrevenue = 0 --> ezzel megnéztem, hogy van-e olyan termék, aminek a bevétele 0 volt.

select * from v_product_performance;


