---
title: Club e allenatori
description: Entrare in un club o avviarne uno, pianificare le attività e cosa può vedere un allenatore.
---

Puoi pedalare da solo e unirti a un club quando vuoi. Puoi uscirne in qualsiasi momento, e le tue attività restano tue. Chi non è in un club vede una riga discreta sopra il Diario, *Pedala al tuo ritmo*, con *Vedi i club* e *Non ora* (che la nasconde per sempre).

## Entrare

**Dove si trova:** Club (quando non ne sei in nessuno). La voce del menu è solo *Club* finché non entri in un club; dopo porta il nome del tuo club.

Ci sono tre modi per entrare, affiancati:

- **Con un codice.** **Club › *Entra con un codice***. Il proprietario condivide un codice di accesso o un link; aprilo e sei dentro.
- **Club vicino a te.** **Club › *Club vicino a te***, oppure Attività › Diario › *Vedi i club*. Ordinati per distanza dalla tua posizione o da un luogo salvato, allargati con i chip del raggio. La tua posizione serve solo a ordinare l'elenco e non viene conservata. **› *Chiedi di entrare*** invia una richiesta, con una parola facoltativa per il proprietario. Puoi avere una sola richiesta aperta, mostrata come *In attesa di {club}* con *Annulla richiesta*; chiederne un altro ritira la precedente.
- **Avvia un club.** **Club › *Avvia un club***: un nome, un luogo scelto sulla mappa, e se i ciclisti vicini possono trovarlo. Su un server self-hosted è disponibile quando `VELOMINE__ACCOUNTS__CLUBCREATIONENABLED` è attivo.

Il proprietario decide su ogni richiesta (**Club › Richieste di ingresso**). Un nuovo membro entra come ciclista.

## La pagina del tuo club

**Dove si trova:** Club. La pagina mostra il nome del club con il tuo ruolo e il numero dei membri, e una scheda per ogni parte, ognuna collegata alla sua pagina completa: attività del club, percorsi, atleti e ciò che condividi. Proprietari e allenatori vedono anche il piano (per esempio *24 di 50* membri), il codice di accesso, le richieste di ingresso, i membri e la posizione.

- **Club › `⋯`** contiene *Esci dal club* per un membro, o *Nuovo codice* per il proprietario (il proprietario non può uscire). Entrambi chiedono conferma.

## Ruoli

**Dove si trova:** Club › Membri. Ogni riga di membro ha un menu per cambiarne il ruolo.

| Ruolo | Può |
|-------|-----|
| **Membro** | Vedere le attività del club, parteciparvi, condividere ciò che sceglie. |
| **Allenatore** | Inoltre pianificare le attività del club e leggere ciò che gli atleti condividono con lui. |
| **Amministratore** | Inoltre gestire i membri e i loro ruoli, e moderare i percorsi condivisi con il club. |

Un amministratore del club non ottiene alcun accesso ai dati di un ciclista dal proprio ruolo.

## Attività del club e percorsi

**Dove si trova:** Club › Attività del club.

- La pagina è il calendario del club: ogni attività ha data, orario e luogo di ritrovo, un ritmo, e può avere un percorso. Mostra se ci sei, se è al completo o se è annullata.
- **Club › Attività del club › *Pianifica un'attività*** (proprietari e allenatori) è un modulo con i dettagli, il ritmo, il numero di posti e un percorso facoltativo.
- **Club › Attività del club › un'attività › *Ci sono* / *Non vengo più*** iscrive o cancella. La pagina mostra anche ritmo, no-drop e posti, il punto di ritrovo, il percorso, le note e chi partecipa. Chi pianifica ha il menu `⋯` con *Modifica l'attività* e *Annulla l'attività*, entrambe con conferma.
- Un'attività a cui hai aderito compare in [Attività › Prossime](/docs/it/activities-and-recording/#prossime) nel suo giorno. Ciò che registri è tuo; il club non apprende nulla dal fatto che tu l'abbia avviata.
- **Club › Attività del club › `⋯` › Abbonamento al calendario** dà un indirizzo privato che la tua app di calendario può seguire. L'indirizzo viene mostrato una sola volta ed è un segreto: *Sostituisci* termina il vecchio, e *Ferma l'indirizzo* lo rimuove.
- **Percorsi** è una tua pagina nel menu, non quella del club: ogni ciclista sceglie se mostrare un percorso al club, e il club lo vede con il nome del ciclista. Vedi [Percorsi](/docs/it/routes/).

## Allenatori e atleti

**Dove si trova:** Piano › Atleti (per gli allenatori; la scheda Atleti nella pagina del club apre lo stesso elenco).

Un allenatore vede solo ciò che ogni ciclista condivide, e solo in lettura. L'elenco mostra i membri che condividono con te; aprirne uno mostra dei chip per ciò che è condiviso e una scheda per ogni parte: attività, allenamento, percorsi, benessere (punteggi e RPE, mai le note). Con le attività condivise e l'allenamento automatico attivo, una scheda **Piano** mostra l'obiettivo e le sessioni della settimana, pianificate accanto a quelle fatte. **Atleti › un atleta › un'attività** apre un'attività condivisa; senza una concessione per il percorso non ha la mappa.

Tutto ciò che apri viene registrato per il ciclista, che può leggerlo. Vedi [Privacy e condivisione](/docs/it/privacy-and-sharing/).
