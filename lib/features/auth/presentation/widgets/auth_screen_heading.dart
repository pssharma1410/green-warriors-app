import 'package:flutter/material.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';

class AuthScreenHeading extends StatelessWidget {
  const AuthScreenHeading({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: 28,
            height: 1.16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 5,
          width: 76,
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
        ),
      ],
    );
  }
}
