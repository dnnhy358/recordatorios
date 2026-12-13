import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/localization/app_localizations.dart';
import '../data/models/enums.dart';
import '../providers/settings_provider.dart';

/// Pantalla de personalizacion completa: tema, color, fondo, tipografia,
/// radio de esquinas, densidad y estilo de tarjetas.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SettingsProvider>();
    final s = sp.settings;
    final en = s.language == AppLanguage.en;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(context.tr('appearance'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          _section(context, context.tr('theme')),
          Card(
            child: Column(
              children: [
                RadioListTile<AppThemeMode>(
                  value: AppThemeMode.light,
                  groupValue: s.themeMode,
                  title: Text(context.tr('theme_light')),
                  onChanged: (v) => sp.setThemeMode(v!),
                ),
                RadioListTile<AppThemeMode>(
                  value: AppThemeMode.dark,
                  groupValue: s.themeMode,
                  title: Text(context.tr('theme_dark')),
                  onChanged: (v) => sp.setThemeMode(v!),
                ),
                RadioListTile<AppThemeMode>(
                  value: AppThemeMode.system,
                  groupValue: s.themeMode,
                  title: Text(context.tr('theme_system')),
                  onChanged: (v) => sp.setThemeMode(v!),
                ),
              ],
            ),
          ),
          _section(context, context.tr('accent_color')),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.color_lens_rounded),
                  title: Text(context.tr('dynamic_color')),
                  value: s.useDynamicColor,
                  onChanged: sp.setDynamic,
                ),
                ListTile(
                  leading: CircleAvatar(backgroundColor: Color(s.accentColorValue)),
                  title: Text(context.tr('accent_color')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickAccent(context, sp),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final entry in AppTheme.presets.entries)
                        GestureDetector(
                          onTap: () => sp.update(s.copyWith(
                              themePresetName: entry.key,
                              accentColorValue: entry.value.value,
                              useDynamicColor: false)),
                          child: Tooltip(
                            message: entry.key,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: entry.value,
                                shape: BoxShape.circle,
                                border: s.themePresetName == entry.key
                                    ? Border.all(width: 3, color: Colors.black45)
                                    : null,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _section(context, context.tr('background')),
          Card(
            child: Column(
              children: [
                RadioListTile<BackgroundType>(
                  value: BackgroundType.color,
                  groupValue: s.backgroundType,
                  title: Text(context.tr('background_color')),
                  onChanged: (v) => sp.setBackground(v!),
                ),
                if (s.backgroundType == BackgroundType.color)
                  ListTile(
                    leading: CircleAvatar(
                        backgroundColor: Color(s.backgroundColorValue)),
                    title: Text(en ? 'Pick a color' : 'Elegir color'),
                    onTap: () => _pickBackgroundColor(context, sp),
                  ),
                RadioListTile<BackgroundType>(
                  value: BackgroundType.gradient,
                  groupValue: s.backgroundType,
                  title: Text(context.tr('background_gradient')),
                  onChanged: (v) => sp.setBackground(v!),
                ),
                if (s.backgroundType == BackgroundType.gradient)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Row(
                      children: [
                        for (var i = 0; i < s.gradientColors.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => _pickGradientColor(context, sp, i),
                              child: CircleAvatar(
                                  backgroundColor:
                                      Color(s.gradientColors[i])),
                            ),
                          ),
                      ],
                    ),
                  ),
                RadioListTile<BackgroundType>(
                  value: BackgroundType.image,
                  groupValue: s.backgroundType,
                  title: Text(context.tr('background_image')),
                  onChanged: (v) => sp.setBackground(v!),
                ),
                if (s.backgroundType == BackgroundType.image)
                  ListTile(
                    leading: const Icon(Icons.image_rounded),
                    title: Text(en ? 'Choose image' : 'Elegir imagen'),
                    subtitle: Text(s.backgroundImagePath ?? ''),
                    onTap: () async {
                      final file = await ImagePicker().pickImage(
                          source: ImageSource.gallery, imageQuality: 85);
                      if (file != null) {
                        sp.update(s.copyWith(backgroundImagePath: file.path));
                      }
                    },
                  ),
              ],
            ),
          ),
          _section(context, context.tr('typography')),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.text_fields_rounded),
                  title: Text(en ? 'Font' : 'Tipografia'),
                  trailing: DropdownButton<String>(
                    value: s.fontFamily,
                    items: const [
                      DropdownMenuItem(value: 'Default', child: Text('Default')),
                      DropdownMenuItem(value: 'Roboto', child: Text('Roboto')),
                      DropdownMenuItem(value: 'Serif', child: Text('Serif')),
                      DropdownMenuItem(value: 'Monospace', child: Text('Monospace')),
                    ],
                    onChanged: (v) => sp.update(s.copyWith(fontFamily: v)),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.format_size_rounded),
                  title: Text(context.tr('font_size')),
                  subtitle: Slider(
                    value: s.fontScale,
                    min: 0.85,
                    max: 1.4,
                    divisions: 11,
                    label: '${(s.fontScale * 100).round()}%',
                    onChanged: (v) => sp.setFontScale(v),
                  ),
                ),
              ],
            ),
          ),
          _section(context, context.tr('corner_radius')),
          Card(
            child: ListTile(
              leading: const Icon(Icons.rounded_corner_rounded),
              title: Text('${s.cornerRadius.round()} px'),
              subtitle: Slider(
                value: s.cornerRadius,
                min: 0,
                max: 32,
                divisions: 32,
                onChanged: sp.setCorner,
              ),
            ),
          ),
          _section(context, context.tr('density')),
          Card(
            child: SegmentedButton<Density>(
              segments: [
                ButtonSegment(
                    value: Density.comfortable,
                    label: Text(context.tr('density_comfortable'))),
                ButtonSegment(
                    value: Density.compact,
                    label: Text(context.tr('density_compact'))),
              ],
              selected: {s.density},
              onSelectionChanged: (v) => sp.setDensity(v.first),
            ),
          ),
          _section(context, context.tr('card_style')),
          Card(
            child: SegmentedButton<CardStyle>(
              segments: [
                ButtonSegment(
                    value: CardStyle.elevated,
                    label: Text(context.tr('card_elevated'))),
                ButtonSegment(
                    value: CardStyle.outlined,
                    label: Text(context.tr('card_outlined'))),
                ButtonSegment(
                    value: CardStyle.flat, label: Text(context.tr('card_flat'))),
              ],
              selected: {s.cardStyle},
              onSelectionChanged: (v) => sp.setCardStyle(v.first),
            ),
          ),
          _section(context, context.tr('navigation')),
          Card(
            child: Column(
              children: [
                RadioListTile<NavBarStyle>(
                  value: NavBarStyle.pill,
                  groupValue: s.navBarStyle,
                  title: Text(context.tr('nav_pill')),
                  subtitle: Text(en
                      ? 'Floating liquid-glass pill'
                      : 'Pildora de cristal flotante'),
                  onChanged: (v) => sp.setNavBarStyle(v!),
                ),
                RadioListTile<NavBarStyle>(
                  value: NavBarStyle.classic,
                  groupValue: s.navBarStyle,
                  title: Text(context.tr('nav_classic')),
                  subtitle: Text(en ? 'Bottom bar' : 'Barra inferior'),
                  onChanged: (v) => sp.setNavBarStyle(v!),
                ),
              ],
            ),
          ),
          _section(context, context.tr('surfaces')),
          Card(
            child: Column(
              children: [
                RadioListTile<SurfaceStyle>(
                  value: SurfaceStyle.frosted,
                  groupValue: s.surfaceStyle,
                  title: Text(context.tr('surface_frosted')),
                  subtitle: Text(en
                      ? 'Translucent glass + luminous border'
                      : 'Cristal translucido + borde luminoso'),
                  onChanged: (v) => sp.setSurfaceStyle(v!),
                ),
                RadioListTile<SurfaceStyle>(
                  value: SurfaceStyle.blur,
                  groupValue: s.surfaceStyle,
                  title: Text(context.tr('surface_blur')),
                  subtitle: Text(en
                      ? 'Clean translucent surfaces'
                      : 'Superficies translucidas limpias'),
                  onChanged: (v) => sp.setSurfaceStyle(v!),
                ),
                RadioListTile<SurfaceStyle>(
                  value: SurfaceStyle.solid,
                  groupValue: s.surfaceStyle,
                  title: Text(context.tr('surface_solid')),
                  subtitle: Text(en
                      ? 'Opaque surfaces without blur'
                      : 'Superficies opacas sin desenfoque'),
                  onChanged: (v) => sp.setSurfaceStyle(v!),
                ),
                if (s.surfaceStyle != SurfaceStyle.solid)
                  ListTile(
                    leading: const Icon(Icons.blur_on_rounded),
                    title: Text(context.tr('surface_intensity')),
                    subtitle: Slider(
                      value: s.surfaceBlur,
                      min: 0,
                      max: 40,
                      divisions: 40,
                      label: '${s.surfaceBlur.round()} px',
                      onChanged: sp.setSurfaceBlur,
                    ),
                  ),
                SwitchListTile(
                  secondary: const Icon(Icons.auto_awesome_rounded),
                  title: Text(context.tr('ambient_glow')),
                  subtitle: Text(en
                      ? 'Soft pink & purple lights behind surfaces'
                      : 'Luces rosa y violeta tras las superficies'),
                  value: s.ambientGlow,
                  onChanged: sp.setAmbientGlow,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
        child: Text(title.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: Theme.of(context).hintColor,
            )),
      );

  void _pickAccent(BuildContext context, SettingsProvider sp) async {
    var color = Color(sp.settings.accentColorValue);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('accent_color')),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: color,
            onColorChanged: (c) => color = c,
            enableAlpha: false,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('cancel'))),
          FilledButton(
            onPressed: () {
              sp.setAccent(color.value);
              Navigator.pop(ctx);
            },
            child: Text(context.tr('save')),
          ),
        ],
      ),
    );
  }

  void _pickBackgroundColor(BuildContext context, SettingsProvider sp) async {
    var color = Color(sp.settings.backgroundColorValue);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('background_color')),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: color,
            onColorChanged: (c) => color = c,
            enableAlpha: false,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('cancel'))),
          FilledButton(
            onPressed: () {
              sp.update(sp.settings.copyWith(backgroundColorValue: color.value));
              Navigator.pop(ctx);
            },
            child: Text(context.tr('save')),
          ),
        ],
      ),
    );
  }

  void _pickGradientColor(
      BuildContext context, SettingsProvider sp, int index) async {
    var color = Color(sp.settings.gradientColors[index]);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('background_gradient')),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: color,
            onColorChanged: (c) => color = c,
            enableAlpha: false,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('cancel'))),
          FilledButton(
            onPressed: () {
              final colors = List<int>.from(sp.settings.gradientColors);
              colors[index] = color.value;
              sp.update(sp.settings.copyWith(gradientColors: colors));
              Navigator.pop(ctx);
            },
            child: Text(context.tr('save')),
          ),
        ],
      ),
    );
  }
}
