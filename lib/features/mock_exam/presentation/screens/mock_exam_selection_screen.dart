import '../../../../design_system/components/loading/test_loading_skeleton.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/mock_exam_paper.dart';
import '../providers/mock_exam_provider.dart';
import '../widgets/exam_paper_item.dart';
import '../widgets/mock_exam_error_widget.dart';
import 'mock_exam_overview_screen.dart';

class MockExamSelectionScreen extends StatefulWidget {
  final MockExamProvider? provider;

  const MockExamSelectionScreen({super.key, this.provider});

  @override
  State<MockExamSelectionScreen> createState() =>
      _MockExamSelectionScreenState();
}

class _MockExamSelectionScreenState extends State<MockExamSelectionScreen> {
  late MockExamProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = widget.provider ?? MockExamProvider();
    _provider.addListener(_onProviderChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.loadAvailableExams();
    });
  }

  void _onProviderChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderChange);
    super.dispose();
  }

  void _openExamPaper(MockExamPaper paper) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MockExamOverviewScreen(
          paper: paper,
          provider: _provider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = _provider.state;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'IELTS Mock Exam Center',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _provider.loadAvailableExams,
        child: state.isLoading
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  Padding(padding: EdgeInsets.all(16), child: TestLoadingSkeleton(compact: true)),
                  Padding(padding: EdgeInsets.all(16), child: TestLoadingSkeleton(compact: true)),
                  Padding(padding: EdgeInsets.all(16), child: TestLoadingSkeleton(compact: true)),
                ],
              )
            : state.errorMessage != null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 420,
                    child: MockExamErrorWidget(
                      errorMessage: state.errorMessage!,
                      onRetry: _provider.loadAvailableExams,
                    ),
                  ),
                ],
              )
            : state.availablePapers.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 420,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open_rounded,
                            size: 48,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No mock exam papers available.',
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pull down to refresh.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: state.availablePapers.length,
                itemBuilder: (context, index) {
                  final paper = state.availablePapers[index];
                  return ExamPaperItem(
                    paper: paper,
                    onTap: () => _openExamPaper(paper),
                  );
                },
              ),
      ),
    );
  }
}
