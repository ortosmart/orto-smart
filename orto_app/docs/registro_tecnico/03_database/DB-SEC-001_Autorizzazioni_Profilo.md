# DB-SEC-001 - Autorizzazioni del profilo

## 1. Identificazione

- Versione: 1.0.
- Sessione: S046.
- Data: 26/11/2026.
- Origine: RC01, controllo 06.
- Macroblocchi: V1-01 e V1-02.
- Baseline Git: 20649de7474765bd1c293b20bfcedab0a9493a14.
- Ambiente: PostgreSQL locale.
- Evidenza strutturale: E3.
- Ambiente remoto: NV.

## 2. Helper di sicurezza

Funzioni esaminate:

- private.is_profile_member(uuid).
- private.is_profile_owner(uuid).
- private.can_access_garden(uuid).

Caratteristiche rilevate:

- Funzioni SQL.
- STABLE.
- SECURITY DEFINER.
- search_path vuoto.
- Riferimenti espliciti agli schemi.
- Verifica dell'identita auth.uid().

La prima funzione verifica
una membership abilitata.

La seconda verifica
una membership owner abilitata.

La terza verifica l'accesso all'orto
attraverso il profilo e la membership.

Questi helper non verificano
da soli il possesso dell'edit lock.

## 3. Accesso allo schema private

Nella migrazione originaria:

- Revoca dell'accesso pubblico.
- USAGE ad authenticated.
- Revoca dell'esecuzione pubblica
  delle funzioni pertinenti.
- EXECUTE ad authenticated
  per i tre helper esaminati.

Le definizioni effettive degli helper
sono state esaminate nel database locale.

Non estendere queste autorizzazioni
indiscriminatamente alle altre
funzioni dello schema private.

## 4. Row Level Security

RLS attiva sulle tabelle:

- public.profiles.
- public.profile_memberships.
- public.workers.

Sei policy rilevate nel database locale.

Tutte le sei policy esaminate
sono PERMISSIVE per authenticated.

La RLS e i privilegi SQL devono
essere considerati congiuntamente.

## 5. Policy profiles

SELECT:

Accesso ai membri abilitati
del profilo pertinente.

UPDATE:

Consentito all'owner pertinente
attraverso USING e WITH CHECK.

La policy non richiede direttamente
il possesso della Write Authority.

## 6. Policy profile_memberships

SELECT:

- Owner del profilo pertinente.
- Utente interessato alla propria
  membership abilitata.

Non sono state rilevate
policy di scrittura diretta
per authenticated.

## 7. Policy workers

SELECT:

Accesso ai membri abilitati
del profilo pertinente.

INSERT:

Controllo di proprieta del profilo.

UPDATE:

Controllo di proprieta del profilo
mediante USING e WITH CHECK.

Le policy di scrittura esaminate
non richiedono direttamente
il possesso della Write Authority.

## 8. Privilegi a livello tabella

Risultati rilevati per authenticated:

| Tabella | SELECT | INSERT | UPDATE | DELETE | TRUNCATE |
|---|---|---|---|---|---|
| profiles | Si | No | No | No | No |
| profile_memberships | Si | No | No | No | No |
| workers | Si | Si | No | No | No |

L'assenza del privilegio UPDATE
a livello tabella non esclude
privilegi UPDATE sulle singole colonne.

## 9. Privilegi a livello colonna

Risultati rilevati:

- SELECT sulle 21 colonne complessive.
- INSERT sulle 8 colonne di workers.
- UPDATE su 4 colonne complessive.

Colonne aggiornabili:

- profiles.display_name.
- workers.display_name.
- workers.notes.
- workers.is_active.

Il privilegio INSERT su workers
comprende anche colonne tecniche:

- id.
- profile_id.
- created_at.
- updated_at.
- row_version.

I vincoli e le policy applicabili
rimangono comunque operativi.

Non e' stata dimostrata
una modifica abusiva effettiva.

## 10. Percorsi diretti individuati

Identificativi della ricognizione:

- WA-RC01-01: profiles.display_name.
- WA-RC01-02: INSERT workers.
- WA-RC01-03: workers.display_name.
- WA-RC01-04: workers.notes.
- WA-RC01-05: workers.is_active.

Sono cinque percorsi strutturali
di scrittura diretta individuati.

Le policy verificano la proprieta
del profilo, ma non il possesso
dell'edit lock.

La verifica della versione attesa
non e' richiesta dai percorsi diretti
esaminati.

Riferimento:

NC-RC01-001, classificazione P1.

La non conformita rimane aperta.

## 11. Limiti della ricognizione

Sono state esaminate:

- Migrazione originaria.
- Riferimenti nelle migrazioni successive.
- Privilegi effettivi locali.
- Privilegi sulle colonne.
- Policy effettive locali.
- Trigger effettivi locali.
- Definizioni degli helper.

La ricerca testuale nelle migrazioni
successive non esclude modifiche
introdotte da istruzioni generiche.

La configurazione effettiva locale
costituisce l'evidenza principale.

Non e' stato eseguito in RC01
un tentativo funzionale di scrittura
senza edit lock.

L'esposizione effettiva mediante
Data API e il comportamento remoto
rimangono da verificare.

### 11.1. Verifica RC03 del catalogo PostgreSQL locale — S048

Data: 27/11/2026. Baseline sorgenti:
d1de8f659b52605aa52941ea33e920db5d684bd7.
Ambiente: PostgreSQL nel container locale supabase_db_orto_app.
Il registro del database riporta 48 migrazioni, fino alla 20261125151100.
Le interrogazioni di catalogo sono state eseguite in transazioni di sola
lettura, terminate con ROLLBACK.

| Controllo | Evidenza locale |
|---|---|
| RLS | 38 tabelle in public e 3 in private con RLS attiva. Delle 44 tabelle individuate nelle dichiarazioni delle migrazioni, tre tabelle legacy del Catalogo sono state eliminate dal cutover 20260923154831. |
| Policy | 40 policy in public, di cui 37 SELECT, 2 UPDATE e 1 INSERT. Le migrazioni rimuovono quattro policy di scrittura su Orti e Stagioni e tre policy SELECT con le tabelle legacy del Catalogo. |
| Profili e operatori | Sei policy per authenticated confermate. I privilegi rilevati comprendono UPDATE su profiles.display_name e su workers.display_name, workers.notes e workers.is_active, oltre a INSERT sulle otto colonne di workers. |
| EXECUTE in public | Su 103 funzioni, authenticated dispone di EXECUTE su 103 e anon su una sola, la funzione trigger set_updated_at_and_row_version(). Le nove RPC di edit lock e takeover risultano eseguibili da authenticated e prive di EXECUTE per anon. |
| EXECUTE in private | Su 68 funzioni, authenticated dispone di EXECUTE su 7 e anon su nessuna. |

Fonti della verifica: pg_class, pg_namespace, pg_policies, pg_proc,
information_schema.column_privileges e has_function_privilege.
La concessione EXECUTE sulla funzione trigger descrive il privilegio
SQL rilevato. L'esposizione effettiva tramite Data API resta NV, come
lo stato remoto. NC-RC01-001 rimane aperta con priorità P1.

### 11.2. Configurazione Data API locale — S048

Nel container PostgREST di orto_app, PGRST_DB_SCHEMAS indica public e
graphql_public. PGRST_DB_EXTRA_SEARCH_PATH indica public ed extensions.

Le richieste GET senza credenziali a /rest/v1/ e /auth/v1/health sul
gateway locale hanno restituito HTTP 200. PostgreSQL, Auth e Kong
risultavano operativi al momento del controllo.

Le evidenze riguardano la configurazione runtime e la raggiungibilità
dei servizi. La verifica funzionale delle singole operazioni via Data
API e lo stato remoto restano NV.

### 11.3. Conclusione tecnica RC03 — S048

Ricognizione tecnica conclusa e approvata il 27/11/2026.
Le evidenze dei §§11.1–11.2 coprono il catalogo PostgreSQL installato,
i privilegi rilevati e la configurazione runtime della Data API locale.
La verifica funzionale delle singole operazioni via Data API e lo stato
remoto restano NV. NC-RC01-001 resta aperta con priorità P1.

Riconciliazioni tecniche concluse: 3/18. Riconciliazioni quantitative
concluse: 0/18. Riconciliazione successiva alla chiusura di RC03: RC04, Versioni e concorrenza.

## 12. Riutilizzo e collegamenti

RIUTILIZZARE:

- Helper di appartenenza.
- Helper di proprieta.
- Helper di accesso all'orto.
- Modello di separazione dei profili.

VERIFICARE:

- Privilegi dei nuovi domini.
- Policy RLS.
- Percorsi di scrittura diretta.
- Write Authority.
- Controllo della versione attesa.

Non utilizzare le policy esistenti
come modello completo di scrittura
senza considerare NC-RC01-001.

Collegamenti:

- ARC-002.
- DB-PROF-001.
- DB-VER-001.
- FLT-PROF-001.
- RC02.
- RC03.
- RC04.
- NC-RC01-001.

Nessuna modifica al database introdotta.
