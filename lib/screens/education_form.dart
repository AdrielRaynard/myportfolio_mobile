import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/screens/education_list.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/validation/education_validators.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key, this.initial});

  final Education? initial;

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _school = TextEditingController();
  final _major = TextEditingController();
  final _start = TextEditingController();
  final _graduation = TextEditingController();
  final _description = TextEditingController();
  EducationLevel _level = EducationLevel.s1;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.initial;
    if (entry == null) return;
    _school.text = entry.schoolName;
    _level = entry.level;
    _major.text = entry.major ?? '';
    _start.text = entry.startYear.toString();
    _graduation.text = entry.graduationYear?.toString() ?? '';
    _description.text = entry.description;
  }

  @override
  void dispose() {
    _school.dispose();
    _major.dispose();
    _start.dispose();
    _graduation.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final major = EducationValidators.plainText(_major.text);
    final education = Education(
      schoolName: EducationValidators.plainText(_school.text),
      level: _level,
      major: major.isEmpty ? null : major,
      startYear: int.parse(_start.text.trim(), radix: 10),
      graduationYear: int.tryParse(_graduation.text.trim(), radix: 10),
      description: EducationValidators.plainText(_description.text),
    );
    final original = widget.initial;
    final changes = <String, dynamic>{};
    if (original != null) {
      final previous = original.toJson();
      changes.addAll(education.toJson());
      changes.removeWhere((key, value) => previous[key] == value);
      // Preserve optional blank strings and unchanged server-provided text.
      if (_school.text == original.schoolName) changes.remove('nama_sekolah');
      if (_major.text == (original.major ?? '')) changes.remove('jurusan');
      if (_description.text == original.description) {
        changes.remove('deskripsi');
      }
      if (changes.isEmpty) {
        _message('Belum ada perubahan.');
        return;
      }
    }
    setState(() => _saving = true);
    String? requestToken;
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      final token = context.read<AuthState>().token;
      if (token == null) return;
      requestToken = token;
      final api = context.read<ApiClient>();
      if (original != null) {
        final id = original.id;
        if (id == null) {
          _message('Entri ini belum memiliki ID.');
          return;
        }
        final saved = await api.updateEducation(
          id: id,
          token: token,
          changes: changes,
        );
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop(saved);
        }
        return;
      }
      final saved = await api.createEducation(education, token: token);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final openList = await showDialog<bool>(
        context: context,
        builder: (_) => _EducationSummary(education: saved),
      );
      if (openList == true &&
          mounted &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pushReplacement<void, void>(
          MaterialPageRoute(builder: (_) => const EducationListPage()),
        );
      }
    } on ApiException catch (error) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (error.statusCode == 401 && requestToken != null) {
        context.read<AuthState>().invalidateToken(requestToken);
        if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
        final loggedIn = await ensureLoggedIn(context);
        if (!mounted) return;
        if (!loggedIn) {
          Navigator.of(context).maybePop();
          return;
        }
        _message('Login berhasil. Tekan Simpan untuk mengirim ulang.');
      } else if (error.statusCode == 403) {
        _message(
          'Akun ini tidak memiliki izin menyimpan pendidikan (HTTP 403).',
        );
      } else {
        _message('Gagal menyimpan pendidikan (HTTP ${error.statusCode}).');
      }
    } on http.ClientException {
      if (mounted) _message('Gagal terhubung ke server. Coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _decoration(String label, {String? hint, String? help}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: help,
      helperMaxLines: 3,
      errorMaxLines: 3,
      border: const OutlineInputBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? 'Tambah Pendidikan' : 'Edit Pendidikan',
        ),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      drawer: widget.initial == null
          ? const LeftDrawer(current: DrawerDestination.education)
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  spacing: 16,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _school,
                      decoration: _decoration(
                        'Nama Sekolah / Universitas',
                        hint: 'Universitas Indonesia',
                      ),
                      textInputAction: TextInputAction.next,
                      validator: EducationValidators.schoolName,
                    ),
                    DropdownButtonFormField<EducationLevel>(
                      decoration: _decoration('Tingkat Pendidikan'),
                      initialValue: _level,
                      isExpanded: true,
                      items: [
                        for (final level in EducationLevel.values)
                          DropdownMenuItem(
                            value: level,
                            child: Text(level.label),
                          ),
                      ],
                      onChanged: (level) {
                        if (level != null) _level = level;
                      },
                    ),
                    TextFormField(
                      controller: _major,
                      decoration: _decoration(
                        'Jurusan (opsional)',
                        hint: 'Sistem Informasi',
                      ),
                      textInputAction: TextInputAction.next,
                      validator: EducationValidators.major,
                    ),
                    TextFormField(
                      controller: _start,
                      decoration: _decoration('Tahun Masuk', hint: '2025'),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: EducationValidators.startYear,
                    ),
                    TextFormField(
                      controller: _graduation,
                      decoration: _decoration(
                        'Tahun Lulus (opsional)',
                        hint: '2029',
                        help: 'Kosongkan jika masih menempuh pendidikan.',
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (value) => EducationValidators.graduationYear(
                        value,
                        _start.text,
                      ),
                    ),
                    TextFormField(
                      controller: _description,
                      decoration: _decoration(
                        'Deskripsi Pendidikan (opsional)',
                      ),
                      minLines: 3,
                      maxLines: 6,
                    ),
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      child: Text(_saving ? 'Menyimpan…' : 'Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EducationSummary extends StatelessWidget {
  const _EducationSummary({required this.education});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final fields = {
      'Nama Sekolah / Universitas': education.schoolName,
      'Tingkat Pendidikan': education.level.label,
      'Jurusan': education.major ?? 'Tidak diisi',
      'Tahun Masuk': education.startYear.toString(),
      'Tahun Lulus': education.graduationYear?.toString() ?? 'Sekarang',
      'Deskripsi Pendidikan': education.description.isEmpty
          ? 'Tidak diisi'
          : education.description,
    };
    return AlertDialog(
      title: const Text('Ringkasan Pendidikan'),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text('Riwayat pendidikan berhasil disimpan.'),
          ),
          for (final field in fields.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${field.key}\n',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    TextSpan(text: field.value),
                  ],
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Lihat daftar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}
