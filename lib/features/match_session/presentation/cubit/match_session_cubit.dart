import 'package:bloc/bloc.dart';

import 'match_session_state.dart';

class MatchSessionCubit extends Cubit<MatchSessionState> {
  MatchSessionCubit() : super(MatchSessionState.initial());

  void configure({
    required String matchLabel,
    required String teamA,
    required String teamB,
    required String striker,
    required String nonStriker,
    required String bowler,
  }) {
    emit(
      state.copyWith(
        matchLabel: matchLabel,
        teamA: teamA,
        teamB: teamB,
        striker: striker,
        nonStriker: nonStriker,
        bowler: bowler,
      ),
    );
  }

  void resetScore() {
    emit(state.copyWith(runs: 0, wickets: 0, legalBalls: 0, lastEvent: '-'));
  }

  void addRuns(int runs) {
    emit(state.copyWith(
      runs: state.runs + runs,
      legalBalls: state.legalBalls + 1,
      lastEvent: '$runs',
    ));
  }

  void wide() {
    emit(state.copyWith(
      runs: state.runs + 1,
      lastEvent: 'Wd',
    ));
  }

  void noBall() {
    emit(state.copyWith(
      runs: state.runs + 1,
      lastEvent: 'Nb',
    ));
  }

  void byes() {
    emit(state.copyWith(
      runs: state.runs + 1,
      legalBalls: state.legalBalls + 1,
      lastEvent: 'B',
    ));
  }

  void legByes() {
    emit(state.copyWith(
      runs: state.runs + 1,
      legalBalls: state.legalBalls + 1,
      lastEvent: 'Lb',
    ));
  }

  void wicket() {
    final nextWickets = state.wickets >= 10 ? 10 : state.wickets + 1;
    emit(state.copyWith(
      wickets: nextWickets,
      legalBalls: state.legalBalls + 1,
      lastEvent: 'W',
    ));
  }

  void setStriker(String name) {
    emit(state.copyWith(striker: name));
  }

  void setNonStriker(String name) {
    emit(state.copyWith(nonStriker: name));
  }

  void setBowler(String name) {
    emit(state.copyWith(bowler: name));
  }
}
