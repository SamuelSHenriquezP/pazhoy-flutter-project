import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/style_provider.dart';
import 'advanced_style_editor.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

TextStyle _safeGetFont(String family, [TextStyle? textStyle]) {
  // Preview bundled faces without downloading every font in the carousel.
  // The card loads the remaining families when the user selects them.
  if (!const ['Lato', 'Pacifico', 'Anton', 'Lobster'].contains(family)) {
    return textStyle ?? const TextStyle();
  }
  try {
    return GoogleFonts.getFont(family, textStyle: textStyle);
  } catch (_) {
    return textStyle ?? const TextStyle();
  }
}

class ModernStyleEditor extends StatefulWidget {
  const ModernStyleEditor({super.key});

  @override
  State<ModernStyleEditor> createState() => _ModernStyleEditorState();
}

class _ModernStyleEditorState extends State<ModernStyleEditor> {
  int _selectedIndex = 0;
  static const _categories = [
    (
      icon: Icons.text_fields_rounded,
      label: 'Texto',
      title: 'Dale voz a tu frase',
    ),
    (
      icon: Icons.format_paint_outlined,
      label: 'Fondo',
      title: 'Un fondo que acompañe',
    ),
    (
      icon: Icons.space_dashboard_outlined,
      label: 'Espacio',
      title: 'Encuentra el equilibrio',
    ),
    (
      icon: Icons.auto_awesome_outlined,
      label: 'Efectos',
      title: 'Los pequeños detalles',
    ),
    (
      icon: Icons.bookmark_border_rounded,
      label: 'Estilos',
      title: 'Tu colección de estilos',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StyleProvider>();
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF32505A),
          brightness: Brightness.light,
          primary: const Color(0xFF202728),
          surface: Colors.white,
        ),
        textTheme: theme.textTheme.apply(
          bodyColor: const Color(0xFF202728),
          displayColor: const Color(0xFF202728),
        ),
        sliderTheme: theme.sliderTheme.copyWith(
          activeTrackColor: const Color(0xFF32505A),
          thumbColor: const Color(0xFF32505A),
          inactiveTrackColor: const Color(0xFFE8ECEB),
          trackHeight: 3,
        ),
        chipTheme: theme.chipTheme.copyWith(
          backgroundColor: const Color(0xFFF4F5F3),
          selectedColor: const Color(0xFFE0E9E5),
          side: BorderSide.none,
          showCheckmark: false,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          labelStyle: theme.textTheme.labelLarge?.copyWith(
            fontSize: 12,
            color: const Color(0xFF202728),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE7EAE7)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 6, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _categories[_selectedIndex].title,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF687773),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Deshacer',
                          icon: const Icon(Icons.undo_rounded, size: 19),
                          onPressed: provider.canUndo ? provider.undo : null,
                        ),
                        IconButton(
                          tooltip: 'Rehacer',
                          icon: const Icon(Icons.redo_rounded, size: 19),
                          onPressed: provider.canRedo ? provider.redo : null,
                        ),
                        IconButton(
                          tooltip: 'Restablecer estilo',
                          icon: const Icon(Icons.restart_alt_rounded, size: 19),
                          onPressed: () => _resetStyle(context),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: (MediaQuery.sizeOf(context).height * 0.27).clamp(
                      145.0,
                      245.0,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: _buildSubmenuContent(_selectedIndex),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: List.generate(_categories.length, (index) {
                final selected = _selectedIndex == index;
                final category = _categories[index];
                return Expanded(
                  child: Semantics(
                    selected: selected,
                    child: Material(
                      color: selected
                          ? const Color(0xFF202728)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        key: ValueKey('editor-category-$index'),
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => setState(() => _selectedIndex = index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                category.icon,
                                size: 21,
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF7E8986),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                category.label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white
                                      : const Color(0xFF7E8986),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _resetStyle(BuildContext context) async {
    final provider = context.read<StyleProvider>();
    final reset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restablecer estilo'),
        content: const Text('La tarjeta volverá a su diseño original.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Restablecer'),
          ),
        ],
      ),
    );
    if (reset == true && mounted) provider.resetStyle();
  }

  Widget _buildSubmenuContent(int index) => switch (index) {
    0 => const _TextSubmenu(key: ValueKey(0)),
    1 => const _BackgroundSubmenu(key: ValueKey(1)),
    2 => const _SpacingSubmenu(key: ValueKey(2)),
    3 => const _EffectsSubmenu(key: ValueKey(3)),
    _ => const _StylesSubmenu(key: ValueKey(4)),
  };
}

class _StylesSubmenu extends StatelessWidget {
  const _StylesSubmenu({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StyleProvider>();
    return ListView(
      key: const PageStorageKey('editor-styles'),
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      children: [
        const Text(
          'INSPIRACIÓN',
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 1.5,
            color: Color(0xFF687773),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in StyleProvider.presets)
              ActionChip(
                avatar: CircleAvatar(
                  backgroundColor: preset.style.backgroundColor,
                  child: Icon(
                    Icons.format_quote,
                    size: 13,
                    color: preset.style.textColor,
                  ),
                ),
                label: Text(preset.name),
                onPressed: () => provider.applyPreset(preset),
              ),
          ],
        ),
        const StyleEditorControls(section: 4),
      ],
    );
  }
}

// --- Submenus (Ported Logic) ---

class _TextSubmenu extends StatelessWidget {
  const _TextSubmenu({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StyleProvider>();
    final fonts = [
      'Lato',
      'Roboto',
      'Merriweather',
      'Montserrat',
      'Oswald',
      'Playfair Display',
      'Dancing Script',
      'Pacifico',
      'Anton',
      'Lobster',
      'Cinzel',
      'Great Vibes',
      'Cormorant Garamond',
    ];

    return ListView(
      key: const PageStorageKey('editor-section-0'),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Tipografía',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: provider.style.fontFamily,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: fonts.length,
            separatorBuilder: (c, i) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final font = fonts[index];
              final isSelected = provider.style.fontFamily == font;

              return ChoiceChip(
                label: Text(font, style: _safeGetFont(font)),
                selected: isSelected,
                onSelected: (_) => provider.setFontFamily(font),
                showCheckmark: false,
                selectedColor: Colors.black,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Color',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: provider.style.fontFamily,
          ),
        ),
        const SizedBox(height: 8),
        _ColorPickerRow(
          selectedColor: provider.style.textColor,
          onColorChanged: provider.setTextColor,
          colors: const [
            Colors.black87,
            Colors.white,
            Colors.grey,
            Colors.blueGrey,
            Colors.brown,
            Colors.indigo,
            Colors.redAccent,
            Colors.amber,
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Alineación',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: provider.style.fontFamily,
          ),
        ),
        const SizedBox(height: 8),
        SegmentedButton<TextAlign>(
          segments: const [
            ButtonSegment(
              value: TextAlign.left,
              icon: Icon(Icons.format_align_left),
            ),
            ButtonSegment(
              value: TextAlign.center,
              icon: Icon(Icons.format_align_center),
            ),
            ButtonSegment(
              value: TextAlign.right,
              icon: Icon(Icons.format_align_right),
            ),
            ButtonSegment(
              value: TextAlign.justify,
              icon: Icon(Icons.format_align_justify),
            ),
          ],
          selected: {provider.style.textAlign},
          onSelectionChanged: (Set<TextAlign> newSelection) {
            provider.setTextAlign(newSelection.first);
          },
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tamaño',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: provider.style.fontFamily,
              ),
            ),
            Text(
              '${provider.style.fontSize.toInt()}px',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        Slider(
          onChangeStart: (_) => context.read<StyleProvider>().beginEdit(),
          onChangeEnd: (_) => context.read<StyleProvider>().endEdit(),
          value: provider.style.fontSize,
          min: 10.0,
          max: 36.0,
          activeColor: Colors.black,
          onChanged: provider.setFontSize,
        ),
        const StyleEditorControls(section: 0),
      ],
    );
  }
}

class _BackgroundSubmenu extends StatefulWidget {
  const _BackgroundSubmenu({super.key});

  @override
  State<_BackgroundSubmenu> createState() => _BackgroundSubmenuState();
}

class _BackgroundSubmenuState extends State<_BackgroundSubmenu> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StyleProvider>();
    final hasImage = provider.style.backgroundImagePath != null;

    return ListView(
      key: const PageStorageKey('editor-section-2'),
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: provider.pickBackgroundImage,
                icon: const Icon(Icons.image),
                label: const Text('Elegir imagen de la galería'),
                style: FilledButton.styleFrom(backgroundColor: Colors.black),
              ),
            ),
            if (hasImage) ...[
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: provider.removeBackgroundImage,
                icon: const Icon(Icons.delete),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Color Sólido',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _ColorPickerRow(
          selectedColor: provider.style.backgroundColor,
          onColorChanged: provider.setBackgroundColor,
          colors: [
            Colors.white,
            Colors.black,
            Colors.grey[200]!,
            Colors.amber[100]!,
            Colors.blue[50]!,
            Colors.pink[50]!,
            Colors.teal[50]!,
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Degradados',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _GradientPickerRow(
          selectedIndex: provider.style.backgroundGradient,
          onGradientChanged: provider.setBackgroundGradient,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Superposición de color',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            Text(
              '${(provider.style.opacity * 100).toInt()}%',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        Slider(
          onChangeStart: (_) => context.read<StyleProvider>().beginEdit(),
          onChangeEnd: (_) => context.read<StyleProvider>().endEdit(),
          value: provider.style.opacity,
          min: 0.0,
          max: 1.0,
          activeColor: Colors.black,
          onChanged: (val) => provider.setOpacity(val),
        ),
        const StyleEditorControls(section: 2),
      ],
    );
  }
}

class _SpacingSubmenu extends StatelessWidget {
  const _SpacingSubmenu({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StyleProvider>();
    return ListView(
      key: const PageStorageKey('editor-section-1'),
      padding: const EdgeInsets.all(16),
      children: [
        _SliderRow(
          label: 'Margen general',
          value: provider.style.contentPadding,
          min: 0.0,
          max: 64.0,
          onChanged: provider.setContentPadding,
        ),
        _SliderRow(
          label: 'Interlineado',
          value: provider.style.lineHeight,
          min: 1.0,
          max: 3.0,
          onChanged: provider.setLineHeight,
        ),
        _SliderRow(
          label: 'Espacio entre letras',
          value: provider.style.letterSpacing,
          min: -2.0,
          max: 10.0,
          onChanged: provider.setLetterSpacing,
        ),
        const StyleEditorControls(section: 1),
      ],
    );
  }
}

class _EffectsSubmenu extends StatelessWidget {
  const _EffectsSubmenu({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StyleProvider>();
    final shadowColor = provider.style.textShadowColor;
    final outlineColor = provider.style.textOutlineColor;

    return ListView(
      key: const PageStorageKey('editor-section-3'),
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Sombra',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            if (shadowColor != null)
              TextButton(
                onPressed: () => provider.setTextShadowColor(null),
                child: const Text(
                  'Quitar',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
        _ColorPickerRow(
          selectedColor: shadowColor ?? Colors.transparent,
          onColorChanged: provider.setTextShadowColor,
          colors: const [
            Colors.black,
            Colors.black54,
            Colors.grey,
            Colors.white,
          ],
          includeTransparent: true,
        ),
        if (shadowColor != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Difuminado', style: TextStyle(fontSize: 12)),
              Text(
                '${(provider.style.textShadowBlur / 20 * 100).toInt()}%',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          Slider(
            onChangeStart: (_) => context.read<StyleProvider>().beginEdit(),
            onChangeEnd: (_) => context.read<StyleProvider>().endEdit(),
            value: provider.style.textShadowBlur,
            min: 0.0,
            max: 20.0,
            activeColor: Colors.black,
            onChanged: provider.setTextShadowBlur,
          ),
        ],
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Contorno',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            if (outlineColor != null)
              TextButton(
                onPressed: () => provider.setTextOutlineColor(null),
                child: const Text(
                  'Quitar',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
        _ColorPickerRow(
          selectedColor: outlineColor ?? Colors.transparent,
          onColorChanged: provider.setTextOutlineColor,
          colors: const [
            Colors.black,
            Colors.white,
            Colors.grey,
            Colors.indigo,
          ],
          includeTransparent: true,
        ),
        if (outlineColor != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Grosor', style: TextStyle(fontSize: 12)),
              Text(
                '${((provider.style.textOutlineWidth - 0.5) / 4.5 * 100).toInt()}%',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          Slider(
            onChangeStart: (_) => context.read<StyleProvider>().beginEdit(),
            onChangeEnd: (_) => context.read<StyleProvider>().endEdit(),
            value: provider.style.textOutlineWidth,
            min: 0.5,
            max: 5.0,
            activeColor: Colors.black,
            onChanged: provider.setTextOutlineWidth,
          ),
        ],
        const StyleEditorControls(section: 3),
      ],
    );
  }
}

// --- Helpers ---

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        SizedBox(
          height: 30,
          child: Slider(
            onChangeStart: (_) => context.read<StyleProvider>().beginEdit(),
            onChangeEnd: (_) => context.read<StyleProvider>().endEdit(),
            value: value,
            min: min,
            max: max,
            activeColor: Colors.black,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _ColorPickerRow extends StatelessWidget {
  final Color selectedColor;
  final ValueChanged<Color> onColorChanged;
  final List<Color> colors;
  final bool includeTransparent;

  const _ColorPickerRow({
    required this.selectedColor,
    required this.onColorChanged,
    required this.colors,
    this.includeTransparent = false,
  });

  void _showColorPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        Color tempColor = selectedColor;
        return AlertDialog(
          title: const Text('Elige un color'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: selectedColor,
              onColorChanged: (color) => tempColor = color,
              labelTypes: const [],
              pickerAreaHeightPercent: 0.8,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                onColorChanged(tempColor);
                Navigator.of(context).pop();
              },
              child: const Text('Seleccionar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: colors.length + 1,
        separatorBuilder: (c, i) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == colors.length) {
            return GestureDetector(
              onTap: () => _showColorPicker(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const SweepGradient(
                    colors: [
                      Colors.red,
                      Colors.yellow,
                      Colors.green,
                      Colors.blue,
                      Colors.purple,
                      Colors.red,
                    ],
                  ),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            );
          }

          final color = colors[index];
          final isSelected = selectedColor.toARGB32() == color.toARGB32();

          if (color == Colors.transparent && includeTransparent) {
            return GestureDetector(
              onTap: () => onColorChanged(color),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.black : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: const Icon(Icons.block, color: Colors.red, size: 20),
              ),
            );
          }

          return GestureDetector(
            onTap: () => onColorChanged(color),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.black : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GradientPickerRow extends StatelessWidget {
  final int? selectedIndex;
  final ValueChanged<int?> onGradientChanged;

  const _GradientPickerRow({
    required this.selectedIndex,
    required this.onGradientChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: StyleProvider.predefinedGradients.length + 1,
        separatorBuilder: (c, i) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            // "None" option
            final isSelected = selectedIndex == null;
            return GestureDetector(
              onTap: () => onGradientChanged(null),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.black : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: const Icon(Icons.block, color: Colors.red, size: 20),
              ),
            );
          }

          final gradientIndex = index - 1;
          final isSelected = selectedIndex == gradientIndex;
          final gradient = StyleProvider.predefinedGradients[gradientIndex];

          return GestureDetector(
            onTap: () => onGradientChanged(gradientIndex),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: gradient,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.black : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: gradient.colors.first.withValues(alpha: 0.4),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}
