# Politique de confidentialité (BROUILLON)

Date d'entrée en vigueur : {{effectiveDate}}. Ce texte est un brouillon technique qui décrit ce que fait l'application. Ce n'est pas un conseil juridique et il doit être relu par un avocat avant publication. La version espagnole prévaut. [REVISAR: langue applicable.]

## Responsable du traitement

{{controllerName}}, CUIT {{controllerTaxId}}, domicilié à {{controllerAddress}}. Contact pour les données personnelles : {{privacyEmail}}.

## Où sont conservées vos données

Votre compte, votre profil, vos looks enregistrés et votre photo de profil sont conservés uniquement sur ce téléphone, dans le stockage privé de l'application. Nous ne les envoyons à aucun de nos serveurs. Seules les fonctions IA du VIP passent par notre serveur (voir ci-dessous).

## Quelles données nous utilisons et pourquoi

- Compte : e-mail, nom, date de naissance et un mot de passe conservé sous forme transformée (hachage PBKDF2), jamais en clair. Ils servent à ouvrir votre compte sur ce téléphone et à calculer votre âge.
- Profil (facultatif) : type et teint de peau et préférences de maquillage. Ils servent à personnaliser l'application. [REVISAR: le teint de peau peut-il être une donnée sensible selon l'art. 2 de la loi 25.326 et quel consentement exige-t-il.]
- Photo de profil (facultative) : vous la choisissez dans votre galerie. Nous en conservons une copie réduite, sans métadonnées (lieu, appareil, date), dans le dossier de l'application.
- Caméra en direct : l'image est traitée sur le téléphone pour repérer des points du visage (yeux, lèvres, contour) et dessiner le maquillage virtuel. Aucune photo ni vidéo n'est enregistrée, rien n'est envoyé et l'image ne sert pas à vous reconnaître : aucun modèle d'identification des personnes n'est créé.
- Guide de maquillage : mesure les couleurs et les positions de votre visage sur le téléphone pendant la séance. Aucune image n'est conservée.
- Photos de référence et de produit (Studio) : analysées sur le téléphone ; seuls des nombres (couleurs et intensités) sont conservés. La photo n'est ni conservée ni envoyée. Utilisez vos propres photos ou celles de personnes qui vous ont donné leur accord.
- Looks enregistrés et « Mes looks » : les recettes de maquillage que vous enregistrez.
- Vérification de l'âge (donnée biométrique, avec votre consentement explicite) : à l'inscription et pendant l'utilisation de la caméra, un modèle estime sur le téléphone si vous pourriez avoir moins de 18 ans. Seul le résultat oui/non est utilisé à ce moment-là : ni l'image, ni le score, ni aucun modèle de votre visage ne sont conservés, et rien ne quitte le téléphone. Si la vérification indique que vous pourriez être mineur, le compte n'est pas créé ou la caméra est fermée. [REVISAR: donnée biométrique (loi 25.326, art. 2 et 7 ; RGPD art. 9 le cas échéant), base légale et absence de recours avec une pièce d'identité.]
- Fonctions IA (VIP) : quand vous créez un look avec l'IA ou posez une question au guide, nous envoyons à notre serveur le texte de votre demande ou de votre question, l'identifiant aléatoire de votre compte (pour vérifier le VIP et compter votre quota) et, dans le guide, le nom et les étapes du look et ce que le guide a mesuré à ce moment (par exemple, « il manque de la couleur sur les lèvres »). Nous n'envoyons jamais d'images de la caméra ni de votre visage. Notre serveur ne conserve ni vos textes ni les réponses : seulement le nombre d'utilisations de l'IA dans la semaine et dans la journée, pour les limites. N'écrivez pas de données personnelles dans vos demandes.
- Questions à voix haute (optionnel, Android) : si vous touchez le micro dans le guide, l'app vous demande l'autorisation de l'utiliser. Ce que vous dites est converti en texte par la reconnaissance vocale du téléphone (selon le téléphone, par le téléphone lui-même ou par les serveurs de Google). L'app n'enregistre ni ne conserve d'audio : elle utilise seulement le texte, comme si vous l'aviez écrit.

## Tiers qui reçoivent des données

- Achats VIP : les paiements sont traités par Google Play ou l'App Store ; l'application ne voit pas votre carte. Pour savoir si vous êtes VIP, nous utilisons RevenueCat, Inc., qui reçoit un identifiant aléatoire de votre compte (ni votre e-mail ni votre nom), les données d'achat et des données techniques de l'appareil. [REVISAR: transfert international de données (art. 12 loi 25.326) et contrat avec le fournisseur.]
- IA : les demandes et questions à l'IA sont traitées par Anthropic, PBC (Claude), via notre serveur. Anthropic reçoit le texte et le contexte décrits ci-dessus, jamais d'images ni votre email ou votre nom. [À REVOIR : Anthropic comme sous-traitant, transfert international (art. 12 Loi 25.326), durées de conservation d'Anthropic et contrat.] Notre serveur se trouve chez [À COMPLÉTER : hébergeur et pays du serveur].
- Polices : l'application télécharge ses polices depuis les serveurs de Google Fonts la première fois qu'elle les utilise. Google reçoit votre adresse IP et des données techniques de la requête.
- Images et vidéos du catalogue : si un look a une image ou une vidéo hébergée en ligne, le serveur qui l'héberge reçoit votre adresse IP lors de l'affichage.
- Sauvegarde du système : si la sauvegarde Android ou iCloud est activée, le système peut inclure les données de l'application dans votre sauvegarde, sous votre compte Google ou Apple.

Nous ne vendons pas vos données et ne les utilisons pas à des fins publicitaires. L'application ne contient aucun outil d'analyse ni de publicité.

## Consentement

En créant un compte, vous acceptez cette politique. Vous pouvez retirer votre consentement à tout moment en supprimant votre compte. [REVISAR: forme du consentement selon les arts. 5 et 6 de la loi 25.326.]

## Durée de conservation

- Sur le téléphone : tant que votre compte existe. La suppression du compte efface votre profil, votre photo, vos looks enregistrés et « Mes looks ». Si vous désinstallez l'application, le système efface ses données.
- RevenueCat et les boutiques conservent les historiques d'achat selon leurs propres politiques. Pour en demander la suppression, écrivez à {{privacyEmail}}. [COMPLETAR: délai et procédure convenus avec RevenueCat.]
- Notre serveur IA conserve seulement l'identifiant de votre compte et le nombre d'utilisations de l'IA par semaine et par jour, pour appliquer les limites. [À COMPLÉTER : délai de suppression de ces compteurs.]

## Vos droits

Vous pouvez accéder à vos données, les rectifier, les mettre à jour et en demander la suppression (arts. 14, 15 et 16 de la loi 25.326) :

- Dans l'application : Profil > Confidentialité et données (voir et copier vos données), Modifier le profil (corriger) et Paramètres du compte > Supprimer le compte (effacer).
- Par e-mail à {{privacyEmail}}.

Le titulaire des données personnelles a le droit d'y accéder gratuitement à des intervalles d'au moins six mois, sauf intérêt légitime démontré, conformément à l'article 14, alinéa 3 de la loi n° 25.326. L'Agence d'accès à l'information publique, en tant qu'organe de contrôle de la loi n° 25.326, est chargée de traiter les plaintes et réclamations de toute personne lésée par le non-respect des règles de protection des données personnelles. [REVISAR: texte en vigueur de la mention exigée par l'AAIP et inscription de la base de données.]

## Mineurs

Il faut avoir au moins {{minimumAge}} ans pour créer un compte. [REVISAR: âge minimum, consentement des parents ou tuteurs (art. 26 du Code civil et commercial) et loi 26.061.]

L'application estime aussi l'âge avec la caméra (voir « Vérification de l'âge »). L'estimation peut se tromper, surtout autour de 18 ans : le seuil écarte aussi certains jeunes adultes. Pour l'instant, il n'y a pas d'autre moyen de vérifier l'âge dans l'application.

## Sécurité

Les données sont dans le stockage privé de l'application, inaccessible aux autres applications. Le mot de passe est conservé avec un hachage salé. La base de données du téléphone n'est pas chiffrée séparément : une personne qui déverrouille votre téléphone ou obtient un accès administrateur (root) pourrait la lire. Utilisez un verrouillage d'écran.

## Modifications

Si nous modifions cette politique, nous publierons la nouvelle version avec sa date d'entrée en vigueur. [REVISAR: mode d'information et nécessité de redemander l'acceptation ; l'application n'enregistre pas aujourd'hui la version acceptée.]

## Contact

{{controllerName}} · {{privacyEmail}} · Assistance : {{supportContact}}
