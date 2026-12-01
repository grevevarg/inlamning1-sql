-- skapa tabell orderrader
-- varje orderrad ska byggas från en kundvagn annars blire kaoz
-- troligtvis iafl
CREATE TABLE Orderrader (
  ordernummer INT NOT NULL, -- order den tillhör
  kund_id INT FOREIGN KEY NOT NULL, -- i min schemafil så jiddrar jag om att om inte detta finns så behöver bestallningar.totalbelopp vara nullable, osäker på tankegången där men den dagens jeppe satt säkert med en anka och snackade skit och denna dagens jeppe har ingen anka att snacka skit med. ankan får prio
  isbn CHAR(13) FOREIGN KEY, -- från bocker.isbn, ej UNIQUE då systemet hänger på att samma ISBN har flera rader om någon köper flera av samma bok
  pris DECIMAL(10,2), -- priset då varan köptes, SELECT kundvagn.pris WHERE orderrader.isbn == kundvagn.isbn;? snapshot iafl
  );
