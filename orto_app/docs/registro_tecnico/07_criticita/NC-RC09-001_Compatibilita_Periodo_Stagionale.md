# NC-RC09-001 — Compatibilità del periodo stagionale

## 1. Identificazione

- Sessione e data: S049, 01/12/2026.
- Origine: RC09-D01, V1-07.
- Baseline Git: 84b7734221c67cdd3c5557568553b574242c873d.
- Stato: APERTA.
- Classificazione: P1, bloccante per il rilascio A.
- Verifica statica di conformità: FAIL.
- Evidenza runtime e ambiente remoto: NV.

## 2. Evidenza, impatto e criterio di chiusura

La RPC update_season valida le date e la versione, quindi aggiorna il periodo senza verificare la compatibilità dei record collegati. Coltivazioni controlla la data di inizio. Pianificazione controlla inizio ed eventuale fine prevista secondo il proprio contratto.

Un restringimento incompatibile può lasciare record fuori dal periodo. Una mutazione successiva può incontrare i nuovi limiti. L'effetto funzionale resta NV.

A5 introduce il rifiuto autoritativo con esito gestibile. A4 verifica modifiche compatibili, rifiuti senza effetti parziali, continuità delle coltivazioni e scritture concorrenti. V1-10 e V1-11 forniscono le regole dei record collegati. La chiusura richiede evidenza della protezione e delle prove pertinenti.

Fonti: [PRC-001 §4.3](../05_processi/PRC-001_Orti_Aiuole_Stagioni.md) · [Contratto SQL Stagioni](../../../supabase/migrations/20260826063859_harden_seasons_write_path.sql#L446) · [Criteri di accettazione](../09_programmazione/V1-ACC-001_Condizioni_Accettazione.md).
