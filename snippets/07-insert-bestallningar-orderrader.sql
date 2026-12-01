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
