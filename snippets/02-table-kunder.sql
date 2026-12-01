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
