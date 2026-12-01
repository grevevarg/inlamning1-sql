## Böcker

| Kolumn      | Typ           | Constraints | Anteckning             |
| ----------- | ------------- | ----------- | ---------------------- |
| Titel       | VARCHAR(255)  | NOT_NULL    |                        |
| ISBN        | CHAR(13)      | PK          | 13 tecken utan hyphens |
| Författare  | VARCHAR(255)  |             |                        |
| Genre       | VARCHAR(32)   |             |                        |
| Pris        | DECIMAL(10,2) | NOT_NULL    |                        |
| Lagerstatus | INT           |             |                        |
| Beskrivning | TEXT          |             | 65k tecken typ         |

## Kunder

| Kolumn    | Typ          | Constraints        | Anteckning                                                     |
| --------- | ------------ | ------------------ | -------------------------------------------------------------- |
| KundID    | INT          | PK, AUTO_INCREMENT | Kundens UID                                                    |
| CreatedAt | DATETIME     | NOT NULL DEFAULT CURRENT_TIMESTAMP           | När kundens konto skapades                                     |
| Namn      | VARCHAR(255) | NOT_NULL                   | Kundens förnamn + efternamn                                    |
| E-post    | VARCHAR(255) | UNIQUE             | kundens email                                                  |
| Telefon   | VARCHAR(16)  |             | stödjer +notation, sanitization?                               |
| Adress    | VARCHAR(255) |                    | inte unique, t.ex. par/familjer/lägenhetshus/whatever          |
| Postnr    | CHAR(5)   |                    | postnr 5 int |
| Stad      | VARCHAR(32)  |                    | sparar en extern lookup mot Postnr                             |

## Beställningar

| Kolumn      | Typ                                         | Constraints            | Anteckning                                                                                                                                       |
| ----------- | ------------------------------------------- | ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| Ordernummer | INT                                         | PK,                    | Ingen auto-increment pga. bör skrivas som en INNER JOIN typ?                                                                                     |
| CreatedAt   | DATETIME                                   | NOW, NOT_NULL          | När ordern först kom in i systemet                                                                                                               |
| KundID      | INT                                         | FK(REF: ), NOT_NULL           | Kunden som beställt                                                                                                                              |
| Totalbelopp | DECIMAL(10,2)                               | NOT_NULL          | SUM(Orderrader.Pris) WHERE Orderrader.Ordernummer = Beställningar.Ordernummer                                                                    |
| Status      | ENUM('ny', 'betald', 'hanterad', 'skickad') | DEFAULT 'ny', NOT_NULL | "Viktigt att kommentera" det förklarar sig självt ju!!!, en order kan bara existera i 4 states, är den ej i en av 4 states så är det ej en order |
| UpdatedAt   | DATETIME                                   | ON UPDATE CURRENT_TIMESTAMP                       | Auto-uppdateras när Status uppdateras? Kan man göra så?                                                                                          |

## Orderrader

(Vilka böcker som ingår i en order)

| Kolumn      | Typ           | Constraints | Anteckning                                                                                                                                                                                                                                                                                            |
| ----------- | ------------- | ----------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Ordernummer | INT           | NOT_NULL    | Order den tillhör                                                                                                                                                                                                                                                                                     |
| KundID      | INT           | FK(REF: ), NOT_NULL          | Kunden den tillhör (för att vi bygger Orderrader först från cart och sen bygger raden i Beställningar. Hade man byggt beställningar först hade det gått att skippa detta, men då måste Totalbelopp vara NULLable och det ogillar jag. Verkar som att databaser tar fram många starka åsikter hos mig) |
| ISBN        | CHAR(13)      | FK(REF: )          | Kan repeteras för att queries för totalbelopp blir enklare då lmao. En rad = en artikel helt enkelt. Glöm inte kolla mot Böcker.Lagerstatus btw                                                                                                                                                       |
| Pris        | DECIMAL(10,2) |             | Priset då varan köptes                                                                                                                                                                                                                                                                                |

## Kundvagn

| Kolumn            | Typ           | Constraints  | Anteckning                                                                                                                                                                                                                                                                                                          |
| ----------------- | ------------- | ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| KundID            | INT           | FK(REF: ), NOT_NULL          | Kunden som använder vagnen                                                                                                                                                                                                                                                                                          |
| ISBN              | CHAR(13)      | FK(REF: ), NOT_NULL | Artikel                                                                                                                                                                                                                                                                                                             |
| ValidUntil        | DATETIME     | NOT_NULL     | Överambitiöst att ha NOT_NULL här? Tanken är dock att denna tabell ska vara så tom som möjligt och om detta kan vara NULL så finns det ingen timestamp att cleara mot. Also hur fungerar det om en kund lägger till något efter x antal timmar, uppdaterar vi bara alla ValidUntil i samma kundvagn med nytt värde? |
| CompletedCheckout | BOOL          | DEFAULT 0    | Ev. Överflödig? Men ännu en check för att se om cart kan clearas                                                                                                                                                                                                                                                    |
