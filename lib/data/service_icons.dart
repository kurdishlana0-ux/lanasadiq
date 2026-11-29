import 'package:flutter/material.dart';

String serviceEmoji(String name) {
  switch (name.toLowerCase()) {
    case 'haircut':
      return '✂️';
    case 'hair styling':
      return '💇';
    case 'beard trim':
      return '🧔';
    case 'shaving':
      return '🪒';
    case 'skin care':
    case 'skincare':
      return '🧖';
    case 'pedicure':
      return '🦶';
    case 'hair treatment (keratin)':
      return '💆';
    case 'hair wash':
      return '🚿';
    case 'makeup':
      return '💄';
    case 'hair coloring':
      return '🎨';
    case 'manicure':
      return '💅';
    case 'general consultation':
    case 'general checkup':
      return '🩺';
    case 'dermatology':
      return '🧴';
    case 'pediatrics':
      return '👶';
    case 'dental check-up':
    case 'dental care':
      return '🦷';
    case 'eye exam':
      return '👁️';
    case 'blood test':
      return '🩸';
    case 'vaccination':
      return '💉';
    case 'workout':
      return '🏋️';
    case 'pilates':
      return '🤸';
    case 'yoga':
      return '🧘';
    case 'swimming':
      return '🏊';
    case 'cardio':
      return '🏃';
    default:
      return '⭐';
  }
}

IconData serviceIcon(String name) {
  switch (name.toLowerCase()) {
    case 'haircut':
      return Icons.content_cut;
    case 'manicure':
      return Icons.pan_tool;
    case 'skin care':
      return Icons.spa;
    case 'yoga':
      return Icons.self_improvement;
    default:
      return Icons.design_services_outlined;
  }
}