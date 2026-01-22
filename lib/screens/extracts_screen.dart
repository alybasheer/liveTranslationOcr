import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transvision/viewmodels/auth_viewmodel.dart';
import 'package:transvision/viewmodels/extract_viewmodel.dart';

class ExtractsScreen extends StatefulWidget {
  const ExtractsScreen({super.key});

  @override
  State<ExtractsScreen> createState() => _ExtractsScreenState();
}

class _ExtractsScreenState extends State<ExtractsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthViewModel>().currentUser?.id;
      if (userId != null) {
        context.read<ExtractViewModel>().getUserExtracts(userId: userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Extracts'),
        elevation: 0,
        actions: [
          Consumer<ExtractViewModel>(
            builder: (_, viewModel, __) => viewModel.extracts.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.delete_sweep),
                    onPressed: () {
                      for (var extract in viewModel.extracts) {
                        viewModel.deleteExtract(extractId: extract.id);
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('All extracts deleted')),
                      );
                    },
                  )
                : const SizedBox(),
          ),
        ],
      ),
      body: Consumer<ExtractViewModel>(
        builder: (context, viewModel, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.extracts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_search,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No extracts yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Capture text from images to create extracts',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: viewModel.extracts.length,
            itemBuilder: (context, index) {
              final extract = viewModel.extracts[index];
              final isCompleted = extract.status == 'completed';
              final timestamp = extract.createdAt;
              final dateString =
                  '${timestamp.day}/${timestamp.month}/${timestamp.year}';

              return Dismissible(
                key: Key(extract.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) {
                  viewModel.deleteExtract(extractId: extract.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Extract deleted')),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? Colors.green.shade100
                                : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            isCompleted ? Icons.check_circle : Icons.pending,
                            color: isCompleted ? Colors.green : Colors.orange,
                          ),
                        ),
                        title: Text(
                          extract.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          'Status: ${extract.status}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.info_outline,
                          color: Colors.grey.shade400,
                        ),
                        onTap: () => _showExtractDetail(context, extract),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if ((extract.content as Map).containsKey('text'))
                              Text(
                                (extract.content as Map)['text'].toString(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                ),
                              )
                            else
                              Text(
                                extract.content.toString(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              'Created: $dateString',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isCompleted)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton.icon(
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text('Mark Complete'),
                                onPressed: () {
                                  viewModel.completeExtract(
                                      extractId: extract.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Extract marked complete'),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showExtractDetail(BuildContext context, dynamic extract) {
    final content = extract.content is Map
        ? (extract.content as Map)['text'] ?? extract.content.toString()
        : extract.content.toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(extract.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Status: ${extract.status}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Content:',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(content),
              ),
              const SizedBox(height: 16),
              Text(
                'Created: ${extract.createdAt}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Updated: ${extract.updatedAt}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
