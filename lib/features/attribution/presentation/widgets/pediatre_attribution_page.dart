import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'attribution_requests_widget.dart';
import 'test_pediatre_widget.dart';

class PediatreAttributionPage extends ConsumerWidget {
  const PediatreAttributionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Widget de test (temporaire)
          const TestPediatreWidget(),
          
          // Widget des demandes d'attribution
          const AttributionRequestsWidget(),
        ],
      ),
    );
  }
}
