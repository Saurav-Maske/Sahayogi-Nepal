import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';

enum AppLanguage { english, nepali }

class AppLanguageController {
  static const _key = 'app_language';
  static final ValueNotifier<AppLanguage> language =
      ValueNotifier(AppLanguage.english);

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    language.value = preferences.getString(_key) == 'ne'
        ? AppLanguage.nepali
        : AppLanguage.english;
  }

  static Future<void> toggle() async {
    language.value = language.value == AppLanguage.english
        ? AppLanguage.nepali
        : AppLanguage.english;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      language.value == AppLanguage.nepali ? 'ne' : 'en',
    );
  }
}

/// True while the app is displaying Nepali copy.
bool get appIsNepali =>
    AppLanguageController.language.value == AppLanguage.nepali;

/// English source strings double as keys so untranslated copy falls back to the
/// original English while the whole app is translated incrementally.
String appText(String english) =>
    (appIsNepali ? _nepali[english] : null) ?? english;

/// Translates a template containing `{placeholder}` tokens and then fills the
/// placeholders with runtime values.
String appTextArgs(String english, Map<String, String> values) {
  var text = appText(english);
  for (final entry in values.entries) {
    text = text.replaceAll('{${entry.key}}', entry.value);
  }
  return text;
}

class AppLanguageToggle extends StatelessWidget {
  const AppLanguageToggle({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AppLanguage>(
        valueListenable: AppLanguageController.language,
        builder: (context, language, child) {
          final isEnglish = language == AppLanguage.english;
          return Tooltip(
            message: appText('Change language'),
            child: TextButton.icon(
              onPressed: AppLanguageController.toggle,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 42),
                foregroundColor: appTeal,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.translate_rounded, size: 18),
              label: Text(
                isEnglish ? 'नेपाली' : 'English',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          );
        },
      );
}

const _nepali = <String, String>{
  'Request Help': 'सहयोग माग्नुहोस्',
  'Donate resources': 'स्रोतसाधन दान गर्नुहोस्',
  'Request assistance': 'सहायता माग्नुहोस्',
  'Change language': 'भाषा परिवर्तन गर्नुहोस्',
  'You’re not alone.\nLet’s find you support.':
      'तपाईं एक्लै हुनुहुन्न।\nसहयोग खोजौँ।',
  'Request\nAssistance': 'सहायता\nमाग्नुहोस्',
  'Donate\nResources': 'स्रोतसाधन\nदान गर्नुहोस्',
  'Become a\nVolunteer': 'स्वयंसेवक\nबन्नुहोस्',
  'Home': 'गृहपृष्ठ',
  'Explore': 'अन्वेषण',
  'Requests': 'अनुरोधहरू',
  'Join': 'सामेल हुनुहोस्',
  'Tell us what you need.': 'तपाईंलाई के चाहिन्छ बताउनुहोस्।',
  'What can you share?': 'तपाईं के दिन सक्नुहुन्छ?',
  'Where is help needed?': 'कहाँ सहायता चाहिन्छ?',
  'Contact information': 'सम्पर्क जानकारी',
  'Contact number': 'सम्पर्क नम्बर',
  'Assistance type': 'सहायताको प्रकार',
  'Number of volunteers needed': 'आवश्यक स्वयंसेवक संख्या',
  'What kind of human\nassistance do you need?':
      'कस्तो मानवीय\nसहायता चाहिन्छ?',
  'Requester name': 'अनुरोधकर्ताको नाम',
  'Donor name': 'दाता नाम',
  'Resource category': 'स्रोतको प्रकार',
  'Required quantity': 'आवश्यक परिमाण',
  'Required Number': 'आवश्यक संख्या',
  'Available quantity': 'उपलब्ध परिमाण',
  'Estimated number of affected people': 'प्रभावित व्यक्तिको अनुमानित संख्या',
  'Pickup location': 'उठाउने स्थान',
  'Choose location': 'स्थान छान्नुहोस्',
  'Change location': 'स्थान परिवर्तन गर्नुहोस्',
  'Choose location on map': 'नक्सामा स्थान छान्नुहोस्',
  'Voice fills the form details; choose the location on the map.':
      'आवाजले फारमका विवरण भर्छ; स्थान नक्सामा छान्नुहोस्।',
  'Choose required location on map': 'नक्सामा आवश्यक स्थान छान्नुहोस्',
  'Location selected': 'स्थान छानियो',
  'Location': 'स्थान',
  'Review your details and confirm to submit.':
      'विवरणहरू जाँचेर पेश गर्न पुष्टि गर्नुहोस्।',
  'Confirm and submit': 'पुष्टि गरेर पेश गर्नुहोस्',
  'Edit details': 'विवरण सम्पादन गर्नुहोस्',
  'item_category': 'सामग्रीको प्रकार',
  'quantity': 'परिमाण',
  'What is your full name?': 'तपाईंको पूरा नाम के हो?',
  'What phone number can responders reach you at?':
      'सहयोगकर्मीले सम्पर्क गर्न सक्ने तपाईंको फोन नम्बर के हो?',
  'How many people are affected?': 'कति जना प्रभावित हुनुहुन्छ?',
  'What type of assistance do you need?': 'तपाईंलाई कस्तो सहायता चाहिन्छ?',
  'How many volunteers are needed?': 'कति जना स्वयंसेवक चाहिन्छ?',
  'What resource do you need?': 'तपाईंलाई कुन सामग्री चाहिन्छ?',
  'What resource do you want to donate?': 'तपाईं कुन सामग्री दान गर्न चाहनुहुन्छ?',
  'How many kits do you need?': 'तपाईंलाई कति किट चाहिन्छ?',
  'How many kits are available to donate?': 'दान गर्न कति किट उपलब्ध छन्?',
  'e.g. 8 people': 'जस्तै: ८ जना',
  'e.g. 8': 'जस्तै: ८',
  'Add another assistance type': 'अर्को सहायता प्रकार थप्नुहोस्',
  'Food · Drinking Water · Medicine\nClothing · Temporary Shelter':
      'खाना · पिउने पानी · औषधि\nलुगा · अस्थायी आश्रय',
  'Pickup selected:': 'उठाउने स्थान छानियो:',
  'Choose a resource category.': 'स्रोतको प्रकार छान्नुहोस्।',
  'Choose an assistance type.': 'सहायताको प्रकार छान्नुहोस्।',
  'Enter a valid quantity': 'मान्य परिमाण लेख्नुहोस्',
  'Enter a valid number of affected people':
      'प्रभावित व्यक्तिको मान्य संख्या लेख्नुहोस्',
  'Choose a pickup location.': 'सामान उठाउने स्थान छान्नुहोस्।',
  'Add another resource': 'अर्को स्रोत थप्नुहोस्',
  'Select a category': 'प्रकार छान्नुहोस्',
  'Select category': 'प्रकार छान्नुहोस्',
  'Enter a number': 'संख्या लेख्नुहोस्',
  'Your full name': 'तपाईंको पूरा नाम',
  'John Dow': 'सीता शर्मा',
  'Phone number for responders to reach you': 'सम्पर्कका लागि फोन नम्बर',
  'Submit request': 'अनुरोध पठाउनुहोस्',
  'Share resources': 'स्रोतसाधन उपलब्ध गराउनुहोस्',
  'Submitting…': 'पठाउँदै…',
  'Food': 'खाना',
  'Food supplies': 'खाद्यान्न',
  'Drinking Water': 'पिउने पानी',
  'Drinking water': 'पिउने पानी',
  'Medicine': 'औषधि',
  'Clothing': 'लुगा',
  'Temporary Shelter': 'अस्थायी आश्रय',
  'Temporary shelter': 'अस्थायी आश्रय',
  'AI fill form': 'AI बाट फाराम भर्नुहोस्',
  'Voice AI help': 'आवाजबाट AI सहायता',
  'Tap the microphone and describe what you need.':
      'माइक्रोफोन थिचेर आफूलाई चाहिएको कुरा भन्नुहोस्।',
  'Listening…': 'सुन्दैछ…',
  'Recording…': 'रेकर्ड हुँदैछ…',
  'Tap to speak': 'बोल्न थिच्नुहोस्',
  'Speech recognition is unavailable on this device.':
      'यो उपकरणमा आवाज पहिचान उपलब्ध छैन।',
  'No speech was recognized. Please try again.':
      'आवाज पहिचान भएन। फेरि प्रयास गर्नुहोस्।',
  'Speak suggestions': 'सुझावहरू सुनाउनुहोस्',
  'Record answer': 'जवाफ रेकर्ड गर्नुहोस्',
  'Stop and send': 'रोक्नुहोस् र पठाउनुहोस्',
  'Speaking…': 'बोल्दैछ…',
  'Try again': 'फेरि प्रयास गर्नुहोस्',
  'Describe what you need in English, नेपाली, or both.':
      'आफूलाई चाहिएको कुरा English, नेपाली वा दुवै भाषामा लेख्नुहोस्।',
  'Describe what you can donate in English, नेपाली, or both.':
      'तपाईंले दिन सक्ने कुरा English, नेपाली वा दुवै भाषामा लेख्नुहोस्।',
  'Describe the assistance needed in English, नेपाली, or both.':
      'आवश्यक सहायता English, नेपाली वा दुवै भाषामा लेख्नुहोस्।',
  'Review suggestions': 'सुझाव जाँच्नुहोस्',
  'Apply to form': 'फाराममा राख्नुहोस्',
  'AI suggestions are ready to review.': 'AI का सुझाव जाँच्न तयार छन्।',
  'requester_name': 'अनुरोधकर्ताको नाम',
  'requester_phone': 'सम्पर्क नम्बर',
  'affected_people': 'प्रभावित व्यक्तिहरू',
  'assistance_type': 'सहायताको प्रकार',
  'volunteers_needed': 'स्वयंसेवक संख्या',
  'items': 'सामग्रीहरू',
  'Cancel': 'रद्द गर्नुहोस्',
  'Health Worker': 'स्वास्थ्यकर्मी',
  'Transport Manpower': 'यातायात जनशक्ति',
  'Human Manpower': 'मानवीय जनशक्ति',
  'English': 'अङ्ग्रेजी',
  'नेपाली': 'नेपाली',

  // Shared actions and labels.
  'Back': 'पछाडि',
  'Close': 'बन्द गर्नुहोस्',
  'Settings': 'सेटिङ',
  'Allow': 'अनुमति दिनुहोस्',
  'Done': 'भयो',
  'Save': 'सुरक्षित गर्नुहोस्',
  'Submit': 'पठाउनुहोस्',
  'Please wait…': 'कृपया पर्खनुहोस्…',
  'Profile': 'प्रोफाइल',
  'Notifications': 'सूचनाहरू',
  'This section is coming soon.': 'यो खण्ड चाँडै आउँदैछ।',
  'Required': 'आवश्यक',
  'Volunteer': 'स्वयंसेवक',
  'volunteers': 'स्वयंसेवक',
  'Volunteers': 'स्वयंसेवकहरू',
  'Loading…': 'लोड हुँदै…',
  'Loading opportunities…': 'अवसरहरू लोड हुँदै…',
  'Nearby community': 'नजिकको समुदाय',
  'Community member': 'समुदाय सदस्य',
  'Phone not provided': 'फोन नम्बर उपलब्ध छैन',
  'Not provided': 'उपलब्ध छैन',
  'Item': 'सामग्री',
  'kits': 'किट',
  'kit': 'किट',
  'Volunteer stats are unavailable right now.':
      'स्वयंसेवक तथ्याङ्क अहिले उपलब्ध छैन।',
  'Request': 'अनुरोध',
  'Donation': 'दान',
  'Request submitted': 'अनुरोध पठाइयो',
  'Reference: {reference}': 'सन्दर्भ: {reference}',
  'Status: {status}': 'स्थिति: {status}',
  'Submitted {date}': 'पेश गरिएको {date}',
  'Submitted': 'पेश गरिएको',
  'Save this tracking token. It is shown only once.':
      'यो ट्र्याकिङ टोकन सुरक्षित गर्नुहोस्। यो एक पटक मात्र देखाइन्छ।',
  'Copy token': 'टोकन प्रतिलिपि गर्नुहोस्',
  'Tracking token copied.': 'ट्र्याकिङ टोकन प्रतिलिपि भयो।',
  'Could not submit request.': 'अनुरोध पेश गर्न सकिएन।',

  // Onboarding.
  'Help is closer\nthan you think.': 'सहयोग तपाईंको\nसोचेभन्दा नजिक छ।',
  'Small acts.\nExtraordinary impact.': 'साना कदम।\nअसाधारण प्रभाव।',
  'Every resource.\nEvery step. Visible.': 'हरेक स्रोत।\nहरेक कदम। दृश्यमान।',
  'Skip': 'छोड्नुहोस्',
  'Get started': 'सुरु गर्नुहोस्',
  'Continue': 'जारी राख्नुहोस्',

  // Shared status labels.
  'Pending': 'पर्खाइमा',
  'Matched': 'मिलाइयो',
  'In progress': 'प्रगतिमा',
  'In Progress': 'प्रगतिमा',
  'Fulfilled': 'पूरा भयो',
  'Declined': 'अस्वीकृत',
  'Cancelled': 'रद्द गरियो',
  'Active': 'सक्रिय',
  'All': 'सबै',
  'Open': 'खुला',
  'Accepted': 'स्वीकृत',
  'Approved': 'स्वीकृत',
  'Delivered': 'पुर्‍याइयो',
  'Picked up': 'उठाइयो',

  // Explore map.
  'Could not load map requests.': 'नक्साका अनुरोधहरू लोड गर्न सकिएन।',
  'Multiple community requests': 'धेरै समुदायिक अनुरोधहरू',
  'Multiple help requests': 'धेरै सहयोग अनुरोधहरू',
  'Health worker support': 'स्वास्थ्यकर्मी सहयोग',
  'Transport manpower': 'यातायात जनशक्ति',
  'Human manpower': 'मानवीय जनशक्ति',
  'Community donation': 'समुदायिक दान',
  'Multiple resource types': 'धेरै स्रोत प्रकार',
  'Community request': 'समुदायिक अनुरोध',
  'Community support': 'समुदायिक सहयोग',
  'Community resources offered': 'समुदायिक स्रोतहरू उपलब्ध',
  'Community support needed': 'समुदायिक सहयोग आवश्यक',
  'Multiple resource needs': 'धेरै स्रोत आवश्यक छन्',
  '{label} only': '{label} मात्र',
  '{label} needed': '{label} आवश्यक छ',
  'Approx. location': 'अनुमानित स्थान',
  'within 100 km': '१०० किमीभित्र',
  'Find my location': 'मेरो स्थान खोज्नुहोस्',
  'Explore relief map': 'राहत नक्सा हेर्नुहोस्',
  'Community relief network · Sample map': 'समुदायिक राहत सञ्जाल · नमूना नक्सा',
  'Getting location…': 'स्थान प्राप्त गर्दै…',
  'Enable location for your live dot':
      'आफ्नो प्रत्यक्ष स्थान देखाउन स्थान सक्षम गर्नुहोस्',
  'Turn on location services for your live dot':
      'आफ्नो प्रत्यक्ष स्थानका लागि स्थान सेवा खोल्नुहोस्',
  'Currently needed': 'अहिले आवश्यक',
  'Recently picked up / help on way': 'भर्खरै उठाइयो / सहयोग बाटोमा',
  'Request closed': 'अनुरोध बन्द',
  'Nearby requests': 'नजिकका अनुरोधहरू',
  '{count} within 100 km': '{count} १०० किमीभित्र',
  'Approved requests shared by the community.':
      'समुदायले साझा गरेका स्वीकृत अनुरोधहरू।',
  'Could not load live requests. Pull to refresh.':
      'प्रत्यक्ष अनुरोधहरू लोड गर्न सकिएन। तानेर ताजा गर्नुहोस्।',
  'Allow location access to find requests within 100 km.':
      '१०० किमीभित्रका अनुरोधहरू खोज्न स्थान पहुँच अनुमति दिनुहोस्।',
  'There are no approved requests within 100 km of your location.':
      'तपाईंको स्थानबाट १०० किमीभित्र कुनै स्वीकृत अनुरोध छैन।',
  'Join now': 'अहिले सामेल हुनुहोस्',
  'Live public map marker': 'सार्वजनिक नक्सा चिन्ह',
  'The map uses an approximate location. Requester details are kept private.':
      'नक्सामा अनुमानित स्थान प्रयोग गरिन्छ। अनुरोधकर्ताको विवरण गोप्य राखिन्छ।',
  'Donation picked up': 'दान उठाइयो',
  'Help on the way': 'सहयोग बाटोमा',
  'Getting your location…': 'तपाईंको स्थान प्राप्त गर्दै…',
  'Enable location to show your live position':
      'आफ्नो प्रत्यक्ष स्थान देखाउन स्थान सक्षम गर्नुहोस्',
  'Destination route preview': 'गन्तव्य मार्ग पूर्वावलोकन',
  'Route to hub': 'हबसम्मको मार्ग',
  'Route to donor': 'दातासम्मको मार्ग',
  'Route to requested destination': 'अनुरोध गरिएको गन्तव्यसम्मको मार्ग',

  // My requests.
  'My Requests': 'मेरा अनुरोधहरू',
  'Requests you submit from this device will appear here.':
      'यो उपकरणबाट पेश गरिएका अनुरोधहरू यहाँ देखिनेछन्।',
  'No requests in this category.': 'यो श्रेणीमा कुनै अनुरोध छैन।',
  'YOUR DONATION': 'तपाईंको दान',
  'YOUR REQUEST': 'तपाईंको अनुरोध',
  'Community resource donation': 'समुदायिक स्रोत दान',
  'Transport manpower support': 'यातायात जनशक्ति सहयोग',
  'Human manpower support': 'मानवीय जनशक्ति सहयोग',
  'Resource assistance request': 'स्रोत सहायता अनुरोध',
  '{types} needed': '{types} आवश्यक छ',
  'Donation: {name}': 'दान: {name}',
  '{count} volunteers': '{count} स्वयंसेवक',
  'Resource details submitted': 'स्रोत विवरण पेश गरियो',
  'Location provided': 'स्थान दिइयो',
  'Recently': 'हालै',
  '{count} volunteers requested': '{count} स्वयंसेवक अनुरोध गरियो',

  // Request tracking.
  'Pickup code': 'उठाउने कोड',
  'Delivery code': 'पुर्‍याउने कोड',
  'Read this one-time code to the volunteer.':
      'यो एक-पटक कोड स्वयंसेवकलाई पढ्नुहोस्।',
  'Expires {time}': '{time} मा समाप्त हुन्छ',
  'Update pickup quantities': 'उठाउने परिमाण अद्यावधिक गर्नुहोस्',
  'Enter the number of kits you can provide. At least one item must remain.':
      'तपाईंले दिन सक्ने किट संख्या लेख्नुहोस्। कम्तीमा एक सामग्री रहनुपर्छ।',
  '{item} kits': '{item} किट',
  'Enter whole kit quantities within the approved amount.':
      'स्वीकृत परिमाणभित्र पूर्ण किट संख्या लेख्नुहोस्।',
  'Report a short delivery': 'कम सामग्री पुर्‍याएको जानकारी दिनुहोस्',
  'What was missing?': 'के गुमेको थियो?',
  'Add a short note about the missing items.':
      'गुमेका सामग्रीबारे छोटो टिप्पणी लेख्नुहोस्।',
  'Short delivery reported to the response team.':
      'कम सामग्री पुर्‍याएको जानकारी प्रतिक्रिया टोलीलाई दिइयो।',
  'Could not complete this action.': 'यो कार्य पूरा गर्न सकिएन।',
  'Actions': 'कार्यहरू',
  'Get pickup code': 'उठाउने कोड लिनुहोस्',
  'Get delivery code': 'पुर्‍याउने कोड लिनुहोस्',
  'Update donation quantities': 'दान परिमाण अद्यावधिक गर्नुहोस्',
  'Did the delivered items arrive as expected?':
      'पुर्‍याइएका सामग्रीहरू अपेक्षाअनुसार आए?',
  'Confirm full delivery': 'पूरा पुर्‍याइएको पुष्टि गर्नुहोस्',
  'Report missing items': 'गुमेका सामग्री जनाउनुहोस्',
  'Finding a match': 'मिलान खोज्दै',
  'Awaiting a match': 'मिलानको प्रतीक्षामा',
  'Awaiting delivery': 'पुर्‍याउने प्रतीक्षामा',
  'Donation shared': 'दान साझा गरियो',
  'Recipient matched': 'प्राप्तकर्ता मिलाइयो',
  'Pickup coordinated': 'उठाउने समन्वय भयो',
  'Waiting for pickup': 'उठाउने प्रतीक्षामा',
  'Received': 'प्राप्त भयो',
  'Track donation': 'दान ट्र्याक गर्नुहोस्',
  'Track request': 'अनुरोध ट्र्याक गर्नुहोस्',
  'Assigned volunteer location': 'तोकिएको स्वयंसेवकको स्थान',
  'Your relief journey': 'तपाईंको राहत यात्रा',
  'Loading tracking details from the server…':
      'सर्भरबाट ट्र्याकिङ विवरण लोड हुँदै…',
  'Tracking details are unavailable. Pull down to try again.':
      'ट्र्याकिङ विवरण उपलब्ध छैन। तानेर फेरि प्रयास गर्नुहोस्।',
  'Latest update': 'पछिल्लो अद्यावधिक',
  'Could not refresh tracking.': 'ट्र्याकिङ ताजा गर्न सकिएन।',
  'Loading volunteer location…': 'स्वयंसेवकको स्थान लोड हुँदै…',
  'A tracking token is unavailable for this request.':
      'यो अनुरोधका लागि ट्र्याकिङ टोकन उपलब्ध छैन।',
  'Could not load live location. Pull down to try again.':
      'प्रत्यक्ष स्थान लोड गर्न सकिएन। तानेर फेरि प्रयास गर्नुहोस्।',
  'Waiting for the assigned volunteer to share a live location.':
      'तोकिएको स्वयंसेवकले प्रत्यक्ष स्थान साझा गर्ने प्रतीक्षामा।',
  'A volunteer has not been assigned yet.': 'अझै कुनै स्वयंसेवक तोकिएको छैन।',
  '{count} assigned volunteers · updates every 15 seconds':
      '{count} तोकिएका स्वयंसेवक · प्रत्येक १५ सेकेन्डमा अद्यावधिक',
  'update time unavailable': 'अद्यावधिक समय उपलब्ध छैन',
  'updated {time}': '{time} मा अद्यावधिक',
  '{subject} fulfilled': '{subject} पूरा भयो',
  '{subject} pending': '{subject} पर्खाइमा छ',
  '{subject} matched': '{subject} मिलाइयो',
  '{subject} declined': '{subject} अस्वीकृत भयो',
  '{subject} cancelled': '{subject} रद्द भयो',
  '{subject} in progress': '{subject} प्रगतिमा छ',
  'The backend reports this {subject} is waiting for a volunteer match.':
      'यो {subject} स्वयंसेवक मिलानको प्रतीक्षामा छ।',
  'A volunteer has been assigned. Their live location appears above when sharing is active.':
      'स्वयंसेवक तोकिएको छ। स्थान साझा सक्रिय हुँदा उनीहरूको प्रत्यक्ष स्थान माथि देखिन्छ।',
  'The backend reports this {subject} is in progress.':
      'यो {subject} प्रगतिमा छ।',
  'The backend reports this {subject} is fulfilled.':
      'यो {subject} पूरा भएको छ।',
  'The backend reports this {subject} was declined.':
      'यो {subject} अस्वीकृत भएको छ।',
  'The backend reports this {subject} was cancelled.':
      'यो {subject} रद्द भएको छ।',
  'Current status: {status}.': 'हालको स्थिति: {status}।',

  // Location picker.
  'Use current location': 'हालको स्थान प्रयोग गर्नुहोस्',
  '© OpenStreetMap contributors': '© OpenStreetMap योगदानकर्ताहरू',
  'Getting your live location…': 'तपाईंको प्रत्यक्ष स्थान प्राप्त गर्दै…',
  'Enable location to start from your current position':
      'हालको स्थानबाट सुरु गर्न स्थान सक्षम गर्नुहोस्',
  'Turn on location services or tap the map to choose manually':
      'स्थान सेवा खोल्नुहोस् वा नक्सामा ट्याप गरेर म्यानुअल छान्नुहोस्',
  'Tap the map to choose a location': 'स्थान छान्न नक्सामा ट्याप गर्नुहोस्',
  'Selected location': 'छानिएको स्थान',
  'Use this location': 'यो स्थान प्रयोग गर्नुहोस्',
  'Location selected · Tap to change':
      'स्थान छानियो · परिवर्तन गर्न ट्याप गर्नुहोस्',
  'Live location · Tap to choose on map':
      'प्रत्यक्ष स्थान · नक्सामा छान्न ट्याप गर्नुहोस्',
  'Allow location · Tap to choose on map':
      'स्थान अनुमति दिनुहोस् · नक्सामा छान्न ट्याप गर्नुहोस्',
  'Turn on location · Tap to choose on map':
      'स्थान खोल्नुहोस् · नक्सामा छान्न ट्याप गर्नुहोस्',

  // Volunteer login and password reset.
  'Volunteer login': 'स्वयंसेवक लगइन',
  'Welcome back,\nvolunteer.': 'फेरि स्वागत छ,\nस्वयंसेवक।',
  'Email address': 'इमेल ठेगाना',
  'Password': 'पासवर्ड',
  'Enter your password': 'आफ्नो पासवर्ड लेख्नुहोस्',
  'Forgot password?': 'पासवर्ड बिर्सनुभयो?',
  'Log in': 'लगइन गर्नुहोस्',
  'Become a Volunteer': 'स्वयंसेवक बन्नुहोस्',
  'Unable to log in. Please try again.':
      'लगइन गर्न सकिएन। फेरि प्रयास गर्नुहोस्।',
  'Enter your email address first.': 'पहिले आफ्नो इमेल ठेगाना लेख्नुहोस्।',
  'Password updated. You can now log in.':
      'पासवर्ड अद्यावधिक भयो। अब लगइन गर्न सक्नुहुन्छ।',
  'Could not reset the password.': 'पासवर्ड रिसेट गर्न सकिएन।',
  'Verify your email': 'आफ्नो इमेल प्रमाणित गर्नुहोस्',
  'Enter the 6-digit code sent to {email}.':
      '{email} मा पठाइएको ६ अङ्कको कोड लेख्नुहोस्।',
  'Verification code': 'प्रमाणीकरण कोड',
  'Sending...': 'पठाउँदै...',
  'Resend code in {seconds}s': '{seconds} सेकेन्डमा कोड फेरि पठाउनुहोस्',
  'Resend code': 'कोड फेरि पठाउनुहोस्',
  'Enter the 6-digit code.': '६ अङ्कको कोड लेख्नुहोस्।',
  'Verify code': 'कोड प्रमाणित गर्नुहोस्',
  'Could not resend the code.': 'कोड फेरि पठाउन सकिएन।',
  'Could not verify the code.': 'कोड प्रमाणित गर्न सकिएन।',
  'Create a new password': 'नयाँ पासवर्ड बनाउनुहोस्',
  'New password': 'नयाँ पासवर्ड',
  '10+ characters with upper, lower, number and symbol':
      '१०+ अक्षर, ठूलो, सानो, संख्या र चिन्ह सहित',
  'Use 10 to 128 characters': '१० देखि १२८ अक्षर प्रयोग गर्नुहोस्',
  'Add uppercase, lowercase, number and symbol':
      'ठूलो अक्षर, सानो अक्षर, संख्या र चिन्ह थप्नुहोस्',
  'Confirm new password': 'नयाँ पासवर्ड पुष्टि गर्नुहोस्',
  'Passwords do not match': 'पासवर्डहरू मिलेनन्',
  'Update password': 'पासवर्ड अद्यावधिक गर्नुहोस्',
  'Enter a valid email address': 'मान्य इमेल ठेगाना लेख्नुहोस्',
  'Hide password': 'पासवर्ड लुकाउनुहोस्',
  'Show password': 'पासवर्ड देखाउनुहोस्',

  // Volunteer registration.
  'Create account': 'खाता बनाउनुहोस्',
  'A helping hand\nstarts with you.': 'सहयोगको हात\nतपाईंबाट सुरु हुन्छ।',
  'Full name': 'पूरा नाम',
  'Phone number': 'फोन नम्बर',
  '10-digit phone number': '१० अङ्कको फोन नम्बर',
  'Citizenship number': 'नागरिकता नम्बर',
  'Enter your citizenship number': 'आफ्नो नागरिकता नम्बर लेख्नुहोस्',
  'Enter your full name': 'आफ्नो पूरा नाम लेख्नुहोस्',
  'Name cannot start with a space': 'नाम स्पेसबाट सुरु हुन सक्दैन',
  'Use letters and spaces only': 'अक्षर र स्पेस मात्र प्रयोग गर्नुहोस्',
  'Enter at least one letter': 'कम्तीमा एक अक्षर लेख्नुहोस्',
  'Enter a 10-digit phone number': '१० अङ्कको फोन नम्बर लेख्नुहोस्',
  'Enter a valid citizenship number': 'मान्य नागरिकता नम्बर लेख्नुहोस्',
  'Upload document image': 'कागजातको तस्बिर अपलोड गर्नुहोस्',
  'JPG or PNG · up to 5 MB': 'JPG वा PNG · ५ MB सम्म',
  'Tap to replace image': 'तस्बिर बदल्न ट्याप गर्नुहोस्',
  'Remove document image': 'कागजातको तस्बिर हटाउनुहोस्',
  'Upload an image of your NID or Citizenship document.':
      'आफ्नो NID वा नागरिकता कागजातको तस्बिर अपलोड गर्नुहोस्।',
  'I agree to be a volunteer': 'म स्वयंसेवक बन्न सहमत छु',
  'Agree to be a volunteer to continue.':
      'जारी राख्न स्वयंसेवक बन्न सहमत हुनुहोस्।',
  'Additional roles': 'थप भूमिकाहरू',
  'Transport and Health Worker roles include Human Manpower by default. You may select either or both.':
      'यातायात र स्वास्थ्यकर्मी भूमिकामा पूर्वनिर्धारित रूपमा मानवीय जनशक्ति समावेश हुन्छ। तपाईं एउटा वा दुवै छान्न सक्नुहुन्छ।',
  'Driving license number': 'सवारी चालक अनुमतिपत्र नम्बर',
  'Enter your license number': 'आफ्नो अनुमतिपत्र नम्बर लेख्नुहोस्',
  'Enter your driving license number':
      'आफ्नो सवारी चालक अनुमतिपत्र नम्बर लेख्नुहोस्',
  'Driving license (required)': 'सवारी चालक अनुमतिपत्र (आवश्यक)',
  'Upload your driving license image.':
      'आफ्नो सवारी चालक अनुमतिपत्रको तस्बिर अपलोड गर्नुहोस्।',
  'Medical license number': 'चिकित्सक अनुमतिपत्र नम्बर',
  'Enter your medical license number':
      'आफ्नो चिकित्सक अनुमतिपत्र नम्बर लेख्नुहोस्',
  'Medical license (required)': 'चिकित्सक अनुमतिपत्र (आवश्यक)',
  'Upload your medical license image.':
      'आफ्नो चिकित्सक अनुमतिपत्रको तस्बिर अपलोड गर्नुहोस्।',
  'By joining, you agree to our Terms and ':
      'सामेल हुँदा, तपाईं हाम्रा सर्तहरू र ',
  'Privacy Policy': 'गोपनीयता नीति',
  'Email verified. Confirm your request to send the application for admin review.':
      'इमेल प्रमाणित भयो। प्रशासकीय समीक्षाका लागि आवेदन पठाउन अनुरोध पुष्टि गर्नुहोस्।',
  'Email verification code': 'इमेल प्रमाणीकरण कोड',
  'Enter the 6-digit code': '६ अङ्कको कोड लेख्नुहोस्',
  'Enter the 6-digit code from your email':
      'आफ्नो इमेलमा आएको ६ अङ्कको कोड लेख्नुहोस्',
  'Verify email': 'इमेल प्रमाणित गर्नुहोस्',
  'Confirm request': 'अनुरोध पुष्टि गर्नुहोस्',
  'NID/Citizenship (required)': 'NID/नागरिकता (आवश्यक)',
  'Choose a JPG or PNG image no larger than 5 MB.':
      '५ MB भन्दा ठूलो नहुने JPG वा PNG तस्बिर छान्नुहोस्।',
  'Choose an image no larger than 5 MB.':
      '५ MB भन्दा ठूलो नहुने तस्बिर छान्नुहोस्।',
  'Could not upload the {document} image.':
      '{document} तस्बिर अपलोड गर्न सकिएन।',
  'Complete all required fields.': 'सबै आवश्यक फाँटहरू पूरा गर्नुहोस्।',
  'Verification code sent to {email}.': '{email} मा प्रमाणीकरण कोड पठाइयो।',
  'Could not submit your application. Please try again.':
      'तपाईंको आवेदन पेश गर्न सकिएन। फेरि प्रयास गर्नुहोस्।',
  'NID/Citizenship': 'NID/नागरिकता',
  'driving license': 'सवारी चालक अनुमतिपत्र',
  'medical license': 'चिकित्सक अनुमतिपत्र',

  // Volunteer application status.
  'Application not approved': 'आवेदन स्वीकृत भएन',
  'Application approved': 'आवेदन स्वीकृत भयो',
  'Application pending': 'आवेदन पर्खाइमा छ',
  'Your application was not approved. You can update your details and submit a new application.':
      'तपाईंको आवेदन स्वीकृत भएन। विवरण अद्यावधिक गरेर नयाँ आवेदन पेश गर्न सक्नुहुन्छ।',
  'We sent a secure password setup link to {email}. Create and confirm your password from that link, then log in to open your volunteer dashboard.':
      'हामीले {email} मा सुरक्षित पासवर्ड सेटअप लिङ्क पठाएका छौं। त्यो लिङ्कबाट पासवर्ड बनाएर पुष्टि गर्नुहोस्, त्यसपछि लगइन गरेर स्वयंसेवक ड्यासबोर्ड खोल्नुहोस्।',
  'Your application has been sent to the admin team. We will keep checking for a decision.':
      'तपाईंको आवेदन प्रशासकीय टोलीलाई पठाइएको छ। हामी निर्णयको निरन्तर जाँच गर्नेछौं।',
  'Application status': 'आवेदन स्थिति',
  'REQUEST STATUS': 'अनुरोध स्थिति',
  'Application reference: {reference}': 'आवेदन सन्दर्भ: {reference}',
  'Sign up again': 'फेरि दर्ता गर्नुहोस्',
  'Go to log in': 'लगइनमा जानुहोस्',
  'Could not refresh your application status.':
      'तपाईंको आवेदन स्थिति ताजा गर्न सकिएन।',

  // Volunteer dashboard.
  'Volunteer hub': 'स्वयंसेवक केन्द्र',
  'Ready to make\na difference?': 'फरक पार्न\nतयार हुनुहुन्छ?',
  'View assigned task': 'तोकिएको काम हेर्नुहोस्',
  'Current task': 'हालको काम',
  'Community actions': 'समुदायिक कार्यहरू',
  'Request help': 'सहयोग माग्नुहोस्',
  'Opportunities near you': 'तपाईं नजिकका अवसरहरू',
  'View map': 'नक्सा हेर्नुहोस्',
  'No nearby requests right now.': 'अहिले नजिक कुनै अनुरोध छैन।',
  'Your roles: {roles}': 'तपाईंका भूमिकाहरू: {roles}',
  'No claimable task is available for this request right now.':
      'यो अनुरोधका लागि अहिले कुनै लिन सकिने काम उपलब्ध छैन।',
  'Enable location access to find requests within 100 km.':
      '१०० किमीभित्रका अनुरोधहरू खोज्न स्थान पहुँच अनुमति दिनुहोस्।',
  'Enable location access to find nearby offers.':
      'नजिकका अवसरहरू खोज्न स्थान पहुँच अनुमति दिनुहोस्।',
  'YOUR VOLUNTEER HUB': 'तपाईंको स्वयंसेवक केन्द्र',
  'MATCHED OPPORTUNITY': 'मिलाइएको अवसर',
  'Ready to help?\nWe’ll find a match.':
      'सहयोग गर्न तयार?\nहामी मिलान खोज्नेछौं।',
  'Deliver essential supplies.': 'अत्यावश्यक सामग्री पुर्‍याउनुहोस्।',
  'Collect a community donation.': 'समुदायिक दान संकलन गर्नुहोस्।',
  'Provide health support.': 'स्वास्थ्य सहयोग प्रदान गर्नुहोस्।',
  'Help transport supplies.': 'सामग्री ढुवानीमा सहयोग गर्नुहोस्।',
  'Support your community.': 'आफ्नो समुदायलाई सहयोग गर्नुहोस्।',
  'Your help can make a difference.': 'तपाईंको सहयोगले फरक पार्न सक्छ।',
  'New opportunities will appear here when a request matches your roles.':
      'तपाईंको भूमिकासँग मिल्ने अनुरोध आएपछि नयाँ अवसरहरू यहाँ देखिनेछन्।',
  'NEARBY REQUEST': 'नजिकको अनुरोध',
  'Approximate request location': 'अनुमानित अनुरोध स्थान',
  'Nearby': 'नजिक',
  '{distance} km away': '{distance} किमी टाढा',

  // Volunteer profile.
  'Volunteer profile': 'स्वयंसेवक प्रोफाइल',
  'Verified volunteer': 'प्रमाणित स्वयंसेवक',
  'Volunteer roles': 'स्वयंसेवक भूमिकाहरू',
  'Your impact': 'तपाईंको प्रभाव',
  'Completed': 'पूरा भयो',
  'Last 30 days': 'पछिल्ला ३० दिन',
  'Disputed': 'विवादित',
  'Log out': 'लगआउट गर्नुहोस्',
  'Logging out…': 'लगआउट हुँदै…',
  'Could not log out. Please try again.':
      'लगआउट गर्न सकिएन। फेरि प्रयास गर्नुहोस्।',

  // Volunteer assignment.
  'Could not load this opportunity.': 'यो अवसर लोड गर्न सकिएन।',
  'The route location is unavailable.': 'मार्गको स्थान उपलब्ध छैन।',
  'Turn on location services to load the route.':
      'मार्ग लोड गर्न स्थान सेवा खोल्नुहोस्।',
  'Allow location access to load the route.':
      'मार्ग लोड गर्न स्थान पहुँच अनुमति दिनुहोस्।',
  'Could not load the route from the server.': 'सर्भरबाट मार्ग लोड गर्न सकिएन।',
  'The server returned no route points.': 'सर्भरले कुनै मार्ग बिन्दु फर्काएन।',
  'Could not load route: {error}': 'मार्ग लोड गर्न सकिएन: {error}',
  'Could not accept this task.': 'यो काम स्वीकार गर्न सकिएन।',
  'Task accepted.': 'काम स्वीकार गरियो।',
  'Could not update task.': 'काम अद्यावधिक गर्न सकिएन।',
  'Enter the code from the requester.':
      'अनुरोधकर्ताबाट प्राप्त कोड लेख्नुहोस्।',
  'Pickup quantities changed': 'उठाउने परिमाण परिवर्तन भयो',
  'The donor updated the quantities. Confirm these items before pickup.':
      'दाताले परिमाण अद्यावधिक गरेका छन्। उठाउनुअघि यी सामग्री पुष्टि गर्नुहोस्।',
  'Review later': 'पछि हेर्नुहोस्',
  'Confirm quantities': 'परिमाण पुष्टि गर्नुहोस्',
  'That code is incorrect. {attempts} attempts remain.':
      'त्यो कोड गलत छ। {attempts} प्रयास बाँकी छन्।',
  'That code is incorrect. Try again.':
      'त्यो कोड गलत छ। फेरि प्रयास गर्नुहोस्।',
  'This code is locked. Ask for a new code.':
      'यो कोड लक भएको छ। नयाँ कोड माग्नुहोस्।',
  'This code expired. Ask for a new code.':
      'यो कोड समाप्त भयो। नयाँ कोड माग्नुहोस्।',
  'This code has already been used.': 'यो कोड पहिले नै प्रयोग भइसक्यो।',
  'The code has not been issued yet.': 'कोड अझै जारी भएको छैन।',
  'The code could not be verified.': 'कोड प्रमाणित गर्न सकिएन।',
  'Start task': 'काम सुरु गर्नुहोस्',
  'Confirm pickup with code': 'कोडसँग उठाइएको पुष्टि गर्नुहोस्',
  'Confirm hub pickup with code': 'कोडसँग हबबाट उठाइएको पुष्टि गर्नुहोस्',
  'Start delivery route': 'पुर्‍याउने मार्ग सुरु गर्नुहोस्',
  'Confirm delivery with code': 'कोडसँग पुर्‍याइएको पुष्टि गर्नुहोस्',
  'Confirm hub drop-off with code': 'कोडसँग हबमा पुर्‍याएको पुष्टि गर्नुहोस्',
  'Complete task': 'काम पूरा गर्नुहोस्',
  'Report a problem with these items': 'यी सामग्रीमा समस्या जनाउनुहोस्',
  'Report an issue': 'समस्या जनाउनुहोस्',
  'Issue type': 'समस्याको प्रकार',
  'Items do not match': 'सामग्रीहरू मिल्दैनन्',
  'Pickup cannot be completed': 'उठाउने कार्य पूरा गर्न सकिँदैन',
  'Describe the issue': 'समस्या वर्णन गर्नुहोस्',
  'Send report': 'प्रतिवेदन पठाउनुहोस्',
  'Describe the issue in 2 to 500 characters.':
      'समस्या २ देखि ५०० अक्षरमा वर्णन गर्नुहोस्।',
  'Could not report the issue.': 'समस्या जनाउन सकिएन।',
  'Issue reported. This task is back in the offer queue.':
      'समस्या जनाइयो। यो काम फेरि अवसर सूचीमा गएको छ।',
  'Assigned task': 'तोकिएको काम',
  'Volunteer opportunity': 'स्वयंसेवक अवसर',
  'Request details': 'अनुरोध विवरण',
  'Requester: {name}\n{phone}': 'अनुरोधकर्ता: {name}\n{phone}',
  'Request type: {type}': 'अनुरोध प्रकार: {type}',
  'Volunteer task: {task}': 'स्वयंसेवक काम: {task}',
  'Urgency: {urgency}': 'आवश्यकता: {urgency}',
  'Approved items: {items}': 'स्वीकृत सामग्री: {items}',
  'Loading the next route from the server…': 'सर्भरबाट अर्को मार्ग लोड हुँदै…',
  'Route preview is unavailable. Pull down to try again.':
      'मार्ग पूर्वावलोकन उपलब्ध छैन। तानेर फेरि प्रयास गर्नुहोस्।',
  'Destination location is unavailable for this request.':
      'यो अनुरोधको गन्तव्य स्थान उपलब्ध छैन।',
  'Joining…': 'सामेल हुँदै…',
  'Resource delivery': 'स्रोत पुर्‍याइएको',
  'Donation pickup': 'दान उठाउने',
  'Transport support': 'यातायात सहयोग',
  'Community manpower': 'समुदायिक जनशक्ति',
  'Volunteer assignment': 'स्वयंसेवक कार्य',
  'A little help.\nA big difference.': 'अलिकति सहयोग।\nठूलो फरक।',
  'Care that reaches\nthose who need it.':
      'आवश्यक पर्नेहरूसम्म\nपुग्ने हेरचाह।',
  'Help move support\nwhere it matters.':
      'सहयोग आवश्यक ठाउँमा\nपुर्‍याउन सहयोग गर्नुहोस्।',
  'A little warmth.\nA big difference.': 'अलिकति आत्मीयता।\nठूलो फरक।',
  'On the way to pickup': 'उठाउन जाँदै',
  'On the way to delivery': 'पुर्‍याउन जाँदै',
  'food supplies': 'खाद्यान्न',
  'drinking water': 'पिउने पानी',
  'medical supplies': 'चिकित्सा सामग्री',
  'temporary shelter': 'अस्थायी आश्रय',
  'clothing': 'लुगा',

  // Assigned task.
  'You are not assigned to any task currently.':
      'तपाईं अहिले कुनै काममा तोकिएको छैन।',
  'Could not load your assigned task.': 'तपाईंको तोकिएको काम लोड गर्न सकिएन।',

  // Terms.
  'Terms and Conditions': 'सर्तहरू र नीतिहरू',
  'Unable to load the terms and conditions.':
      'सर्तहरू र नीतिहरू लोड गर्न सकिएन।',

  // Voice assistant errors.
  'Microphone permission is required to record your answer.':
      'जवाफ रेकर्ड गर्न माइक्रोफोन अनुमति आवश्यक छ।',
  'Could not start recording. Check microphone permission.':
      'रेकर्डिङ सुरु गर्न सकिएन। माइक्रोफोन अनुमति जाँच्नुहोस्।',
  'The voice recording is empty.': 'आवाज रेकर्डिङ खाली छ।',
  'Could not process the recording. Check your connection.':
      'रेकर्डिङ प्रक्रिया गर्न सकिएन। इन्टरनेट जडान जाँच्नुहोस्।',
  'Could not prepare form suggestions. Try again.':
      'फारामका सुझावहरू तयार गर्न सकिएन। फेरि प्रयास गर्नुहोस्।',
  'Nepali voice playback failed.': 'नेपाली आवाज सुनाउन सकिएन।',

  // Request form validation.
  'Enter your name': 'आफ्नो नाम लेख्नुहोस्',
  'Name must be 120 characters or fewer': 'नाम १२० अक्षर वा कम हुनुपर्छ',
  'Remove resource': 'स्रोत हटाउनुहोस्',
  'Remove assistance type': 'सहायता प्रकार हटाउनुहोस्',
  'Choose a location for the request.': 'अनुरोधका लागि स्थान छान्नुहोस्।',
  'The current API supports one assistance type per request. Select one type to continue.':
      'हालको API ले एक अनुरोधमा एक सहायता प्रकार मात्र समर्थन गर्छ। जारी राख्न एक प्रकार छान्नुहोस्।',
  'Enter a valid number': 'मान्य संख्या लेख्नुहोस्',
  'Enter a valid number of people': 'व्यक्तिको मान्य संख्या लेख्नुहोस्',
  'Human Assistance type': 'मानवीय सहायता प्रकार',
  'Select a type': 'प्रकार छान्नुहोस्',
};
