# DB-VER-001 - Trigger e versionamento

## 1. Identificazione

- Versione: 1.0.
- Sessione: S046.
- Data: 26/11/2026.
- Origine: RC01, controllo 06.
- Macroblocco principale: V1-02.
- Baseline Git: 20649de7474765bd1c293b20bfcedab0a9493a14.
- Ambiente: PostgreSQL locale.
- Evidenza strutturale: E3.
- Ambiente remoto: NV.

## 2. Funzione comune

Simbolo:

public.set_updated_at_and_row_version()

Fonte originaria:

supabase/migrations/20260817103916_database_v1_baseline.sql

Caratteristiche rilevate:

- SECURITY INVOKER.
- search_path vuoto.
- Utilizzo nei trigger BEFORE UPDATE.

Comportamento:

- updated_at impostato a now().
- row_version impostato al valore
  precedente incrementato di 1.

La funzione gestisce metadati
di aggiornamento e versione.

## 3. Trigger nella migrazione originaria

Tabelle interessate:

- profiles.
- profile_memberships.
- gardens.
- workers.
- seasons.

L'inventario complessivo dei trigger
attualmente installati in tutti
i domini appartiene alla RC04.

## 4. Trigger verificati in RC01

Tabelle esaminate nel database locale:

- profiles.
- profile_memberships.
- workers.

Risultati:

- Tre trigger BEFORE UPDATE.
- Stato di abilitazione O.
- Funzione comune di aggiornamento
  e incremento della versione.

Lo stato O indica il normale
funzionamento del trigger
in modalita origin e local.

Non sono stati rilevati trigger
INSERT non interni sulle tre
tabelle esaminate.

### 4.1. Verifica RC04 del catalogo PostgreSQL locale — S048

Data: 27/11/2026. Baseline sorgenti:
d1de8f659b52605aa52941ea33e920db5d684bd7.
Il database locale registra 48 migrazioni, fino alla 20261125151100.
La verifica ha interrogato pg_trigger, pg_class, pg_namespace, pg_proc
e pg_attribute in una transazione di sola lettura terminata con ROLLBACK.

Il catalogo contiene 27 trigger BEFORE UPDATE per riga nello schema
public associati a public.set_updated_at_and_row_version(), tutti
abilitati in modalità ordinaria (O). Il conteggio corrisponde alle
30 dichiarazioni delle migrazioni, dedotti i tre trigger eliminati
con le tabelle legacy del Catalogo. Il trigger di crops deriva dalla
rinomina di catalog_crops_s030.

La funzione installata è SECURITY INVOKER, con search_path vuoto.
Imposta updated_at a now() e row_version al valore precedente più uno.

season_plans e planned_plantings hanno una colonna row_version.
Il catalogo non mostra trigger utente installati su queste due tabelle.
Per planned_plantings, le definizioni SQL esaminate incrementano
esplicitamente la versione in modifica, conferma, annullamento ed
esecuzione.

La verifica attesta le definizioni installate. Concorrenza effettiva,
incrementi a runtime, rollback delle mutazioni e ambiente remoto
restano NV.

## 5. Limiti del versionamento

Incrementare row_version
non equivale a verificare
la versione attesa dal client.

La funzione comune non verifica:

- Possesso dell'edit lock.
- Identita della sessione.
- Token di autorita.
- Versione attesa.
- Compatibilita semantica
  della modifica.

Queste responsabilita devono
essere gestite dai percorsi
autoritativi pertinenti.

Il trigger non sostituisce
una RPC di mutazione.

## 6. Integrazione con Write Authority

Separare le responsabilita:

- Autenticazione.
- Autorizzazione sul profilo.
- Autorita di scrittura.
- Controllo della versione attesa.
- Validazione di dominio.
- Aggiornamento dei metadati.

L'incremento automatico della versione
deve essere considerato quando
si progettano o modificano le RPC.

Evitare incrementi duplicati
non previsti dal contratto.

Il comportamento effettivo delle RPC
deve essere verificato nella RC04.

### 6.1. Controllo della versione attesa nelle mutazioni — RC04, S048

Confronto statico delle definizioni SQL nella baseline sorgenti
d1de8f659b52605aa52941ea33e920db5d684bd7.

| Perimetro | Mutazioni esaminate | Lock a livello di riga e confronto con expected_row_version | Predicato di versione anche nell'UPDATE |
|---|---:|---:|---:|
| Orti, Aiuole, Stagioni e Coltivazioni | 9 | 9/9 | 9/9 |
| Catalogo | 18 | 18/18 | 6/18 |
| Pianificazione | 4 | 4/4 | 4/4 |
| Totale | 31 | 31/31 | 19/31 |

Per Pianificazione sono state esaminate le funzioni che modificano le
righe per aggiornamento, conferma, annullamento ed esecuzione, richiamate
dai wrapper introdotti nella migrazione 20261125151000. Le altre dodici
mutazioni del Catalogo verificano la versione nel corpo della funzione.

I conteggi descrivono il perimetro esaminato. La verifica effettiva con
transazioni concorrenti, gli incrementi a runtime, il rollback delle
mutazioni e lo stato remoto restano NV. NC-RC01-001 resta aperta (P1)
per le scritture dirette di profili e operatori.

## 7. Osservazioni aperte

- Controllo delle versioni attese.
- Concorrenza fra mutazioni.
- Aggiornamenti diretti.
- Metadati durante INSERT.
- Comportamento delle RPC esistenti.
- Incrementi effettivi della versione.
- Rollback e atomicita.

Riferimento:

NC-RC01-001.

La verifica strutturale del trigger
non dimostra la protezione completa
dalle scritture concorrenti.

### 7.1. Collaudi riutilizzabili — RC04, S048

Lo [script SQL S045](../../../supabase/tests/s045_planned_planting_mutation_lifecycle.sql)
contiene asserzioni sul conflitto di versione in Pianificazione.
Il caso attende version_conflict e verifica che il conteggio delle
coltivazioni, la versione della pianificazione e il collegamento
alla coltivazione già creata rimangano invariati. Il ROLLBACK finale
ripulisce i dati di collaudo.

I test Flutter dei repository di Aiuole, Stagioni, Pianificazione e
Coltivazioni verificano la gestione di version_conflict con risposte
simulate. Per Aiuole sono presenti anche asserzioni sull'assenza di
un nuovo tentativo automatico.

La ricognizione S048 ha esaminato le asserzioni esistenti. In questo
passaggio non sono stati eseguiti test. Concorrenza tra transazioni,
incrementi effettivi a runtime, atomicità e rollback di una mutazione
fallita restano NV sulla baseline corrente. Lo stato remoto resta NV.

### 7.2. Conclusione tecnica RC04 — S048

Ricognizione tecnica conclusa e approvata il 27/11/2026.
Le evidenze dei §§4.1, 6.1 e 7.1 comprendono i 27 trigger installati
nel PostgreSQL locale, il confronto statico delle 31 mutazioni e le
asserzioni di collaudo riutilizzabili. L'evidenza strutturale resta E3.

Concorrenza tra transazioni, incrementi effettivi a runtime, atomicità,
rollback delle mutazioni fallite e stato remoto restano NV.
NC-RC01-001 resta aperta con priorità P1.

Riconciliazioni tecniche concluse: 4/18. Riconciliazioni quantitative
concluse: 0/18. Riconciliazione successiva alla chiusura di RC04: RC05, Journal, ricevute e
riconciliazione.

## 8. Riutilizzo

RIUTILIZZARE:

La funzione comune di gestione
dei metadati quando compatibile
con il contratto del dominio.

INTEGRARE:

Controllo della versione attesa
nei percorsi autoritativi pertinenti.

VERIFICARE:

- Trigger effettivamente installati.
- Interazioni con le RPC.
- Concorrenza.
- Incrementi e rollback.
- Comportamento remoto.

Non creare nuove funzioni equivalenti
senza verificare prima quelle esistenti.

## 9. Collegamenti e limiti

- DB-PROF-001.
- DB-SEC-001.
- ARC-002.
- RC02.
- RC03.
- RC04.
- NC-RC01-001.

Le evidenze sono limitate
alla ricognizione strutturale RC01.

Nessun nuovo collaudo funzionale
di concorrenza eseguito.

Nessuna modifica al database introdotta.
