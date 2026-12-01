# NC-RC09-002 — Modifica dell'anno di una stagione utilizzata

## 1. Identificazione

- Sessione e data: S049, 01/12/2026.
- Origine: RC09-D02, V1-07.
- Baseline Git: 84b7734221c67cdd3c5557568553b574242c873d.
- Stato: APERTA.
- Classificazione: P1, bloccante per il rilascio A.
- Verifica statica di conformità: FAIL.
- Evidenza runtime e ambiente remoto: NV.

## 2. Evidenza, impatto e criterio di chiusura

La RPC update_season può assegnare un anno libero a una stagione già utilizzata. L'unicità per orto intercetta l'anno duplicato. La riassegnazione delle coltivazioni e la conservazione del solo stato attivo corrente rendono incompleta la ricostruzione dell'uso dai riferimenti presenti.

Le viste che leggono il record corrente possono mostrare la nuova etichetta. L'effetto funzionale resta NV. Una futura procedura amministrativa eccezionale resta fuori dal perimetro corrente.

A5 introduce il marcatore persistente e il blocco autoritativo del cambio d'anno per uso certo o storico NV. A4 verifica i tre stati, la persistenza dopo perdita dei collegamenti, l'irreversibilità e la gara con il primo evento qualificante. La chiusura richiede evidenza della protezione e delle prove pertinenti.

Fonti: [PRC-001 §4.3](../05_processi/PRC-001_Orti_Aiuole_Stagioni.md) · [Contratto SQL Stagioni](../../../supabase/migrations/20260826063859_harden_seasons_write_path.sql#L446) · [Criteri di accettazione](../09_programmazione/V1-ACC-001_Condizioni_Accettazione.md).
