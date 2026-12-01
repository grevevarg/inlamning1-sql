-- skapar tabell beställningar
CREATE TABLE bestallningar (
  ordernummer INT PRIMARY KEY, -- genereras från orderrader.ordernummer
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- när ordern först registrerades i systemet
  kund_id INT NOT NULL FOREIGN KEY, -- från kunder.kund_id verifiera mot kundvagn.kund_id
  totalbelopp DECIMAL(10,2) NOT NULL, -- summering av orderrader.pris för rader där bestallningar.ordernummer matchar orderrader.ordernummer
  orderstatus ENUM('ny','betald','hanterad','skickad') DEFAULT 'ny' NOT NULL, -- statustracking av en order
  updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP, -- när senaste uppdateringen loggades t.ex. för att kolla när orderstatus uppdaterades
  );
