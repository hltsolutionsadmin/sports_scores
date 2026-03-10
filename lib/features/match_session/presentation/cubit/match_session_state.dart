import 'package:equatable/equatable.dart';

class MatchSessionState extends Equatable {
  const MatchSessionState({
    required this.matchLabel,
    required this.teamA,
    required this.teamB,
    required this.striker,
    required this.nonStriker,
    required this.bowler,
    required this.runs,
    required this.wickets,
    required this.legalBalls,
    required this.lastEvent,
  });

  final String matchLabel;
  final String teamA;
  final String teamB;
  final String striker;
  final String nonStriker;
  final String bowler;

  final int runs;
  final int wickets;
  final int legalBalls;

  final String lastEvent;

  int get overs => legalBalls ~/ 6;
  int get balls => legalBalls % 6;

  String get oversText => '$overs.$balls';

  MatchSessionState copyWith({
    String? matchLabel,
    String? teamA,
    String? teamB,
    String? striker,
    String? nonStriker,
    String? bowler,
    int? runs,
    int? wickets,
    int? legalBalls,
    String? lastEvent,
  }) {
    return MatchSessionState(
      matchLabel: matchLabel ?? this.matchLabel,
      teamA: teamA ?? this.teamA,
      teamB: teamB ?? this.teamB,
      striker: striker ?? this.striker,
      nonStriker: nonStriker ?? this.nonStriker,
      bowler: bowler ?? this.bowler,
      runs: runs ?? this.runs,
      wickets: wickets ?? this.wickets,
      legalBalls: legalBalls ?? this.legalBalls,
      lastEvent: lastEvent ?? this.lastEvent,
    );
  }

  @override
  List<Object?> get props => [
        matchLabel,
        teamA,
        teamB,
        striker,
        nonStriker,
        bowler,
        runs,
        wickets,
        legalBalls,
        lastEvent,
      ];

  static MatchSessionState initial() {
    return const MatchSessionState(
      matchLabel: 'Match 1',
      teamA: 'Team A',
      teamB: 'Team B',
      striker: 'Batsman 1',
      nonStriker: 'Batsman 2',
      bowler: 'Bowler 1',
      runs: 0,
      wickets: 0,
      legalBalls: 0,
      lastEvent: '-',
    );
  }
}
