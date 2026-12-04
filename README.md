# Online Retail End-to-End BI & Data Analytics

## Áttekintés
A projekt egy több mint 800 000 tranzakciós rekordot tartalmazó e-kereskedelmi adathalmaz feldolgozását, relációs adatbázisba szervezését és üzleti intelligencia alapú elemzését mutatja be. A munkafolyamat a nyers CSV fájl betöltésétől és MySQL-ben történő tisztításától kezdve a normalizált adatbázis-struktúra kialakításán és az analitikai nézeteken át egy 5 oldalas, interaktív Power BI riportig terjed.

[Élő Power BI riport megtekintése](https://app.powerbi.com/view?r=eyJrIjoiOTkzMTU5N2ItZTRhMi00YWU3LWJkZDktNTVkOTYxZGJlNTZiIiwidCI6IjU3MDcwMmQ0LTAxMDctNGEzOS1hOWQ1LTc0N2Y4Yjk3YWU5MSIsImMiOjh9)

---

## Technológiák és eszközök
* **MySQL 8.0:** Tömeges adatbetöltés (`LOAD DATA INFILE`), adatvalidáció és tisztítás, 3NF relációs séma tervezése (elsődleges és idegen kulcsok), analitikai nézetek (`VIEW`) és ablakfüggvények (`NTILE`).
* **Power BI & Power Query (M):** Csillagséma alapú adatmodellezés, dinamikus dátumtábla (`CALENDAR`), könyvjelzők és oldalak közötti szűrések.
* **DAX:** Időintelligencia függvények (`SAMEPERIODLASTYEAR`, `TOTALMTD`, `DATEADD`), dinamikus RFM vevőszegmentáció, Pareto-elvű ABC termékkategorizálás és rangsorolás (`RANKX`).

---

## Adatfeldolgozás és adatbázis-architektúra (MySQL)

### 1. Adattisztítás és validáció
A nyers `online_retail_II` állomány betöltése után az alábbi adatminőségi szabályok mentén szűrtem és javítottam az adatokat:
* **Sztornó és érvénytelen tételek:** A `'C'` előtaggal rendelkező sztornó számlákat külön `retail_cancelled` táblába gyűjtöttem a visszakereshetőség érdekében. Kiszűrtem a hiányzó `CustomerID`-val, valamint a nulla vagy negatív egységárral és mennyiséggel szereplő sorokat, így **805 531 érvényes tranzakciós rekord** maradt.
* **Kiugró értékek és technikai kódok:** Azonosítottam és eltávolítottam a szélsőséges mennyiségi kiugrásokat (amelyekhez azonnali sztornó számla tartozott), továbbá a nem valódi termékeket jelölő tételeket, például a postaköltséget vagy manuális korrekciókat (`StockCode NOT REGEXP '^[0-9]{5}'`).
* **Formátumok egységesítése:** A `CustomerID` mezőkből töröltem a lebegőpontos konverzióból maradt `.0` utótagokat, a dátummezőket pedig `DATETIME` típusra alakítottam.

### 2. Relációs séma (ER Diagram)
A megtisztított állományt normalizált dimenzió- és ténytáblákba rendeztem (`countries`, `customers`, `products`, `orders`, `orderitems`) idegen kulcsos kapcsolatokkal. A riportolás és az adatok ellenőrzésének támogatására előkészített SQL nézeteket (`v_customer_rfm`, `v_order_details`, `v_sales_by_country`, `v_product_performance`) hoztam létre:

![Adatbázis ER Diagram](assets/06_er_diagram.jpg)

---

## A dashboard felépítése és főbb megállapítások

A Power BI riport öt tematikus oldalon keresztül vizsgálja a **2009. december 1. és 2011. december 9.** közötti időszakot (**36 592 rendelés**, összesen **£17,19M** árbevétel):

1. **Számlarészletező:** Tranzakciószintű keresőfelület számlaszám, vevőazonosító, ország és termékkód szerinti szűrési lehetőségekkel.
2. **Bevétel alakulása:** Havi és előző évhez viszonyított (YoY) bevételi trendek, valamint havi változásokat (MoM) szemléltető vízesés-diagram.
   * *Megállapítás:* Az eladások erős szezonalitást követnek, az éves csúcsok minden évben **szeptember és november** közé esnek az év végi ünnepi időszak előtti rendelések miatt.
3. **Termék elemzés (ABC analízis):** A 30 legnagyobb bevételt hozó és legtöbbször eladott termék rangsora, kiegészítve a **4 619 aktív termék** Pareto-elvű ABC besorolásával.
   * *Megállapítás:* Az **A kategóriás** termékek adják a teljes árbevétel **78,25%-át** (£13,45M), a B kategória 14,96%-ot, míg a C kategória 6,78%-ot tesz ki.
4. **Vevői elemzés (RFM szegmentáció):** Az **5 852 egyedi vásárló** viselkedésének elemzése (átlagosan **£2
