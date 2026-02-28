/// Mood options for check-in (matches check-in UI).
enum Mood {
  good,
  okay,
  struggling,
  urgent,
}

/// Tone options for support message style.
enum Tone {
  friendly,
  caring,
  direct,
}

/// Local support messages: one list per (mood × tone).
/// Keys: "${mood.name}_${tone.name}" e.g. "good_friendly", "struggling_caring".
Map<String, List<String>> get supportMessages => {
      // good × friendly
      'good_friendly': [
        'Love seeing you in a good mood! Keep that energy going.',
        'Today seems bright for you. Want to share it with someone?',
        'So glad you\'re feeling good. Spread a little of that around.',
      ],
      // good × caring
      'good_caring': [
        'It\'s wonderful that you\'re in a good place today.',
        'You deserve to feel this way. Hold onto it.',
        'Thanks for checking in. We\'re here whenever you need.',
      ],
      // good × direct
      'good_direct': [
        'Good to hear. Stay connected with people who matter.',
        'Positive mood noted. Consider reaching out to a friend today.',
        'Keep it up. Small check-ins help maintain this.',
      ],
      // okay × friendly
      'okay_friendly': [
        'It\'s okay to have neutral days. Maybe check in with a friend?',
        'Not bad, not great — still progress.',
        'Neutral is fine. A quick message to someone could brighten both of you.',
      ],
      // okay × caring
      'okay_caring': [
        'Some days are just in-between. That\'s valid.',
        'You\'re still showing up. That matters.',
        'It\'s okay to feel okay. We\'re here if it shifts.',
      ],
      // okay × direct
      'okay_direct': [
        'Neutral day. Consider one small connection.',
        'Okay is okay. Stay aware of how you feel later.',
        'No pressure. A quick check-in with someone might help.',
      ],
      // struggling × friendly
      'struggling_friendly': [
        'I\'m really glad you checked in. You don\'t have to handle this alone.',
        'It might help to send a quick message to someone you trust.',
        'Rough patches happen. Reaching out is a strong move.',
      ],
      // struggling × caring
      'struggling_caring': [
        'Thank you for sharing. You matter, and support is here.',
        'It\'s brave to name that you\'re struggling. You\'re not alone.',
        'We care. Consider telling one person you trust how you feel.',
      ],
      // struggling × direct
      'struggling_direct': [
        'Reach out to a trusted contact soon. You don\'t have to do this alone.',
        'Struggling is real. One message to someone who gets it can help.',
        'Support matters now. Pick one person and check in.',
      ],
      // urgent × friendly
      'urgent_friendly': [
        'Consider reaching out to your trusted contact right now.',
        'You matter. Support is important in moments like this.',
        'No need to wait — your people want to be there for you.',
      ],
      // urgent × caring
      'urgent_caring': [
        'Please reach out to someone you trust as soon as you can.',
        'You matter. In hard moments, connection can make a difference.',
        'We\'re glad you\'re here. Let someone close know you need support.',
      ],
      // urgent × direct
      'urgent_direct': [
        'Contact your trusted person now. Don\'t wait.',
        'This is a time to lean on support. Reach out immediately.',
        'Your safety and wellbeing matter. Connect with someone you trust right away.',
      ],
    };
