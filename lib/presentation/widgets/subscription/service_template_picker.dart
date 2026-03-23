import 'package:flutter/material.dart';
import '../../../data/models/service_template.dart';
import '../../../data/datasources/service_templates.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/subscription.dart';

/// Bottom sheet for selecting a service template
class ServiceTemplatePicker extends StatefulWidget {
  final Function(ServiceTemplate) onTemplateSelected;

  const ServiceTemplatePicker({
    super.key,
    required this.onTemplateSelected,
  });

  @override
  State<ServiceTemplatePicker> createState() => _ServiceTemplatePickerState();
}

class _ServiceTemplatePickerState extends State<ServiceTemplatePicker> {
  String _searchQuery = '';
  SubscriptionCategory? _selectedCategory;
  List<ServiceTemplate> _filteredTemplates = ServiceTemplates.all;

  @override
  void initState() {
    super.initState();
    _updateFilteredTemplates();
  }

  void _updateFilteredTemplates() {
    setState(() {
      if (_searchQuery.isNotEmpty) {
        _filteredTemplates = ServiceTemplates.search(_searchQuery);
      } else if (_selectedCategory != null) {
        _filteredTemplates = ServiceTemplates.byCategory(_selectedCategory!);
      } else {
        _filteredTemplates = ServiceTemplates.all;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Quick Add',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search services...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _selectedCategory = null;
                  _updateFilteredTemplates();
                });
              },
            ),
          ),

          const SizedBox(height: 16),

          // Category tabs
          if (_searchQuery.isEmpty)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildCategoryChip('All', null),
                  _buildCategoryChip('Entertainment', SubscriptionCategory.entertainment),
                  _buildCategoryChip('Productivity', SubscriptionCategory.productivity),
                  _buildCategoryChip('Health', SubscriptionCategory.health),
                  _buildCategoryChip('Other', SubscriptionCategory.other),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Service grid
          Expanded(
            child: _filteredTemplates.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No services found',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            widget.onTemplateSelected(
                              ServiceTemplate(
                                name: _searchQuery,
                                category: SubscriptionCategory.other,
                                defaultBillingCycle: BillingCycle.monthly,
                                searchKeywords: [],
                              ),
                            );
                          },
                          child: const Text('Add custom service'),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _filteredTemplates.length,
                    itemBuilder: (context, index) {
                      final template = _filteredTemplates[index];
                      return _buildServiceCard(template);
                    },
                  ),
          ),

          // Custom service button
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                // Return empty template for custom entry
                widget.onTemplateSelected(
                  ServiceTemplate(
                    name: '',
                    category: SubscriptionCategory.other,
                    defaultBillingCycle: BillingCycle.monthly,
                    searchKeywords: [],
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Custom Service'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, SubscriptionCategory? category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = selected ? category : null;
            _updateFilteredTemplates();
          });
        },
        backgroundColor: Theme.of(context).cardColor,
        selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
      ),
    );
  }

  Widget _buildServiceCard(ServiceTemplate template) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        widget.onTemplateSelected(template);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon placeholder (could be replaced with actual logos)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getCategoryColor(template.category).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getCategoryIcon(template.category),
                color: _getCategoryColor(template.category),
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            // Service name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                template.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (template.typicalCost != null) ...[
              const SizedBox(height: 4),
              Text(
                '\$${template.typicalCost!.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(SubscriptionCategory category) {
    switch (category) {
      case SubscriptionCategory.entertainment:
      case SubscriptionCategory.streaming:
      case SubscriptionCategory.music:
      case SubscriptionCategory.gaming:
        return Colors.purple;
      case SubscriptionCategory.productivity:
      case SubscriptionCategory.software:
      case SubscriptionCategory.work:
        return Colors.blue;
      case SubscriptionCategory.health:
      case SubscriptionCategory.fitness:
        return Colors.green;
      case SubscriptionCategory.cloud:
      case SubscriptionCategory.utility:
        return Colors.teal;
      case SubscriptionCategory.news:
      case SubscriptionCategory.education:
        return Colors.amber;
      case SubscriptionCategory.other:
        return Colors.orange;
    }
  }

  IconData _getCategoryIcon(SubscriptionCategory category) {
    switch (category) {
      case SubscriptionCategory.entertainment:
      case SubscriptionCategory.streaming:
        return Icons.play_circle_outline;
      case SubscriptionCategory.productivity:
      case SubscriptionCategory.work:
        return Icons.work_outline;
      case SubscriptionCategory.health:
      case SubscriptionCategory.fitness:
        return Icons.favorite_outline;
      case SubscriptionCategory.music:
        return Icons.music_note;
      case SubscriptionCategory.gaming:
        return Icons.sports_esports;
      case SubscriptionCategory.cloud:
        return Icons.cloud_outlined;
      case SubscriptionCategory.software:
        return Icons.code;
      case SubscriptionCategory.utility:
        return Icons.build_outlined;
      case SubscriptionCategory.news:
        return Icons.article_outlined;
      case SubscriptionCategory.education:
        return Icons.school_outlined;
      case SubscriptionCategory.other:
        return Icons.more_horiz;
    }
  }
}
