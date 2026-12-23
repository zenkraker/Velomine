---
title: Backup e aggiornamenti
description: Fai il backup di un server Velomine, aggiornalo e torna indietro.
---

## Backup

Salva tre cose, **insieme**:

- il database: `docker compose exec postgres pg_dump -Fc -U velomine velomine > velomine.dump`
- il volume `velomine-files`: i file delle uscite caricati, conservati così come arrivati.
- il volume `velomine-keys`. Senza le chiavi, tutti i membri vengono disconnessi e i vecchi link smettono di funzionare.

Per ripristinare, rimetti i volumi, avvia lo stack e carica il dump nel database vuoto con `pg_restore`.

Ogni ciclista può anche esportare tutto dall'app, compresi i file originali delle uscite. È la sua copia personale, non sostituisce il tuo backup.

## Aggiornare

1. Imposta la nuova `VELOMINE_VERSION` in `.env`.
2. Esegui `docker compose pull && docker compose up -d --wait`.

Le modifiche al database vengono applicate all'avvio. La pagina [Releases](https://github.com/zenkraker/Velomine/releases) elenca ogni versione.

**L'immagine del database è cambiata nella release che aggiunge la ricerca dei percorsi (0.2.2).** Il database incluso ora è `pgvector/pgvector` invece di `postgres:17`: PostgreSQL 17 con l'estensione pgvector. La versione maggiore è la stessa, quindi i dati non richiedono dump e ripristino. Al primo avvio viene abilitata l'estensione `vector`.

La nuova immagine si basa su un Debian più vecchio di `postgres:17`, quindi un database esistente può registrare `database "velomine" has a collation version mismatch`. Non si rompe nulla subito, ma gli indici sui testi potrebbero essere ordinati male. Dopo l'aggiornamento esegui una volta i due comandi qui sotto. Servono anche a un database creato o usato con la 0.3.2 o la 0.3.3 quando lasci quelle release, perché solo loro usavano un Debian più recente:

```
docker compose exec postgres psql -U velomine -d velomine -c 'REINDEX DATABASE velomine;'
docker compose exec postgres psql -U velomine -d velomine -c 'ALTER DATABASE velomine REFRESH COLLATION VERSION;'
```

Fai prima il backup descritto sopra. Se usi un tuo server PostgreSQL, l'utente del database deve poter creare l'estensione: installala una volta come superutente con `CREATE EXTENSION vector;`, altrimenti il server non parte.

**`docker-compose.yml` ora si chiama `compose.yml`.** Se hai clonato il repository non cambia nulla: il nome del progetto, i tuoi dati, il tuo `.env` e un tuo `docker-compose.override.yml` continuano a funzionare. Se hai copiato il singolo file, scarica `compose.yml` ed elimina quello vecchio. Uno script che indica il vecchio file con `-f` deve usare il nuovo nome, e `compose.development.yaml` ora si chiama `compose.local.yml`.

## Tornare indietro

Rimetti la `VELOMINE_VERSION` precedente ed esegui lo stesso comando. Ogni modifica al database resta compatibile con la release precedente, quindi tornare indietro di **una** versione è sicuro. Per andare più indietro non c'è garanzia: ripristina invece un backup fatto prima dell'aggiornamento.

Tornare indietro oltre la release che aggiunge la ricerca dei percorsi è sicuro solo finché il database resta sull'immagine `pgvector/pgvector`. Non rimettere `postgres:17` sotto un database già aggiornato: ripristina il backup fatto prima dell'aggiornamento.
