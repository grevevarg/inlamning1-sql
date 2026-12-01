note to self: NOT NULL existerar

databaser:
Böcker 
(Titel, ISBN, Författare, Genre, Pris, Lagerstatus, Beskrivning)
VARCHAR(255)[NOT_NULL], CHAR(13)[PK], VARCHAR(255)[], VARCHAR(32)[], DECIMAL(10,2)[NOT_NULL], INT()[],TEXT()[]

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

ISBN = Unik primary key
Pris = Decimal (kr, öre)

Claude varnar för att köra ISBN som PK, så in prod är det faktiskt bättre att bara köra ID INT auto_increment. Motivering:
```
The usual argument for an `id INT AUTO_INCREMENT` (a **surrogate key**) instead, with ISBN as a separate UNIQUE column:

- **Not every book has an ISBN.** Books from before about 1970, many self-published books, and some old prints have none, and a primary key can't be NULL.
- **Mistakes happen.** If someone types an ISBN wrong, fixing it means changing the primary key and every foreign key that points to it, for example in a loans table. An `id` never needs to change.
- **ISBNs aren't perfectly unique in practice.** Publishers have occasionally reused them by mistake.
- **Size.** Every table that references books stores 13 bytes per row instead of 4. In InnoDB, every secondary index also carries a copy of the primary key. This won't matter for a small database.

So: in a tidy exercise where every book is guaranteed to have an ISBN, using it as the primary key is perfectly fine. For anything real-world, use an `id` primary key plus `isbn CHAR(13) UNIQUE`. You still get the uniqueness guarantee, but without those headaches.
```

Varför jag gör det ändå:
Måste stå för mina misstag LOL, hade misstaget inte rättats så hade jag kört på utan att förstå problemen

## Kunder

| Kolumn    | Typ          | Constraints        | Anteckning                                                     |
| --------- | ------------ | ------------------ | -------------------------------------------------------------- |
| KundID    | INT          | PK, AUTO_INCREMENT | Kundens UID                                                    |
| CreatedAt | DATETIME     | NOT NULL           | När kundens konto skapades                                     |
| Namn      | VARCHAR(255) |                    | Kundens förnamn + efternamn                                    |
| E-post    | VARCHAR(255) | UNIQUE             | kundens email                                                  |
| Telefon   | VARCHAR(16)  | UNIQUE?            | stödjer +notation, sanitization?                               |
| Adress    | VARCHAR(255) |                    | inte unique, t.ex. par/familjer/lägenhetshus/whatever          |
| Postnr    | VARCHAR(6)   |                    | postnr 5 int, varchar 6 = stödjer space eller hypher som split |
| Stad      | VARCHAR(32)  |                    | sparar en extern lookup mot Postnr                             |

Email bör vara unique, telefon unique? idk, edge cases jobbigt, adress inte unique tänk t.ex. par/familjer
Telefon VARCHAR = stödjer +notation för andra länder, men behöver string santiation?

Beställningar 
(Ordernummer, CreatedAt, Kund, Totalbelopp, Status, UpdatedAt)

## Beställningar

| Kolumn      | Typ                                         | Constraints            | Anteckning                                                                                                                                       |
| ----------- | ------------------------------------------- | ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| Ordernummer | INT                                         | PK,                    | Ingen auto-increment pga. bör skrivas som en INNER JOIN typ?                                                                                     |
| CreatedAt   | TIMESTAMP                                   | NOW, NOT_NULL          | När ordern först kom in i systemet                                                                                                               |
| KundID      | INT                                         | FK, NOT_NULL           | Kunden som beställt                                                                                                                              |
| Totalbelopp | DECIMAL(10,2)                               | FK?, NOT_NULL          | SUM(Orderrader.Pris) WHERE Orderrader.Ordernummer = Beställningar.Ordernummer                                                                    |
| Status      | ENUM('ny', 'betald', 'hanterad', 'skickad') | DEFAULT 'ny', NOT_NULL | "Viktigt att kommentera" det förklarar sig självt ju!!!, en order kan bara existera i 4 states, är den ej i en av 4 states så är det ej en order |
| UpdatedAt   | TIMESTAMP                                   |                        | Auto-uppdateras när Status uppdateras? Kan man göra så?                                                                                          |

## Orderrader

(Vilka böcker som ingår i en order)

| Kolumn      | Typ           | Constraints | Anteckning                                                                                                                                                                                                                                                                                            |
| ----------- | ------------- | ----------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Ordernummer | INT           | NOT_NULL    | Order den tillhör                                                                                                                                                                                                                                                                                     |
| KundID      | INT           | FK          | Kunden den tillhör (för att vi bygger Orderrader först från cart och sen bygger raden i Beställningar. Hade man byggt beställningar först hade det gått att skippa detta, men då måste Totalbelopp vara NULLable och det ogillar jag. Verkar som att databaser tar fram många starka åsikter hos mig) |
| ISBN        | CHAR(13)      | FK          | Kan repeteras för att queries för totalbelopp blir enklare då lmao. En rad = en artikel helt enkelt. Glöm inte kolla mot Böcker.Lagerstatus btw                                                                                                                                                       |
| Pris        | DECIMAL(10,2) | FK          | Priset då varan köptes                                                                                                                                                                                                                                                                                |


Kundvagn
(KundID, ISBN, Pris, ValidUntil, CompletedCheckout)
int[FK],char(13)[FK],decimal(10,2)[FK],TIMESTAMP(NOW+48h)[],BOOL

## Kundvagn

| Kolumn            | Typ           | Constraints  | Anteckning                                                                                                                                                                                                                                                                                                          |
| ----------------- | ------------- | ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| KundID            | INT           | FK?          | Kunden som använder vagnen                                                                                                                                                                                                                                                                                          |
| ISBN              | CHAR(13)      | FK, NOT_NULL | Artikel                                                                                                                                                                                                                                                                                                             |
| Pris              | Decimal(10,2) | FK           | Hur fungerar det om detta är FK till Orderrader och Pris i Böcker uppdateras? Blir det verkligen en snapshot eller finns det typ COPY för sånt?                                                                                                                                                                     |
| ValidUntil        | TIMESTAMP     | NOT_NULL     | Överambitiöst att ha NOT_NULL här? Tanken är dock att denna tabell ska vara så tom som möjligt och om detta kan vara NULL så finns det ingen timestamp att cleara mot. Also hur fungerar det om en kund lägger till något efter x antal timmar, uppdaterar vi bara alla ValidUntil i samma kundvagn med nytt värde? |
| CompletedCheckout | BOOL          | DEFAULT 0    | Ev. Överflödig? Men ännu en check för att se om cart kan clearas                                                                                                                                                                                                                                                    |



kundid+isbn blir funktionellt en PK om de slås ihop typ, men vet inte om det behövs egentligen

valid until och completedcheckout typ
```py
if valid_until > timestamp(now) || completed_checkout == 'True':
	sqlconn.delete(rows)
```
cronjob dagligen eller något? idk

also, pseudokod,  obv bör det göras i SQL. Om man ändå skriver completed_checkout i db via något script så borde man väl istället kanske bara droppa direkt när man verifierat att allt faktiskt hamnat i ordrar/orderrader, kundvagnen är inte dokumentation likz? 
borde sluta försöka överprestera maybe men det STÖR MIG om det inte finns en buffer



STORED PROCEDURES <- kolla upp


update:
</br>FUCK att skriva tester
</br>FUCK att skriva funktioner och procedures
</br>Det är inlämning 1, den behöver inte vara produktionsredo
</br>Måste sluta vara överambitiös. ER och implementera Schema först, validera.
</br>Sen kan jag ha kul och vara fancy med tester och grejer
