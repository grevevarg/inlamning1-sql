-- USE BossesBok; -- OBS TA BORT SEN BARA FÖR TESTING

-- kunder med ordrar
SELECT DISTINCT kunder.* -- filtrerar ut rader från beställningartabellen
FROM kunder -- start av join? vänstra sidan av en join?
JOIN bestallningar -- specific join idfk man jag kan inte setteori mitten av ett venndiagram? vad är skillnaden mellan INNER JOIN och JOIN, i detta fall ingen skillnad iafl
ON bestallningar.kund_id = kunder.kund_id; -- enbart där samma kund_id finns i båda
-- todo: googla fram hur jag blir av med duplicates
-- DISTINCT!!!!!

-- kunder utan ordrar
SELECT kunder.* -- filter
FROM kunder -- start av join hursom
LEFT JOIN bestallningar -- hela vänstra cirkeln inklusive mittens overlap
ON bestallningar.kund_id = kunder.kund_id -- slå ihop cirklarna typ, behöver fan läsa på
WHERE bestallningar.kund_id IS NULL; -- filtrera på där en join skulle ge resultatet NULL på kund_id

-- ordrar som behöver packas och deras kunder sorterade på beställningsdatum
SELECT kunder.*, bestallningar.orderstatus, bestallningar.ordernummer, bestallningar.created_at -- filter, ärligt talat jag förstår inte principen än jag bara såg komplicade exempel och kopierade först de grejerna jag förstod sen när det blev fel så la jag bara till grejer som saknades men det funkar iafl
FROM kunder -- japp
LEFT JOIN bestallningar -- orkar inte bry mig jag slår bara ihop ALLT för jag filtrerar sen ändå
ON bestallningar.kund_id = kunder.kund_id -- splat
WHERE bestallningar.orderstatus IN ('ny', 'betald') -- dvs de två enums som inte är packad eller skicad
ORDER BY bestallningar.created_at ASC; -- sortera efter när beställningen gjordes prio på äldre
-- TODO: leta efter det smarta sättet att göra detta
