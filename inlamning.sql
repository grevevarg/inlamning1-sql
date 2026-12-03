-- skapar databasen
CREATE DATABASE BossesBok;

-- byter till databasen
USE BossesBok;
-- skapa tabell böcker
-- Bosse är från 1960 och har trust issues ang. non-ASCII i kod

CREATE TABLE bocker (
  isbn CHAR(13) PRIMARY KEY, -- bokens ISBN som primary key pga. inga böcker har samma, måste finnas
  titel VARCHAR(255) NOT NULL, -- bokens titel, måste finnas
  forfattare VARCHAR(255), -- bokens författare, går väl diskutera om den bör vara nullable eller inte
  genre VARCHAR(32), -- boken genre som string för jag pallar inte skriva ett LUT
  pris DECIMAL(10,2) NOT NULL, -- bokens nuvarande pris, måste finnas, det är bosses bokhandel inte bosses välgörenhet
  lagerstatus INT, -- antal böcker i lager, nullable så det går att hantera böcker med planerade släpp (hade väl gått med 0 också i guess), när jag skrev UNSIGNED så blev det highlighted men har inte orkat läsa på, så vi kanske kan ha negativt antal böcker haha
  beskrivning TEXT -- synopsis/marknadsföringstext, nullable
  );
-- skapa tabell kunder
CREATE TABLE kunder (
  kund_id INT AUTO_INCREMENT PRIMARY KEY, -- skapa kundens UID, PK är implicit UNIQUE och NOT NULL afaik
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- när kunden blev medlem (default = när den lades in i tabellen)
  namn VARCHAR(255) NOT NULL, -- kundens förnamn och efternamn
  email VARCHAR(255) UNIQUE NOT NULL, -- kundens email, måste vara unik
  telefon VARCHAR(16), -- kundens telefonnr, ej unikt (familjetelefon), varchar 16 släpper igenom nr med +notation, skulle behöva string sanitation tbh ("asjdhgb+" är atm ett godkänt telefonnummer)
  adress VARCHAR(255), -- var kundens brevlåda bor
  postnr CHAR(5), -- kundens postnr max 5 tecken, vi har inte lärt oss om CONSTRAINT än så då slipper jag skriva en
  stad VARCHAR(32) -- staden där kunden bor, ingress bör nog eg. skötas från någon lookup baserad på postnr, skoluppgift tho
  );
-- skapar tabell beställningar
CREATE TABLE bestallningar (
  ordernummer INT PRIMARY KEY AUTO_INCREMENT, -- pk
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- när ordern först registrerades i systemet
  kund_id INT NOT NULL, -- från kunder.kund_id
  totalbelopp DECIMAL(10,2) NOT NULL, -- summering av (orderrader.pris*orderrader.antal) för rader där bestallningar.ordernummer matchar orderrader.ordernummer
  orderstatus ENUM('ny','betald','hanterad','skickad') DEFAULT 'ny' NOT NULL, -- bosse kommer tacka mig för denna kan jag lova
  updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP, -- när senaste uppdateringen loggades t.ex. för att kolla när orderstatus uppdaterades
  FOREIGN KEY (kund_id) REFERENCES kunder(kund_id)
  );
-- skapa tabell orderrader
CREATE TABLE orderrader (
  ordernummer INT NOT NULL, -- order den tillhör
  isbn CHAR(13) NOT NULL, -- från bocker.isbn
  pris DECIMAL(10,2) NOT NULL, -- priset då varan köptes, SELECT bocker.pris WHERE orderrader.isbn = bocker.isbn? snapshot iafl
  antal INT NOT NULL DEFAULT 1, -- antalet av samma bok som köps i beställningen
  FOREIGN KEY (ordernummer) REFERENCES bestallningar(ordernummer),
  FOREIGN KEY (isbn) REFERENCES bocker(isbn),
  PRIMARY KEY (ordernummer, isbn) -- natural primary key
  );
INSERT INTO kunder (namn, email) VALUES ("alfred ek", "alfred@ek.se");
INSERT INTO kunder (namn, email) VALUES ("klara dahl", "klara@dahl.se");
INSERT INTO kunder (namn, email) VALUES ("simon andersson", "simon@andersson.se");
INSERT INTO kunder (namn, email) VALUES ("marco andersson", "marco@andersson.se");
INSERT INTO kunder (namn, email) VALUES ("freja lund", "freja@lund.se");
INSERT INTO kunder (namn, email) VALUES ("ada ek", "ada@ek.se");
INSERT INTO kunder (namn, email) VALUES ("astrid caesar", "astrid@caesar.se");
INSERT INTO kunder (namn, email) VALUES ("elsa tesla", "elsa@tesla.se");
INSERT INTO kunder (namn, email) VALUES ("freja polo", "freja@polo.se");
INSERT INTO kunder (namn, email) VALUES ("simon guillou", "simon@guillou.se");
INSERT INTO kunder (namn, email) VALUES ("leon borg", "leon@borg.se");
INSERT INTO kunder (namn, email) VALUES ("hugo guillou", "hugo@guillou.se");
INSERT INTO kunder (namn, email) VALUES ("maja wallace", "maja@wallace.se");
INSERT INTO kunder (namn, email) VALUES ("alfred hansen", "alfred@hansen.se");
INSERT INTO kunder (namn, email) VALUES ("ada lovelace", "ada@lovelace.se"); -- yo jag fick en natroll på ada lovelace?????
INSERT INTO kunder (namn, email) VALUES ("ingrid lindgren", "ingrid@lindgren.se");
INSERT INTO kunder (namn, email) VALUES ("janne lund", "janne@lund.se");
INSERT INTO kunder (namn, email) VALUES ("ada hansen", "ada@hansen.se");
INSERT INTO kunder (namn, email) VALUES ("ada strindberg", "ada@strindberg.se");
INSERT INTO kunder (namn, email) VALUES ("felix dahl", "felix@dahl.se");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979253503163X",
    "astrids ivriga äventyr",
    "simon borg",
    "fantasy",
    399.67,
    5,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979888983859X",
    "theos lågmälda äventyr",
    "nora ek",
    "fantasy",
    299.67,
    5,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979831418196X",
    "ingrids uppfinningsrika äventyr",
    "astrid polo",
    "fantasy",
    599.90,
    1,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979408783828X",
    "jannes fantastiska äventyr",
    "theo lovelace",
    "fantasy",
    599.69,
    2,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979981892995X",
    "simons värdefulla äventyr",
    "maja lindgren",
    "fantasy",
    199.69,
    0,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979676421626X",
    "majas proaktiva äventyr",
    "ingrid caesar",
    "fantasy",
    499.90,
    5,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979754242331X",
    "marcos glada äventyr",
    "maja lindgren",
    "fantasy",
    599.67,
    1,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979275537388X",
    "frejas oförskämda äventyr",
    "janne lovelace",
    "fantasy",
    199.67,
    2,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979781204597X",
    "majas intelligenta äventyr",
    "otto dahl",
    "fantasy",
    199.67,
    1,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979397963897X",
    "alfreds rättvisa äventyr",
    "simon tesla",
    "fantasy",
    499.69,
    2,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979616345939X",
    "ottos tacksamma äventyr",
    "oscar sundberg",
    "fantasy",
    599.69,
    1,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979614840193X",
    "leons självdisciplinerade äventyr",
    "julius strindberg",
    "fantasy",
    199.90,
    3,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979607120316X",
    "frejas självständiga äventyr",
    "simon borg",
    "fantasy",
    299.69,
    1,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979869766370X",
    "jannes trötta äventyr",
    "oscar sundberg",
    "fantasy",
    599.67,
    0,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979369318801X",
    "simons resursstarka äventyr",
    "oscar bergman",
    "fantasy",
    599.69,
    5,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979626787724X",
    "noras uppfinningsrika äventyr",
    "julius polo",
    "fantasy",
    299.90,
    0,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979481585058X",
    "frejas atletiska äventyr",
    "leon lund",
    "fantasy",
    499.69,
    0,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979430390857X",
    "astrids självständiga äventyr",
    "marco bergman",
    "fantasy",
    399.69,
    5,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979654035034X",
    "astrids hjälpsamma äventyr",
    "julius lovelace",
    "fantasy",
    499.69,
    1,
    "lorem ipsum");
INSERT INTO bocker (isbn, titel, forfattare, genre, pris, lagerstatus, beskrivning)
    VALUES (
    "979415145170X",
    "felixs oroliga äventyr",
    "alfred lovelace",
    "fantasy",
    199.67,
    3,
    "lorem ipsum");
-- genererad av python-fill/generate_orders.py --orders 12 --seed 42
-- 12 beställningar, 24 orderrader, kund_id 1-20
-- kräver att 05 och 06 körts på en tom databas (kund_id börjar på 1)

START TRANSACTION;

-- beställningar först, orderrader har FK mot ordernummer
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (1, '2026-10-02 07:07:00', 1, 1599.07, 'skickad', '2026-10-02 12:07:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (2, '2026-10-02 09:12:00', 7, 499.69, 'skickad', '2026-10-05 07:12:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (3, '2026-10-03 00:26:00', 15, 2098.62, 'betald', '2026-10-04 04:26:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (4, '2026-10-04 02:47:00', 4, 199.67, 'betald', '2026-10-05 23:47:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (5, '2026-10-05 00:03:00', 2, 1398.70, 'skickad', '2026-10-06 23:03:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (6, '2026-10-05 20:15:00', 3, 399.69, 'skickad', '2026-10-06 07:15:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (7, '2026-10-07 01:29:00', 4, 1199.70, 'betald', '2026-10-08 04:29:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (8, '2026-10-08 00:46:00', 3, 1299.28, 'betald', '2026-10-11 00:46:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (9, '2026-10-08 10:29:00', 11, 499.90, 'skickad', '2026-10-10 14:29:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (10, '2026-10-08 20:33:00', 7, 1299.26, 'betald', '2026-10-10 04:33:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (11, '2026-10-09 22:08:00', 18, 799.49, 'betald', '2026-10-10 16:08:00');
INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) VALUES (12, '2026-10-10 16:39:00', 3, 399.67, 'skickad', '2026-10-12 23:39:00');

-- orderrader: pris = snapshot av bocker.pris, totalbelopp = SUM(pris * antal)
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (1, '979397963897X', 499.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (1, '979408783828X', 599.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (1, '979654035034X', 499.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (2, '979397963897X', 499.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (3, '979676421626X', 499.90, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (3, '979430390857X', 399.69, 2);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (3, '979253503163X', 399.67, 2);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (4, '979275537388X', 199.67, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (5, '979781204597X', 199.67, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (5, '979616345939X', 599.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (5, '979888983859X', 299.67, 2);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (6, '979430390857X', 399.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (7, '979676421626X', 499.90, 2);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (7, '979614840193X', 199.90, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (8, '979430390857X', 399.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (8, '979831418196X', 599.90, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (8, '979607120316X', 299.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (9, '979676421626X', 499.90, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (10, '979275537388X', 199.67, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (10, '979676421626X', 499.90, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (10, '979369318801X', 599.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (11, '979430390857X', 399.69, 1);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (11, '979614840193X', 199.90, 2);
INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES (12, '979253503163X', 399.67, 1);

-- dra av sålda böcker från lagret
UPDATE bocker SET lagerstatus = lagerstatus - 3 WHERE isbn = '979253503163X';
UPDATE bocker SET lagerstatus = lagerstatus - 2 WHERE isbn = '979888983859X';
UPDATE bocker SET lagerstatus = lagerstatus - 1 WHERE isbn = '979831418196X';
UPDATE bocker SET lagerstatus = lagerstatus - 1 WHERE isbn = '979408783828X';
UPDATE bocker SET lagerstatus = lagerstatus - 5 WHERE isbn = '979676421626X';
UPDATE bocker SET lagerstatus = lagerstatus - 2 WHERE isbn = '979275537388X';
UPDATE bocker SET lagerstatus = lagerstatus - 1 WHERE isbn = '979781204597X';
UPDATE bocker SET lagerstatus = lagerstatus - 2 WHERE isbn = '979397963897X';
UPDATE bocker SET lagerstatus = lagerstatus - 1 WHERE isbn = '979616345939X';
UPDATE bocker SET lagerstatus = lagerstatus - 3 WHERE isbn = '979614840193X';
UPDATE bocker SET lagerstatus = lagerstatus - 1 WHERE isbn = '979607120316X';
UPDATE bocker SET lagerstatus = lagerstatus - 1 WHERE isbn = '979369318801X';
UPDATE bocker SET lagerstatus = lagerstatus - 5 WHERE isbn = '979430390857X';
UPDATE bocker SET lagerstatus = lagerstatus - 1 WHERE isbn = '979654035034X';

COMMIT;
-- genererad av python-fill/generate_addresses.py --seed 42
-- ger kund_id 1-20 telefon + adress, kräver att 05 körts på en tom databas

START TRANSACTION;

UPDATE kunder SET telefon = '+46734108603', adress = 'Drottninggatan 2', postnr = '70759', stad = 'Örebro' WHERE kund_id = 1;  -- alfred ek
UPDATE kunder SET telefon = '+46791458591', adress = 'Kungsgatan 48', postnr = '41104', stad = 'Göteborg' WHERE kund_id = 2;  -- klara dahl
UPDATE kunder SET telefon = '+46703668136', adress = 'Järnvägsgatan 3', postnr = '58030', stad = 'Linköping' WHERE kund_id = 3;  -- simon andersson
UPDATE kunder SET telefon = '+46790445199', adress = 'Järnvägsgatan 3', postnr = '58030', stad = 'Linköping' WHERE kund_id = 4;  -- marco andersson  -- samma hushåll som en annan andersson
UPDATE kunder SET telefon = '+46797038374', adress = 'Vasagatan 46', postnr = '58665', stad = 'Linköping' WHERE kund_id = 5;  -- freja lund
UPDATE kunder SET telefon = '+46794667265', adress = 'Drottninggatan 2', postnr = '70759', stad = 'Örebro' WHERE kund_id = 6;  -- ada ek  -- samma hushåll som en annan ek
UPDATE kunder SET telefon = '+46765708456', adress = 'Ekbacken 52', postnr = '11163', stad = 'Stockholm' WHERE kund_id = 7;  -- astrid caesar
UPDATE kunder SET telefon = '+46731714803', adress = 'Kungsgatan 14', postnr = '21980', stad = 'Malmö' WHERE kund_id = 8;  -- elsa tesla
UPDATE kunder SET telefon = '+46734437923', adress = 'Järnvägsgatan 7', postnr = '11367', stad = 'Stockholm' WHERE kund_id = 9;  -- freja polo
UPDATE kunder SET telefon = '+46706350753', adress = 'Tallstigen 30', postnr = '11549', stad = 'Stockholm' WHERE kund_id = 10;  -- simon guillou
UPDATE kunder SET telefon = '+46796067228', adress = 'Björkvägen 19', postnr = '11849', stad = 'Stockholm' WHERE kund_id = 11;  -- leon borg
UPDATE kunder SET telefon = '+46724855124', adress = 'Drottninggatan 3', postnr = '70677', stad = 'Örebro' WHERE kund_id = 12;  -- hugo guillou
UPDATE kunder SET telefon = '+46706377459', adress = 'Södra vägen 15', postnr = '11887', stad = 'Stockholm' WHERE kund_id = 13;  -- maja wallace
UPDATE kunder SET telefon = '+46732728882', adress = 'Parkvägen 41', postnr = '21854', stad = 'Malmö' WHERE kund_id = 14;  -- alfred hansen
UPDATE kunder SET telefon = '+46731197935', adress = 'Kyrkogatan 14', postnr = '21686', stad = 'Malmö' WHERE kund_id = 15;  -- ada lovelace
UPDATE kunder SET telefon = '+46722741438', adress = 'Hamngatan 11', postnr = '58546', stad = 'Linköping' WHERE kund_id = 16;  -- ingrid lindgren
UPDATE kunder SET telefon = '+46739344066', adress = 'Vasagatan 46', postnr = '58665', stad = 'Linköping' WHERE kund_id = 17;  -- janne lund  -- samma hushåll som en annan lund
UPDATE kunder SET telefon = '+46730938483', adress = 'Parkvägen 41', postnr = '21854', stad = 'Malmö' WHERE kund_id = 18;  -- ada hansen  -- samma hushåll som en annan hansen
UPDATE kunder SET telefon = '+46736730428', adress = 'Södra vägen 3', postnr = '41824', stad = 'Göteborg' WHERE kund_id = 19;  -- ada strindberg
UPDATE kunder SET telefon = '+46729515702', adress = 'Kungsgatan 48', postnr = '41104', stad = 'Göteborg' WHERE kund_id = 20;  -- felix dahl  -- samma hushåll som en annan dahl

COMMIT;
-- USE BossesBok; -- OBS TA BORT SEN BARA FÖR TESTING

-- kunder med ordrar
SELECT DISTINCT kunder.* -- filtrerar ut rader från beställningartabellen
FROM kunder -- start av join? vänstra sidan av en join?
JOIN bestallningar -- specific join idfk man jag kan inte setteori mitten av ett venndiagram? vad är skillnaden mellan INNER JOIN och JOIN, i detta fall ingen skillnad iafl
ON bestallningar.kund_id = kunder.kund_id; -- enbart där samma kund_id finns i båda
-- todo: googla fram hur jag blir av med duplicates
-- DISTINCT!!!!!

-- kunder utan ordrar
SELECT kunder.* -- filter
FROM kunder -- start av join hursom
LEFT JOIN bestallningar -- hela vänstra cirkeln inklusive mittens overlap
ON bestallningar.kund_id = kunder.kund_id -- slå ihop cirklarna typ, behöver fan läsa på
WHERE bestallningar.kund_id IS NULL; -- filtrera på där en join skulle ge resultatet NULL på kund_id

-- ordrar som behöver packas och deras kunder sorterade på beställningsdatum
SELECT kunder.*, bestallningar.orderstatus, bestallningar.ordernummer, bestallningar.created_at -- filter, ärligt talat jag förstår inte principen än jag bara såg komplicade exempel och kopierade först de grejerna jag förstod sen när det blev fel så la jag bara till grejer som saknades men det funkar iafl
FROM kunder -- japp
LEFT JOIN bestallningar -- orkar inte bry mig jag slår bara ihop ALLT för jag filtrerar sen ändå
ON bestallningar.kund_id = kunder.kund_id -- splat
WHERE bestallningar.orderstatus IN ('ny', 'betald') -- dvs de två enums som inte är packad eller skicad
ORDER BY bestallningar.created_at ASC; -- sortera efter när beställningen gjordes prio på äldre
-- TODO: leta efter det smarta sättet att göra detta
