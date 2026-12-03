import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../core/app_language.dart';

class RequestSummaryData {
  const RequestSummaryData({
    required this.id,
    required this.kind,
    required this.itemTypes,
    required this.quantities,
    required this.donationName,
    required this.volunteers,
    required this.district,
    required this.createdAt,
    required this.rawStatus,
    required this.isDonation,
    this.trackingToken,
    this.requestKind,
    this.serverStatus,
    this.trackingTitleOverride,
    this.requestSummaryOverride,
    this.statusOverride,
  });

  final String id;
  final String kind;
  final List<String> itemTypes;
  final String quantities;
  final String? donationName;
  final int? volunteers;
  final String district;
  final DateTime? createdAt;
  final String rawStatus;
  final bool isDonation;
  final String? trackingToken;
  final String? requestKind;
  final String? serverStatus;
  final String? trackingTitleOverride;
  final String? requestSummaryOverride;
  final String? statusOverride;

  factory RequestSummaryData.fromSavedSubmission(
    Map<String, dynamic> record,
  ) {
    final kind = '${record['kind'] ?? ''}';
    final items = (record['items'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    final itemTypes = items
        .map((item) => '${item['item_type'] ?? ''}')
        .where((value) => value.isNotEmpty)
        .toList();
    final quantities = items
        .map((item) {
          final qty = item['qty'] ?? item['requested_qty'] ?? '';
          final unit = '${item['unit'] ?? ''}'.trim();
          return '$qty${unit.isEmpty ? '' : ' $unit'}';
        })
        .where((value) => value.isNotEmpty)
        .join(', ');
    final note = '${record['notes'] ?? ''}';
    final donationName =
        RegExp(r'Resource: ([^\n—]+)').firstMatch(note)?.group(1)?.trim();
    final rawVolunteers = record['volunteers_needed'];
    final volunteers = rawVolunteers is num
        ? rawVolunteers.toInt()
        : int.tryParse('${rawVolunteers ?? ''}');
    final createdAt =
        DateTime.tryParse('${record['created_at'] ?? ''}')?.toLocal();
    return RequestSummaryData(
      id: '${record['public_ref'] ?? 'Request'}',
      kind: kind,
      itemTypes: itemTypes,
      quantities: quantities,
      donationName: donationName,
      volunteers: volunteers,
      district: '${record['district'] ?? ''}'.trim(),
      createdAt: createdAt,
      rawStatus: '${record['status'] ?? 'pending_admin_review'}',
      isDonation: kind == 'donation_offer',
      trackingToken: record['tracking_token']?.toString(),
      requestKind: kind,
      serverStatus: '${record['status'] ?? 'pending_admin_review'}',
    );
  }

  RequestSummaryData copyWith({
    String? status,
    String? serverStatus,
    String? requestSummary,
    String? trackingTitle,
  }) =>
      RequestSummaryData(
        id: id,
        kind: kind,
        itemTypes: itemTypes,
        quantities: quantities,
        donationName: donationName,
        volunteers: volunteers,
        district: district,
        createdAt: createdAt,
        rawStatus: serverStatus ?? rawStatus,
        isDonation: isDonation,
        trackingToken: trackingToken,
        requestKind: requestKind,
        serverStatus: serverStatus ?? this.serverStatus,
        trackingTitleOverride: trackingTitle ?? trackingTitleOverride,
        requestSummaryOverride: requestSummary ?? requestSummaryOverride,
        statusOverride: status ?? statusOverride,
      );

  String get title {
    final types = itemTypes.map(_itemTypeLabel).toList();
    return switch (kind) {
      'donation_offer' => donationName?.isNotEmpty == true
          ? appTextArgs('Donation: {name}', {'name': donationName!})
          : appText('Community resource donation'),
      'healthcare_request' => appText('Health worker support'),
      'transport_request' => appText('Transport manpower support'),
      'manpower_request' => appText('Human manpower support'),
      _ => types.isEmpty
          ? appText('Resource assistance request')
          : appTextArgs('{types} needed', {'types': types.join(', ')}),
    };
  }

  String get trackingTitle => trackingTitleOverride ?? title;

  String get _amount {
    if (volunteers != null) {
      return appTextArgs('{count} volunteers', {'count': '$volunteers'});
    }
    if (quantities.isEmpty) return appText('Resource details submitted');
    return quantities;
  }

  String get location {
    final place = district.isEmpty ? appText('Location provided') : district;
    return place;
  }

  String get amountAndLocation => '$_amount · $location';

  String get submittedAt => createdAt == null
      ? appText('Recently')
      : DateFormat('d MMM yyyy, HH:mm').format(createdAt!);

  String get referenceLine => appTextArgs(
        'Submitted {date}',
        {'date': submittedAt},
      );

  String get requestSummary =>
      requestSummaryOverride ??
      (volunteers != null
          ? appTextArgs('{count} volunteers requested', {
              'count': '$volunteers',
            })
          : quantities.isEmpty
              ? title
              : quantities);

  String get status => statusOverride ?? _displayStatus(rawStatus);

  String get reference => '$id · $referenceLine';

  Color get statusColor => switch (status) {
        'Matched' => appNavy,
        'In progress' => appNavy,
        'Pending' => const Color(0xFF9A7400),
        'Fulfilled' => const Color(0xFF159B68),
        _ => const Color(0xFFB42318),
      };
}

String _itemTypeLabel(String type) => switch (type) {
      'food' => appText('Food'),
      'drinking_water' => appText('Drinking water'),
      'medical_supplies' => appText('Medicine'),
      'cloth' => appText('Clothing'),
      'temp_shelter' => appText('Temporary shelter'),
      _ => type.replaceAll('_', ' '),
    };

String _displayStatus(String raw) => switch (raw) {
      'pending_admin_review' => 'Pending',
      'approved' || 'awaiting_assignment' || 'assigned' => 'Matched',
      'in_progress' || 'partially_fulfilled' => 'In progress',
      'fulfilled' => 'Fulfilled',
      'declined' => 'Declined',
      'cancelled' => 'Cancelled',
      _ => 'Pending',
    };
