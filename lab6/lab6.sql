--1
UPDATE produkty
SET ilosc_magazyn = ilosc_magazyn + 50
WHERE kategoria_id = 2;
-- Wynik zapytania:
-- UPDATE 6
-- Query returned successfully in 54 msec.


--2
DELETE FROM pozycje_zamowien pz
USING zamowienia z
WHERE pz.zamowienie_id = z.id
AND pz.ilosc = 1
AND z.data_zamowienia < CURRENT_DATE - INTERVAL '180 days';
-- Wynik zapytania:
--DELETE 0
--Query returned successfully in 41 msec.


--3
BEGIN;
INSERT INTO zamowienia(klient_id, pracownik_id) VALUES
(10, 15);
INSERT INTO pozycje_zamowien(zamowienie_id, produkt_id, ilosc, cena_jednostkowa) VALUES
((SELECT id FROM zamowienia ORDER BY id DESC LIMIT 1), 5, 3, 20.43),
((SELECT id FROM zamowienia ORDER BY id DESC LIMIT 1), 2, 10, 317.86);
COMMIT;
-- Wynik zapytania:
--COMMIT
--Query returned successfully in 73 msec.


--4
SELECT k.id, k.imie FROM klienci k
RIGHT JOIN zamowienia z ON z.klient_id = k.id; 
DELETE FROM klienci k 
WHERE k.id = 36;
-- Wynik zapytania:
--ERROR:  update or delete on table "klienci" violates foreign key constraint "zamowienia_klient_id_fkey" on table "zamowienia"
--Key (id)=(36) is still referenced from table "zamowienia". 
--SQL state: 23503
--Detail: Key (id)=(36) is still referenced from table "zamowienia".
--WYJAŚNIENIE: Baza odrzuciła polecenie, ponieważ tabela "zamowienia" posiada klucz obcy 
-- wskazujący na usuwanego klienta, a domyślna reguła (NO ACTION) zabrania usunięcia 
-- rekordu nadrzędnego

--5
CREATE TABLE produkty_test(
    id SERIAL PRIMARY KEY,
    nazwa VARCHAR(50) 
);

CREATE TABLE owner1(
    id SERIAL PRIMARY KEY,
    produkt_id INTEGER REFERENCES produkty_test(id) ON DELETE CASCADE
);

CREATE TABLE owner2(
    id SERIAL PRIMARY KEY,
    produkt_id INTEGER REFERENCES produkty_test(id) ON DELETE SET NULL
);

INSERT INTO produkty_test(nazwa) VALUES
    ('produkt_wlasciciela1'),
    ('produkt_wlasciciela2');

INSERT INTO owner1(produkt_id) VALUES (1);
INSERT INTO owner2(produkt_id) VALUES (2);
DELETE FROM produkty_test;
--wynik jako ss

--6
UPDATE zamowienia
SET status = 'w realizacji'
WHERE status = 'nowe'
AND data_zamowienia < CURRENT_DATE - INTERVAL '7 days';
-- Wynik zapytania:
--UPDATE 210
--Query returned successfully in 48 msec.

--7
DELETE FROM pozycje_zamowien pz
USING produkty pr
WHERE pz.produkt_id = pr.id
AND pr.ilosc_magazyn < 5;
--wyjasnienie: 
--Usuwanie historii sprzedaży na podstawie bieżącego stanu magazynu jest niebezpieczne, 
--ponieważ bezpowrotnie niszczy archiwum transakcji i uniemożliwia rzetelną inwentaryzację.

--8
--Poprawna transakcja a 
BEGIN;
INSERT INTO zamowienia (klient_id, pracownik_id, status) VALUES (3, 1, 'nowe');
INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa) 
VALUES (currval('zamowienia_id_seq'), 5, 3, 120.00);
COMMIT; 
--Transakcja z błędemFK  b
BEGIN;
INSERT INTO zamowienia (klient_id, pracownik_id, status) VALUES (4, 1, 'nowe');
INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa) 
VALUES (currval('zamowienia_id_seq'), 99999, 1, 50.00);
ROLLBACK; 

-- PORÓWNANIE: Po wariancie A zamówienie i jego pozycje istnieją w bazie. 
-- Po wariancie B, mimo poprawnego dodania nagłówka zamówienia w pierwszym kroku, 
-- cała transakcja została wycofana i zamówienie nie pojawiło się w tabeli "zamowienia".