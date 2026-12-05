import 'dart:async';
import 'dart:io';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../core/app_colors.dart';
import '../core/app_language.dart';
import '../core/voice_speech_config.dart';
import '../core/voice_transcription_config.dart';

class FormAssistantButton extends StatelessWidget {
  const FormAssistantButton({
    super.key,
    required this.formType,
    required this.onApply,
    required this.onChooseLocation,
    required this.validateFields,
    required this.confirmationDetails,
    required this.onComplete,
    this.locationLabel,
    this.initialLocation,
  });

  final String formType;
  final ValueChanged<Map<String, dynamic>> onApply;
  final Future<String?> Function(LatLng location) onChooseLocation;
  final List<String> Function() validateFields;
  final Map<String, String> Function() confirmationDetails;
  final Future<void> Function() onComplete;
  final String? locationLabel;
  final LatLng? initialLocation;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => _FormAssistantDialog(
              formType: formType,
              onApply: onApply,
              onChooseLocation: onChooseLocation,
              validateFields: validateFields,
              confirmationDetails: confirmationDetails,
              onComplete: onComplete,
              locationLabel: locationLabel,
              initialLocation: initialLocation,
            ),
          ),
          icon: const Icon(Icons.mic_rounded, color: appTeal),
          label: Text(appText('Voice AI help')),
        ),
      );
}

class _FormAssistantDialog extends StatefulWidget {
  const _FormAssistantDialog({
    required this.formType,
    required this.onApply,
    required this.onChooseLocation,
    required this.validateFields,
    required this.confirmationDetails,
    required this.onComplete,
    this.locationLabel,
    this.initialLocation,
  });

  final String formType;
  final ValueChanged<Map<String, dynamic>> onApply;
  final Future<String?> Function(LatLng location) onChooseLocation;
  final List<String> Function() validateFields;
  final Map<String, String> Function() confirmationDetails;
  final Future<void> Function() onComplete;
  final String? locationLabel;
  final LatLng? initialLocation;

  @override
  State<_FormAssistantDialog> createState() => _FormAssistantDialogState();
}

class _FormAssistantDialogState extends State<_FormAssistantDialog> {
  final _recorder = AudioRecorder();
  final _tts = FlutterTts();
  final List<Map<String, String>> _conversation = [];
  bool _loading = false;
  bool _listening = false;
  bool _speaking = false;
  String? _error;
  String? _selectedLocationLabel;
  LatLng? _pickedLocation;
  List<String> _incompleteFields = [];
  bool _awaitingConfirmation = false;
  String? _selectedItemCategory;
  Object? _selectedItemQuantity;

  @override
  void initState() {
    super.initState();
    _selectedLocationLabel = widget.locationLabel;
    _pickedLocation = widget.initialLocation;
    _incompleteFields = _fieldOrder();
    if (_selectedLocationLabel != null) _incompleteFields.remove('Location');
    final firstQuestion = appText(_questionForField('requester_name'));
    _conversation.add({'role': 'assistant', 'content': firstQuestion});
    unawaited(_speak(firstQuestion));
  }

  @override
  void dispose() {
    unawaited(_recorder.dispose());
    unawaited(_tts.stop());
    unawaited(VoiceSpeechConfig.stop());
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_listening) {
      await _stopAndFillForm();
      return;
    }
    setState(() {
      _error = null;
    });
    try {
      if (!await _recorder.hasPermission()) {
        throw StateError(
            'Microphone permission is required to record your answer.');
      }
      await VoiceSpeechConfig.stop();
      await _tts.stop();
      final directory = await getTemporaryDirectory();
      final audioPath =
          '${directory.path}${Platform.pathSeparator}voice_answer.m4a';
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: audioPath,
      );
      if (mounted) setState(() => _listening = true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _listening = false;
          _error = _errorMessage(
              error, 'Could not start recording. Check microphone permission.');
        });
      }
    }
  }

  Future<void> _stopAndFillForm() async {
    setState(() {
      _listening = false;
      _loading = true;
      _error = null;
    });
    String? audioPath;
    String? recognizedText;
    try {
      audioPath = await _recorder.stop();
      if (audioPath == null) throw StateError('The voice recording is empty.');
      recognizedText =
          await VoiceTranscriptionConfig.transcribe(File(audioPath));
      if (!mounted) return;
      setState(() {
        _conversation.add({'role': 'user', 'content': recognizedText!});
      });
      await _fillCurrentField(recognizedText!);
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _errorMessage(
              error, 'Could not process the recording. Check your connection.');
        });
      }
    } finally {
      if (audioPath != null) {
        try {
          await File(audioPath).delete();
        } catch (_) {}
      }
    }
  }

  List<String> _fieldOrder() {
    if (widget.formType == 'health') {
      return [
        'requester_name',
        'requester_phone',
        'affected_people',
        'assistance_type',
        'volunteers_needed',
        'Location',
      ];
    }
    if (widget.formType == 'donation_offer') {
      return [
        'requester_name',
        'requester_phone',
        'item_category',
        'quantity',
        'Location',
      ];
    }
    return [
      'requester_name',
      'requester_phone',
      'affected_people',
      'item_category',
      'quantity',
      'Location',
    ];
  }

  Future<void> _fillCurrentField(String transcript) async {
    if (_incompleteFields.isEmpty || _incompleteFields.first == 'Location') {
      return;
    }
    final field = _incompleteFields.first;
    final answer = _answerForField(field, transcript);
    if (answer != null && answer.isNotEmpty) widget.onApply(answer);
    setState(() {
      _loading = false;
      _error = null;
      _incompleteFields.remove(field);
    });
    if (_incompleteFields.isEmpty) {
      await _validateFormAndAsk();
    } else {
      await _askNextField();
    }
  }

  Map<String, dynamic>? _answerForField(String field, String transcript) {
    switch (field) {
      case 'requester_name':
        final name = transcript.trim().replaceFirst(
          RegExp(r'^(my name is|i am|i.m|mero naam|मेरो नाम)\s*', caseSensitive: false),
          '',
        );
        return {'requester_name': name};
      case 'requester_phone':
        final digits = RegExp(r'\d+')
            .allMatches(_asciiDigits(transcript))
            .map((match) => match.group(0)!)
            .join();
        final phone = digits.startsWith('977') && digits.length == 13
            ? '+$digits'
            : digits.isEmpty
                ? transcript.trim()
                : digits;
        return {'requester_phone': phone};
      case 'affected_people':
        return {'affected_people': _parseNumber(transcript) ?? transcript.trim()};
      case 'assistance_type':
        return {'assistance_type': _matchChoice('health', transcript)};
      case 'volunteers_needed':
        return {'volunteers_needed': _parseNumber(transcript) ?? transcript.trim()};
      case 'item_category':
        _selectedItemCategory = _matchChoice(widget.formType, transcript);
        return {
          'items': [
            {'category': _selectedItemCategory, 'quantity': _selectedItemQuantity},
          ],
        };
      case 'quantity':
        _selectedItemQuantity = _parseNumber(transcript) ?? transcript.trim();
        return {
          'items': [
            {'category': _selectedItemCategory, 'quantity': _selectedItemQuantity},
          ],
        };
      default:
        return null;
    }
  }

  String _asciiDigits(String text) {
    const digits = <String, String>{
      '०': '0', '१': '1', '२': '2', '३': '3', '४': '4',
      '५': '5', '६': '6', '७': '7', '८': '8', '९': '9',
    };
    var result = text;
    for (final entry in digits.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result;
  }

  int? _parseNumber(String text) {
    final normalized = _asciiDigits(text);
    final digitText = RegExp(r'\d+').firstMatch(normalized)?.group(0);
    if (digitText != null) return int.tryParse(digitText);
    const values = <String, int>{
      'zero': 0, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5,
      'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10,
      'eleven': 11, 'twelve': 12, 'thirteen': 13, 'fourteen': 14,
      'fifteen': 15, 'sixteen': 16, 'seventeen': 17, 'eighteen': 18,
      'nineteen': 19, 'twenty': 20, 'thirty': 30, 'forty': 40,
      'fifty': 50, 'sixty': 60, 'seventy': 70, 'eighty': 80, 'ninety': 90,
      'एक': 1, 'दुई': 2, 'दुइ': 2, 'तीन': 3, 'चार': 4, 'पाँच': 5,
      'पाच': 5, 'छ': 6, 'सात': 7, 'आठ': 8, 'नौ': 9, 'दस': 10, 'दश': 10,
      'बीस': 20, 'तीस': 30, 'चालीस': 40, 'पचास': 50, 'साठी': 60,
      'सत्तरी': 70, 'असी': 80, 'नब्बे': 90,
    };
    var total = 0;
    var found = false;
    for (final word in normalized.toLowerCase().split(RegExp(r'[\s,.-]+'))) {
      final value = values[word];
      if (value != null) {
        total += value;
        found = true;
      }
    }
    return found ? total : null;
  }

  String? _matchChoice(String formType, String transcript) {
    const aliases = <String, List<String>>{
      'Food': ['food', 'khana', 'खाना', 'खाद्य'],
      'Drinking Water': ['drinking water', 'water', 'pani', 'पानी', 'पिउने पानी'],
      'Medicine': ['medicine', 'medical', 'औषधि', 'औषध'],
      'Clothing': ['clothing', 'clothes', 'कपडा', 'लुगा'],
      'Temporary Shelter': ['temporary shelter', 'shelter', 'आश्रय', 'अस्थायी'],
      'Health Worker': ['health worker', 'doctor', 'nurse', 'स्वास्थ्यकर्मी', 'डाक्टर'],
      'Transport Manpower': ['transport', 'driver', 'यातायात', 'चालक'],
      'Human Manpower': ['human manpower', 'manpower', 'helper', 'मानवीय जनशक्ति', 'सहयोगी'],
    };
    final input = transcript.toLowerCase();
    String? category;
    for (final option in aliases.entries) {
      if (option.value.any(input.contains)) {
        category = option.key;
        break;
      }
    }
    if (formType == 'health') {
      return const ['Health Worker', 'Transport Manpower', 'Human Manpower']
              .contains(category)
          ? category
          : null;
    }
    if (formType == 'donation_offer') {
      return switch (category) {
        'Food' => 'Food supplies',
        'Drinking Water' => 'Drinking water',
        'Medicine' => 'Medicine',
        'Clothing' => 'Clothing',
        'Temporary Shelter' => 'Temporary shelter',
        _ => null,
      };
    }
    return const ['Food', 'Drinking Water', 'Medicine', 'Clothing', 'Temporary Shelter']
            .contains(category)
        ? category
        : null;
  }

  Future<void> _askNextField() async {
    if (_incompleteFields.isEmpty) {
      await _validateFormAndAsk();
      return;
    }
    if (_incompleteFields.first == 'Location') return;
    final question = appText(_questionForField(_incompleteFields.first));
    setState(() => _conversation.add({'role': 'assistant', 'content': question}));
    await _speak(question);
  }

  Future<void> _validateFormAndAsk() async {
    final invalid = widget.validateFields().toSet().toList();
    if (invalid.isEmpty) {
      setState(() {
        _incompleteFields.clear();
        _awaitingConfirmation = true;
      });
      return;
    }
    setState(() {
      _incompleteFields = invalid;
      _awaitingConfirmation = false;
    });
    await _askNextField();
  }

  Future<void> _confirmAndSubmit() async {
    if (widget.validateFields().isNotEmpty) {
      await _validateFormAndAsk();
      return;
    }
    Navigator.of(context).pop();
    await widget.onComplete();
  }

  Future<void> _editDetails() async {
    final fields = _fieldOrder();
    setState(() {
      _awaitingConfirmation = false;
      _incompleteFields = fields;
    });
    await _askNextField();
  }

  bool get _showLocationPicker =>
      _incompleteFields.isNotEmpty && _incompleteFields.first == 'Location';

  String _questionForField(String field) {
    switch (field) {
      case 'requester_name':
        return 'What is your full name?';
      case 'requester_phone':
        return 'What phone number can responders reach you at?';
      case 'affected_people':
        return 'How many people are affected?';
      case 'assistance_type':
        return 'What type of assistance do you need?';
      case 'volunteers_needed':
        return 'How many volunteers are needed?';
      case 'item_category':
        return widget.formType == 'donation_offer'
            ? 'What resource do you want to donate?'
            : 'What resource do you need?';
      case 'quantity':
        return widget.formType == 'donation_offer'
            ? 'How many kits are available to donate?'
            : 'How many kits do you need?';
      case 'Location':
        return 'Choose the required location on the map in this window.';
      default:
        return '';
    }
  }

  Future<void> _chooseLocation() async {
    final selected = _pickedLocation;
    if (selected == null) return;
    final label = await widget.onChooseLocation(selected);
    if (!mounted || label == null) return;
    setState(() {
      _selectedLocationLabel = label;
      _error = null;
      _incompleteFields.remove('Location');
    });
    await _validateFormAndAsk();
  }

  Future<void> _speak(String text) async {
    if (mounted) setState(() => _speaking = true);
    try {
      await VoiceSpeechConfig.speak(text);
    } catch (_) {
      // Keep a device TTS fallback if the hosted voice service is unavailable.
      try {
        await _tts.setLanguage('ne-NP');
        await _tts.setSpeechRate(0.45);
        await _tts.awaitSpeakCompletion(true);
        await _tts.speak(text);
      } catch (_) {
        // TTS is optional; keep the on-screen prompt and voice form usable.
      }
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  String _errorMessage(Object error, String fallback) {
    if (error is StateError ||
        error is HttpException ||
        error is FormatException) {
      return error.toString().replaceFirst('Bad state: ', '');
    }
    return fallback;
  }

  Widget _conversationBubble(Map<String, String> turn) {
    final isAssistant = turn['role'] == 'assistant';
    return Align(
      alignment: isAssistant ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: isAssistant
              ? const Color(0xFFEAF1F4)
              : appTeal.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(turn['content'] ?? ''),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(appText('Voice AI help')),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_awaitingConfirmation) ...[
                  Text(appText('Review your details and confirm to submit.')),
                  const SizedBox(height: 10),
                  ...widget.confirmationDetails().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('${appText(entry.key)}: ${entry.value}'),
                    ),
                  ),
                ] else if (_showLocationPicker) ...[
                  Text(appText('Tap the map to choose a location')),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 230,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: _pickedLocation ??
                              const LatLng(27.7172, 85.3240),
                          initialZoom: 13,
                          onTap: (_, point) =>
                              setState(() => _pickedLocation = point),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'np.sahayogi.sahayogi_mobile',
                            maxZoom: 19,
                          ),
                          if (_pickedLocation case final point?)
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: point,
                                  width: 42,
                                  height: 42,
                                  child: const Icon(
                                    Icons.location_pin,
                                    color: Color(0xFFE53935),
                                    size: 40,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (_pickedLocation != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${_pickedLocation!.latitude.toStringAsFixed(5)}, ${_pickedLocation!.longitude.toStringAsFixed(5)}',
                        style: const TextStyle(color: appMuted, fontSize: 12),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _loading || _pickedLocation == null
                          ? null
                          : _chooseLocation,
                      icon: const Icon(Icons.location_on_outlined),
                      label: Text(appText('Use this location')),
                    ),
                  ),
                ],
                ..._conversation.map(_conversationBubble),
                const SizedBox(height: 8),
                if (!_showLocationPicker && !_awaitingConfirmation)
                  Center(
                    child: FilledButton.icon(
                      onPressed: _loading || _speaking ? null : _toggleRecording,
                      icon: Icon(
                        _speaking
                            ? Icons.volume_up_rounded
                            : _listening
                                ? Icons.stop_rounded
                                : Icons.mic_rounded,
                      ),
                      label: Text(appText(
                        _speaking
                            ? 'Speaking…'
                            : _listening
                                ? 'Stop and send'
                                : 'Record answer',
                      )),
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            _listening ? Colors.redAccent : appTeal,
                      ),
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(appText(_error!),
                      style: const TextStyle(color: Colors.redAccent)),
                ],
                if (_loading) ...[
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
        actions: [
          if (_awaitingConfirmation) ...[
            TextButton(
              onPressed: _loading ? null : _editDetails,
              child: Text(appText('Edit details')),
            ),
            FilledButton(
              onPressed: _loading ? null : _confirmAndSubmit,
              child: Text(appText('Confirm and submit')),
            ),
          ] else
            TextButton(
              onPressed: _loading || _listening
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(appText('Cancel')),
            ),
          if (_error != null)
            FilledButton(
              onPressed: _loading ? null : _toggleRecording,
              child: Text(appText('Try again')),
            ),
        ],
      );
}
