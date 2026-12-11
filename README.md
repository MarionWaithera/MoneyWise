# MoneyWise (Flutter starter project)

An offline-first personal money manager using Kenyan Shillings (KSh), emerald green and white.

## Included in this first version
- Dashboard with total balance, all-time income and expenses
- Current-month income and expense totals
- Add income and expenses with categories and dates
- Transaction history; swipe a transaction left to delete it
- Basic spending-by-category insights
- Local persistence using `shared_preferences` (no account or internet required for normal use)

## Run on Windows
1. Install Flutter SDK and Android Studio / Android SDK.
2. Extract this project folder.
3. Open a terminal in this folder.
4. Run:
   ```bash
   flutter pub get
   flutter doctor
   flutter devices
   ```
5. Connect an Android phone with USB debugging enabled, then run:
   ```bash
   flutter run
   ```

## Notes
- This is the first working MVP, not yet a Play Store release.
- Data is stored locally on the device. Uninstalling the app or clearing its data can erase transactions. Add backup/export before relying on it for important records.
- No ads are included yet. AdMob should be added only after testing the app and preparing a privacy policy and store listing.
- No bank/M-Pesa account connection is implemented. Transactions are entered manually.
