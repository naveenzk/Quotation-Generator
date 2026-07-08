import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/settings_repository.dart';
import '../../shared/widgets/common.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  // Company
  final _companyName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _website = TextEditingController();
  final _hoLabel = TextEditingController();
  final _hoAddress = TextEditingController();
  final _hoTel = TextEditingController();
  final _brLabel = TextEditingController();
  final _brAddress = TextEditingController();
  final _brTel = TextEditingController();
  final _ntn = TextEditingController();
  final _strn = TextEditingController();
  String _logoPath = '';

  // App settings
  final _currency = TextEditingController();
  final _taxPercent = TextEditingController();
  final _prefix = TextEditingController();
  final _terms = TextEditingController();
  final _salesperson = TextEditingController();
  final _backupLocation = TextEditingController();

  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(settingsRepositoryProvider);
    final company = await repo.getCompanyInfo();
    final settings = await repo.getAll();

    _companyName.text = company.name;
    _phone.text = company.phone;
    _email.text = company.email;
    _website.text = company.website;
    _hoLabel.text = company.headOfficeLabel;
    _hoAddress.text = company.headOfficeAddress;
    _hoTel.text = company.headOfficeTel;
    _brLabel.text = company.branchOfficeLabel;
    _brAddress.text = company.branchOfficeAddress;
    _brTel.text = company.branchOfficeTel;
    _ntn.text = company.ntn;
    _strn.text = company.strn;
    _logoPath = company.logoPath;

    _currency.text =
        settings[SettingKeys.currency] ?? AppDefaults.currency;
    _taxPercent.text =
        settings[SettingKeys.taxPercent] ?? AppDefaults.taxPercent;
    _prefix.text =
        settings[SettingKeys.quotationPrefix] ?? AppDefaults.quotationPrefix;
    _terms.text =
        settings[SettingKeys.defaultTerms] ?? AppDefaults.defaultTerms;
    _salesperson.text = settings[SettingKeys.defaultSalesperson] ?? '';
    _backupLocation.text = settings[SettingKeys.backupLocation] ?? '';

    if (mounted) setState(() => _loaded = true);
  }

  @override
  void dispose() {
    for (final c in [
      _companyName, _phone, _email, _website, _hoLabel, _hoAddress, _hoTel,
      _brLabel, _brAddress, _brTel, _ntn, _strn, _currency, _taxPercent,
      _prefix, _terms, _salesperson, _backupLocation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      dialogTitle: 'Select company logo',
    );
    final path = result?.files.firstOrNull?.path;
    if (path == null) return;
    final stored = await ref.read(imageServiceProvider).importImage(path);
    if (!mounted) return;
    setState(() => _logoPath = stored);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final repo = ref.read(settingsRepositoryProvider);
    await repo.saveCompanyInfo(CompanyInfosCompanion(
      name: Value(_companyName.text.trim()),
      logoPath: Value(_logoPath),
      phone: Value(_phone.text.trim()),
      email: Value(_email.text.trim()),
      website: Value(_website.text.trim()),
      headOfficeLabel: Value(_hoLabel.text.trim()),
      headOfficeAddress: Value(_hoAddress.text.trim()),
      headOfficeTel: Value(_hoTel.text.trim()),
      branchOfficeLabel: Value(_brLabel.text.trim()),
      branchOfficeAddress: Value(_brAddress.text.trim()),
      branchOfficeTel: Value(_brTel.text.trim()),
      ntn: Value(_ntn.text.trim()),
      strn: Value(_strn.text.trim()),
    ));
    await repo.set(SettingKeys.currency, _currency.text.trim());
    await repo.set(SettingKeys.taxPercent, _taxPercent.text.trim());
    await repo.set(SettingKeys.quotationPrefix, _prefix.text.trim());
    await repo.set(SettingKeys.defaultTerms, _terms.text);
    await repo.set(
        SettingKeys.defaultSalesperson, _salesperson.text.trim());
    await repo.set(
        SettingKeys.backupLocation, _backupLocation.text.trim());

    if (!mounted) return;
    setState(() => _saving = false);
    showSuccess(context, 'Settings saved');
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return PageScaffold(
      title: 'Settings',
      subtitle: 'Company profile, defaults and backup',
      actions: [
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.save_outlined, size: 18),
          label: const Text('Save Settings'),
        ),
      ],
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            _section('Company Information', [
              LayoutBuilder(builder: (context, constraints) {
                final logo = Column(
                  children: [
                    StoredImage(
                      path: _logoPath,
                      width: 130,
                      height: 48,
                      fit: BoxFit.contain,
                      borderRadius: BorderRadius.circular(8),
                      fallbackIcon: Icons.business_outlined,
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton(
                      onPressed: _pickLogo,
                      child: const Text('Change Logo'),
                    ),
                  ],
                );
                final fields = Column(
                  children: [
                    _row([
                      _field(_companyName, 'Company Name *',
                          validator: (v) =>
                              Validators.required(v, 'Company name')),
                      _field(_phone, 'Phone', validator: Validators.phone),
                    ]),
                    const SizedBox(height: 10),
                    _row([
                      _field(_email, 'Email', validator: Validators.email),
                      _field(_website, 'Website'),
                    ]),
                    const SizedBox(height: 10),
                    _row([
                      _field(_ntn, 'NTN'),
                      _field(_strn, 'STRN'),
                    ]),
                  ],
                );
                if (constraints.maxWidth < 600) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [logo, const SizedBox(height: 12), fields],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    logo,
                    const SizedBox(width: 16),
                    Expanded(child: fields),
                  ],
                );
              }),
            ]),
            _section('Offices (shown on PDF footer)', [
              _row([
                _field(_hoLabel, 'Head Office Label'),
                _field(_brLabel, 'Branch Office Label'),
              ]),
              const SizedBox(height: 10),
              _row([
                _field(_hoAddress, 'Head Office Address', maxLines: 3),
                _field(_brAddress, 'Branch Office Address', maxLines: 3),
              ]),
              const SizedBox(height: 10),
              _row([
                _field(_hoTel, 'Head Office Tel'),
                _field(_brTel, 'Branch Office Tel'),
              ]),
            ]),
            _section('Quotation Defaults', [
              _row([
                _field(_currency, 'Currency Symbol',
                    validator: (v) =>
                        Validators.required(v, 'Currency')),
                _field(_taxPercent, 'Default Tax %',
                    validator: (v) =>
                        Validators.percent(v, optional: false)),
                _field(_prefix, 'Quotation Prefix',
                    validator: (v) =>
                        Validators.required(v, 'Prefix')),
                _field(_salesperson, 'Default Sales Person'),
              ]),
              const SizedBox(height: 10),
              _field(_terms, 'Default Terms & Conditions', maxLines: 8),
            ]),
            _section('Backup & Restore', [
              _BackupSection(backupLocationCtrl: _backupLocation),
            ]),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13.5)),
              const SizedBox(height: 10),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  /// Lays [children] out side by side, collapsing to fewer columns (and
  /// eventually one per line) as the window narrows so fields never get
  /// squeezed unreadably thin.
  Widget _row(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth < 520
            ? 1
            : constraints.maxWidth < 820
                ? 2
                : children.length;
        if (cols >= children.length) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: children[i]),
              ],
            ],
          );
        }
        final itemWidth = (constraints.maxWidth - (cols - 1) * 10) / cols;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in children) SizedBox(width: itemWidth, child: c),
          ],
        );
      },
    );
  }

  Widget _field(TextEditingController ctrl, String label,
      {int maxLines = 1, String? Function(String?)? validator}) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(labelText: label),
      maxLines: maxLines,
      validator: validator,
    );
  }
}

class _BackupSection extends ConsumerStatefulWidget {
  const _BackupSection({required this.backupLocationCtrl});

  final TextEditingController backupLocationCtrl;

  @override
  ConsumerState<_BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<_BackupSection> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: widget.backupLocationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Backup Location',
                  hintText: 'Folder used for quick backups',
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () async {
                final dir = await FilePicker.platform.getDirectoryPath(
                    dialogTitle: 'Choose backup folder');
                if (dir != null) {
                  widget.backupLocationCtrl.text = dir;
                  await ref
                      .read(settingsRepositoryProvider)
                      .set(SettingKeys.backupLocation, dir);
                }
              },
              child: const Text('Browse'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : () => _run(_createBackup),
              icon: const Icon(Icons.backup_outlined, size: 18),
              label: const Text('Create Backup'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(_restoreBackup),
              icon: const Icon(Icons.restore_outlined, size: 18),
              label: const Text('Restore Backup'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(_mergeBackup),
              icon: const Icon(Icons.merge_outlined, size: 18),
              label: const Text('Merge Backup'),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.only(left: 8, top: 10),
                child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'A backup contains everything — the database and all product '
          'images. "Restore" replaces this computer\'s data with the '
          'backup (restart required). "Merge" adds a backup\'s catalog '
          'and quotations into what\'s already here, without deleting or '
          'overwriting anything — use this to give someone your data '
          'while keeping theirs.',
          style: TextStyle(
              fontSize: 12, color: AppColors.of(context).textSecondary),
        ),
      ],
    );
  }

  Future<void> _createBackup() async {
    var target = widget.backupLocationCtrl.text.trim();
    if (target.isEmpty) {
      target = await FilePicker.platform.getDirectoryPath(
              dialogTitle: 'Choose backup folder') ??
          '';
      if (target.isEmpty) return;
      widget.backupLocationCtrl.text = target;
    }
    final result =
        await ref.read(backupServiceProvider).createBackup(target);
    if (!mounted) return;
    result.when(
      success: (path) => showSuccess(context, 'Backup created: $path'),
      failure: (msg, [_]) => showError(context, msg),
    );
  }

  Future<void> _restoreBackup() async {
    final dir = await FilePicker.platform
        .getDirectoryPath(dialogTitle: 'Select backup folder to restore');
    if (dir == null || !mounted) return;
    final confirmed = await confirmDialog(
      context,
      title: 'Restore backup?',
      message:
          'Current data will be replaced by the backup. The app will need '
          'to be restarted. Continue?',
      confirmLabel: 'Restore',
    );
    if (!confirmed || !mounted) return;
    final result =
        await ref.read(backupServiceProvider).restoreBackup(dir);
    if (!mounted) return;
    result.when(
      success: (_) => _showRestartDialog(),
      failure: (msg, [_]) => showError(context, msg),
    );
  }

  Future<void> _mergeBackup() async {
    final dir = await FilePicker.platform
        .getDirectoryPath(dialogTitle: 'Select backup folder to merge in');
    if (dir == null || !mounted) return;
    final confirmed = await confirmDialog(
      context,
      title: 'Merge backup?',
      message:
          'Categories, products and quotations from the selected backup '
          'will be added here. Nothing already on this computer will be '
          'deleted or overwritten. Continue?',
      confirmLabel: 'Merge',
    );
    if (!confirmed || !mounted) return;
    final result = await ref.read(backupServiceProvider).mergeBackup(dir);
    if (!mounted) return;
    result.when(
      success: (summary) => showSuccess(
          context,
          'Merged: ${summary.categories} new categories, '
          '${summary.products} new products, '
          '${summary.quotations} quotations added.'),
      failure: (msg, [_]) => showError(context, msg),
    );
  }

  void _showRestartDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        title: Text('Restart required'),
        content: Text(
            'Data was restored successfully. Please close and reopen '
            'Quotation Generator to load the restored data.'),
      ),
    );
  }
}
