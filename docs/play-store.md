# Google Play

How the Android app gets onto Google Play, and the texts and answers its forms ask for. The pages it links were read on 1 January 2027; Google changes them, so read the form before you copy an answer.

## Before the first upload

1. **Production is live.** The Google Play build starts on `https://app.velomine.eu`, the cloud. Whoever reviews it must reach it.
2. **The public pages are complete.** `velomine.eu/privacy/` names who runs Velomine, and `velomine.eu/delete-account/` is published.
3. **Choose the signing key.** Google Play signs what riders install. In *Test and release, App integrity*, upload the key CI already signs with (`ANDROID_KEYSTORE_BASE64`), before the first release to everyone. Then the APK from GitHub and the app from Google Play replace each other. With a key Google makes, a rider has to remove one to install the other.
4. **Make an account for the reviewer** on production: an ordinary member with a few activities, in a club with one other test member. Not the demo: it refuses blocking and deleting. Enter it under *App access*. Two-factor sign-in stays off.

## Every upload

The Release workflow attaches `velomine-vX.Y.Z.aab` to each GitHub release. Take it from a release of `main`, never from a `-dev` one, and upload it in the Play Console. Its build number is the workflow's run number, so each one is higher than the last.

A new personal developer account first needs a [closed test](https://support.google.com/googleplay/android-developer/answer/14151465): at least 12 testers opted in for 14 days in a row. The testers' addresses arrive at `VELOMINE__FEEDBACK__ADDRESS`, with the subject *Velomine Android tester*. Add them to the test's email list, then send them its opt-in link.

## The listing

| | English | Italian |
|---|---|---|
| Name (30) | Velomine: cycling log | Velomine: diario ciclismo |
| Short description (80) | Record rides, see your form, look after your bike. Your data stays yours. | Registra le uscite, segui la forma, cura la bici. I dati restano tuoi. |

Category: *Sports*. Contact: `hello@velomine.eu`, `https://velomine.eu`. Privacy policy: `https://velomine.eu/privacy/` (Italian listing: `https://velomine.eu/it/privacy/`).

**Full description, English**

> Every ride belongs to its rider.
>
> Velomine keeps your whole riding history in one place, tells you what it says about you, and helps you ride with your club.
>
> RECORD
> • Record with the screen off, with any Bluetooth heart-rate strap.
> • Bring your past rides: FIT, TCX and GPX files, or your whole Strava export.
>
> KNOW YOUR FORM
> • Fitness, fatigue and readiness, with a daily check-in.
> • Power curve, FTP and zones. No power meter needed: heart rate works too.
> • A training week built from your own rides.
>
> LOOK AFTER THE BIKE
> • The wear of every part, and a reminder before the chain gives out.
>
> RIDE TOGETHER
> • Clubs, club rides with a meeting point, and shared routes.
> • Your coach sees only what you choose to share.
>
> YOUR DATA
> • No ads, no selling your data, no public feed.
> • Hide the start and end of your rides near home.
> • Download or delete everything whenever you want.
> • Open source. Your club can run its own server, and the app connects to it.
>
> Bugs can happen, and that's why it's free for now. Tell us what breaks at velomine.eu/feedback.
>
> Velomine is for training, not for medical use. You must be 18 or older.

**Full description, Italian**

> Ogni uscita appartiene a chi l'ha pedalata.
>
> Velomine tiene tutta la tua storia in bici in un solo posto, ti dice cosa racconta di te e ti aiuta a pedalare con il tuo club.
>
> REGISTRA
> • Registra a schermo spento, con qualsiasi fascia cardio Bluetooth.
> • Porta le uscite passate: file FIT, TCX e GPX, o l'intero archivio di Strava.
>
> CONOSCI LA TUA FORMA
> • Forma, fatica e prontezza, con un check-in giornaliero.
> • Curva di potenza, FTP e zone. Non serve un misuratore di potenza: basta la frequenza cardiaca.
> • Una settimana di allenamento costruita dalle tue uscite.
>
> CURA LA BICI
> • L'usura di ogni componente e un promemoria prima che la catena ceda.
>
> PEDALA IN COMPAGNIA
> • Club, uscite con un punto di ritrovo e percorsi condivisi.
> • Il tuo allenatore vede solo ciò che scegli di condividere.
>
> I TUOI DATI
> • Niente pubblicità, nessuna vendita dei dati, nessuna bacheca pubblica.
> • Nascondi l'inizio e la fine delle uscite vicino a casa.
> • Scarica o elimina tutto quando vuoi.
> • Open source. Il tuo club può avere un proprio server e l'app si collega lì.
>
> Possono esserci errori, ed è per questo che per ora è gratis. Dicci cosa non funziona su velomine.eu/feedback.
>
> Velomine serve per allenarsi, non per uso medico. Devi avere almeno 18 anni.

**Pictures still to make:** the icon at 512 × 512 (from `docs/design/velomine-app-icon.svg`), a 1024 × 500 feature graphic, and 2 to 8 phone screenshots: Home, Record, Fitness, a bike, the club, a route. Take them with the demo's riders, never with a real member's data.

## The forms

Draft answers, from what the code does today. Whoever owns the account reads each one before sending it.

**App access.** Everything is behind a sign-in. Give the reviewer's email and password, and write: "The app opens on our cloud. Sign in with this account. To see blocking and reporting, open Club, Members, and the ⋯ menu beside the other member."

**Ads.** None.

**Content rating.** Category *all other app types*. Users can interact and share content: yes, with their club or with everyone on the server (names, routes, club rides). Exact location shared with other users: a rider can share a route, and a club ride shows its meeting point; no live position. No purchases.

**Target audience.** 18 and over only.

**Health apps.** *Activity and fitness*. Not a medical device, no research. The app reads heart rate from a Bluetooth strap and does not use Health Connect.

**Account deletion.** `https://velomine.eu/delete-account/`. Deleting only some data without the account: yes, at the same address.

**Data safety.** Collected, encrypted in transit, and deletable on request. Nothing is sold or used for ads.

| Data | Purpose | Required or optional |
|---|---|---|
| Name, email address, user id | Account, app functions | Required |
| Precise location (in recorded activities and routes) | App functions | Optional |
| Health info (wellbeing check-in), fitness info (activities, heart rate, power, weight) | App functions, personalisation | Optional |
| Files (activity files), other content (notes, routes, club rides, reports) | App functions | Optional |
| Crash logs, diagnostics, app interactions | Analytics | Optional, off until the rider turns it on |

*Shared* with others: answer no for the providers that only work for Velomine, and for what riders share themselves. Google counts neither as sharing.

**Foreground service permissions.** One video for each, from an unlocked phone: start the action, leave the app, show the notification, come back, stop.

- `location`: "The rider taps Start to record a ride. The app must keep reading GPS with the screen off, or the route, distance and speed have gaps. A notification shows for the whole recording, and it ends when the rider taps Stop."
- `connectedDevice`: "While a ride is recorded, the app stays connected to the rider's Bluetooth heart-rate strap, which they paired in the app. The connection ends with the recording."

**Location.** The app does not ask for background location (`ACCESS_BACKGROUND_LOCATION`). Recording is a foreground service that the rider starts. The first Start shows how the location is used and waits for *Accept* before Android's own question; show that in the first seconds of the `location` video.
