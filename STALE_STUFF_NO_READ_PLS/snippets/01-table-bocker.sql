-- skapa tabell böcker
-- Bosse är från 1960 och har trust issues ang. non-ASCII i kod

CREATE TABLE Bocker (
  titel VARCHAR(255) NOT NULL, -- bokens titel, måste finnas
  isbn CHAR(13) PRIMARY KEY, -- bokens ISBN som primary key pga. inga böcker har samma, måste finnas
  forfattare VARCHAR(255), -- bokens författare, går väl diskutera om den bör vara nullable eller inte
  genre VARCHAR(32), -- boken genre som string för jag pallar inte skriva ett LUT
  pris DECIMAL(10,2) NOT NULL, -- bokens nuvarande pris, måste finnas, det är bosses bokhandel inte bosses välgörenhet
  lagerstatus INT, -- antal böcker i lager, nullable så det går att hantera böcker med planerade släpp (hade väl gått med 0 också i guess), när jag skrev UNSIGNED så blev det highlighted men har inte orkat läsa på, så vi kanske kan ha negativt antal böcker haha
  beskrivning TEXT, -- synopsis/marknadsföringstext, nullable
  );
