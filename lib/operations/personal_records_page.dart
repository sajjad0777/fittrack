import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PersonalRecordsPage extends StatefulWidget {
  const PersonalRecordsPage({super.key});

  @override
  State<PersonalRecordsPage> createState() => _PersonalRecordsPageState();
}

class _PersonalRecordsPageState extends State<PersonalRecordsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final _user = FirebaseAuth.instance.currentUser;

  static const Color _bg = Color(0xFF141414);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _fieldBg = Color(0xFF252525);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _red = Color(0xFFFF4D4D);
  static const Color _gold = Color(0xFFFFD700);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showAddDialog({String? docId, Map<String, dynamic>? existing}) {
    final exerciseController =
        TextEditingController(text: existing?['exercise'] ?? '');
    final weightController =
        TextEditingController(text: existing?['weight']?.toString() ?? '');
    final repsController =
        TextEditingController(text: existing?['reps']?.toString() ?? '');
    final notesController =
        TextEditingController(text: existing?['notes'] ?? '');
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF1A1A1A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF333333),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(docId == null ? 'Add Personal Record' : 'Edit PR',
                    style: const TextStyle(
                        color: _white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                _sheetField(
                  controller: exerciseController,
                  label: 'Exercise',
                  hint: 'e.g. Bench Press, Squat',
                  icon: Icons.fitness_center,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _sheetField(
                        controller: weightController,
                        label: 'Weight (kg)',
                        hint: '100',
                        icon: Icons.monitor_weight_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _sheetField(
                        controller: repsController,
                        label: 'Reps',
                        hint: '1',
                        icon: Icons.repeat,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _sheetField(
                  controller: notesController,
                  label: 'Notes (optional)',
                  hint: 'e.g. Competition lift, felt great',
                  icon: Icons.notes,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _lime,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            setModal(() => saving = true);
                            try {
                              final data = {
                                'exercise': exerciseController.text.trim(),
                                'weight':
                                    double.tryParse(weightController.text) ?? 0,
                                'reps': int.tryParse(repsController.text) ?? 1,
                                'notes': notesController.text.trim(),
                                'date': DateTime.now().toIso8601String(),
                                'updatedAt': FieldValue.serverTimestamp(),
                              };
                              final col = FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(_user!.uid)
                                  .collection('personal_records');
                              if (docId == null) {
                                await col.add(data);
                              } else {
                                await col.doc(docId).update(data);
                              }
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (mounted) {
                                _showSnackBar(docId == null
                                    ? 'PR added!'
                                    : 'PR updated!');
                              }
                            } catch (_) {
                              setModal(() => saving = false);
                              if (mounted) {
                                _showSnackBar('Failed to save PR.',
                                    isError: true);
                              }
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.black))
                        : Text(docId == null ? 'Save PR' : 'Update PR',
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: _grey, fontSize: 12.5)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: _white, fontSize: 14),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF444444), fontSize: 14),
            prefixIcon: Icon(icon, color: _grey, size: 18),
            filled: true,
            fillColor: _fieldBg,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _lime, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _red),
            ),
            errorStyle: const TextStyle(color: _red, fontSize: 11.5),
          ),
        ),
      ],
    );
  }

  Future<void> _deletePR(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete PR',
            style: TextStyle(color: _white, fontSize: 17)),
        content: const Text(
            'Are you sure you want to delete this personal record?',
            style: TextStyle(color: _grey, fontSize: 13.5, height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: _grey))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete',
                  style: TextStyle(color: _red, fontWeight: FontWeight.bold))),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .collection('personal_records')
          .doc(docId)
          .delete();
      if (mounted) _showSnackBar('PR deleted.');
    }
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor:
          isError ? const Color(0xFF3A1A1A) : const Color(0xFF1A2A10),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      content: Row(children: [
        Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
            color: isError ? _red : _lime, size: 18),
        const SizedBox(width: 10),
        Expanded(
            child: Text(msg,
                style:
                    TextStyle(color: isError ? _red : _lime, fontSize: 13.5))),
      ]),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _border),
            ),
            child:
                const Icon(Icons.arrow_back_ios_new, color: _white, size: 16),
          ),
        ),
        title: const Text('Personal Records',
            style: TextStyle(
                color: _white, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          GestureDetector(
            onTap: () => _showAddDialog(),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _lime,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add, color: Colors.black, size: 22),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(_user?.uid)
              .collection('personal_records')
              .orderBy('weight', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child:
                      CircularProgressIndicator(color: _lime, strokeWidth: 2));
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildEmptyState();
            }

            final docs = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
              itemCount: docs.length + 1,
              itemBuilder: (_, i) {
                if (i == 0) return _buildHeader(docs.length);
                final doc = docs[i - 1];
                final data = doc.data() as Map<String, dynamic>;
                final isTop = i == 1;
                return _PRCard(
                  docId: doc.id,
                  data: data,
                  rank: i,
                  isTop: isTop,
                  onEdit: () => _showAddDialog(docId: doc.id, existing: data),
                  onDelete: () => _deletePR(doc.id),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          const Icon(Icons.emoji_events, color: _gold, size: 22),
          const SizedBox(width: 10),
          Text('$count Record${count != 1 ? 's' : ''}',
              style: const TextStyle(color: _grey, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.emoji_events_outlined,
                color: Color(0xFF333333), size: 40),
          ),
          const SizedBox(height: 20),
          const Text('No records yet',
              style: TextStyle(
                  color: _white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Track your best lifts and\nwatch yourself grow',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Color(0xFF555555), fontSize: 13.5, height: 1.6),
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () => _showAddDialog(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                color: _lime,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('Add First PR',
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── PR Card ──────────────────────────────────────────────────────────────

class _PRCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  final int rank;
  final bool isTop;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PRCard({
    required this.docId,
    required this.data,
    required this.rank,
    required this.isTop,
    required this.onEdit,
    required this.onDelete,
  });

  static const Color _card = Color(0xFF1E1E1E);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _grey = Color(0xFF888888);
  static const Color _white = Colors.white;
  static const Color _gold = Color(0xFFFFD700);
  static const Color _red = Color(0xFFFF4D4D);

  @override
  Widget build(BuildContext context) {
    final exercise = data['exercise'] ?? 'Exercise';
    final weight = data['weight']?.toString() ?? '0';
    final reps = data['reps']?.toString() ?? '1';
    final notes = data['notes'] ?? '';
    final dateStr = data['date'] ?? '';
    String formattedDate = '';
    if (dateStr.isNotEmpty) {
      try {
        final dt = DateTime.parse(dateStr);
        formattedDate = '${dt.day}/${dt.month}/${dt.year}';
      } catch (_) {}
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isTop ? _gold.withValues(alpha: 0.06) : _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isTop ? _gold.withValues(alpha: 0.3) : _border,
            width: isTop ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Rank badge
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isTop
                        ? _gold.withValues(alpha: 0.15)
                        : const Color(0xFF252525),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: isTop
                        ? const Icon(Icons.emoji_events, color: _gold, size: 18)
                        : Text('#$rank',
                            style: const TextStyle(
                                color: _grey,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(exercise,
                          style: TextStyle(
                              color: isTop ? _gold : _white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      if (formattedDate.isNotEmpty)
                        Text(formattedDate,
                            style:
                                const TextStyle(color: _grey, fontSize: 11.5)),
                    ],
                  ),
                ),
                // Weight badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _lime.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _lime.withValues(alpha: 0.3)),
                  ),
                  child: Text('${weight}kg',
                      style: const TextStyle(
                          color: _lime,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF252525),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _stat('Reps', reps),
                  Container(width: 1, height: 24, color: _border),
                  _stat('1RM Est.',
                      '${(double.tryParse(weight)! * (1 + (double.tryParse(reps)! / 30))).toStringAsFixed(1)}kg'),
                ],
              ),
            ),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.notes, color: _grey, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: _grey, fontSize: 12.5, height: 1.4)),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _actionBtn(Icons.edit_outlined, 'Edit', _lime, onEdit),
                const SizedBox(width: 10),
                _actionBtn(Icons.delete_outline, 'Delete', _red, onDelete),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) => Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: _white, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: _grey, fontSize: 11)),
        ],
      );

  Widget _actionBtn(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 12.5, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
