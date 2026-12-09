import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/confirm_dialog.dart';
import 'meal_slot.dart';
import 'plan_entry.dart';
import 'plan_form_args.dart';
import 'plan_model.dart';
import 'plan_validators.dart';
import 'widgets/dish_photo_field.dart';
import 'widgets/plan_form_fields.dart';

class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({super.key, required this.args});

  final PlanFormArgs args;

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final PlanEntry? _original = widget.args.entry;
  late final _servings = TextEditingController(
    text: '${_original?.servings ?? 1}',
  );
  late final _notes = TextEditingController(text: _original?.notes ?? '');
  late DateTime? _day = _original?.date ?? dayOnly(DateTime.now());
  late MealSlot _slot = _original?.slot ?? MealSlot.dinner;
  late bool _cooked = _original?.cooked ?? false;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _servings.addListener(_markDirty);
    _notes.addListener(_markDirty);
  }

  @override
  void dispose() {
    _servings.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  void _change(VoidCallback update) => setState(() {
    update();
    _dirty = true;
  });

  PlanEntry _draft() {
    final notes = _notes.text.trim();
    final meal = widget.args.meal;
    return PlanEntry(
      id: _original?.id,
      mealId: _original?.mealId ?? meal?.id ?? '',
      mealName: _original?.mealName ?? meal?.name ?? '',
      mealThumb: _original?.mealThumb ?? meal?.thumb,
      date: dayOnly(_day ?? DateTime.now()),
      slot: _slot,
      servings: parseServings(_servings.text),
      notes: notes.isEmpty ? null : notes,
      cooked: _cooked,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final model = context.read<PlanModel>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final saved = await model.save(_draft());
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    final leave = await confirm(
      context,
      title: 'Discard changes?',
      message: 'This plan has unsaved changes.',
      yes: 'Discard',
    );
    if (!leave) return;
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final mealName = _original?.mealName ?? widget.args.meal?.name ?? '';
    return PopScope<Object?>(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_original == null ? 'Add to my week' : 'Edit plan'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PlanFormFields(
                  mealName: mealName,
                  day: _day,
                  slot: _slot,
                  servings: _servings,
                  notes: _notes,
                  cooked: _original == null ? null : _cooked,
                  onDay: (d) => _change(() => _day = d),
                  onSlot: (s) => _change(() => _slot = s),
                  onCooked: (c) => _change(() => _cooked = c),
                ),
                if (_original?.id case final id?) ...[
                  const SizedBox(height: 16),
                  DishPhotoField(planId: id),
                ],
                const SizedBox(height: 24),
                BusyButton(label: 'Save', busy: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
