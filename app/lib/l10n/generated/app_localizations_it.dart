// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get navRides => 'Diario';

  @override
  String get navActivities => 'Attività';

  @override
  String get navRoutes => 'Percorsi';

  @override
  String get routeRideThis => 'Pedala questo percorso';

  @override
  String get actionLoadNext => 'caricare cosa puoi pedalare oggi';

  @override
  String get actionPickRoute => 'scegliere questo percorso per Prossime';

  @override
  String get actionUnpickRoute => 'togliere questo percorso da Prossime';

  @override
  String get navPlan => 'Piano';

  @override
  String get navCondition => 'La mia condizione';

  @override
  String get conditionSubtitle =>
      'Tutti i numeri che Velomine usa. Le modifiche si salvano da sole.';

  @override
  String get conditionHeartTitle => 'Cuore';

  @override
  String get conditionBodyTitle => 'Corpo';

  @override
  String get conditionHistory => 'Cronologia';

  @override
  String conditionFtpPerKilo(String perKilo, String weight) {
    return '$perKilo W/kg a $weight';
  }

  @override
  String get conditionNoPowerRides =>
      'Ancora nessuna uscita con la potenza. Aggiungi il tuo FTP se lo conosci.';

  @override
  String get conditionOptional => 'Facoltativo · aggiungilo se lo conosci';

  @override
  String get conditionSetByYou => 'Impostato da te';

  @override
  String conditionMaxHeartEstimate(int bpm) {
    return 'Stimata dalla tua età: $bpm';
  }

  @override
  String conditionSuggests(String value, String date) {
    return 'Velomine suggerisce $value dalla tua uscita del $date';
  }

  @override
  String zonesPowerHeading(int count, String ftp) {
    return 'Potenza · $count zone dall\'FTP di $ftp W';
  }

  @override
  String zonesHeartThresholdHeading(int count, String bpm) {
    return 'Frequenza cardiaca · $count zone dalla soglia di $bpm bpm';
  }

  @override
  String zonesHeartMaxHeading(int count, String bpm) {
    return 'Frequenza cardiaca · $count zone dal massimo di $bpm bpm';
  }

  @override
  String zoneBelow(int to, String unit) {
    return '< $to $unit';
  }

  @override
  String zoneAbove(int from, String unit) {
    return '> $from $unit';
  }

  @override
  String get workshopRowHelp => 'Ogni bici che usi e di cosa ha bisogno.';

  @override
  String get navGoals => 'Obiettivi';

  @override
  String get navClubRides => 'Attività del club';

  @override
  String get navSharing => 'Condivisioni';

  @override
  String get navTotals => 'Totali';

  @override
  String get nextEvent => 'Prossimo evento';

  @override
  String get dayUnit => 'giorno';

  @override
  String get daysUnit => 'giorni';

  @override
  String get privacyCardTitle => 'I tuoi dati sono tuoi.';

  @override
  String get privacyCardBody => 'Privati finché non li condividi.';

  @override
  String get ridesSubtitle => 'Le tue attività e le tue gare.';

  @override
  String get rideDetailTitle => 'Attività';

  @override
  String get navRecord => 'Registra';

  @override
  String get navRecording => 'In corso';

  @override
  String get navRecordingPaused => 'In pausa';

  @override
  String get navProgress => 'Progressi';

  @override
  String get navWorkshop => 'Officina';

  @override
  String get navAdmin => 'Admin';

  @override
  String get accountMenu => 'Account';

  @override
  String get recordPermissionHelp =>
      'All\'avvio l\'app chiede la posizione e mostra una notifica mentre registra, anche a schermo spento.';

  @override
  String get rideNoData => 'Nessun dato';

  @override
  String get notifications => 'Notifiche';

  @override
  String notificationsUnread(int count) {
    return 'Notifiche, $count non lette';
  }

  @override
  String get sendFeedback => 'Invia un feedback';

  @override
  String get signOut => 'Esci';

  @override
  String themeTooltip(String name) {
    return 'Tema: $name';
  }

  @override
  String get themeSystem => 'Segui il dispositivo';

  @override
  String get themeLight => 'Giorno';

  @override
  String get themeDark => 'Notte';

  @override
  String get appearanceLabel => 'Aspetto';

  @override
  String get appearanceHelp => 'Disponibile in ogni tema colori.';

  @override
  String get paletteLabel => 'Tema colori';

  @override
  String get paletteHelp => 'Imposta l\'accento e i colori delle superfici.';

  @override
  String get paletteVolt => 'Volt';

  @override
  String get paletteRoad => 'Strada';

  @override
  String get paletteGravel => 'Gravel';

  @override
  String get paletteMtb => 'MTB';

  @override
  String get language => 'Lingua';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get units => 'Unità';

  @override
  String get unitsMetric => 'Metriche (km, kg)';

  @override
  String get unitsImperial => 'Imperiali (miglia, lb)';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'tu@esempio.it';

  @override
  String get password => 'Password';

  @override
  String get passwordConfirmHint => 'Reinserisci la password';

  @override
  String get passwordNewHint => 'Almeno 10 caratteri';

  @override
  String get nameHint => 'Alex Rivera';

  @override
  String get passwordSignInHint => 'La tua password';

  @override
  String get name => 'Nome';

  @override
  String get showPassword => 'Mostra password';

  @override
  String get hidePassword => 'Nascondi password';

  @override
  String get staySignedIn => 'Resta connesso';

  @override
  String get pressBackAgain => 'Premi di nuovo indietro per uscire';

  @override
  String get signInHelp => 'Accedi per vedere le tue attività e la tua forma.';

  @override
  String get signInTitle => 'Bentornato';

  @override
  String get signIn => 'Accedi';

  @override
  String get change => 'Cambia';

  @override
  String get tryAgain => 'Riprova';

  @override
  String continueWith(String provider) {
    return 'Continua con $provider';
  }

  @override
  String get createAccount => 'Crea un account';

  @override
  String get registerCaption => 'Nuovo account';

  @override
  String get createAccountAction => 'Crea account';

  @override
  String get haveAccount => 'Ho già un account';

  @override
  String get backToSignIn => 'Torna all\'accesso';

  @override
  String get passwordHint =>
      'Almeno 10 caratteri, con una maiuscola, una minuscola e un numero.';

  @override
  String get registeredReady =>
      'Il tuo account è pronto. Accedi per iniziare a pedalare.';

  @override
  String get registeredPending =>
      'Un amministratore deve approvare il tuo accesso.';

  @override
  String registeredCheckEmail(String email) {
    return 'Link inviato a $email.';
  }

  @override
  String get resendShort => 'Reinvia';

  @override
  String get resendVerification => 'Invia di nuovo il link';

  @override
  String get resendVerificationSent => 'Inviato. Potrebbe volerci un minuto.';

  @override
  String get resendVerificationTooMany =>
      'Troppe richieste. Riprova tra 15 minuti.';

  @override
  String get resendVerificationUnavailable =>
      'Questo server non invia email, quindi non c\'è nulla da reinviare.';

  @override
  String get verifyEmailTitle => 'Conferma la tua email';

  @override
  String get verifyEmailContinue => 'Continua con l\'accesso';

  @override
  String get verifyEmailReadyDetail =>
      'Accedi per iniziare a pedalare, vedere i piani del team e registrare le sedute.';

  @override
  String get verifyEmailReadyHeading => 'Il tuo account è pronto';

  @override
  String get verifyEmailReadySubtitle => 'Il tuo account Velomine è attivo.';

  @override
  String get verifyEmailReadyTitle => 'Account pronto';

  @override
  String get verifyEmailWorking => 'Sto confermando il tuo indirizzo…';

  @override
  String get verifyEmailInvalid =>
      'Questo link non è valido o è scaduto. Accedi per chiederne uno nuovo.';

  @override
  String get verifyEmailSendAgain => 'Invia un nuovo link';

  @override
  String get verifyEmailResent => 'Un nuovo link è in arrivo.';

  @override
  String soloTrialActive(int days) {
    return 'Prova solo · $days giorni rimasti';
  }

  @override
  String get soloTrialLastDay => 'Prova solo · ultimo giorno';

  @override
  String get soloTrialEnded => 'Prova solo · terminata';

  @override
  String get authEmailNotConfirmed =>
      'Conferma la tua email prima di accedere.';

  @override
  String get authWrongPassword => 'Email o password non corrette.';

  @override
  String get authNotApproved =>
      'Il tuo account è in attesa di approvazione da parte di un amministratore.';

  @override
  String get authLockedOut => 'Troppi tentativi falliti. Riprova tra 5 minuti.';

  @override
  String get authSignUpClosed =>
      'Le nuove registrazioni sono chiuse su questo server.';

  @override
  String get authWeakPassword =>
      'La password deve avere almeno 10 caratteri, con una maiuscola, una minuscola e un numero.';

  @override
  String get authEmailTaken => 'Esiste già un account con questa email.';

  @override
  String get authUnavailable => 'Impossibile raggiungere il server. Riprova.';

  @override
  String get authWrongCode =>
      'Il codice non corrisponde. Controlla la tua app e riprova.';

  @override
  String get twoFactorTitle => 'Accesso a due fattori';

  @override
  String get twoFactorStepTitle => 'Inserisci il tuo codice';

  @override
  String twoFactorHelp(String email) {
    return 'Inserisci il codice di 6 cifre della tua app di autenticazione per $email.';
  }

  @override
  String get twoFactorCode => 'Codice di verifica';

  @override
  String get twoFactorRecoveryHint =>
      'Oppure inserisci un codice di recupero di 8 caratteri.';

  @override
  String get twoFactorCodeHint => '000 000';

  @override
  String get twoFactorVerify => 'Verifica';

  @override
  String get twoFactorStateOn => 'L\'accesso a due fattori è attivo.';

  @override
  String get twoFactorIntro =>
      'Dopo la password inserisci un codice della tua app di autenticazione. È facoltativo e puoi disattivarlo quando vuoi.';

  @override
  String get twoFactorNoPassword =>
      'Questo account accede con l\'accesso singolo, che è già un secondo passaggio.';

  @override
  String get twoFactorStartSetup => 'Inizia la configurazione';

  @override
  String get twoFactorKeyHelp =>
      'Digita questa chiave nella tua app di autenticazione, poi inserisci il codice che mostra.';

  @override
  String get twoFactorKey => 'Chiave';

  @override
  String get twoFactorPassword => 'La tua password';

  @override
  String get twoFactorCodeLabel => 'Codice dall\'app';

  @override
  String get twoFactorEnable => 'Attiva';

  @override
  String get twoFactorDisable => 'Disattiva';

  @override
  String get twoFactorRegenerate => 'Nuovi codici di recupero';

  @override
  String get twoFactorRecoveryTitle => 'Codici di recupero';

  @override
  String get twoFactorRecoveryHelp =>
      'Salvali in un posto sicuro. Ognuno funziona una volta, al posto del codice dell\'app.';

  @override
  String get twoFactorSetupTitle => 'Configura un\'app di autenticazione';

  @override
  String get ssoEmailNotVerified =>
      'Il tuo provider di accesso non ha verificato il tuo indirizzo email.';

  @override
  String get ssoNoAccount =>
      'Non esiste ancora un account per te qui. Chiedi a un amministratore.';

  @override
  String get ssoLockedOut =>
      'Questo account è bloccato. Riprova tra qualche minuto.';

  @override
  String get ssoNoEmail =>
      'Il tuo provider di accesso non ha condiviso un indirizzo email.';

  @override
  String get ssoFailed => 'L\'accesso singolo non ha funzionato. Riprova.';

  @override
  String get ssoGeneric => 'accesso singolo';

  @override
  String get setupTitle => 'Collegati a un server';

  @override
  String get setupCaption => 'Connessione';

  @override
  String get setupServerAddress => 'Indirizzo del server';

  @override
  String get setupServerHint => 'https://club.velomine.eu';

  @override
  String get setupHttpsHint =>
      'HTTPS è consigliato per l\'accesso e la sincronizzazione delle attività.';

  @override
  String get setupInsecure =>
      'Questo indirizzo non è cifrato. Usalo solo su una rete di cui ti fidi, oppure chiedi all\'amministratore un indirizzo https.';

  @override
  String get setupConnect => 'Connetti';

  @override
  String get setupHelp =>
      'Inserisci l\'indirizzo del server Velomine del tuo club o self-hosted.';

  @override
  String get setupInvalidAddress =>
      'Inserisci un indirizzo di server valido, per esempio https://club.velomine.eu.';

  @override
  String get setupUnreachable =>
      'Impossibile raggiungere questo server. Controlla l\'indirizzo e riprova.';

  @override
  String get setupSaveFailed => 'Impossibile salvare l\'indirizzo. Riprova.';

  @override
  String get failureRejected =>
      'Il server non ha accettato la richiesta. Controlla i valori.';

  @override
  String get failureMissing => 'Non esiste più.';

  @override
  String get failureConflict => 'Non è consentito.';

  @override
  String get failureMail =>
      'Il server di posta non l\'ha accettato. Controlla le impostazioni email.';

  @override
  String get failureWrongConfirmation =>
      'Non corrisponde. Non è stato eliminato nulla.';

  @override
  String get failureLastAdmin =>
      'Sei l\'unico amministratore. Nomina prima qualcun altro.';

  @override
  String get failureSoleClubOwner =>
      'Questo account è proprietario di un club con altri membri. Prima l\'amministratore del server deve nominare proprietario un altro membro.';

  @override
  String get failureSessionEnded => 'La sessione è terminata. Accedi di nuovo.';

  @override
  String get failureForbidden => 'Il tuo account non può farlo.';

  @override
  String get failureDemoLocked =>
      'Nella demo questo è disattivato, perché tutti condividono questi account.';

  @override
  String get failureTooMany =>
      'Troppe richieste. Attendi un momento e riprova.';

  @override
  String get failureUnreachable =>
      'Impossibile raggiungere il server. Riprova.';

  @override
  String failureFailed(String action, int code) {
    return 'Impossibile $action ($code). Riprova.';
  }

  @override
  String get actionGeneral => 'farlo';

  @override
  String get actionLoadRides => 'caricare le tue attività';

  @override
  String get actionUploadRide => 'caricare questo file';

  @override
  String get actionLoadRide => 'caricare questa attività';

  @override
  String get actionChangeRideBike => 'cambiare la bici';

  @override
  String get actionDeleteRide => 'eliminare l\'attività';

  @override
  String get actionLoadBikes => 'caricare le tue bici';

  @override
  String get actionAddBike => 'aggiungere la bici';

  @override
  String get actionLoadBike => 'caricare questa bici';

  @override
  String get actionSaveBike => 'salvare la bici';

  @override
  String get actionSetDefaultBike => 'impostare la predefinita';

  @override
  String get actionDeleteBike => 'eliminare la bici';

  @override
  String get actionAddPart => 'aggiungere il componente';

  @override
  String get actionSavePart => 'salvare il componente';

  @override
  String get actionRemovePart => 'rimuovere il componente';

  @override
  String get actionLoadProgress => 'caricare i tuoi progressi';

  @override
  String get actionAddGoal => 'aggiungere l\'obiettivo';

  @override
  String get actionChangeGoal => 'modificare l\'obiettivo';

  @override
  String get actionDeleteGoal => 'eliminare l\'obiettivo';

  @override
  String get actionSaveWellbeing => 'salvare come ti senti';

  @override
  String get actionSetFtp => 'impostare il tuo FTP';

  @override
  String get actionLoadAdmin => 'caricare le pagine admin';

  @override
  String get actionReloadAccounts => 'ricaricare gli account';

  @override
  String get actionApproveAccount => 'approvare l\'account';

  @override
  String get actionChangeRoles => 'cambiare i ruoli';

  @override
  String get actionLockAccount => 'bloccare l\'account';

  @override
  String get actionUnlockAccount => 'sbloccare l\'account';

  @override
  String get actionDeleteAccount => 'eliminare l\'account';

  @override
  String get actionSendTestEmail => 'inviare l\'email di prova';

  @override
  String get actionSaveSettings => 'salvare le impostazioni';

  @override
  String get actionLoadProfile => 'caricare il tuo profilo';

  @override
  String get actionPrepareData => 'preparare i tuoi dati';

  @override
  String get actionSaveProfile => 'salvare il tuo profilo';

  @override
  String get actionLoadNotifications => 'caricare le tue notifiche';

  @override
  String get actionMarkRead => 'segnarla come letta';

  @override
  String get actionMarkAllRead => 'segnarle come lette';

  @override
  String get actionLoadClub => 'caricare il tuo club';

  @override
  String get actionJoinClub => 'entrare nel club';

  @override
  String get actionLeaveClub => 'uscire dal club';

  @override
  String get actionRotateJoinCode => 'creare un nuovo codice di accesso';

  @override
  String get actionChangeClubRole => 'cambiare il ruolo del membro';

  @override
  String get actionLoadAdminClubs => 'caricare i club';

  @override
  String get actionCreateClub => 'creare il club';

  @override
  String get actionUpdateClub => 'modificare il club';

  @override
  String get actionSetClubOwner => 'nominare il proprietario';

  @override
  String get actionLoadSharing => 'caricare le tue scelte di condivisione';

  @override
  String get actionSaveSharing => 'salvare le tue scelte di condivisione';

  @override
  String get actionLoadPrivacy => 'caricare le tue scelte di privacy';

  @override
  String get actionSavePrivacy => 'salvare le tue scelte di privacy';

  @override
  String get actionLoadConnections => 'caricare i servizi collegati';

  @override
  String get actionChangeConnection => 'modificare questo collegamento';

  @override
  String get actionLoadAthletes => 'caricare gli atleti';

  @override
  String get actionLoadAthlete => 'caricare l\'atleta';

  @override
  String get actionLoadCoachRide => 'caricare questa attività';

  @override
  String get navClub => 'Club';

  @override
  String get joinTitle => 'Entra in un club';

  @override
  String get joinCode => 'Codice di accesso';

  @override
  String get joinAction => 'Entra';

  @override
  String get joinSkip => 'Continua senza club';

  @override
  String get joinInvalid =>
      'Il codice non è corretto, oppure il club non accetta nuovi membri.';

  @override
  String get joinAlready => 'Sei già in un club.';

  @override
  String get clubJoinWithCode => 'Entra con un codice';

  @override
  String get clubSubtitle =>
      'Il tuo club, le sue attività e le persone che ne fanno parte.';

  @override
  String get clubInactive =>
      'Questo club non è attivo. Le iscrizioni sono chiuse.';

  @override
  String get clubOwner => 'Proprietario';

  @override
  String get clubCoach => 'Allenatore';

  @override
  String get clubMemberRole => 'Corridore';

  @override
  String get clubMembers => 'Membri';

  @override
  String clubMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membri',
      one: '1 membro',
    );
    return '$_temp0';
  }

  @override
  String get clubJoinCode => 'Codice di accesso';

  @override
  String get clubJoinCodeHelp =>
      'Condividi questo codice o il link con chi deve entrare.';

  @override
  String get clubNewCode => 'Rigenera il codice di accesso';

  @override
  String get clubNewCodeConfirm =>
      'Il vecchio codice smette subito di funzionare. Continuare?';

  @override
  String get clubAthletesHelp =>
      'Vedi attività condivise, prontezza e carico di allenamento degli atleti del club.';

  @override
  String get clubLeave => 'Esci dal club';

  @override
  String get clubLeaveTitle => 'Uscire da questo club?';

  @override
  String get clubLeaveBody =>
      'Puoi rientrare con un nuovo codice. Le tue attività restano tue.';

  @override
  String get clubOwnerCannotLeave =>
      'Il proprietario non può uscire. Chiedi all\'amministratore del server di nominare prima un altro proprietario.';

  @override
  String get clubMakeCoach => 'Rendi allenatore';

  @override
  String get clubMakeMember => 'Rendi corridore';

  @override
  String clubMemberJoined(String date) {
    return 'Iscritto dal $date';
  }

  @override
  String get clubCopy => 'Copia';

  @override
  String get sharingTitle => 'Cosa condividi';

  @override
  String get sharingHelp =>
      'Esce dal tuo account solo ciò che attivi. Il club vede sempre il tuo nome e il tuo posto nella lista.';

  @override
  String get shareRides => 'Attività';

  @override
  String get shareAnalytics => 'Allenamento';

  @override
  String get shareRoutes => 'Percorsi';

  @override
  String get routesNeedRides =>
      'Attiva prima le attività; i percorsi aggiungono la mappa.';

  @override
  String get shareStatsConfirmTitle => 'Condividere con i tuoi allenatori?';

  @override
  String get shareStatsConfirmBody =>
      'I tuoi allenatori vedranno tutti i valori delle tue attività: potenza, frequenza cardiaca, velocità, cadenza, dislivello, temperatura e l\'allenamento che ne deriva. Possono solo guardare; le attività restano tue da modificare o eliminare. La mappa richiede Percorsi, e anche allora l\'inizio, la fine e i tuoi luoghi salvati restano nascosti.';

  @override
  String get shareWellbeingConfirmTitle =>
      'Condividere il tuo benessere con i tuoi allenatori?';

  @override
  String get shareWellbeingConfirmBody =>
      'I tuoi allenatori vedranno i punteggi del tuo check-in giornaliero e quanto è stata dura ogni attività. Sono dati sulla salute, per questo te lo chiediamo prima. Le tue note restano private e puoi smettere di condividere in qualsiasi momento.';

  @override
  String get shareConfirmAction => 'Condividi';

  @override
  String get privacyTitle => 'Privacy delle attività';

  @override
  String get privacyHelp =>
      'Cosa il tuo club e i tuoi allenatori non vedono mai dei tuoi percorsi. Tu vedi sempre tutto.';

  @override
  String get privacyTrimTitle => 'Nascondi inizio e fine';

  @override
  String get privacyTrimStart => 'Inizio';

  @override
  String get privacyTrimEnd => 'Fine';

  @override
  String get privacyTrimHelp =>
      'Metri nascosti all\'inizio e alla fine di ogni attività. 0 tiene tutto.';

  @override
  String get privacyZonesTitle => 'Luoghi salvati';

  @override
  String get privacyZonesHelp =>
      'Ogni attività nasconde fino a un miglio intorno a questi luoghi, e la linea del percorso si interrompe lì. Al massimo dieci luoghi.';

  @override
  String get privacyZonesEmpty => 'Nessun luogo salvato.';

  @override
  String get privacyAddZone => 'Aggiungi un luogo';

  @override
  String get privacyZoneName => 'Nome';

  @override
  String get privacyZoneRadius => 'Raggio';

  @override
  String get privacyZoneRadiusHelp =>
      'Da 200 a 1609 metri, cioè da 0,1 a 1,0 miglia.';

  @override
  String privacyZoneDelete(String name) {
    return 'Rimuovi $name';
  }

  @override
  String get privacyErrorRadius =>
      'Scegli un raggio da 200 a 1609 metri (da 0,1 a 1,0 miglia).';

  @override
  String get privacyErrorName => 'Dai un nome al luogo.';

  @override
  String get privacyErrorTrim =>
      'Scegli da 0 a 5000 metri per ogni estremo (da 0 a 3,1 miglia).';

  @override
  String get privacyRidePrivacy => 'Privacy delle attività';

  @override
  String get privacyRidePrivacyHelp =>
      'Cosa vedono il tuo allenatore e i link condivisi.';

  @override
  String get viewsTitle => 'Chi ha guardato';

  @override
  String get viewsEmpty => 'Nessuno ha ancora guardato.';

  @override
  String get athletesTitle => 'Atleti';

  @override
  String get athletesSubtitle =>
      'I membri che condividono con te le attività o gli allenamenti.';

  @override
  String get athletesEmpty =>
      'Nessun atleta condivide ancora con te. I membri attivano la condivisione nella scheda Club.';

  @override
  String lastRideOn(String date) {
    return 'Ultima attività $date';
  }

  @override
  String get days7 => '7 giorni';

  @override
  String get days42 => '42 giorni';

  @override
  String get sharesRides => 'Attività';

  @override
  String get sharesTraining => 'Allenamento';

  @override
  String get sharesRoutes => 'Percorsi';

  @override
  String get coachAthleteNotFound => 'Questo atleta non condivide con te.';

  @override
  String get coachRideNotFound => 'Questa attività non è condivisa con te.';

  @override
  String get coachReadOnly => 'Condivisa dall\'atleta, sola lettura.';

  @override
  String get coachNoRides => 'Nessuna attività condivisa.';

  @override
  String get coachPlan => 'Piano';

  @override
  String coachPlanPlannedRidden(String planned, String ridden) {
    return '$planned previsto · $ridden fatto';
  }

  @override
  String get routeNotShared => 'L\'atleta non ha condiviso il percorso.';

  @override
  String get adminClubs => 'Club';

  @override
  String get adminCreateClub => 'Crea club';

  @override
  String get adminClubName => 'Nome del club';

  @override
  String get adminClubOwnerEmail => 'Email del proprietario';

  @override
  String get adminClubOwnerHelp =>
      'Un account esistente, che diventa proprietario del club.';

  @override
  String get adminClubActive => 'Attivo';

  @override
  String get adminClubInactive => 'Inattivo';

  @override
  String get adminClubPlanEnded => 'Piano terminato';

  @override
  String get adminClubActivate => 'Attiva club';

  @override
  String get adminClubDeactivate => 'Disattiva club';

  @override
  String get adminClubActiveHelp =>
      'Un club inattivo mantiene membri e attività, ma nessuno può iscriversi finché non lo riattivi.';

  @override
  String get adminPeopleAndRides => 'Persone e attività';

  @override
  String get adminServer => 'Server';

  @override
  String get adminClubJoinCode => 'Codice di accesso';

  @override
  String get adminNoClubs => 'Nessun club. Crea il primo.';

  @override
  String get changeOwner => 'Cambia proprietario';

  @override
  String get chooseOwner => 'Scegli il nuovo proprietario';

  @override
  String get errorClubName => 'Dai un nome al club.';

  @override
  String get errorClubOwner => 'Inserisci l\'email del proprietario.';

  @override
  String notificationRideReady(String subject) {
    return 'La tua attività $subject è pronta.';
  }

  @override
  String notificationRideFailed(String subject) {
    return 'Impossibile leggere $subject.';
  }

  @override
  String notificationRideDuplicate(String subject) {
    return '$subject era già stata caricata, quindi è nascosta.';
  }

  @override
  String notificationSignupWaiting(String subject) {
    return '$subject si è iscritto e attende l\'approvazione.';
  }

  @override
  String notificationPartSoon(String subject) {
    return '$subject è quasi usurato.';
  }

  @override
  String notificationPartWorn(String subject) {
    return '$subject è usurato. È ora di sostituirlo.';
  }

  @override
  String get rideErrorCorrupt => 'Il file è danneggiato o incompleto.';

  @override
  String get rideErrorInvalid => 'Questo non è un file di un\'attività.';

  @override
  String get rideErrorUnsupported =>
      'Sono supportati solo i file FIT, GPX e TCX.';

  @override
  String get rideErrorNotCycling => 'Questa non è un\'attività di ciclismo.';

  @override
  String get rideErrorNoTimestamps => 'Il file non ha indicatori di tempo.';

  @override
  String get rideErrorNoRecords => 'Il file non contiene dati utilizzabili.';

  @override
  String get rideErrorTooLarge => 'Il file è troppo grande.';

  @override
  String get rideErrorUnknown =>
      'Il server non è riuscito a leggere questo file.';

  @override
  String get uploadRide => 'Carica attività';

  @override
  String get uploading => 'Caricamento…';

  @override
  String get bulkDropTitle => 'Rilascia per aggiungere le tue attività';

  @override
  String get bulkDropHint =>
      'File o una cartella intera: vengono letti i file .fit, .gpx e .tcx, anche compressi (.gz).';

  @override
  String get bulkTitle => 'Aggiunta di attività da file';

  @override
  String get bulkScanning => 'Sto guardando i file…';

  @override
  String bulkProgress(int done, int total) {
    return 'Lettura di $done su $total';
  }

  @override
  String get bulkCancel => 'Annulla';

  @override
  String get bulkStopping => 'Mi fermo…';

  @override
  String get bulkDone => 'Tutti i file sono stati letti';

  @override
  String get bulkStopped => 'Fermato prima della fine';

  @override
  String bulkAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività nuove',
      one: '1 attività nuova',
      zero: 'Nessuna attività nuova',
    );
    return '$_temp0';
  }

  @override
  String bulkAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività erano già qui',
      one: '1 attività era già qui',
    );
    return '$_temp0';
  }

  @override
  String bulkUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file non sono stati letti',
      one: '1 file non è stato letto',
    );
    return '$_temp0';
  }

  @override
  String bulkSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file saltati: non sono file di attività',
      one: '1 file saltato: non è un file di attività',
    );
    return '$_temp0';
  }

  @override
  String bulkNotRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file non sono stati letti',
      one: '1 file non è stato letto',
    );
    return '$_temp0';
  }

  @override
  String bulkAndMore(int count) {
    return 'e altri $count';
  }

  @override
  String get bulkClose => 'Chiudi';

  @override
  String get bulkSignedOut =>
      'Accedi prima, poi aggiungi di nuovo le tue attività.';

  @override
  String get bulkNothing =>
      'Nessun file di attività trovato. Velomine legge i file .fit, .gpx e .tcx, anche compressi (.gz).';

  @override
  String get bulkWaiting => 'Attendo un momento, il server è occupato…';

  @override
  String incomingAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività aggiunte. Verranno caricate in background.',
      one: '1 attività aggiunta. Verrà caricata in background.',
    );
    return '$_temp0';
  }

  @override
  String incomingAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività erano già qui.',
      one: '1 attività era già qui.',
    );
    return '$_temp0';
  }

  @override
  String incomingRejectedOne(String name) {
    return '$name non è un file di attività ed è stato saltato.';
  }

  @override
  String incomingRejectedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file non sono file di attività e sono stati saltati.',
      one: '1 file non è un file di attività ed è stato saltato.',
    );
    return '$_temp0';
  }

  @override
  String incomingSignedOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività sono state tenute. Accedi e verranno caricate.',
      one: '1 attività è stata tenuta. Accedi e verrà caricata.',
    );
    return '$_temp0';
  }

  @override
  String get incomingOpen => 'Elenco attività';

  @override
  String get noRides => 'Nessuna attività. Carica un file FIT, GPX o TCX.';

  @override
  String get loadMore => 'Carica altre';

  @override
  String get readingFile => 'Lettura del file…';

  @override
  String get delete => 'Elimina';

  @override
  String get deleteRideTitle => 'Eliminare l\'attività?';

  @override
  String get deleteRideBody =>
      'L\'attività, i suoi grafici e il file caricato vengono rimossi. Non si può annullare.';

  @override
  String get keepIt => 'Mantienila';

  @override
  String get rideNotFound => 'Questa attività non esiste, oppure non è tua.';

  @override
  String get couldNotLoadRide => 'Impossibile caricare questa attività.';

  @override
  String get trainingHint =>
      'Imposta frequenza cardiaca massima e FTP in La mia condizione per vedere zone e carico di allenamento.';

  @override
  String get heartRateZones => 'Zone di frequenza cardiaca';

  @override
  String heartRateZonesFromThreshold(String bpm) {
    return 'Zone dalla tua frequenza cardiaca di soglia ($bpm bpm)';
  }

  @override
  String heartRateZonesFromMax(String bpm) {
    return 'Zone dalla tua frequenza cardiaca massima ($bpm bpm)';
  }

  @override
  String heartRateZonesFromMaxEstimated(String bpm) {
    return 'Zone dalla tua frequenza cardiaca massima ($bpm bpm, stimata)';
  }

  @override
  String get powerZones => 'Zone di potenza';

  @override
  String get zonesTitle => 'Zone';

  @override
  String get zonesEdit => 'Modifica';

  @override
  String get zonesEditTitle => 'Le tue zone';

  @override
  String get zonesEditHelp =>
      'Il limite superiore di ogni zona (W o bpm), in proporzione al tuo FTP e alla tua FC massima.';

  @override
  String zonesLimitLabel(int zone) {
    return 'Zona $zone fino a';
  }

  @override
  String get zonesInvalidLimit =>
      'Inserisci un numero intero maggiore di zero per ogni zona.';

  @override
  String get zonesNotRising =>
      'Il limite di ogni zona deve essere più alto del precedente.';

  @override
  String get zonesBackToAutomatic => 'Torna all\'automatico';

  @override
  String get zonesResetTitle => 'Usare le zone standard?';

  @override
  String get zonesResetBody =>
      'I tuoi limiti vengono rimossi da tutte le zone e tornano quelli standard.';

  @override
  String get zonesResetAction => 'Usa le zone standard';

  @override
  String get zonesCustom => 'Limiti tuoi';

  @override
  String get momentHint =>
      'Passa sopra un grafico, oppure tocca e trascina, per vedere i valori lungo l\'attività.';

  @override
  String momentAt(String time, String distance) {
    return 'Alle $time$distance';
  }

  @override
  String get rideNumbers => 'Numeri';

  @override
  String get statDistance => 'Distanza';

  @override
  String get statMovingTime => 'Tempo in movimento';

  @override
  String get statElapsedTime => 'Tempo trascorso';

  @override
  String get statClimbing => 'Salita';

  @override
  String get statDescending => 'Discesa';

  @override
  String get statAverageSpeed => 'Velocità media';

  @override
  String get statTopSpeed => 'Velocità massima';

  @override
  String get statAveragePower => 'Potenza media';

  @override
  String get statNormalizedPower => 'Potenza normalizzata';

  @override
  String get statMaxPower => 'Potenza massima';

  @override
  String get statIntensity => 'Intensità';

  @override
  String get statTss => 'TSS';

  @override
  String get statTrimp => 'TRIMP';

  @override
  String get statEffortScore => 'Punteggio di sforzo';

  @override
  String get effortFromPower => 'Dalla tua potenza';

  @override
  String get effortFromHeartRate => 'Dalla tua frequenza cardiaca';

  @override
  String get effortFromFeel => 'Da quanto è sembrata dura';

  @override
  String get effortFromEstimated => 'Dai watt stimati';

  @override
  String get statEfficiency => 'Fattore di efficienza';

  @override
  String get statDecoupling => 'Decoupling';

  @override
  String get statAverageHeartRate => 'Frequenza cardiaca media';

  @override
  String get statMaxHeartRate => 'Frequenza cardiaca massima';

  @override
  String get statAverageCadence => 'Cadenza media';

  @override
  String get speedFromGps => 'La velocità è calcolata dalle posizioni GPS.';

  @override
  String get loadHint =>
      'Il TSS usa il tuo FTP. Il TRIMP è il punteggio di Edwards: i minuti in ogni zona cardiaca, pesati da 1 a 5.';

  @override
  String zoneSemantics(int zone, String range, String duration) {
    return 'Zona $zone, $range, $duration';
  }

  @override
  String zoneRange(int from, int to, String unit) {
    return '$from–$to $unit';
  }

  @override
  String zoneRangeOpen(int from, String unit) {
    return '≥ $from $unit';
  }

  @override
  String zoneName(String zone) {
    String _temp0 = intl.Intl.selectLogic(zone, {
      '1': 'Z1 Recupero',
      '2': 'Z2 Resistenza',
      '3': 'Z3 Tempo',
      '4': 'Z4 Soglia',
      '5': 'Z5 VO2max',
      '6': 'Z6 Anaerobico',
      '7': 'Z7 Neuromuscolare',
      'other': 'Zona',
    });
    return '$_temp0';
  }

  @override
  String get bike => 'Bici';

  @override
  String get noBike => 'Nessuna bici';

  @override
  String get mapOfRoute => 'Mappa del percorso';

  @override
  String get mapVirtualWorld =>
      'Mondo virtuale: la linea è disegnata senza mappa.';

  @override
  String get heartRateOnMap => 'Mostra la frequenza cardiaca sulla mappa';

  @override
  String mapHeartRateHint(int min, int max) {
    return 'Il colore del percorso indica la frequenza cardiaca da $min a $max bpm';
  }

  @override
  String mapHeartRateLegend(int min, int max) {
    return '$min–$max bpm';
  }

  @override
  String get seriesElevation => 'Altitudine';

  @override
  String get seriesSpeed => 'Velocità';

  @override
  String get seriesPower => 'Potenza';

  @override
  String get seriesHeartRate => 'Frequenza cardiaca';

  @override
  String get seriesCadence => 'Cadenza';

  @override
  String chartSemantics(String name, String low, String average, String high) {
    return 'Grafico $name: minimo $low, media $average, massimo $high';
  }

  @override
  String chartAverageMax(String average, String max) {
    return 'media $average · max $max';
  }

  @override
  String get addBike => 'Aggiungi bici';

  @override
  String get noBikes =>
      'Nessuna bici. Aggiungine una per tenere traccia dei chilometri e dell\'usura dei componenti. Le nuove attività ricevono la bici predefinita.';

  @override
  String get defaultBike => 'Predefinita';

  @override
  String get archived => 'Archiviata';

  @override
  String get deleteBikeTitle => 'Eliminare questa bici?';

  @override
  String get deleteBikeBody =>
      'La bici e i suoi componenti vengono rimossi. Le attività restano, ma non indicheranno più quale bici hai usato. Per conservare la storia, archivia la bici.';

  @override
  String removePartTitle(String name) {
    return 'Rimuovere $name dalla lista?';
  }

  @override
  String get removePartBody =>
      'La sua storia viene eliminata. Per conservarla, usa Sostituisci: ritira il componente ma mantiene l\'usura.';

  @override
  String get remove => 'Rimuovi';

  @override
  String get bikeNotFound => 'Questa bici non esiste, oppure non è tua.';

  @override
  String wheelLabel(int mm) {
    return 'ruota $mm mm';
  }

  @override
  String get metricPower => 'Potenza';

  @override
  String get statRides => 'Attività';

  @override
  String get edit => 'Modifica';

  @override
  String get makeDefault => 'Imposta predefinita';

  @override
  String get archive => 'Archivia';

  @override
  String get restore => 'Ripristina';

  @override
  String get parts => 'Componenti';

  @override
  String get totals => 'Totali';

  @override
  String get addPartAction => 'Aggiungi componente';

  @override
  String get noParts =>
      'Nessun componente. Aggiungi catena, copertoni o pastiglie dei freni per vedere quanto sono usurati.';

  @override
  String get wearReplace => 'Sostituiscilo';

  @override
  String get wearSoon => 'Si sta usurando';

  @override
  String get wearReplaced => 'Sostituito';

  @override
  String get wearGood => 'Buono';

  @override
  String wearDistance(String used, String expected) {
    return '$used di $expected';
  }

  @override
  String wearHours(String used, String expected) {
    return '$used di $expected h';
  }

  @override
  String wearMonths(String used, int expected) {
    return '$used di $expected mesi';
  }

  @override
  String wearNoLimit(String distance, String hours) {
    return '$distance · $hours h, nessun limite';
  }

  @override
  String wearPercent(int percent) {
    return '$percent% usurato';
  }

  @override
  String installedOn(String date) {
    return 'Installato il $date';
  }

  @override
  String installedAndRemoved(String installed, String removed) {
    return 'Installato il $installed · rimosso il $removed';
  }

  @override
  String get replace => 'Sostituisci';

  @override
  String get addBikeTitle => 'Aggiungi una bici';

  @override
  String get editBikeTitle => 'Modifica bici';

  @override
  String get kind => 'Tipo';

  @override
  String get brand => 'Marca';

  @override
  String get model => 'Modello';

  @override
  String get modelYear => 'Anno del modello';

  @override
  String get buildSpec => 'Allestimento o specifica';

  @override
  String get frameSize => 'Taglia telaio';

  @override
  String get modelYearHelper => 'Per esempio 2023. Facoltativo.';

  @override
  String get buildSpecHelper =>
      'Per esempio SL 7, Comp o il nome del gruppo. Facoltativo.';

  @override
  String get frameSizeHelper => '56, M o 17,5\".';

  @override
  String get wheelCircumference => 'Circonferenza ruota (mm)';

  @override
  String get wheelHelper =>
      'Valori tipici qui sotto; misura un giro della tua ruota per il numero esatto.';

  @override
  String get initialDistance => 'Distanza prima di Velomine (km)';

  @override
  String get initialHelper =>
      'Per una bici che hai già usato. Lascia vuoto per una nuova.';

  @override
  String get purchaseDate => 'Data di acquisto (facoltativa)';

  @override
  String get errorBikeName => 'Dai un nome alla bici.';

  @override
  String get errorModelYear =>
      'L\'anno del modello è tra 1900 e 2100, oppure vuoto.';

  @override
  String get errorWheelRange => 'La circonferenza ruota è tra 1000 e 2600 mm.';

  @override
  String get errorInitialDistance =>
      'La distanza prima di Velomine deve essere 0 o più.';

  @override
  String get cancel => 'Annulla';

  @override
  String get close => 'Chiudi';

  @override
  String get save => 'Salva';

  @override
  String replacePartTitle(String name) {
    return 'Sostituisci $name';
  }

  @override
  String get editPartTitle => 'Modifica componente';

  @override
  String get addPartTitle => 'Aggiungi un componente';

  @override
  String get partLabel => 'Componente';

  @override
  String get findPart => 'Cerca un componente conosciuto';

  @override
  String get findPartHint => 'Marca, modello o codice';

  @override
  String get mpn => 'Codice produttore (MPN)';

  @override
  String get gtin => 'Codice a barre (GTIN)';

  @override
  String get mpnHelper =>
      'Il codice stampato sul componente, per esempio CN-M8100. Facoltativo.';

  @override
  String get gtinHelper =>
      'Il numero sotto il codice a barre sulla confezione. Facoltativo.';

  @override
  String get stillOnBike => 'Ancora sulla bici';

  @override
  String removedOn(String date) {
    return 'Rimosso il $date';
  }

  @override
  String get putBackOnBike => 'Rimettilo sulla bici';

  @override
  String get partLimitsHelp =>
      'Sostituiscilo quando raggiunge il primo di questi limiti. I valori tipici sono solo un punto di partenza; lascia un campo vuoto per nessun limite.';

  @override
  String get hours => 'ore';

  @override
  String get months => 'mesi';

  @override
  String get errorChoosePart => 'Scegli che tipo di componente è.';

  @override
  String get errorLimits =>
      'I limiti devono essere numeri maggiori di 0, oppure vuoti.';

  @override
  String get errorRemovedBeforeInstalled =>
      'Non può essere rimosso prima di essere installato.';

  @override
  String get errorGtin =>
      'Un GTIN ha 8, 12, 13 o 14 cifre e una cifra di controllo valida.';

  @override
  String get bikeKindRoad => 'Strada';

  @override
  String get bikeKindGravel => 'Gravel';

  @override
  String get bikeKindMountain => 'Mountain bike';

  @override
  String get bikeKindEbike => 'E-bike';

  @override
  String get bikeKindTimeTrial => 'Cronometro';

  @override
  String get bikeKindTrack => 'Pista';

  @override
  String get bikeKindCity => 'Pendolare';

  @override
  String get bikeKindOther => 'Altro';

  @override
  String get partChain => 'Catena';

  @override
  String get partCassette => 'Cassetta';

  @override
  String get partChainring => 'Corona';

  @override
  String get partCrankset => 'Guarnitura';

  @override
  String get partBottomBracket => 'Movimento centrale';

  @override
  String get partFrontDerailleur => 'Deragliatore anteriore';

  @override
  String get partRearDerailleur => 'Deragliatore posteriore';

  @override
  String get partDerailleurHanger => 'Forcellino deragliatore';

  @override
  String get partShifters => 'Comandi del cambio';

  @override
  String get partShiftCables => 'Cavi del cambio';

  @override
  String get partPedals => 'Pedali';

  @override
  String get partFrontTire => 'Copertone anteriore';

  @override
  String get partRearTire => 'Copertone posteriore';

  @override
  String get partTubelessSealant => 'Liquido tubeless';

  @override
  String get partInnerTubes => 'Camere d\'aria';

  @override
  String get partWheelset => 'Ruote';

  @override
  String get partHubService => 'Manutenzione mozzi';

  @override
  String get partFrontBrakePads => 'Pastiglie freno anteriori';

  @override
  String get partRearBrakePads => 'Pastiglie freno posteriori';

  @override
  String get partFrontRotor => 'Disco freno anteriore';

  @override
  String get partRearRotor => 'Disco freno posteriore';

  @override
  String get partBrakeFluid => 'Olio freni';

  @override
  String get partBrakeCables => 'Cavi freno';

  @override
  String get partHandlebarTape => 'Nastro manubrio o manopole';

  @override
  String get partHandlebar => 'Manubrio';

  @override
  String get partStem => 'Attacco manubrio';

  @override
  String get partHeadset => 'Serie sterzo';

  @override
  String get partSaddle => 'Sella';

  @override
  String get partSeatpost => 'Reggisella';

  @override
  String get partForkService => 'Manutenzione forcella';

  @override
  String get partShockService => 'Manutenzione ammortizzatore';

  @override
  String get partDropperPostService => 'Manutenzione reggisella telescopico';

  @override
  String get partEBattery => 'Batteria e-bike';

  @override
  String get partEMotor => 'Motore e-bike';

  @override
  String get partOther => 'Altro componente';

  @override
  String get partGroupDrivetrain => 'Trasmissione';

  @override
  String get partGroupWheels => 'Ruote';

  @override
  String get partGroupBrakes => 'Freni';

  @override
  String get partGroupCockpit => 'Cockpit';

  @override
  String get partGroupSuspension => 'Sospensioni';

  @override
  String get partGroupElectric => 'Elettrico';

  @override
  String get partGroupOther => 'Altro';

  @override
  String get periodWeeks => 'Settimane';

  @override
  String get periodMonths => 'Mesi';

  @override
  String get periodYears => 'Anni';

  @override
  String get thisWeek => 'Questa settimana';

  @override
  String get thisMonth => 'Questo mese';

  @override
  String get thisYear => 'Quest\'anno';

  @override
  String get periodWordWeek => 'settimana';

  @override
  String get periodWordMonth => 'mese';

  @override
  String get periodWordYear => 'anno';

  @override
  String get goals => 'Obiettivi';

  @override
  String get goalMetricDistance => 'Distanza';

  @override
  String get goalMetricElevation => 'Dislivello';

  @override
  String get goalMetricTime => 'Tempo in bici';

  @override
  String get goalMetricRides => 'Attività';

  @override
  String get goalUnitRides => 'attività';

  @override
  String goalRideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '1 attività',
      zero: 'Nessuna attività',
    );
    return '$_temp0';
  }

  @override
  String get goalTarget => 'Obiettivo';

  @override
  String get errorGoalTarget => 'Inserisci un obiettivo maggiore di 0.';

  @override
  String get goalReached => 'Raggiunto';

  @override
  String goalPercent(int percent) {
    return '$percent %';
  }

  @override
  String goalLeft(Object value) {
    return '$value per arrivare';
  }

  @override
  String chartAverage(String value) {
    return 'Media $value';
  }

  @override
  String totalsSemanticsMeasure(String measure, String period, String value) {
    return '$measure per $period. Questo periodo: $value.';
  }

  @override
  String get fitnessTrendRising => 'La tua forma sta salendo.';

  @override
  String get fitnessTrendFalling => 'La tua forma sta scendendo.';

  @override
  String get noEventPlanned =>
      'Nessun evento in programma. Aggiungine uno per vedere i giorni che mancano.';

  @override
  String get totalsEmpty =>
      'Ancora nessuna attività. Carica o registra un\'attività per vedere i tuoi totali.';

  @override
  String get progressFilterTitle => 'Filtra i progressi';

  @override
  String get totalsTitleWeekly => 'Distanza per settimana';

  @override
  String get totalsTitleMonthly => 'Distanza per mese';

  @override
  String get totalsTitleYearly => 'Distanza per anno';

  @override
  String get totalsShowEarlier => 'Mostra precedenti';

  @override
  String get loadZones => 'Zone';

  @override
  String get loadDaily => 'Giorni';

  @override
  String get loadIntensityTitle => 'Carico e intensità';

  @override
  String loadTssRange(int days) {
    return 'TSS ${days}g';
  }

  @override
  String get loadNotesTitle => 'Come si conta il carico';

  @override
  String get range30Days => '30 giorni';

  @override
  String get range90Days => '90 giorni';

  @override
  String get rangeOneYear => '1 anno';

  @override
  String get trainingLoadHint =>
      'Imposta il tuo FTP o indossa una fascia cardiaca, poi carica un\'attività per vedere il carico di allenamento.';

  @override
  String get fitnessHeartRateLoad =>
      'Include attività valutate dalla frequenza cardiaca.';

  @override
  String get trimpHelp =>
      'Il TRIMP pesa ogni zona cardiaca da 1 a 5 (Edwards).';

  @override
  String get fitnessFatigueForm => 'Fitness, fatica e forma';

  @override
  String get fitness => 'Fitness';

  @override
  String get fatigue => 'Fatica';

  @override
  String get form => 'Forma';

  @override
  String fitnessSemantics(int fitness, int fatigue, int form) {
    return 'Fitness $fitness, fatica $fatigue, forma $form.';
  }

  @override
  String get dailyLoad => 'Carico giornaliero';

  @override
  String dailyLoadSemantics(int days) {
    return 'Punteggio di sforzo di ogni giorno negli ultimi $days giorni.';
  }

  @override
  String get dailyLoadEmpty =>
      'Nessun carico di allenamento in questo periodo. Le attività con potenza o frequenza cardiaca lo aumentano.';

  @override
  String get trainingLoadHelp =>
      'La fitness media gli ultimi 42 giorni di carico, la fatica gli ultimi 7. La forma è fitness meno fatica.';

  @override
  String get trainingMonotonous =>
      'Questa settimana ogni giorno è stato impegnativo uguale. Un giorno facile ti aiuta ad assimilare.';

  @override
  String get trainingHeavyWeek =>
      'Questa settimana è stata molto più pesante del solito.';

  @override
  String trainingStrain(String monotony, String strain) {
    return 'Monotonia $monotony · Strain $strain';
  }

  @override
  String get accountSearch => 'Cerca un account';

  @override
  String get clearSearch => 'Cancella la ricerca';

  @override
  String get adminAccounts => 'Account';

  @override
  String get adminSettings => 'Impostazioni';

  @override
  String get authOr => 'oppure';

  @override
  String get adminOverview => 'Panoramica';

  @override
  String get adminOverviewSubtitle => 'Questo server in sintesi.';

  @override
  String get adminAccountsSubtitle => 'Gli account su questo server.';

  @override
  String get adminClubsSubtitle => 'I club su questo server.';

  @override
  String get adminSettingsSubtitle => 'Come funziona questo server.';

  @override
  String deleteUserTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String deleteUserBody(String email) {
    return 'L\'account di $email viene eliminato per sempre: attività, bici, obiettivi e file delle attività. Se è l\'unico membro del suo club, viene eliminato anche il club. Non si può annullare.';
  }

  @override
  String get waitingForApproval => 'In attesa di approvazione';

  @override
  String get nonePending => 'Nessun account in attesa di approvazione.';

  @override
  String get you => 'Tu';

  @override
  String get locked => 'Bloccato';

  @override
  String get roleMember => 'Membro';

  @override
  String get roleCoach => 'Allenatore';

  @override
  String get roleAdmin => 'Amministratore';

  @override
  String get approve => 'Approva';

  @override
  String get changeRoles => 'Cambia ruoli';

  @override
  String get unlockAccount => 'Sblocca account';

  @override
  String get lockAccount => 'Blocca account';

  @override
  String get deleteAccountAction => 'Elimina account';

  @override
  String get resetTwoFactor => 'Reimposta l\'accesso a due fattori';

  @override
  String get resetTwoFactorBody =>
      'Il membro accede di nuovo con la password e configura da capo l\'app di autenticazione.';

  @override
  String rolesFor(String name) {
    return 'Ruoli di $name';
  }

  @override
  String get everyAccountMember => 'Ogni account è un membro.';

  @override
  String get saved => 'Salvato.';

  @override
  String get signUp => 'Registrazione';

  @override
  String get peopleCanCreate => 'Le persone possono creare account';

  @override
  String get newAccountsApproval =>
      'I nuovi account devono essere approvati da un amministratore';

  @override
  String get envVariables => 'Impostato con variabili d\'ambiente';

  @override
  String get secretsHelp =>
      'Contengono password e segreti, quindi non vengono mai salvati nel database né modificati da qui. Modifica l\'ambiente del server e riavvialo.';

  @override
  String get sendTestEmail => 'Inviami un\'email di prova';

  @override
  String get testEmailSent => 'Email di prova inviata al tuo indirizzo.';

  @override
  String get emailSmtp => 'Email (SMTP)';

  @override
  String smtpDetail(String host, int port, String security, String from) {
    return '$host:$port · $security · da $from';
  }

  @override
  String get smtpNotConfigured =>
      'Non impostato. Imposta VELOMINE__SMTP__HOST e VELOMINE__SMTP__FROM.';

  @override
  String get singleSignOn => 'Accesso singolo';

  @override
  String ssoDetail(String name, String authority) {
    return '$name · $authority';
  }

  @override
  String get ssoNotConfigured =>
      'Non impostato. Imposta VELOMINE__SSO__AUTHORITY, VELOMINE__SSO__CLIENTID e VELOMINE__SSO__CLIENTSECRET.';

  @override
  String get noOverview => 'Nessuna panoramica.';

  @override
  String get noSettings => 'Nessuna impostazione.';

  @override
  String get rideFilesOnDisk => 'File delle attività su disco';

  @override
  String get serverVersion => 'Versione del server';

  @override
  String get rideReaderVersion => 'Versione del lettore delle attività';

  @override
  String get ridesToReread => 'Attività in attesa di essere rilette';

  @override
  String get ridesNotReread => 'Attività che non è stato possibile rileggere';

  @override
  String get profileTitle => 'Profilo';

  @override
  String get preferences => 'Preferenze';

  @override
  String get riding => 'In sella';

  @override
  String get weight => 'Peso';

  @override
  String get birthYear => 'Anno di nascita';

  @override
  String get birthYearHelper => 'Serve a stimare la frequenza cardiaca massima';

  @override
  String heartRateSourceManual(String date) {
    return 'Impostata da te il $date';
  }

  @override
  String heartRateSourceMeasured(String date) {
    return 'Misurata nella tua attività del $date';
  }

  @override
  String get heartRateSourceMeasuredDeleted =>
      'Misurata in un\'attività che hai eliminato';

  @override
  String get maxHeartRateField => 'Frequenza cardiaca massima';

  @override
  String get thresholdHeartRateField => 'Frequenza cardiaca di soglia';

  @override
  String thresholdAboveMax(int max) {
    return 'Sopra la massima in uso ($max bpm). Le tue zone seguono ancora la massima.';
  }

  @override
  String get heartRateSourceMaxEstimate =>
      'Stimata dalla tua età (208 − 0,7 × età)';

  @override
  String get heartRateSourceThresholdEstimate =>
      'Stimata come 89 % della tua massima';

  @override
  String heartRateMaxMeasured(int bpm) {
    return 'Nuova frequenza cardiaca massima: $bpm bpm. Le tue zone ora la usano.';
  }

  @override
  String heartRateMaxMeasuredOnly(int bpm) {
    return 'Nuova frequenza cardiaca massima: $bpm bpm.';
  }

  @override
  String heartRateThresholdMeasured(int bpm) {
    return 'Nuova frequenza cardiaca di soglia: $bpm bpm. Le tue zone ora la usano.';
  }

  @override
  String heartRateSuggested(int bpm, int current) {
    return 'Questa attività ha raggiunto $bpm bpm, oltre i $current che hai impostato. Usare $bpm?';
  }

  @override
  String heartRateSuggestionUse(int bpm) {
    return 'Usa $bpm';
  }

  @override
  String heartRateSuggestionKeep(int current) {
    return 'Mantieni $current';
  }

  @override
  String get timeZone => 'Fuso orario';

  @override
  String get timeZoneHelper =>
      'Decide in quale giorno conta un\'attività quando il file non lo indica. Vuoto significa UTC.';

  @override
  String get firstDayOfWeek => 'La settimana inizia di';

  @override
  String get emailNotifications => 'Inviami le notifiche via email';

  @override
  String get emailAvailableHelp =>
      'Un\'attività letta, un componente usurato e così via.';

  @override
  String get emailUnavailableHelp =>
      'Questo server non è configurato per inviare email, quindi per ora non viene inviato nulla.';

  @override
  String get emailAccountNotifications => 'Email per account e club';

  @override
  String get emailAccountNotificationsHelp =>
      'Richieste di iscrizione e approvazioni, e nuove registrazioni in attesa.';

  @override
  String get emailTrainingNotifications => 'Email per attività e componenti';

  @override
  String get emailTrainingNotificationsHelp =>
      'Attività lette o non leggibili, e componenti usurati. Raggruppati in una sola email.';

  @override
  String get yourData => 'I tuoi dati';

  @override
  String get yourDataHelp =>
      'Sono tuoi. Scarica tutto ciò che Velomine conserva su di te: i tuoi dati, le bici, gli obiettivi e le attività, con ogni file esattamente come l\'hai caricato.';

  @override
  String get downloadMyData => 'Scarica i miei dati';

  @override
  String get exportStarted =>
      'Il download è partito nel browser. Il link funziona per due minuti.';

  @override
  String get deleteMyAccount => 'Elimina il mio account';

  @override
  String get errorEnterName => 'Inserisci il tuo nome.';

  @override
  String get errorFtp => 'L\'FTP è tra 30 e 1000 watt.';

  @override
  String get errorWeight =>
      'Inserisci un peso accettato dal server: da 20 a 300 kg (da 44 a 661 lb).';

  @override
  String get errorBirthYear =>
      'Inserisci un anno di nascita tra il 1900 e dieci anni fa.';

  @override
  String get errorHeartRate =>
      'Inserisci una massima tra 120 e 230 bpm o una soglia tra 90 e 220 bpm, sotto la tua massima.';

  @override
  String get deleteAccountTitle => 'Eliminare il tuo account?';

  @override
  String get deleteAccountBody =>
      'Elimina per sempre il tuo account e tutto ciò che contiene: attività e file, bici, obiettivi e notifiche. Se sei l\'unico membro del tuo club, viene eliminato anche il club. Scarica prima i tuoi dati se vuoi conservarli. Non si può annullare.';

  @override
  String get yourPassword => 'La tua password';

  @override
  String get confirmEmail => 'Scrivi il tuo indirizzo email per confermare';

  @override
  String get deleteEverything => 'Elimina tutto';

  @override
  String get monday => 'Lunedì';

  @override
  String get tuesday => 'Martedì';

  @override
  String get wednesday => 'Mercoledì';

  @override
  String get thursday => 'Giovedì';

  @override
  String get friday => 'Venerdì';

  @override
  String get saturday => 'Sabato';

  @override
  String get sunday => 'Domenica';

  @override
  String get notificationGroupRides => 'Attività';

  @override
  String get notificationGroupUnread => 'Non lette';

  @override
  String get notificationGroupClub => 'Club';

  @override
  String get notificationGroupBikes => 'Bici';

  @override
  String get notificationGroupAccount => 'Account';

  @override
  String get markAllRead => 'Segna tutte come lette';

  @override
  String get noNotifications =>
      'Ancora nulla. Qui vedrai quando un\'attività è stata letta o un componente della bici è quasi usurato.';

  @override
  String get unread => 'Non letta';

  @override
  String get starting => 'Avvio…';

  @override
  String get startRecording => 'Inizia a registrare';

  @override
  String get pauseWhenStopped => 'Pausa quando ti fermi';

  @override
  String get pauseWhenStoppedHelp =>
      'Dopo 3 secondi a 0,1 km/h o meno; riprende sopra questa velocità.';

  @override
  String get heartRateStrap => 'Fascia cardio';

  @override
  String get nonePaired =>
      'Nessuna abbinata. Facoltativa: la frequenza cardiaca viene salvata con l\'attività.';

  @override
  String get forget => 'Dimentica';

  @override
  String get pair => 'Abbina';

  @override
  String get sensorConnected => 'Connessa';

  @override
  String get sensorConnecting => 'Connessione…';

  @override
  String get bluetoothOffState => 'Il Bluetooth è spento';

  @override
  String get sensorDeniedState => 'Dispositivi nelle vicinanze non consentiti';

  @override
  String get sensorConnectsOnStart => 'Si connette quando inizi un\'attività';

  @override
  String get autoPaused => 'In pausa automatica';

  @override
  String get paused => 'In pausa';

  @override
  String get recording => 'Registrazione';

  @override
  String get moving => 'In movimento';

  @override
  String get gps => 'GPS';

  @override
  String get heartRate => 'Frequenza cardiaca';

  @override
  String get resume => 'Riprendi';

  @override
  String get pause => 'Pausa';

  @override
  String get stopAndSave => 'Ferma la registrazione';

  @override
  String get onThisPhone => 'Su questo telefono';

  @override
  String get noLocalRides => 'Nessuna attività registrata su questo telefono.';

  @override
  String get recorderBatteryTitle => 'Continua a registrare a schermo spento';

  @override
  String get recorderBatteryBody =>
      'Il telefono può fermare il GPS quando lo schermo si spegne, e l\'attività perde parte del percorso. Nelle impostazioni, apri Batteria e scegli Senza restrizioni.';

  @override
  String get recorderBatteryOpen => 'Apri impostazioni';

  @override
  String get uploaded => 'Caricata';

  @override
  String get serverReading => 'Il server la sta leggendo…';

  @override
  String get waitingToUpload => 'In attesa di caricamento';

  @override
  String get uploadFailed => 'Caricamento non riuscito';

  @override
  String get readyToUpload => 'Pronta per il caricamento';

  @override
  String get recordingOnPhone => 'Registrazione su questo telefono';

  @override
  String get interrupted => 'Interrotta';

  @override
  String get couldNotBeSaved => 'Salvataggio non riuscito';

  @override
  String get interruptedHelp =>
      'La registrazione si è fermata inaspettatamente. Completa per conservare l\'attività.';

  @override
  String get finish => 'Completa';

  @override
  String get errorStateTitle => 'Qualcosa è andato storto';

  @override
  String get retry => 'Riprova';

  @override
  String get upload => 'Carica';

  @override
  String get deleteFromPhone => 'Elimina questa attività dal telefono';

  @override
  String get deleteLocalRideTitle => 'Eliminare questa attività dal telefono?';

  @override
  String get deleteLocalRideBodyUploaded =>
      'L\'attività è già sul server. Viene rimossa solo la copia su questo telefono.';

  @override
  String get deleteLocalRideBodyNotUploaded =>
      'Questa attività non è stata caricata. Se lo elimini dal telefono è perso per sempre.';

  @override
  String get pairStrapTitle => 'Abbina una fascia cardio';

  @override
  String get pairStrapHelp =>
      'Indossa la fascia perché si attivi, poi sceglila qui sotto. Verrà ricordata per le prossime attività.';

  @override
  String get searchingStraps => 'Ricerca delle fasce…';

  @override
  String get noStraps =>
      'Nessuna fascia trovata. Controlla che la fascia sia indossata e il Bluetooth acceso.';

  @override
  String get searchAgain => 'Cerca di nuovo';

  @override
  String sensorSignalStrength(int rssi) {
    return '$rssi dBm';
  }

  @override
  String get recorderPermission =>
      'Consenti la posizione precisa, e le notifiche se richieste, così l\'attività può continuare a registrare.';

  @override
  String get recorderGpsOff =>
      'Attiva la posizione (GPS) per registrare un\'attività.';

  @override
  String get recorderLocationFailed =>
      'Il telefono non è riuscito ad avviare gli aggiornamenti di posizione.';

  @override
  String get recorderUnsupported =>
      'La registrazione è disponibile solo sul telefono.';

  @override
  String get recorderTooShort =>
      'L\'attività era troppo breve per essere salvato.';

  @override
  String get recorderFitFailed => 'Non è stato possibile salvare l\'attività.';

  @override
  String get recorderStillRecording =>
      'Ferma l\'attività prima di completarla.';

  @override
  String get recorderRideNotFound =>
      'Quell\'attività non è più su questo telefono.';

  @override
  String get recorderBluetoothOff =>
      'Attiva il Bluetooth per usare una fascia cardio.';

  @override
  String get recorderBluetoothDenied =>
      'Consenti i dispositivi nelle vicinanze così l\'app può trovare la fascia cardio.';

  @override
  String get recorderSensorNotFound =>
      'Quella fascia non è più nelle vicinanze.';

  @override
  String get recorderFailed =>
      'Il registratore non è riuscito a farlo. Riprova.';

  @override
  String get recorderUnreadable => 'Impossibile leggere il registratore.';

  @override
  String get uploadNoFile => 'Il file FIT manca su questo telefono.';

  @override
  String get uploadOffline => 'Impossibile raggiungere il server. Riprova.';

  @override
  String get uploadSignIn => 'Accedi di nuovo per caricare.';

  @override
  String get uploadTimeout =>
      'Il server ha impiegato troppo tempo a leggere l\'attività.';

  @override
  String get uploadServerFailed =>
      'Il server non è riuscito a leggere questa attività.';

  @override
  String uploadHttpRefused(String code) {
    return 'Il server ha rifiutato il caricamento ($code).';
  }

  @override
  String get uploadFailedGeneric => 'Caricamento non riuscito. Riprova.';

  @override
  String get readiness => 'Prontezza';

  @override
  String get readinessHard => 'Pronto per un\'attività dura';

  @override
  String get readinessNormal => 'Allenati normalmente';

  @override
  String get readinessEasy => 'Vai piano';

  @override
  String get readinessRest => 'Riposa oggi';

  @override
  String get readinessAdviceHard =>
      'La forma è buona. Oggi ci sta una seduta intensa.';

  @override
  String get readinessAdviceNormal =>
      'Una seduta normale va bene; lascia gli intervalli più duri a un giorno più fresco.';

  @override
  String get readinessAdviceEasy =>
      'Resta facile: ritmo di resistenza, nessuno sforzo intenso.';

  @override
  String get readinessAdviceRest =>
      'Riposa o muoviti molto piano. Hai molta fatica accumulata.';

  @override
  String get readinessNoData =>
      'Registra un\'attività per vedere la prontezza.';

  @override
  String get readinessLoadOnly =>
      'Aggiungi il check-in giornaliero per includere come ti senti.';

  @override
  String readinessWhyScore(Object score) {
    return 'Perché $score';
  }

  @override
  String get readinessNotMedical =>
      'Una guida per l\'allenamento, non una misura medica.';

  @override
  String get readinessFactorForm => 'Forma';

  @override
  String get readinessFactorRamp => 'Crescita 7 giorni';

  @override
  String get readinessFactorRecentLoad =>
      'Punteggio di sforzo, ultimi 2 giorni';

  @override
  String get readinessFactorWellbeing => 'Come ti senti';

  @override
  String get readinessFactorRpe => 'RPE ultima attività';

  @override
  String get wellbeing => 'Benessere';

  @override
  String get wellbeingConsentTitle => 'Check-in del benessere';

  @override
  String get wellbeingConsentBody =>
      'Tieni traccia di sonno, energia e dolori muscolari in 10 secondi al giorno. Solo tu vedi le tue note; gli allenatori con cui condividi vedono i punteggi, mai le note. Una guida per pedalare, non una misura medica.';

  @override
  String get wellbeingConsentAction => 'Accetto e attivo i check-in';

  @override
  String get wellbeingWithdrawTitle =>
      'Revocare ed eliminare le risposte sul benessere?';

  @override
  String get wellbeingWithdrawBody =>
      'Vengono eliminati tutti i check-in, i punteggi di sforzo e le note sulle attività, e i tuoi allenatori non li vedono più. Non si può annullare: scarica prima i tuoi dati se vuoi conservarli. Puoi acconsentire di nuovo quando vuoi.';

  @override
  String get wellbeingWithdrawConsent => 'Revoca ed elimina';

  @override
  String get wellbeingToday => 'Come ti senti oggi?';

  @override
  String get wellbeingSaved => 'Check-in di oggi';

  @override
  String get wellbeingEdit => 'Modifica oggi';

  @override
  String get wellbeingSave => 'Salva check-in';

  @override
  String get wellbeingFatigue => 'Affaticamento';

  @override
  String get wellbeingSoreness => 'Indolenzimento';

  @override
  String get wellbeingMood => 'Umore';

  @override
  String get wellbeingStress => 'Stress';

  @override
  String get wellbeingMotivation => 'Motivazione';

  @override
  String get wellbeingSleep => 'Sonno';

  @override
  String get wellbeingHistory14 => 'Ultimi 14 giorni';

  @override
  String get wellbeingCheckIn => 'Check-in';

  @override
  String get wellbeingHowYouFeel => 'Come ti senti';

  @override
  String get wellbeingNoToday =>
      'Nessun check-in oggi. La prontezza viene misurata solo sulle tue attività.';

  @override
  String get wellbeingRpe => 'Quanto è stata dura?';

  @override
  String get wellbeingRpeHint => '1 facile, 10 massimo';

  @override
  String get wellbeingNotes => 'Note (facoltative)';

  @override
  String wellbeingRpeSaved(int rpe) {
    return 'RPE $rpe/10';
  }

  @override
  String get wellbeingRpeDelete => 'Rimuovi';

  @override
  String get wellbeingConsentNeeded =>
      'Attiva il benessere in Progressi per aggiungere come è andato un\'attività.';

  @override
  String get shareWellbeing => 'Benessere';

  @override
  String get shareWellbeingHelper =>
      'Punteggi del check-in e RPE delle attività; le note restano private.';

  @override
  String get shareRidesHelper =>
      'Le tue attività e l\'allenamento che ne deriva.';

  @override
  String get sharesWellbeing => 'Benessere';

  @override
  String get powerCurve => 'Curva di potenza';

  @override
  String get powerCurveEmpty =>
      'Registra attività con un misuratore di potenza per vedere la curva.';

  @override
  String get powerBestEfforts => 'Migliori sforzi';

  @override
  String get powerFigurePeak5 => 'Picco 5 s';

  @override
  String get powerFigureVo2Max => 'VO2max';

  @override
  String get powerFigureCp => 'CP';

  @override
  String get powerViewTable => 'Tabella';

  @override
  String get powerViewChart => 'Grafico';

  @override
  String get powerProfile => 'Profilo di potenza';

  @override
  String powerCurveSentence(Object days) {
    return 'La tua migliore potenza per ogni durata negli ultimi $days giorni.';
  }

  @override
  String get bestEffortsDuration => 'Durata';

  @override
  String get bestEffortsPower => 'Potenza';

  @override
  String get bestEffortsWPerKg => 'W/kg';

  @override
  String get criticalPowerExplain =>
      'La potenza che riesci a tenere a lungo, e la riserva sopra di essa per gli scatti.';

  @override
  String get criticalPowerTitle => 'Potenza critica';

  @override
  String criticalPowerPeak(Object peak) {
    return 'Picco $peak W';
  }

  @override
  String ftpValue(Object watts) {
    return 'FTP $watts W';
  }

  @override
  String get ftpCurrent => 'FTP';

  @override
  String ftpUse(int watts) {
    return 'Usa $watts W';
  }

  @override
  String ftpSourceManual(String date) {
    return 'Impostato da te il $date';
  }

  @override
  String ftpSourceEstimate(String date) {
    return 'Dalla tua stima, adottata il $date';
  }

  @override
  String ftpSourceTest(String date) {
    return 'Dalla tua attività del $date';
  }

  @override
  String ftpSourceEarlier(String date) {
    return 'Impostato prima del $date';
  }

  @override
  String get ftpHistory => 'Storia dell\'FTP';

  @override
  String get ftpHistoryEmpty =>
      'Il tuo FTP è stato impostato una sola volta, quindi non c\'è ancora niente da confrontare.';

  @override
  String get ftpYouTypedIt => 'L\'hai scritto tu';

  @override
  String get ftpFromTheEstimate => 'Dalla stima';

  @override
  String get ftpFromYourRide => 'Dalla tua attività';

  @override
  String get ftpBeforeHistory => 'Prima che tenessimo la storia';

  @override
  String ftpSuggestionTitle(String watts) {
    return 'Questa attività suggerisce un FTP di $watts W';
  }

  @override
  String ftpSuggestionMethod20(String effort) {
    return '95 % dei tuoi migliori 20 minuti ($effort W)';
  }

  @override
  String ftpSuggestionMethod30(String effort) {
    return '97 % dei tuoi migliori 30 minuti ($effort W)';
  }

  @override
  String get ftpSuggestionMethod60 => 'I tuoi migliori 60 minuti';

  @override
  String ftpSuggestionUse(String watts) {
    return 'Usa $watts W';
  }

  @override
  String get ftpSuggestionDismiss => 'Ignora';

  @override
  String notificationFtpSuggested(String record) {
    return 'Un\'attività suggerisce un FTP di $record.';
  }

  @override
  String notificationHeartRateMaxMeasured(int bpm) {
    return 'La tua frequenza cardiaca massima ora è $bpm bpm, misurata in un\'attività.';
  }

  @override
  String notificationHeartRateThresholdMeasured(int bpm) {
    return 'La tua frequenza cardiaca di soglia ora è $bpm bpm, misurata in un\'attività.';
  }

  @override
  String notificationHeartRateMaxSuggested(int bpm) {
    return 'Un\'attività suggerisce una frequenza cardiaca massima di $bpm bpm.';
  }

  @override
  String notificationHeartRateThresholdSuggested(int bpm) {
    return 'Un\'attività suggerisce una frequenza cardiaca di soglia di $bpm bpm.';
  }

  @override
  String get vo2MaxEstimate => 'VO2max stimato';

  @override
  String get vo2MaxNeedsWeight => 'Imposta il peso per stimare il VO2max.';

  @override
  String get vo2MaxNeedsEffort =>
      'Serve uno sforzo di 5 minuti per stimare il VO2max.';

  @override
  String ftpEstimateSource20(String date) {
    return '95 % dei tuoi migliori 20 minuti, il $date';
  }

  @override
  String ftpEstimateSource8(String date) {
    return '90 % dei tuoi migliori 8 minuti, il $date';
  }

  @override
  String vo2MaxSource(String date) {
    return 'Dai tuoi migliori 5 minuti il $date e dal tuo peso';
  }

  @override
  String get coachWellbeing => 'Benessere';

  @override
  String get coachWellbeingEmpty =>
      'Il benessere è condiviso, ma non ci sono ancora check-in.';

  @override
  String get coachWellbeingNoNotes =>
      'Solo punteggi e RPE. Le note restano private.';

  @override
  String get coachPowerCurve => 'Curva di potenza';

  @override
  String criticalPowerSource(String durations) {
    return 'Calcolata dai tuoi migliori $durations in questo periodo';
  }

  @override
  String get criticalPowerUnavailable =>
      'Non ci sono abbastanza sforzi intensi da 2 a 20 minuti in questo periodo per calcolare la potenza critica.';

  @override
  String criticalPowerFitHint(String cp, String wPrime) {
    return 'Lascia vuoto per usare il valore calcolato: $cp W · $wPrime kJ';
  }

  @override
  String get criticalPowerNoFit =>
      'Lascia vuoto per usare il valore calcolato. Per ora non ce n\'è uno.';

  @override
  String criticalPowerSetByRider(String date) {
    return 'Impostata dal ciclista il $date';
  }

  @override
  String criticalPowerSetByYou(String date) {
    return 'Impostata da te il $date';
  }

  @override
  String criticalPowerWPrime(String wPrime) {
    return 'W′ $wPrime kJ';
  }

  @override
  String get errorCriticalPower => 'La potenza critica è tra 50 e 600 W.';

  @override
  String get errorWPrime => 'W′ è tra 3 e 50 kJ.';

  @override
  String wPrimeRanOutOwn(String wPrime) {
    return 'Questa attività è stata più dura della riserva che hai impostato sopra la potenza critica (W′ $wPrime kJ), quindi la tua riserva reale è probabilmente più grande.';
  }

  @override
  String criticalPowerMinutes(int minutes) {
    return '$minutes minuti';
  }

  @override
  String criticalPowerSeconds(int seconds) {
    return '$seconds secondi';
  }

  @override
  String criticalPowerDurationList(String first, String last) {
    return '$first e $last';
  }

  @override
  String get rideFilterAll => 'Tutte';

  @override
  String get rideFilterTitle => 'Filtri';

  @override
  String get rideFilterSearch => 'Cerca attività';

  @override
  String get rideFilterSearchHint => 'Cerca nei titoli e nelle descrizioni';

  @override
  String get rideFilterClearSearch => 'Cancella la ricerca';

  @override
  String get rideFilterDatesTooltip => 'Scegli le date';

  @override
  String get rideFilterType => 'Tipo';

  @override
  String get uploadRideShort => 'Carica';

  @override
  String get uploadBrowseTitle => 'Trascina qui file o una cartella';

  @override
  String get uploadBrowseHint =>
      'o clicca per scegliere · .fit, .gpx, .tcx, .gz';

  @override
  String get uploadBrowseHintTouch =>
      'o tocca per scegliere · .fit, .gpx, .tcx, .gz';

  @override
  String get rideFactTime => 'Tempo';

  @override
  String get rideFactClimb => 'Salita';

  @override
  String get rideFactPower => 'Potenza';

  @override
  String get rideFactAvgSpeed => 'Vel. media';

  @override
  String get rideFactAvgPower => 'Pot. media';

  @override
  String get rideFactAvgHr => 'FC media';

  @override
  String get rideFactAvgCadence => 'Cad. media';

  @override
  String get rideFilterRemoveDates => 'Togli il filtro delle date';

  @override
  String get rideFilterClear => 'Azzera i filtri';

  @override
  String get noRidesMatch => 'Nessuna attività corrisponde.';

  @override
  String rideDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String rideDefaultTitle(String period, String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'commute': 'Tragitto casa-lavoro',
      'virtual': 'Attività virtuale',
      'indoor': 'Attività indoor',
      'road': 'Attività su strada',
      'gravel': 'Attività gravel',
      'mountain': 'Attività in mountain bike',
      'track': 'Attività in pista',
      'ebike': 'Attività in e-bike',
      'other': 'Attività in bici',
    });
    String _temp1 = intl.Intl.selectLogic(period, {
      'morning': 'del mattino',
      'afternoon': 'del pomeriggio',
      'evening': 'della sera',
      'other': 'della notte',
    });
    return '$_temp0 $_temp1';
  }

  @override
  String get rideTextEdit => 'Modifica titolo e descrizione';

  @override
  String get rideDownloadOriginal => 'Scarica il file originale';

  @override
  String get rideDownloadFit => 'Scarica come FIT';

  @override
  String get rideTextSheetTitle => 'Dai un nome all\'attività';

  @override
  String get rideTextHelp =>
      'Parole tue. Gli allenatori con cui condividi le attività possono leggerle.';

  @override
  String get rideTextTitle => 'Titolo';

  @override
  String get rideTextTitleHelper =>
      'Lascia vuoto per un nome ricavato da orario e tipo di attività.';

  @override
  String get rideTextDescription => 'Descrizione';

  @override
  String get actionSaveRideDetails => 'salvare titolo e descrizione';

  @override
  String rideViewedBy(String name, String when) {
    return 'Visto da $name · $when';
  }

  @override
  String get rideViewsEmpty => 'Nessun altro ha guardato questa attività.';

  @override
  String get rideTypeTitle => 'Dettagli attività';

  @override
  String get rideTypeHelp => 'Che tipo di attività era? Tutto è facoltativo.';

  @override
  String get rideTypeDiscipline => 'Superficie';

  @override
  String get rideTypeAssist => 'E-bike';

  @override
  String get rideTypeEnvironment => 'Dove';

  @override
  String get rideTypeCommute => 'Casa-lavoro';

  @override
  String get rideTypeNotSet => 'Imposta i dettagli';

  @override
  String get rideTypeEdit => 'Modifica i dettagli';

  @override
  String get rideTypeUnset => 'Non indicato';

  @override
  String get rideTypeNoAssist => 'Senza e-bike';

  @override
  String get rideTypeOutdoor => 'All\'aperto';

  @override
  String get rideTypeIndoor => 'Indoor';

  @override
  String get rideTypeVirtual => 'Virtuale';

  @override
  String get actionChangeRideType => 'cambiare i dettagli di questa attività';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get lapsTitle => 'Giri';

  @override
  String get lap => 'Giro';

  @override
  String get recorderRideType => 'Tipo di attività';

  @override
  String get done => 'Fatto';

  @override
  String get recorderEbike => 'E-bike';

  @override
  String get forgotPassword => 'Password dimenticata?';

  @override
  String get forgotPasswordCaption => 'Aiuto password';

  @override
  String get forgotPasswordTitle => 'Reimposta la password';

  @override
  String get forgotPasswordHelp =>
      'Inserisci l\'indirizzo email del tuo account. Se può essere reimpostata, ti invieremo un link.';

  @override
  String forgotPasswordSent(String email) {
    return 'Se un account corrisponde a $email, un link per reimpostare la password è in arrivo.';
  }

  @override
  String get forgotPasswordUnavailable =>
      'Questo server non è configurato per inviare email. Chiedi a un amministratore del club di reimpostare la password.';

  @override
  String get forgotPasswordTooMany =>
      'Troppi tentativi. Riprova tra qualche minuto.';

  @override
  String get forgotPasswordFailed =>
      'Non è stato possibile avviare il ripristino. Riprova.';

  @override
  String get errorEnterEmail => 'Inserisci il tuo indirizzo email.';

  @override
  String get sendResetLink => 'Invia il link';

  @override
  String get resetPasswordCaption => 'Reimpostazione password';

  @override
  String get resetPasswordTitle => 'Scegli una nuova password';

  @override
  String get resetPasswordHelp => 'Imposta una nuova password.';

  @override
  String resetPasswordHelpFor(String email) {
    return 'Imposta una nuova password per $email.';
  }

  @override
  String get setNewPassword => 'Aggiorna la password';

  @override
  String get newPassword => 'Nuova password';

  @override
  String get confirmPassword => 'Conferma la nuova password';

  @override
  String get passwordsDoNotMatch => 'Le password non coincidono.';

  @override
  String get passwordTooShort =>
      'Usa almeno 10 caratteri per la nuova password.';

  @override
  String get resetPasswordInvalid =>
      'Questo link non è valido o è scaduto. Chiedine uno nuovo.';

  @override
  String get resetPasswordDone => 'Password cambiata. Accedi con quella nuova.';

  @override
  String get goToSignIn => 'Vai all\'accesso';

  @override
  String get changePassword => 'Cambia password';

  @override
  String get changePasswordTitle => 'Cambia password';

  @override
  String get currentPassword => 'Password attuale';

  @override
  String get passwordWrongCurrent => 'La password attuale non è corretta.';

  @override
  String get passwordNoPassword =>
      'Questo account accede con il single sign-on.';

  @override
  String get passwordChangeFailed =>
      'Non è stato possibile cambiare la password. Riprova.';

  @override
  String get actionChangePassword => 'cambiare la password';

  @override
  String get actionResetPassword => 'reimpostare questa password';

  @override
  String get actionResendVerification => 'inviare di nuovo il link';

  @override
  String get actionVerifyEmail => 'confermare questa email';

  @override
  String get resetPasswordLink => 'Reimposta password';

  @override
  String resetPasswordLinkTitle(String name) {
    return 'Link di reimpostazione per $name';
  }

  @override
  String get resetPasswordLinkHelp =>
      'Invia questo link al membro. Funziona una volta e scade dopo 30 minuti.';

  @override
  String get copyLink => 'Copia link';

  @override
  String get linkCopied => 'Copiato';

  @override
  String get actionLoadNearbyClubs => 'trovare i club vicino a te';

  @override
  String get actionRequestJoinClub => 'chiedere di entrare nel club';

  @override
  String get actionCancelJoinRequest => 'annullare la richiesta';

  @override
  String get actionLoadJoinRequests => 'caricare le richieste di ingresso';

  @override
  String get actionApproveJoinRequest => 'approvare la richiesta';

  @override
  String get actionDeclineJoinRequest => 'rifiutare la richiesta';

  @override
  String get actionLoadSecurity => 'caricare le impostazioni di accesso';

  @override
  String get actionChangeSecurity => 'modificare le impostazioni di accesso';

  @override
  String get clubLocation => 'Posizione del club';

  @override
  String get clubLocationHelp =>
      'Dove si ritrova il club. Serve solo a mostrarlo ai corridori vicini.';

  @override
  String get clubLocationNone => 'Nessuna posizione';

  @override
  String get clubLocationSet => 'Scegli sulla mappa';

  @override
  String get clubLocationChange => 'Cambia posizione';

  @override
  String get clubDiscoverable => 'Mostra questo club ai corridori vicini';

  @override
  String get clubDiscoverableHelp =>
      'I corridori senza club possono trovarlo per distanza e chiedere di entrare.';

  @override
  String get locationPickerTitle => 'Scegli un punto';

  @override
  String get locationPickerHelp =>
      'Sposta la mappa finché il segnaposto è sul posto.';

  @override
  String get locationPickerUse => 'Usa questo punto';

  @override
  String get locationPickerCurrent => 'Usa la mia posizione';

  @override
  String get locationCurrentUnavailable =>
      'Il dispositivo non ha condiviso la posizione.';

  @override
  String get locationMapFirst => 'Prima sposta la mappa sul posto.';

  @override
  String get nearbyUseDevice => 'Usa la mia posizione';

  @override
  String nearbyRadius(int km) {
    return 'Entro $km km';
  }

  @override
  String get nearbyRequested => 'Richiesto';

  @override
  String get nearbyCancel => 'Annulla richiesta';

  @override
  String nearbyRequestTitle(String club) {
    return 'Chiedi di entrare in $club';
  }

  @override
  String get nearbyRequestNote =>
      'Due parole per il proprietario (facoltative)';

  @override
  String get nearbyRequestSend => 'Invia richiesta';

  @override
  String get nearbyRequestSent =>
      'Richiesta inviata. Il proprietario deciderà quando può.';

  @override
  String nearbyReplaceTitle(String club) {
    return 'Annullare la richiesta a $club?';
  }

  @override
  String get nearbyReplaceBody =>
      'Puoi avere una sola richiesta aperta. Chiedendo a un altro club, questa viene annullata.';

  @override
  String get soloHintTitle => 'Pedala al tuo ritmo';

  @override
  String get soloHintBody =>
      'Ci sono club vicino a te, quando ne avrai voglia.';

  @override
  String get soloHintSee => 'Vedi i club';

  @override
  String get soloHintDismiss => 'Non ora';

  @override
  String get joinRequestsTitle => 'Richieste di ingresso';

  @override
  String get joinRequestsEmpty => 'Nessuno è in attesa di entrare.';

  @override
  String get joinRequestApprove => 'Approva';

  @override
  String get joinRequestDecline => 'Rifiuta';

  @override
  String joinRequestApproveTitle(String name) {
    return 'Far entrare $name?';
  }

  @override
  String get joinRequestApproveBody =>
      'Diventa un corridore. Le tue attività restano tue; la condivisione resta una sua scelta.';

  @override
  String joinRequestDeclineTitle(String name) {
    return 'Rifiutare $name?';
  }

  @override
  String get joinRequestDeclineBody => 'Verrà avvisato, senza motivazione.';

  @override
  String noteQuoted(String note) {
    return '«$note»';
  }

  @override
  String notificationClubJoinRequest(String name) {
    return '$name ha chiesto di entrare nel tuo club.';
  }

  @override
  String notificationClubJoinApproved(String club) {
    return '$club ti ha accettato. Benvenuto!';
  }

  @override
  String notificationClubJoinDeclined(String club) {
    return '$club ha rifiutato la tua richiesta.';
  }

  @override
  String get actionLoadTemplates => 'caricare i tuoi modelli di allestimento';

  @override
  String get actionSaveTemplate => 'salvare il modello di allestimento';

  @override
  String get actionApplyTemplate => 'applicare il modello di allestimento';

  @override
  String get saveAsTemplate => 'Salva come modello di allestimento';

  @override
  String get applyTemplate => 'Applica un modello di allestimento';

  @override
  String get saveTemplateTitle =>
      'Salva i componenti di questa bici come modello';

  @override
  String get templateName => 'Nome del modello';

  @override
  String get templateNameHint => 'Per esempio: Gravel 2024';

  @override
  String templateParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count componenti',
      one: '1 componente',
    );
    return '$_temp0';
  }

  @override
  String get noTemplates =>
      'Nessun modello di allestimento. Salva i componenti di una bici come modello per riutilizzarli.';

  @override
  String get applyTemplateTitle => 'Applica un modello di allestimento';

  @override
  String get templateApplied => 'Modello applicato.';

  @override
  String get errorTemplateName => 'Dai un nome al modello.';

  @override
  String get sharedCatalogue => 'Catalogo condiviso dei componenti';

  @override
  String get sharePartsHelp =>
      'I componenti non personalizzati che il catalogo condiviso non elenca vengono inviati all\'editore. I componenti personalizzati restano solo sulla tua bici.';

  @override
  String get catalogueNotConfigured =>
      'Questo server non ha un endpoint per i contributi, quindi non viene inviato nulla.';

  @override
  String get catalogueNeverSynced =>
      'Il catalogo condiviso non è ancora stato controllato.';

  @override
  String catalogueSynced(String date) {
    return 'Catalogo condiviso controllato il $date';
  }

  @override
  String contributionCounts(int pending, int sent, int rejected, int failed) {
    return '$pending in attesa · $sent inviati · $rejected rifiutati · $failed falliti';
  }

  @override
  String get catalogueProblems =>
      'Componenti non accettati dal catalogo condiviso';

  @override
  String get contributionRejected => 'Rifiutato';

  @override
  String get contributionFailed => 'Abbandonato';

  @override
  String get custom => 'Componente personalizzato';

  @override
  String get customPart => 'Personalizzato';

  @override
  String get customHelper =>
      'Tieni questo componente fuori dal catalogo condiviso; non verrà inviato all\'editore.';

  @override
  String get privacy => 'Privacy';

  @override
  String get telemetryHelp =>
      'Aiuta a migliorare Velomine con segnalazioni anonime di errori e dati sulle prestazioni. Nessun dato che registri viene incluso.';

  @override
  String get telemetryTitle => 'Aiutaci a migliorare Velomine';

  @override
  String get crashReports => 'Segnalazioni di errori';

  @override
  String get crashReportsHelp =>
      'Stack trace e versione dell\'app, per correggere un bug.';

  @override
  String get usageData => 'Prestazioni e utilizzo';

  @override
  String get usageDataHelp =>
      'Schermate lente e funzioni usate, senza le tue attività o dati di salute.';

  @override
  String get telemetryUnavailable => 'Questo server non raccoglie telemetria.';

  @override
  String get telemetrySaved => 'Salvato.';

  @override
  String get telemetryRestart => 'Riavvia l\'app per applicare questa scelta.';

  @override
  String powerCurveSummary(
    String p5s,
    String p1m,
    String p5m,
    String p20m,
    String ftp,
  ) {
    return 'Curva di potenza. Migliori 5 secondi $p5s watt, 1 minuto $p1m, 5 minuti $p5m, 20 minuti $p20m. FTP stimato $ftp watt.';
  }

  @override
  String routeMapSummary(String distance, String climb) {
    return 'Mappa del percorso. $distance, con $climb di dislivello.';
  }

  @override
  String routeMapDistanceSummary(String distance) {
    return 'Mappa del percorso. $distance.';
  }

  @override
  String get importFromStrava => 'Importa da Strava';

  @override
  String get importStarting => 'Avvio dell\'importazione…';

  @override
  String get importTitle => 'Importa da Strava';

  @override
  String get importRunning =>
      'Sto leggendo l\'archivio. Può richiedere qualche minuto.';

  @override
  String importProgressUnit(Object total) {
    return 'di $total attività lette';
  }

  @override
  String get importFinished => 'Importazione terminata';

  @override
  String importSummaryImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività importate',
      one: '1 attività importata',
    );
    return '$_temp0';
  }

  @override
  String importSummaryDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività erano già qui',
      one: '1 attività era già qui',
    );
    return '$_temp0';
  }

  @override
  String importSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file non sono stati letti',
      one: '1 file non è stato letto',
    );
    return '$_temp0';
  }

  @override
  String importSummarySkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività saltate, non sono attività o non hanno un file',
      one: '1 attività saltata, non è un\'attività o non ha un file',
    );
    return '$_temp0';
  }

  @override
  String get importBackToRides => 'Torna alle attività';

  @override
  String get importErrorNotStrava =>
      'Non è un\'esportazione di Strava: manca activities.csv.';

  @override
  String get importErrorMissing =>
      'L\'archivio non è più sul server. Scegli di nuovo il file.';

  @override
  String get importErrorUnknown => 'Non è stato possibile leggere l\'archivio.';

  @override
  String get actionImportRides => 'importare le tue attività';

  @override
  String get actionLoadImport => 'controllare l\'importazione';

  @override
  String notificationRideImport(String subject) {
    return 'L\'importazione di $subject è terminata.';
  }

  @override
  String get actionStartClub => 'avviare il club';

  @override
  String get actionSetClubPlan => 'salvare il piano del club';

  @override
  String get clubPlanTitle => 'Piano';

  @override
  String clubPlanMembers(int count, int limit) {
    return '$count iscritti su $limit';
  }

  @override
  String clubPlanPaidUntil(String date) {
    return 'Pagato fino al $date';
  }

  @override
  String get clubPlanFullNotice =>
      'Il club è al completo. Per accogliere altri iscritti, contattaci per passare a una fascia più ampia.';

  @override
  String clubPlanEndedNotice(String date) {
    return 'Il piano del club è scaduto il $date. Tutto continua a funzionare, ma nessuno può entrare finché non viene rinnovato. Contattaci per rinnovarlo.';
  }

  @override
  String get joinRequestsBlockedFull =>
      'Il club è al completo, quindi per ora non puoi accettare richieste. Contattaci per passare a una fascia più ampia.';

  @override
  String get joinRequestsBlockedEnded =>
      'Il piano del club è scaduto, quindi non puoi accettare richieste finché non viene rinnovato.';

  @override
  String notificationClubPlanEnding(String date) {
    return 'Il piano del tuo club scade il $date. Contattaci per rinnovarlo.';
  }

  @override
  String notificationClubPlanEnded(String date) {
    return 'Il piano del tuo club è scaduto dopo il $date. Gli iscritti non perdono nulla, ma nessuno può entrare finché non viene rinnovato.';
  }

  @override
  String get adminClubCreation => 'Chi non ha un club può avviarne uno';

  @override
  String get adminClubCreationHelp =>
      'Chi ha un account e non è in un club può avviarne uno. Parte con posto per 25 iscritti e un mese di prova.';

  @override
  String get adminClubEditPlan => 'Modifica il piano';

  @override
  String get adminClubLimit => 'Posti';

  @override
  String get adminClubLimitNone => 'Oltre 150 iscritti (nessun limite)';

  @override
  String adminClubLimitOption(int count) {
    return 'Fino a $count iscritti';
  }

  @override
  String get adminClubPaidUntil => 'Pagato fino al';

  @override
  String get adminClubNoDate => 'Nessuna scadenza';

  @override
  String get loading => 'Caricamento';

  @override
  String get actionLoadServiceLog => 'caricare il registro degli interventi';

  @override
  String get actionSaveReminder => 'salvare il promemoria';

  @override
  String get actionRemoveReminder => 'eliminare il promemoria';

  @override
  String get actionCompleteReminder => 'segnare l\'intervento come fatto';

  @override
  String get actionSaveServiceEntry => 'salvare la voce';

  @override
  String get actionRemoveServiceEntry => 'eliminare la voce';

  @override
  String get service => 'Manutenzione';

  @override
  String get serviceRemindersIntro =>
      'I promemoria ti dicono quando un intervento è dovuto. Scegline uno comune per iniziare.';

  @override
  String get serviceAddReminder => 'Aggiungi promemoria';

  @override
  String get serviceCommonJobs => 'Interventi comuni';

  @override
  String get reminderStatusOk => 'A posto';

  @override
  String get reminderStatusSoon => 'Presto da fare';

  @override
  String get reminderStatusDue => 'Da fare';

  @override
  String get reminderStatusPaused => 'In pausa';

  @override
  String reminderLastDone(String date) {
    return 'Ultimo intervento $date';
  }

  @override
  String get reminderDone => 'Fatto';

  @override
  String get reminderDoneBody =>
      'Il conteggio riparte dal giorno scelto e l\'intervento finisce nel registro.';

  @override
  String get reminderPause => 'Metti in pausa';

  @override
  String get reminderResume => 'Riprendi';

  @override
  String get reminderFormAddTitle => 'Aggiungi un promemoria';

  @override
  String get reminderFormEditTitle => 'Modifica promemoria';

  @override
  String get reminderName => 'Cosa c\'è da fare?';

  @override
  String get reminderIntervalHelp =>
      'Scatta al primo di questi limiti. Lascia vuoto quello che non ti serve.';

  @override
  String get reminderErrorName => 'Dai un nome all\'intervento.';

  @override
  String get reminderErrorInterval =>
      'Indica una distanza, delle ore o dei mesi.';

  @override
  String get reminderRemoveTitle => 'Eliminare questo promemoria?';

  @override
  String get reminderRemoveBody =>
      'Nel registro restano gli interventi già fatti.';

  @override
  String get jobChainLube => 'Lubrifica la catena';

  @override
  String get jobChainWearCheck => 'Controlla l\'usura della catena';

  @override
  String get jobSealantTopUp => 'Rabbocca il lattice tubeless';

  @override
  String get jobBrakeBleed => 'Spurga i freni';

  @override
  String get jobForkService => 'Revisione dei foderi della forcella';

  @override
  String get jobShockService => 'Revisione dell\'ammortizzatore posteriore';

  @override
  String get jobBoltCheck => 'Controlla la coppia di serraggio delle viti';

  @override
  String get jobShiftingBattery => 'Ricarica il cambio elettronico';

  @override
  String get serviceLog => 'Registro interventi';

  @override
  String get serviceLogIntro =>
      'Lo storico degli interventi su questa bici, registrato con i chilometri.';

  @override
  String get serviceAddEntry => 'Aggiungi voce';

  @override
  String entryAtDistance(String distance) {
    return 'a $distance';
  }

  @override
  String get entryAtHome => 'A casa';

  @override
  String get entryFormAddTitle => 'Aggiungi al registro';

  @override
  String get entryFormEditTitle => 'Modifica voce';

  @override
  String get entryTitleField => 'Cosa è stato fatto?';

  @override
  String get entryNotes => 'Note';

  @override
  String get entryPlace => 'Dove';

  @override
  String get entryPlaceHelp =>
      'Il nome del negozio. Lascia vuoto se l\'hai fatto a casa.';

  @override
  String get entryCost => 'Costo';

  @override
  String get entryCurrency => 'Valuta';

  @override
  String get entryPart => 'Su quale componente?';

  @override
  String get entryNoPart => 'Nessun componente in particolare';

  @override
  String get entryReminder => 'Su quale promemoria?';

  @override
  String get entryNoReminder => 'Nessun promemoria in particolare';

  @override
  String get entryErrorTitle => 'Scrivi cosa è stato fatto.';

  @override
  String get entryErrorCost =>
      'Inserisci il costo come numero, con una valuta di tre lettere come EUR.';

  @override
  String get entryRemoveTitle => 'Eliminare questa voce?';

  @override
  String get entryRemoveBody =>
      'Viene tolta dal registro. Non si può annullare.';

  @override
  String get entryRemoveDoneBody =>
      'Viene tolta dal registro. Il promemoria continua a contare dal giorno in cui è stato fatto.';

  @override
  String get logFilterLabel => 'Mostra';

  @override
  String get logFilterAll => 'Tutto';

  @override
  String get logFilterEmpty =>
      'Ancora niente nel registro per questo componente.';

  @override
  String get logShowMore => 'Mostra altro';

  @override
  String logReplacedPart(String part) {
    return 'Sostituzione: $part';
  }

  @override
  String logReplacedPartWith(String part, String make) {
    return 'Sostituzione $part: $make';
  }

  @override
  String get bikeServiceDue => 'Manutenzione da fare';

  @override
  String get bikeServiceSoon => 'Manutenzione in arrivo';

  @override
  String notificationReminderSoon(String subject) {
    return 'Manutenzione in scadenza: $subject.';
  }

  @override
  String notificationReminderDue(String subject) {
    return 'Manutenzione da fare: $subject.';
  }

  @override
  String get actionLoadRoutes => 'caricare i percorsi del club';

  @override
  String get actionLoadRoute => 'caricare questo percorso';

  @override
  String get actionAddRoute => 'aggiungere il percorso';

  @override
  String get actionSaveRoute => 'salvare il percorso';

  @override
  String get actionDeleteRoute => 'eliminare il percorso';

  @override
  String get actionLoadClubRides => 'caricare le attività del club';

  @override
  String get actionLoadClubRide => 'caricare questa attività del club';

  @override
  String get actionSaveClubRide => 'salvare l\'attività del club';

  @override
  String get actionCancelClubRide => 'annullare l\'attività del club';

  @override
  String get actionJoinClubRide => 'confermare la tua presenza';

  @override
  String get actionLeaveClubRide => 'ritirare la tua presenza';

  @override
  String get actionLoadCalendarFeed => 'caricare l\'indirizzo del calendario';

  @override
  String get actionSaveCalendarFeed => 'modificare l\'indirizzo del calendario';

  @override
  String get clubRidesTitle => 'Attività del club';

  @override
  String get clubRidesHelp => 'Le prossime attività del club e chi c\'è.';

  @override
  String get clubRidesSeeAll => 'Vedi tutte le attività';

  @override
  String get clubPlanRide => 'Programma un\'attività del club';

  @override
  String get clubPlanShort => 'Pianifica';

  @override
  String get clubRoutesTitle => 'Percorsi';

  @override
  String get clubRoutesHelp =>
      'Le linee condivise dal club, ognuna custodita da chi l\'ha aggiunta.';

  @override
  String get clubRoutesSeeAll => 'Vedi tutti i percorsi';

  @override
  String get clubAddRoute => 'Aggiungi un percorso';

  @override
  String get clubRoutesEmpty =>
      'Ancora nessun percorso. Aggiungine uno dalle tue attività o da un file GPX.';

  @override
  String get routesFilterAll => 'Tutti i fondi';

  @override
  String get routesAll => 'Tutti i percorsi';

  @override
  String get routesMine => 'I miei percorsi';

  @override
  String get routesShared => 'Percorsi condivisi';

  @override
  String get routesSharedEmpty =>
      'Nessuno ha ancora condiviso un percorso con te.';

  @override
  String get routeAudienceTitle => 'Chi può vederla';

  @override
  String get routeAudienceOnlyMe => 'Solo io';

  @override
  String get routeAudienceClub => 'Il mio club';

  @override
  String get routeAudienceEveryone => 'Tutti';

  @override
  String get routeAudienceOnlyMeHelp => 'Solo tu puoi vedere questo percorso.';

  @override
  String get routeAudienceClubHelp =>
      'I membri del tuo club possono vedere questo percorso e chi l\'ha aggiunto.';

  @override
  String get routeAudienceEveryoneHelp =>
      'Tutti i ciclisti di questo server possono vedere questo percorso e chi l\'ha aggiunto.';

  @override
  String get routeAudienceNoClub =>
      'Entra in un club per condividere un percorso con lui.';

  @override
  String get routesIntentLabel => 'Che giro ti va di fare?';

  @override
  String get routesIntentHint =>
      'Per esempio: una salita ripida e voglio sudare';

  @override
  String get routesIntentSend => 'Trova i percorsi';

  @override
  String routesIntentConflict(String a, String b) {
    return '$a o $b? Vanno in direzioni opposte. Tocca quella che intendevi.';
  }

  @override
  String routesIntentUnusable(String words) {
    return 'Non ho potuto usare: $words';
  }

  @override
  String get routesIntentWords => 'Capito dalle parole, non dal modello.';

  @override
  String get actionReadRouteIntents => 'leggere quello che hai scritto';

  @override
  String get routeIntentEasy => 'Facile';

  @override
  String get routeIntentHard => 'Impegnativa';

  @override
  String get routeIntentSteep => 'Salite ripide';

  @override
  String get routeIntentFlat => 'Pianeggiante';

  @override
  String get routeIntentRolling => 'Saliscendi';

  @override
  String get routeIntentShort => 'Corta';

  @override
  String get routeIntentLong => 'Lunga';

  @override
  String get routeIntentLoop => 'Ad anello';

  @override
  String get routeIntentRoad => 'Strada';

  @override
  String get routeIntentGravel => 'Sterrato';

  @override
  String get routesViewMap => 'Mappa';

  @override
  String get routesViewList => 'Elenco';

  @override
  String get routesFilterSource => 'Fonte';

  @override
  String get routesFilterSurface => 'Fondo';

  @override
  String get routesFilterSort => 'Ordine';

  @override
  String get routesSearchMapLabel => 'Mappa dei percorsi che puoi vedere';

  @override
  String get routesSearchEmpty =>
      'Nessun percorso parte da qui. Sposta la mappa o allarga i filtri.';

  @override
  String get routesSearchMore =>
      'Qui ci sono altri percorsi. Ingrandisci per vederli.';

  @override
  String get routesAnyDistance => 'Qualsiasi distanza';

  @override
  String get routesAnyTime => 'Qualsiasi tempo';

  @override
  String routesUpTo(String value) {
    return 'Fino a $value';
  }

  @override
  String get routesEasyOnly => 'Fattibile al mio sforzo facile';

  @override
  String routeSearchEstimateYou(String time, int watts) {
    return 'Circa $time per te, a $watts W.';
  }

  @override
  String routeSearchEstimateReference(String time, int watts) {
    return 'Circa $time per un ciclista di riferimento, a $watts W. Aggiungi FTP e peso in La mia condizione per avere il tuo tempo.';
  }

  @override
  String get routeSearchNoEstimate =>
      'Senza altimetria, nessuna stima del tempo.';

  @override
  String get routesInThisArea => 'In questa zona';

  @override
  String routesInView(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count percorsi',
      one: '1 percorso',
    );
    return '$_temp0';
  }

  @override
  String get routeSearchOpen => 'Apri il percorso';

  @override
  String get routeSearchYours => 'Tua';

  @override
  String get routeEasyBadge => 'Facile per te';

  @override
  String get actionSearchRoutes => 'cercare i percorsi';

  @override
  String routeEstimateNote(int kg, int percent) {
    return 'Una stima per un ciclista di $kg kg con sforzo facile, $percent % dell\'FTP. È uguale per tutti.';
  }

  @override
  String get routeEstimateUnknown =>
      'Questa traccia non ha altimetria, quindi non ha una stima del tempo.';

  @override
  String get routeEstimatedTime => 'Tempo stimato';

  @override
  String get actionReportRoute => 'inviare la segnalazione';

  @override
  String get actionLoadRouteReports => 'caricare i percorsi segnalati';

  @override
  String get actionModerateRoute => 'cambiare cosa mostra il percorso';

  @override
  String get routesReportsMenu => 'Percorsi segnalati';

  @override
  String get routesReportsTitle => 'Percorsi segnalati';

  @override
  String get routesReportsSubtitle =>
      'Cosa hanno segnalato i ciclisti e cosa hai nascosto. Un percorso nascosto resta a chi l\'ha aggiunto.';

  @override
  String get routesReportsEmpty => 'Nessuna segnalazione.';

  @override
  String routeReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segnalazioni',
      one: '1 segnalazione',
    );
    return '$_temp0';
  }

  @override
  String get routeHide => 'Nascondi';

  @override
  String get routeShowAgain => 'Mostra di nuovo';

  @override
  String get routeHideEntry => 'Nascondi a chi la vede';

  @override
  String get routeReport => 'Segnala questo percorso';

  @override
  String get routeReportReason => 'Cosa non va?';

  @override
  String get routeReportHelp =>
      'Solo gli amministratori che seguono questo percorso leggono le tue parole.';

  @override
  String get routeReportSend => 'Invia segnalazione';

  @override
  String get routeHiddenBadge => 'Nascosta';

  @override
  String get routeHiddenByClub =>
      'Un amministratore del club ha nascosto questo percorso al tuo club. È ancora tuo e resta nascosto finché non lo mostra di nuovo.';

  @override
  String get routeHiddenByServer =>
      'Un amministratore del server ha nascosto questo percorso a tutti. È ancora tuo e resta nascosto finché non lo mostra di nuovo.';

  @override
  String notificationRouteHidden(String route) {
    return '$route: un amministratore ha nascosto questo percorso alle persone con cui l\'hai condiviso. È ancora tuo.';
  }

  @override
  String notificationRouteShown(String route) {
    return '$route: un amministratore ha mostrato di nuovo questo percorso.';
  }

  @override
  String get routesEmptyCta => 'Aggiungi il primo percorso';

  @override
  String get routesSortBest => 'Più adatti';

  @override
  String get routesSortNewest => 'Più recenti';

  @override
  String get routesSortShortest => 'Più corte';

  @override
  String get routesSortLongest => 'Più lunghe';

  @override
  String get routeSurfaceRoad => 'Asfalto';

  @override
  String get routeSurfaceGravel => 'Sterrato';

  @override
  String get routeSurfaceMountain => 'Montagna';

  @override
  String get routeSurfaceMixed => 'Misto';

  @override
  String routeAddedBy(String name) {
    return 'Aggiunta da $name';
  }

  @override
  String get routeNotSharedBody => 'Solo tu puoi vedere questo percorso.';

  @override
  String get routeOpenGpx => 'Scarica il GPX';

  @override
  String get routeClubRides => 'Attività del club';

  @override
  String get routeTheRoute => 'Il percorso';

  @override
  String get routeDescription => 'Descrizione';

  @override
  String get routeEdit => 'Modifica percorso';

  @override
  String get routeDeleteConfirmTitle => 'Eliminare il percorso?';

  @override
  String routeDeleteConfirmBody(String name) {
    return 'Rimuove $name dai tuoi percorsi. Non si può annullare. Le attività del club che l\'avevano scelta mantengono i loro dettagli.';
  }

  @override
  String get routeOwnerOnly =>
      'Solo chi ha aggiunto il percorso può modificarlo.';

  @override
  String get addRouteTitle => 'Aggiungi un percorso';

  @override
  String get addRouteHelp =>
      'Un percorso è una linea sulla mappa con un nome. Niente di come l\'hai percorso viene condiviso.';

  @override
  String get addRouteFromRide => 'Da una delle mie attività';

  @override
  String get addRouteFromFile => 'Da un file GPX';

  @override
  String get addRouteChooseFile => 'Scegli un file GPX';

  @override
  String get addRouteNoRides =>
      'Non hai ancora attività con una mappa. Importa un\'attività e torna qui.';

  @override
  String get addRoutePreview => 'Questa è la linea che vedranno gli altri';

  @override
  String get addRoutePrivacyNote =>
      'Le tue zone privacy e il taglio di inizio e fine sono già applicati.';

  @override
  String get addRouteDetails => 'Nome e dettagli';

  @override
  String get addRouteName => 'Nome';

  @override
  String get addRouteDescription => 'Descrizione (facoltativa)';

  @override
  String get addRouteSurface => 'Fondo';

  @override
  String get addRouteSave => 'Aggiungi il percorso';

  @override
  String get editRouteTitle => 'Modifica il percorso';

  @override
  String get ridesEmpty =>
      'Ancora nessuna attività programmata. Un coach può programmare il prossimo.';

  @override
  String get ridesUpcoming => 'In arrivo';

  @override
  String get ridesPast => 'Appena fatte';

  @override
  String get rideCancelled => 'Annullata';

  @override
  String get rideFull => 'Completa';

  @override
  String get rideSignedUp => 'Ci sei';

  @override
  String rideCountIn(int count) {
    return '$count presenti';
  }

  @override
  String ridePlacesLeft(int count, int max) {
    return '$count posti liberi su $max';
  }

  @override
  String get ridePaceEasy => 'Facile';

  @override
  String get ridePaceSteady => 'Regolare';

  @override
  String get ridePaceFast => 'Veloce';

  @override
  String get rideNoDrop => 'Nessuno resta indietro';

  @override
  String ridePlannedBy(String name) {
    return 'Programmata da $name';
  }

  @override
  String get rideMeeting => 'Punto di ritrovo';

  @override
  String get rideRoute => 'Percorso';

  @override
  String get rideNotes => 'Note';

  @override
  String get rideWhoIsIn => 'Chi c\'è';

  @override
  String get rideNobodyIn => 'Ancora nessuno.';

  @override
  String get rideImIn => 'Ci sono';

  @override
  String get rideImOut => 'Non vengo più';

  @override
  String get rideEdit => 'Modifica l\'attività';

  @override
  String get rideCancel => 'Annulla l\'attività';

  @override
  String get rideCancelConfirmTitle => 'Annullare questa attività?';

  @override
  String get rideCancelConfirmBody =>
      'Chi è iscritto riceve una notifica. L\'attività resta sul calendario, annullata.';

  @override
  String get rideCancelledReason => 'Questa attività è annullata.';

  @override
  String get rideFullReason => 'Questa attività è completa.';

  @override
  String get rideStartedReason => 'Questa attività è già iniziata.';

  @override
  String get planRideTitle => 'Programma un\'attività del club';

  @override
  String get editRideTitle => 'Modifica l\'attività';

  @override
  String get rideFormTitle => 'Titolo';

  @override
  String get rideFormMeetingName => 'Nome del punto di ritrovo';

  @override
  String get rideFormPickMeeting => 'Scegli il punto di ritrovo sulla mappa';

  @override
  String get rideFormPickMeetingShort => 'Scegli sulla mappa';

  @override
  String get rideFormRoute => 'Percorso (facoltativo)';

  @override
  String get rideFormNoRoute => 'Nessun percorso';

  @override
  String get rideFormPace => 'Andatura';

  @override
  String get rideFormNoDrop => 'Nessuno resta indietro';

  @override
  String get rideFormNotes => 'Note (facoltative)';

  @override
  String get rideFormMaxRiders =>
      'Numero massimo di partecipanti (facoltativo)';

  @override
  String get rideFormDetails => 'Dettagli';

  @override
  String get rideFormSave => 'Salva l\'attività';

  @override
  String get rideFormNeedTitle => 'Dai un titolo all\'attività.';

  @override
  String get rideFormNeedMeeting => 'Dai un nome al punto di ritrovo.';

  @override
  String get rideFormNeedPoint => 'Scegli il punto di ritrovo sulla mappa.';

  @override
  String get rideFormFuture => 'Scegli una data e un\'ora future.';

  @override
  String get rideFormMaxRange =>
      'Il limite è un numero da 1 a 500, oppure lascialo vuoto.';

  @override
  String get calendarTitle => 'Abbonamento al calendario';

  @override
  String get calendarAddressTitle => 'Il tuo indirizzo';

  @override
  String get clubCalendarCaption => 'Calendario del club';

  @override
  String get calendarHelp =>
      'Abbona il calendario del telefono o del computer alle attività del club. L\'indirizzo è privato: chi lo ha vede le attività del club, mai chi partecipa.';

  @override
  String get calendarInactive => 'Nessun indirizzo del calendario.';

  @override
  String get calendarActive => 'Un indirizzo del calendario è attivo.';

  @override
  String get calendarCreate => 'Crea l\'indirizzo';

  @override
  String get calendarReplace => 'Sostituisci l\'indirizzo';

  @override
  String get calendarReplaceConfirmTitle =>
      'Sostituire l\'indirizzo del calendario?';

  @override
  String get calendarReplaceConfirmBody =>
      'Il vecchio indirizzo smette subito di funzionare e il calendario ha bisogno del nuovo.';

  @override
  String get calendarDelete => 'Ferma l\'indirizzo';

  @override
  String get calendarDeleteConfirmTitle =>
      'Fermare l\'indirizzo del calendario?';

  @override
  String get calendarDeleteConfirmBody =>
      'Il calendario smette di aggiornarsi. Puoi creare un nuovo indirizzo quando vuoi.';

  @override
  String get calendarCopy => 'Copia l\'indirizzo';

  @override
  String get calendarShownOnce =>
      'Copialo ora. Il server conserva solo un hash, quindi non può mostrarlo di nuovo; se lo perdi, sostituiscilo.';

  @override
  String notificationClubRidePlanned(String ride) {
    return '$ride: il club ha programmato un\'attività.';
  }

  @override
  String notificationClubRideChanged(String ride) {
    return '$ride: sono cambiati l\'orario o il punto di ritrovo.';
  }

  @override
  String notificationClubRideCancelled(String ride) {
    return '$ride: l\'attività è annullata.';
  }

  @override
  String notificationPowerRecord(String record) {
    return 'Record personale: $record.';
  }

  @override
  String powerRecordAllTime(String duration, int watts) {
    return 'Miglior $duration di sempre: $watts W';
  }

  @override
  String powerRecordNinetyDays(String duration, int watts) {
    return 'Miglior $duration negli ultimi 90 giorni: $watts W';
  }

  @override
  String recordDurationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String recordDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get supporterBecome => 'Diventa sostenitore';

  @override
  String get supporterKey => 'Chiave di licenza';

  @override
  String get supporterKeyHelp =>
      'Incolla la chiave che hai ricevuto. Viene verificata offline: nessuno vede chi sei.';

  @override
  String get supporterActivate => 'Attiva';

  @override
  String get supporterKeyInvalid =>
      'Questa chiave non è valida. Controlla di averla incollata tutta.';

  @override
  String get supporterAlreadyActivated =>
      'Hai già una licenza da sostenitore, oppure questa chiave è già stata attivata.';

  @override
  String get supporterClubOwnerOnly =>
      'Solo il titolare del club può attivare una licenza del club.';

  @override
  String get supporterUnavailable =>
      'Questo server non accetta licenze da sostenitore.';

  @override
  String supporterThanksName(String name) {
    return 'Grazie, $name.';
  }

  @override
  String get supporterBody =>
      'Hai appena reso Velomine un po\' più libera. Non cambia nessuna funzione: tutto resta di tutti, e i tuoi dati restano tue.';

  @override
  String supporterSerialNumber(int serial, String date) {
    return 'Sostenitore n. $serial · $date';
  }

  @override
  String get supporterReplayLink => 'Rivedi il momento';

  @override
  String get supporterBadgeReplayHint =>
      'Ripete il momento della licenza. Tre tocchi rapidi.';

  @override
  String get supporterContinue => 'Continua';

  @override
  String get supporter => 'Sostenitore';

  @override
  String get supporterHideBadge => 'Nascondi badge sostenitore';

  @override
  String get supporterHideBadgeHelp =>
      'La licenza vale lo stesso. Il badge lo mostri o lo nascondi tu.';

  @override
  String get actionLoadSupporter => 'caricare la tua licenza sostenitore';

  @override
  String get actionActivateSupporter => 'attivare la licenza';

  @override
  String get actionSaveSupporter => 'salvare il badge sostenitore';

  @override
  String get moreActions => 'Altre azioni';

  @override
  String get intensityTitle => 'Facile, moderato, intenso';

  @override
  String intensityShares(String easy, String moderate, String hard) {
    return '$easy % facile · $moderate % moderato · $hard % intenso';
  }

  @override
  String get intensitySource =>
      'Dalla potenza dove ce l\'hai, altrimenti dalla frequenza cardiaca.';

  @override
  String get intensityLabelPolarised =>
      'Polarizzato: quasi tutto facile, una quota vera di intenso, poco in mezzo';

  @override
  String get intensityLabelPyramidal =>
      'Piramidale: molto facile, meno moderato, poco intenso';

  @override
  String get intensityLabelThreshold =>
      'Molto soglia: molta bici a ritmo moderato';

  @override
  String get intensityLabelHiit => 'Molto intenso: molta bici a ritmo intenso';

  @override
  String get intensityLabelBase => 'Base: quasi tutta bici facile';

  @override
  String get intensityLabelMixed => 'Misto';

  @override
  String get seriesWPrimeBalance => 'Bilancio W′';

  @override
  String wPrimeRanOut(String wPrime) {
    return 'Questa attività è stata più dura della tua riserva stimata sopra la potenza critica (W′ $wPrime kJ), quindi la tua riserva reale è probabilmente più grande.';
  }

  @override
  String wPrimeLowest(String min, String wPrime) {
    return 'Bilancio W′ più basso: $min kJ su $wPrime kJ';
  }

  @override
  String efficiencyFactor(String ef) {
    return 'Fattore di efficienza $ef';
  }

  @override
  String decoupling(String pct, String word) {
    return 'Decoupling $pct % · $word';
  }

  @override
  String get decouplingSteady => 'Frequenza cardiaca stabile';

  @override
  String get decouplingDrift => 'Un po\' di deriva';

  @override
  String get decouplingLargeDrift => 'Deriva marcata';

  @override
  String get decouplingSource =>
      'Dal pedalare costante dopo 15 minuti di riscaldamento';

  @override
  String get efficiencyTitle => 'Efficienza aerobica';

  @override
  String get efficiencyEmpty =>
      'Compare dopo un\'attività costante di circa un\'ora con potenza e frequenza cardiaca.';

  @override
  String efficiencyWeekSemantics(String date, String ef, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '1 attività',
    );
    return '$date: fattore di efficienza $ef su $_temp0';
  }

  @override
  String get eventsTitle => 'Eventi';

  @override
  String get noEvents =>
      'Non serve un evento per uscire in bici o costruire la tua settimana.';

  @override
  String get eventAdd => 'Aggiungi un evento';

  @override
  String get eventChange => 'Modifica l\'evento';

  @override
  String get eventName => 'Nome dell\'evento';

  @override
  String get eventKind => 'Tipo';

  @override
  String get eventKindRace => 'Gara';

  @override
  String get eventKindSportive => 'Granfondo';

  @override
  String get eventKindTour => 'Giro';

  @override
  String get eventKindOther => 'Altro';

  @override
  String get eventDistance => 'Distanza';

  @override
  String get eventClimbing => 'Dislivello';

  @override
  String get eventNotes => 'Note';

  @override
  String get eventToday => 'oggi';

  @override
  String eventYourRide(String name) {
    return 'Il tuo evento: $name';
  }

  @override
  String get eventLinkRide => 'Collega un\'attività';

  @override
  String get eventUnlinkRide => 'Scollega';

  @override
  String get eventNoRidesThatDay => 'Nessuna attività pronta in quel giorno.';

  @override
  String get eventDeleteTitle => 'Eliminare questo evento?';

  @override
  String eventDeleteBody(String name) {
    return '«$name» viene rimosso. L\'attività che era resta.';
  }

  @override
  String get errorEventName => 'Dai un nome all\'evento.';

  @override
  String get actionAddEvent => 'aggiungere l\'evento';

  @override
  String get actionSaveEvent => 'salvare l\'evento';

  @override
  String get actionDeleteEvent => 'eliminare l\'evento';

  @override
  String get seriesEstimatedPower => 'Watt stimati';

  @override
  String get statEstimatedAveragePower => 'Potenza media stimata';

  @override
  String get estimatedPowerSource =>
      'Dalla tua velocità, dalla pendenza e dal tuo peso con la bici. Senza vento, quindi sul piano può sbagliare di molto.';

  @override
  String get bikeWeight => 'Peso (kg)';

  @override
  String get bikeWeightHelper =>
      'Serve a stimare i watt sulle attività senza misuratore di potenza.';

  @override
  String get errorBikeWeight =>
      'Inserisci il peso della bici in chilogrammi: da 3 a 40.';

  @override
  String get profileWeightEstimateHint =>
      'Aggiungi il tuo peso per stimare i watt sulle attività senza misuratore di potenza.';

  @override
  String get moreDetailsAll => 'Mostra tutti i dettagli';

  @override
  String get showLess => 'Mostra meno';

  @override
  String get navTraining => 'Allenamento';

  @override
  String get autoTrainingSentence =>
      'Velomine prepara la tua settimana dalle tue attività. È una novità:';

  @override
  String get autoTrainingFeedback => 'dicci cosa non va';

  @override
  String get autoTrainingOffBody =>
      'Il piano di questa settimana e delle prossime sparisce. Le sedute già fatte restano.';

  @override
  String trainingPlanStarts(String day) {
    return 'Il tuo piano inizia $day.';
  }

  @override
  String get trainingHoursLabel => 'Ore a settimana';

  @override
  String get trainingBirthYear => 'Anno di nascita';

  @override
  String get errorTrainingDays =>
      'Scegli almeno un giorno in cui puoi pedalare.';

  @override
  String get errorTrainingHours => 'Inserisci le ore a settimana: da 1 a 30.';

  @override
  String get errorTrainingBirthYear => 'Inserisci il tuo anno di nascita.';

  @override
  String get actionLoadTraining => 'caricare il tuo piano di allenamento';

  @override
  String get actionSaveTrainingPlan => 'salvare le tue impostazioni';

  @override
  String get actionTurnOffTraining => 'disattivare l\'allenamento automatico';

  @override
  String get actionMatchTrainingSession =>
      'rispondere alla domanda sulla seduta';

  @override
  String trainingTodayCaption(String day) {
    return 'Oggi · $day';
  }

  @override
  String get trainingRestDay => 'Riposo';

  @override
  String get trainingRestDaySentence =>
      'Niente oggi. Il riposo fa parte del piano.';

  @override
  String get trainingStatePlanned => 'In programma';

  @override
  String get trainingStateDone => 'Fatto';

  @override
  String trainingStateDoneScore(int score) {
    return 'Fatta · $score';
  }

  @override
  String get trainingStateEasy => 'Facile invece';

  @override
  String get trainingStateMoved => 'Spostato';

  @override
  String trainingStateMovedFrom(String day) {
    return 'Spostato da $day';
  }

  @override
  String get trainingStateSkipped => 'Saltato';

  @override
  String get trainingStateMissed => 'Mancato';

  @override
  String trainingFeel(String range) {
    return 'sensazione $range';
  }

  @override
  String get trainingEstimated => 'stimata';

  @override
  String get trainingSessionMissing =>
      'Questa seduta non è nel piano di questa settimana.';

  @override
  String trainingQuestionTitle(String day, String name) {
    return 'Era questa la tua seduta di $day: $name?';
  }

  @override
  String get trainingQuestionYesterday =>
      'Questa attività somiglia alla seduta pianificata per ieri.';

  @override
  String get trainingQuestionTomorrow =>
      'Questa attività somiglia alla seduta pianificata per domani.';

  @override
  String trainingLinkedTitle(String day, String name) {
    return 'Questa era la tua seduta di $day: $name.';
  }

  @override
  String get trainingNotThisSession => 'Non è questa la seduta';

  @override
  String get actionMakeTrainingEasy => 'rendere facile oggi';

  @override
  String get actionBackToTrainingPlan => 'rimettere la seduta';

  @override
  String get actionMoveTrainingSession => 'spostare la seduta';

  @override
  String get actionSkipTrainingSession => 'saltare la seduta';

  @override
  String get trainingMakeEasy => 'Rendi facile oggi';

  @override
  String get trainingBackToPlan => 'Torna al piano';

  @override
  String get trainingMoveSession => 'Sposta';

  @override
  String get trainingSkipSession => 'Salta';

  @override
  String trainingEasyLine(String reason) {
    return 'Oggi facile: $reason.';
  }

  @override
  String trainingEasyMoved(String day) {
    return 'Il giorno duro si sposta a $day.';
  }

  @override
  String get trainingEasySleptPoorly => 'hai dormito male';

  @override
  String get trainingEasyTired => 'ti senti stanco';

  @override
  String get trainingEasySore => 'hai i muscoli indolenziti';

  @override
  String get trainingEasyFormLow => 'la tua forma è bassa';

  @override
  String get trainingEasyAsked => 'hai chiesto un giorno più facile';

  @override
  String get trainingMoveTitle => 'Sposta questa seduta';

  @override
  String get trainingMoveHelp =>
      'Qualsiasi giorno che resta di questa settimana, che tu pedali quel giorno o no. Un giorno duro non può stare subito prima o dopo un altro giorno duro né l\'attività lunga.';

  @override
  String get trainingMoveRefusedHard =>
      'Subito prima o dopo un altro giorno duro';

  @override
  String get trainingMoveRefusedLongRide =>
      'Subito prima o dopo l\'attività lunga';

  @override
  String get trainingMoveRefusedSession => 'Quel giorno ha già una seduta';

  @override
  String get trainingMoveRefusedLoaded => 'Sarebbe un quarto giorno carico';

  @override
  String trainingMoveNearest(String day) {
    return 'Il giorno più vicino che va bene è $day';
  }

  @override
  String get trainingSkipTitle => 'Salta questa seduta';

  @override
  String get trainingSkipReasonLabel => 'Perché? (facoltativo)';

  @override
  String get trainingSkipReasonTired => 'Stanco';

  @override
  String get trainingSkipReasonIll => 'Malato o infortunato';

  @override
  String get trainingSkipReasonNoTime => 'Niente tempo';

  @override
  String get trainingSkipReasonOther => 'Altro';

  @override
  String get trainingSkipAction => 'Salta';

  @override
  String get trainingSkipRestOfWeek => 'Saltare il resto di questa settimana?';

  @override
  String get trainingSkipRestOfWeekBody =>
      'Vanno anche le sedute che restano di questa settimana, e nessuna si sposta a un altro giorno.';

  @override
  String notificationTrainingToday(String name) {
    return 'Oggi: $name.';
  }

  @override
  String notificationTrainingMoved(String name, String day) {
    return '$name si sposta a $day.';
  }

  @override
  String notificationTrainingSkipped(String name, String day) {
    return '$name di $day è saltata.';
  }

  @override
  String get sessionHowItWent => 'Com\'è andata';

  @override
  String get sessionOfHundred => 'su 100';

  @override
  String get sessionKindSpotOn => 'Perfetta. Seduta da manuale.';

  @override
  String get sessionKindOnPlan => 'Come previsto. Dovrebbe sentirsi così.';

  @override
  String get sessionKindClose =>
      'Bel lavoro: quasi tutto il piano, fatto bene.';

  @override
  String get sessionKindMost => 'Hai fatto la maggior parte. Conta.';

  @override
  String get sessionKindAny =>
      'Sulla carta non è la seduta, ma l\'attività conta.';

  @override
  String sessionPlannedDone(String planned, String done) {
    return '$planned previsti · $done fatti';
  }

  @override
  String sessionMainSetWatts(String planned, String done) {
    return '$planned W previsti · $done W fatti';
  }

  @override
  String sessionMainSetBpm(String planned, String done) {
    return '$planned bpm previsti · $done bpm fatti';
  }

  @override
  String sessionMainSetPlannedOnly(String planned) {
    return '$planned previsti';
  }

  @override
  String get sessionOpenRide => 'Apri l\'attività →';

  @override
  String get sessionTime => 'Tempo';

  @override
  String get sessionEffortScore => 'Punteggio di sforzo';

  @override
  String get sessionMainSet => 'Serie principale';

  @override
  String get relativeNow => 'ora';

  @override
  String relativeMinutes(int count) {
    return '$count min fa';
  }

  @override
  String relativeHours(int count) {
    return '$count h fa';
  }

  @override
  String get relativeYesterday => 'ieri';

  @override
  String get totalsColumnWeek => 'Settimana';

  @override
  String get totalsColumnMonth => 'Mese';

  @override
  String get totalsColumnYear => 'Anno';

  @override
  String wellbeingFeelSentence(String today, String usual) {
    return 'Oggi $today su 5; la tua media è $usual.';
  }

  @override
  String get wellbeingPrivateNotes =>
      'Solo tu vedi le tue note. I coach con cui condividi vedono i punteggi e lo sforzo delle attività, mai le note.';

  @override
  String get accountSearchHint => 'Nome o email';

  @override
  String get askedJustNow => 'richiesta poco fa';

  @override
  String askedHoursAgo(int count) {
    return 'richiesta $count h fa';
  }

  @override
  String askedDaysAgo(int count) {
    return 'richiesta $count g fa';
  }

  @override
  String get registerHelp => 'Pedala, segui la tua forma e tieni i tuoi dati.';

  @override
  String get passwordShow => 'Mostra';

  @override
  String get passwordHide => 'Nascondi';

  @override
  String get recordingScreenOff =>
      'La registrazione continua anche con lo schermo spento. Un banner sopra la navigazione ti riporta qui da ogni pagina.';

  @override
  String get addRouteSourceTitle => 'Da dove viene?';

  @override
  String get addRouteChosen => 'Scelto';

  @override
  String get wellbeingDay => 'Giorno';

  @override
  String get wellbeingRpeColumn => 'RPE';

  @override
  String get importReadingArchive => 'Lettura dell\'archivio';

  @override
  String get rideFeelNotRated => 'Non valutato';

  @override
  String rideFeelEffort(int rpe) {
    return 'Sforzo $rpe/10';
  }

  @override
  String get rideFeelLog => 'Registra lo sforzo';

  @override
  String get rideFeelEdit => 'Modifica';

  @override
  String get rideFeelHide => 'Nascondi';

  @override
  String get statEstimatedAveragePowerShort => 'Pot. media stim.';

  @override
  String get momentHintTouch =>
      'Tocca e trascina un grafico per vedere i valori lungo l\'attività.';

  @override
  String get routesAddShort => 'Aggiungi percorso';

  @override
  String get routeShareEntry => 'Condividi percorso';

  @override
  String get routeDeleteEntry => 'Elimina percorso';

  @override
  String get progressSport => 'Sport';

  @override
  String fitnessHeadline(String fitness, String fatigue, String form) {
    return 'Fitness $fitness · Fatica $fatigue · Forma $form';
  }

  @override
  String totalsRowActivities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '1 attività',
    );
    return '$_temp0';
  }

  @override
  String get athletesActive => 'Atleti attivi';

  @override
  String athletesActiveSharing(int count) {
    return '$count condividono la condizione';
  }

  @override
  String get athletesRoster => 'Elenco degli atleti';

  @override
  String get athletesRosterHint =>
      'Scegli un atleta per vedere la sua condizione.';

  @override
  String get athletesCondition => 'Condizione';

  @override
  String get coachRecentRides => 'Attività recenti';

  @override
  String get coachSharedWith => 'Condivise con l\'allenatore';

  @override
  String coachEffortIn(String days) {
    return 'Punteggio di sforzo, $days';
  }

  @override
  String get range30DaysShort => '30g';

  @override
  String get range90DaysShort => '90g';

  @override
  String get rangeOneYearShort => '1a';

  @override
  String get fitnessAndForm => 'Fitness e forma';

  @override
  String dailyLoadPeak(int rides, int tss) {
    String _temp0 = intl.Intl.pluralLogic(
      rides,
      locale: localeName,
      other: '$rides attività',
      one: '1 attività',
    );
    return '$_temp0 · giorno più duro: punteggio di sforzo $tss.';
  }

  @override
  String intensityLoadTitle(int days) {
    return 'Intensità e carico ${days}g';
  }

  @override
  String get joinCodeHint => 'es. VELO-842';

  @override
  String get joinBrowse => 'Sfoglia';

  @override
  String get joinCreate => 'Crea';

  @override
  String get browseClubsTitle => 'Sfoglia i club';

  @override
  String get browseSearchHint => 'Cerca il nome del club';

  @override
  String get browseSetLocationTitle => 'Imposta la tua posizione';

  @override
  String browseSetLocationBody(int km) {
    return 'I club vicini si vedono entro $km km dalla tua posizione.';
  }

  @override
  String get browseSetLocation => 'Imposta la posizione';

  @override
  String get browseOutOfRangeTitle => 'Nessun club nel raggio';

  @override
  String browseOutOfRangeBody(int km) {
    return 'Nessun club entro $km km. Entra con un codice o creane uno tuo.';
  }

  @override
  String get browseNoMatch => 'Nessun club corrisponde.';

  @override
  String browseRiders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciclisti',
      one: '1 ciclista',
    );
    return '$_temp0';
  }

  @override
  String browseRidesPerWeek(String rides) {
    return '$rides uscite/sett.';
  }

  @override
  String browseDistance(int km) {
    return '$km km';
  }

  @override
  String get browseJoin => 'Entra';

  @override
  String get browseRequest => 'Richiedi';

  @override
  String get browseNoLongerOpen =>
      'Questo club non è più aperto a chi lo cerca.';

  @override
  String get createClubTitle => 'Crea un club';

  @override
  String get createClubName => 'Nome';

  @override
  String get createClubNameHint => 'es. Ciclisti del mattino';

  @override
  String get createClubNameRequired => 'Inserisci il nome del club.';

  @override
  String get createClubHomeBase => 'Sede (facoltativa)';

  @override
  String get createClubHomeBaseHint => 'es. Bergamo';

  @override
  String get createClubHomeBaseTooLong =>
      'La sede può avere al massimo 100 caratteri.';

  @override
  String get createClubDiscipline => 'Disciplina principale (facoltativa)';

  @override
  String get createClubPolicy => 'Come si entra';

  @override
  String get createClubPolicyOpen => 'Aperto';

  @override
  String get createClubPolicyRequest => 'Su richiesta';

  @override
  String get createClubPolicyCode => 'Con codice';

  @override
  String get createClubAction => 'Crea il club';

  @override
  String get nearbyCancelBody =>
      'Il proprietario del club non la vedrà più. Puoi chiedere di nuovo quando vuoi.';

  @override
  String nearbyCancelTitle(String club) {
    return 'Annullare la richiesta a $club?';
  }

  @override
  String get joinErrorDismiss => 'Chiudi l\'errore';

  @override
  String get joinClubPlanEnded => 'Il piano di questo club è scaduto.';

  @override
  String get joinClubFull => 'Questo club è al completo.';

  @override
  String get clubGrowingAfter =>
      ' compariranno qui una volta approvati. Ogni membro sceglie cosa condividere con il club.';

  @override
  String get clubGrowingBefore => 'I ciclisti che entrano con il codice ';

  @override
  String get clubGrowingTitle => 'Fai crescere il club';

  @override
  String clubRosterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attivi',
      one: '1 attivo',
    );
    return '$_temp0';
  }

  @override
  String get clubRoster => 'Elenco del club';

  @override
  String get clubCopyInviteLink => 'Copia il link d\'invito';

  @override
  String get clubCopyInvite => 'Copia invito';

  @override
  String get clubPolicyCodeLabel => 'Con codice';

  @override
  String get clubPolicyRequestLabel => 'Su richiesta';

  @override
  String get clubPolicyOpenLabel => 'Aperto a tutti';

  @override
  String get clubPolicyCodeHint => 'Entra solo chi ha il codice del club.';

  @override
  String get clubPolicyRequestHint => 'I ciclisti chiedono e tu approvi.';

  @override
  String get clubPolicyOpenHint => 'Chiunque nei dintorni può entrare subito.';

  @override
  String get clubEditPolicyNote =>
      'Cambiare la regola mantiene chi è già nel club e le richieste già in attesa.';

  @override
  String get clubEditHomeBaseHelp =>
      'La città o la zona con cui i ciclisti conoscono il club.';

  @override
  String get clubEditHomeBaseHint => 'es. Milano';

  @override
  String get clubEditFailed => 'Non siamo riusciti a salvare il club. Riprova.';

  @override
  String get clubEditSaving => 'Salvataggio…';

  @override
  String get clubEdit => 'Modifica club';

  @override
  String notificationClubJoinedOpen(String name) {
    return '$name è entrato nel tuo club.';
  }

  @override
  String get accountAndData => 'Account e dati';

  @override
  String get privacyAndSharing => 'Privacy e condivisione';

  @override
  String get wellbeingConsentActive =>
      'Attivo · Smetti di usare check-in e note delle attività.';

  @override
  String get clubSharingLabel => 'Condivisione con il club';

  @override
  String get profileWithdrawConsent => 'Revoca il consenso al benessere';

  @override
  String get clubSharingLinkHelp =>
      'Scegli cosa vedono gli allenatori del club e chi ha guardato.';

  @override
  String get clubMembersEmpty => 'Ancora nessun membro.';

  @override
  String get shareRoutesHelper =>
      'I tuoi percorsi, così un\'attività condivisa mostra la mappa.';

  @override
  String get clubStartUnavailable =>
      'La creazione dei club è disattivata su questo server.';

  @override
  String get twoFactorStateOff => 'L\'accesso a due fattori è disattivato.';

  @override
  String privacyZoneRadiusLine(String distance) {
    return 'Raggio $distance';
  }

  @override
  String get intensityEasy => 'Facile';

  @override
  String get intensityModerate => 'Moderato';

  @override
  String get intensityHard => 'Intenso';

  @override
  String get twoFactorCaption => 'Verifica in due passaggi';

  @override
  String get verifyEmailCaption => 'Stato dell’account';

  @override
  String get authBusySigningIn => 'Accesso…';

  @override
  String get authBusyVerifying => 'Verifica…';

  @override
  String get authBusyCreating => 'Creazione…';

  @override
  String get authBusySending => 'Invio…';

  @override
  String get authBusyUpdating => 'Aggiornamento…';

  @override
  String get authBusyChecking => 'Controllo…';

  @override
  String sectionsOf(String group) {
    return 'Sezioni di $group';
  }

  @override
  String get partInstalledLabel => 'Installato il';

  @override
  String get partRemovedLabel => 'Rimosso il';

  @override
  String get lastDoneLabel => 'Ultimo intervento';

  @override
  String get doneOnLabel => 'Fatto il';

  @override
  String get dateLabel => 'Data';

  @override
  String get timeLabel => 'Ora';

  @override
  String get errorEnterPassword => 'Inserisci la password.';

  @override
  String get errorEnterJoinCode => 'Inserisci il codice di accesso del club.';

  @override
  String get navHome => 'Home';

  @override
  String get homeToday => 'Oggi';

  @override
  String get homeTodayTraining => 'Oggi · Allenamento';

  @override
  String get homeTodayClubActivity => 'Oggi · Attività del club';

  @override
  String get homeTodayEvent => 'Oggi · Evento';

  @override
  String get homeLinkSession => 'Seduta';

  @override
  String get homeLinkClubRide => 'Attività del club';

  @override
  String get homeLinkEvent => 'Evento';

  @override
  String get homeLinkActivity => 'Attività';

  @override
  String homeRoute(String name) {
    return 'Percorso: $name';
  }

  @override
  String get homeNothingPlanned => 'Niente in programma per oggi.';

  @override
  String get homeBrowseRoutes => 'Sfoglia i percorsi';

  @override
  String get homeRecent => 'Recenti';

  @override
  String get homeEvents => 'Eventi';

  @override
  String get homeGetStarted => 'Per iniziare';

  @override
  String get homeWelcomeTitle => 'Porta qui le tue uscite';

  @override
  String get homeWelcomeBody =>
      'Carica file FIT, GPX o TCX, oppure importa il tuo archivio Strava per vedere la tua settimana e la tua forma.';

  @override
  String get homeWelcomeBodyRecord =>
      'Carica file FIT, GPX o TCX, importa da Strava o registra la tua prima uscita.';

  @override
  String get homeUploadFiles => 'Carica file';

  @override
  String get homeRecordARide => 'Registra un\'uscita';

  @override
  String get homeAddGoalTitle => 'I tuoi obiettivi';

  @override
  String get homeAddGoalBody =>
      'Aggiungi un obiettivo per vedere come stai andando.';

  @override
  String get homeGoalFitter => 'Essere più in forma';

  @override
  String get homeGoalFaster => 'Andare più forte';

  @override
  String get homeGoalEndurance => 'Più resistenza';

  @override
  String get homeGoalFitterLine => 'La tua fitness di oggi.';

  @override
  String get homeGoalFasterLine =>
      'I tuoi migliori 20 minuti degli ultimi 90 giorni.';

  @override
  String get homeGoalEnduranceLine =>
      'La tua uscita più lunga degli ultimi 90 giorni.';

  @override
  String homeGoalEventLine(String date) {
    return '$date · evento in preparazione.';
  }

  @override
  String homeOf(String value) {
    return 'di $value';
  }

  @override
  String homeRidesOf(int done, int planned) {
    return '$done di $planned uscite';
  }

  @override
  String homeRidesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uscite',
      one: '1 uscita',
    );
    return '$_temp0';
  }

  @override
  String homeWeekSentence(String rides, String why) {
    return '$rides · $why.';
  }

  @override
  String get homeWeekByPlan => 'stabilito dal tuo piano';

  @override
  String get homeWeekByValue => 'il tuo valore settimanale';

  @override
  String get homeWeekByAverage => 'la tua media di 12 settimane';

  @override
  String homeBests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count migliori sforzi',
      one: '1 miglior sforzo',
    );
    return '$_temp0';
  }

  @override
  String get homeCheckIn => 'Fai il check-in per vedere la tua prontezza.';

  @override
  String get homeCheckInLink => 'Check-in';

  @override
  String get homeEventPreparing => 'In preparazione';

  @override
  String get homeEventOnCalendar => 'In calendario';

  @override
  String get homeAllActivities => 'Tutte le attività';

  @override
  String get homeAllTotals => 'Tutti i totali';

  @override
  String get trainingApproachManual => 'Manuale';

  @override
  String get trainingApproachAuto => 'Auto';

  @override
  String get trainingExperimental => 'Sperimentale';

  @override
  String get trainingSubtitle =>
      'Come stai andando con i tuoi obiettivi e cosa fai questa settimana.';

  @override
  String trainingBuiltForEvent(String event, int week, int weeks) {
    return 'Questa settimana è costruita per $event · settimana $week di $weeks.';
  }

  @override
  String trainingBuiltForGoals(String goals) {
    return 'Questa settimana è costruita per $goals.';
  }

  @override
  String trainingBuiltForSessionEvent(String event, int week, int weeks) {
    return 'Costruita per $event · settimana $week di $weeks';
  }

  @override
  String trainingBuiltForSessionGoals(String goals) {
    return 'Costruita per $goals';
  }

  @override
  String get trainingChangeDays => 'Cambia i giorni';

  @override
  String get trainingSwitchManual => 'Passa a manuale';

  @override
  String get trainingSwitchManualTitle => 'Passare a manuale?';

  @override
  String get trainingExperimentalTitle =>
      'L\'allenamento automatico è sperimentale';

  @override
  String get trainingExperimentalOne =>
      'Gli sforzi che propone sono suggerimenti, non consigli medici. Non seguirli alla cieca: rallenta o fermati se non ti senti bene durante un\'uscita e, nel dubbio, chiedi a un medico.';

  @override
  String get trainingExperimentalTwo =>
      'Se hai un problema di cuore o non ti alleni da molto tempo, chiedi prima a un medico.';

  @override
  String get trainingUnderstand => 'Ho capito';

  @override
  String get goalMeasureFitness => 'Fitness';

  @override
  String get goalMeasureBest20 => 'Migliori 20 min';

  @override
  String get goalMeasureLongest => 'Uscita più lunga';

  @override
  String trainingGoalRange(String measure, String range) {
    return '$measure · $range';
  }

  @override
  String trainingGoalTrendUp(String measure, String change) {
    return '$measure ↑ $change in 90 giorni';
  }

  @override
  String trainingGoalTrendDown(String measure, String change) {
    return '$measure ↓ $change in 90 giorni';
  }

  @override
  String trainingGoalTrendFlat(String measure) {
    return '$measure · nessuna variazione in 90 giorni';
  }

  @override
  String trainingGoalNoData(String measure) {
    return '$measure · ancora nessun dato';
  }

  @override
  String get trainingSetTarget => 'Imposta un obiettivo';

  @override
  String trainingEventLine(int percent, String days) {
    return 'Preparazione $percent % · $days';
  }

  @override
  String trainingEventsMore(int count) {
    return '+$count altri';
  }

  @override
  String get trainingAddGoalLine =>
      'Aggiungi un obiettivo per vedere come stai andando';

  @override
  String get trainingGoalsLink => 'Obiettivi →';

  @override
  String get trainingEventsLink => 'Eventi →';

  @override
  String get trainingGoalsNone => 'Ancora nessun obiettivo';

  @override
  String trainingGoalsActive(int count, String names) {
    return '$count attivi · $names';
  }

  @override
  String get trainingEventsNone => 'Ancora nessun evento';

  @override
  String get trainingValuesTitle => 'I tuoi valori';

  @override
  String get trainingEditValues => 'Modifica valori';

  @override
  String get trainingValuesEmpty =>
      'Imposta un valore settimanale, mensile o annuale per tempo, distanza, dislivello o uscite.';

  @override
  String get trainingValuesPlanNote =>
      'Il tuo piano stabilisce i valori settimanali.';

  @override
  String get trainingValuesEmptyHelp =>
      'Lascia vuoto un campo se non vuoi un valore.';

  @override
  String trainingValueOf(String current, String target) {
    return '$current di $target';
  }

  @override
  String get trainingValueYours => 'il tuo valore';

  @override
  String get trainingValueRides => 'Uscite';

  @override
  String trainingDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni rimasti',
      one: '1 giorno rimasto',
      zero: 'ultimo giorno',
    );
    return '$_temp0';
  }

  @override
  String trainingHintRides(int done, int target, String left) {
    return '$done di $target uscite, $left.';
  }

  @override
  String trainingHintRidesDone(int done, int target) {
    return '$done di $target uscite: la settimana è fatta.';
  }

  @override
  String trainingHintLongest(String longest, String target) {
    return 'La tua uscita più lunga è $longest; il tuo obiettivo è $target.';
  }

  @override
  String trainingAim(String event, int hours, int longRide) {
    return 'Per $event, punta a circa $hours h a settimana con un\'uscita lunga di oltre $longRide h';
  }

  @override
  String get trainingAimUse => 'Usa';

  @override
  String get trainingSetupCardTitle => 'Due cose per il tuo piano';

  @override
  String get trainingSetupCardBody =>
      'Di\' a Velomine quanto tempo hai e in che giorni pedali.';

  @override
  String trainingHoursChip(int hours) {
    return '$hours h';
  }

  @override
  String get trainingHoursType => 'Oppure scrivi le ore';

  @override
  String get trainingRidingDays => 'Giorni in bici';

  @override
  String get trainingLongRideDay => 'Giorno dell\'uscita lunga';

  @override
  String get trainingBuild => 'Costruisci il mio piano';

  @override
  String get trainingSessionsTitle => 'Le sedute di questa settimana';

  @override
  String get trainingRestorePlanned => 'Ripristina l\'uscita prevista';

  @override
  String trainingAbout(String distance) {
    return 'Circa $distance';
  }

  @override
  String trainingClimbing(String climbing) {
    return '$climbing di dislivello';
  }

  @override
  String get trainingUsedTitle => 'Cosa ha usato il piano';

  @override
  String trainingUsedLine(String items) {
    return 'Costruito a partire da $items.';
  }

  @override
  String trainingUsedFtp(int watts) {
    return 'FTP $watts W';
  }

  @override
  String trainingUsedWeight(String weight) {
    return 'peso $weight';
  }

  @override
  String trainingUsedThreshold(int bpm) {
    return 'frequenza cardiaca di soglia $bpm';
  }

  @override
  String get trainingUsedNothing =>
      'Il piano non ha ancora nessuno dei tuoi numeri. Aggiungili per indicazioni migliori.';

  @override
  String get trainingUsedMaxHeartRate =>
      'Aggiungi la tua frequenza cardiaca massima per indicazioni migliori';

  @override
  String get trainingShapeTitle => 'Struttura della seduta';

  @override
  String get trainingEffortTitle => 'Sforzo previsto';

  @override
  String trainingShapedFromEvent(String event) {
    return 'Costruita sul rapporto dislivello/distanza di $event e sulla tua andatura abituale. Va bene qualsiasi giro su strada con un profilo simile.';
  }

  @override
  String get trainingShapedFromYou =>
      'Costruita sulla tua andatura e sul tuo dislivello abituali. Va bene qualsiasi giro su strada con un profilo simile.';

  @override
  String trainingFlatAlternative(int reps, int minutes, String effort) {
    return 'Non hai salite vicino a te? Fai $reps × $minutes min a sforzo da salita ($effort) in piano o al chiuso.';
  }

  @override
  String get trainingEffortVeryEasy =>
      'Molto facile: potresti chiacchierare per tutta l\'uscita';

  @override
  String get trainingEffortEasy => 'Facile: riesci a parlare a frasi intere';

  @override
  String get trainingEffortSteady => 'Costante: solo frasi brevi';

  @override
  String get trainingEffortHard => 'Duro: poche parole alla volta';

  @override
  String get trainingEffortVeryHard => 'Durissimo: non riesci a parlare';

  @override
  String get errorValue =>
      'Inserisci un numero maggiore di 0, oppure lascia vuoto.';

  @override
  String get goalsSubtitle =>
      'Quello che vuoi raggiungere nel tempo. Fino a 3 obiettivi, ognuno con un numero da raggiungere.';

  @override
  String get goalsYours => 'I tuoi obiettivi';

  @override
  String goalsCount(int count) {
    return '$count su 3';
  }

  @override
  String get goalsNone =>
      'Ancora nessun obiettivo. Scrivi qui sotto cosa vuoi raggiungere.';

  @override
  String get goalsAddTitle => 'Aggiungi un obiettivo';

  @override
  String goalsSlotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restano $count posti',
      one: 'Resta 1 posto',
    );
    return '$_temp0. Scrivi con parole tue cosa vuoi raggiungere.';
  }

  @override
  String goalsFull(int count) {
    return 'Hai $count obiettivi. Rimuovine uno per aggiungerne un altro.';
  }

  @override
  String get goalsSentenceLabel => 'Cosa vuoi raggiungere?';

  @override
  String get goalsSentenceHint =>
      'es. andare più forte, più resistenza o essere più in forma';

  @override
  String get goalsSentenceSend => 'Leggi quello che ho scritto';

  @override
  String get goalsAddButton => 'Aggiungi obiettivi';

  @override
  String get goalsConflict =>
      'Andare più forte e con meno tempo vanno in direzioni opposte.';

  @override
  String get goalsLessTime => 'Con meno tempo';

  @override
  String goalsCouldNotUse(String wishes) {
    return 'Non siamo riusciti a usare: $wishes';
  }

  @override
  String get goalsEventsHelp =>
      'Gare, granfondo e giri sono eventi. Attiva «Prepararsi per questo evento» per farne un obiettivo.';

  @override
  String goalsEventShapes(String name, String date) {
    return 'Per $name ($date) è attivo «Prepararsi per questo evento»: il tuo piano settimanale è costruito su questo evento.';
  }

  @override
  String goalChipTarget(String goal, String target) {
    return '$goal · obiettivo $target';
  }

  @override
  String goalChipChange(String goal, String from, String to) {
    return '$goal · modifica obiettivo $from → $to';
  }

  @override
  String goalStartedAt(String measure, String value) {
    return '$measure · partenza da $value';
  }

  @override
  String goalTargetIs(String value) {
    return 'Obiettivo $value';
  }

  @override
  String goalSuggestion(String measure, String current, String target) {
    return 'Adesso, $measure: $current. Punti a $target?';
  }

  @override
  String goalAimFor(String value) {
    return 'Punti a $value?';
  }

  @override
  String get goalEditTarget => 'Modifica obiettivo';

  @override
  String get goalSetTarget => 'Imposta un obiettivo';

  @override
  String get goalNeedsPowerMeter =>
      'Per misurare quanto vai più forte serve un misuratore di potenza. Nel frattempo, Fitness mostra come stai migliorando →';

  @override
  String get goalRemove => 'Rimuovi';

  @override
  String get goalRemoveTitle => 'Rimuovere questo obiettivo?';

  @override
  String get goalRemoveBody =>
      'L\'obiettivo e il suo traguardo vengono rimossi. Le tue attività restano esattamente come sono.';

  @override
  String get eventsSubtitle =>
      'Gare, granfondo e giri con una data. Attiva «Prepararsi per questo evento» per contarne uno come obiettivo.';

  @override
  String get eventsUpcoming => 'In arrivo';

  @override
  String eventDaysToGo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'tra $days giorni',
      one: 'tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get eventsPast => 'Passati';

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventi',
      one: '1 evento',
    );
    return '$_temp0';
  }

  @override
  String eventsShape(String name) {
    return '$name guida le sedute della settimana in Allenamento.';
  }

  @override
  String get eventKindSportiveOption => 'Granfondo';

  @override
  String get eventPrepare => 'Prepararsi per questo evento';

  @override
  String get eventPrepareHelp =>
      'Il tuo piano costruisce la forma fino a questo evento, a partire da circa 12 settimane prima.';

  @override
  String get eventPrepareFuture => 'Puoi prepararti solo per un evento futuro.';

  @override
  String get eventPrepareCounts =>
      'Le sedute rese più facili contano come fatte';

  @override
  String eventPrepareNearest(String name) {
    return '$name è il più vicino';
  }

  @override
  String get eventPreparing => 'In preparazione';

  @override
  String get eventOnCalendar => 'In calendario';

  @override
  String get eventNotAGoal => 'Salvato in calendario, non è un obiettivo';

  @override
  String eventPrepStarted(String date, int week, int weeks) {
    return 'Preparazione iniziata il $date · settimana $week di $weeks';
  }

  @override
  String eventPrepStarts(String date) {
    return 'La preparazione inizia il $date';
  }

  @override
  String eventPrepWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Mancano $weeks settimane: il piano le sfrutta al meglio',
      one: 'Manca 1 settimana: il piano la sfrutta al meglio',
    );
    return '$_temp0';
  }

  @override
  String eventLongestClimb(String value) {
    return 'salita più lunga $value';
  }

  @override
  String eventExpectedTime(String time) {
    return 'circa $time';
  }

  @override
  String eventExpectedEstimate(String time) {
    return 'circa $time (stima)';
  }

  @override
  String get eventRouteLink => 'Percorso →';

  @override
  String get eventRideLink => 'La tua attività →';

  @override
  String get eventAttachRoute => 'Collega un percorso';

  @override
  String get eventRouteAttached => 'Percorso collegato';

  @override
  String get eventRouteRemove => 'Rimuovi il percorso';

  @override
  String get eventNoRoutes =>
      'Ancora nessun percorso. Scegli un file GPX per aggiungerne uno.';

  @override
  String get eventExpectedLabel => 'Tempo previsto';

  @override
  String get eventExpectedHint => 'es. 5 h 15';

  @override
  String get eventExpectedHelp =>
      'Se lo lasci vuoto, Velomine lo stima dalla tua velocità abituale.';

  @override
  String get errorEventTime => 'Scrivi il tempo in ore e minuti, come 5 h 15.';

  @override
  String get routePicked => 'Scelto';

  @override
  String routesPickedCount(int count) {
    return 'Scelti ($count)';
  }

  @override
  String get routesPickedEmpty =>
      'Ancora nessun percorso scelto. Tocca «Pedala questo percorso» nella scheda di un percorso per sceglierlo.';

  @override
  String get routePickedMessage => 'Aggiunto ai percorsi scelti';

  @override
  String get recordRoute => 'Percorso';

  @override
  String get recordRouteNone => 'Nessuno';

  @override
  String get recordRouteFree => 'Uscita libera';

  @override
  String get recordRouteClubActivity => 'Attività del club di oggi';

  @override
  String get recordRouteEvent => 'Evento di oggi';

  @override
  String get saveActivity => 'Salva attività';

  @override
  String get activityDiscard => 'Scarta';

  @override
  String get activityDetails => 'Dettagli dell\'attività';

  @override
  String get activityDetailsOptional => 'Tutto facoltativo';

  @override
  String get activitySurface => 'Fondo';

  @override
  String get activityWhere => 'Dove';

  @override
  String get activityMtb => 'MTB';

  @override
  String get activityOutdoors => 'All\'aperto';

  @override
  String get activityIndoors => 'Indoor';

  @override
  String get hideDetails => 'Nascondi i dettagli';

  @override
  String get rideTechnicalNumbers => 'Dati tecnici';

  @override
  String ftpSuggestionNew(String watts) {
    return 'Nuovo FTP $watts W';
  }

  @override
  String get ftpSuggestionUseShort => 'Usa';

  @override
  String get coachMadeEasy => 'Resa più facile dopo il check-in di oggi';

  @override
  String coachMadeEasyBecause(String reason) {
    return 'Resa più facile dopo il check-in di oggi: $reason.';
  }

  @override
  String chartValue(String value) {
    return 'Valore $value';
  }

  @override
  String totalsYearLabel(String label, int year) {
    return '$label ($year)';
  }

  @override
  String totalsKpiOfWeek(String done, String target) {
    return '$done di $target questa settimana';
  }

  @override
  String totalsKpiThisWeek(String value) {
    return '$value questa settimana';
  }

  @override
  String totalsKpiYearValue(String value) {
    return 'Valore: $value / anno';
  }

  @override
  String totalsKpiRidesOfWeek(int done, int target) {
    return '$done di $target attività questa settimana';
  }

  @override
  String totalsKpiRidesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '1 attività',
    );
    return '$_temp0 questa settimana';
  }

  @override
  String get efficiencyUp =>
      'Più potenza a parità di frequenza cardiaca rispetto alla volta prima.';

  @override
  String get efficiencyDown =>
      'Meno potenza a parità di frequenza cardiaca rispetto alla volta prima.';

  @override
  String get efficiencySame =>
      'La tua potenza per ogni battito nelle attività regolari.';

  @override
  String get efficiencyAddNumbers => 'Aggiungi i numeri in La mia condizione';

  @override
  String get efficiencyUses =>
      'Usa FTP e frequenza cardiaca di La mia condizione';

  @override
  String get efficiencyNumbers => 'I numeri in La mia condizione';

  @override
  String get powerChange => 'Cambia';

  @override
  String get powerNoMeterTitle =>
      'La potenza richiede un misuratore di potenza';

  @override
  String get powerNoMeterBody =>
      'I tuoi migliori sforzi, la curva di potenza e la potenza critica compaiono dopo la tua prima uscita con uno.';

  @override
  String get powerNoMeterLink =>
      'Conosci già il tuo FTP? Aggiungilo in La mia condizione';

  @override
  String vo2MaxFrom(int watts, String weight) {
    return 'Dai tuoi migliori 5 minuti ($watts W) a $weight.';
  }

  @override
  String bestEffortsFooter(int days) {
    return 'Migliori sforzi degli ultimi $days giorni';
  }

  @override
  String bestEffortsFooterAtWeight(int days, String weight) {
    return 'Migliori sforzi degli ultimi $days giorni a $weight';
  }

  @override
  String ftpEstimateFrom(int minutes, int watts) {
    return 'Stima dal tuo migliore sforzo di $minutes min: $watts W';
  }

  @override
  String get wellbeingManageConsent => 'Gestisci il consenso →';

  @override
  String get termsTitle => 'Prima di pedalare';

  @override
  String get termsCaption => 'Termini e privacy';

  @override
  String get termsHelp =>
      'Velomine è una prova gratuita gestita da una sola persona. Leggi prima queste pagine.';

  @override
  String get termsRead => 'Termini d\'uso';

  @override
  String get termsReadPrivacy => 'Informativa sulla privacy';

  @override
  String get termsAccept => 'Ho almeno 18 anni e accetto i termini d\'uso.';

  @override
  String get termsContinue => 'Continua';

  @override
  String get healthConsentAllow =>
      'Autorizzo Velomine a usare i miei dati sulla salute (facoltativo).';

  @override
  String get healthConsentBody =>
      'Sono la tua frequenza cardiaca, la potenza, il peso e i valori di forma calcolati da questi, come FTP e carico di allenamento. Vengono dai file delle tue attività, dai servizi che colleghi, come Garmin o Wahoo, e da ciò che inserisci. Velomine li usa solo per mostrarti attività e allenamento, e gli allenatori vedono solo ciò che condividi con loro. Senza questo consenso non puoi aggiungere attività; tutto il resto funziona. Puoi revocarlo in qualsiasi momento dal Profilo.';

  @override
  String get healthConsentAllowTitle => 'Autorizza i dati sulla salute';

  @override
  String get healthConsentAllowAction => 'Autorizza';

  @override
  String get healthConsentOff => 'Non attivo · Non puoi aggiungere attività.';

  @override
  String get healthConsentWithdraw => 'Revoca il consenso ai dati sulla salute';

  @override
  String get healthConsentOn =>
      'Autorizzato · Frequenza cardiaca, potenza, peso e valori di forma.';

  @override
  String get healthConsentWithdrawTitle =>
      'Revocare ed eliminare le tue attività?';

  @override
  String get healthConsentWithdrawBody =>
      'Vengono eliminate tutte le attività con il file originale, e i tuoi FTP, potenza critica, frequenze cardiache e peso, e viene scollegato ogni servizio collegato. Spariscono anche i chilometri che hanno aggiunto alle tue bici. Non si può annullare: scarica prima i tuoi dati se vuoi conservarli.';

  @override
  String get healthConsentWithdrawAction => 'Revoca ed elimina';

  @override
  String get failureHealthConsent =>
      'Autorizza prima i dati sulla salute nel Profilo: le attività contengono frequenza cardiaca e potenza.';

  @override
  String get actionAcceptTerms => 'accettare i termini';

  @override
  String get actionSaveHealthConsent =>
      'cambiare il consenso ai dati sulla salute';

  @override
  String get connectionsTitle => 'Servizi collegati';

  @override
  String get connectionsIntro =>
      'Lascia che Velomine recuperi le tue attività, così non devi caricarle.';

  @override
  String get connectionsRowHelp =>
      'Fai arrivare le tue attività senza caricarle.';

  @override
  String get connectionComingSoon => 'Prossimamente';

  @override
  String get connectionNotSetUp => 'Non ancora disponibile su questo server';

  @override
  String connectionConnect(String service) {
    return 'Collega $service';
  }

  @override
  String get connectionReconnect => 'Collega di nuovo';

  @override
  String connectionConsent(String service) {
    return 'Accedi sulla pagina di $service e decidi lì. Se accetti, Velomine può leggere il tuo profilo $service e le tue attività, passate e nuove. Non vede mai la tua password e non cambia nulla su $service.';
  }

  @override
  String connectionConsentNewOnly(String service) {
    return 'Accedi sulla pagina di $service e decidi lì. Se accetti, Velomine riceve le attività che registri da ora in poi. $service non invia quelle passate: caricale come file. Velomine non vede mai la tua password e non cambia nulla su $service.';
  }

  @override
  String get connectionSharing =>
      'Le attività che arrivano seguono le tue scelte di privacy e condivisione, come quelle che carichi.';

  @override
  String get connectionInBrowser =>
      'Si apre Velomine nel browser. Accedi lì e collega il servizio da Profilo, Servizi collegati.';

  @override
  String connectionOn(String service) {
    return 'Le nuove attività da $service arrivano da sole.';
  }

  @override
  String get connectionImporting =>
      'Le tue attività stanno arrivando. Può volerci qualche minuto.';

  @override
  String connectionLastSync(String when) {
    return 'Ultimo controllo: $when';
  }

  @override
  String connectionUnavailable(String service) {
    return '$service non ha risposto. Velomine riproverà da solo.';
  }

  @override
  String connectionNeedsReconnect(String service) {
    return '$service non permette più a Velomine di leggere le tue attività. Collegalo di nuovo per continuare a riceverle.';
  }

  @override
  String get connectionDisconnect => 'Scollega';

  @override
  String connectionDisconnectTitle(String service) {
    return 'Scollegare $service?';
  }

  @override
  String connectionDisconnectBody(String service) {
    return 'Velomine smette di leggere il tuo account $service e ne dimentica l\'accesso. Le attività già arrivate restano.';
  }

  @override
  String get connectionDenied =>
      'Non è stato collegato nulla, perché l\'accesso non è stato approvato.';

  @override
  String get connectionFailed =>
      'Il collegamento non è riuscito. Forse è passato troppo tempo, o sei tornato con un altro account. Riprova.';

  @override
  String notificationRideReadyDay(String day) {
    return 'La tua attività è pronta: $day.';
  }

  @override
  String get viewSummary => 'Panoramica';

  @override
  String get coachValuesTitle => 'I suoi obiettivi';

  @override
  String get coachValueTheirs => 'scelto dall\'atleta';

  @override
  String get coachWeekByPlan => 'stabilito dal piano';

  @override
  String get homeTodayMakeEasy =>
      'Oggi la tua prontezza è bassa. Puoi rendere facile questa sessione.';

  @override
  String routeSearchEstimateRides(String time) {
    return 'Circa $time per te, al ritmo delle tue uscite passate.';
  }

  @override
  String get routeEstimateNoteRides =>
      'Una stima per te, al ritmo delle tue uscite passate.';

  @override
  String get routeEstimateNoteFtp =>
      'Una stima per te con sforzo facile, dal tuo FTP e dal tuo peso.';

  @override
  String get actionLoadBlockedRiders => 'caricare i ciclisti bloccati';

  @override
  String get actionBlockRider => 'bloccare questo ciclista';

  @override
  String get actionUnblockRider => 'sbloccare questo ciclista';

  @override
  String get actionLoadRiderReports => 'caricare i ciclisti segnalati';

  @override
  String get actionCloseRiderReports => 'chiudere le segnalazioni';

  @override
  String riderReport(String name) {
    return 'Segnala $name';
  }

  @override
  String riderReportHelp(String name) {
    return 'Solo gli amministratori di Velomine leggono le tue parole. $name non riceve alcun avviso.';
  }

  @override
  String get riderReportReason => 'Cosa non va?';

  @override
  String get riderReportSent =>
      'Segnalazione inviata. La leggerà un amministratore.';

  @override
  String riderBlock(String name) {
    return 'Blocca $name';
  }

  @override
  String riderBlockBody(String name) {
    return 'Non vedrete più i percorsi condivisi l\'uno dall\'altro, né ciò che l\'altro condivide con gli allenatori. $name non riceve alcun avviso ed entrambi restate nel club.';
  }

  @override
  String get riderBlockAction => 'Blocca';

  @override
  String get riderBlockedMessage =>
      'Ciclista bloccato. Puoi annullare nel Profilo, in Privacy delle attività.';

  @override
  String get riderUnblock => 'Sblocca';

  @override
  String get blockedRidersTitle => 'Ciclisti bloccati';

  @override
  String get blockedRidersHelp =>
      'Tu e un ciclista bloccato non vedete ciò che l\'altro condivide.';

  @override
  String get blockedRidersEmpty => 'Non hai bloccato nessuno.';

  @override
  String get riderReportsTitle => 'Ciclisti segnalati';

  @override
  String get riderReportsClose => 'Chiudi segnalazione';

  @override
  String notificationRiderReported(String name) {
    return 'Qualcuno ha segnalato $name.';
  }

  @override
  String get actionJoinAndroidTest => 'inviare il tuo indirizzo';

  @override
  String get betaTitle => 'Velomine è in beta';

  @override
  String get betaBody =>
      'Possono esserci errori, ed è per questo che per ora è gratis. Tieni una copia dei file delle uscite a cui tieni e dicci cosa non funziona.';

  @override
  String get betaTestTitle =>
      'Hai un telefono Android? Aiutaci ad arrivare su Google Play.';

  @override
  String get betaTestBody =>
      'Servono almeno 12 persone per 14 giorni. La prova non è ancora aperta: lascia l\'indirizzo del tuo account Google e riceverai l\'invito quando inizia. L\'indirizzo viene dato a Google per farti entrare. Devi avere almeno 18 anni.';

  @override
  String get betaTestEmail => 'L\'indirizzo del tuo account Google';

  @override
  String get betaTestJoin => 'Offriti per la prova';

  @override
  String get betaTestSent =>
      'Grazie. Riceverai l\'invito quando la prova inizia.';

  @override
  String get betaAccept => 'Ho capito, continua';

  @override
  String get recorderLocationTitle => 'Velomine usa la tua posizione';

  @override
  String get recorderLocationBody =>
      'Velomine raccoglie dati sulla posizione per registrare percorso, distanza e velocità, anche quando l\'app è chiusa o non in uso. Lo fa solo da Inizia fino a quando fermi l\'attività.\n\nL\'attività viene salvata su questo telefono e inviata al tuo account Velomine. Ora il telefono ti chiederà il permesso.';

  @override
  String get recorderLocationAccept => 'Accetto';

  @override
  String get recorderLocationDecline => 'Non ora';

  @override
  String get privacyDocuments => 'Documenti';
}
