## Böcker

| Kolumn      | Typ           | Constraints | Anteckning             |
| ----------- | ------------- | ----------- | ---------------------- |
| ISBN        | CHAR(13)      | PK          | 13 tecken utan hyphens |
| Titel       | VARCHAR(255)  | NOT NULL    |                        |
| Författare  | VARCHAR(255)  |             |                        |
| Genre       | VARCHAR(32)   |             |                        |
| Pris        | DECIMAL(10,2) | NOT NULL    |                        |
| Lagerstatus | INT           |             |                        |
| Beskrivning | TEXT          |             | 65k tecken typ         |

## Kunder

| Kolumn    | Typ          | Constraints        | Anteckning                                                     |
| --------- | ------------ | ------------------ | -------------------------------------------------------------- |
| KundID    | INT          | PK, AUTO_INCREMENT | Kundens UID                                                    |
| CreatedAt | DATETIME     | NOT NULL DEFAULT CURRENT_TIMESTAMP           | När kundens konto skapades                                     |
| Namn      | VARCHAR(255) | NOT NULL                   | Kundens förnamn + efternamn                                    |
| E-post    | VARCHAR(255) | UNIQUE, NOT NULL             | kundens email                                                  |
| Telefon   | VARCHAR(16)  |             | stödjer +notation, sanitization?                               |
| Adress    | VARCHAR(255) |                    | gata + nummer. inte unique, t.ex. par/familjer/lägenhetshus/whatever          |
| Postnr    | CHAR(5)   |                    | postnr 5 int |
| Stad      | VARCHAR(32)  |                    | sparar en extern lookup mot Postnr                             |

## Beställningar

| Kolumn      | Typ                                         | Constraints                      | Anteckning                                                                                                                                       |
| ----------- | ------------------------------------------- | -------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| Ordernummer | INT                                        | PK, AUTO_INCREMENT                             |                                                                                      |
| CreatedAt   | DATETIME                                    | DEFAULT CURRENT_TIMESTAMP, NOT NULL                    | När ordern först kom in i systemet                                                                                                               |
| KundID      | INT                                         | FK(REF: Kunder.KundID), NOT NULL | Kunden som beställt                                                                                                                              |
| Totalbelopp | DECIMAL(10,2)                               | NOT NULL, DEFAULT 0.0                         | SUM(Orderrader.Pris * Orderrader.Antal) WHERE Orderrader.Ordernummer = Beställningar.Ordernummer                                                                    |
| Orderstatus      | ENUM('ny', 'betald', 'hanterad', 'skickad') | DEFAULT 'ny', NOT NULL           | "Viktigt att kommentera" det förklarar sig självt ju!!!, en order kan bara existera i 4 states, är den ej i en av 4 states så är det ej en order, status highlightades så var kanske ett keyword |
| UpdatedAt   | DATETIME                                    | ON UPDATE CURRENT_TIMESTAMP      | Auto-uppdateras när Status (eller tekniskt sett vad som) uppdateras.                                                                                          |

## Orderrader

(Vilka böcker som ingår i en order)

| Kolumn      | Typ           | Constraints          | Anteckning                                                                 |
| ----------- | ------------- | -------------------- | -------------------------------------------------------------------------- |
| Ordernummer | INT           | PK¹, FK(REF: Beställningar.Ordernummer), NOT NULL             | Order den tillhör                                                          |
| ISBN        | CHAR(13)      | PK¹, FK(REF: Böcker.ISBN), NOT NULL | Ordernummer + ISBN = Natural Primary Key |
| Pris        | DECIMAL(10,2) | NOT NULL                     | Priset då varan köptes, snapshot av Böcker.Pris                            |
| Antal       | INT           | DEFAULT 1, NOT NULL            | Antal av boken, kolla mot Böcker.lagerstatus?                              |

PK¹ = natural key / composite key

Går nog att argumentera för att PK inte behövs definieras i detta fallet. Som designen ser ut utan någon PK dock så finns det inget som hindrar en extra rad med samma ordernummer och isbn men med t.ex. annat pris eller antal. Det kan också vara ett designval I guess (köp 3 betala för 2), men det känns fel att hantera edge cases i databasen på ett sätt som kan fucka queries/transaktioner m.m.
