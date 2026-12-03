# Privacy policy (DRAFT)

Effective date: {{effectiveDate}}. This is a technical draft that describes what the app does. It is not legal advice and must be reviewed by a lawyer before publication. The Spanish version prevails. [REVISAR: governing language.]

## Data controller

{{controllerName}}, tax ID (CUIT) {{controllerTaxId}}, address {{controllerAddress}}. Contact for personal data matters: {{privacyEmail}}.

## Where your data is stored

The app has no server of its own. Your account, profile, saved looks and profile photo are stored only on this phone, in the app's private storage. We do not send them to any server of ours.

## What data we use and why

- Account: email, name, date of birth and a password stored in transformed form (PBKDF2 hash), never in plain text. Used to open your account on this phone and to calculate your age.
- Profile (optional): skin type, skin tone and makeup preferences. Used to personalise the app. [REVISAR: whether skin tone may be sensitive data under art. 2 of Law 25,326 and which consent it requires.]
- Profile photo (optional): you pick it from your gallery. We store a reduced copy without metadata (location, camera, date) in the app folder.
- Live camera: the image is processed on the phone to locate face points (eyes, lips, outline) and draw virtual makeup. No photos or videos are recorded, nothing is sent anywhere, and the image is not used to recognise who you are: no templates to identify people are created.
- Makeup guide: measures colours and positions of your face on the phone during the session. No image is stored.
- Reference and product photos (Studio): analysed on the phone; only numbers (colours and intensities) are kept. The photo is neither stored nor uploaded. Use photos of yourself or with the permission of the person shown.
- Saved looks and "My looks": the makeup recipes you save.
- Age check (biometric data, with your explicit consent): when you sign up and while you use the camera, a model estimates on the phone whether you may be under 18. Only the yes/no result is used at that moment: neither the image, the score nor any template of your face is stored, and nothing leaves the phone. If the check suggests you may be a minor, the account is not created or the camera is closed. [REVISAR: biometric data (Law 25,326, arts. 2 and 7; GDPR art. 9 if applicable), legal basis, and that there is no appeal with an ID document.]

## Third parties that receive data

- VIP purchases: payments are processed by Google Play or the App Store; the app never sees your card details. To know whether you have VIP we use RevenueCat, Inc., which receives a random identifier of your account (not your email or name), purchase data and technical device data. [REVISAR: international data transfer (art. 12 Law 25,326) and provider agreement.]
- Fonts: the app downloads its fonts from Google Fonts servers the first time it uses them. Google receives your IP address and technical request data.
- Catalogue images and videos: if a look has an image or video hosted online, the hosting server receives your IP address when it is shown.
- System backup: if Android or iCloud backup is enabled, the operating system may include the app's data in your backup, under your Google or Apple account.

We do not sell your data or use it for advertising. The app contains no analytics or advertising tools.

## Consent

By creating an account you accept this policy. You can withdraw your consent at any time by deleting your account. [REVISAR: form of consent under arts. 5 and 6 of Law 25,326.]

## Retention

- On the phone: while your account exists. Deleting the account deletes your profile, photo, saved looks and "My looks". Uninstalling the app makes the system delete its data.
- RevenueCat and the stores keep purchase records according to their own policies. To request deletion, write to {{privacyEmail}}. [COMPLETAR: period and procedure agreed with RevenueCat.]

## Your rights

You can access, rectify, update and request deletion of your data (arts. 14, 15 and 16 of Law 25,326):

- In the app: Profile > Privacy and data (view and copy your data), Edit profile (correct) and Account settings > Delete account (delete).
- By email to {{privacyEmail}}.

The data subject has the right to access their personal data free of charge at intervals of no less than six months, unless a legitimate interest is shown, as provided in article 14, paragraph 3 of Law No. 25,326. The Agency for Access to Public Information, as the supervisory authority of Law No. 25,326, is empowered to handle complaints and claims filed by those whose rights are affected by non-compliance with personal data protection rules. [REVISAR: current wording of the notice required by the AAIP and registration of the database.]

## Minors

You must be at least {{minimumAge}} years old to create an account. [REVISAR: minimum age, parental consent (art. 26 Civil and Commercial Code) and Law 26,061.]

The app also estimates age with the camera (see "Age check"). The estimate can be wrong, especially close to 18: the threshold is set so that some young adults are also kept out. For now there is no other way to verify age within the app.

## Security

Data is kept in the app's private storage, which other apps cannot access. The password is stored with a salted hash. The phone's database is not separately encrypted: someone who unlocks your phone or gains administrator (root) access could read it. Use a screen lock.

## Changes

If we change this policy, we will publish the new version with its effective date. [REVISAR: how users are notified and whether acceptance must be requested again; the app does not currently record which version you accepted.]

## Contact

{{controllerName}} · {{privacyEmail}} · Support: {{supportContact}}
