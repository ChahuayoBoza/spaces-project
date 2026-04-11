import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/features/auth/presentation/session_controller.dart';
import 'package:moto_parking/features/bookings/data/bookings_repository.dart';
import 'package:moto_parking/features/bookings/presentation/bookings_screen.dart';
import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/features/spaces/providers/parking_space_providers.dart';
import 'package:moto_parking/features/verification/data/rider_vehicle_verification_repository.dart';
import 'package:moto_parking/l10n/app_localizations.dart';

enum _ReserveBillingMode { hour, day, week, month }

/// Pantalla completa de reserva (evita fallos de layout de `showModalBottomSheet`).
class SpaceReserveScreen extends ConsumerWidget {
  const SpaceReserveScreen({super.key, required this.spaceId});

  final String spaceId;

  static PreferredSizeWidget _appBar(BuildContext context, String title) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/explore');
          }
        },
      ),
      title: Text(title),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final asyncSpace = ref.watch(parkingSpaceByIdProvider(spaceId));

    return asyncSpace.when(
      loading: () => Scaffold(
        appBar: _appBar(context, l10n.spaceReserveSheetTitle),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) {
        final msg = e is ApiException ? e.message : l10n.genericError;
        return Scaffold(
          appBar: _appBar(context, l10n.spaceReserveSheetTitle),
          body: Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(msg, textAlign: TextAlign.center),
          )),
        );
      },
      data: (space) {
        final session = ref.watch(sessionProvider).valueOrNull;
        if (session != null && session.user.role != 'admin') {
          final rv = ref.watch(riderVerificationProvider);
          return rv.when(
            loading: () => Scaffold(
              appBar: _appBar(context, l10n.spaceReserveSheetTitle),
              body: const Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Scaffold(
              appBar: _appBar(context, l10n.spaceReserveSheetTitle),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    e is ApiException ? e.message : l10n.genericError,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            data: (v) {
              if (v?.status == 'approved') {
                return _ReserveScaffold(space: space);
              }
              return _RiderReserveBlockedScaffold(
                spaceId: spaceId,
                spaceTitle: space.title,
              );
            },
          );
        }
        return _ReserveScaffold(space: space);
      },
    );
  }
}

class _RiderReserveBlockedScaffold extends StatelessWidget {
  const _RiderReserveBlockedScaffold({
    required this.spaceId,
    required this.spaceTitle,
  });

  final String spaceId;
  final String spaceTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: SpaceReserveScreen._appBar(context, l10n.spaceReserveSheetTitle),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.riderReserveBlockedTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            Text(l10n.riderReserveBlockedBody),
            if (spaceTitle.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                spaceTitle,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            const Spacer(),
            FilledButton(
              onPressed: () {
                context.push(
                  Uri(
                    path: '/rider-vehicle-verification',
                    queryParameters: {'from': '/spaces/$spaceId/reserve'},
                  ).toString(),
                );
              },
              child: Text(l10n.riderReserveVerificationCta),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReserveScaffold extends StatelessWidget {
  const _ReserveScaffold({required this.space});

  final ParkingSpace space;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: SpaceReserveScreen._appBar(context, l10n.spaceReserveSheetTitle),
      // ListView como body del Scaffold recibe altura acotada; evita cadenas raras
      // con SafeArea + scroll. El fallo real era FilledButton.tonal en Row con
      // minimumSize ancho infinito (tema: Size.fromHeight).
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          _SpaceReserveForm(space: space),
        ],
      ),
    );
  }
}

class _SpaceReserveForm extends ConsumerStatefulWidget {
  const _SpaceReserveForm({required this.space});

  final ParkingSpace space;

  @override
  ConsumerState<_SpaceReserveForm> createState() => _SpaceReserveFormState();
}

class _SpaceReserveFormState extends ConsumerState<_SpaceReserveForm> {
  _ReserveBillingMode _mode = _ReserveBillingMode.day;
  DateTime? _startDay;
  DateTime? _endDay;
  DateTime? _hourDay;
  TimeOfDay? _hourStart;
  TimeOfDay? _hourEnd;
  var _loading = false;

  static DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime _tomorrow() {
    final n = DateTime.now();
    return _startOfDay(n).add(const Duration(days: 1));
  }

  @override
  void initState() {
    super.initState();
    final t = _tomorrow();
    _startDay = t;
    _endDay = t.add(const Duration(days: 1));
    _hourDay = t;
    _hourStart = const TimeOfDay(hour: 10, minute: 0);
    _hourEnd = const TimeOfDay(hour: 12, minute: 0);
  }

  DateTime get _rangeStartDateTime {
    final d = _startDay!;
    return DateTime(d.year, d.month, d.day, 10, 0);
  }

  DateTime get _rangeEndDateTime {
    final d = _endDay!;
    return DateTime(d.year, d.month, d.day, 18, 0);
  }

  DateTime get _hourStartDateTime {
    final d = _hourDay!;
    final t = _hourStart!;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  DateTime get _hourEndDateTime {
    final d = _hourDay!;
    final t = _hourEnd!;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  DateTime get _bookingStart {
    switch (_mode) {
      case _ReserveBillingMode.hour:
        return _hourStartDateTime;
      case _ReserveBillingMode.day:
      case _ReserveBillingMode.week:
      case _ReserveBillingMode.month:
        return _rangeStartDateTime;
    }
  }

  DateTime get _bookingEnd {
    switch (_mode) {
      case _ReserveBillingMode.hour:
        return _hourEndDateTime;
      case _ReserveBillingMode.day:
      case _ReserveBillingMode.week:
      case _ReserveBillingMode.month:
        return _rangeEndDateTime;
    }
  }

  bool get _rangeValid {
    if (_startDay == null || _endDay == null) {
      return false;
    }
    final start = _rangeStartDateTime;
    final end = _rangeEndDateTime;
    if (!end.isAfter(start)) {
      return false;
    }
    if (!start.isAfter(DateTime.now())) {
      return false;
    }
    return true;
  }

  bool get _hourlySlotFilled =>
      _hourDay != null && _hourStart != null && _hourEnd != null;

  /// Tramo horario coherente (fin después del inicio), sin comprobar el reloj.
  bool get _hourlySlotOrdered {
    if (!_hourlySlotFilled) {
      return false;
    }
    return _hourEndDateTime.isAfter(_hourStartDateTime);
  }

  bool get _hourlyValid {
    if (!_hourlySlotFilled || !_hourlySlotOrdered) {
      return false;
    }
    final start = _hourStartDateTime;
    final end = _hourEndDateTime;
    final now = DateTime.now();
    if (!end.isAfter(now)) {
      return false;
    }
    final dayStart = _startOfDay(_hourDay!);
    final todayStart = _startOfDay(now);
    if (dayStart.isAfter(todayStart)) {
      return true;
    }
    if (dayStart.isBefore(todayStart)) {
      return false;
    }
    // Mismo día: el inicio no puede quedar en el pasado (API y uso real).
    return !start.isBefore(now);
  }

  void _bumpHourTimesForTodayIfNeeded() {
    if (_hourDay == null) {
      return;
    }
    final now = DateTime.now();
    if (_startOfDay(_hourDay!) != _startOfDay(now)) {
      return;
    }
    _hourStart ??= const TimeOfDay(hour: 10, minute: 0);
    _hourEnd ??= const TimeOfDay(hour: 12, minute: 0);
    if (_hourlyValid) {
      return;
    }
    if (!_hourlySlotOrdered) {
      return;
    }
    var newStart = now.add(const Duration(minutes: 30));
    if (_startOfDay(newStart) != _startOfDay(_hourDay!)) {
      _hourStart = const TimeOfDay(hour: 23, minute: 0);
      _hourEnd = const TimeOfDay(hour: 23, minute: 59);
      return;
    }
    _hourStart = TimeOfDay(hour: newStart.hour, minute: newStart.minute);
    final newEnd = newStart.add(const Duration(hours: 2));
    if (_startOfDay(newEnd) != _startOfDay(_hourDay!)) {
      _hourEnd = const TimeOfDay(hour: 23, minute: 59);
    } else {
      _hourEnd = TimeOfDay(hour: newEnd.hour, minute: newEnd.minute);
    }
  }

  bool get _formValid {
    switch (_mode) {
      case _ReserveBillingMode.hour:
        return _hourlyValid;
      case _ReserveBillingMode.day:
      case _ReserveBillingMode.week:
      case _ReserveBillingMode.month:
        return _rangeValid;
    }
  }

  void _onModeSelected(_ReserveBillingMode mode) {
    setState(() {
      _mode = mode;
      if (mode == _ReserveBillingMode.hour) {
        _hourDay ??= _startDay ?? _tomorrow();
        _bumpHourTimesForTodayIfNeeded();
      }
    });
  }

  Future<void> _pickStart() async {
    final l10n = AppLocalizations.of(context);
    final first = _tomorrow();
    final last = first.add(const Duration(days: 365));
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDay ?? first,
      firstDate: first,
      lastDate: last,
      helpText: l10n.spaceReserveStartDate,
    );
    if (picked != null && mounted) {
      setState(() {
        _startDay = _startOfDay(picked);
        if (_endDay != null && !_endDay!.isAfter(_startDay!)) {
          _endDay = _startDay!.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _pickEnd() async {
    final l10n = AppLocalizations.of(context);
    final start = _startDay ?? _tomorrow();
    final first = start;
    final last = start.add(const Duration(days: 365));
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDay ?? start.add(const Duration(days: 1)),
      firstDate: first,
      lastDate: last,
      helpText: l10n.spaceReserveEndDate,
    );
    if (picked != null && mounted) {
      setState(() => _endDay = _startOfDay(picked));
    }
  }

  Future<void> _pickHourDay() async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final first = _startOfDay(now);
    final last = first.add(const Duration(days: 365));
    final picked = await showDatePicker(
      context: context,
      initialDate: _hourDay ?? first,
      firstDate: first,
      lastDate: last,
      helpText: l10n.spaceReserveDate,
    );
    if (picked != null && mounted) {
      setState(() {
        _hourDay = _startOfDay(picked);
        _bumpHourTimesForTodayIfNeeded();
      });
    }
  }

  Future<void> _pickHourStart() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _hourStart ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null && mounted) {
      setState(() => _hourStart = picked);
    }
  }

  Future<void> _pickHourEnd() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _hourEnd ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked != null && mounted) {
      setState(() => _hourEnd = picked);
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!_formValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.spaceReserveErrorDates)),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(bookingsRepositoryProvider).createBooking(
            parkingSpaceId: widget.space.id,
            startDate: _bookingStart,
            endDate: _bookingEnd,
          );
      ref.invalidate(myBookingsProvider);
      ref.invalidate(parkingSpaceByIdProvider(widget.space.id));
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      final router = GoRouter.of(context);
      context.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.spaceReserveSuccess),
          action: SnackBarAction(
            label: l10n.spaceReserveViewBookings,
            onPressed: () {
              messenger.hideCurrentSnackBar();
              router.go('/bookings');
            },
          ),
        ),
      );
    } on Object catch (e) {
      if (!mounted) {
        return;
      }
      final msg = e is ApiException ? e.message : e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _fmtDay(DateTime? d) {
    if (d == null) {
      return '—';
    }
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  String _fmtTime(TimeOfDay? t) {
    if (t == null) {
      return '—';
    }
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Widget _buildPriceSummary(AppLocalizations l10n, ThemeData theme) {
    final baseStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final errorStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.error,
    );

    switch (_mode) {
      case _ReserveBillingMode.hour:
        final p = widget.space.pricePerHour.formattedCompact(fractionDigits: 2);
        if (!_hourlySlotFilled) {
          return Text('${l10n.spaceDetailPerHour} $p', style: baseStyle);
        }
        if (!_hourlySlotOrdered) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${l10n.spaceDetailPerHour} $p', style: baseStyle),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l10n.spaceReserveHourEndBeforeStart, style: errorStyle),
              ),
            ],
          );
        }
        final mins = _hourEndDateTime.difference(_hourStartDateTime).inMinutes;
        final hoursBill = (mins / 60).ceil().clamp(1, 8760);
        final total = MoneyValue(
          amount: widget.space.pricePerHour.amount * hoursBill,
          currency: widget.space.pricePerHour.currency,
        ).formattedCompact(fractionDigits: 2);
        final main =
            '${l10n.spaceDetailPerHour} $p x $hoursBill ${l10n.spaceReserveHoursSuffix} = $total';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(main, style: baseStyle),
            if (!_hourlyValid)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l10n.spaceReserveHourlyInvalidHint, style: errorStyle),
              ),
          ],
        );
      case _ReserveBillingMode.day:
      case _ReserveBillingMode.week:
      case _ReserveBillingMode.month:
        final ms = _rangeValid
            ? _rangeEndDateTime.difference(_rangeStartDateTime).inMilliseconds
            : 0;
        final dayMs = const Duration(days: 1).inMilliseconds;
        if (_mode == _ReserveBillingMode.day) {
          final pd = widget.space.pricePerDay.formattedCompact(fractionDigits: 2);
          if (!_rangeValid) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l10n.spaceDetailPerDay} $pd', style: baseStyle),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(l10n.spaceReserveErrorDates, style: errorStyle),
                ),
              ],
            );
          }
          final daysBill = (ms / dayMs).ceil().clamp(1, 366);
          final total = MoneyValue(
            amount: widget.space.pricePerDay.amount * daysBill,
            currency: widget.space.pricePerDay.currency,
          ).formattedCompact(fractionDigits: 2);
          final main =
              '${l10n.spaceDetailPerDay} $pd  x $daysBill ${l10n.spaceReserveDaysSuffix} = $total';
          return Text(main, style: baseStyle);
        }
        if (_mode == _ReserveBillingMode.week) {
          final pw = widget.space.pricePerWeek.formattedCompact(fractionDigits: 2);
          if (!_rangeValid) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l10n.spaceDetailPerWeek} $pw', style: baseStyle),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(l10n.spaceReserveErrorDates, style: errorStyle),
                ),
              ],
            );
          }
          final weekMs = dayMs * 7;
          final weeksBill = (ms / weekMs).ceil().clamp(1, 53);
          final total = MoneyValue(
            amount: widget.space.pricePerWeek.amount * weeksBill,
            currency: widget.space.pricePerWeek.currency,
          ).formattedCompact(fractionDigits: 2);
          final main =
              '${l10n.spaceDetailPerWeek} $pw x $weeksBill ${l10n.spaceReserveWeeksSuffix} = $total';
          return Text(main, style: baseStyle);
        }
        final pm = widget.space.pricePerMonth.formattedCompact(fractionDigits: 2);
        if (!_rangeValid) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${l10n.spaceDetailPerMonth} $pm', style: baseStyle),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l10n.spaceReserveErrorDates, style: errorStyle),
              ),
            ],
          );
        }
        final monthMs = dayMs * 30;
        final monthsBill = (ms / monthMs).ceil().clamp(1, 24);
        final total = MoneyValue(
          amount: widget.space.pricePerMonth.amount * monthsBill,
          currency: widget.space.pricePerMonth.currency,
        ).formattedCompact(fractionDigits: 2);
        final main =
            '${l10n.spaceDetailPerMonth} $pm x $monthsBill ${l10n.spaceReserveMonthsSuffix} = $total';
        return Text(main, style: baseStyle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.space.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.spaceReserveBillingMode,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text(l10n.spaceReserveModeHour),
              selected: _mode == _ReserveBillingMode.hour,
              onSelected: _loading
                  ? null
                  : (v) {
                      if (v) {
                        _onModeSelected(_ReserveBillingMode.hour);
                      }
                    },
            ),
            ChoiceChip(
              label: Text(l10n.spaceReserveModeDay),
              selected: _mode == _ReserveBillingMode.day,
              onSelected: _loading
                  ? null
                  : (v) {
                      if (v) {
                        _onModeSelected(_ReserveBillingMode.day);
                      }
                    },
            ),
            ChoiceChip(
              label: Text(l10n.spaceReserveModeWeek),
              selected: _mode == _ReserveBillingMode.week,
              onSelected: _loading
                  ? null
                  : (v) {
                      if (v) {
                        _onModeSelected(_ReserveBillingMode.week);
                      }
                    },
            ),
            ChoiceChip(
              label: Text(l10n.spaceReserveModeMonth),
              selected: _mode == _ReserveBillingMode.month,
              onSelected: _loading
                  ? null
                  : (v) {
                      if (v) {
                        _onModeSelected(_ReserveBillingMode.month);
                      }
                    },
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_mode == _ReserveBillingMode.hour) ...[
          _DatePickRow(
            label: l10n.spaceReserveDate,
            value: _fmtDay(_hourDay),
            buttonLabel: l10n.spaceReservePickDate,
            loading: _loading,
            onPick: _pickHourDay,
          ),
          const SizedBox(height: 12),
          _TimePickRow(
            label: l10n.spaceReserveStartTime,
            value: _fmtTime(_hourStart),
            buttonLabel: l10n.spaceReservePickTime,
            loading: _loading,
            onPick: _pickHourStart,
          ),
          const SizedBox(height: 12),
          _TimePickRow(
            label: l10n.spaceReserveEndTime,
            value: _fmtTime(_hourEnd),
            buttonLabel: l10n.spaceReservePickTime,
            loading: _loading,
            onPick: _pickHourEnd,
          ),
        ] else ...[
          _DatePickRow(
            label: l10n.spaceReserveStartDate,
            value: _fmtDay(_startDay),
            buttonLabel: l10n.spaceReservePickDate,
            loading: _loading,
            onPick: _pickStart,
          ),
          const SizedBox(height: 12),
          _DatePickRow(
            label: l10n.spaceReserveEndDate,
            value: _fmtDay(_endDay),
            buttonLabel: l10n.spaceReservePickDate,
            loading: _loading,
            onPick: _pickEnd,
          ),
        ],
        const SizedBox(height: 8),
        _buildPriceSummary(l10n, theme),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _loading || !_formValid ? null : _submit,
          child: _loading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.spaceReserveSubmit),
        ),
      ],
    );
  }
}

class _DatePickRow extends StatelessWidget {
  const _DatePickRow({
    required this.label,
    required this.value,
    required this.buttonLabel,
    required this.loading,
    required this.onPick,
  });

  final String label;
  final String value;
  final String buttonLabel;
  final bool loading;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.tonal(
          onPressed: loading ? null : onPick,
          child: Text(buttonLabel),
        ),
      ],
    );
  }
}

class _TimePickRow extends StatelessWidget {
  const _TimePickRow({
    required this.label,
    required this.value,
    required this.buttonLabel,
    required this.loading,
    required this.onPick,
  });

  final String label;
  final String value;
  final String buttonLabel;
  final bool loading;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.tonal(
          onPressed: loading ? null : onPick,
          child: Text(buttonLabel),
        ),
      ],
    );
  }
}
