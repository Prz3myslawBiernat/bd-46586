--1
SELECT nazwa, cena 
FROM produkty 
WHERE cena > 200 
ORDER BY cena DESC;
--2
SELECT imie, nazwisko, miasto 
FROM klienci 
WHERE miasto IN ('Wroclaw', 'Poznan');
--3
SELECT nazwa, cena 
FROM produkty 
ORDER BY cena ASC 
LIMIT 10;
--4
SELECT * 
FROM zamowienia 
WHERE status = 'anulowane' 
ORDER BY data_zamowienia DESC;
--5
SELECT * 
FROM produkty 
WHERE nazwa LIKE 'P%';
--6
SELECT * 
FROM produkty 
WHERE ilosc_magazyn < 5;
--7
SELECT * 
FROM klienci 
WHERE data_rejestracji > CURRENT_DATE - INTERVAL '500 days';
--8
(SELECT nazwa, cena, 'Najdroższy' AS kategoria_cenowa FROM produkty ORDER BY cena DESC LIMIT 5)
UNION ALL
(SELECT nazwa, cena, 'Najtańszy' AS kategoria_cenowa FROM produkty ORDER BY cena ASC LIMIT 5);
--9
SELECT * 
FROM produkty 
WHERE data_dodania >= CURRENT_DATE - INTERVAL '30 days';
--10
SELECT DISTINCT miasto 
FROM klienci 
WHERE miasto IS NOT NULL;
--11
SELECT nazwisko AS oryginal, UPPER(nazwisko) AS wielkie_litery 
FROM klienci;
--12
SELECT * 
FROM produkty 
WHERE ROUND(cena) BETWEEN 90 AND 110;
--13
SELECT * 
FROM klienci 
WHERE nazwisko LIKE '%ski' OR imie LIKE 'A%';
--14
SELECT * 
FROM zamowienia 
ORDER BY data_zamowienia ASC 
LIMIT 5;
--15
SELECT * 
FROM produkty 
WHERE cena NOT BETWEEN 100 AND 300;
--16
SELECT nazwa, (CURRENT_DATE - data_dodania) AS dni_od_dodania 
FROM produkty 
ORDER BY dni_od_dodania DESC;