--1
SELECT z.id AS zamowienie_id, z.data_zamowienia, z.status, k.imie, k.nazwisko
FROM zamowienia z
JOIN klienci k ON z.klient_id = k.id;
--2
SELECT k.nazwa AS kategoria, ROUND(AVG(p.cena), 2) AS srednia_cena
FROM kategorie k
JOIN produkty p ON p.kategoria_id = k.id
GROUP BY k.id, k.nazwa;
--3
SELECT k.id, k.imie, k.nazwisko, SUM(pz.ilosc * pz.cena_jednostkowa) AS laczna_kwota
FROM klienci k
JOIN zamowienia z ON z.klient_id = k.id
JOIN pozycje_zamowien pz ON pz.zamowienie_id = z.id
GROUP BY k.id, k.imie, k.nazwisko
ORDER BY laczna_kwota DESC
LIMIT 5;
--4
SELECT k.nazwa, COUNT(p.id) AS liczba_produktow
FROM kategorie k
JOIN produkty p ON p.kategoria_id = k.id
GROUP BY k.id, k.nazwa
HAVING COUNT(p.id) > 5;
--5
SELECT p.id, p.nazwa
FROM produkty p
LEFT JOIN pozycje_zamowien pz ON pz.produkt_id = p.id
WHERE pz.id IS NULL;
--6
SELECT status, COUNT(*) AS liczba_zamowien
FROM zamowienia
GROUP BY status;
--7
SELECT pr.id, pr.imie, pr.nazwisko, COUNT(z.id) AS liczba_zamowien
FROM pracownicy pr
JOIN zamowienia z ON z.pracownik_id = pr.id
GROUP BY pr.id, pr.imie, pr.nazwisko
ORDER BY liczba_zamowien DESC
LIMIT 1;
--8
SELECT k.id, k.imie, k.nazwisko, COUNT(z.id) AS liczba_zamowien
FROM klienci k
LEFT JOIN zamowienia z ON z.klient_id = k.id
GROUP BY k.id, k.imie, k.nazwisko
ORDER BY liczba_zamowien DESC;
--9
SELECT k.id, k.nazwa, SUM(pz.ilosc * pz.cena_jednostkowa) AS sprzedaz_calkowita
FROM kategorie k
JOIN produkty p ON p.kategoria_id = k.id
JOIN pozycje_zamowien pz ON pz.produkt_id = p.id
GROUP BY k.id, k.nazwa
ORDER BY sprzedaz_calkowita DESC
LIMIT 5;
--10
SELECT p.id, p.nazwa, p.cena, p.kategoria_id
FROM produkty p
WHERE p.cena > (
    SELECT AVG(p2.cena)
    FROM produkty p2
    WHERE p2.kategoria_id = p.kategoria_id
);
--11
SELECT k.id, k.imie, k.nazwisko
FROM klienci k
LEFT JOIN zamowienia z ON z.klient_id = k.id
WHERE z.id IS NULL;
--12
SELECT k.id, k.nazwa, SUM(pz.ilosc) AS sprzedane_sztuki
FROM kategorie k
JOIN produkty p ON p.kategoria_id = k.id
JOIN pozycje_zamowien pz ON pz.produkt_id = p.id
GROUP BY k.id, k.nazwa;
--13
SELECT pr.id, pr.imie, pr.nazwisko, COUNT(z.id) AS liczba_zamowien
FROM pracownicy pr
LEFT JOIN zamowienia z ON z.pracownik_id = pr.id
GROUP BY pr.id, pr.imie, pr.nazwisko
HAVING COUNT(z.id) < (
    SELECT AVG(zam_count) 
    FROM (
        SELECT COUNT(z2.id) AS zam_count
        FROM pracownicy pr2
        LEFT JOIN zamowienia z2 ON z2.pracownik_id = pr2.id
        GROUP BY pr2.id
    ) srednie_pracownikow
);
--14
SELECT p.id, p.nazwa, COUNT(pz.id) AS liczba_wystapien
FROM produkty p
JOIN pozycje_zamowien pz ON pz.produkt_id = p.id
GROUP BY p.id, p.nazwa
ORDER BY liczba_wystapien DESC
LIMIT 3;