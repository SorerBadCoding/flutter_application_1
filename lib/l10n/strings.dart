import 'package:flutter/widgets.dart';

import '../data/mock_data.dart';
import 'strings_more.dart';

/// Simple English / Khmer translation.
///
/// How it works:
///  * Every text in the app is written in English, e.g. context.tr('Login').
///  * When the language is Khmer, tr() looks the English text up in [_khmer]
///    and returns the Khmer version. If there is no translation, it shows
///    the English text.
///  * {name} in a text is replaced, e.g. context.tr('Spending in {month}',
///    {'month': 'December'}).

/// 'en' or 'km'. Settings changes this.
final ValueNotifier<String> appLanguage = ValueNotifier('en');

/// Puts the language into the widget tree so every screen that calls
/// context.tr() rebuilds when the language changes.
class AppLanguage extends InheritedNotifier<ValueNotifier<String>> {
  const AppLanguage({
    super.key,
    required super.notifier,
    required super.child,
  });

  static String of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AppLanguage>()
          ?.notifier
          ?.value ??
      'en';
}

extension Translate on BuildContext {
  bool get isKhmer => AppLanguage.of(this) == 'km';

  String tr(String text, [Map<String, String> args = const {}]) {
    var result =
        isKhmer ? (_khmer[text] ?? khmerMore[text] ?? text) : text;
    args.forEach((key, value) => result = result.replaceAll('{$key}', value));
    return result;
  }
}

const _khmerMonths = [
  'មករា', 'កុម្ភៈ', 'មីនា', 'មេសា', 'ឧសភា', 'មិថុនា',
  'កក្កដា', 'សីហា', 'កញ្ញា', 'តុលា', 'វិច្ឆិកា', 'ធ្នូ',
];

String monthName(BuildContext context, int month) =>
    context.isKhmer ? _khmerMonths[month - 1] : monthNames[month - 1];

/// "Transfer to Vanna Chea" / "ផ្ទេរទៅ Vanna Chea"
String transactionTitle(BuildContext context, Transaction t) =>
    t.counterparty == null
        ? context.tr(t.title)
        : '${context.tr(t.title)} ${t.counterparty}';

const Map<String, String> _khmer = {
  // ---- Login
  'Mobile Banking': 'ធនាគារចល័ត',
  'Welcome back': 'សូមស្វាគមន៍',
  'Phone number': 'លេខទូរស័ព្ទ',
  'Enter a valid phone number': 'សូមបញ្ចូលលេខទូរស័ព្ទឲ្យបានត្រឹមត្រូវ',
  'PIN': 'លេខសម្ងាត់',
  'PIN must be 4 digits': 'លេខសម្ងាត់ត្រូវមាន ៤ ខ្ទង់',
  'Forgot PIN?': 'ភ្លេចលេខសម្ងាត់?',
  'Login': 'ចូល',
  'Demo: any phone number (8+ digits) and any 4-digit PIN':
      'សាកល្បង៖ លេខទូរស័ព្ទណាមួយ (៨ ខ្ទង់ឡើង) និងលេខសម្ងាត់ ៤ ខ្ទង់',

  // ---- Bottom navigation
  'Home': 'ទំព័រដើម',
  'Products': 'ផលិតផល',
  'Profile': 'ប្រវត្តិរូប',
  'Settings': 'ការកំណត់',

  // ---- Home
  'Good morning!': 'អរុណសួស្តី!',
  'Good afternoon!': 'ទិវាសួស្តី!',
  'Good evening!': 'សាយ័ណ្ហសួស្តី!',
  'Default': 'គណនីគោល',
  'Riel Savings': 'គណនីសន្សំរៀល',
  'Receive': 'ទទួលលុយ',
  'Send': 'ផ្ញើលុយ',
  'Analytics': 'វិភាគ',
  'Notifications & promotions': 'ដំណឹង & ប្រូម៉ូសិន',
  'Mini apps': 'មីនីអេប',
  'Discover new': 'ការស្វែងរកថ្មីៗ',
  'Frequent payments': 'ការទូទាត់ញឹកញាប់',
  'Spending analytics': 'មុខងារវិភាគ',
  'Spending in {month}': 'ចំណាយក្នុងខែ {month}',
  'Last updated: 2 hours ago': 'អាប់ដេតចុងក្រោយ: 2 ម៉ោង មុន',
  'Customize home': 'កែអេក្រង់ដើម',
  'Ask Navi': 'សួរ Navi',
  '{x} is coming soon': '{x} នឹងមានឆាប់ៗនេះ',
  'Chat': 'ជជែក',
  'Wallet': 'កាបូប',

  // ---- Services
  'Accounts': 'គណនី',
  'Cards': 'កាត',
  'Payments': 'ទូទាត់',
  'ABA Scan': 'ABA ស្កេន',
  'Favorites': 'គំរូទូទាត់ប្រចាំ',
  'Transfers': 'ផ្ទេរប្រាក់',
  'ABA Merchants': 'អាជីវករ ABA',
  'Cash to ATM': 'ផ្ញើប្រាក់ទៅ ATM',
  'Government': 'ស្ថាប័នរដ្ឋាភិបាល',
  'Auto payments': 'ទូទាត់ស្វ័យប្រវត្តិ',
  'Gifts': 'កាដូ',
  'Navi': 'ណាវី',
  'New account': 'គណនីថ្មី',
  'Invite friends': 'ណែនាំដល់មិត្តភក្តិ',
  'Loans': 'កម្ចី',
  'Exchange': 'អត្រាប្តូរប្រាក់',
  'All services': 'សេវាកម្មទាំងអស់',
  'Pinned': 'គំរូសំខាន់',
  'Others': 'ផ្សេងៗ',

  // ---- Promos, mini apps, discover
  'Buy travel insurance online': 'ទិញធានារ៉ាប់រងការធ្វើដំណើរតាមអនឡាញ',
  'Get a \$5 gift voucher': 'ថែមជូនបណ្ណទិញទំនិញ \$5',
  'Pay with ABA Scan': 'ទូទាត់ជាមួយ ABA ស្កេន',
  'Up to 5% cashback': 'ប្រាក់ត្រឡប់មកវិញរហូតដល់ 5%',
  'New Visa Platinum card': 'កាត Visa Platinum ថ្មី',
  'No annual fee': 'គ្មានថ្លៃប្រចាំឆ្នាំ',
  'NSSF': 'ប.ស.ស',
  'Tax (GDT)': 'ពន្ធដារ (GDT)',
  'EDC Bills': 'វិក្កយបត្រអគ្គិសនី',
  'Water Bills': 'វិក្កយបត្រទឹក',
  'Light / Dark mode': 'ផ្ទៃងងឹត/ផ្ទៃភ្លឺ',
  'Arrange services your way': 'រៀបចំតាមលំដាប់ដែលអ្នកត្រូវការ',
  'Set your own wallpaper': 'ដាក់ផ្ទាំងរូបភាពតាមចិត្ត',

  // ---- Notifications
  'Notifications': 'សារជូនដំណឹង',
  'Important': 'ដំណឹងសំខាន់',
  'Transactions': 'ប្រតិបត្តិការ',
  'Messages': 'សារ',
  'Nothing here yet': 'មិនទាន់មានអ្វីទេ',
  'Paid': 'បានបង់',
  'Received': 'បានទទួល',
  'New login detected': 'រកឃើញការចូលថ្មី',
  'Your account was opened on a new device. '
          'If this was not you, please contact us right away.':
      'គណនីរបស់អ្នកត្រូវបានបើកនៅលើឧបករណ៍ថ្មី។ '
          'ប្រសិនបើមិនមែនជាអ្នកទេ សូមទាក់ទងមកយើងភ្លាមៗ។',
  'Payment declined': 'ការទូទាត់មិនត្រូវបានអនុញ្ញាត',
  'VISA *1234 has insufficient funds for a 2.74 USD payment '
          'at an online store. Please check and try again.':
      'VISA *1234 មិនមានទឹកប្រាក់គ្រប់គ្រាន់សម្រាប់ការទូទាត់ 2.74 USD '
          'នៅហាងអនឡាញ។ សូមពិនិត្យ និងព្យាយាមម្តងទៀត។',
  'Year-end promotion': 'ប្រូម៉ូសិនចុងឆ្នាំ',
  'Get up to 5% cashback when you pay with ABA Scan '
          'until 31 December.':
      'ទទួលបានប្រាក់ត្រឡប់មកវិញរហូតដល់ 5% នៅពេលទូទាត់ជាមួយ ABA ស្កេន '
          'រហូតដល់ថ្ងៃទី 31 ខែធ្នូ។',
  'Holiday schedule': 'កាលវិភាគថ្ងៃឈប់សម្រាក',
  'Branches will be closed on 1 January. '
          'Mobile banking works 24/7.':
      'សាខានឹងបិទនៅថ្ងៃទី 1 ខែមករា។ '
          'ធនាគារចល័តដំណើរការ 24/7។',

  // ---- Transactions
  'Coffee Shop': 'ហាងកាហ្វេ',
  'Payment via QR': 'ទូទាត់តាម QR',
  'Salary': 'ប្រាក់ខែ',
  'Mobile Top-up': 'បញ្ចូលលុយទូរស័ព្ទ',
  'Transfer to': 'ផ្ទេរទៅ',
  'Lunch money': 'លុយបាយថ្ងៃត្រង់',
  'Electricity Bill': 'វិក្កយបត្រអគ្គិសនី',
  'EDC payment': 'ទូទាត់ EDC',
  'ABA transfer': 'ការផ្ទេរប្រាក់ ABA',

  // ---- Transfer
  'Transfer': 'ផ្ទេរប្រាក់',
  'From': 'ពីគណនី',
  'To': 'ទៅកាន់',
  'Account number or name': 'លេខគណនី ឬឈ្មោះ',
  'Enter who to send to': 'សូមបញ្ចូលអ្នកទទួល',
  'Amount': 'ចំនួនទឹកប្រាក់',
  'Enter an amount': 'សូមបញ្ចូលចំនួនទឹកប្រាក់',
  'Not enough money in this account': 'សមតុល្យមិនគ្រប់គ្រាន់',
  'Note (optional)': 'កំណត់ចំណាំ (មិនចាំបាច់)',
  'Continue': 'បន្ត',
  'Confirm transfer': 'បញ្ជាក់ការផ្ទេរប្រាក់',
  'Fee': 'កម្រៃសេវា',
  'Free': 'ឥតគិតថ្លៃ',
  'Enter your PIN': 'បញ្ចូលលេខសម្ងាត់',
  'Wrong PIN': 'លេខសម្ងាត់មិនត្រឹមត្រូវ',
  'Confirm': 'បញ្ជាក់',
  'Transfer successful': 'ផ្ទេរប្រាក់ជោគជ័យ',
  'Reference': 'លេខយោង',
  'Date': 'កាលបរិច្ឆេទ',
  'Note': 'កំណត់ចំណាំ',
  'Done': 'រួចរាល់',
  'Share': 'ចែករំលែក',
  'Share receipt': 'ចែករំលែកវិក្កយបត្រ',

  // ---- Receive
  'Receive money': 'ទទួលប្រាក់',
  'Scan to pay me': 'ស្កេនដើម្បីផ្ទេរប្រាក់មកខ្ញុំ',
  'Account number': 'លេខគណនី',
  'Copied': 'បានចម្លង',
  'Share QR': 'ចែករំលែក QR',

  // ---- Transaction details
  'Transaction details': 'ព័ត៌មានលម្អិតប្រតិបត្តិការ',
  'Status': 'ស្ថានភាព',
  'Completed': 'ជោគជ័យ',
  'Type': 'ប្រភេទ',
  'Money out': 'ប្រាក់ចេញ',
  'Money in': 'ប្រាក់ចូល',
  'Description': 'ការពិពណ៌នា',

  // ---- Products
  'Search products': 'ស្វែងរកផលិតផល',
  'All': 'ទាំងអស់',
  'Deposits': 'ប្រាក់បញ្ញើ',
  'No products found': 'រកមិនឃើញផលិតផល',
  'About': 'អំពី',
  'Features': 'លក្ខណៈពិសេស',
  'Apply now': 'ដាក់ពាក្យឥឡូវ',
  'Application sent': 'បានផ្ញើពាក្យស្នើសុំ',
  'Thank you! We received your application for {x}. '
          'Our team will contact you within 2 working days.':
      'អរគុណ! យើងបានទទួលពាក្យស្នើសុំ {x} របស់អ្នក។ '
          'ក្រុមការងាររបស់យើងនឹងទាក់ទងអ្នកក្នុងរយៈពេល 2 ថ្ងៃធ្វើការ។',
  'OK': 'យល់ព្រម',

  'Visa Classic Debit': 'កាតឥណពន្ធ Visa Classic',
  'Pay anywhere Visa is accepted': 'ទូទាត់គ្រប់ទីកន្លែងដែលទទួលយក Visa',
  'A debit card linked to your account. Shop online, pay in stores '
          'and withdraw cash at ATMs worldwide.':
      'កាតឥណពន្ធភ្ជាប់ជាមួយគណនីរបស់អ្នក។ ទិញទំនិញអនឡាញ ទូទាត់នៅហាង '
          'និងដកប្រាក់ពីម៉ាស៊ីន ATM នៅទូទាំងពិភពលោក។',
  'Free first year': 'ឥតគិតថ្លៃឆ្នាំដំបូង',
  'Contactless payments': 'ការទូទាត់ដោយមិនប៉ះ',
  'Works with online shopping': 'ប្រើបានសម្រាប់ការទិញទំនិញអនឡាញ',
  'Instant card lock in the app': 'បិទកាតភ្លាមៗក្នុងកម្មវិធី',
  'Withdraw at any ATM worldwide': 'ដកប្រាក់ពី ATM ណាមួយទូទាំងពិភពលោក',

  'Premium card with travel perks':
      'កាតលំដាប់ខ្ពស់ជាមួយអត្ថប្រយោជន៍ធ្វើដំណើរ',
  'A premium credit card with airport lounge access, travel insurance '
          'and cashback on everyday spending.':
      'កាតឥណទានលំដាប់ខ្ពស់ ដែលអាចចូលបន្ទប់រង់ចាំនៅព្រលានយន្តហោះ '
          'មានធានារ៉ាប់រងការធ្វើដំណើរ និងប្រាក់ត្រឡប់មកវិញលើការចំណាយប្រចាំថ្ងៃ។',
  '1% cashback': 'ប្រាក់ត្រឡប់មកវិញ 1%',
  'Airport lounge access': 'ចូលបន្ទប់រង់ចាំព្រលានយន្តហោះ',
  'Travel insurance included': 'រួមបញ្ចូលធានារ៉ាប់រងការធ្វើដំណើរ',
  '1% cashback on purchases': 'ប្រាក់ត្រឡប់មកវិញ 1% លើការទិញ',
  'Up to 45 days interest-free': 'រហូតដល់ 45 ថ្ងៃ គ្មានការប្រាក់',

  'Fixed Deposit': 'ប្រាក់បញ្ញើមានកាលកំណត់',
  'Lock your savings, earn more': 'សន្សំប្រាក់ ទទួលការប្រាក់ច្រើនជាង',
  'Put money aside for a fixed term and earn a higher interest rate '
          'than a regular savings account.':
      'ដាក់ប្រាក់សន្សំក្នុងរយៈពេលកំណត់ ហើយទទួលបានអត្រាការប្រាក់ខ្ពស់ជាង'
          'គណនីសន្សំធម្មតា។',
  'Up to 6.25% p.a.': 'រហូតដល់ 6.25% ក្នុងមួយឆ្នាំ',
  'Terms from 1 to 60 months': 'រយៈពេលពី 1 ដល់ 60 ខែ',
  'Interest paid monthly or at maturity':
      'ទទួលការប្រាក់ប្រចាំខែ ឬនៅពេលដល់កាលកំណត់',
  'Open directly in the app': 'បើកដោយផ្ទាល់ក្នុងកម្មវិធី',
  'USD and KHR available': 'មានជាដុល្លារ និងរៀល',

  'Smart Saving': 'គណនីសន្សំឆ្លាតវៃ',
  'Save a little every month': 'សន្សំបន្តិចៗរៀងរាល់ខែ',
  'Set up an automatic monthly transfer and build your savings '
          'without thinking about it.':
      'កំណត់ការផ្ទេរប្រាក់ស្វ័យប្រវត្តិប្រចាំខែ '
          'ដើម្បីបង្កើនប្រាក់សន្សំរបស់អ្នកដោយងាយស្រួល។',
  '4.50% p.a.': '4.50% ក្នុងមួយឆ្នាំ',
  'Start from \$10 per month': 'ចាប់ផ្តើមពី \$10 ក្នុងមួយខែ',
  'Automatic monthly transfer': 'ផ្ទេរប្រាក់ស្វ័យប្រវត្តិប្រចាំខែ',
  'Withdraw anytime': 'ដកប្រាក់បានគ្រប់ពេល',
  'Track progress in the app': 'តាមដានវឌ្ឍនភាពក្នុងកម្មវិធី',

  'Home Loan': 'កម្ចីទិញផ្ទះ',
  'Make your dream home real': 'សម្រេចក្តីស្រមៃមានផ្ទះរបស់អ្នក',
  'Finance a new house or condo with flexible repayment terms of '
          'up to 25 years.':
      'ហិរញ្ញប្បទានទិញផ្ទះ ឬខុនដូថ្មី '
          'ជាមួយរយៈពេលសងដែលបត់បែនរហូតដល់ 25 ឆ្នាំ។',
  'From 7.5% p.a.': 'ចាប់ពី 7.5% ក្នុងមួយឆ្នាំ',
  'Up to 25-year term': 'រយៈពេលរហូតដល់ 25 ឆ្នាំ',
  'Finance up to 70% of property value':
      'ហិរញ្ញប្បទានរហូតដល់ 70% នៃតម្លៃទ្រព្យ',
  'Fast approval': 'អនុម័តរហ័ស',
  'No early repayment fee after 3 years':
      'គ្មានថ្លៃសងមុនកាលកំណត់ក្រោយ 3 ឆ្នាំ',

  'Personal Loan': 'កម្ចីផ្ទាល់ខ្លួន',
  'Cash for whatever you need': 'សាច់ប្រាក់សម្រាប់តម្រូវការរបស់អ្នក',
  'A flexible loan for education, travel, a new phone or any '
          'personal need.':
      'កម្ចីដែលបត់បែនសម្រាប់ការសិក្សា ការធ្វើដំណើរ ទូរស័ព្ទថ្មី '
          'ឬតម្រូវការផ្ទាល់ខ្លួនផ្សេងៗ។',
  'Up to \$20,000': 'រហូតដល់ \$20,000',
  'No collateral needed': 'មិនត្រូវការទ្រព្យធានា',
  'Terms from 6 to 60 months': 'រយៈពេលពី 6 ដល់ 60 ខែ',
  'Fixed monthly payments': 'ការសងប្រចាំខែថេរ',
  'Apply in 5 minutes': 'ដាក់ពាក្យក្នុងរយៈពេល 5 នាទី',

  // ---- Profile
  'Customer since {x}': 'អតិថិជនតាំងពីឆ្នាំ {x}',
  'Phone': 'ទូរស័ព្ទ',
  'Email': 'អ៊ីមែល',
  'Address': 'អាសយដ្ឋាន',
  'Phnom Penh, Cambodia': 'ភ្នំពេញ កម្ពុជា',
  'Log out': 'ចាកចេញ',
  'Log out?': 'ចាកចេញ?',
  'You will need your PIN to log in again.':
      'អ្នកនឹងត្រូវការលេខសម្ងាត់ ដើម្បីចូលម្តងទៀត។',
  'Cancel': 'បោះបង់',

  // ---- Settings
  'Appearance': 'រូបរាង',
  'Theme': 'ផ្ទៃ',
  'Light': 'ភ្លឺ',
  'Dark': 'ងងឹត',
  'System': 'ប្រព័ន្ធ',
  'Language': 'ភាសា',
  'Security & notifications': 'សុវត្ថិភាព និងការជូនដំណឹង',
  'Push notifications': 'ការជូនដំណឹង',
  'Login with fingerprint': 'ចូលដោយស្នាមម្រាមដៃ',
  'Change PIN': 'ប្តូរលេខសម្ងាត់',
  'App version': 'កំណែកម្មវិធី',
  'A student project: Clone a Beautiful App.':
      'គម្រោងនិស្សិត៖ ចម្លងកម្មវិធីដ៏ស្រស់ស្អាត។',
};
