import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/database_service.dart';

class JournalState {
  final List<ScanRecord> scans;
  final bool isLoading;
  JournalState({required this.scans, this.isLoading = false});

  JournalState copyWith({List<ScanRecord>? scans, bool? isLoading}) {
    return JournalState(
      scans: scans ?? this.scans,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class JournalCubit extends Cubit<JournalState> {
  final DatabaseService _db;

  JournalCubit(this._db) : super(JournalState(scans: [], isLoading: true)) {
    loadJournal();
  }

  Future<void> loadJournal() async {
    emit(state.copyWith(isLoading: true));
    final scans = await _db.getAllScans();
    emit(JournalState(scans: scans, isLoading: false));
  }

  Future<void> addScan(ScanRecord record) async {
    await _db.insertScan(record);
    await loadJournal();
  }

  Future<void> deleteScan(int id) async {
    await _db.deleteScan(id);
    await loadJournal();
  }

  Future<void> clearAll() async {
    emit(JournalState(scans: state.scans, isLoading: true));
    await _db.clearAll(); // Assuming your DatabaseService has a clearAll() method
    emit(JournalState(scans: [], isLoading: false));
  }
}