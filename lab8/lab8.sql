--1
CREATE TABLE kategorie (
    id              SERIAL PRIMARY KEY,
    nazwa           VARCHAR(100) NOT NULL,
    opis            TEXT
);

CREATE TABLE klienci (
    id                  SERIAL PRIMARY KEY,
    imie                VARCHAR(50) NOT NULL,
    nazwisko            VARCHAR(50) NOT NULL,
    email               VARCHAR(150) UNIQUE NOT NULL,
    data_rejestracji    DATE NOT NULL DEFAULT CURRENT_DATE,
    miasto              VARCHAR(100)
);

CREATE TABLE pracownicy (
    id                  SERIAL PRIMARY KEY,
    imie                VARCHAR(50) NOT NULL,
    nazwisko            VARCHAR(50) NOT NULL,
    stanowisko          VARCHAR(100),
    data_zatrudnienia   DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE produkty (
    id              SERIAL PRIMARY KEY,
    nazwa           VARCHAR(150) NOT NULL,
    kategoria_id    INTEGER NOT NULL REFERENCES kategorie(id),
    cena            NUMERIC(10,2) NOT NULL CHECK (cena > 0),
    ilosc_magazyn   INTEGER NOT NULL DEFAULT 0,
    data_dodania    DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE zamowienia (
    id              SERIAL PRIMARY KEY,
    klient_id       INTEGER NOT NULL REFERENCES klienci(id),
    pracownik_id    INTEGER REFERENCES pracownicy(id),
    data_zamowienia DATE NOT NULL DEFAULT CURRENT_DATE,
    status          VARCHAR(20) NOT NULL DEFAULT 'nowe'
                    CHECK (status IN ('nowe','w realizacji','wyslane','zrealizowane','anulowane'))
);

CREATE TABLE pozycje_zamowien (
    id                  SERIAL PRIMARY KEY,
    zamowienie_id       INTEGER NOT NULL REFERENCES zamowienia(id) ON DELETE CASCADE,
    produkt_id          INTEGER NOT NULL REFERENCES produkty(id),
    ilosc               INTEGER NOT NULL CHECK (ilosc > 0),
    cena_jednostkowa    NUMERIC(10,2) NOT NULL
);


CREATE TABLE promocje (
    id              SERIAL PRIMARY KEY,
    nazwa           VARCHAR(100) NOT NULL,
    rabat_procent   NUMERIC(5,2) NOT NULL CHECK (rabat_procent > 0 AND rabat_procent <= 100),
    data_od         DATE NOT NULL,
    data_do         DATE NOT NULL,
    CHECK (data_do >= data_od)
);

CREATE TABLE produkty_promocje (
    produkt_id      INTEGER NOT NULL REFERENCES produkty(id),
    promocja_id     INTEGER NOT NULL REFERENCES promocje(id),
    PRIMARY KEY (produkt_id, promocja_id)
);

--2
INSERT INTO promocje (nazwa, rabat_procent, data_od, data_do) VALUES
    ('Black Friday',      20.00, '2026-11-27', '2026-11-30'),
    ('Wyprzedaz letnia',  15.00, '2026-06-01', '2026-06-30'),
    ('Start roku',        10.00, '2026-01-02', '2026-01-15'),
    ('Wiosenne porzadki', 12.50, '2026-03-20', '2026-04-05'),
    ('Weekend z AGD',     18.00, '2026-05-08', '2026-05-10'),
    ('Cyber Monday',      25.00, '2026-12-01', '2026-12-02');

INSERT INTO produkty_promocje (produkt_id, promocja_id) VALUES
    (1, 1),
    (2, 1),
    (3, 1),
    (1, 2),
    (4, 2),
    (5, 6);

--3

INSERT INTO produkty_promocje (produkt_id, promocja_id) VALUES (99999, 1);
-- Komunikat błędu:
-- .ERROR:  insert or update on table "produkty_promocje" violates foreign key constraint "produkty_promocje_produkt_id_fkey"
--Key (produkt_id)=(99999) is not present in table "produkty". 
--SQL state: 23503
--Detail: Key (produkt_id)=(99999) is not present in table "produkty".

--4

SELECT
    p.id,
    p.nazwa AS produkt,
    p.cena AS cena_bazowa,
    pr.nazwa AS promocja,
    pr.rabat_procent,
    ROUND(p.cena * (1 - pr.rabat_procent / 100.0), 2) AS cena_po_rabacie
FROM produkty_promocje pp
JOIN produkty p ON p.id = pp.produkt_id
JOIN promocje pr ON pr.id = pp.promocja_id
WHERE pr.nazwa = 'Black Friday'
ORDER BY p.id;
-- Wynik zapytania:
--"id","produkt","cena_bazowa","promocja","rabat_procent","cena_po_rabacie"
--1,"Czajnik elektryczny 1",425.92,"Black Friday",20.00,340.74
--2,"Router WiFi 2",269.70,"Black Friday",20.00,215.76
--3,"Kabel HDMI 3",120.98,"Black Friday",20.00,96.78
