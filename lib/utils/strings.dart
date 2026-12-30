/*
 * Copyright (c) 2019 by Yann39.
 *
 * This file is part of CCTeam application.
 *
 * CCTeam is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * CCTeam is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with CCTeam. If not, see <http://www.gnu.org/licenses/>.
 */

/// Class that holds string constants
class AppString {
  /// Format the specified [source] string according to the given [arguments].
  /// Parameters in the source string must be numbered in the format {x} starting from 0.
  /// Example : format('Hello {0}, your preferred color is {1}.', ['Bob', 'purple'])
  static format(String source, List<dynamic> arguments) {
    int index = 0;
    arguments.forEach(
      (element) => source = source.replaceFirst("{${index++}}", element != null ? element.toString() : "null"),
    );
    return source;
  }

  static const String applicationTitle = 'CCTeam';
  static const String applicationTagline = 'L\'application officielle du motoclub CCTeam';

  // About page
  static const String aboutTitle = 'A propos';
  static const String aboutPurposeTitle = 'Pourquoi cette application ?';
  static const String aboutPurposeBody =
      'CCTeam rassemble en un seul endroit la vie du club : calendrier des roulages et inscriptions, '
      'profils des membres et de leurs motos, fiches détaillées des circuits, chronos et records personnels, '
      'galeries photos des sorties, et actualités du club.';
  static const String aboutFeaturesTitle = 'Fonctionnalités principales';
  static const String aboutFeatureCalendar = 'Calendrier des roulages et inscriptions';
  static const String aboutFeatureMembers = 'Annuaire des membres et de leurs motos';
  static const String aboutFeatureMaintenance = 'Suivi de l\'entretien de vos motos et rappels';
  static const String aboutFeatureTracks = 'Fiches des circuits et records du tour';
  static const String aboutFeatureChronos = 'Suivi de vos chronos personnels';
  static const String aboutFeatureStats = 'Statistiques personnelles et diagrammes';
  static const String aboutFeatureGalleries = 'Galeries photos des sorties';
  static const String aboutFeatureNews = 'Actualités du club';
  static const String aboutPrivacyTitle = 'Confidentialité et données';
  static const String aboutPrivacyBody =
      'Cette application est entièrement gratuite et sans publicité. Vos données personnelles ne sont '
      'jamais revendues à des tiers. L\'ensemble des données du club est hébergé en Suisse, '
      'conformément à la législation suisse sur la protection des données.';
  static const String aboutOpenSourceTitle = 'Open source';
  static const String aboutOpenSourceBody =
      'CCTeam est un projet open source, conçu avec Flutter et distribué sous licence GNU GPL v3. '
      'Le code source est librement consultable et améliorable par la communauté.';
  static const String aboutThirdPartyLicenses = 'Licences des composants tiers';
  static const String aboutSourceApp = 'Code source de l\'application';
  static const String aboutSourceServer = 'Code source du serveur';
  static const String aboutSourceAppUrl = 'https://github.com/Yann39/ccteam-flutter';
  static const String aboutSourceServerUrl = 'https://github.com/Yann39/ccteam-graphql';
  static const String aboutCopyright = '© 2019–2026 Yann39';

  static const String formNotValid = 'Le formulaire n\'est pas valide. Corrigez les erreurs puis essayer à nouveau.';

  static const String error = 'Erreur';
  static const String warning = 'Attention';
  static const String info = 'Information';
  static const String success = 'Succès';
  static const String back = 'Retour';
  static const String cancel = 'Annuler';
  static const String save = 'Enregistrer';
  static const String confirm = 'Confirmer';
  static const String delete = 'Supprimer';
  static const String connect = 'Se connecter';
  static const String register = 'S\'inscrire';
  static const String send = 'Envoyer';
  static const String validate = 'Valider';
  static const String share = 'Partager';
  static const String like = 'J\'aime';
  static const String unlike = 'Je n\'aime plus';
  static const String continue1 = 'Continuer';
  static const String resendOtp = 'Renvoyer';
  static const String resendOtpCooldown = 'Renvoyer ({0}s)';
  static const String resendOtpTooSoon = 'Patientez encore {0}s avant de renvoyer un code';
  static const String verify = 'Vérifier';
  static const String finish = 'Terminer';
  static const String createAccount = 'Créer un compte';
  static const String or = 'ou';
  static const String tryDemo = 'Essayer la démo';
  static const String leaveDemo = 'Quitter la démo';
  static const String demoBanner =
      'Version de démonstration : données fictives, aucune modification n\'est enregistrée';
  static const String demoReadOnly = 'Cette action n\'est pas disponible dans la version de démonstration';
  static const String demoGalleriesNotAvailable =
      'Les galeries photos ne sont pas disponibles dans la version de démonstration';
  static const String demoLoginError = "La démo n'est pas disponible pour le moment, veuillez réessayer plus tard";
  static const String enterPasscode = 'Saisissez votre passcode';
  static const String createYourPasscode = 'Création de votre passcode';
  static const String useAnotherEmailAddress = 'Utiliser une autre adresse e-mail';
  static const String emailAddressVerification = 'Vérification de l\'adresse e-mail';
  static const String codeNotReceived = 'Code non reçu ?';
  static const String contentNotLoaded = 'Le contenu n\'a pas pu être chargé';
  static const String noContentToDisplay = 'Aucun contenu à afficher';
  static const String contentReservedForMembers = 'This content is available only for members';

  static const String notDefined = 'Non-défini';
  static const String confirmation = 'Confirmation';
  static const String identification = 'Identification';
  static const String registration = 'Inscription';
  static const String askNewPassword = 'Demande de nouveau mot de passe';
  static const String infoLoginEmail =
      'Pour vous connecter, indiquez l\'adresse e-mail liée à votre compte. Si vous n\'avez pas de compte, vous devez en créer un.';
  static const String infoRegister =
      'Complétez le formulaire ci-dessous pour commencer le processus d\'inscription. Un code vous sera envoyé afin de vérifier votre adresse e-mail.';
  static const String infoLoginOtp = 'Indiquez le code qui vous a été envoyé à l\'adresse';
  static const String deviceVerificationTitle = 'Nouvel appareil détecté';
  static const String deviceVerificationInfo =
      'Pour votre sécurité, cet appareil doit être confirmé. Indiquez le code qui vient d\'être envoyé à l\'adresse';
  static const String timeLeft = 'Temps restant';
  static const String passcodeInfo = 'Veuillez définir un code vous permettant de sécuriser votre compte';
  static const String confirmPasscodeInfo = 'Veuillez confirmer le code';
  static const String confirmPasscodeMismatch = 'Les passcodes ne correspondent pas, veuillez réessayer';

  static const String about = 'A propos';
  static const String contact = 'Contact';
  static const String noMailAppFound = 'Aucune application de messagerie n\'a pu être ouverte';
  static const String logout = 'Se déconnecter';
  static const String galleries = 'Galeries';

  static const String emailTitle = 'Adresse e-mail';
  static const String forgotPassword = 'Mot de passe oublié?';
  static const String alreadyHaveAccount = 'J\'ai déjà un compte';
  static const String loggingIn = 'Connexion en cours';
  static const String understood = 'J\'ai compris';
  static const String accountWaitingAdmin =
      'Votre compte doit maintenant être validé par un administrateur avant que vous puissiez vous connecter. Vous serez averti par e-mail losrque votre compte sera actif';
  static const String forgotPasswordInfo =
      'Veuillez indiquer votre adresse e-mail dans le champ ci-dessous puis cliquez sur "Envoyer", la procédure de réinitialisation de mot de passe vous sera envoyée';

  static const String tabHome = 'Accueil';
  static const String tabCalendar = 'Calendrier';
  static const String tabTeam = 'Équipe';
  static const String tabTracks = 'Circuits';
  static const String tabGallery = 'Galerie';

  static const String loginEmailHint = 'Adresse e-mail';
  static const String loginOtpHint = 'Code';
  static const String loginOtpMandatory = 'Veuillez saisir le code à 6 chiffres reçu par e-mail';
  static const String loginPasswordHint = 'Mot de passe';
  static const String loginFailed =
      'L\'dentification a échouée, vérifiez vos informations et assurez-vous que votre compte soit actif';
  static const String loginNoAccountFound = "Aucun compte trouvé avec l'adresse e-mail spécifiée";
  static const String loginAccountEmailAlreadyExist = "Un compte existe déjà avec cette adresse e-mail";
  static const String loginEmailMissing = "L'adresse e-mail doit être spécifiée";

  static const String checkAccountUnexpectedResponse =
      "Une erreur inattendue est survenue lors de la vérification de votre compte. Si le problème persite, contactez un administrateur";
  static const String checkAccountError =
      "Une erreur inattendue est survenue lors de la vérification de votre compte. Si le problème persite, contactez un administrateur";

  static const String preRegisterConfirmationEmailNotSent =
      "Le code de confirmation n\'a pas pu être envoyé à l'adresse {0}. Veuillez vérifier que l\'adresse e-mail est correcte puis renvoyez le code";
  static const String preRegisterUnexpectedResponse =
      "Une erreur inattendue est survenue lors de la création de votre compte. Si le problème persite, contactez un administrateur";
  static const String preRegisterMissingData =
      "Des données sont manquantes, vérifiez que vous avez bien rempli tous les champs obligatoires. Si le problème persite, contactez un administrateur";
  static const String preRegisterError =
      "Une erreur inattendue est survenue lors de la création de votre compte. Si le problème persite, contactez un administrateur";

  static const String resendOtpMissingData =
      "Des données sont manquantes, vérifiez que vous avez bien rempli tous les champs obligatoires. Si le problème persite, contactez un administrateur";
  static const String resendOtpNoAccountFound = "Aucun compte trouvé avec l'adresse e-mail spécifiée";
  static const String resendOtpEmailNotSent =
      "Le code de confirmation n\'a pas pu être envoyé à l'adresse {0}. Veuillez vérifier que l\'adresse e-mail est correcte puis renvoyez le code";
  static const String resendOtpUnexpectedResponse =
      "Une erreur s'est produite lors de l'envoi de votre code, si le problème persite, contactez un administrateur";
  static const String resendOtpError =
      "Une erreur inattendue est survenue lors du renvoi du code. Si le problème persite, contactez un administrateur";

  static const String confirmEmailMissingData =
      "Des données sont manquantes, vérifiez que vous avez bien rempli tous les champs obligatoires. Si le problème persite, contactez un administrateur";
  static const String confirmEmailNoAccountFound = "Aucun compte trouvé avec l'adresse e-mail spécifiée";
  static const String confirmEmailOtpExpired = "Le code indiqué a expiré";
  static const String confirmEmailWrongOtp = "Le code indiqué n'est pas valide";
  static const String confirmEmailTooManyAttempts = "Trop de codes erronés, veuillez demander un nouveau code";
  static const String confirmEmailUnexpectedResponse =
      "Une erreur inattendue est survenue lors de la confirmation de votre adresse e-mail. Si le problème persite, contactez un administrateur";
  static const String confirmEmailError =
      "Une erreur inattendue est survenue lors de la confirmation de votre adresse e-mail. Si le problème persite, contactez un administrateur";

  static const String completeRegistrationMissingData =
      "Des données sont manquantes, vérifiez que vous avez bien rempli tous les champs obligatoires. Si le problème persite, contactez un administrateur";
  static const String completeRegistrationNoAccountFound = "Aucun compte trouvé avec l'adresse e-mail spécifiée";
  static const String completeRegistrationOtpExpired =
      "Le code reçu par e-mail a expiré, veuillez en demander un nouveau pour finaliser votre inscription";
  static const String completeRegistrationAlreadyDone =
      "Votre inscription est déjà finalisée, vous pouvez vous connecter avec votre code d'accès";
  static const String completeRegistrationUnexpectedResponse =
      "Une erreur inattendue est survenue lors de la finalisation de votre inscription. Si le problème persite, contactez un administrateur";
  static const String completeRegistrationError =
      "Une erreur inattendue est survenue lors de la finalisation de votre inscription. Si le problème persite, contactez un administrateur";

  static const String loginMemberUnexpectedResponse =
      "Une erreur inattendue est survenue lors de la connexion à votre compte. Si le problème persite, contactez un administrateur";
  static const String loginMemberError =
      "Une erreur inattendue est survenue lors de la connexion à votre compte. Si le problème persite, contactez un administrateur";

  static const String codeHint = 'Code';
  static const String codeMandatory = 'Le code est obligatoire';

  static const String registrationFirstNameHint = 'Votre prénom';
  static const String registrationLastNameHint = 'Votre nom';
  static const String registrationEmailHint = 'Votre adresse e-mail';
  static const String registrationPasswordHint = 'Choisissez un mot de passe';
  static const String registrationPasswordConfirmHint = 'Confirmez votre mot de passe';

  static const String profileEdit = 'Modification de profil';

  static const String newsCreate = 'Ajouter une actualité';
  static const String newsCreated = 'L\'actualité à été créée avec succès !';
  static const String newsCreationFailed = 'Echec lors de la création de l\'actualité';
  static const String newsEdit = 'Modifier une actualité';
  static const String newsUpdated = 'L\'actualité à été mise à jour avec succès !';
  static const String newsUpdateFailed = 'Echec lors de la mise à jour de l\'actualité';
  static const String newsDeleted = 'L\'actualité à été supprimé avec succès !';
  static const String newsDeletionFailed = 'Echec lors de la suppression de l\'actualité';
  static const String newsDeletionAreYouSure = 'Etes-vous sûr de vouloir supprimer cette actualité ?';
  static const String newsLikersTitle = 'Ils ont aimé';
  static const String newsNoLikers = 'Personne n\'a encore aimé cette actualité';
  static const String newsLikesCount = '{0} j\'aime';
  static const String newsTitle = 'Titre';
  static const String newsTitleHint = 'Saisissez le titre de l\'actualité';
  static const String newsTitleMandatory = 'Le titre est obligatoire';
  static const String newsCatchLine = 'Accroche';
  static const String newsCatchLineHint = 'Saisissez une phrase d\'accroche';
  static const String newsContent = 'Contenu';
  static const String newsContentHint = 'Saisissez le contenu de l\'actualité';
  static const String newsContentMandatory = 'Le contenu est obligatoire';
  static const String newsDate = 'Date';
  static const String newsDateHint = 'JJ/MM/AAAA';
  static const String newsDateMandatory = 'La date est obligatoire';
  static const String newsDateMustBeFuture = 'La date indiquée doit être supérieure à la date courante';
  static const String newsLikeFailed = 'Erreur, impossible d\'aimer cette actualité';
  static const String newsEmpty = 'Aucune actualité à afficher';

  static const String member = 'Membre';
  static const String memberScreenTitle = 'Équipe';
  static const String memberCreate = 'Ajouter un membre';
  static const String memberCreated = 'Le membre à été créée avec succès !';
  static const String memberCreationFailed = 'Echec lors de la création du membre';
  static const String memberUpdated = 'Le membre à été mise à jour avec succès !';
  static const String memberUpdateFailed = 'Echec lors de la mise à jour du membre';
  static const String memberDeleted = 'Le membre à été supprimé avec succès !';
  static const String memberDeletionFailed = 'Echec lors de la suppression du membre';
  static const String memberDeletionAreYouSure = 'Etes-vous sûr de vouloir supprimer ce membre ?';
  static const String memberFirstName = 'Prénom';
  static const String memberFirstNameHint = 'Prénom';
  static const String memberFirstNameMandatory = 'Le prénom est obligatoire';
  static const String memberLastName = 'Nom';
  static const String memberLastNameHint = 'Nom';
  static const String memberLastNameMandatory = 'Le nom est obligatoire';
  static const String memberEmail = 'E-mail';
  static const String memberEmailHint = 'Adresse e-mail du membre';
  static const String memberEmailMandatory = 'L\'adresse e-mail est obligatoire';
  static const String memberEmailNotValid = 'L\'adresse e-mail indiquée n\'est pas valide';
  static const String memberPhone = 'Téléphone';
  static const String memberPhoneHint = 'Numéro de téléphone';
  static const String memberPhoneMandatory = 'Le numéro de téléphone est obligatoire';
  static const String memberPhoneNotValid = 'Le numéro de téléphone indiqué n\'est pas valide';
  static const String memberRiderNumber = 'Numéro de pilote';
  static const String memberRiderNumberHint = 'Numéro de pilote (ex: 46)';
  static const String memberBike = 'Moto';
  static const String memberBikeHint = 'Moto du membre';
  static const String memberBikeMandatory = 'La moto est obligatoire';
  static const String memberRegistrationDate = 'Date d\'inscription';
  static const String memberRegistrationDateHint = 'Date d\'inscription du membre';
  static const String memberRegistrationDateMandatory = 'La date d\'inscription est obligatoire';
  static const String memberRegistrationDateNotValid = 'La date indiquée n\'est pas valide';
  static const String memberRole = 'Rôle';
  static const String memberRoleUser = 'Utilisateur';
  static const String memberRoleGuest = 'Membre invité';
  static const String memberRoleMember = 'Membre';
  static const String memberRoleAdmin = 'Administrateur';
  static const String memberRoleDemo = 'Démo';
  static const String memberPasswordMandatory = 'Le mot de passe est obligatoire';
  static const String memberLoginFailed =
      'Connexion impossible, vérifiez vos informations et assurez-vous que votre compte est actif';
  static const String membersSearchHint = 'Nom / Prénom';
  static const String membersNotFound = 'Aucun membre trouvé';
  static const String membersFilterTitle = 'Filtrer les membres';
  static const String membersFilterTooltip = 'Filtrer par rôle';
  static const String membersFilterRoleSection = 'Rôle';
  static const String membersFilterReset = 'Réinitialiser';
  static const String membersFilterNoMatch = 'Aucun membre ne correspond au filtre';
  static const String memberNoEvent = 'Ce membre n\'a aucun roulage';
  static const String memberNoChrono = 'Ce membre n\'a aucun chrono';

  static const String myBikes = 'Mes motos';
  static const String bikeCreate = 'Ajouter une moto';
  static const String bikeEdit = 'Modifier une moto';
  static const String bikeAdded = 'La moto a été ajoutée avec succès !';
  static const String bikeUpdated = 'La moto a été mise à jour avec succès !';
  static const String bikeDeleted = 'La moto a été supprimée avec succès !';
  static const String bikeManufacturer = 'Constructeur';
  static const String bikeModel = 'Modèle';
  static const String bikeEngineSize = 'Cylindrée';
  static const String bikeYear = 'Année';
  static const String bikeManufacturerMandatory = 'Le constructeur est obligatoire';
  static const String bikeModelMandatory = 'Le modèle est obligatoire';
  static const String bikeEngineSizeMandatory = 'La cylindrée est obligatoire';
  static const String bikeYearMandatory = 'L\'année est obligatoire';
  static const String noBike = 'Aucune moto enregistrée';
  static const String bikeDetailTitle = 'Détail de la moto';
  static const String bikeTabInfo = 'Infos';
  static const String bikeStatusLabel = 'Statut';
  static const String bikeCurrentLabel = 'Moto courante';
  static const String bikeMileage = 'Kilométrage';
  static const String bikeMileageEstimated = 'Kilométrage (dernier relevé + roulages)';
  static const String bikeOwner = 'Propriétaire';
  static const String bikeSheetPdfExport = 'Exporter la fiche moto en PDF';
  static const String bikeSheetPdfFailed = 'La fiche n\'a pas pu être générée';
  static const String bikeSheetPdfTitle = 'Fiche moto';
  static const String bikeSheetPdfFooter = 'Fiche moto {0} · générée par l\'application CCTeam le {1}';
  static const String bikeChronosTitle = 'Chronos avec cette moto';
  static const String bikeDeletionAreYouSure = 'Etes-vous sûr de vouloir supprimer cette moto ?';

  // Bike maintenance
  static const String maintenanceTitle = 'Entretien';
  static const String maintenanceHistoryTitle = 'Historique d\'entretien';
  static const String maintenanceCreate = 'Saisir un entretien';
  static const String maintenanceEdit = 'Modifier l\'entretien';
  static const String maintenanceAdded = 'L\'entretien a été enregistré !';
  static const String maintenanceUpdated = 'L\'entretien a été mis à jour !';
  static const String maintenanceDeleted = 'L\'entretien a été supprimé !';
  static const String maintenanceDeletionAreYouSure = 'Etes-vous sûr de vouloir supprimer cet entretien ?';
  static const String maintenancePlan = 'Plan d\'entretien';
  static const String maintenancePlanNone = 'Aucun plan d\'entretien défini';
  static const String maintenancePlanDefine = 'Définir un plan';
  static const String maintenancePlanEdit = 'Modifier le plan';
  static const String maintenancePlanHelp =
      'L\'entretien est dû au premier des deux termes atteint, compté depuis le dernier entretien. '
      'Laissez un champ vide pour ne pas l\'utiliser.';
  static const String maintenancePlanEvery = 'Tous les';
  static const String maintenancePlanMandatory = 'Indiquez au moins un kilométrage ou une durée';
  static const String maintenancePlanSaved = 'Le plan d\'entretien a été enregistré !';
  static const String maintenancePlanDeleted = 'Le plan d\'entretien a été supprimé !';
  static const String maintenancePlanDeleteAreYouSure =
      'Supprimer le plan d\'entretien ? Les entretiens déjà saisis sont conservés.';
  static const String maintenanceEvery = 'Tous les {0}';
  static const String maintenanceOr = ' ou ';
  static const String maintenanceAnd = ' et ';
  static const String maintenanceNextDue = 'Prochain entretien';
  static const String maintenanceDueIn = 'Dans {0}';
  static const String maintenanceOverdueBy = 'Dépassé de {0}';
  static const String maintenanceDueNoMaintenance = 'Saisissez une première révision pour calculer la prochaine échéance';
  static const String maintenanceDueNoOdometer =
      'Renseignez le kilométrage de l\'entretien et du compteur pour calculer l\'échéance';
  static const String maintenanceLast = 'Dernier entretien';
  static const String maintenanceNone = 'Aucun entretien saisi';
  static const String maintenanceSeeHistory = 'Historique';
  static const String maintenanceDate = 'Date de l\'entretien';
  static const String maintenanceDateMandatory = 'La date est obligatoire';
  static const String maintenanceOdometer = 'Kilométrage au compteur';
  static const String maintenanceOdometerHelper = 'Recommandé, sert au calcul des échéances';
  static const String maintenanceOperations = 'Opérations effectuées';
  static const String maintenanceOperationAdd = 'Ajouter une opération';
  static const String maintenanceOperationLabel = 'Précision (optionnel)';
  static const String maintenanceOperationLabelOther = 'Description';
  static const String maintenanceOperationLabelMandatory = 'La description est obligatoire';
  static const String maintenanceOperationPrice = 'Prix (optionnel)';
  static const String maintenanceOperationRemove = 'Retirer l\'opération';
  static const String maintenanceOperationsMandatory = 'Ajoutez au moins une opération';
  static const String maintenanceComment = 'Commentaires';
  static const String maintenanceResetsPlan = 'Révision';
  static const String maintenanceResetsPlanHelp =
      'Indique que cet entretien est une révision, le décompte du plan d\'entretien repartira de zéro';
  static const String maintenanceServiceBadge = 'Révision';
  static const String maintenanceTotal = 'Total';
  static const String maintenanceHeaderCountOne = '1 entretien depuis le {0}';
  static const String maintenanceHeaderCountMany = '{0} entretiens depuis le {1}';
  static const String maintenanceSummaryTotal = 'Coût total';
  static const String maintenanceSummaryPerYear = 'Coût moyen par an';
  static const String maintenanceGapNoKm = 'km inconnus';
  static const String maintenanceSinceLast = 'Depuis : ';
  static const String maintenancePdfExport = 'Exporter en PDF';
  static const String maintenancePdfFailed = 'Le PDF n\'a pas pu être généré';
  static const String maintenancePdfTitle = 'Carnet d\'entretien';
  static const String maintenancePdfOwner = 'Propriétaire';
  static const String maintenancePdfOdometer = 'Compteur (dernier relevé)';
  static const String maintenancePdfCountOne = '1 entretien';
  static const String maintenancePdfCountMany = '{0} entretiens';
  static const String maintenancePdfServicesNone = 'dont aucune révision';
  static const String maintenancePdfServicesOne = 'dont 1 révision';
  static const String maintenancePdfServicesMany = 'dont {0} révisions';
  static const String maintenancePdfOn = 'le {0}';
  static const String maintenancePdfPeriod = 'du {0} au {1}';
  static const String maintenancePdfColumnDate = 'Date';
  static const String maintenancePdfColumnKm = 'Kilométrage';
  static const String maintenancePdfColumnType = 'Type';
  static const String maintenancePdfOther = 'Entretien';
  static const String maintenancePdfFooter = 'Carnet d\'entretien {0} · généré par l\'application CCTeam le {1}';
  static const String priceInvalid = 'Prix invalide';
  static const String odometer = 'Compteur';
  static const String odometerUpdate = 'Mettre à jour le compteur';
  static const String odometerKm = 'Kilométrage actuel';
  static const String odometerUpdated = 'Le compteur a été mis à jour !';
  static const String odometerUnknown = 'Non renseigné';
  static const String odometerReadOn = '{0} (relevé le {1})';
  static const String odometerMandatory = 'Le kilométrage est obligatoire';
  static const String odometerInvalid = 'Kilométrage invalide';
  static const String durationDay = '{0} jour';
  static const String durationDays = '{0} jours';
  static const String durationMonths = '{0} mois';
  static const String durationYear = '{0} an';
  static const String durationYears = '{0} ans';
  static const String maintenanceOpEngineOil = 'Huile moteur';
  static const String maintenanceOpOilFilter = 'Filtre à huile';
  static const String maintenanceOpAirFilter = 'Filtre à air';
  static const String maintenanceOpSparkPlugs = 'Bougies';
  static const String maintenanceOpCoolant = 'Liquide de refroidissement';
  static const String maintenanceOpBrakePadsFront = 'Plaquettes de frein avant';
  static const String maintenanceOpBrakePadsRear = 'Plaquettes de frein arrière';
  static const String maintenanceOpBrakeDiscs = 'Disques de frein';
  static const String maintenanceOpBrakeFluid = 'Liquide de frein';
  static const String maintenanceOpTireFront = 'Pneu avant';
  static const String maintenanceOpTireRear = 'Pneu arrière';
  static const String maintenanceOpChainKit = 'Kit chaîne';
  static const String maintenanceOpForkService = 'Révision de fourche';
  static const String maintenanceOpShockService = 'Révision d\'amortisseur';
  static const String maintenanceOpValveClearance = 'Jeu aux soupapes';
  static const String maintenanceOpBattery = 'Batterie';
  static const String maintenanceOpGeneralInspection = 'Révision générale';
  static const String maintenanceOpOther = 'Autre';

  // Bike equipment
  static const String equipmentTitle = 'Équipements';
  static const String equipmentNone = 'Aucun équipement saisi';
  static const String equipmentNoneHelp = 'Échappement, leviers, protections, crash pads…';
  static const String equipmentCreate = 'Ajouter un équipement';
  static const String equipmentEdit = 'Modifier l\'équipement';
  static const String equipmentAdded = 'L\'équipement a été ajouté !';
  static const String equipmentUpdated = 'L\'équipement a été mis à jour !';
  static const String equipmentDeleted = 'L\'équipement a été supprimé !';
  static const String equipmentDeletionAreYouSure = 'Etes-vous sûr de vouloir supprimer cet équipement ?';
  static const String equipmentDesignation = 'Désignation';
  static const String equipmentDesignationHint = 'Ex. échappement Akrapovič, levier court…';
  static const String equipmentDesignationMandatory = 'La désignation est obligatoire';
  static const String equipmentReference = 'Référence (optionnel)';
  static const String equipmentReferenceHint = 'Ex. numéro de pièce du fabricant';
  static const String equipmentReferenceShort = 'Réf. {0}';
  static const String equipmentPrice = 'Prix (optionnel)';
  static const String equipmentCurrency = 'Devise';
  static const String equipmentComment = 'Détail (optionnel)';
  static const String equipmentCommentHint = 'Lieu d\'achat, date de montage…';
  static const String equipmentPurchaseDate = 'Date d\'achat (optionnel)';
  static const String equipmentPurchaseDateClear = 'Effacer la date';
  static const String equipmentPurchasedOn = 'Acheté le {0}';
  static const String equipmentCountOne = '1 équipement';
  static const String equipmentCountMany = '{0} équipements';
  static const String equipmentTotalOf = 'Total : {0}';
  static const String equipmentNoPrice = 'Aucun prix renseigné';

  static const String tracksSearchHint = 'Nom du circuit';
  static const String tracksNotFound = 'Aucun circuit trouvé';
  static const String trackNoEvent = 'Ce circuit n\'a aucun roulage prévu';
  static const String trackNoChrono = 'Ce circuit n\'a aucun chrono';

  static const String avatarUploadFailed = 'Échec, la taille du fichier ne doit pas dépasser 500Ko';
  static const String avatarDeleteFailed = 'Échec de la suppression de l\'avatar';
  static const String avatarResetAreYouSure =
      'Cette action va supprimer votre photo de profil et remettre celle par défaut, êtes-vous sûr de vouloir continuer ?';

  static const String eventScreenTitle = 'Calendrier';

  // Circuit (venue) create / edit
  static const String circuitEdit = 'Modifier le circuit';
  static const String circuitCreate = 'Ajouter un circuit';
  static const String circuitCreated = 'Le circuit a été créé avec succès !';
  static const String circuitCreationFailed = 'Échec lors de la création du circuit';
  static const String circuitUpdated = 'Le circuit a été mis à jour avec succès !';
  static const String circuitUpdateFailed = 'Échec lors de la mise à jour du circuit';
  static const String circuitDeleted = 'Le circuit a été supprimé avec succès !';
  static const String circuitDeletionFailed = 'Échec lors de la suppression du circuit';
  static const String circuitDeletionAreYouSure = 'Êtes-vous sûr de vouloir supprimer ce circuit ?';
  static const String circuitDeletionHasVersions = 'Supprimez d\'abord toutes les versions de ce circuit.';
  static const String circuitVersionsSectionTitle = 'Versions';
  static const String circuitNoVersion = 'Ce circuit n\'a aucune version';
  static const String circuitAddVersion = 'Ajouter une version';
  static const String circuitSingleVersion = 'Version unique';
  static const String circuitManage = 'Gérer le circuit';

  // Version (track) create / edit
  static const String trackEdit = 'Modifier la version';
  static const String trackCreate = 'Ajouter une version';
  static const String trackCreated = 'La version a été créée avec succès !';
  static const String trackCreationFailed = 'Échec lors de la création de la version';
  static const String trackUpdated = 'La version a été mise à jour avec succès !';
  static const String trackUpdateFailed = 'Échec lors de la mise à jour de la version';
  static const String trackDeleted = 'La version a été supprimée avec succès !';
  static const String trackDeletionFailed = 'Échec lors de la suppression de la version';
  static const String trackDeletionAreYouSure = 'Êtes-vous sûr de vouloir supprimer cette version ?';
  static const String trackCircuitLabel = 'Circuit';
  static const String trackCircuitMandatory = 'Le circuit est obligatoire';
  static const String trackVariantName = 'Version';
  static const String trackVariantNameHint = 'ex. 5,8 km GP (laisser vide si une seule version)';
  static const String trackIconKey = 'Icône du tracé';
  static const String trackIconKeyHint = 'Clé de l\'icône (optionnel)';
  static const String trackName = 'Nom';
  static const String trackNameHint = 'Nom du circuit';
  static const String trackNameMandatory = 'Le nom est obligatoire';
  static const String trackCountry = 'Pays';
  static const String trackCountryMandatory = 'Le pays est obligatoire';
  static const String trackDistance = 'Longueur';
  static const String trackDistanceHint = 'Longueur en mètres';
  static const String trackDistanceMandatory = 'La longueur est obligatoire';
  static const String trackLapRecord = 'Record du tour';
  static const String trackLapRecordHint = 'MM\'SS"mmm';
  static const String trackLapRecordInvalid = 'Format invalide (attendu MM\'SS"mmm)';
  static const String trackLapRecordInfo = 'Détail du record';
  static const String trackLapRecordInfoHint = 'Pilote, moto, année…';
  static const String trackWebsite = 'Site web';
  static const String trackWebsiteHint = 'https://…';
  static const String trackLatitude = 'Latitude';
  static const String trackLatitudeMandatory = 'La latitude est obligatoire';
  static const String trackLatitudeInvalid = 'Latitude invalide';
  static const String trackLongitude = 'Longitude';
  static const String trackLongitudeMandatory = 'La longitude est obligatoire';
  static const String trackLongitudeInvalid = 'Longitude invalide';
  static const String trackAssetsReminder =
      'N\'oubliez pas d\'ajouter dans l\'application une icône et une photo de couverture pour ce circuit, sinon les visuels par défaut seront utilisés.';

  static const String eventCreate = 'Ajouter un événement';
  static const String eventEdit = 'Modifier un événement';
  static const String eventCreated = 'L\'événement à été créée avec succès !';
  static const String eventCreationFailed = 'Échec lors de la création de l\'événement';
  static const String eventUpdated = 'L\'événement à été mise à jour avec succès !';
  static const String eventUpdateFailed = 'Échec lors de la mise à jour de l\'événement';
  static const String eventDeleted = 'L\'événement à été supprimé avec succès !';
  static const String eventDeletionFailed = 'Échec lors de la suppression de l\'événement';
  static const String eventDeletionAreYouSure = 'Êtes-vous sûr de vouloir supprimer cet événement ?';
  static const String eventTitle = 'Titre';
  static const String eventTitleHint = 'Titre de l\'événement';
  static const String eventTitleMandatory = 'Le titre est obligatoire';
  static const String eventDescription = 'Description';
  static const String eventDescriptionHint = 'Description de l\'événement';
  static const String eventDescriptionMandatory = 'La description est obligatoire';
  static const String eventPrice = 'Prix (EUR)';
  static const String eventPriceHint = 'Prix de l\'événement';
  static const String eventPriceMandatory = 'Le prix est obligatoire';
  static const String eventPriceNotValid = 'Le prix indiqué n\'est pas valide';
  static const String eventTrackId = 'Circuit';
  static const String eventTrackIdHint = 'Circuit';
  static const String eventTrackIdMandatory = 'Le circuit est obligatoire';
  static const String eventTrackIdNotValid = 'Le circuit indiqué n\'est pas valide';
  static const String eventOrganizer = 'Organisateur';
  static const String eventOrganizerHint = 'Organisateur de l\'événement';
  static const String eventOrganizerMandatory = 'L\'organisateur est obligatoire';
  static const String eventOrganizerAddOption = 'Ajouter un organisateur…';
  static const String eventOrganizerAddTitle = 'Nouvel organisateur';
  static const String eventOrganizerAddHint = 'Nom de l\'organisateur';
  static const String eventOrganizerAddConfirm = 'Ajouter';
  static const String eventStartDate = 'Date de début';
  static const String eventEndDate = 'Date de fin';
  static const String eventStartDateHint = 'Date de début de l\'événement';
  static const String eventEndDateHint = 'Date de fin de l\'événement';
  static const String eventStartDateMandatory = 'La date de début est obligatoire';
  static const String eventEndDateMandatory = 'La date de fin est obligatoire';
  static const String eventDateNotValid = 'La date indiquée n\'est pas valide';
  static const String eventDetailScreenTitle = 'Roulage';
  static const String eventAddToCalendar = 'Ajouter au calendrier';
  static const String eventAddToCalendarFailed = 'Impossible d\'ouvrir le calendrier';
  static const String eventsNotFound = 'Aucun événement trouvé';
  static const String eventsNotFoundForYear = 'Aucun événement trouvé pour cette année';
  static const String eventsNotFoundForDate = 'Aucun événement trouvé pour cette date';
  static const String eventRegistered = 'Votre participation à été enregistrée !';
  static const String eventUnregistered = 'Votre participation à été annulée !';
  static const String eventBikeUpdated = 'Moto mise à jour pour ce roulage';
  static const String eventBikeLabel = 'Moto';
  static const String eventBikePickerTitle = 'Choisir la moto';
  static const String eventBikeNone = 'Aucune moto sélectionnée';
  static const String filterByBikeAll = 'Toutes';
  static const String filterByBikeUnset = 'Non définie';
  static const String filterByBikeNoMatch = 'Aucun roulage avec cette moto';
  static const String filterByBikePickerTitle = 'Filtrer par moto';
  static const String filterByBikeTooltip = 'Filtrer par moto';
  static const String filterByBikeClear = 'Effacer le filtre';
  static const String eventBikeNoneOption = 'Aucune (effacer)';
  static const String eventCommentLabel = 'Commentaire';
  static const String eventCommentNone = 'Aucun commentaire';
  static const String eventCommentEditorTitle = 'Commentaire sur votre participation';
  static const String eventCommentHint = 'Conditions, réglages, ressenti...';
  static const String eventCommentUpdated = 'Commentaire mis à jour';
  static const String eventSessionsUpdated = 'Sessions mises à jour';
  static const String eventSessionsUpdateFailed = 'Les sessions n\'ont pas pu être enregistrées';
  static const String eventSessionsLabel = 'Sessions';
  static const String eventSessionsPickerTitle = 'Sessions effectuées';
  static const String eventSessionsPickerHint =
      'Décochez les sessions que vous n\'avez pas faites. Par défaut, toutes sont comptées.';
  static const String eventSessionsSessionLabel = 'Session {0} — {1} min';
  static const String eventSessionsScheduleLabel = 'Sessions du roulage';
  static const String eventSessionsAddGroup = 'Ajouter des sessions';
  static const String eventSessionsRemoveGroup = 'Retirer';
  static const String eventSessionsTotal = '{0} sessions · {1} min';
  static const String eventBikeNoBikes = 'Vous n\'avez pas encore enregistré de moto.';
  static const String bikeDeleteWarning =
      'Cette moto sera également retirée de tous les roulages où vous l\'aviez sélectionnée. Vos inscriptions restent en place, seule l\'info "avec quelle moto" sera effacée.';
  static const String eventParticipated = 'Je participe';
  static const String eventUnregister = 'Se désister';
  static const String joinEvent = 'S\'inscrire à un roulage';
  static const String noEventToJoin = 'Aucun roulage disponible';
  static const String joinEventConfirmation = 'Voulez-vous vraiment vous inscrire à ce roulage ?';
  static const String pullToRefresh = 'Tirez vers le bas pour rafraîchir';

  static const String recordCreate = 'Ajouter un chrono';
  static const String recordEdit = 'Modifier un chrono';
  static const String recordFormHelp =
      'Merci de ne saisir que vos chronos officiels, dont vous êtes certain (vidéo ou chronomètre à l\'appui).';
  static const String recordDetailTitle = 'Détail du chrono';
  static const String recordPilot = 'Pilote';
  static const String recordNoComments = 'Aucun commentaire';
  static const String recordComments = 'Commentaires';
  static const String recordConditionDry = 'Sec';
  static const String recordConditionDrying = 'Séchant';
  static const String recordConditionWet = 'Mouillé';
  static const String recordRankingTitle = 'Classement';
  static const String recordGapFromFirstMember = 'Écart au meilleur des membres';
  static const String recordGapFromTrackRecord = 'Écart au record du circuit';
  static const String recordCreated = 'Le chrono à été ajouté avec succès !';
  static const String recordCreationFailed = 'Échec lors de l\'ajout du chrono';
  static const String recordUpdated = 'Le chrono à été mis à jour avec succès !';
  static const String recordUpdateFailed = 'Échec lors de la mise à jour du chrono';
  static const String recordDeleted = 'Le chrono à été supprimé avec succès !';
  static const String recordDeletionFailed = 'Échec lors de la suppression du chrono';
  static const String recordDeletionAreYouSure = 'Êtes-vous sûr de vouloir supprimer ce chrono ?';
  static const String recordDate = 'Date';
  static const String recordDateHint = 'Date du chrono';
  static const String recordDateMandatory = 'La date du chrono est obligatoire';
  static const String recordDateNotValid = 'La date du chrono n\'est pas valide';
  static const String recordLapTime = 'Chrono';
  static const String recordLapTimeHint = 'MM\'SS"mmm';
  static const String recordLapTimeMandatory = 'Le chrono est obligatoire';
  static const String recordLapTimeNotValid = 'Le chrono n\'est pas valide';
  static const String recordConditionLabel = 'Conditions';
  static const String recordConditionHint = 'Conditions de la piste';
  static const String recordConditionMandatory = 'La condition de la piste doit être indiquée';
  static const String recordBikeLabel = 'Moto';
  static const String recordBikeHint = 'Moto utilisée';
  static const String recordCommentsLabel = 'Détails';
  static const String recordCommentsHint = 'Conditions particulières, pneus utilisés, etc.';
  static const String recordBikeMandatory = 'La moto doit être indiquée';
  static const String recordIsPublicLabel = 'Chrono public';
  static const String recordIsPublicHelp =
      'Si privé, personne d\'autre ne pourra voir ce chrono. Si public, il sera affiché sur la page du circuit et sur la page du membre.';
  static const String recordVisibilityLabel = 'Visibilité';
  static const String recordVisibilityPrivate = 'Chrono privé';
  static const String recordVisibilityPrivateInfo = 'Visible uniquement par vous, dans « Mes chronos »';

  // "Mes chronos" filter (by track / bike / weather)
  static const String chronoFilterTooltip = 'Filtrer les chronos';
  static const String chronoFilterTitle = 'Filtrer les chronos';
  static const String chronoFilterTrackSection = 'Circuit';
  static const String chronoFilterBikeSection = 'Moto';
  static const String chronoFilterWeatherSection = 'Météo';
  static const String chronoFilterVisibilitySection = 'Visibilité';
  static const String chronoFilterVisibilityPublic = 'Public';
  static const String chronoFilterVisibilityPrivate = 'Privé';
  static const String chronoFilterAll = 'Tous';
  static const String chronoFilterReset = 'Réinitialiser';
  static const String chronoFilterNoMatch = 'Aucun chrono ne correspond au filtre sélectionné';
  static const String chronoFilterClear = 'Effacer les filtres';

  // Membership fees
  static const String membershipFeeCreate = 'Ajouter une cotisation';
  static const String membershipFeeEdit = 'Modifier la cotisation';
  static const String membershipFeeSaved = 'Cotisation enregistrée avec succès';
  static const String membershipFeeSaveFailed = 'Erreur lors de l\'enregistrement de la cotisation';
  static const String membershipFeeDeleted = 'Cotisation supprimée avec succès';
  static const String membershipFeeDeleteFailed = 'Erreur lors de la suppression de la cotisation';
  static const String membershipFeeDeletionAreYouSure = 'Êtes-vous sûr de vouloir supprimer cette cotisation ?';
  static const String membershipFeeYear = 'Année';
  static const String membershipFeeYearMandatory = 'Veuillez entrer une année';
  static const String membershipFeeYearNotValid = 'Veuillez entrer une année valide';
  static const String membershipFeeAmount = 'Montant (EUR)';
  static const String membershipFeeAmountMandatory = 'Veuillez entrer un montant';
  static const String membershipFeeAmountNotValid = 'Veuillez entrer un montant valide';
  static const String membershipFeePaid = 'Payée ?';
  static const String membershipFeePaidLabel = 'Payée';
  static const String membershipFeeUnpaidLabel = 'Non payée';

  static const String photoScreenTitle = 'Galerie';
  static const String photoCreate = 'Ajouter une photo';
  static const String photoCreated = 'La photo à été créée avec succès !';
  static const String photoCreationFailed = 'Échec lors de la création de la photo';
  static const String photoUpdated = 'La photo à été mise à jour avec succès !';
  static const String photoUpdateFailed = 'Échec lors de la mise à jour de la photo';
  static const String photoDeleted = 'La photo à été supprimé avec succès !';
  static const String photoDeletionFailed = 'Échec lors de la suppression de la photo';
  static const String photoDeletionAreYouSure = 'Êtes-vous sûr de vouloir supprimer cette photo ?';
  static const String photoTitle = 'Titre';
  static const String photoTitleHint = 'Titre de la photo';
  static const String photoTitleMandatory = 'Le titre est obligatoire';
  static const String photoDescription = 'Description';
  static const String photoDescriptionHint = 'Description de la photo';
  static const String photoDescriptionMandatory = 'La description est obligatoire';
  static const String photoLink = 'Lien';
  static const String photoLinkHint = 'Lien de la photo';
  static const String photoLinkMandatory = 'Le lien de la photo est obligatoire';
  static const String photosNotFound = 'Aucune photo trouvée';

  static const String participant = 'participant';
  static const String participants = 'Participants';
  static const String events = 'événements';
  static const String moto = 'Moto';
  static const String mobile = 'Mobile';
  static const String notProvided = 'Non indiqué';
  static const String email = 'E-mail';
  static const String personalInformation = 'Informations personnelles';
  static const String rides = 'Roulages';
  static const String chronos = 'Chronos';
  static const String statistics = 'Statistiques';
  static const String statsTrackEventsCount = 'Roulages effectués';
  static const String statsBikesCount = 'Motos';
  static const String statsKmEstimated = 'Km estimés';
  static const String statsRidingTimeEstimated = 'Temps de roulage estimé';
  static const String statsEventsKmSubtitle = 'soit ≈ {0} km';
  static const String statsFavoriteTrack = 'Circuit le plus roulé';
  static const String statsFavoriteTrackTimes = '{0} fois';
  static const String statsFavoriteBike = 'Moto la plus utilisée';
  static const String statsBikesOwnedSingular = '1 moto';
  static const String statsBikesOwnedPlural = '{0} motos';
  static const String statsFavoriteBikeSubtitle = '{0} · {1}';
  static const String statsFavoriteOrganizer = 'Organisateur favori';
  static const String statsTotalSpent = 'Total dépensé';
  static const String statsAmountEur = '{0} EUR';
  static const String statsNoData = '—';
  static const String showChart = 'Afficher le diagramme';
  static const String hideChart = 'Masquer le diagramme';
  static const String currentYear = 'Année courante';
  static const String byDate = 'Par date';

  // Calendar selector
  static const String today = 'Aujourd\'hui';
  static const String showAllForMonth = 'Voir tout le mois';
  static const String showAllForYear = 'Voir toute l\'année';
  static const String changePeriod = 'Changer de période';

  // Home stats panel
  static const String statsClub = 'Le club';
  static const String statsProfile = 'Moi';

  static const String changeHeaderPalette = 'Changer les couleurs du header';
  static const String headerPaletteTitle = 'Choisissez vos couleurs';
  static const String headerPaletteDefault = 'Couleurs par défaut';
  static const String memberHeaderPaletteLabel = 'Couleurs du header';
  static const String statsMembers = 'membres';
  static const String statsTracks = 'circuits';
  static const String statsMyEvents = 'roulages';
  static const String statsMyBikes = 'motos';
  static const String statsMembershipFee = 'cotisation';
  static const String statsMembershipPaid = 'Payée';
  static const String statsMembershipUnpaid = 'À payer';
  static const String statsMyKm = 'km estimés';
  static const String statsNextRide = 'Prochain roulage';
  static const String statsNextRideToday = 'C\'est aujourd\'hui !';
  static const String statsNextRideTomorrow = 'Demain';
  static const String statsNextRideInDays = 'Dans {0} jours';
  static const String statsNoUpcomingRide = 'Aucun roulage prévu — inscrivez-vous !';

  // Club page
  static const String clubTitle = 'Le club';
  static const String clubFoundedIn = 'Fondé en {0}';
  static const String clubOrgChart = 'Organigramme';
  static const String clubMembers = 'Les membres';
  static const String clubMembersCount = '{0} membres';
  static const String clubNoBoard = 'Aucun membre du bureau pour le moment.';
  static const String clubNoBoardAdminHint = 'Le rôle de chacun se choisit dans la modification du membre.';
  static const String clubTabHistory = 'Histoire';
  static const String clubNoDescription = 'Le club n\'a pas encore de description.';
  static const String clubAddDescription = 'Ajouter une description';
  static const String clubEdit = 'Modifier le club';
  static const String clubSaved = 'Le club a été mis à jour';
  static const String clubDescription = 'Description';
  static const String clubDescriptionHint = 'Histoire du club, son esprit, ses activités...';
  static const String clubDescriptionHelper = 'Mise en forme Markdown : ## Titre, **gras**, *italique*, - liste';
  static const String clubFoundedYear = 'Année de fondation';
  static const String clubFoundedYearHint = 'Par exemple 2014';
  static const String clubFoundedYearInvalid = 'L\'année doit être comprise entre {0} et {1}';
  static const String clubWebsite = 'Site web';
  static const String clubWebsiteHint = 'https://…';
  static const String clubWebsiteInvalid = 'L\'adresse du site web n\'est pas valide';
  static const String clubStatsMembers = 'Membres';
  static const String clubStatsMembersSubtitle = 'en {0}';
  static const String clubStatsEvents = 'Événements effectués';
  static const String clubStatsEventsSubtitle = 'depuis {0}';
  static const String clubStatsRidesSubtitle = 'soit ≈ {0} participants par événement';
  static const String clubStatsFavoriteCircuit = 'Circuit le plus visité';
  static const String clubStatsCircuitsVisited = '{0} circuits visités';
  static const String description = 'Description';
  static const String noParticipant = 'Aucun participant';
  static const String profilePhoto = 'Photo de profil';
  static const String selectPhoto = 'Sélectionnez une photo';
  static const String maxAvatarSize = 'Max. 500 Ko';
  static const String avatarFormats = 'Formats JPG, GIF, PNG';
  static const String gallery = 'Galerie';
  static const String camera = 'Appareil photo';
  static const String initProfilePhoto = 'Réinitialiser la photo de profil';
  static const String confirmSelection = 'Confirmer la sélection';
  static const String cancelSelection = 'Annuler la sélection';
  static const String removePhoto = 'Retirer la photo';
  static const String zoomAndCrop = 'Zoom et recadrage';
  static const String imageCropFailed = 'Le recadrage de l\'image a échoué : {0}';
  static const String profile = 'Profil';
  static const String myAccount = 'Mon compte';
  static const String myAccountTitle = 'Mon compte';
  static const String editMyProfile = 'Modifier mon profil';
  static const String changeMyPasscode = 'Changer mon passcode';
  static const String accountActions = 'Actions';

  // Trusted devices (device binding management)
  static const String trustedDevices = 'Appareils de confiance';
  static const String trustedDevicesHelp =
      'Ces appareils peuvent se connecter avec le passcode seul. Révoquez ceux que vous ne reconnaissez pas ou que vous n\'utilisez plus : ils devront alors être re-validés par e-mail à la prochaine connexion.';
  static const String trustedDevicesEmpty = 'Aucun appareil de confiance';
  static const String trustedDevicesLoadFailed = 'Impossible de charger les appareils de confiance';
  static const String trustedDeviceCurrent = 'Cet appareil';
  static const String trustedDeviceAddedOn = 'Ajouté le {0}';
  static const String trustedDeviceLastUsed = 'Dernière utilisation : {0}';
  static const String trustedDeviceRevoke = 'Révoquer';
  static const String trustedDeviceRevokeTitle = 'Révoquer l\'appareil';
  static const String trustedDeviceRevokeConfirm =
      'Révoquer cet appareil ? Il devra être re-validé par e-mail lors de sa prochaine connexion.';
  static const String trustedDeviceRevoked = 'Appareil révoqué';
  static const String trustedDeviceRevokeFailed = 'Échec de la révocation de l\'appareil';
  static const String membershipStatus = 'Statut de la cotisation';

  // Banner shown to ROLE_USER members (not yet promoted to ROLE_MEMBER) on the "My account" hub.
  static const String accountPendingTitle = 'Adhésion en attente de validation';
  static const String accountPendingMessage =
      'Votre compte a été créé avec succès. Pour accéder à toutes les fonctionnalités du club (inscription aux roulages, gestion de vos motos, chronos…), un administrateur doit valider votre adhésion.';
  static const String accountGuestTitle = 'Compte invité';
  static const String accountGuestMessage =
      'Vous avez un accès invité : vous pouvez consulter toute l\'activité du club, mais pas vous inscrire aux roulages ni enregistrer de motos ou de chronos. Vous pouvez modifier votre profil à tout moment.';
  static const String membershipPaidYear = 'Cotisation {0} payée';
  static const String membershipUnpaidYear = 'Cotisation {0} non payée';
  static const String membershipNoneYear = 'Aucune cotisation enregistrée pour {0}';
  static const String membershipAmountEur = '{0} EUR';

  // Change-passcode screen
  static const String changePasscodeTitle = 'Changer mon passcode';
  static const String changePasscodeStepCurrent = 'Saisissez votre passcode actuel';
  static const String changePasscodeStepNew = 'Choisissez votre nouveau passcode';
  static const String changePasscodeStepConfirm = 'Confirmez votre nouveau passcode';
  static const String changePasscodeSubmit = 'Valider';
  static const String changePasscodeSuccess = 'Passcode modifié avec succès';
  static const String changePasscodeErrorCurrentWrong = 'Le passcode actuel est incorrect';
  static const String changePasscodeErrorMismatch = 'La confirmation ne correspond pas au nouveau passcode';
  static const String changePasscodeErrorSame = 'Le nouveau passcode doit être différent du passcode actuel';
  static const String changePasscodeErrorNetwork = 'Une erreur est survenue, réessayez plus tard';

  static const String myTrackEvents = 'Mes roulages';
  static const String myChronos = 'Mes chronos';
  static const String upcomingEvents = 'Événements à venir';
  static const String pastEvents = 'Événements passés';
  static const String noUpcomingEvent = 'Aucun événement à venir';
  static const String noRegisteredEvent = 'Vous n\'êtes inscrit à aucun roulage';
  static const String tapPlusToJoinEvent = 'Touchez le bouton + pour vous inscrire à un roulage';

  // Help banners shown at the top of "My …" personal pages
  static const String myEventsHelp =
      'Retrouvez ici les roulages auxquels vous êtes inscrit. Touchez le bouton + pour vous inscrire à un nouveau roulage.';
  static const String myBikesHelp =
      'Retrouvez ici votre collection de motos. Touchez l\'étoile pour définir votre moto courante, ou le bouton + pour en ajouter une nouvelle.';
  static const String myChronosHelp =
      'Retrouvez ici vos meilleurs temps au tour, par circuit. Touchez le bouton + pour enregistrer un nouveau chrono.';

  // Push notifications
  static const String notifications = 'Notifications';
  static const String notificationsHelp = 'Choisissez les notifications que vous souhaitez recevoir sur cet appareil.';
  static const String notificationsPermissionDeniedTitle = 'Notifications désactivées';
  static const String notificationsPermissionDeniedMessage =
      'Les notifications sont désactivées pour l\'application. Activez-les pour recevoir les actualités et les rappels d\'événement, même lorsque vos préférences ci-dessous sont activées.';
  static const String notificationsPermissionEnableButton = 'Activer les notifications';
  static const String notificationsNewsLabel = 'Actualités';
  static const String notificationsNewsSubtitle = 'Recevoir une notification à chaque nouvelle actualité';
  static const String notificationsEventsLabel = 'Rappels d\'événement';
  static const String notificationsEventsSubtitle =
      'Recevoir un rappel avant chaque événement auquel vous êtes inscrit';
  static const String notificationsMaintenanceLabel = 'Rappels d\'entretien';
  static const String notificationsMaintenanceSubtitle =
      'Recevoir un rappel à l\'approche de l\'entretien de vos motos, selon leur plan d\'entretien';
  static const String notificationsEventDelaysLabel = 'Quand recevoir les rappels ?';
  static const String notificationsOffset1h = 'Une heure avant';
  static const String notificationsOffset12h = '12 heures avant';
  static const String notificationsOffset1d = 'Un jour avant';
  static const String notificationsOffset2d = 'Deux jours avant';
  static const String notificationsOffset1w = 'Une semaine avant';

  static const String preferences = 'Préférences';
  static const String disconnect = 'Déconnexion';
  static const String news = 'Actualités';
  static const String detail = 'Détail';
  static const String all = 'Tous';
  static const String by = 'Par';
  static const String on = 'Le';
  static const String record = 'Record';
  static const String lapRecord = 'Record';
  static const String yourBestChrono = 'VOTRE MEILLEUR CHRONO';
  static const String fromRecord = 'du record';
  static const String youHoldTheRecord = 'Vous détenez le record !';
  static const String length = 'Longueur';
  static const String trackEvents = 'Roulages';
  static const String currentBike = 'Actuelle';

  static const String errorEmailNotFoundInDatabase = 'Aucune donnée n\' a été trouvé pour l\'adresse e-mail {0}';
  static const String errorTokenExpired = 'Votre session a expirée, veuillez vous reconnecter';
  static const String errorRoleChanged =
      'Votre rôle a été mis à jour, veuillez ressaisir votre code pour rafraîchir votre session';
  static const String errorTokenNotFound = 'Votre session n\'est pas valide';
  static const String errorTokenWrongFormat = 'Votre identifiant de session n\'est pas valide';
  static const String errorBadCredentials = 'Nom d\'utilisateur ou mot de passe incorrect';

  // Passcode rate-limit messages on the login screen.
  static const String passcodeAttemptsLeft = 'Passcode incorrect. Il vous reste {0} essais avant blocage.';
  static const String passcodeOneAttemptLeft = 'Passcode incorrect. Dernière tentative avant blocage.';
  static const String passcodeLocked = 'Trop de tentatives. Réessayez dans {0}.';
  static const String passcodeLockedFallback = 'quelques instants';
  static const String errorServerInternal =
      'Erreur interne au serveur. Si le problème persiste, contactez un administrateur';
  static const String errorServerTimeOut =
      "Impossible de contacter le serveur, vérifiez votre connection internet. Si le problème persite, contactez un administrateur";
  static const String errorUnknown = 'Erreur : {0}';
}
