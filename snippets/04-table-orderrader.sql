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
