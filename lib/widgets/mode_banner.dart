import 'package:flutter/material.dart';

class ModeBanner extends StatelessWidget {
  const ModeBanner({
    super.key,
    required this.live,
  });

  final bool live;

  @override
  Widget build(BuildContext context) {
    final color = live ? Colors.green : Colors.orange;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      color: color.withValues(alpha: 0.18),
      child: Text(
        live
            ? 'MODO SUPABASE: Auth + PostgreSQL + RLS'
            : 'MODO DEMO: CRUD en memoria; API/mapa pueden ser reales',
        style: TextStyle(
          color: live ? Colors.green.shade800 : Colors.orange.shade900,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
