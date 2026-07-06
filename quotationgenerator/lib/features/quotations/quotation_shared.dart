import 'package:flutter/material.dart';

import '../../data/database/app_database.dart';
import '../../shared/widgets/common.dart';

Color quotationStatusColor(QuotationStatus status) => switch (status) {
      QuotationStatus.draft => const Color(0xFF6B6B76),
      QuotationStatus.sent => const Color(0xFF1565C0),
      QuotationStatus.approved => const Color(0xFF2E7D32),
      QuotationStatus.rejected => const Color(0xFFC62828),
      QuotationStatus.cancelled => const Color(0xFF8D6E63),
    };

String quotationStatusLabel(QuotationStatus status) =>
    status.name[0].toUpperCase() + status.name.substring(1);

Widget quotationStatusChip(QuotationStatus status) => StatusChip(
      label: quotationStatusLabel(status),
      color: quotationStatusColor(status),
    );
