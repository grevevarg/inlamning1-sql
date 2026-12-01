-- skapar tabell kundvagn
-- AI jiddrade något om JUNCTION tables när den såg mitt schema
-- det har jag ingen koll på än
-- finns två möjligheter, antingen återuppfann jag junction tables från basprinciper
-- eller så är jag bara pantad och kundvagn behövs faktist inte öht
CREATE TABLE Kundvagn (
  kund_id INT FOREIGN KEY NOT NULL, -- kunden som använder vagnen, finns ingen kund så finns ingen vagn
  isbn CHAR(13) FOREIGN KEY NOT NULL, -- bok måste finnas, förhoppningsvis behöver bosse aldrig sälja något annat än böcker
  pris DECIMAL(10,2) FOREIGN KEY NOT NULL, -- från bocker.isbn så pris fortsätter vara korrekt under hela "kundresan"
  valid_until DATETIME NOT NULL, -- timestamp då cart ska clearas, bör bindas till kund_id på något sätt? idk, hypotetiskt liksom
  completed_checkout BOOL DEFAULT 0, -- ännu en check, om checkoutsteget passerar så flippas till True och cart kan clearas direkt när TRANSACTION till orderrader genomförts
  );
