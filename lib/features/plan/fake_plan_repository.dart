import '../../core/api/api_exception.dart';
import 'meal_slot.dart';
import 'plan_entry.dart';
import 'plan_repository.dart';

class FakePlanRepository implements PlanRepository {
  FakePlanRepository({
    DateTime? today,
    this.fail = false,
    this.failWith = const NoConnectionException(),
    this.delay = Duration.zero,
    bool empty = false,
  }) {
    if (empty) return;
    final day = dayOnly(today ?? DateTime.now());
    _entries.addAll([
      PlanEntry(
        id: '1',
        mealId: '1',
        mealName: 'Oat porridge with apple',
        date: day,
        slot: MealSlot.breakfast,
        servings: 1,
      ),
      PlanEntry(
        id: '2',
        mealId: '3',
        mealName: 'Chicken plov',
        date: day,
        slot: MealSlot.dinner,
        servings: 3,
        notes: 'Invite the roommates',
      ),
      PlanEntry(
        id: '3',
        mealId: '6',
        mealName: 'Spicy Arrabiata Penne',
        date: day.add(const Duration(days: 1)),
        slot: MealSlot.lunch,
        servings: 2,
      ),
    ]);
  }

  final bool fail;
  final ApiException failWith;
  final Duration delay;

  final List<PlanEntry> _entries = [];
  int _nextId = 4;

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw failWith;
  }

  @override
  Future<List<PlanEntry>> getAll() async {
    await _wait();
    return List.unmodifiable(_entries);
  }

  @override
  Future<PlanEntry> create(PlanEntry entry) async {
    await _wait();
    final saved = PlanEntry.fromJson({...entry.toJson(), 'id': '${_nextId++}'});
    _entries.add(saved);
    return saved;
  }

  @override
  Future<PlanEntry> update(PlanEntry entry) async {
    await _wait();
    final i = _entries.indexWhere((e) => e.id == entry.id);
    if (i < 0) throw const NotFoundException();
    _entries[i] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final before = _entries.length;
    _entries.removeWhere((e) => e.id == id);
    if (_entries.length == before) throw const NotFoundException();
  }
}
