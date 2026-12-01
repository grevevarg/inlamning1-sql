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
