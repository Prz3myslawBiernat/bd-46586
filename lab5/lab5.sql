
--cz1 DDL

-- 1.
CREATE TABLE recenzje (
    id              SERIAL PRIMARY KEY,
    produkt_id      INTEGER NOT NULL REFERENCES produkty(id),
    klient_id       INTEGER NOT NULL REFERENCES klienci(id),
    ocena           INTEGER NOT NULL,
    tresc           VARCHAR(500)
);

-- 2. 
ALTER TABLE recenzje
    ADD CONSTRAINT chk_recenzje_ocena CHECK (ocena BETWEEN 1 AND 5);

-- 3. 
ALTER TABLE recenzje
    ADD CONSTRAINT uq_recenzje_klient_produkt UNIQUE (klient_id, produkt_id);

-- 4.
--4.1
ALTER TABLE recenzje
    ADD COLUMN data_dodania DATE NOT NULL DEFAULT CURRENT_DATE;

--4.2
ALTER TABLE recenzje
    ALTER COLUMN tresc TYPE TEXT;

--4.3
ALTER TABLE recenzje
    RENAME COLUMN tresc TO komentarz;

-- 5.
--5.1
INSERT INTO recenzje (produkt_id, klient_id, ocena, komentarz)
VALUES (1, 1, 6, 'swietnie');
/*
ERROR:  new row for relation "recenzje" violates check constraint "chk_recenzje_ocena"
Failing row contains (1, 1, 1, 6, swietnie, 2026-11-30). 
SQL state: 23514
Detail: Failing row contains (1, 1, 1, 6, swietnie, 2026-11-30).
*/
--5.2
INSERT INTO recenzje (produkt_id, klient_id, ocena, komentarz)
VALUES (1, 1, 5, 'Świetny produkt, polecam!');
--poprawny wpis

--5.3
INSERT INTO recenzje (produkt_id, klient_id, ocena, komentarz)
VALUES (1, 1, 4, 'Zmieniłem zdanie, jednak 4');
/*
ERROR:  duplicate key value violates unique constraint "uq_recenzje_klient_produkt"
Key (klient_id, produkt_id)=(1, 1) already exists. 
SQL state: 23505
Detail: Key (klient_id, produkt_id)=(1, 1) already exists.
*/

-cz2 normalizacja

--Klienci
CREATE TABLE klienci_norm (
    id          SERIAL PRIMARY KEY,
    imie        VARCHAR(50) NOT NULL,
    nazwisko    VARCHAR(50) NOT NULL,
    email       VARCHAR(150) UNIQUE NOT NULL,
    miasto      VARCHAR(100)
);

--produkty
CREATE TABLE produkty_norm (
    id              SERIAL PRIMARY KEY,
    nazwa           VARCHAR(150) NOT NULL,
    cena            NUMERIC(10,2) NOT NULL,
    CONSTRAINT uq_produkt_nazwa_cena UNIQUE (nazwa, cena)
);

--fakt sprzedazy
CREATE TABLE sprzedaz_norm (
    id              SERIAL PRIMARY KEY,
    klient_id       INTEGER NOT NULL REFERENCES klienci_norm(id),
    produkt_id      INTEGER NOT NULL REFERENCES produkty_norm(id),
    ilosc           INTEGER NOT NULL CHECK (ilosc > 0),
    data_sprzedazy  DATE NOT NULL
);


INSERT INTO klienci_norm (imie, nazwisko, email, miasto)
SELECT DISTINCT klient_imie, klient_nazwisko, klient_email, klient_miasto
FROM sprzedaz_flat;

INSERT INTO produkty_norm (nazwa, cena)
SELECT DISTINCT produkt_nazwa, produkt_cena
FROM sprzedaz_flat;

INSERT INTO sprzedaz_norm (klient_id, produkt_id, ilosc, data_sprzedazy)
SELECT kn.id, pn.id, sf.ilosc, sf.data_sprzedazy
FROM sprzedaz_flat sf
JOIN klienci_norm kn ON kn.email = sf.klient_email
JOIN produkty_norm pn ON pn.nazwa = sf.produkt_nazwa AND pn.cena = sf.produkt_cena;

SELECT COUNT(*) AS wiersze_zrodlowe FROM sprzedaz_flat;
SELECT COUNT(*) AS wiersze_po_migracji FROM sprzedaz_norm;
SELECT COUNT(*) AS unikalni_klienci FROM klienci_norm;
SELECT COUNT(*) AS unikalne_produkty FROM produkty_norm;

/* jakie anomalie eliminuje ten podział:
- Elimnacja nadmiarowości danych: Kazdy fakt (np. dane klienta, dane produktu) jest przechowywany dokładnie w jednym miejscu, co zapobiega powielaniu informacji.
- Uniknięcie anomali aktualizacji: Zmiana danych  klienta wymaga modyfikacji tylko w jednym rekordzie w tabeli klienci_norm.
- Uniknięcie anomali wstawiania: Mozliwe jest dodanie nowego klienta lub nowego produktu do bazy danych, zanim dojdzie do jakiejkolwiek sprzedazy.
- Uniknięcie anomali usuwania: Usunięcie historycznego wpisu o pojedynczej transakcji z tabeli sprzedaz_norm nie powoduje utraty informacji o danych kontaktowych klienta ani o oferowanym produkcie.
*/