import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../models/accounts.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../providers/account_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/image_store.dart';
import '../widgets/category_grid.dart';
import '../widgets/image_attach.dart';
import '../widgets/attached_image.dart';

class AddTransactionPage extends ConsumerStatefulWidget {
  final Transaction? existing;

  const AddTransactionPage({super.key, this.existing});

  @override
  ConsumerState<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends ConsumerState<AddTransactionPage> {
  final _titleCtrl = TextEditingController();
  final _nominalCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  String _type = 'expense';
  String _category = 'Food';
  DateTime _date = DateTime.now();

  static const _maxImages = 5;

  int? _accountId;
  int? _toAccountId;

  List<String> _savedImages = [];
  final List<XFile> _pickedImages = [];

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    final e = widget.existing;

    if (e != null) {
      _type = e.type;
      _titleCtrl.text = e.title;
      _nominalCtrl.text = e.nominal.toString();
      _noteCtrl.text = e.note ?? '';
      _category = e.category;
      _date = e.date;
      _accountId = e.accountId;
      _toAccountId = e.toAccountId;
      _savedImages = [...e.images];
    }
  }

  String get _title => switch (_type) {
    'income' => 'Income',
    'transfer' => 'Transfer',
    _ => 'Expense',
  };

  List<CategoryItem> get _currentCategories =>
      _type == 'income' ? incomeCategories : expenseCategories;

  int? _defaultTo(List<Accounts> accounts, int? fromId) {
    for (final a in accounts) {
      if (a.id != fromId) return a.id;
    }
    return null;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _nominalCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickImage() async {
    final files = await chooseImages(context);
    if (files.isEmpty || !mounted) return;

    final room = _maxImages - _savedImages.length - _pickedImages.length;
    if (room <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Maximum $_maxImages photos')));
      return;
    }

    setState(() => _pickedImages.addAll(files.take(room)));

    if (files.length > room && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Only $room more photo(s) fit, the rest were skipped'),
        ),
      );
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    final accounts = ref.read(accountProvider).value ?? [];
    final isTransfer = _type == 'transfer';

    final fromId =
        _accountId ?? (accounts.isNotEmpty ? accounts.first.id : null);

    final toId = isTransfer
        ? (_toAccountId ?? _defaultTo(accounts, fromId))
        : null;

    final title = _titleCtrl.text.trim();
    final nominal = int.tryParse(_nominalCtrl.text.trim());

    if (fromId == null) {
      setState(() => _error = 'Account not available');
      return;
    }

    if (!isTransfer && title.isEmpty) {
      setState(() => _error = 'Title can not be empty!');
      return;
    }

    if (nominal == null || nominal <= 0) {
      setState(() => _error = 'Nominal must be more than 0');
      return;
    }

    if (isTransfer && (toId == null || toId == fromId)) {
      setState(() => _error = 'Account origin and target can not be same!');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final user = ref.read(currentUserProvider);

      if (user == null || user.id == null) {
        throw Exception('User not logged in');
      }

      final note = _noteCtrl.text.trim();

      final imageNames = [..._savedImages];
      for (final file in _pickedImages) {
        imageNames.add(await ImageStore.save(file));
      }

      final t = Transaction(
        id: widget.existing?.id,
        userId: user.id!,
        title: title.isEmpty ? 'Transfer' : title,
        nominal: nominal,
        type: _type,
        category: isTransfer ? 'Transfer' : _category,
        date: _date,
        note: note.isEmpty ? null : note,
        accountId: fromId,
        toAccountId: toId,
        images: imageNames,
      );

      final notifier = ref.read(transactionProvider.notifier);

      if (widget.existing == null) {
        await notifier.add(t);
      } else {
        await notifier.edit(t);
      }

      for (final old in widget.existing?.images ?? const <String>[]) {
        if (!imageNames.contains(old)) await ImageStore.delete(old);
      }

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to save transaction: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountProvider).value ?? [];
    final isTransfer = _type == 'transfer';

    final images = [
      for (final name in _savedImages) NoteImage(savedName: name),
      for (final file in _pickedImages) NoteImage(picked: file),
    ];
    final hasImage = images.isNotEmpty;

    final fromId =
        _accountId ?? (accounts.isNotEmpty ? accounts.first.id : null);

    final toId = _toAccountId ?? _defaultTo(accounts, fromId);

    const labelWidth = 70.0;

    InputDecoration underlineDecoration({String? hint}) {
      return InputDecoration(
        hintText: hint,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: const UnderlineInputBorder(),
        enabledBorder: const UnderlineInputBorder(),
      );
    }

    Widget fieldRow(String labelText, Widget field) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: labelWidth, child: Text(labelText)),
          const SizedBox(width: 15),
          Expanded(child: field),
        ],
      );
    }

    Widget accountDropdown({
      required int? selectedId,
      required ValueChanged<int?> onChanged,
    }) {
      final validId = accounts.any((a) => a.id == selectedId)
          ? selectedId
          : null;

      return DropdownButtonFormField<int>(
        key: ValueKey(validId),
        initialValue: validId,
        isExpanded: true,
        decoration: underlineDecoration(),
        icon: const Icon(Icons.arrow_drop_down),
        items: accounts.map((account) {
          return DropdownMenuItem<int>(
            value: account.id,
            child: Text(account.name),
          );
        }).toList(),
        onChanged: (id) {
          setState(() {
            _accountId = id;
            if (_toAccountId == id) {
              _toAccountId = _defaultTo(accounts, id);
            }
          });
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? _title : 'Edit $_title'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 'income', label: Text('Income')),
                    ButtonSegment(value: 'expense', label: Text('Expense')),
                    ButtonSegment(value: 'transfer', label: Text('Transfer')),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) {
                    setState(() {
                      _type = s.first;

                      if (_type != 'transfer') {
                        _category = _currentCategories.first.name;
                      }
                    });
                  },
                ),
              ),

              const SizedBox(height: 25),

              if (!isTransfer) ...[
                fieldRow(
                  'Title',
                  TextField(
                    controller: _titleCtrl,
                    decoration: underlineDecoration(),
                  ),
                ),
                const SizedBox(height: 25),
              ],

              fieldRow(
                'Amount',
                TextField(
                  controller: _nominalCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: underlineDecoration().copyWith(prefixText: 'Rp '),
                ),
              ),

              const SizedBox(height: 25),

              if (isTransfer) ...[
                fieldRow(
                  'From',
                  accountDropdown(
                    selectedId: fromId,
                    onChanged: (id) {
                      setState(() {
                        _accountId = id;

                        if (_toAccountId == id) {
                          _toAccountId = _defaultTo(accounts, id);
                        }
                      });
                    },
                  ),
                ),

                const SizedBox(height: 25),

                fieldRow(
                  'To',
                  accountDropdown(
                    selectedId: toId,
                    onChanged: (id) {
                      setState(() => _toAccountId = id);
                    },
                  ),
                ),
              ] else ...[
                fieldRow(
                  'Account',
                  accountDropdown(
                    selectedId: fromId,
                    onChanged: (id) {
                      setState(() => _accountId = id);
                    },
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Category',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),

                const SizedBox(height: 10),

                CategoryGrid(
                  items: _currentCategories,
                  selected: _category,
                  onSelected: (name) {
                    setState(() => _category = name);
                  },
                ),
              ],

              const SizedBox(height: 25),

              // Date
              fieldRow(
                'Date',
                InkWell(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${_date.day}/${_date.month}/${_date.year}'),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ),

              fieldRow(
                'Note',
                TextField(
                  controller: _noteCtrl,
                  decoration: underlineDecoration().copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        hasImage
                            ? Icons.photo_camera
                            : Icons.photo_camera_outlined,
                        color: hasImage
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                      ),
                      tooltip: 'Add photo',
                      onPressed: _pickImage,
                    ),
                    suffixIconConstraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                ),
              ),

              if (hasImage) ...[
                const SizedBox(height: 15),
                Padding(
                  padding: const EdgeInsets.only(left: labelWidth + 15),
                  child: ImageAdd(
                    images: images,
                    onRemove: (img) {
                      setState(() {
                        if (img.picked != null) {
                          _pickedImages.remove(img.picked);
                        } else {
                          _savedImages.remove(img.savedName);
                        }
                      });
                    },
                  ),
                ),
              ],

              if (_error != null) ...[
                const SizedBox(height: 15),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],

              const SizedBox(height: 25),

              // Save
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00796B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(widget.existing == null ? 'Save' : 'Save changes'),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
