-- skapar tabell beställningar
CREATE TABLE bestallningar (
  ordernummer INT PRIMARY KEY AUTO_INCREMENT, -- pk
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- när ordern först registrerades i systemet
  kund_id INT NOT NULL, -- från kunder.kund_id
  totalbelopp DECIMAL(10,2) NOT NULL, -- summering av (orderrader.pris*orderrader.antal) för rader där bestallningar.ordernummer matchar orderrader.ordernummer
  orderstatus ENUM('ny','betald','hanterad','skickad') DEFAULT 'ny' NOT NULL, -- bosse kommer tacka mig för denna kan jag lova
  updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP, -- när senaste uppdateringen loggades t.ex. för att kolla när orderstatus uppdaterades
  FOREIGN KEY (kund_id) REFERENCES kunder(kund_id)
  );
