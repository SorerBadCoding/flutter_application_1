# ABA Clone – Mobile Banking UI (Flutter)

Class project for **Mobile-1 – "Clone a Beautiful App"**
Veal Sbov Computer Science · Lecturer: **Oum Saokosal**

A Flutter practice app whose screen layout is inspired by a Cambodian mobile
banking app. It is a **student UI exercise only**: it is not affiliated with
any bank, uses **its own logo and icons**, and every name, balance and
transaction in it is **fake demo data**. No real money or accounts are involved.

## Screens

| Assignment requirement | Where it is |
| --- | --- |
| Login screen | Phone number → create a 4-digit PIN on a keypad → PIN / fingerprint unlock |
| Main screen + BottomNavigationBar | Home · Products · Profile · Settings |
| Product + Detail screen | Products tab (cards, deposits, loans) → product detail with Hero animation |
| Profile screen | Profile tab (photo, accounts, log out) |
| Settings + theme switching | Settings tab: Light / Dark / System with a circle "reveal" animation, English / ខ្មែរ |
| *Optional:* Search | Product search, transaction history search |
| *Optional:* Cart | "Add to basket" on a product → basket → apply for all |

## Features

- English and Khmer (ខ្មែរ) everywhere, switchable at any time
- PIN keypad with shake on wrong PIN, real fingerprint login (`local_auth`)
- Animated splash screen and custom launcher icon
- Transfers, receive QR, bill payments, merchants, exchange, loan calculator, gifts…
- Payment receipt with a self-drawing check mark and confetti
- Real phone notifications after payments (`flutter_local_notifications`)
- Savings goals with progress rings, split the bill with friends
- "Ask Navi" chat assistant (rule-based, works offline)
- Transaction history with search, money in/out filters and month groups
- Loading shimmer, pull-to-refresh, balance count-up, haptics
- Everything is saved on the phone (`shared_preferences`)

## Run it

```bash
flutter pub get
flutter run
```

Demo login: type any phone number (8+ digits), then create any 4-digit PIN.

Fingerprint on the Android emulator: add a fingerprint in the emulator's
Settings → Security, turn on **Login with fingerprint** in the app's Settings,
then use the emulator's **Extended controls → Fingerprint → Touch sensor**.

On Windows, turn on **Developer Mode** (Settings → System → For developers)
so Flutter can build plugins.

## Project structure

```
lib/
  main.dart            app start, theme, language
  theme.dart           colors and theme
  data/                demo data + saving (storage.dart)
  l10n/                English → Khmer translations
  screens/             every screen (services/ = home tiles)
  services/            phone notifications
  widgets/             shared widgets, animations, charts
```

## Credits

- Fonts: Inter and Noto Sans Khmer (SIL Open Font License, in `assets/fonts`)
- Icons: Material Icons
