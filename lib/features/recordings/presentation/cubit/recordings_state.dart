import 'package:equatable/equatable.dart';

import '../../domain/entities/recording.dart';

class RecordingsState extends Equatable {
  const RecordingsState();

  @override
  List<Object?> get props => [];
}

class RecordingsInitial extends RecordingsState {
  const RecordingsInitial();
}

class RecordingsLoading extends RecordingsState {
  const RecordingsLoading();
}

class RecordingsSuccess extends RecordingsState {
  const RecordingsSuccess({required this.items});

  final List<Recording> items;

  @override
  List<Object?> get props => [items];
}

class RecordingsFailure extends RecordingsState {
  const RecordingsFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
