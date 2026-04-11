import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:moto_parking/core/network/api_exception.dart';
import 'package:moto_parking/features/spaces/data/address_suggestion.dart';
import 'package:moto_parking/features/spaces/data/geocoding_repository.dart';
import 'package:moto_parking/features/spaces/data/parking_space.dart';
import 'package:moto_parking/features/spaces/data/spaces_repository.dart';
import 'package:moto_parking/features/spaces/data/uploads_repository.dart';
import 'package:moto_parking/features/spaces/presentation/explore_screen.dart';
import 'package:moto_parking/features/spaces/providers/my_spaces_provider.dart';
import 'package:moto_parking/features/spaces/providers/parking_space_providers.dart';

/// Tipos aceptados por la API (`ParkingSpaceController` / Joi).
const _spaceTypes = <String, String>{
  'garage': 'Garaje',
  'covered': 'Cubierto',
  'outdoor': 'Exterior',
  'secure': 'Seguro / cerrado',
  'street': 'Calle',
  'private': 'Privado',
};

/// Código ISO enviado a la API → etiqueta en español.
const _currencyLabels = <String, String>{
  'PEN': 'Soles (PEN · S/)',
  'USD': 'Dólares (USD)',
  'EUR': 'Euros (EUR)',
  'MXN': 'Peso mexicano (MXN)',
  'BRL': 'Real brasileño (BRL)',
  'COP': 'Peso colombiano (COP)',
  'CLP': 'Peso chileno (CLP)',
  'ARS': 'Peso argentino (ARS)',
};

const _currencyOrder = [
  'PEN',
  'USD',
  'EUR',
  'MXN',
  'BRL',
  'COP',
  'CLP',
  'ARS',
];

const _maxParkingPhotos = 6;
const _maxImageBytes = 5 * 1024 * 1024;

class _PickedImageBytes {
  _PickedImageBytes({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}

/// Aviso superior compacto.
class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.primaryContainer.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 22, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onPrimaryContainer,
                      height: 1.4,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bloque del formulario con cabecera e icono.
class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Material(
      color: cs.surfaceContainerLow,
      elevation: 0,
      shadowColor: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(icon, size: 22, color: cs.primary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class CreateSpaceScreen extends ConsumerStatefulWidget {
  const CreateSpaceScreen({super.key, this.existing});

  /// Si no es null, el formulario actúa en modo edición (`PUT /parking-spaces/:id`).
  final ParkingSpace? existing;

  @override
  ConsumerState<CreateSpaceScreen> createState() => _CreateSpaceScreenState();
}

class _CreateSpaceScreenState extends ConsumerState<CreateSpaceScreen> {
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _capacity = TextEditingController(text: '1');
  final _length = TextEditingController(text: '2.5');
  final _width = TextEditingController(text: '1.2');
  final _height = TextEditingController();
  final _priceHour = TextEditingController();
  final _priceDay = TextEditingController();
  final _priceWeek = TextEditingController();
  final _priceMonth = TextEditingController();
  final _address = TextEditingController();
  final _district = TextEditingController();
  final _city = TextEditingController();
  final _country = TextEditingController(text: 'Peru');
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  final _rules = TextEditingController();
  final _access = TextEditingController();
  final _listScroll = ScrollController();
  final _suggestSectionKey = GlobalKey();

  String _type = 'garage';
  String _currency = 'PEN';
  var _useCoordinates = false;
  var _submitting = false;

  Timer? _addressSuggestDebounce;
  List<AddressSuggestion> _addressSuggestions = [];
  var _suggestLoading = false;
  String? _suggestError;
  var _suggestHadNoResults = false;
  int _suggestGeneration = 0;
  final List<_PickedImageBytes> _pickedImages = [];
  /// URLs ya guardadas en el servidor (solo modo edición).
  final List<String> _remoteImageUrls = [];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _title.text = e.title;
      _description.text = e.description ?? '';
      _capacity.text = e.capacity.toString();
      _type = e.type;
      _currency = e.pricePerHour.currency;
      _length.text = e.dimensions.length.toString();
      _width.text = e.dimensions.width.toString();
      _height.text = e.dimensions.height?.toString() ?? '';
      _priceHour.text = _moneyText(e.pricePerHour.amount);
      _priceDay.text = _moneyText(e.pricePerDay.amount);
      _priceWeek.text = _moneyText(e.pricePerWeek.amount);
      _priceMonth.text = _moneyText(e.pricePerMonth.amount);
      _address.text = e.location.address ?? '';
      _district.text = e.location.district ?? '';
      _city.text = e.location.city ?? '';
      _country.text = e.location.country ?? 'Peru';
      _lat.text = e.location.latitude.toString();
      _lng.text = e.location.longitude.toString();
      _useCoordinates = true;
      _rules.text = e.rules ?? '';
      _access.text = e.accessInstructions ?? '';
      _remoteImageUrls.addAll(e.images);
    }
  }

  static String _moneyText(double v) {
    if (v == v.roundToDouble()) {
      return v.round().toString();
    }
    return v.toString();
  }

  Future<void> _pickImages() async {
    final remain =
        _maxParkingPhotos - _pickedImages.length - _remoteImageUrls.length;
    if (remain <= 0) {
      return;
    }
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 85);
    if (files.isEmpty || !mounted) {
      return;
    }
    for (final f in files.take(remain)) {
      final b = await f.readAsBytes();
      if (b.length > _maxImageBytes) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${f.name}: imagen demasiado grande (máx. 5 MB)'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        continue;
      }
      _pickedImages.add(_PickedImageBytes(bytes: Uint8List.fromList(b), filename: f.name));
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _removePickedImageAt(int index) {
    setState(() => _pickedImages.removeAt(index));
  }

  void _removeRemoteImageAt(int index) {
    setState(() => _remoteImageUrls.removeAt(index));
  }

  void _applySuggestion(AddressSuggestion s) {
    setState(() {
      _address.text = s.address.isNotEmpty ? s.address : s.label;
      _city.text = s.city;
      _country.text = s.country;
      _district.text = s.district;
      _lat.text = s.latitude.toString();
      _lng.text = s.longitude.toString();
      _useCoordinates = true;
      _addressSuggestions = [];
      _suggestHadNoResults = false;
      _suggestError = null;
    });
    FocusScope.of(context).unfocus();
  }

  void _scheduleAddressSuggestions(String value) {
    _addressSuggestDebounce?.cancel();
    final q = value.trim();
    if (q.length < 3) {
      setState(() {
        _addressSuggestions = [];
        _suggestLoading = false;
        _suggestError = null;
        _suggestHadNoResults = false;
      });
      return;
    }
    final gen = ++_suggestGeneration;
    setState(() {
      _suggestLoading = true;
      _suggestError = null;
      _suggestHadNoResults = false;
    });
    _addressSuggestDebounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final list = await ref.read(geocodingRepositoryProvider).suggest(q);
        if (!mounted || gen != _suggestGeneration) {
          return;
        }
        setState(() {
          _addressSuggestions = list;
          _suggestLoading = false;
          _suggestError = null;
          _suggestHadNoResults = list.isEmpty;
        });
        if (list.isNotEmpty && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final ctx = _suggestSectionKey.currentContext;
            if (ctx != null && mounted) {
              Scrollable.ensureVisible(
                ctx,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                alignment: 0.05,
              );
            }
          });
        }
      } on ApiException catch (e) {
        if (!mounted || gen != _suggestGeneration) {
          return;
        }
        setState(() {
          _addressSuggestions = [];
          _suggestLoading = false;
          _suggestError = e.message;
          _suggestHadNoResults = false;
        });
      } on Object {
        if (!mounted || gen != _suggestGeneration) {
          return;
        }
        setState(() {
          _addressSuggestions = [];
          _suggestLoading = false;
          _suggestError = 'No se pudieron cargar sugerencias';
          _suggestHadNoResults = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _addressSuggestDebounce?.cancel();
    _listScroll.dispose();
    _title.dispose();
    _description.dispose();
    _capacity.dispose();
    _length.dispose();
    _width.dispose();
    _height.dispose();
    _priceHour.dispose();
    _priceDay.dispose();
    _priceWeek.dispose();
    _priceMonth.dispose();
    _address.dispose();
    _district.dispose();
    _city.dispose();
    _country.dispose();
    _lat.dispose();
    _lng.dispose();
    _rules.dispose();
    _access.dispose();
    super.dispose();
  }

  double? _parseDouble(String s) {
    final t = s.trim().replaceAll(',', '.');
    if (t.isEmpty) {
      return null;
    }
    return double.tryParse(t);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();

    final capacity = int.tryParse(_capacity.text.trim());
    if (capacity == null || capacity < 1 || capacity > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Capacidad entre 1 y 10')),
      );
      return;
    }

    final len = _parseDouble(_length.text);
    final wid = _parseDouble(_width.text);
    if (len == null || wid == null || len <= 0 || wid <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Largo y ancho deben ser números válidos')),
      );
      return;
    }
    final h = _parseDouble(_height.text);

    final ph = _parseDouble(_priceHour.text);
    final pd = _parseDouble(_priceDay.text);
    final pw = _parseDouble(_priceWeek.text);
    final pm = _parseDouble(_priceMonth.text);
    if (ph == null || pd == null || pw == null || pm == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los precios')),
      );
      return;
    }

    final location = <String, dynamic>{};
    if (_useCoordinates) {
      final la = _parseDouble(_lat.text);
      final lo = _parseDouble(_lng.text);
      if (la == null || lo == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Latitud y longitud obligatorias')),
        );
        return;
      }
      location['latitude'] = la;
      location['longitude'] = lo;
    }
    if (_address.text.trim().isNotEmpty) {
      location['address'] = _address.text.trim();
    }
    if (_district.text.trim().isNotEmpty) {
      location['district'] = _district.text.trim();
    }
    if (_city.text.trim().isNotEmpty) {
      location['city'] = _city.text.trim();
    }
    if (_country.text.trim().isNotEmpty) {
      location['country'] = _country.text.trim();
    }

    if (!_useCoordinates &&
        (_address.text.trim().length < 5 ||
            _city.text.trim().isEmpty ||
            _country.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sin coordenadas: indica una dirección (mín. 5 caracteres), ciudad y país (el servidor puede geocodificar).',
          ),
        ),
      );
      return;
    }

    final dimensions = <String, dynamic>{
      'length': len,
      'width': wid,
    };
    if (h != null && h > 0) {
      dimensions['height'] = h;
    }

    final body = <String, dynamic>{
      'title': _title.text.trim(),
      'type': _type,
      'capacity': capacity,
      'dimensions': dimensions,
      'pricePerHour': ph,
      'pricePerDay': pd,
      'pricePerWeek': pw,
      'pricePerMonth': pm,
      'currency': _currency,
      'features': <String>[],
      'location': location,
    };

    final isEdit = widget.existing != null;
    final desc = _description.text.trim();
    if (isEdit) {
      body['description'] = desc;
    } else if (desc.isNotEmpty) {
      body['description'] = desc;
    }
    final rules = _rules.text.trim();
    final access = _access.text.trim();
    if (isEdit) {
      body['rules'] = rules;
      body['accessInstructions'] = access;
    } else {
      if (rules.isNotEmpty) {
        body['rules'] = rules;
      }
      if (access.isNotEmpty) {
        body['accessInstructions'] = access;
      }
    }

    setState(() => _submitting = true);
    try {
      final newUploaded = <String>[];
      for (final img in _pickedImages) {
        final url = await ref.read(uploadsRepositoryProvider).uploadParkingImage(
              bytes: img.bytes,
              filename: img.filename,
            );
        newUploaded.add(url);
      }
      body['images'] = [..._remoteImageUrls, ...newUploaded];

      if (isEdit) {
        await ref.read(spacesRepositoryProvider).updateParkingSpace(
              widget.existing!.id,
              body,
            );
      } else {
        await ref.read(spacesRepositoryProvider).createParkingSpace(body);
      }
      if (!mounted) {
        return;
      }
      ref.invalidate(parkingSpacesListProvider);
      ref.invalidate(myParkingSpacesProvider);
      if (isEdit) {
        ref.invalidate(parkingSpaceByIdProvider(widget.existing!.id));
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit ? 'Cambios guardados' : 'Espacio publicado correctamente',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error inesperado')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  InputDecoration _fieldDec(
    BuildContext context, {
    required String label,
    String? hint,
    IconData? icon,
    String? suffixText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, size: 22),
      suffixText: suffixText,
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'Publicar espacio' : 'Editar espacio',
        ),
        scrolledUnderElevation: 1,
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(cs.surface, cs.primaryContainer, 0.12)!,
              cs.surface,
            ],
            stops: const [0.0, 0.45],
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            controller: _listScroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(20, 16, 20, 32 + bottomInset),
            children: [
              const _InfoBanner(
                message:
                    'Solo propietarios o administradores pueden publicar. El título debe tener al menos 5 caracteres en el servidor.',
              ),
              const SizedBox(height: 18),
              _FormSection(
                icon: Icons.garage_rounded,
                title: 'Datos básicos',
                subtitle: 'Nombre visible para los conductores y una descripción opcional.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _title,
                      decoration: _fieldDec(
                        context,
                        label: 'Título del espacio',
                        hint: 'Ej: Cochera techada Miraflores',
                        icon: Icons.title_rounded,
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      validator: (v) {
                        if (v == null || v.trim().length < 5) {
                          return 'Mínimo 5 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _description,
                      decoration: _fieldDec(
                        context,
                        label: 'Descripción (opcional)',
                        hint: 'Seguridad, acceso, horarios…',
                        icon: Icons.notes_rounded,
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _FormSection(
                icon: Icons.pin_drop_rounded,
                title: 'Ubicación',
                subtitle:
                    'Busca la dirección (3+ letras) y elige una sugerencia para rellenar datos y coordenadas.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Coordenadas GPS manuales'),
                      subtitle: Text(
                        'Si está apagado, usa el buscador de abajo.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                      value: _useCoordinates,
                      onChanged: (v) => setState(() => _useCoordinates = v),
                    ),
                    if (_useCoordinates) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _lat,
                              decoration: _fieldDec(
                                context,
                                label: 'Latitud',
                                icon: Icons.explore_rounded,
                              ),
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                                signed: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _lng,
                              decoration: _fieldDec(
                                context,
                                label: 'Longitud',
                                icon: Icons.explore_outlined,
                              ),
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                                signed: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _address,
                      decoration: _fieldDec(
                        context,
                        label: 'Buscar dirección',
                        hint: 'Ej: Larco, Miraflores, Lima',
                        icon: Icons.search_rounded,
                        suffixIcon: _suggestLoading
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : null,
                      ),
                      maxLines: 2,
                      onChanged: _scheduleAddressSuggestions,
                    ),
                    if (_suggestError != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.error_outline_rounded, size: 18, color: cs.error),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _suggestError!,
                              style: TextStyle(
                                color: cs.error,
                                fontSize: 13,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_suggestHadNoResults) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Sin coincidencias. Prueba con más detalle (calle, distrito, ciudad).',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                    ],
                    if (_addressSuggestions.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      KeyedSubtree(
                        key: _suggestSectionKey,
                        child: Material(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 260),
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const ClampingScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: _addressSuggestions.length,
                              separatorBuilder: (_, _) =>
                                  Divider(height: 1, color: cs.outlineVariant),
                              itemBuilder: (context, i) {
                                final s = _addressSuggestions[i];
                                return ListTile(
                                  leading: Icon(
                                    Icons.place_rounded,
                                    color: cs.primary,
                                  ),
                                  title: Text(
                                    s.label,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${s.latitude.toStringAsFixed(5)}, ${s.longitude.toStringAsFixed(5)}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  onTap: () => _applySuggestion(s),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _district,
                      decoration: _fieldDec(
                        context,
                        label: 'Distrito (opcional)',
                        icon: Icons.map_rounded,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _city,
                            decoration: _fieldDec(
                              context,
                              label: 'Ciudad',
                              icon: Icons.location_city_rounded,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _country,
                            decoration: _fieldDec(
                              context,
                              label: 'País',
                              icon: Icons.public_rounded,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _FormSection(
                icon: Icons.category_rounded,
                title: 'Tipo y capacidad',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownMenuFormField<String>(
                      initialSelection: _type,
                      label: const Text('Tipo de espacio'),
                      leadingIcon: const Icon(Icons.layers_rounded),
                      dropdownMenuEntries: _spaceTypes.entries
                          .map(
                            (e) => DropdownMenuEntry<String>(
                              value: e.key,
                              label: e.value,
                            ),
                          )
                          .toList(),
                      onSelected: (v) {
                        if (v != null) {
                          setState(() => _type = v);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _capacity,
                      decoration: _fieldDec(
                        context,
                        label: 'Capacidad (motos)',
                        icon: Icons.two_wheeler_rounded,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Requerido' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _FormSection(
                icon: Icons.straighten_rounded,
                title: 'Dimensiones',
                subtitle: 'Metros. Alto es opcional.',
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _length,
                        decoration: _fieldDec(
                          context,
                          label: 'Largo',
                          suffixText: 'm',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _width,
                        decoration: _fieldDec(
                          context,
                          label: 'Ancho',
                          suffixText: 'm',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _height,
                        decoration: _fieldDec(
                          context,
                          label: 'Alto',
                          hint: 'opc.',
                          suffixText: 'm',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _FormSection(
                icon: Icons.payments_rounded,
                title: 'Tarifas',
                subtitle: 'Todos los precios son obligatorios.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownMenuFormField<String>(
                      initialSelection: _currency,
                      label: const Text('Moneda'),
                      leadingIcon: const Icon(Icons.currency_exchange_rounded),
                      dropdownMenuEntries: _currencyOrder
                          .map(
                            (c) => DropdownMenuEntry<String>(
                              value: c,
                              label: _currencyLabels[c] ?? c,
                            ),
                          )
                          .toList(),
                      onSelected: (v) {
                        if (v != null) {
                          setState(() => _currency = v);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth > 380;
                        const gap = 12.0;
                        final penSuffix = _currency == 'PEN' ? 'S/' : null;
                        Widget row2(Widget a, Widget b) {
                          if (wide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: a),
                                const SizedBox(width: gap),
                                Expanded(child: b),
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              a,
                              const SizedBox(height: gap),
                              b,
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            row2(
                              TextFormField(
                                controller: _priceHour,
                                decoration: _fieldDec(
                                  context,
                                  label: 'Por hora',
                                  icon: Icons.schedule_rounded,
                                  suffixText: penSuffix,
                                ),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                validator: (v) =>
                                    v == null || v.trim().isEmpty ? 'Requerido' : null,
                              ),
                              TextFormField(
                                controller: _priceDay,
                                decoration: _fieldDec(
                                  context,
                                  label: 'Por día',
                                  icon: Icons.today_rounded,
                                  suffixText: penSuffix,
                                ),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                validator: (v) =>
                                    v == null || v.trim().isEmpty ? 'Requerido' : null,
                              ),
                            ),
                            const SizedBox(height: gap),
                            row2(
                              TextFormField(
                                controller: _priceWeek,
                                decoration: _fieldDec(
                                  context,
                                  label: 'Por semana',
                                  icon: Icons.date_range_rounded,
                                  suffixText: penSuffix,
                                ),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                validator: (v) =>
                                    v == null || v.trim().isEmpty ? 'Requerido' : null,
                              ),
                              TextFormField(
                                controller: _priceMonth,
                                decoration: _fieldDec(
                                  context,
                                  label: 'Por mes',
                                  icon: Icons.calendar_month_rounded,
                                  suffixText: penSuffix,
                                ),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                validator: (v) =>
                                    v == null || v.trim().isEmpty ? 'Requerido' : null,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _FormSection(
                icon: Icons.photo_library_rounded,
                title: 'Fotos',
                subtitle:
                    'Opcional · hasta $_maxParkingPhotos · JPEG, PNG o WebP · máx. 5 MB c/u',
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < _remoteImageUrls.length; i++)
                      _RemotePhotoTile(
                        url: _remoteImageUrls[i],
                        onRemove: () => _removeRemoteImageAt(i),
                      ),
                    for (var i = 0; i < _pickedImages.length; i++)
                      _PickedPhotoTile(
                        bytes: _pickedImages[i].bytes,
                        onRemove: () => _removePickedImageAt(i),
                      ),
                    if (_pickedImages.length + _remoteImageUrls.length <
                        _maxParkingPhotos)
                      _AddPhotoSlot(
                        onTap: _submitting ? null : _pickImages,
                        colorScheme: cs,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _FormSection(
                icon: Icons.checklist_rtl_rounded,
                title: 'Normas y acceso',
                subtitle: 'Opcional. Reglas del espacio o cómo llegar.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _rules,
                      decoration: _fieldDec(
                        context,
                        label: 'Reglas del espacio',
                        hint: 'Ej: no fumar, horario de silencio…',
                        icon: Icons.gavel_rounded,
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _access,
                      decoration: _fieldDec(
                        context,
                        label: 'Instrucciones de acceso',
                        hint: 'Cómo entrar, timbre, código…',
                        icon: Icons.door_front_door_rounded,
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: cs.onPrimary,
                        ),
                      )
                    : Icon(
                        widget.existing == null
                            ? Icons.publish_rounded
                            : Icons.save_rounded,
                      ),
                label: Text(
                  _submitting
                      ? (widget.existing != null ? 'Guardando…' : 'Publicando…')
                      : (widget.existing != null
                          ? 'Guardar cambios'
                          : 'Publicar espacio'),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddPhotoSlot extends StatelessWidget {
  const _AddPhotoSlot({
    required this.onTap,
    required this.colorScheme,
  });

  final VoidCallback? onTap;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.4),
              width: 1.5,
            ),
            color: colorScheme.primaryContainer.withValues(alpha: 0.25),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_rounded,
                size: 30,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 4),
              Text(
                'Añadir',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemotePhotoTile extends StatelessWidget {
  const _RemotePhotoTile({
    required this.url,
    required this.onRemove,
  });

  final String url;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Material(
              elevation: 1,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) {
                    return child;
                  }
                  return Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: progress.expectedTotalBytes != null
                            ? progress.cumulativeBytesLoaded /
                                progress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            top: -4,
            right: -4,
            child: Material(
              elevation: 3,
              shape: const CircleBorder(),
              color: Colors.black87,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickedPhotoTile extends StatelessWidget {
  const _PickedPhotoTile({
    required this.bytes,
    required this.onRemove,
  });

  final Uint8List bytes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Material(
              elevation: 1,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: -4,
            right: -4,
            child: Material(
              elevation: 3,
              shape: const CircleBorder(),
              color: Colors.black87,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
