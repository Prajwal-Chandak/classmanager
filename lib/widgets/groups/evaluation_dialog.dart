import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/evaluation_model.dart';
import '../../theme/app_colors.dart';

class EvaluationDialog extends StatefulWidget {
  final GroupModel group;
  final List<ActivityEvaluationCriteria> criteria;
  final Map<String, EvaluationScore> scores;
  final Function(int criteriaId, int groupId, double marks, String remarks) onSaveScore;

  const EvaluationDialog({
    Key? key,
    required this.group,
    required this.criteria,
    required this.scores,
    required this.onSaveScore,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    required GroupModel group,
    required List<ActivityEvaluationCriteria> criteria,
    required Map<String, EvaluationScore> scores,
    required Function(int criteriaId, int groupId, double marks, String remarks) onSaveScore,
  }) {
    return showDialog(
      context: context,
      builder: (context) => EvaluationDialog(
        group: group,
        criteria: criteria,
        scores: scores,
        onSaveScore: onSaveScore,
      ),
    );
  }

  @override
  State<EvaluationDialog> createState() => _EvaluationDialogState();
}

class _EvaluationDialogState extends State<EvaluationDialog> {
  final Map<int, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    for (final c in widget.criteria) {
      final score = widget.scores['${c.id}-${widget.group.id}'];
      _controllers[c.id] = TextEditingController(
        text: score != null ? score.marksObtained.toStringAsFixed(1) : '',
      );
    }
  }

  @override
  void dispose() {
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  double _calculateTotal() {
    double total = 0.0;
    for (final c in widget.criteria) {
      final val = double.tryParse(_controllers[c.id]?.text ?? '') ?? 0.0;
      total += val;
    }
    return total;
  }

  double _calculateMax() {
    double total = 0.0;
    for (final c in widget.criteria) {
      total += c.maxMarks;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final currentTotal = _calculateTotal();
    final maxTotal = _calculateMax();
    final pct = maxTotal > 0 ? (currentTotal / maxTotal * 100).toInt() : 0;

    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${widget.group.name} Evaluation',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${currentTotal.toStringAsFixed(1)} / ${maxTotal.toStringAsFixed(0)} ($pct%)',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            widget.group.projectTitle.isNotEmpty
                ? widget.group.projectTitle
                : 'Scoring & Assessment',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.criteria.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No evaluation criteria defined.'),
                )
              else
                for (final c in widget.criteria) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.title,
                                  style: const TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.w600)),
                              Text('Max: ${c.maxMarks.toStringAsFixed(0)} marks',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: TextField(
                            controller: _controllers[c.id],
                            keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                            textAlign: TextAlign.center,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: '0 - ${c.maxMarks.toStringAsFixed(0)}',
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            for (final c in widget.criteria) {
              final marks = double.tryParse(_controllers[c.id]?.text ?? '') ?? 0.0;
              widget.onSaveScore(c.id, widget.group.id, marks, '');
            }
            Navigator.pop(context);
          },
          child: const Text('Save Marks'),
        ),
      ],
    );
  }
}
