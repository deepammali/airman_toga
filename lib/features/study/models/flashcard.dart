/// Model for a study flashcard — front (question) and back (answer).
class Flashcard {
  final String id;
  final String front;
  final String back;
  final String subjectId;

  const Flashcard({
    required this.id,
    required this.front,
    required this.back,
    required this.subjectId,
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) => Flashcard(
        id: json['id'] as String,
        front: json['front'] as String,
        back: json['back'] as String,
        subjectId: json['subject_id'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'front': front,
        'back': back,
        'subject_id': subjectId,
      };
}

/// Aviation-domain flashcard bank — ~8 cards per subject.
final Map<String, List<Flashcard>> mockFlashcardBank = {
  'sub_met': const [
    Flashcard(id: 'fc_met_1', front: 'What is QNH?', back: 'QNH is the pressure setting that gives altitude above Mean Sea Level (AMSL) on the altimeter.', subjectId: 'sub_met'),
    Flashcard(id: 'fc_met_2', front: 'What does CAVOK mean?', back: 'Ceiling And Visibility OK — visibility ≥10 km, no cloud below 5000 ft, no Cb, no significant weather.', subjectId: 'sub_met'),
    Flashcard(id: 'fc_met_3', front: 'ISA sea-level conditions?', back: 'Temperature: 15°C\nPressure: 1013.25 hPa\nDensity: 1.225 kg/m³\nLapse rate: ~2°C / 1000 ft', subjectId: 'sub_met'),
    Flashcard(id: 'fc_met_4', front: 'What causes wind?', back: 'Pressure gradient force — wind flows from high pressure to low pressure. Coriolis effect deflects it right (NH) / left (SH).', subjectId: 'sub_met'),
    Flashcard(id: 'fc_met_5', front: 'What is a TAF?', back: 'Terminal Aerodrome Forecast — a weather forecast for a specific airport, valid for 24-30 hours, updated every 6 hours.', subjectId: 'sub_met'),
    Flashcard(id: 'fc_met_6', front: 'Difference between METAR and TAF?', back: 'METAR = current observed weather\nTAF = forecast weather\nBoth use similar encoding but TAF includes trends and validity periods.', subjectId: 'sub_met'),
    Flashcard(id: 'fc_met_7', front: 'Types of icing?', back: 'Clear ice (smooth, dangerous), Rime ice (rough, opaque), Mixed ice (combination). Forms in 0°C to -20°C range.', subjectId: 'sub_met'),
    Flashcard(id: 'fc_met_8', front: 'What is wind shear?', back: 'A sudden change in wind speed and/or direction over a short distance. Extremely dangerous during takeoff and landing.', subjectId: 'sub_met'),
  ],
  'sub_air_reg': const [
    Flashcard(id: 'fc_reg_1', front: 'Squawk 7700?', back: 'General Emergency — sets off alarms on ATC radar screens.', subjectId: 'sub_air_reg'),
    Flashcard(id: 'fc_reg_2', front: 'Squawk 7600?', back: 'Communication Failure — indicates radio equipment malfunction.', subjectId: 'sub_air_reg'),
    Flashcard(id: 'fc_reg_3', front: 'Squawk 7500?', back: 'Hijacking / Unlawful Interference — triggers security protocols.', subjectId: 'sub_air_reg'),
    Flashcard(id: 'fc_reg_4', front: 'Right-of-way rule for converging aircraft?', back: 'Aircraft on the RIGHT has right of way. Aircraft on the left must give way and pass behind.', subjectId: 'sub_air_reg'),
    Flashcard(id: 'fc_reg_5', front: 'ICAO Annex 1?', back: 'Personnel Licensing — covers requirements for pilot licenses, ratings, and medical certificates.', subjectId: 'sub_air_reg'),
    Flashcard(id: 'fc_reg_6', front: 'What is the Chicago Convention?', back: 'Signed 7 Dec 1944. Established ICAO. Governs international civil aviation. 96 articles covering sovereignty, registration, rules.', subjectId: 'sub_air_reg'),
    Flashcard(id: 'fc_reg_7', front: 'Minimum PPL age in India?', back: '17 years as per DGCA CAR Section 7.', subjectId: 'sub_air_reg'),
    Flashcard(id: 'fc_reg_8', front: 'What must every aircraft carry?', back: 'Certificate of Registration, Certificate of Airworthiness, Radio License, Insurance, Journey Log, Flight Manual.', subjectId: 'sub_air_reg'),
  ],
  'sub_nav': const [
    Flashcard(id: 'fc_nav_1', front: '1 nautical mile = ?', back: '1.852 km = 6,076 ft = 1 minute of latitude along any meridian.', subjectId: 'sub_nav'),
    Flashcard(id: 'fc_nav_2', front: 'What is magnetic variation?', back: 'The angle between True North and Magnetic North at a given location. East variation: subtract from True → Magnetic.', subjectId: 'sub_nav'),
    Flashcard(id: 'fc_nav_3', front: 'Great Circle vs Rhumb Line?', back: 'Great Circle = shortest distance on sphere\nRhumb Line = constant heading (straight on Mercator chart but longer distance)', subjectId: 'sub_nav'),
    Flashcard(id: 'fc_nav_4', front: 'What does VOR provide?', back: 'Magnetic bearing (radial) FROM the station. Combined with DME gives distance for a position fix.', subjectId: 'sub_nav'),
    Flashcard(id: 'fc_nav_5', front: 'Dead Reckoning formula?', back: 'Current Position = Last Known Position + (Heading × Groundspeed × Time). Accounts for wind drift.', subjectId: 'sub_nav'),
    Flashcard(id: 'fc_nav_6', front: 'GS = TAS ± ?', back: 'Groundspeed = TAS - Headwind component\nGroundspeed = TAS + Tailwind component', subjectId: 'sub_nav'),
    Flashcard(id: 'fc_nav_7', front: 'How many GPS satellites for a 3D fix?', back: 'Minimum 4 satellites — 3 for trilateration (position) + 1 for time correction.', subjectId: 'sub_nav'),
  ],
};

/// Returns flashcards for a given subject ID. Falls back to meteorology.
List<Flashcard> getFlashcardsForSubject(String subjectId) {
  return mockFlashcardBank[subjectId] ?? mockFlashcardBank['sub_met']!;
}
