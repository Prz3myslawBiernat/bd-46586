
    CREATE TABLE klienci (
id SERIAL PRIMARY KEY,
imie VARCHAR(50) NOT NULL,
nazwisko VARCHAR(50) NOT NULL,
email VARCHAR(100),
telefon VARCHAR(15),
data_rejestracji DATE,
aktywny BOOLEAN DEFAULT TRUE
);
    CREATE TABLE zamowienia (
id SERIAL PRIMARY KEY,
klient_id INTEGER NOT NULL REFERENCES klienci(id),
nazwa_dania VARCHAR(100) NOT NULL,
ilosc INTEGER NOT NULL,
cena NUMERIC(7,2) NOT NULL,
data_zamowienia DATE,
zrealizowane BOOLEAN DEFAULT FALSE

);
    INSERT INTO klienci
(imie, nazwisko, email, telefon, data_rejestracji, aktywny)
VALUES
('Tymek', 'Sobczyk', 'cham@gmail.com', '500100200', '2025-01-10', TRUE),
('Misiek', 'jakistam', 'kockamaj@gmail.com', '500100201', '2025-01-12', TRUE),
('Gruby', 'Spurkowskii', 'djsmiec@gmail.com', '500100202', '2025-02-05', TRUE),
('Katarzyna', 'Wójcik', 'kasia@gmail.com', '500100203', '2025-02-10', TRUE),
('Marek', 'Kamiński', 'marek@gmail.com', '500100204', '2025-03-01', FALSE),
('Julia', 'Lewandowska', 'julia@gmail.com', '500100205', '2025-03-15', TRUE),
('Tomasz', 'Kielich', 'tomasz@gmail.com', '500100206', '2025-04-02', TRUE),
('Maria', 'Szymańska', 'maria@gmail.com', '500100207', '2025-04-20', TRUE),
('Paweł', 'Woźniak', 'pawel@gmail.com', '500100208', '2025-05-05', FALSE),
('Natalia', 'Dąbrowska', 'natalia@gmail.com', '500100209', '2025-05-18', TRUE);
    INSERT INTO zamowienia
(klient_id, nazwa_dania, ilosc, cena, data_zamowienia, zrealizowane)
VALUES
(1, 'PIWSKO typu tyskacz', 2, 32.00, '2025-06-01', TRUE),
(2, 'Giga nalesnik', 1, 28.50, '2025-06-02', TRUE),
(3, 'Sałatka z dzika', 2, 35.00, '2025-06-03', TRUE),
(4, 'Mela', 1, 24.00, '2025-06-04', FALSE),
(5, 'pyizka', 1, 36.00, '2025-06-05', TRUE),
(6, 'pasza', 3, 15.00, '2025-06-06', TRUE),
(7, 'Fuzja nuklearna', 2, 25.00, '2025-06-07', FALSE),
(8, 'Burger wegetariański', 1, 27.00, '2025-06-08', TRUE),
(9, 'Laznia', 2, 34.00, '2025-06-09', TRUE),
(10, 'Pizza Hawajska', 1, 33.00, '2025-06-10', FALSE);
SELECT * FROM klienci;
SELECT * FROM zamowienia;
